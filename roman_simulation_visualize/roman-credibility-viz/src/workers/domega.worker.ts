/**
 * domega.worker.ts — D(Ω) operator for Chang (1998) monetary model
 *
 * Runs in a Web Worker to avoid blocking the UI thread.
 *
 * The D(Ω) operator maps a set Ω ⊂ [w_lo, w_hi] of continuation values
 * to the set of today's values that can be supported by some (m, w') ∈ Ω.
 *
 * Simplified 1-D version for visualization:
 *   - Government chooses m ∈ [0, m_bar] (money growth / inflation tax)
 *   - Value today: v(m, w') = u(m) + β·w'
 *   - Incentive constraint: v(m, w') ≥ v_dev(m)  for all m'
 *   - D(Ω) = { w : ∃ m ∈ [0,m̄], w' ∈ Ω, w = u(m)+β·w', IC holds }
 *
 * We discretise Ω as an interval [lo, hi] and iterate D until convergence.
 *
 * Message protocol:
 *   IN:  { type: 'run', beta, alpha, mBar, nGrid, maxIter, tol }
 *   OUT: { type: 'step', iter, lo, hi, error }
 *        { type: 'done', iter, lo, hi, history }
 *        { type: 'error', message }
 */

export interface WorkerRunMsg {
  type: 'run'
  beta: number
  alpha: number
  mBar: number
  nGrid: number
  maxIter: number
  tol: number
}

export interface WorkerStepMsg {
  type: 'step'
  iter: number
  lo: number
  hi: number
  error: number
}

export interface WorkerDoneMsg {
  type: 'done'
  iter: number
  lo: number
  hi: number
  history: Array<{ lo: number; hi: number }>
  errors: number[]
}

// ── Utility ──────────────────────────────────────────────────────────────────

/** Cagan utility from seigniorage: u(m) = m - α·m²/2  (quadratic approx) */
function utility(m: number, alpha: number): number {
  return m - (alpha / 2) * m * m
}

/** Deviation payoff: best one-shot deviation from current policy
 *  Under Cagan: v_dev = u(m_dev*) + β·w_worst
 *  We use the per-period payoff with the worst continuation (w_lo).
 *  Here we return just the static u(m_dev*) = u(1/α) (Ramsey static).
 */
function deviationUtil(alpha: number): number {
  const mStar = 1 / alpha
  return utility(mStar, alpha)
}

// ── D(Ω) operator on interval ────────────────────────────────────────────────
/**
 * Given current set Ω = [lo, hi], compute D(Ω) = [lo', hi']
 *
 * Feasible set: all w such that ∃ (m, w') with:
 *   1. m ∈ [0, mBar]
 *   2. w' ∈ [lo, hi]
 *   3. w = u(m) + β·w'         (promise-keeping)
 *   4. u(m) + β·w' ≥ u(m') + β·w_lo  for best one-shot deviation m'
 *      → u(m) + β·w' ≥ u_dev + β·lo  (IC: use worst continuation for deviation)
 *
 * This gives:
 *   w_lo' = min over feasible (m,w') of [u(m) + β·w']
 *   w_hi' = max over feasible (m,w') of [u(m) + β·w']
 *
 * Discretise m over nGrid points, use analytical w' selection.
 */
function applyD(lo: number, hi: number, beta: number, alpha: number, mBar: number, nGrid: number): [number, number] {
  const uDev = deviationUtil(alpha)
  let newLo = Infinity
  let newHi = -Infinity

  const dm = mBar / (nGrid - 1)

  for (let i = 0; i < nGrid; i++) {
    const m = i * dm
    const um = utility(m, alpha)

    // IC: u(m) + β·w' ≥ u_dev + β·lo
    //  → w' ≥ (u_dev + β·lo - u(m)) / β
    const wPrimeICLo = (uDev + beta * lo - um) / beta
    const wPrimeFeasLo = Math.max(lo, wPrimeICLo)
    const wPrimeFeasHi = hi

    if (wPrimeFeasLo > wPrimeFeasHi + 1e-10) continue  // IC infeasible at this m

    // Best w value at this m: min and max of u(m) + β·w'
    const wMin = um + beta * wPrimeFeasLo
    const wMax = um + beta * wPrimeFeasHi

    if (wMin < newLo) newLo = wMin
    if (wMax > newHi) newHi = wMax
  }

  // If empty, return degenerate interval
  if (newLo > newHi) return [lo, lo]
  return [newLo, newHi]
}

// ── Initialise Ω_0 ────────────────────────────────────────────────────────────
function initOmega(alpha: number, mBar: number): [number, number] {
  // Start with large initial set: [u(0) + β·u(mBar), u(mBar)/(1-β)]
  // Use the range of u(m) over [0, mBar] divided by (1-β) and (1-β) as bounds
  // Simple: lo = sum of worst infinite stream, hi = sum of best infinite stream
  // u(0) = 0, u(mBar) = mBar - α·mBar²/2
  const uMin = 0.0
  const uMax = mBar - (alpha / 2) * mBar * mBar
  // (note: if mBar > 1/α then uMax could be negative; clamp)
  const uMaxClamped = Math.max(uMin, uMax)
  return [uMin / (1 - 0.5), uMaxClamped / (1 - 0.5)] // generous initial
}

// ── Main Worker loop ──────────────────────────────────────────────────────────
self.onmessage = (evt: MessageEvent<WorkerRunMsg>) => {
  const msg = evt.data
  if (msg.type !== 'run') return

  const { beta, alpha, mBar, nGrid, maxIter, tol } = msg

  try {
    let [lo, hi] = initOmega(alpha, mBar)
    const history: Array<{ lo: number; hi: number }> = [{ lo, hi }]
    const errors: number[] = []

    for (let iter = 0; iter < maxIter; iter++) {
      const [newLo, newHi] = applyD(lo, hi, beta, alpha, mBar, nGrid)

      const error = Math.max(Math.abs(newLo - lo), Math.abs(newHi - hi))
      errors.push(error)
      lo = newLo
      hi = newHi
      history.push({ lo, hi })

      // Post progress every 5 iterations
      if (iter % 5 === 0 || error < tol) {
        const stepMsg: WorkerStepMsg = { type: 'step', iter, lo, hi, error }
        self.postMessage(stepMsg)
      }

      if (error < tol) {
        const doneMsg: WorkerDoneMsg = { type: 'done', iter, lo, hi, history, errors }
        self.postMessage(doneMsg)
        return
      }
    }

    // Max iter reached
    const doneMsg: WorkerDoneMsg = { type: 'done', iter: maxIter, lo, hi, history, errors }
    self.postMessage(doneMsg)
  } catch (e) {
    self.postMessage({ type: 'error', message: String(e) })
  }
}
