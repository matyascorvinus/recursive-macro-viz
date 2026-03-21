/**
 * Value Function Iteration worker
 * Runs Brock-Mirman (log utility, Cobb-Douglas) off the main thread.
 *
 * Message protocol:
 *   IN  { type: 'run', payload: VFIInput }
 *   OUT { type: 'progress', payload: number }   (every 5 iters)
 *   OUT { type: 'result',   payload: VFIResult }
 *   OUT { type: 'error',    payload: string }
 */

export interface VFIInput {
  beta: number      // discount factor
  alpha: number     // capital share
  A: number         // TFP
  gridN: number     // grid points for k
  kMin: number
  kMax: number
  maxIter: number
  tol: number
}

export interface VFIResult {
  grid: number[]           // capital grid
  valueHistory: number[][] // V at each iteration (length = iters)
  policyHistory: number[][] // k'(k) at each iteration
  errors: number[]          // sup-norm per iteration
  iters: number
}

function linspace(lo: number, hi: number, n: number): number[] {
  return Array.from({ length: n }, (_, i) => lo + (i / (n - 1)) * (hi - lo))
}

self.onmessage = (e: MessageEvent) => {
  const msg = e.data as { type: string; payload: VFIInput }
  if (msg.type !== 'run') return

  const { beta, alpha, A, gridN, kMin, kMax, maxIter, tol } = msg.payload

  try {
    const grid = linspace(kMin, kMax, gridN)

    // Precompute Cobb-Douglas output for each capital level
    const output = grid.map((k) => A * Math.pow(k, alpha))

    // Precompute reward matrix: r[i][j] = log(output[i] - grid[j]) if feasible, else -Infinity
    const reward: number[][] = Array.from({ length: gridN }, (_, i) =>
      Array.from({ length: gridN }, (_, j) => {
        const c = output[i] - grid[j]
        return c > 1e-10 ? Math.log(c) : -Infinity
      })
    )

    let V = new Float64Array(gridN).fill(0)
    const valueHistory: number[][] = []
    const policyHistory: number[][] = []
    const errors: number[] = []

    for (let iter = 0; iter < maxIter; iter++) {
      const newV = new Float64Array(gridN)
      const policy = new Float64Array(gridN)

      for (let i = 0; i < gridN; i++) {
        let bestVal = -Infinity
        let bestJ = 0
        for (let j = 0; j < gridN; j++) {
          const rij = reward[i][j]
          if (!isFinite(rij)) continue
          const val = rij + beta * V[j]
          if (val > bestVal) {
            bestVal = val
            bestJ = j
          }
        }
        newV[i] = bestVal
        policy[i] = grid[bestJ]
      }

      // Compute sup-norm error
      let err = 0
      for (let i = 0; i < gridN; i++) {
        err = Math.max(err, Math.abs(newV[i] - V[i]))
      }
      errors.push(err)

      V = newV
      valueHistory.push(Array.from(V))
      policyHistory.push(Array.from(policy))

      if (iter % 5 === 0) {
        self.postMessage({ type: 'progress', payload: iter / maxIter })
      }

      if (err < tol) {
        self.postMessage({
          type: 'result',
          payload: { grid, valueHistory, policyHistory, errors, iters: iter + 1 } satisfies VFIResult,
        })
        return
      }
    }

    self.postMessage({
      type: 'result',
      payload: { grid, valueHistory, policyHistory, errors, iters: maxIter } satisfies VFIResult,
    })
  } catch (err) {
    self.postMessage({ type: 'error', payload: String(err) })
  }
}
