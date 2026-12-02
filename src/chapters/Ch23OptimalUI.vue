<script setup lang="ts">
// Chapter 23: Optimal Unemployment Insurance
// One model drives every chart: Hopenhayn–Nicolini (§23.2), solved by value iteration on (23.2.9)–(23.2.11).
import { ref, computed } from 'vue'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import { colors } from '@/theme/anthropic'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import PlotXY, { type PlotSeries, type PlotMarker, type PlotRefLine } from '@/components/PlotXY.vue'
import WorkedExample, { type ExampleStep } from '@/components/WorkedExample.vue'
import ExerciseCard from '@/components/ExerciseCard.vue'
import { fmt } from '@/composables/useMath'

// ═══════════════════════════════════════════════════════════════
// THE MODEL (§23.2): u(c) = c^{1−σ}/(1−σ) (so u(0) = 0), wage w = 1, p(a) = 1 − exp(−r a).
// The agency's cost function C(V) is computed by value iteration on (23.2.11), eliminating c with
// promise keeping (23.2.9) and a with the incentive constraint (23.2.10). Two benchmarks deliver
// the same promise V: observed effort (23.2.7) and a constant benefit with the worker's own search.
// ═══════════════════════════════════════════════════════════════

const hnBeta = ref(0.95)
const hnR = ref(0.1)
const hnSigma = ref(0.5)
const hnPhi = ref(0.7)
const HN_N = 120      // grid points for V
const HN_T = 24       // periods drawn
const HN_TAIL = 150   // periods used for the expected spell length (survival is negligible after this)

function hnU(c: number, s: number): number { return Math.pow(Math.max(c, 0), 1 - s) / (1 - s) }
function hnUinv(x: number, s: number): number { return Math.pow(Math.max(x, 0) * (1 - s), 1 / (1 - s)) }

interface HNModel {
  ok: boolean
  Ve: number; Vaut: number; Vhi: number; aAut: number; pAut: number
  V: number[]; C: number[]; iters: number
  effort: (Vu: number) => number
  prob: (a: number) => number
  Cinterp: (v: number) => number
  constant: (V: number) => { a: number; p: number; c: number; cost: number }
}

function solveHN(b: number, r: number, s: number): HNModel {
  const Ve = hnU(1, s) / (1 - b)
  // (23.2.10): effort that solves the worker's first-order condition (23.2.4) given V^u
  const effort = (Vu: number) => { const g = r * b * (Ve - Vu); return g > 1 ? Math.log(g) / r : 0 }
  const prob = (a: number) => 1 - Math.exp(-r * a)
  // Constant benefit paid while unemployed: the worker's problem is stationary, V^u = V, effort from (23.2.10);
  // b solves V = u(b) − a + β[p V^e + (1 − p)V] and the agency pays b/(1 − β(1 − p)) in expectation.
  const constant = (V: number) => {
    const a = effort(V), p = prob(a), d = 1 - b * (1 - p)
    const c = hnUinv(V * d + a - b * p * Ve, s)
    return { a, p, c, cost: c / d }
  }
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
  const empty: HNModel = { ok: false, Ve, Vaut, Vhi, aAut, pAut, V: [], C: [], iters: 0, effort, prob, Cinterp: () => NaN, constant }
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
  let iters = 0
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
    iters = it + 1
    if (diff < 1e-9) break
  }
  const Carr = Array.from(C)
  // Interpolate the saving relative to the constant-benefit cost (smooth, ≥ 0) instead of C itself:
  // C is very steep near V_aut, and linear interpolation of C would overstate it between nodes.
  const D = V.map((v, i) => constant(v).cost - Carr[i])
  const h = (Vhi - Vaut) / (N - 1)
  const Cinterp = (v: number) => {
    if (v <= Vaut) return Carr[0]
    if (v >= Vhi) return Carr[N - 1]
    const x = (v - Vaut) / h, i = Math.min(Math.floor(x), N - 2), f = x - i
    return constant(v).cost - (D[i] * (1 - f) + D[i + 1] * f)
  }
  return { ok: true, Ve, Vaut, Vhi, aAut, pAut, V, C: Carr, iters, effort, prob, Cinterp, constant }
}

// One step of the hidden-effort contract at promised value V: choose V^u in (23.2.11)
// (grid scan, then golden-section refinement); c and a follow from (23.2.9) and (23.2.10).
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

