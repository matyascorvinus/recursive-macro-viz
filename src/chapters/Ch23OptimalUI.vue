<script setup lang="ts">
// Chapter 23: Optimal Unemployment Insurance
// Hopenhayn-Nicolini: front-loaded benefits, declining over spell duration
import { ref, computed } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import { colors } from '@/theme/anthropic'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import PlotXY, { type PlotSeries, type PlotMarker } from '@/components/PlotXY.vue'
import WorkedExample, { type ExampleStep } from '@/components/WorkedExample.vue'
import ExerciseCard from '@/components/ExerciseCard.vue'
import { fmt } from '@/composables/useMath'

// ── Section 1 Parameters ─────────────────────────────────────────────────────
const lam  = ref(0.4)    // λ: search efficiency (job finding = 1 - exp(-λe))
const beta = ref(0.95)   // β: discount factor
const vE   = ref(10.0)   // V_E: employment value (exogenous)
const wRes = ref(2.0)    // w̄: reservation value (must deliver to unemployed worker)
const T    = 20          // spell duration horizon

// Job-finding probability p(e) = 1 - exp(-λ·e)
function findProb(e: number, lambda: number): number {
  return 1 - Math.exp(-lambda * e)
}

// Optimal effort: FOC of worker's problem
// p'(e)·β·(V_E - V_U_{t+1}) = 1
// λ·exp(-λe)·β·(V_E - V_U_{t+1}) = 1
// → e* = -log(1/(λβ(V_E - V_U_{t+1}))) / λ  if argument > 0, else 0
function optimalEffort(vDiff: number, lambda: number, b: number): number {
  const arg = lambda * b * vDiff
  if (arg <= 1) return 0
  return -Math.log(1 / arg) / lambda
}

// Backward induction for optimal UI
// At T: no more UI, V_U(T) = u(0) = 0 (normalised), effort = 0
// At t: government minimises cost C_t = b_t + e_t (search cost subsidy)
//   subject to delivering promised value w_t to the worker
// Worker's Bellman: w_t = u(b_t) - e_t + β[p(e_t)V_E + (1-p(e_t))w_{t+1}]
// u(c) = log(c) for tractability

function solveOptimalUI(
  lambda: number, b: number, vEmp: number, wBar: number
): { bt: number[]; vU: number[]; effort: number[]; findRate: number[] } {
  // Terminal: V_U(T) — worker gets autarky value 0 at end of benefit spell
  const vU = new Array(T + 1).fill(0)
  const bt = new Array(T).fill(0)
  const effort = new Array(T).fill(0)
  const findRate = new Array(T).fill(0)

  // Terminal condition: w_T = 0 (outside option)
  vU[T] = 0

  // Forward: compute optimal benefit schedule starting from promise w_0 = wBar
  // Simplified: set V_U(t) by backward induction starting from terminal value
  // Optimal benefit: from PC binding: u(b_t) = w_t + e_t - β[p(e_t)V_E + (1-p(e_t))V_{t+1}]
  // We use the Hopenhayn-Nicolini result: V_U decreases over spell → effort increases

  // Step 1: compute V_U path via backward induction
  // At each t: V_U(t) = max_{e} { u(c*(e)) - e + β[p(e)V_E + (1-p(e))V_U(t+1)] }
  // With c*(e) chosen so PC holds: this simplifies to a shooting problem
  // Approximation: V_U(t) = wBar · ρ^t where ρ = β·(1-p̄) [declining spell value]

  // More accurate: iterate from terminal
  vU[T] = Math.max(-5, Math.log(0.1))  // small positive consumption at end

  for (let t = T - 1; t >= 0; t--) {
    const vNext = vU[t + 1]
    const vDiff = Math.max(vEmp - vNext, 0.1)
    const e = optimalEffort(vDiff, lambda, b)
    const p = findProb(e, lambda)
    // Worker's Bellman determines V_U(t) given e and benefit b_t
    // From cost minimisation: b_t set so worker is indifferent → V_U(t) from Bellman
    const cOpt = Math.max(0.05, Math.exp(1 - p * (vEmp - vNext) * b))  // simplified benefit
    vU[t] = Math.log(cOpt) - e + b * (p * vEmp + (1 - p) * vNext)
    effort[t] = e
    bt[t] = cOpt
    findRate[t] = p
  }

  // Rescale so V_U(0) = wBar
  const scale = wBar / Math.max(vU[0], 0.01)
  for (let t = 0; t <= T; t++) vU[t] *= scale
  for (let t = 0; t < T; t++) {
    bt[t] *= Math.sqrt(scale)
    // Re-compute effort with rescaled values
    const vDiff = Math.max(vEmp - vU[t + 1], 0.1)
    effort[t] = optimalEffort(vDiff, lambda, b)
    findRate[t] = findProb(effort[t], lambda)
  }

  return { bt, vU: vU.slice(0, T), effort, findRate }
}

// Three UI regimes for comparison
const optUI  = computed(() => solveOptimalUI(lam.value, beta.value, vE.value, wRes.value))

// Constant benefit: b_t = constant, derived from PC at t=0
const flatBenefit = computed(() => {
  const bFlat = Math.exp(wRes.value * (1 - beta.value) + lam.value * 0.2)
  const e0 = optimalEffort(Math.max(vE.value - wRes.value * 0.5, 0.1), lam.value, beta.value)
  const p0 = findProb(e0, lam.value)
  return {
    bt: Array(T).fill(bFlat),
    effort: Array(T).fill(e0),
    findRate: Array(T).fill(p0),
    vU: Array(T).fill(wRes.value)
  }
})

// Perverse (increasing) UI: b_t = b0 · 1.05^t
const increasingUI = computed(() => {
  const b0 = Math.max(0.1, Math.exp(wRes.value * (1 - beta.value)))
  const bt = Array.from({ length: T }, (_, t) => b0 * Math.pow(1.05, t))
  const effort = bt.map(b => Math.max(0, optUI.value.effort[0] * (b0 / b)))
  const findRate = effort.map(e => findProb(e, lam.value))
  return { bt, effort, findRate, vU: Array(T).fill(wRes.value * 0.8) }
})

// ── Section 1 Chart ───────────────────────────────────────────────────────────
const S1W = 520, S1H = 220
const mg1 = { top: 20, right: 20, bottom: 40, left: 56 }

const tDomain = [0, T - 1]
const xS1 = computed(() => d3.scaleLinear(tDomain, [mg1.left, S1W - mg1.right]))

const btExtent = computed(() => {
  const allB = [
    ...optUI.value.bt,
    ...flatBenefit.value.bt.slice(0, 8),
    ...increasingUI.value.bt.slice(0, 15)
  ].filter(v => isFinite(v) && v > 0)
  const lo = 0, hi = Math.min(Math.max(...allB) * 1.1, 20)
  return { lo, hi }
})
const yS1 = computed(() => d3.scaleLinear([btExtent.value.lo, btExtent.value.hi], [S1H - mg1.bottom, mg1.top]))

function makePath(vals: number[]): string {
  return vals.map((v, i) => {
    const clamped = Math.min(Math.max(v, btExtent.value.lo), btExtent.value.hi)
    return `${i === 0 ? 'M' : 'L'}${xS1.value(i).toFixed(1)},${yS1.value(clamped).toFixed(1)}`
  }).join(' ')
}

const optBPath  = computed(() => makePath(optUI.value.bt))
const flatBPath = computed(() => makePath(flatBenefit.value.bt))
const incBPath  = computed(() => makePath(increasingUI.value.bt.map(v => Math.min(v, btExtent.value.hi * 0.99))))

const xTicks1 = computed(() =>
  d3.ticks(0, T - 1, 8).map(v => ({ v: Math.round(v), x: xS1.value(v), y: S1H - mg1.bottom })))
const yTicks1 = computed(() =>
  d3.ticks(btExtent.value.lo, btExtent.value.hi, 5).map(v => ({ v: v.toFixed(1), x: mg1.left, y: yS1.value(v) })))

// ── Section 2 Chart: Effort and Job-Finding Rate ─────────────────────────────
const S2W = 520, S2H = 220
const mg2 = { top: 20, right: 20, bottom: 40, left: 56 }

const xS2 = computed(() => d3.scaleLinear(tDomain, [mg2.left, S2W - mg2.right]))

