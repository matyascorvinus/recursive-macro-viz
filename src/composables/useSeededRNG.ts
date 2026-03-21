import { ref, computed } from 'vue'

/** Mulberry32 PRNG — fast, seedable, good quality */
function mulberry32(seed: number) {
  return function () {
    seed |= 0
    seed = (seed + 0x6d2b79f5) | 0
    let t = Math.imul(seed ^ (seed >>> 15), 1 | seed)
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296
  }
}

export function useSeededRNG(initialSeed = 42) {
  const seed = ref(initialSeed)
  const rng = computed(() => mulberry32(seed.value))

  /** Draw N samples from standard normal via Box-Muller */
  function normal(n: number, mu = 0, sigma = 1): number[] {
    const r = rng.value
    const out: number[] = []
    for (let i = 0; i < n; i += 2) {
      const u1 = r()
      const u2 = r()
      const mag = sigma * Math.sqrt(-2 * Math.log(u1))
      out.push(mu + mag * Math.cos(2 * Math.PI * u2))
      if (i + 1 < n) out.push(mu + mag * Math.sin(2 * Math.PI * u2))
    }
    return out.slice(0, n)
  }

  /** Draw N uniform samples in [lo, hi] */
  function uniform(n: number, lo = 0, hi = 1): number[] {
    const r = rng.value
    return Array.from({ length: n }, () => lo + (hi - lo) * r())
  }

  /** Draw from discrete distribution given weights */
  function categorical(weights: number[]): number {
    const r = rng.value
    const total = weights.reduce((a, b) => a + b, 0)
    let threshold = r() * total
    for (let i = 0; i < weights.length; i++) {
      threshold -= weights[i]
      if (threshold <= 0) return i
    }
    return weights.length - 1
  }

  return { seed, normal, uniform, categorical }
}