// Observed-effort benchmark (23.2.7): C'(V^u) = C'(V) ⇒ V^u = V, so c and a are constant;
// the agency dictates a and minimises c/(1 − β(1 − p(a))) subject to delivering V.
function hnFullInfo(M: HNModel, V: number, b: number, s: number, r: number) {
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

const hnModel = computed(() => solveHN(hnBeta.value, hnR.value, hnSigma.value))
const hnV0 = computed(() => { const M = hnModel.value; return M.Vaut + hnPhi.value * (M.Vhi - M.Vaut) })

interface HNRow { t: number; V: number; Vu: number; c: number; a: number; p: number }
// Iterate the policy V^u_{j+1} = f(V^u_j) from V_0 (long enough for the expected spell length)
const hnPathLong = computed((): HNRow[] | null => {
  const M = hnModel.value, b = hnBeta.value, s = hnSigma.value
  if (!M.ok) return null
  const rows: HNRow[] = []
  let V = hnV0.value
  for (let t = 0; t < HN_TAIL; t++) {
    const st = hnStep(M, V, b, s)
    rows.push({ t, V, Vu: st.Vu, c: st.c, a: st.a, p: st.p })
    V = st.Vu
  }
  return rows
})
const hnPath = computed(() => hnPathLong.value ? hnPathLong.value.slice(0, HN_T) : null)
const hnFull = computed(() => hnModel.value.ok ? hnFullInfo(hnModel.value, hnV0.value, hnBeta.value, hnSigma.value, hnR.value) : null)
const hnConst = computed(() => hnModel.value.constant(hnV0.value))

// Costs of delivering V_0 under the three arrangements
const costHidden = computed(() => {
  const P = hnPath.value
  if (!P) return NaN
  const r0 = P[0]
  return r0.c + hnBeta.value * (1 - r0.p) * hnModel.value.Cinterp(r0.Vu)
})
const costSaving = computed(() => 1 - costHidden.value / hnConst.value.cost)
const hnCostGap = computed(() => hnFull.value ? costHidden.value - hnFull.value.cost : NaN)

// Expected spell length Σ_t Prob(still unemployed at t)
const durHidden = computed(() => {
  const P = hnPathLong.value
  if (!P) return NaN
  let S = 1, D = 0
  for (const r of P) { D += S; S *= 1 - r.p }
  return D
})

// ── Section 1 charts: replacement ratio and promised value along a spell
const hnBenefitSeries = computed((): PlotSeries[] => {
  const P = hnPath.value, F = hnFull.value, K = hnConst.value
  if (!P || !F) return []
  return [
    { name: 'hidden effort (optimal)', points: P.map((r) => [r.t, r.c]), color: colors.accent, width: 2.6 },
    { name: 'observed effort (23.2.7)', points: P.map((r) => [r.t, F.c]), color: colors.cyan, dashed: true, width: 1.8 },
    { name: 'constant benefit b', points: P.map((r) => [r.t, K.c]), color: colors.magenta, dashed: true, width: 1.8 },
  ]
})
const hnBenefitYmax = computed(() => {
  const P = hnPath.value, F = hnFull.value
  return Math.max(...(P ? P.map((r) => r.c) : [0]), F ? F.c : 0, hnConst.value.c, 1e-6) * 1.08
})
const hnPromiseSeries = computed((): PlotSeries[] => {
  const P = hnPath.value
  if (!P) return []
  return [
    { name: 'V_t, hidden effort', points: P.map((r) => [r.t, r.V]), color: colors.accent, width: 2.6 },
    { name: 'V_t = V_0, observed effort or constant b', points: P.map((r) => [r.t, hnV0.value]), color: colors.cyan, dashed: true, width: 1.6 },
  ]
})
const hnPromiseLines = computed((): PlotRefLine[] => {
  const M = hnModel.value
  return [
    { value: M.Vaut, label: 'V_aut', color: colors.muted, dashed: true },
    { value: M.Vhi, label: 'V-bar', color: colors.muted, dashed: true },
  ]
})
const hnPromiseYdom = computed((): [number, number] => {
  const M = hnModel.value, d = M.Vhi - M.Vaut
  return [M.Vaut - 0.3 * d, M.Vhi + 0.06 * d]   // room below V_aut for the legend
})

// ── Section 2 charts: hazard along the spell, and the incentive constraint
const hnHazardSeries = computed((): PlotSeries[] => {
  const P = hnPath.value, F = hnFull.value, K = hnConst.value
  if (!P || !F) return []
  return [
    { name: 'hidden effort (optimal)', points: P.map((r) => [r.t, r.p]), color: colors.accent, width: 2.6 },
    { name: 'observed effort', points: P.map((r) => [r.t, F.p]), color: colors.cyan, dashed: true, width: 1.8 },
    { name: 'constant benefit b', points: P.map((r) => [r.t, K.p]), color: colors.magenta, dashed: true, width: 1.8 },
  ]
})
const hnHazardYmax = computed(() => {
  const P = hnPath.value, F = hnFull.value
  return Math.min(1, Math.max(...(P ? P.map((r) => r.p) : [0]), F ? F.p : 0, hnConst.value.p, 0.05) * 1.15)
})
const hnICSeries = computed((): PlotSeries[] => {
  const M = hnModel.value, P = hnPath.value
  if (!M.ok || !P) return []
  const curve: [number, number][] = []
  for (let i = 0; i <= 80; i++) {
    const v = M.Vaut + (M.Vhi - M.Vaut) * i / 80
    curve.push([v, M.prob(M.effort(v))])
  }
  return [
    { name: 'p(a(V^u)) from (23.2.10)', points: curve, color: colors.green, width: 2 },
    { name: 'hidden-effort contract, t = 0…23', points: P.map((r) => [r.Vu, r.p]), color: colors.accent, kind: 'scatter', r: 3.5 },
  ]
})
const hnICMarkers = computed((): PlotMarker[] => {
  const M = hnModel.value, F = hnFull.value, K = hnConst.value
  if (!M.ok || !F) return []
  return [
    { x: M.Vaut, y: M.pAut, label: 'autarky', color: colors.muted, r: 4 },
    { x: hnV0.value, y: K.p, label: 'constant b', color: colors.magenta, r: 5 },
    { x: hnV0.value, y: F.p, label: 'observed effort', color: colors.cyan, r: 5 },
  ]
})

// ── Section 3 charts: the cost function and the policy function
const hnCostSeries = computed((): PlotSeries[] => {
  const M = hnModel.value
  if (!M.ok) return []
  const hidden = M.V.map((v, i) => [v, M.C[i]] as [number, number])
  const full: [number, number][] = []
  const cons: [number, number][] = []
  for (let i = 0; i <= 50; i++) {
    const v = M.Vaut + (M.Vhi - M.Vaut) * i / 50
    full.push([v, hnFullInfo(M, v, hnBeta.value, hnSigma.value, hnR.value).cost])
    cons.push([v, M.constant(v).cost])
  }
  return [
    { name: 'C(V), hidden effort', points: hidden, color: colors.accent, width: 2.4 },
    { name: 'observed effort', points: full, color: colors.cyan, dashed: true },
    { name: 'constant benefit', points: cons, color: colors.magenta, dashed: true },
  ]
})
const hnCostMarkers = computed((): PlotMarker[] => {
  const M = hnModel.value
  if (!M.ok) return []
  return [
    { x: M.Vaut, y: 0, label: 'V_aut', color: colors.muted, r: 4 },
    { x: hnV0.value, y: costHidden.value, label: 'V_0', color: colors.yellow, r: 5.5 },
  ]
})
const hnPolicySeries = computed((): PlotSeries[] => {
  const M = hnModel.value, b = hnBeta.value, s = hnSigma.value
  if (!M.ok) return []
  const f: [number, number][] = []
  for (let i = 1; i <= 40; i++) {
    const v = M.Vaut + (M.Vhi - M.Vaut) * i / 40
    f.push([v, hnStep(M, v, b, s).Vu])
  }
  return [
    { name: 'V^u = f(V), hidden effort', points: f, color: colors.accent, width: 2.4 },
    { name: 'V^u = V (observed effort, constant b)', points: [[M.Vaut, M.Vaut], [M.Vhi, M.Vhi]], color: colors.cyan, dashed: true },
  ]
})
const hnPolicyMarkers = computed((): PlotMarker[] => {
  const P = hnPath.value
  if (!P) return []
  return [{ x: P[0].V, y: P[0].Vu, label: 'V_0 → V^u_1', color: colors.yellow, r: 5 }]
})
const hnVdom = computed((): [number, number] => [hnModel.value.Vaut, hnModel.value.Vhi])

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
  const P = hnPath.value, F = hnFull.value, K = hnConst.value
  if (!M.ok || !P || !F) return [{ title: 'No interior solution', text: 'With these parameters the effort rule gives zero search at every promise; move the sliders.' }]
  const r0 = P[0]
  const x = r0.V + r0.a - b * (r0.p * M.Ve + (1 - r0.p) * r0.Vu)
  const Cnext = M.Cinterp(r0.Vu)
  return [
    { title: 'Promise', text: `From the first section ($\\beta = ${fmt(b, 3)}$, $r = ${fmt(r, 2)}$, $\\sigma = ${fmt(s, 2)}$), the worker is promised`, latex: `V_0 = V_{aut} + \\phi(\\bar V - V_{aut}) = ${fmt(M.Vaut, 3)} + ${fmt(hnPhi.value, 2)} \\times ${fmt(M.Vhi - M.Vaut, 3)} = ${fmt(r0.V, 4)}` },
    { title: 'Continuation promise', text: 'Minimising the right side of (23.2.11) over $V^u$ gives the promise kept for a worker who is still unemployed next period:', latex: `V^u_1 = f(V_0) = ${fmt(r0.Vu, 4)} < V_0`, result: `V^u_1 = ${fmt(r0.Vu, 4)}` },
    { title: 'Effort (23.2.10)', latex: `a = \\frac{\\ln[${fmt(r, 2)} \\times ${fmt(b, 3)} \\times (${fmt(M.Ve, 2)} - ${fmt(r0.Vu, 3)})]}{${fmt(r, 2)}} = ${fmt(r0.a, 4)}, \\qquad p(a) = ${fmt(r0.p, 4)}` },
    { title: 'Consumption (23.2.9)', latex: `c = u^{-1}\\big(V_0 + a - \\beta[pV^e + (1-p)V^u_1]\\big) = u^{-1}(${fmt(x, 4)})`, result: `c_0 = ${fmt(r0.c, 4)}` },
    { title: 'Cost (23.2.11)', latex: `C(V_0) = c_0 + \\beta(1-p)C(V^u_1) = ${fmt(r0.c, 4)} + ${fmt(b, 3)} \\times ${fmt(1 - r0.p, 4)} \\times ${fmt(Cnext, 4)} = ${fmt(costHidden.value, 4)}` },
    { title: 'Compare with the benchmarks', text: `If the agency could see effort it would pay a constant $c = ${fmt(F.c, 4)}$ with constant hazard $${fmt(F.p, 4)}$ at cost $${fmt(F.cost, 4)}$. A constant benefit that leaves the worker to choose effort must pay $b = ${fmt(K.c, 4)}$, gets hazard $${fmt(K.p, 4)}$ and costs $${fmt(K.cost, 4)}$. The declining schedule sits between them: hidden effort raises the cost of the promise by $${fmt(hnCostGap.value, 4)}$, but the declining schedule costs $${fmt(100 * costSaving.value, 1)}\\%$ less than the constant benefit.` },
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
      <p class="ch-subtitle">Hopenhayn-Nicolini declining benefits, promise keeping, hidden search effort, Zhao's lifetime contracts</p>
    </header>

    <ChapterIntro
      overview="Chapter 23 applies recursive contract theory to unemployment insurance. An insurance agency (the principal) wants to deliver a promised lifetime utility to an unemployed worker as cheaply as possible, but the worker's search effort is hidden. Following Shavell and Weiss (1979) and Hopenhayn and Nicolini (1997), the agency's minimum cost C(V) of delivering a promised value V solves a Bellman equation with the promise as the state. The solution pays benefits that decline with the length of the unemployment spell. This page solves that Bellman equation numerically and compares the optimal contract with two benchmarks: observed effort, and a constant benefit."
      :keyIdeas="[
        'The trade-off: benefits insure a risk-averse worker against a long spell, but the worker searches harder the bigger the gap V^e − V^u between the value of a job and the value of staying unemployed. Generous continuation benefits shrink that gap.',
        'With observed effort the agency simply dictates search, and the first-order conditions (23.2.7) give C′(V^u) = C′(V): the promise, and with it consumption, stays constant through the spell.',
        'With hidden effort the incentive constraint (23.2.4) adds a term to (23.2.8c), so C′(V^u) < C′(V) and the promise falls every period the worker stays unemployed. Consumption falls and search effort rises along the spell.',
        'Ranking of costs for the same promise: observed effort is cheapest, the declining hidden-effort contract is next, and a constant benefit that leaves effort to the worker is the most expensive. The gaps vanish as the promise approaches the autarky value.',
        'Zhao (§23.3) extends this to a lifetime contract across repeated spells, in which the planner also controls compensation after re-employment. Its first-order conditions give an inverse Euler equation, and benefits still fall during a spell (23.3.11).'
      ]"
    />

    <!-- ══ Section 1: The optimal contract along a spell ═══════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">The Optimal Contract Along a Spell: Benefits Decline With Duration</h2>
      <p class="section-desc">
        The agency must give an unemployed worker a promised value V<sub>0</sub> between the autarky value V<sub>aut</sub> and
        V̄ = V<sup>e</sup> − 1/(βr), the largest promise at which the worker still searches. The worker's period utility is
        u(c) − a with u(c) = c<sup>1−σ</sup>/(1−σ), the wage is w = 1 (so c is the replacement ratio), and the job-finding
        probability is p(a) = 1 − e<sup>−ra</sup>. All three arrangements below deliver exactly V<sub>0</sub>, and all three
        are computed from the model: the <strong>hidden-effort optimum</strong> iterates the policy of the cost function C(V)
        from (23.2.11) (computed in the last section); the <strong>observed-effort benchmark</strong> (23.2.7) lets the agency
        dictate effort; the <strong>constant benefit</strong> pays the same b every period of unemployment and lets the
        worker choose effort from his own first-order condition (23.2.4), with b set so that the worker's value is V<sub>0</sub>.
        The parameter values are illustrative, not Hopenhayn and Nicolini's calibration.
      </p>

      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="hnBeta" :min="0.92" :max="0.98" :step="0.005" label="\beta \text{ (discount)}" />
          <SliderControl v-model="hnR" :min="0.08" :max="0.3" :step="0.01" label="r \text{ (search technology)}" />
          <SliderControl v-model="hnSigma" :min="0.4" :max="0.7" :step="0.05" label="\sigma \text{ (risk aversion)}" />
          <SliderControl v-model="hnPhi" :min="0.05" :max="0.95" :step="0.01" label="\phi = (V_0 - V_{aut})/(\bar V - V_{aut})" />
        </div>
        <div class="stat-grid stat-grid-wide">
          <div class="stat-card"><span class="stat-label">C(V_0), hidden effort</span><span class="stat-value" :style="{ color: colors.accent }">{{ fmt(costHidden, 4) }}</span></div>
          <div class="stat-card"><span class="stat-label">C(V_0), observed effort</span><span class="stat-value" :style="{ color: colors.cyan }">{{ fmt(hnFull ? hnFull.cost : NaN, 4) }}</span></div>
          <div class="stat-card"><span class="stat-label">C(V_0), constant benefit</span><span class="stat-value" :style="{ color: colors.magenta }">{{ fmt(hnConst.cost, 4) }}</span></div>
          <div class="stat-card"><span class="stat-label">saving vs constant benefit</span><span class="stat-value" :style="{ color: colors.green }">{{ fmt(100 * costSaving, 1) }}%</span></div>
          <div class="stat-card"><span class="stat-label">c_0 → c_23, hidden effort</span><span class="stat-value" :style="{ color: colors.accent }">{{ hnPath ? fmt(hnPath[0].c, 3) + ' → ' + fmt(hnPath[HN_T - 1].c, 3) : '–' }}</span></div>
          <div class="stat-card"><span class="stat-label">c observed / constant b</span><span class="stat-value" :style="{ color: colors.cyan }">{{ fmt(hnFull ? hnFull.c : NaN, 3) }} / {{ fmt(hnConst.c, 3) }}</span></div>
        </div>
      </div>

      <div class="two-charts">
        <PlotXY :series="hnBenefitSeries" :y-domain="[0, hnBenefitYmax]" x-label="period of the unemployment spell" y-label="replacement ratio c / w"
          title="Benefit paid in each period of a spell" legend="top-right" />
        <PlotXY :series="hnPromiseSeries" :hlines="hnPromiseLines" :y-domain="hnPromiseYdom" x-label="period of the unemployment spell" y-label="promised value V_t"
          title="The state: promised value" legend="bottom-left" :y-decimals="1" />
      </div>

      <div class="eq-row">
        <EquationCard
          label="Observed effort: the promise never moves"
          :latex="'\\theta = \\frac{1}{u\'(c)}, \\qquad C\'(V^u) = \\theta = C\'(V) \\;\\Rightarrow\\; V^u = V'"
          tag="23.2.7"
          description="First-order conditions of (23.2.5)–(23.2.6) when the agency observes and dictates effort, combined with the envelope condition C′(V) = θ."
          color="cyan"
          purpose="Shows why the observed-effort benchmark pays a constant benefit: the continuation promise equals today's promise, so the same (c, a) repeats every period."
          intuition="With no incentive problem the agency smooths the worker's marginal utility across periods of unemployment, just as a risk-neutral insurer would. The chart's dashed cyan line is computed by choosing the constant effort a that minimises c/(1 − β(1 − p(a))) subject to the worker receiving V_0; the remaining condition (23.2.7b) pins down the same a."
          notation="θ — multiplier on promise keeping (23.2.6); u'(c) — marginal utility of consumption; C(V) — cost of delivering V; V^u — continuation promise if still unemployed"
        />
        <EquationCard
          label="Constant benefit with the worker's own search"
          :latex="'V_0 = u(b) - a + \\beta\\bigl[p(a)V^e + (1-p(a))V_0\\bigr], \\quad \\beta p\'(a)(V^e - V_0) = 1, \\quad \\text{cost} = \\frac{b}{1 - \\beta(1-p(a))}'"
          tag="cf. 23.2.3–4"
          description="The worker's problem (23.2.3) with consumption b instead of 0 in every period of unemployment, and his effort condition (23.2.4)."
          color="magenta"
          purpose="A constant benefit is a feasible but not optimal hidden-effort contract: it is the special case V^u = V of (23.2.11). Comparing its cost with C(V_0) measures what the declining schedule buys."
          intuition="Because the benefit never changes, the worker's problem is stationary and his effort depends only on V^e − V_0. To deliver a high promise the agency must pay a high b forever, which shrinks the gain from finding a job and lowers search. The declining schedule pays more early and less later, keeping V^e − V^u large where it matters."
          notation="b — constant benefit (the worker's consumption); a — search effort chosen by the worker; p(a) — job-finding probability; V^e — value of employment (23.2.2); V_0 — promised value; β — discount factor"
        />
      </div>

      <div class="eq-grid">
        <EquationCard
          label="Employment value (benchmark)"
          :latex="'V^e = \\dfrac{u(w)}{1-\\beta}'"
          tag="23.2.2"
          description="V^e: present value once employed — exogenous boundary condition"
          purpose="Gives the value of the absorbing employment state, the prize that every unemployment problem in the chapter is anchored to."
          intuition="Once employed, the worker earns w forever and exerts no search effort, so lifetime utility is a simple perpetuity u(w)/(1−β). The agency cannot reach the worker after re-employment in §23.2, so V^e is a constant. A more patient worker values the job more (higher β raises V^e), which raises the payoff to search."
          notation="V^e — expected discounted utility of an employed worker; u(w) — period utility of earning wage w; w — wage; \beta — discount factor"
        />
        <EquationCard
          label="Autarky problem (no UI)"
          :latex="'V^u = \\max_{a\\geq 0}\\left\\{u(0)-a+\\beta[p(a)V^e+(1-p(a))V^u]\\right\\}'"
          tag="23.2.3"
          description="Uninsured worker chooses effort a to balance search cost against job-finding gain"
          color="yellow"
          purpose="Defines V_aut, the value of an unemployed worker with zero income and no insurance, which is the lower bound on any value an insurance contract must deliver."
          intuition="Without insurance the worker consumes nothing, pays effort cost a, and moves to V^e with probability p(a). With no state variable the problem is stationary, so effort is constant and solves βp′(a)(V^e − V^u) = 1 (23.2.4). V_aut is computed by iterating between this condition and the Bellman equation (first worked example); any contract worth having offers V ≥ V_aut."
          notation="V^u — value of an unemployed worker without insurance; u(0) — utility of zero consumption; a — search effort (also its utility cost); p(a) — job-finding probability; V^e — value of employment; \beta — discount factor"
        />
        <EquationCard
          label="Agency's cost minimisation"
          :latex="'C(V) = \\min_{c,a}\\left\\{c + \\beta[1-p(a)]C(V^u)\\right\\}'"
          tag="23.2.5"
          description="C(V): minimum cost of delivering promised value V — the key Bellman equation"
          color="cyan"
          purpose="Defines the minimum expected discounted cost C(V) to the insurance agency of delivering promised utility V to an unemployed worker."
          intuition="The agency pays c today and, if the worker is still unemployed tomorrow (probability 1 − p(a)), the cost of the continuation promise V^u; once employed the worker is off its books. With full information the agency dictates a and (23.2.7) makes consumption constant over the spell. When effort is hidden, the incentive constraint (23.2.4) is added, its multiplier η drives C′(V^u) below θ (23.2.8c), and V^u — hence consumption — declines with duration."
          notation="C(V) — minimum expected discounted cost of delivering promised utility V; c — consumption (benefit) paid today; a — search effort; p(a) — job-finding probability; V^u — continuation value promised if still unemployed; β — discount factor"
        />
        <EquationCard
          label="Promise-keeping constraint"
          :latex="'V \\leq u(c)-a+\\beta\\bigl[p(a)V^e+(1-p(a))V^u\\bigr]'"
          tag="23.2.6"
          description="Worker's utility must reach promised value V — links benefit and effort"
          color="magenta"
          purpose="Requires that the consumption and search-effort combination actually delivers the promised utility V to the worker."
          intuition="Having promised V, the agency must choose (c, a) and the continuation value V^u so that the worker gets at least V. The constraint binds at the optimum, and its multiplier θ = 1/u′(c) is the marginal cost of a promised util. All three arrangements in the charts satisfy it with equality at V_0."
          notation="V — promised utility; u(c) — utility of consumption (the benefit); a — search effort (also its utility cost); p(a) — job-finding probability; V^e — value of employment; V^u — continuation value if still unemployed; β — discount factor"
        />
      </div>

      <div class="insight-box">
        <strong>What the computation shows:</strong> with hidden effort the replacement ratio falls in every period of the spell,
        and the promised value V<sub>t</sub> drifts down from V<sub>0</sub> toward V<sub>aut</sub>. The optimal contract pays
        <em>more</em> at the start of the spell than either benchmark and less later. For the same promise it is cheaper than
        the constant benefit, though dearer than the observed-effort benchmark, at every slider setting; all three costs
        converge as φ → 0, where there is little insurance to give. Hopenhayn and Nicolini also let the agency tax the worker
        after re-employment, with a tax that rises with the length of the preceding spell; that extension is not computed here.
      </div>
    </section>

    <!-- ══ Section 2: Search effort and the hazard ════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Search Effort and the Job-Finding Hazard</h2>
      <p class="section-desc">
        The agency cannot order effort. It can only choose the continuation promise V<sup>u</sup>, and the worker then sets
        effort by the first-order condition (23.2.4), which with p(a) = 1 − e<sup>−ra</sup> gives the hazard
        p = 1 − 1/[rβ(V<sup>e</sup> − V<sup>u</sup>)]. Lowering V<sup>u</sup> period by period moves the worker up this curve
        (right chart), so the hazard rises along the spell (left chart). The observed-effort point lies above the curve: when
        effort can be dictated, the agency asks for more search than the worker would choose at that continuation value.
        Same parameters as the section above.
      </p>

      <div class="stat-grid stat-grid-4">
        <div class="stat-card"><span class="stat-label">expected spell, hidden effort</span><span class="stat-value" :style="{ color: colors.accent }">{{ fmt(durHidden, 2) }}</span></div>
        <div class="stat-card"><span class="stat-label">expected spell, observed effort</span><span class="stat-value" :style="{ color: colors.cyan }">{{ fmt(hnFull ? 1 / hnFull.p : NaN, 2) }}</span></div>
        <div class="stat-card"><span class="stat-label">expected spell, constant b</span><span class="stat-value" :style="{ color: colors.magenta }">{{ fmt(1 / hnConst.p, 2) }}</span></div>
        <div class="stat-card"><span class="stat-label">hazard p_0 → p_23, hidden</span><span class="stat-value" :style="{ color: colors.green }">{{ hnPath ? fmt(hnPath[0].p, 3) + ' → ' + fmt(hnPath[HN_T - 1].p, 3) : '–' }}</span></div>
      </div>

      <div class="two-charts">
        <PlotXY :series="hnHazardSeries" :y-domain="[0, hnHazardYmax]" x-label="period of the unemployment spell" y-label="hazard p(a_t)"
          title="Job-finding probability along the spell" legend="bottom-right" />
        <PlotXY :series="hnICSeries" :markers="hnICMarkers" :x-domain="hnVdom" x-label="continuation promise V^u" y-label="hazard p(a)"
          title="The incentive constraint (23.2.4)" legend="bottom-left" :x-decimals="1" />
      </div>

      <div class="eq-row">
        <EquationCard
          label="Worker's effort condition (incentive constraint)"
          :latex="'\\beta p\'(a)\\,[V^e - V^u] \\leq 1, \\quad = \\text{ if } a > 0'"
          tag="23.2.4"
          description="First-order condition of the unemployed worker's problem; with hidden effort the agency must take it as a constraint."
          color="green"
          purpose="This is the incentive constraint: effort is chosen by the worker, not the agency, so the contract influences effort only through the gap V^e − V^u."
          intuition="The marginal utility cost of effort (one) equals the extra job-finding probability p′(a) times the discounted gain β(V^e − V^u). With p(a) = 1 − exp(−ra) it solves to (23.2.10), a = ln[rβ(V^e − V^u)]/r, which is zero once V^u ≥ V^e − 1/(βr) = V̄. The green curve in the right chart is the hazard this implies."
          notation="β — discount factor; p'(a) — marginal effect of effort on the job-finding probability; V^e — value of employment; V^u — continuation promise if still unemployed; a — search effort"
        />
        <EquationCard
          label="Policy functions of the optimal contract"
          :latex="'V^u_{j+1} = f(V^u_j), \\qquad c_j = g(V^u_j)'"
          description="The book's description of the computed example (§23.2.5): iterate the minimiser of (23.2.11) from V_0 to get the whole schedule."
          color="accent"
          purpose="Turns the cost function into a benefit schedule: the promise follows the law of motion f, and consumption and effort in each period are functions of the current promise."
          intuition="Because f(V) < V (third section), each period without a job lowers the promise. The dots in the right chart are the points (V^u_{j+1}, p(a_j)) visited in the first 24 periods: they march up the incentive curve as the promise falls, which is why the hazard rises with duration."
          notation="V^u_j — promised value in period j of the spell; f — optimal continuation-promise policy; g — optimal consumption policy; c_j — benefit paid in period j"
        />
      </div>

      <div class="insight-box">
        <strong>Duration:</strong> the expected spell length is Σ<sub>t</sub> Prob(still unemployed at t). Under the constant
        benefit and the observed-effort benchmark the hazard is constant, so the spell is geometric with mean 1/p. Under the
        optimal contract the hazard rises with duration, and the computed expected spell lies between the two benchmarks at
        every slider setting: the declining schedule recovers much of the search that a constant benefit gives up.
      </div>

      <div class="crosslink-card">
        <div class="crosslink-icon">→</div>
        <div>
          <strong>Ch. 21 Incentives:</strong> The moral hazard problem here (hidden search effort) has the same structure as
          the principal-agent problems of chapter 21: the incentive constraint is the worker's effort condition (23.2.4) and
          promise keeping is (23.2.6), with the promised value as the state.
        </div>
        <div class="crosslink-sep"></div>
        <div>
          <strong>Ch. 6 Job Search:</strong> Chapter 6 studies the worker's search problem alone. Here the worker's search
          problem (23.2.3) becomes a constraint on an insurance agency that controls consumption but not effort.
        </div>
      </div>
    </section>

    <!-- ══ Section 3: Computed C(V) ═══════════════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Computing the Optimal Contract: C(V) by Value Iteration</h2>
      <p class="section-desc">
        The schedules above come from solving the agency's problem of §23.2.6 as the book suggests: eliminate c with promise
        keeping (23.2.9) and a with the incentive constraint (23.2.10), then iterate on the one-choice Bellman equation (23.2.11)
        from C ≡ 0 over a grid of {{ HN_N }} promised values V ∈ [V<sub>aut</sub>, V̄]. The left chart compares the result with the
        cost of the observed-effort benchmark (23.2.7) and of the constant benefit at every promise; the right chart is the
        policy function f. Same parameters as the first section.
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
          intuition="The minimiser defines the policy V^u_{j+1} = f(V^u_j) that generated the schedules in the first two sections. Choosing V^u = V every period is the constant benefit, so C(V) can never exceed the constant-benefit cost; the gap is what front-loading saves."
          notation="C(V) — minimum expected discounted cost of delivering V; c — consumption from (23.2.9); a — effort from (23.2.10); p(a) — job-finding probability; V^u — continuation promise; \beta — discount factor" />
        <EquationCard :latex="'C\'(V^u) = \\theta - \\eta \\frac{p\'(a)}{1 - p(a)}'" label="Why the promise falls" tag="23.2.8c" color="yellow"
          purpose="First-order condition for V^u with hidden effort: the marginal cost of the continuation promise is below θ = 1/u′(c), the marginal cost of today’s promise."
          intuition="With C convex, C′(V^u) < C′(V) means V^u < V: the policy curve on the right lies below the 45° line. With observed effort η = 0 and C′(V^u) = θ, so V^u = V and consumption stays constant."
          notation="C'(V^u) — marginal cost of the continuation promise; \theta — multiplier on promise keeping, equal to 1/u'(c); \eta — multiplier on the incentive constraint; p(a), p'(a) — job-finding probability and its slope" />
      </div>
      <div class="stat-grid stat-grid-4">
        <div class="stat-card"><span class="stat-label">V_aut / V̄</span><span class="stat-value" :style="{ color: colors.muted }">{{ fmt(hnModel.Vaut, 3) }} / {{ fmt(hnModel.Vhi, 3) }}</span></div>
        <div class="stat-card"><span class="stat-label">autarky hazard p(a_aut)</span><span class="stat-value" :style="{ color: colors.green }">{{ fmt(hnModel.pAut, 4) }}</span></div>
        <div class="stat-card"><span class="stat-label">value-iteration sweeps</span><span class="stat-value" :style="{ color: colors.muted }">{{ hnModel.iters }}</span></div>
        <div class="stat-card"><span class="stat-label">C(V_0) hidden − observed</span><span class="stat-value" :style="{ color: colors.yellow }">{{ fmt(hnCostGap, 4) }}</span></div>
      </div>
      <div class="two-charts">
        <PlotXY :series="hnCostSeries" :markers="hnCostMarkers" x-label="promised value V" y-label="cost C(V)"
          title="Cost of delivering V" legend="top-left" :x-decimals="1" />
        <PlotXY :series="hnPolicySeries" :markers="hnPolicyMarkers" :x-domain="hnVdom" :y-domain="hnVdom" x-label="promised value V" y-label="next promise V^u"
          title="Policy function f(V)" legend="top-left" :x-decimals="1" :y-decimals="1" />
      </div>

      <h3 class="sub-title">Beyond one spell: Zhao's lifetime contract (§23.3)</h3>
      <p class="section-desc">
        In §23.3 the worker moves between employment and unemployment repeatedly, and a planner (a coalition of firms and the
        insurance agency) controls compensation in both states, and the cost function C(v, s) depends on
        the employment state s; in the special case the book studies, effort takes two values a<sub>L</sub> and a<sub>H</sub>. The book derives the dynamics of compensation from first-order conditions rather than computing
        an example, and this page does not compute it either; the two conditions below carry the main results.
      </p>
      <div class="eq-row">
        <EquationCard
          label="Inverse Euler, unemployed state"
          :latex="'\\dfrac{1}{u^\\prime(c)} = \\lambda(v,u,a)'"
          tag="23.3.9a"
          description="Zhao's model, unemployed state: the inverse marginal utility of current consumption equals the multiplier on promise keeping"
          color="green"
          purpose="First-order condition for consumption in Zhao's repeated-spell model (§23.3.3): the cost of delivering a util through consumption, 1/u′(c), equals λ, the shadow cost of the promised value v."
          intuition="The companion conditions (23.3.9b–c) set the slope of the cost function at the two continuation values equal to λ plus an incentive term ν[·]. When high search effort must be induced (ν > 0), the continuation value after staying unemployed has a lower marginal cost than λ, so benefits fall over the spell. Averaging (23.3.9b–c) with the job-finding probabilities makes the incentive terms cancel, giving Rogerson's inverse Euler: 1/u′(c) today equals the expected value of 1/u′(c) tomorrow."
          notation="u'(c) — marginal utility of current consumption; \lambda(v,u,a) — multiplier on the promise-keeping constraint in unemployed state u at effort a; v — promised value; u — the unemployed state; a — recommended search effort"
        />
        <EquationCard
          label="Benefits fall during a spell"
          :latex="'\\frac{1}{u\'(c_u(t))} = \\Psi_v(v_u(t),u,a_H) > C_v(v_u(t+1),u) = \\frac{1}{u\'(c_u(t+1))}'"
          tag="23.3.11"
          description="With high search effort induced, consumption of an unemployed worker falls from one period of the spell to the next."
          color="accent"
          purpose="Zhao's counterpart of the Hopenhayn–Nicolini result: the decline in benefits over a spell survives in a lifetime contract with repeated spells."
          intuition="The incentive term in (23.3.9b) pushes the marginal cost of the continuation value after staying unemployed below that of today's promise. Since 1/u′(c) equals these marginal costs and u is concave, c_u(t) > c_u(t+1), just as f(V) < V in the computed one-spell model above."
          notation="c_u(t) — consumption of an unemployed worker in period t; v_u(t) — promised value; Ψ_v — marginal cost given effort a_H; C_v — slope of the cost function; a_H — high search effort"
        />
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
        problem="Use the cost function computed in the third section. Starting from the promise $V_0$ set by the slider $\phi$, find next period’s promise, effort, today’s benefit and the cost, and check that they satisfy (23.2.9)–(23.2.11)."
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
.stat-grid-4 { grid-template-columns: repeat(auto-fit, minmax(170px, 1fr)); margin: 0.4rem 0 0.6rem; }
.sub-title { font-size: 1rem; font-weight: 600; color: #ddd; margin: 1.4rem 0 0.4rem; }
.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; margin: 12px 0; }
.crosslink-sep  { width: 1px; background: #333; align-self: stretch; flex-shrink: 0; }
</style>