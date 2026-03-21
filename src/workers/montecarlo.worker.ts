/**
 * Monte Carlo simulation worker
 * Supports:
 *   - precautionary: simulate N agents with income shocks, collect wealth
 *   - bewley: simplified Aiyagari model (one asset, borrowing constraint)
 *
 * Protocol: same as vfi.worker.ts
 */

export type MCInput =
  | {
      op: 'precautionary'
      N: number           // agents
      T: number           // periods per agent
      beta: number
      r: number
      sigma: number       // income std dev (log-normal)
      borrowLimit: number
      seed: number
    }
  | {
      op: 'bewley'
      N: number
      T: number
      beta: number
      r: number
      sigma: number
      rho: number         // income AR(1)
      borrowLimit: number
      seed: number
    }

/** Mulberry32 PRNG */
function rng(seed: number) {
  return () => {
    seed |= 0
    seed = (seed + 0x6d2b79f5) | 0
    let t = Math.imul(seed ^ (seed >>> 15), 1 | seed)
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296
  }
}

/** Box-Muller normal */
function normalPair(rand: () => number): [number, number] {
  const u1 = rand()
  const u2 = rand()
  const mag = Math.sqrt(-2 * Math.log(Math.max(u1, 1e-15)))
  return [mag * Math.cos(2 * Math.PI * u2), mag * Math.sin(2 * Math.PI * u2)]
}

self.onmessage = (e: MessageEvent) => {
  const msg = e.data as { type: string; payload: MCInput }
  if (msg.type !== 'run') return
  const input = msg.payload

  try {
    if (input.op === 'precautionary') {
      const { N, T, beta, r, sigma, borrowLimit, seed } = input
      const rand = rng(seed)
      const finalWealth: number[] = []
      const allPaths: number[][] = []
      const samplePaths = Math.min(N, 20) // only store first 20 for plotting

      for (let n = 0; n < N; n++) {
        let a = 0
        const path: number[] = [a]
        for (let t = 0; t < T; t++) {
          const [z] = normalPair(rand)
          const y = Math.exp(sigma * z - 0.5 * sigma * sigma) // E[y]=1
          // Simple Euler saving rule: save fraction s of income
          const s = Math.min(0.2, beta * r)
          const c = Math.max((1 - s) * (y + (1 + r) * a), 0.01)
          a = Math.max((1 + r) * a + y - c, borrowLimit)
          path.push(a)
        }
        finalWealth.push(a)
        if (n < samplePaths) allPaths.push(path)

        if (n % 100 === 0) {
          self.postMessage({ type: 'progress', payload: n / N })
        }
      }

      // Lorenz curve
      const sorted = finalWealth.slice().sort((a, b) => a - b)
      const cumWealth: number[] = []
      let sum = 0
      const total = sorted.reduce((a, b) => a + b, 0)
      for (const w of sorted) {
        sum += w
        cumWealth.push(sum / total)
      }
      const lorenz = cumWealth.map((cw, i) => [i / N, cw] as [number, number])

      // Gini
      const gini = 1 - 2 * lorenz.reduce((s, [x, y], i, arr) => {
        if (i === 0) return s
        return s + (arr[i][0] - arr[i - 1][0]) * (arr[i][1] + arr[i - 1][1]) / 2
      }, 0) / (lorenz.at(-1)?.[0] ?? 1)

      self.postMessage({
        type: 'result',
        payload: { op: 'precautionary', data: { finalWealth, allPaths, lorenz, gini } },
      })
    } else if (input.op === 'bewley') {
      const { N, T, beta, r, sigma, rho, borrowLimit, seed } = input
      const rand = rng(seed)
      const finalWealth: number[] = []
      const allPaths: number[][] = []
      const samplePaths = Math.min(N, 30)

      for (let n = 0; n < N; n++) {
        let a = 0
        let logY = 0
        const path: number[] = [a]
        for (let t = 0; t < T; t++) {
          const [z] = normalPair(rand)
          logY = rho * logY + sigma * z
          const y = Math.exp(logY)
          const cash = (1 + r) * a + y
          const cTarget = cash * (1 - beta * 0.95)
          const c = Math.max(Math.min(cTarget, cash - borrowLimit), 0.01)
          a = Math.max(cash - c, borrowLimit)
          path.push(a)
        }
        finalWealth.push(a)
        if (n < samplePaths) allPaths.push(path)

        if (n % 50 === 0) {
          self.postMessage({ type: 'progress', payload: n / N })
        }
      }

      // Lorenz + Gini
      const sorted = finalWealth.slice().sort((a, b) => a - b)
      const shiftedSorted = sorted.map((w) => w - (sorted[0] ?? 0) + 0.01)
      const total = shiftedSorted.reduce((a, b) => a + b, 0)
      let cumSum = 0
      const lorenz = shiftedSorted.map((w, i) => {
        cumSum += w
        return [(i + 1) / N, cumSum / total] as [number, number]
      })

      const gini = 1 - 2 * lorenz.reduce((s, [x, y], i, arr) => {
        if (i === 0) return s + x * y / 2
        return s + (arr[i][0] - arr[i - 1][0]) * (arr[i][1] + arr[i - 1][1]) / 2
      }, 0)

      self.postMessage({
        type: 'result',
        payload: { op: 'bewley', data: { finalWealth, allPaths, lorenz, gini } },
      })
    }
  } catch (err) {
    self.postMessage({ type: 'error', payload: String(err) })
  }
}