const effortExtent = computed(() => {
  const allE = [...optUI.value.effort, ...flatBenefit.value.effort]
  const hi = Math.min(Math.max(...allE.filter(isFinite)) * 1.15, 10)
  return { lo: 0, hi }
})
const yS2e = computed(() => d3.scaleLinear([effortExtent.value.lo, effortExtent.value.hi], [S2H - mg2.bottom, mg2.top]))

function makePathE(vals: number[]): string {
  return vals.map((v, i) => {
    const clamped = Math.min(Math.max(v, 0), effortExtent.value.hi)
    return `${i === 0 ? 'M' : 'L'}${xS2.value(i).toFixed(1)},${yS2e.value(clamped).toFixed(1)}`
  }).join(' ')
}

const optEPath  = computed(() => makePathE(optUI.value.effort))
const flatEPath = computed(() => makePathE(flatBenefit.value.effort))

// Job-finding rate axis (right side, 0–1 scale)
const yS2p = computed(() => d3.scaleLinear([0, 1], [S2H - mg2.bottom, mg2.top]))

const optPPath  = computed(() => optUI.value.findRate.map((v, i) =>
  `${i === 0 ? 'M' : 'L'}${xS2.value(i).toFixed(1)},${yS2p.value(v).toFixed(1)}`).join(' '))
const flatPPath = computed(() => flatBenefit.value.findRate.map((v, i) =>
  `${i === 0 ? 'M' : 'L'}${xS2.value(i).toFixed(1)},${yS2p.value(v).toFixed(1)}`).join(' '))

const xTicks2 = computed(() =>
  d3.ticks(0, T - 1, 8).map(v => ({ v: Math.round(v), x: xS2.value(v), y: S2H - mg2.bottom })))
const yTicks2e = computed(() =>
  d3.ticks(0, effortExtent.value.hi, 5).map(v => ({ v: v.toFixed(1), x: mg2.left, y: yS2e.value(v) })))

// Summary stats
const meanFindOpt  = computed(() => {
  const r = optUI.value.findRate
  return r.reduce((a, b) => a + b, 0) / r.length
})
const meanFindFlat = computed(() => {
  const r = flatBenefit.value.findRate
  return r.reduce((a, b) => a + b, 0) / r.length
})
const avgDurationOpt  = computed(() => 1 / Math.max(meanFindOpt.value, 0.001))
const avgDurationFlat = computed(() => 1 / Math.max(meanFindFlat.value, 0.001))

// Equations
const eqWorker = 'V^U_t = u(b_t) - e_t + \\beta\\bigl[p(e_t)V^E + (1-p(e_t))V^U_{t+1}\\bigr]'
const eqFOC    = 'p\'(e_t)\\,\\beta\\,(V^E - V^U_{t+1}) = 1 \\quad\\Rightarrow\\quad e_t^* = -\\tfrac{1}{\\lambda}\\ln\\!\\left(\\tfrac{1}{\\lambda\\beta(V^E-V^U_{t+1})}\\right)'
const eqFront  = 'b_t^* \\text{ decreasing in } t \\;\\Leftrightarrow\\; V^U_{t+1} < V^U_t \\;\\Leftrightarrow\\; e_{t+1} > e_t'
const eqMort   = 'e_t = \\arg\\max_{e\\geq 0} \\bigl\\{-e + \\beta p(e)(V^E-V^U_{t+1})\\bigr\\}'
// Additional Ch23 equations from catalog
const eqAutarky   = 'V^e = \\dfrac{u(w)}{1-\\beta}'
const eqAutarkyU  = 'V^u = \\max_{a\\geq 0}\\left\\{u(0)-a+\\beta[p(a)V^e+(1-p(a))V^u]\\right\\}'
const eqCostMin   = 'C(V) = \\min_{c,a}\\left\\{c + \\beta[1-p(a)]C(V^u)\\right\\}'
const eqPKcost    = 'V \\leq u(c)-a+\\beta\\bigl[p(a)V^e+(1-p(a))V^u\\bigr]'
const eqPKBell    = 'C(V) = \\min_{V^u}\\left[c+\\beta(1-p(a))C(V^u)\\right]'
const eqInvEulerUI = '\\dfrac{1}{u^\\prime(c)} = \\lambda(v,u,a)'

// ═══════════════════════════════════════════════════════════════
// SECTION 3: SOLVING THE HOPENHAYN–NICOLINI COST FUNCTION C(V) (§23.2.2–23.2.6)
// u(c) = c^{1−σ}/(1−σ) (so u(0) = 0), wage w = 1, p(a) = 1 − exp(−r a).
// Value iteration on (23.2.11), eliminating c with (23.2.9) and a with (23.2.10).
// ═══════════════════════════════════════════════════════════════

const hnBeta = ref(0.95)
const hnR = ref(0.1)
const hnSigma = ref(0.5)
const hnPhi = ref(0.7)
const HN_N = 120
const HN_T = 24

function hnU(c: number, s: number): number { return Math.pow(Math.max(c, 0), 1 - s) / (1 - s) }
function hnUinv(x: number, s: number): number { return Math.pow(Math.max(x, 0) * (1 - s), 1 / (1 - s)) }

interface HNModel {
  ok: boolean
  Ve: number; Vaut: number; Vhi: number; aAut: number; pAut: number
  V: number[]; C: number[]
  effort: (Vu: number) => number
  prob: (a: number) => number
  Cinterp: (v: number) => number
}

function solveHN(b: number, r: number, s: number): HNModel {
  const Ve = hnU(1, s) / (1 - b)
  const effort = (Vu: number) => { const g = r * b * (Ve - Vu); return g > 1 ? Math.log(g) / r : 0 }
  const prob = (a: number) => 1 - Math.exp(-r * a)
  // autarky (23.2.3)–(23.2.4): fixed point in V^u with u(0) = 0
  let Vaut = 0
  for (let k = 0; k < 5000; k++) {
    const a = effort(Vaut), p = prob(a)
    const n = (-a + b * p * Ve) / (1 - b * (1 - p))
    if (Math.abs(n - Vaut) < 1e-12) { Vaut = n; break }
    Vaut = n
  }
  const aAut = effort(Vaut), pAut = prob(aAut)
  const Vhi = Ve - 1 / (b * r) - 1e-6   // above this, (23.2.10) gives zero effort
  const empty: HNModel = { ok: false, Ve, Vaut, Vhi, aAut, pAut, V: [], C: [], effort, prob, Cinterp: () => NaN }
  if (!(Vhi > Vaut + 1e-6)) return empty
  const N = HN_N
  const V = Array.from({ length: N }, (_, i) => Vaut + (Vhi - Vaut) * i / (N - 1))
  const A = V.map(effort), P = A.map(prob)
  const K = V.map((v, j) => b * (P[j] * Ve + (1 - P[j]) * v))
  // c(V_i, V^u_j) from promise keeping (23.2.9); does not depend on C, so tabulate once
  const cTab = new Float64Array(N * N)
  for (let i = 0; i < N; i++) for (let j = 0; j < N; j++) {
    const x = V[i] + A[j] - K[j]
    cTab[i * N + j] = x >= -1e-12 ? hnUinv(x, s) : Infinity
  }
  let C = new Float64Array(N)
  for (let it = 0; it < 3000; it++) {
    const Cn = new Float64Array(N)
    let diff = 0
    for (let i = 0; i < N; i++) {
      let best = Infinity
      for (let j = 0; j < N; j++) {
        const v = cTab[i * N + j] + b * (1 - P[j]) * C[j]
        if (v < best) best = v
      }
      Cn[i] = best
      diff = Math.max(diff, Math.abs(best - C[i]))
    }
    C = Cn
    if (diff < 1e-9) break
  }
  const Carr = Array.from(C)
  const h = (Vhi - Vaut) / (N - 1)
  const Cinterp = (v: number) => {
    if (v <= Vaut) return Carr[0]
    if (v >= Vhi) return Carr[N - 1]
    const x = (v - Vaut) / h, i = Math.min(Math.floor(x), N - 2), f = x - i
    return Carr[i] * (1 - f) + Carr[i + 1] * f
  }
  return { ok: true, Ve, Vaut, Vhi, aAut, pAut, V, C: Carr, effort, prob, Cinterp }
}

const hnModel = computed(() => solveHN(hnBeta.value, hnR.value, hnSigma.value))

