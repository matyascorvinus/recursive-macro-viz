/**
 * Markov chain computations worker
 *
 * Supports:
 *   - stationary: power iteration to find π*
 *   - simulate: simulate T steps from init state
 *   - impulse: impulse response of x_{t+1}=Ax_t from a shock
 *
 * Protocol: same as vfi.worker.ts
 */

export type MarkovInput =
  | { op: 'stationary'; P: number[][]; maxIter: number; tol: number }
  | { op: 'simulate'; P: number[][]; T: number; init: number; seed: number }
  | { op: 'impulse'; A: number[][]; T: number; shock: number[] }

export interface MarkovResult {
  op: string
  data: unknown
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

/** Matrix-vector multiply */
function matvec(M: number[][], v: number[]): number[] {
  return M.map((row) => row.reduce((s, mij, j) => s + mij * v[j], 0))
}

/** Row-vector times matrix */
function vecmat(v: number[], M: number[][]): number[] {
  const n = M[0].length
  return Array.from({ length: n }, (_, j) => v.reduce((s, vi, i) => s + vi * M[i][j], 0))
}

self.onmessage = (e: MessageEvent) => {
  const msg = e.data as { type: string; payload: MarkovInput }
  if (msg.type !== 'run') return
  const input = msg.payload

  try {
    if (input.op === 'stationary') {
      const { P, maxIter, tol } = input
      const n = P.length
      // Start from uniform
      let pi = Array(n).fill(1 / n)
      let err = Infinity
      const history: number[][] = [pi.slice()]

      for (let it = 0; it < maxIter && err > tol; it++) {
        const next = vecmat(pi, P)
        // normalize
        const sum = next.reduce((a, b) => a + b, 0)
        const piNext = next.map((x) => x / sum)
        err = Math.max(...pi.map((x, i) => Math.abs(x - piNext[i])))
        pi = piNext
        if (it < 60 || it % 10 === 0) history.push(pi.slice())
      }

      self.postMessage({
        type: 'result',
        payload: { op: 'stationary', data: { pi, history } },
      })
    } else if (input.op === 'simulate') {
      const { P, T, init, seed: s } = input
      const rand = rng(s)
      const states: number[] = [init]
      let cur = init
      for (let t = 0; t < T; t++) {
        const row = P[cur]
        let u = rand()
        for (let j = 0; j < row.length; j++) {
          u -= row[j]
          if (u <= 0) { cur = j; break }
        }
        states.push(cur)
      }
      self.postMessage({ type: 'result', payload: { op: 'simulate', data: { states } } })
    } else if (input.op === 'impulse') {
      const { A, T, shock } = input
      let x = shock.slice()
      const irf: number[][] = [x.slice()]
      for (let t = 0; t < T; t++) {
        x = matvec(A, x)
        irf.push(x.slice())
      }
      self.postMessage({ type: 'result', payload: { op: 'impulse', data: { irf } } })
    }
  } catch (err) {
    self.postMessage({ type: 'error', payload: String(err) })
  }
}