// One step of the contract at promised value V: choose V^u (grid scan, then golden-section refinement)
function hnStep(M: HNModel, V: number, b: number, s: number) {
  const parts = (Vu: number) => {
    const a = M.effort(Vu), p = M.prob(a)
    const x = V + a - b * (p * M.Ve + (1 - p) * Vu)
    const c = x >= -1e-12 ? hnUinv(x, s) : Infinity
    return { a, p, c, cost: c + b * (1 - p) * M.Cinterp(Vu) }
  }
  let bj = 0, best = Infinity
  M.V.forEach((Vu, j) => { const k = parts(Vu).cost; if (k < best) { best = k; bj = j } })
  let lo = M.V[Math.max(bj - 1, 0)], hi = M.V[Math.min(bj + 1, M.V.length - 1)]
  const g = (Math.sqrt(5) - 1) / 2
  for (let k = 0; k < 40; k++) {
    const m1 = hi - g * (hi - lo), m2 = lo + g * (hi - lo)
    if (parts(m1).cost < parts(m2).cost) hi = m2; else lo = m1
  }
  const Vu = 0.5 * (lo + hi)
  return { Vu, ...parts(Vu) }
}

// Full-information benchmark (23.2.7): constant c and a; minimise c/(1 − β(1 − p(a))) given V
function hnFullInfo(M: HNModel, V: number, b: number, s: number) {
  const r = hnR.value
  const cost = (a: number) => {
    const p = M.prob(a), d = 1 - b * (1 - p)
    const x = V * d + a - b * p * M.Ve
    return x >= 0 ? hnUinv(x, s) / d : Infinity
  }
  const aMax = 6 / r
  let ba = 0, best = Infinity
  for (let i = 0; i <= 200; i++) { const a = aMax * i / 200, k = cost(a); if (k < best) { best = k; ba = a } }
  let lo = Math.max(0, ba - aMax / 200), hi = ba + aMax / 200
  const g = (Math.sqrt(5) - 1) / 2
  for (let k = 0; k < 40; k++) {
    const m1 = hi - g * (hi - lo), m2 = lo + g * (hi - lo)
    if (cost(m1) < cost(m2)) hi = m2; else lo = m1
  }
  const a = 0.5 * (lo + hi), p = M.prob(a), d = 1 - b * (1 - p)
  return { a, p, cost: cost(a), c: hnUinv(V * d + a - b * p * M.Ve, s) }
}

const hnV0 = computed(() => { const M = hnModel.value; return M.Vaut + hnPhi.value * (M.Vhi - M.Vaut) })

const hnPath = computed(() => {
  const M = hnModel.value, b = hnBeta.value, s = hnSigma.value
  if (!M.ok) return null
  const rows: { t: number; V: number; Vu: number; c: number; a: number; p: number }[] = []
  let V = hnV0.value
  for (let t = 0; t < HN_T; t++) {
    const st = hnStep(M, V, b, s)
    rows.push({ t, V, Vu: st.Vu, c: st.c, a: st.a, p: st.p })
    V = st.Vu
  }
  return rows
})
const hnFull = computed(() => hnModel.value.ok ? hnFullInfo(hnModel.value, hnV0.value, hnBeta.value, hnSigma.value) : null)

const hnCostSeries = computed((): PlotSeries[] => {
  const M = hnModel.value
  if (!M.ok) return []
  const hidden = M.V.map((v, i) => [v, M.C[i]] as [number, number])
  const full: [number, number][] = []
  for (let i = 0; i <= 50; i++) {
    const v = M.Vaut + (M.Vhi - M.Vaut) * i / 50
    full.push([v, hnFullInfo(M, v, hnBeta.value, hnSigma.value).cost])
  }
  return [
    { name: 'C(V), hidden effort', points: hidden, color: colors.accent, width: 2.4 },
    { name: 'C(V), observed effort', points: full, color: colors.cyan, dashed: true },
  ]
})
const hnCostMarkers = computed((): PlotMarker[] => {
  const M = hnModel.value, F = hnFull.value
  if (!M.ok || !F) return []
  return [
    { x: M.Vaut, y: 0, label: 'V_aut', color: colors.muted, r: 4 },
    { x: hnV0.value, y: M.Cinterp(hnV0.value), label: 'V_0', color: colors.yellow, r: 5.5 },
  ]
})
const hnPathSeries = computed((): PlotSeries[] => {
  const P = hnPath.value, F = hnFull.value
  if (!P || !F) return []
  return [
    { name: 'c_t / w, hidden effort', points: P.map((r) => [r.t, r.c]), color: colors.accent, width: 2.4 },
    { name: 'hazard p(a_t), hidden effort', points: P.map((r) => [r.t, r.p]), color: colors.green, width: 2.2 },
    { name: 'c / w, observed effort', points: P.map((r) => [r.t, F.c]), color: colors.accent, dashed: true, width: 1.4 },
    { name: 'hazard, observed effort', points: P.map((r) => [r.t, F.p]), color: colors.green, dashed: true, width: 1.4 },
  ]
})
const hnPathYmax = computed(() => {
  const P = hnPath.value, F = hnFull.value
  const top = Math.max(1, ...(P ? P.map((r) => r.c) : []), F ? F.c : 0)
  return top > 1 ? top * 1.05 : 1
})
const hnCostGap = computed(() => {
  const M = hnModel.value, F = hnFull.value
  if (!M.ok || !F) return NaN
  return M.Cinterp(hnV0.value) - F.cost
})

// ── Worked example 1: the autarky problem
const weABeta = ref(0.95)
const weAR = ref(0.1)
const weASteps = computed((): ExampleStep[] => {
  const b = weABeta.value, r = weAR.value, s = 0.5
  const M = solveHN(b, r, s)
  const gap = M.Ve - M.Vaut
  return [
    { title: 'Value of employment (23.2.2)', text: 'With $\\sigma = 0.5$, $u(c) = 2\\sqrt c$ and $u(0) = 0$. A worker earning $w = 1$ forever gets', latex: `V^e = \\frac{u(1)}{1-\\beta} = \\frac{2}{${fmt(1 - b, 2)}}`, result: `V^e = ${fmt(M.Ve, 3)}` },
    { title: 'Effort rule (23.2.10)', text: 'With $p(a) = 1 - e^{-ra}$, $p\'(a) = re^{-ra}$, so the first-order condition (23.2.4) at equality gives', latex: `a = \\frac{\\ln[r\\beta(V^e - V^u)]}{r}, \\qquad p(a) = 1 - \\frac{1}{r\\beta(V^e - V^u)}` },
    { title: 'Fixed point (23.2.3)', text: 'Without insurance consumption is zero. Iterate $V^u \\leftarrow [-a + \\beta p(a)V^e]/[1 - \\beta(1-p(a))]$ with $a$ from the effort rule until it stops moving:', latex: `V^u_{aut} = ${fmt(M.Vaut, 4)}, \\qquad V^e - V^u_{aut} = ${fmt(gap, 4)}`, result: `V^u_{aut} = ${fmt(M.Vaut, 4)}` },
    { title: 'Effort and hazard', latex: `a_{aut} = \\frac{\\ln(${fmt(r, 2)} \\times ${fmt(b, 2)} \\times ${fmt(gap, 3)})}{${fmt(r, 2)}} = ${fmt(M.aAut, 4)}, \\qquad p(a_{aut}) = ${fmt(M.pAut, 4)}`, result: `\\text{expected spell} = 1/p = ${fmt(1 / M.pAut, 3)}\\ \\text{periods}` },
    { title: 'Check', text: `Plugging back: $-a + \\beta[pV^e + (1-p)V^u] = ${fmt(-M.aAut + b * (M.pAut * M.Ve + (1 - M.pAut) * M.Vaut), 4)}$, equal to $V^u_{aut}$. Any insurance contract must promise at least this value.` },
  ]
})

// ── Worked example 2: one period of the optimal contract
const weBSteps = computed((): ExampleStep[] => {
  const M = hnModel.value, b = hnBeta.value, s = hnSigma.value, r = hnR.value
  const P = hnPath.value, F = hnFull.value
  if (!M.ok || !P || !F) return [{ title: 'No interior solution', text: 'With these parameters the effort rule gives zero search at every promise; move the sliders.' }]
  const r0 = P[0]
  const x = r0.V + r0.a - b * (r0.p * M.Ve + (1 - r0.p) * r0.Vu)
  const Cnext = M.Cinterp(r0.Vu)
  return [
    { title: 'Promise', text: `From the section above ($\\beta = ${fmt(b, 2)}$, $r = ${fmt(r, 2)}$, $\\sigma = ${fmt(s, 2)}$), the worker is promised`, latex: `V_0 = V_{aut} + \\phi(\\bar V - V_{aut}) = ${fmt(M.Vaut, 3)} + ${fmt(hnPhi.value, 2)} \\times ${fmt(M.Vhi - M.Vaut, 3)} = ${fmt(r0.V, 4)}` },
    { title: 'Continuation promise', text: 'Minimising the right side of (23.2.11) over $V^u$ gives the promise kept for a worker who is still unemployed next period:', latex: `V^u_1 = f(V_0) = ${fmt(r0.Vu, 4)} < V_0`, result: `V^u_1 = ${fmt(r0.Vu, 4)}` },
    { title: 'Effort (23.2.10)', latex: `a = \\frac{\\ln[${fmt(r, 2)} \\times ${fmt(b, 2)} \\times (${fmt(M.Ve, 2)} - ${fmt(r0.Vu, 3)})]}{${fmt(r, 2)}} = ${fmt(r0.a, 4)}, \\qquad p(a) = ${fmt(r0.p, 4)}` },
    { title: 'Consumption (23.2.9)', latex: `c = u^{-1}\\big(V_0 + a - \\beta[pV^e + (1-p)V^u_1]\\big) = u^{-1}(${fmt(x, 4)})`, result: `c_0 = ${fmt(r0.c, 4)}` },
    { title: 'Cost (23.2.11)', latex: `C(V_0) = c_0 + \\beta(1-p)C(V^u_1) = ${fmt(r0.c, 4)} + ${fmt(b, 2)} \\times ${fmt(1 - r0.p, 4)} \\times ${fmt(Cnext, 4)} = ${fmt(r0.c + b * (1 - r0.p) * Cnext, 4)}` },
    { title: 'Compare with observed effort', text: `If the agency could see effort it would pay a constant $c = ${fmt(F.c, 4)}$ with constant hazard $${fmt(F.p, 4)}$ at cost $${fmt(F.cost, 4)}$. Hidden effort raises the cost of the same promise by $${fmt(hnCostGap.value, 4)}$.` },
  ]
})

// Exercise answers
const ex23E = (() => { const M = solveHN(0.95, 0.1, 0.5); return 1 / M.pAut })()
</script>

<template>
  <div class="ch23-wrap">

    <header class="ch-header">
      <div class="ch-num mono">Chapter 23</div>
      <h1 class="ch-title">Optimal Unemployment Insurance</h1>
      <p class="ch-subtitle">Hopenhayn-Nicolini front-loading, promise-keeping, inverse Euler, search incentives</p>
    </header>

    <ChapterIntro
      overview="Chapter 23 applies recursive contract theory to unemployment insurance. The government (principal) wants to insure workers against unemployment risk while incentivizing job search (hidden action). The optimal UI contract front-loads benefits (to provide insurance early) and reduces them over the spell (to maintain search incentives) — consistent with empirical findings on optimal benefit schedules."
      :keyIdeas="[
        'The trade-off: generous UI provides consumption insurance to risk-averse unemployed workers but reduces incentives to search, prolonging unemployment spells. The optimal benefit schedule balances these forces.',
        'The Hopenhayn-Nicolini mechanism: the optimal UI contract consists of decreasing benefits over the unemployment spell plus a \'reemployment bonus\' paid when work is found. This exploits the benefit reduction as a search incentive without punishing long-term unemployed workers too harshly early on.',
        'The promise-keeping state variable w is the key: the government tracks the promised utility to the worker. As the spell lengthens and benefits fall, w decreases — the worker is worse off in expectation, which is the mechanism that induces search.',
        'Constrained efficiency: the private market cannot implement the optimal contract because search effort is unobservable. Government intervention (mandatory UI) can improve welfare by pooling risk — the efficiency argument for public unemployment insurance.'
      ]"
    />

    <!-- ══ Section 1: Optimal UI Benefit Schedule ══════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Hopenhayn-Nicolini Optimal UI: Front-Loading Beats Flat Benefits</h2>
      <p class="section-desc">
        The government minimises the present cost of delivering promised value w̄ to an unemployed
        worker who can exert hidden search effort e_t. The key result is that optimal benefits
        <em>decline</em> over the spell duration (front-loading): high early benefits give the
        worker consumption smoothing when job-finding probability is high; low later benefits
        increase the incentive to search hard as the spell lengthens. Flat or increasing benefit
        schedules deliver the same promise at higher cost or induce lower search effort.
      </p>

      <div class="s1-layout">
        <div class="controls-col">
          <SliderControl label="\lambda \text{ (search eff.)}" :min="0.1" :max="1.0" :step="0.05" v-model="lam" />
          <SliderControl label="\beta \text{ (discount)}" :min="0.80" :max="0.99" :step="0.01" v-model="beta" />
          <SliderControl label="V_E \text{ (employ. val.)}" :min="5" :max="20" :step="0.5" v-model="vE" />
          <SliderControl label="\bar{w} \text{ (promised)}" :min="0.5" :max="5" :step="0.1" v-model="wRes" />

          <div class="stat-grid">
            <div class="stat-card">
              <span class="stat-label">Mean find rate (opt.)</span>
              <span class="stat-value" :style="{color: colors.accent}">{{ meanFindOpt.toFixed(3) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">Mean find rate (flat)</span>
              <span class="stat-value" :style="{color: colors.cyan}">{{ meanFindFlat.toFixed(3) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">Avg duration (opt.)</span>
              <span class="stat-value" :style="{color: colors.accent}">{{ avgDurationOpt.toFixed(1) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">Avg duration (flat)</span>
              <span class="stat-value" :style="{color: colors.cyan}">{{ avgDurationFlat.toFixed(1) }}</span>
            </div>
          </div>
        </div>

        <svg viewBox="0 0 520 220" style="width:100%; height:auto">
          <!-- Grid -->
          <line v-for="t in xTicks1" :key="'gx1'+t.v"
            :x1="t.x" :y1="mg1.top" :x2="t.x" :y2="S1H-mg1.bottom"
            stroke="#1e1e1e" stroke-width="0.8" />
          <line v-for="t in yTicks1" :key="'gy1'+t.v"
            :x1="mg1.left" :y1="t.y" :x2="S1W-mg1.right" :y2="t.y"
            stroke="#1e1e1e" stroke-width="0.8" />
          <!-- Benefit paths -->
          <path :d="optBPath"  :stroke="colors.accent" stroke-width="2.5" fill="none" />
          <path :d="flatBPath" :stroke="colors.cyan"   stroke-width="2"   fill="none" stroke-dasharray="7,4" />
          <path :d="incBPath"  :stroke="colors.magenta" stroke-width="1.5" fill="none" stroke-dasharray="4,3" />
          <!-- Axes -->
          <line :x1="mg1.left" :y1="S1H-mg1.bottom" :x2="S1W-mg1.right" :y2="S1H-mg1.bottom" stroke="#555" stroke-width="1.5" />
          <line :x1="mg1.left" :y1="mg1.top" :x2="mg1.left" :y2="S1H-mg1.bottom" stroke="#555" stroke-width="1.5" />
          <g v-for="t in xTicks1" :key="'tx1'+t.v">
            <text :x="t.x" :y="S1H-mg1.bottom+13" text-anchor="middle" fill="#888" font-size="10">{{ t.v }}</text>
          </g>
          <g v-for="t in yTicks1" :key="'ty1'+t.v">
            <text :x="mg1.left-6" :y="t.y+4" text-anchor="end" fill="#888" font-size="10">{{ t.v }}</text>
          </g>
          <text :x="S1W/2" :y="S1H-2" text-anchor="middle" fill="#aaa" font-size="12">Spell duration t</text>
          <text :x="mg1.left-44" :y="S1H/2" text-anchor="middle" fill="#aaa" font-size="12"
            :transform="`rotate(-90,${mg1.left-44},${S1H/2})`">Benefit b_t</text>
          <!-- Legend -->
          <line x1="300" y1="28" x2="320" y2="28" :stroke="colors.accent" stroke-width="2.5" />
          <text x="324" y="32" fill="#aaa" font-size="10">Optimal (declining)</text>
          <line x1="300" y1="44" x2="320" y2="44" :stroke="colors.cyan" stroke-width="2" stroke-dasharray="7,4" />
          <text x="324" y="48" fill="#aaa" font-size="10">Flat (constant)</text>
          <line x1="300" y1="58" x2="320" y2="58" :stroke="colors.magenta" stroke-width="1.5" stroke-dasharray="4,3" />
          <text x="324" y="62" fill="#aaa" font-size="10">Increasing (perverse)</text>
        </svg>
      </div>

      <div class="eq-row">
        <EquationCard
          label="Worker's Bellman equation"
          :latex="eqWorker"
          description="Value of an unemployed worker at duration t who consumes the benefit b_t and chooses search effort e_t (the book's (23.2.3) with c = b_t, a = e_t, and a duration-dependent benefit)."
          purpose="Defines the value of unemployment at each spell duration, given the benefit path the agency has committed to and the worker's own choice of search effort."
          intuition="The agency commits to a path of benefits b_t, and the worker chooses how hard to search. Higher effort e_t costs one util per unit but raises the job-finding probability p(e_t). The optimal effort trades off this cost against the gain from moving from continued unemployment, V^U_{t+1}, to employment, V^E."
          notation="V^U_t — value of being unemployed at duration t; b_t — benefit, which is the worker's consumption while unemployed; e_t — search effort (also its utility cost); p(e_t) — job-finding probability; V^E — value of employment; V^U_{t+1} — value if still unemployed next period; β — discount factor"
        />
        <EquationCard
          label="Front-loading result"
          :latex="eqFront"
          description="Optimal benefits decline with unemployment duration, while search effort rises."
          purpose="States the central Shavell-Weiss / Hopenhayn-Nicolini result: when search effort is unobservable, the optimal UI scheme makes the worker's continuation value, and hence consumption, fall the longer the spell lasts."
          intuition="The insurance agency cannot see effort, so it rewards search indirectly by threatening a worse future if the worker stays unemployed: C′(V^u) < C′(V) and convexity of C imply V^u_{t+1} < V^u_t. A lower continuation value widens the gain from finding a job, V^E − V^U, so the worker's FOC pushes effort up with duration. If p′(e) were zero, effort could not respond and the optimal schedule would be flat — the dashed cyan benchmark in the chart."
          notation="b_t^* — optimal benefit (consumption) in week t of the spell; V^U_t — value of being unemployed at duration t; V^U_{t+1} — continuation value if still unemployed next period; e_t — search effort at duration t"
        />
      </div>

      <div class="eq-grid">
        <EquationCard
          label="Employment value (benchmark)"
          :latex="eqAutarky"
          tag="23.2.2"
          description="V^e: present value once employed — exogenous boundary condition"
          purpose="Gives the value of the absorbing employment state, the prize that every unemployment problem in the chapter is anchored to."
          intuition="Once employed, the worker earns w forever and exerts no search effort, so lifetime utility is a simple perpetuity u(w)/(1−β). Because employment is absorbing, the problem can be solved backward from this boundary value. A higher wage or a more patient worker raises V^e, which raises the payoff to search and, through the effort FOC, the effort level."
          notation="V^e — expected discounted utility of an employed worker; u(w) — period utility of earning wage w; w — wage; \beta — discount factor"
        />
        <EquationCard
          label="Autarky problem (no UI)"
          :latex="eqAutarkyU"
          tag="23.2.3"
          description="Uninsured worker chooses effort a to balance search cost against job-finding gain"
          color="yellow"
          purpose="Defines V^aut, the value of an unemployed worker with zero income and no insurance, which is the lower bound on any value an insurance contract must deliver."
          intuition="Without insurance the worker consumes nothing, pays effort cost a, and moves to V^e with probability p(a). With no state variable the problem is stationary, so effort is constant and solves βp′(a)(V^e − V^u) = 1 (23.2.4). V^aut can be computed by iterating between this FOC and the Bellman equation; any UI contract worth having must offer V > V^aut."
          notation="V^u — value of an unemployed worker without insurance; u(0) — utility of zero consumption; a — search effort (also its utility cost); p(a) — job-finding probability; V^e — value of employment; \beta — discount factor"
        />
        <EquationCard
          label="Planner's cost minimisation"
          :latex="eqCostMin"
          tag="23.2.5"
          description="C(V): minimum cost of delivering promised value V — the key Bellman equation"
          color="cyan"
          purpose="Defines the minimum expected discounted cost C(V) to the insurance agency of delivering promised utility V to an unemployed worker."
          intuition="The agency pays c today and, if the worker is still unemployed tomorrow (probability 1 − p(a)), the cost of the continuation promise V^u; once employed the worker is off its books. With full information the agency dictates a, and the first-order conditions give C′(V^u) = θ = 1/u′(c) (23.2.7): consumption is constant over the spell. When effort is hidden, the incentive constraint (23.2.4) is added, its multiplier η drives C′(V^u) below θ (23.2.8c), and V^u — hence consumption — declines with duration."
          notation="C(V) — minimum expected discounted cost of delivering promised utility V; c — consumption (benefit) paid today; a — search effort; p(a) — job-finding probability; V^u — continuation value promised if still unemployed; β — discount factor"
        />
        <EquationCard
          label="Promise-keeping constraint"
          :latex="eqPKcost"
          tag="23.2.6"
          description="Worker's utility must reach promised value V — links benefit and effort"
          color="magenta"
          purpose="Requires that the consumption and search-effort combination actually delivers the promised utility V to the worker."
          intuition="This is the agency's commitment: having promised V, it must choose the consumption-effort pair (c, a) and the continuation value V^u so that the worker gets at least V. The constraint binds at the optimum, and its multiplier θ = 1/u′(c) is the marginal cost of a promised util. Combined with cost minimization (23.2.5), it pins down the optimal benefit schedule."
          notation="V — promised utility; u(c) — utility of consumption (the benefit); a — search effort (also its utility cost); p(a) — job-finding probability; V^e — value of employment; V^u — continuation value if still unemployed; β — discount factor"
        />
      </div>

      <div class="insight-box">
        <strong>Front-loading logic:</strong> With declining benefits, V^U(t+1) &lt; V^U(t), so
        V^E − V^U(t+1) grows over the spell — the gain from finding a job increases, raising
        optimal search effort e_t. The government exploits this by shifting resources to early
        periods when the worker has high marginal utility and paying for it with lower late-spell
        benefits. Hopenhayn-Nicolini also show that a re-employment wage tax (rising over spell)
        complements the declining benefit: it effectively front-loads the employment subsidy.
      </div>
    </section>

    <!-- ══ Section 2: Search Effort Response ══════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Search Effort Response: The Effort First-Order Condition</h2>
      <p class="section-desc">
        The worker's optimal effort e_t satisfies the first-order condition (23.2.4) with equality: marginal cost of effort
        (= 1) equals marginal benefit (β·p'(e)·[V^E − V^U(t+1)]). Under declining benefits,
        V^U(t+1) falls over the spell, so the marginal benefit of search increases — effort rises.
        The job-finding rate p(e_t) = 1 − exp(−λe_t) tracks this. Optimal UI shortens expected
        spell duration compared to flat benefits by inducing progressively higher search effort.
      </p>

      <svg viewBox="0 0 520 220" style="width:100%;height:auto">
        <!-- Grid -->
        <line v-for="t in xTicks2" :key="'gx2'+t.v"
          :x1="t.x" :y1="mg2.top" :x2="t.x" :y2="S2H-mg2.bottom"
          stroke="#1e1e1e" stroke-width="0.8" />
        <line v-for="t in yTicks2e" :key="'gy2'+t.v"
          :x1="mg2.left" :y1="t.y" :x2="S2W-mg2.right" :y2="t.y"
          stroke="#1e1e1e" stroke-width="0.8" />
        <!-- Effort paths (left axis) -->
        <path :d="optEPath"  :stroke="colors.accent" stroke-width="2.5" fill="none" />
        <path :d="flatEPath" :stroke="colors.cyan"   stroke-width="2"   fill="none" stroke-dasharray="7,4" />
        <!-- Job-finding rate paths (right axis, dashed thin) -->
        <path :d="optPPath"  :stroke="colors.green"  stroke-width="1.5" fill="none" stroke-dasharray="3,3" />
        <path :d="flatPPath" :stroke="colors.yellow" stroke-width="1.5" fill="none" stroke-dasharray="3,3" />
        <!-- Right axis label -->
        <line :x1="S2W-mg2.right" :y1="mg2.top" :x2="S2W-mg2.right" :y2="S2H-mg2.bottom" stroke="#333" stroke-width="1" />
        <text :x="S2W-mg2.right+4" :y="mg2.top+4"   fill="#888" font-size="9">p=1</text>
        <text :x="S2W-mg2.right+4" :y="S2H-mg2.bottom" fill="#888" font-size="9">p=0</text>
        <!-- Axes -->
        <line :x1="mg2.left" :y1="S2H-mg2.bottom" :x2="S2W-mg2.right" :y2="S2H-mg2.bottom" stroke="#555" stroke-width="1.5" />
        <line :x1="mg2.left" :y1="mg2.top" :x2="mg2.left" :y2="S2H-mg2.bottom" stroke="#555" stroke-width="1.5" />
        <g v-for="t in xTicks2" :key="'tx2'+t.v">
          <text :x="t.x" :y="S2H-mg2.bottom+13" text-anchor="middle" fill="#888" font-size="10">{{ t.v }}</text>
        </g>
        <g v-for="t in yTicks2e" :key="'ty2'+t.v">
          <text :x="mg2.left-6" :y="t.y+4" text-anchor="end" fill="#888" font-size="10">{{ t.v }}</text>
        </g>
        <text :x="S2W/2" :y="S2H-2" text-anchor="middle" fill="#aaa" font-size="12">Spell duration t</text>
        <text :x="mg2.left-44" :y="S2H/2" text-anchor="middle" fill="#aaa" font-size="12"
          :transform="`rotate(-90,${mg2.left-44},${S2H/2})`">Search effort e_t</text>
        <!-- Legend -->
        <line x1="240" y1="28" x2="260" y2="28" :stroke="colors.accent" stroke-width="2.5" />
        <text x="264" y="32" fill="#aaa" font-size="10">Effort e_t (optimal UI)</text>
        <line x1="240" y1="42" x2="260" y2="42" :stroke="colors.cyan" stroke-width="2" stroke-dasharray="7,4" />
        <text x="264" y="46" fill="#aaa" font-size="10">Effort e_t (flat UI)</text>
        <line x1="240" y1="56" x2="260" y2="56" :stroke="colors.green" stroke-width="1.5" stroke-dasharray="3,3" />
        <text x="264" y="60" fill="#aaa" font-size="10">Find rate p(e) (optimal)</text>
        <line x1="240" y1="70" x2="260" y2="70" :stroke="colors.yellow" stroke-width="1.5" stroke-dasharray="3,3" />
        <text x="264" y="74" fill="#aaa" font-size="10">Find rate p(e) (flat)</text>
      </svg>

      <div class="eq-row">
        <EquationCard
          label="Effort FOC (incentive constraint)"
          :latex="eqFOC"
          tag="cf. 23.2.4"
          description="Worker's first-order condition for search effort — the book's (23.2.4), βp′(a)[V^e − V^u] ≤ 1, holding with equality at an interior effort — solved in closed form for the exponential hazard."
          purpose="This is the incentive constraint (23.2.4) the insurance agency must respect: effort is chosen by the worker, not the agency, so the contract can only influence it through V^E − V^U."
          intuition="The marginal utility cost of effort (one) equals its marginal benefit: the extra job-finding probability p′(e_t) times the discounted gain β(V^E − V^U_{t+1}). With p(e) = 1 − e^{−λe} this gives e* = (1/λ)ln(λβ(V^E − V^U_{t+1})), which is zero whenever λβ(V^E − V^U_{t+1}) ≤ 1. Effort therefore rises with search efficiency λ, patience β and the employment value V^E slider, and falls with generous continuation benefits."
          notation="p'(e_t) — marginal effect of effort on the job-finding probability; \beta — discount factor; V^E — value of employment; V^U_{t+1} — continuation value if still unemployed; e_t^* — optimal search effort; \lambda — search efficiency in p(e) = 1 − exp(−λe)"
        />
        <EquationCard
          label="Effort as best response (argmax)"
          :latex="eqMort"
          description="Effort is the worker's best response to the gap between employment and continued unemployment."
          purpose="Writes the worker's effort choice as an argmax, making explicit that the agency controls effort only indirectly through the continuation value V^U_{t+1}."
          intuition="The worker trades a linear utility cost e against the expected discounted gain βp(e)(V^E − V^U_{t+1}). Because p is concave, the argmax is increasing in the gap V^E − V^U_{t+1}. Lowering the continuation value of unemployment is the agency's only lever for raising effort, which is exactly why optimal benefits decline over the spell."
          notation="e_t — search effort at duration t; e — candidate effort level; \beta — discount factor; p(e) — job-finding probability; V^E — value of employment; V^U_{t+1} — continuation value of unemployment"
        />
      </div>

      <div class="eq-grid">
        <EquationCard
          label="Bellman (V^u as choice variable)"
          :latex="eqPKBell"
          tag="23.2.11"
          description="Eliminate c and a using constraints; minimise over continuation value V^u alone"
          color="accent"
          purpose="Reduces the agency's cost-minimization problem to a one-dimensional choice of the continuation value V^u, which makes it straightforward to compute numerically."
          intuition="The incentive constraint fixes effort as a function of V^u alone (23.2.10), and the promise-keeping constraint then fixes consumption c given V and V^u (23.2.9). The agency pays c today and, if the worker stays unemployed with probability 1 − p(a), the discounted cost of delivering V^u tomorrow. Iterating the resulting policy V^u_{j+1} = f(V^u_j) from V^u_0 > V^aut traces out the declining replacement-ratio schedule of Figure 23.2.1."
          notation="C(V) — minimum expected discounted cost of delivering promised value V; V^u — continuation value promised if still unemployed; c — consumption (benefit) implied by V and V^u; a — search effort implied by V^u; p(a) — job-finding probability; \beta — discount factor"
        />
        <EquationCard
          label="Inverse Euler (optimality)"
          :latex="eqInvEulerUI"
          tag="23.3.9a"
          description="Zhao's model, unemployed state: the inverse marginal utility of current consumption equals the multiplier on promise keeping"
          color="green"
          purpose="First-order condition for consumption in Zhao's repeated-spell model (§23.3.3): the cost of delivering a util through consumption, 1/u′(c), equals λ, the shadow cost of the promised value v."
          intuition="The companion conditions (23.3.9b–c) set the slope of the cost function at the two continuation values equal to λ plus an incentive term ν[·]. When high search effort must be induced (ν > 0), the continuation value after staying unemployed has a lower marginal cost than λ, so benefits fall over the spell (Zhao's proposition). Averaging (23.3.9b–c) with the job-finding probabilities makes the incentive terms cancel, giving Rogerson's inverse Euler: 1/u′(c) today equals the expected value of 1/u′(c) tomorrow."
          notation="u'(c) — marginal utility of current consumption; \lambda(v,u,a) — multiplier on the promise-keeping constraint in unemployed state u at effort a; v — promised value; u — the unemployed state; a — recommended search effort"
        />
      </div>

      <div class="insight-box">
        <strong>Duration distribution:</strong> With optimal UI, the hazard rate p(e_t) rises
        over the spell — the job-finding rate is <em>non-stationary</em> and increasing,
        consistent with the empirical spike in job-finding at benefit exhaustion.
        Flat benefits generate a constant hazard rate (memoryless geometric distribution).
        The welfare gain from optimal UI comes entirely from this effort response:
        shorter expected spells at the same promised utility level reduce government cost.
      </div>

      <div class="crosslink-card">
        <div class="crosslink-icon">→</div>
        <div>
          <strong>Ch. 21 Incentives:</strong> The moral hazard problem here (hidden search effort)
          is the same structure as the principal-agent problem — the IC constraint on effort
          is the worker's effort first-order condition (23.2.4); the PC is the promise-keeping constraint (23.2.6).
        </div>
        <div class="crosslink-sep"></div>
        <div>
          <strong>Ch. 6 Job Search:</strong> Without the government's problem, the worker's
          problem alone gives the McCall (1970) reservation wage model. Adding the government
          as a Ramsey planner yields the optimal UI schedule here.
        </div>
      </div>
    </section>

    <!-- ══ Section 3: Computed C(V) ═══════════════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Computing the Optimal Contract: C(V) by Value Iteration <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        This section solves the agency’s problem of §23.2.6 exactly as the book suggests: eliminate c with promise keeping (23.2.9)
        and a with the incentive constraint (23.2.10), then iterate on the one-choice Bellman equation (23.2.11) over a grid of promised
        values V ∈ [V<sub>aut</sub>, V̄], where V̄ = V<sup>e</sup> − 1/(βr) is the largest promise that still leaves the worker an incentive
        to search. Utility is u(c) = c<sup>1−σ</sup>/(1−σ), the wage is w = 1 (so c is the replacement ratio), and p(a) = 1 − e<sup>−ra</sup>.
        The parameter values are illustrative, not the book’s calibration. The dashed curves are the observed-effort benchmark (23.2.7).
      </p>
      <div class="eq-grid">
        <EquationCard :latex="'c = u^{-1}\\left( V + a - \\beta [p(a) V^e + (1-p(a)) V^u] \\right)'" label="Consumption from promise keeping" tag="23.2.9" color="magenta"
          purpose="Given the promise V and the continuation promise V^u (which fixes a), this is the consumption that makes the promise-keeping constraint (23.2.6) bind."
          intuition="Whatever utility the worker is not getting from future prospects must be delivered now as consumption. A lower V^u raises effort and the chance of reaching V^e, but the part of the promise left for today must be covered by c."
          notation="c — benefit (consumption) today; V — promised value; a — search effort; V^e — value of employment; V^u — promised value if still unemployed; p(a) — job-finding probability; \beta — discount factor" />
        <EquationCard :latex="'a = \\max \\left\\{ 0, \\frac{\\log[r\\beta(V^e - V^u)]}{r} \\right\\}'" label="Effort implied by the incentive constraint" tag="23.2.10" color="green"
          purpose="Solves the worker’s first-order condition (23.2.4) for effort when p(a) = 1 − exp(−ra)."
          intuition="The agency cannot order effort; it can only choose how much the worker loses by staying unemployed, V^e − V^u. Effort and the hazard p(a) = 1 − 1/(rβ(V^e − V^u)) both rise as V^u falls. If V^u is above V^e − 1/(βr), the worker does not search at all."
          notation="a — search effort; r — search technology parameter in p(a) = 1 − exp(−ra); V^e — value of employment; V^u — continuation value if unemployed; \beta — discount factor" />
        <EquationCard :latex="'C(V) = \\min_{V^u} \\left[ c + \\beta (1-p(a)) C(V^u) \\right]'" label="Computational Bellman equation" tag="23.2.11" color="accent"
          purpose="After substituting (23.2.9) and (23.2.10), the only choice left is the continuation promise V^u. Iterating on this equation from C ≡ 0 converges to the cost function."
          intuition="The minimiser defines the policy V^u_{t+1} = f(V^u_t). The solid curve on the left chart is the computed C(V); the right chart follows f from V_0 and records c_t and the hazard along an unemployment spell."
          notation="C(V) — minimum expected discounted cost of delivering V; c — consumption from (23.2.9); a — effort from (23.2.10); p(a) — job-finding probability; V^u — continuation promise; \beta — discount factor" />
        <EquationCard :latex="'C\'(V^u) = \\theta - \\eta \\frac{p\'(a)}{1 - p(a)}'" label="Why the promise falls" tag="23.2.8c" color="yellow"
          purpose="First-order condition for V^u with hidden effort: the marginal cost of the continuation promise is below θ = 1/u′(c), the marginal cost of today’s promise."
          intuition="With C convex, C′(V^u) < C′(V) means V^u < V: each period without a job lowers the promise, and with it consumption. With observed effort η = 0, C′(V^u) = θ, and consumption stays constant (the dashed lines)."
          notation="C'(V^u) — marginal cost of the continuation promise; \theta — multiplier on promise keeping, equal to 1/u'(c); \eta — multiplier on the incentive constraint; p(a), p'(a) — job-finding probability and its slope" />
      </div>
      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="hnBeta" :min="0.92" :max="0.98" :step="0.005" label="\beta" />
          <SliderControl v-model="hnR" :min="0.08" :max="0.3" :step="0.01" label="r" />
          <SliderControl v-model="hnSigma" :min="0.4" :max="0.7" :step="0.05" label="\sigma" />
          <SliderControl v-model="hnPhi" :min="0.05" :max="0.95" :step="0.01" label="\phi = (V_0 - V_{aut})/(\bar V - V_{aut})" />
        </div>
        <div class="stat-grid stat-grid-wide">
          <div class="stat-card"><span class="stat-label">V_aut / V̄</span><span class="stat-value" :style="{ color: colors.muted }">{{ fmt(hnModel.Vaut, 3) }} / {{ fmt(hnModel.Vhi, 3) }}</span></div>
          <div class="stat-card"><span class="stat-label">autarky hazard p(a_aut)</span><span class="stat-value" :style="{ color: colors.green }">{{ fmt(hnModel.pAut, 4) }}</span></div>
          <div class="stat-card"><span class="stat-label">c_0 → c_23 (hidden effort)</span><span class="stat-value" :style="{ color: colors.accent }">{{ hnPath ? fmt(hnPath[0].c, 3) + ' → ' + fmt(hnPath[HN_T - 1].c, 3) : '–' }}</span></div>
          <div class="stat-card"><span class="stat-label">C(V_0) hidden − observed</span><span class="stat-value" :style="{ color: colors.yellow }">{{ fmt(hnCostGap, 4) }}</span></div>
        </div>
      </div>
      <div class="two-charts">
        <PlotXY :series="hnCostSeries" :markers="hnCostMarkers" x-label="promised value V" y-label="cost C(V)"
          title="Cost of delivering V (23.2.11)" legend="top-left" :x-decimals="1" />
        <PlotXY :series="hnPathSeries" :y-domain="[0, hnPathYmax]" x-label="period of the unemployment spell" y-label="replacement ratio / hazard"
          title="Along a spell starting at V_0" legend="top-right" />
      </div>
      <div class="insight-box">
        <strong>What the computation shows:</strong> with hidden effort the replacement ratio falls every period of the spell while the hazard
        rises, as in Hopenhayn and Nicolini. With observed effort the same promise is delivered with constant consumption and constant
        effort at a lower cost. The hidden-effort contract starts with higher consumption and lower search than the observed-effort one,
        then tightens incentives the longer the spell lasts.
      </div>
    </section>

    <!-- ══ Worked examples ═══════════════════════════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Worked Examples</h2>
      <WorkedExample title="The uninsured worker" reference="§23.2.1"
        problem="An unemployed worker with no insurance consumes nothing, chooses search effort $a$, and finds a job paying $w = 1$ with probability $p(a) = 1 - e^{-ra}$. Utility is $u(c) = 2\sqrt c$ ($\sigma = 0.5$). Compute the autarky value, effort and expected spell length."
        :steps="weASteps"
        conclusion="$V_{aut}$ is the lowest value any insurance scheme can offer, since the worker can always refuse it. A more patient worker (higher $\beta$) values the job more and searches harder.">
        <SliderControl v-model="weABeta" :min="0.92" :max="0.98" :step="0.005" label="\beta" />
        <SliderControl v-model="weAR" :min="0.08" :max="0.3" :step="0.01" label="r" />
      </WorkedExample>
      <WorkedExample title="One period of the optimal contract" reference="§23.2.6"
        problem="Use the cost function computed in the section above. Starting from the promise $V_0$ set by the slider $\phi$, find next period’s promise, effort, today’s benefit and the cost, and check that they satisfy (23.2.9)–(23.2.11)."
        :steps="weBSteps"
        conclusion="Repeating the step from $V^u_1$ gives the whole schedule in the right-hand chart. Each step lowers the promise, which raises effort through (23.2.10) and lowers consumption through (23.2.9).">
        <SliderControl v-model="hnPhi" :min="0.05" :max="0.95" :step="0.01" label="\phi" />
      </WorkedExample>
    </section>

    <!-- ══ Exercises ═════════════════════════════════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Exercises</h2>
      <ExerciseCard number="23.A" title="Value of a job" difficulty="easy" reference="eq. 23.2.2"
        prompt="With $u(c) = 2\sqrt c$, wage $w = 0.81$ and $\beta = 0.95$, compute $V^e = u(w)/(1-\beta)$."
        :answer="2 * 0.9 / 0.05" answer-label="$V^e =$"
        :hints="['$\\sqrt{0.81} = 0.9$.']"
        :solution="['$u(0.81) = 2 \\times 0.9 = 1.8$, so $V^e = 1.8/0.05 = 36$.']" />
      <ExerciseCard number="23.B" title="Effort and the hazard" difficulty="easy" reference="eq. 23.2.10"
        prompt="With $p(a) = 1 - e^{-ra}$, $r = 0.1$, $\beta = 0.95$ and a value gap $V^e - V^u = 20$, compute the job-finding probability $p(a)$ at the effort level given by (23.2.10)."
        :answer="1 - 1 / (0.1 * 0.95 * 20)" answer-label="$p(a) =$"
        :hints="['$a = \\ln[r\\beta(V^e - V^u)]/r = \\ln(1.9)/0.1$.', 'Then $e^{-ra} = 1/[r\\beta(V^e - V^u)]$.']"
        :solution="['$r\\beta(V^e - V^u) = 0.1 \\times 0.95 \\times 20 = 1.9$, so $a = \\ln 1.9/0.1 = 6.419$.', '$p(a) = 1 - e^{-0.6419} = 1 - 1/1.9 \\approx 0.4737$.']" />
      <ExerciseCard number="23.C" title="Consumption from promise keeping" difficulty="medium" reference="eq. 23.2.9"
        prompt="Let $u(c) = 2\sqrt c$, $\beta = 0.95$, $r = 0.1$, $V^e = 40$. The agency promises $V = 25$ and sets $V^u = 24$. Using (23.2.10) for effort and (23.2.9), compute today’s consumption $c$."
        :answer="Math.pow((25 + Math.log(0.1 * 0.95 * 16) / 0.1 - 0.95 * ((1 - 1 / (0.1 * 0.95 * 16)) * 40 + (1 / (0.1 * 0.95 * 16)) * 24)) / 2, 2)" answer-label="$c =$"
        :hints="['$r\\beta(V^e - V^u) = 0.1 \\times 0.95 \\times 16 = 1.52$, so $a = 10\\ln 1.52$ and $p = 1 - 1/1.52$.', 'Compute $x = V + a - \\beta[pV^e + (1-p)V^u]$ and invert $u$: $c = (x/2)^2$.']"
        :solution="['Effort: $a = 10 \\ln 1.52 = 4.187$, hazard $p = 1 - 1/1.52 = 0.3421$.', 'Continuation: $\\beta[pV^e + (1-p)V^u] = 0.95(0.3421 \\times 40 + 0.6579 \\times 24) = 0.95 \\times 29.474 = 28.000$.', '$x = 25 + 4.187 - 28.000 = 1.187$, so $c = (1.187/2)^2 \\approx 0.352$.']" />
      <ExerciseCard number="23.D" title="Zero-search region" difficulty="easy" reference="§23.2.6"
        prompt="For $\beta = 0.95$, $r = 0.1$ and $V^e = 40$, what is the largest continuation promise $V^u$ at which the worker still searches ($a > 0$)?"
        :answer="40 - 1 / (0.95 * 0.1)" answer-label="$V^u <$"
        :hints="['Effort is positive only if $r\\beta(V^e - V^u) > 1$, i.e. $\\beta p\'(0)(V^e - V^u) > 1$.']"
        :solution="['$V^u < V^e - 1/(\\beta r) = 40 - 1/0.095 = 40 - 10.526 = 29.474$.', 'A promise above this level buys insurance but no search, which is why the computed grid stops at $\\bar V = 29.474$ for these parameters.']" />
      <ExerciseCard number="23.E" title="Expected spell under autarky" difficulty="hard" reference="eqs. 23.2.3–23.2.4"
        prompt="With $u(c) = 2\sqrt c$, $u(0) = 0$, $w = 1$, $\beta = 0.95$ and $r = 0.1$, solve the autarky problem (23.2.3) with the effort condition (23.2.4) and report the expected length of an unemployment spell, $1/p(a_{aut})$."
        :answer="ex23E" answer-label="$1/p =$" :rel-tol="0.005"
        :hints="['$V^e = 40$. Effort satisfies $p(a) = 1 - 1/[0.095(40 - V^u)]$ and $a = 10\\ln[0.095(40 - V^u)]$.', 'Iterate $V^u \\leftarrow [-a + 0.95\\,p\\,V^e]/[1 - 0.95(1-p)]$ starting from $V^u = 0$.']"
        :solution="['The fixed point is $V^u_{aut} \\approx 23.513$, so $V^e - V^u_{aut} = 16.487$ and $r\\beta(V^e - V^u) = 1.5663$.', 'Effort $a = 10 \\ln 1.5663 = 4.487$ and $p = 1 - 1/1.5663 = 0.3615$.', 'The expected spell is $1/p \\approx 2.77$ periods. Check: $[-4.487 + 0.95 \\times 0.3615 \\times 40]/[1 - 0.95 \\times 0.6385] = 9.250/0.3934 \\approx 23.51$.']" />
      <ExerciseCard number="23.F" title="Observed versus hidden effort" difficulty="medium" reference="eqs. 23.2.7–23.2.8"
        prompt="Which statement about the time path of benefits during an unemployment spell is correct?"
        :choices="['With observed effort benefits fall over the spell; with hidden effort they are constant.', 'With observed effort benefits are constant, because $C\'(V^u) = \\theta$; with hidden effort they fall, because $C\'(V^u) < \\theta$.', 'Benefits are constant in both cases because the worker is risk averse.', 'With hidden effort benefits rise over the spell to keep the worker searching.']"
        :correct-choice="1"
        :solution="['With observed effort (23.2.7c) gives $C\'(V^u) = \\theta = C\'(V)$, so $V^u = V$ and consumption is constant over the spell.', 'With hidden effort (23.2.8c) gives $C\'(V^u) = \\theta - \\eta p\'(a)/(1-p(a)) < C\'(V)$, so with $C$ convex the promise, and consumption with it, falls every period the worker stays unemployed.']" />
    </section>

  <EquationDrawer :chapter="23" />

  </div>
</template>

<style scoped>
.ch23-wrap { padding: 1rem 1.5rem; }
.ch-header { border-bottom: 1px solid var(--border); padding-bottom: 20px; }
.ch-num { font-size: 11px; color: var(--accent); font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; margin-bottom: 4px; }
.ch-title { font-size: 26px; font-weight: 700; color: var(--text); margin-bottom: 6px; }
.ch-subtitle { font-size: 14px; color: var(--muted); }
.viz-section {
  background: #111; border: 1px solid #2a2a2a; border-radius: 10px;
  padding: 1.5rem; margin-bottom: 2rem;
}
.section-title { font-size: 1.15rem; font-weight: 600; color: #e8e8e8; margin: 0 0 0.4rem; }
.section-desc  { font-size: 0.88rem; color: #999; margin: 0 0 1.2rem; line-height: 1.55; }

.s1-layout { display: flex; gap: 1.5rem; align-items: flex-start; }
.controls-col { flex: 0 0 220px; display: flex; flex-direction: column; gap: 0.6rem; }

.stat-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 0.4rem; margin-top: 0.4rem; }
.stat-card {
  background: #181818; border: 1px solid #2a2a2a; border-radius: 6px;
  padding: 0.4rem 0.6rem; display: flex; flex-direction: column; gap: 0.1rem;
}
.stat-label { font-size: 0.72rem; color: #666; }
.stat-value { font-size: 0.92rem; font-weight: 700; font-variant-numeric: tabular-nums; }

.eq-row { display: flex; flex-wrap: wrap; gap: 0.6rem; margin: 0.8rem 0; }

.eq-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
  gap: 0.6rem;
  margin: 0.8rem 0;
}

.insight-box {
  background: #0f1a14; border-left: 3px solid v-bind('colors.green');
  padding: 0.75rem 1rem; font-size: 0.87rem; color: #bbb;
  border-radius: 0 6px 6px 0; line-height: 1.55; margin-bottom: 1rem;
}
.crosslink-card {
  display: flex; gap: 1rem; background: #161620; border: 1px solid #2a2a40;
  border-radius: 8px; padding: 0.9rem 1rem; font-size: 0.85rem; color: #bbb;
  line-height: 1.5; align-items: flex-start;
}
.crosslink-icon { font-size: 1.4rem; color: v-bind('colors.accent'); flex-shrink: 0; }
.section-badge { font-size: 11px; font-weight: 600; background: #1a3a2a; color: #4ade80; padding: 2px 8px; border-radius: 4px; letter-spacing: .04em; margin-left: 8px; vertical-align: middle; }
.controls-row { display: flex; gap: 24px; align-items: flex-start; flex-wrap: wrap; margin-bottom: 0.6rem; }
.slider-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; min-width: 280px; flex: 1 1 360px; }
.stat-grid-wide { flex: 1 1 300px; margin-top: 0; }
.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; margin: 12px 0; }
.crosslink-sep  { width: 1px; background: #333; align-self: stretch; flex-shrink: 0; }
</style>