<script setup lang="ts">
/**
 * Chapter 5: LQ Dynamic Programming
 * Visualizations:
 *   1. Riccati Convergence — animate P_n → P* via discrete Riccati iteration
 *   2. Optimal Control Path — simulate x_{t+1} = Ax_t + Bu_t + Cw_t under optimal F
 *   3. Certainty Equivalence — compare stochastic vs deterministic solutions
 *   4. Permanent Income LQ — Hall's random walk result
 */

import { ref, computed, watch, onUnmounted } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import StepAnimator from '@/components/StepAnimator.vue'
import ConvergenceMonitor from '@/components/ConvergenceMonitor.vue'
import MatrixDisplay from '@/components/MatrixDisplay.vue'
import { useAnimation } from '@/composables/useAnimation'
import { useSeededRNG } from '@/composables/useSeededRNG'
import { colors } from '@/theme/anthropic'
import { renderMath, fmt } from '@/composables/useMath'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import PlotXY, { type PlotSeries, type PlotMarker } from '@/components/PlotXY.vue'
import WorkedExample, { type ExampleStep } from '@/components/WorkedExample.vue'
import ExerciseCard from '@/components/ExerciseCard.vue'

// ═══════════════════════════════════════════════════════════════
// SECTION 1: RICCATI CONVERGENCE
// ═══════════════════════════════════════════════════════════════

// Scalar LQ: x_{t+1} = a*x_t + b*u_t + c*w_t
// min E[Σ β^t (r*x_t^2 + q*u_t^2)]
// Riccati: P = r + β a^2 P - β^2 a^2 b^2 P^2 / (q + β b^2 P)

const lq_a = ref(0.9)     // state transition
const lq_b = ref(1.0)     // control effectiveness
const lq_c = ref(0.5)     // noise scale
const lq_r = ref(1.0)     // state cost
const lq_q = ref(0.1)     // control cost
const lq_beta = ref(0.95) // discount factor

// Riccati iteration
const riccatiHistory = ref<number[]>([0])  // P values
const riccatiErrors = ref<number[]>([])
const riccatiF = ref<number[]>([0])        // optimal gain history

function riccatiStep(P: number): { newP: number; F: number; err: number } {
  const a = lq_a.value
  const b = lq_b.value
  const r = lq_r.value
  const q = lq_q.value
  const beta = lq_beta.value

  const denom = q + beta * b * b * P
  const F = -(beta * a * b * P) / denom
  const newP = r + beta * a * a * P - (beta * beta * a * a * b * b * P * P) / denom
  const err = Math.abs(newP - P)
  return { newP, F, err }
}

// Analytic steady-state P* (iterate to convergence)
const analyticP = computed(() => {
  // Touch all refs to ensure reactivity
  void (lq_a.value, lq_b.value, lq_r.value, lq_q.value, lq_beta.value)
  let P = 0
  for (let i = 0; i < 2000; i++) {
    const { newP } = riccatiStep(P)
    if (Math.abs(newP - P) < 1e-14) break
    P = newP
  }
  return P
})

const analyticF = computed(() => {
  const a = lq_a.value
  const b = lq_b.value
  const q = lq_q.value
  const beta = lq_beta.value
  const P = analyticP.value
  return -(beta * a * b * P) / (q + beta * b * b * P)
})

function resetRiccati() {
  riccatiHistory.value = [0]
  riccatiErrors.value = []
  riccatiF.value = [0]
}

const riccatiAnim = useAnimation({
  maxIter: 120,
  frameMs: 150,
  onStep: () => {
    const P = riccatiHistory.value[riccatiHistory.value.length - 1]
    const { newP, F, err } = riccatiStep(P)
    riccatiHistory.value = [...riccatiHistory.value, newP]
    riccatiErrors.value = [...riccatiErrors.value, err]
    riccatiF.value = [...riccatiF.value, F]
    return err > 1e-12
  },
})

watch([lq_a, lq_b, lq_r, lq_q, lq_beta], () => {
  riccatiAnim.reset()
  resetRiccati()
})

onUnmounted(() => riccatiAnim.reset())

// Current values
const currentP = computed(() => riccatiHistory.value[riccatiHistory.value.length - 1])
const currentF = computed(() => riccatiF.value[riccatiF.value.length - 1])

// ── Riccati chart ──
const ricW = 480
const ricH = 260
const ricM = { t: 12, r: 20, b: 32, l: 56 }
const ricIW = ricW - ricM.l - ricM.r
const ricIH = ricH - ricM.t - ricM.b

const ricXScale = computed(() =>
  d3.scaleLinear().domain([0, Math.max(riccatiHistory.value.length - 1, 1)]).range([0, ricIW])
)
const ricYScale = computed(() => {
  const vals = riccatiHistory.value
  const pStar = analyticP.value
  const mx = Math.max(d3.max(vals) ?? 1, pStar * 1.1)
  return d3.scaleLinear().domain([0, mx]).range([ricIH, 0])
})

const ricXTicks = computed(() => ricXScale.value.ticks(6))
const ricYTicks = computed(() => ricYScale.value.ticks(5))

function makeRicPath(): string {
  const line = d3.line<number>()
    .x((_, i) => ricXScale.value(i))
    .y((v) => ricYScale.value(v))
    .curve(d3.curveMonotoneX)
  return line(riccatiHistory.value) ?? ''
}

// ── Gain chart ──
const gainYScale = computed(() => {
  const vals = riccatiF.value
  const fStar = analyticF.value
  const [lo, hi] = d3.extent([...vals, fStar]) as [number, number]
  const pad = Math.max(Math.abs(hi - lo) * 0.15, 0.01)
  return d3.scaleLinear().domain([lo - pad, hi + pad]).range([ricIH, 0])
})

function makeGainPath(): string {
  const line = d3.line<number>()
    .x((_, i) => ricXScale.value(i))
    .y((v) => gainYScale.value(v))
    .curve(d3.curveMonotoneX)
  return line(riccatiF.value) ?? ''
}

// ═══════════════════════════════════════════════════════════════
// SECTION 2: OPTIMAL CONTROL PATH
// ═══════════════════════════════════════════════════════════════

const sim_T = ref(60)
const sim_x0 = ref(2.0)
const sim_seed = ref(42)

// Simulate under optimal control
const optimalPath = computed(() => {
  const rng = useSeededRNG(sim_seed.value)
  const T = sim_T.value
  const a = lq_a.value
  const b = lq_b.value
  const c = lq_c.value
  const F = analyticF.value

  const ws = rng.normal(T, 0, 1)
  const x: number[] = [sim_x0.value]
  const u: number[] = []
  const costs: number[] = []

  for (let t = 0; t < T; t++) {
    const ut = F * x[t]
    u.push(ut)
    costs.push(lq_r.value * x[t] * x[t] + lq_q.value * ut * ut)
    x.push(a * x[t] + b * ut + c * ws[t])
  }

  return { x, u, costs }
})

// Simulate under NO control (u=0) for comparison
const uncontrolledPath = computed(() => {
  const rng = useSeededRNG(sim_seed.value)
  const T = sim_T.value
  const a = lq_a.value
  const c = lq_c.value

  const ws = rng.normal(T, 0, 1)
  const x: number[] = [sim_x0.value]

  for (let t = 0; t < T; t++) {
    x.push(a * x[t] + c * ws[t])
  }

  return x
})

// Total discounted cost
const totalCost = computed(() => {
  let cost = 0
  for (let t = 0; t < optimalPath.value.costs.length; t++) {
    cost += Math.pow(lq_beta.value, t) * optimalPath.value.costs[t]
  }
  return cost
})

// ── Simulation charts ──
const simW = 520
const simH = 240
const simM = { t: 12, r: 16, b: 32, l: 50 }
const simIW = simW - simM.l - simM.r
const simIH = simH - simM.t - simM.b

const simXScale = computed(() =>
  d3.scaleLinear().domain([0, sim_T.value]).range([0, simIW])
)

const simYScaleX = computed(() => {
  const allVals = [...optimalPath.value.x, ...uncontrolledPath.value]
  const [lo, hi] = d3.extent(allVals) as [number, number]
  const pad = Math.max((hi - lo) * 0.12, 0.2)
  return d3.scaleLinear().domain([lo - pad, hi + pad]).range([simIH, 0])
})

const simYScaleU = computed(() => {
  const vals = optimalPath.value.u
  const [lo, hi] = d3.extent(vals) as [number, number]
  const pad = Math.max((hi - lo) * 0.15, 0.1)
  return d3.scaleLinear().domain([lo - pad, hi + pad]).range([simIH, 0])
})

const simXTicks = computed(() => simXScale.value.ticks(6))
const simYTicksX = computed(() => simYScaleX.value.ticks(5))
const simYTicksU = computed(() => simYScaleU.value.ticks(5))

function makeLine(vals: number[], xScale: d3.ScaleLinear<number, number>, yScale: d3.ScaleLinear<number, number>): string {
  const line = d3.line<number>()
    .x((_, i) => xScale(i))
    .y((v) => yScale(v))
    .defined((v) => isFinite(v))
    .curve(d3.curveMonotoneX)
  return line(vals) ?? ''
}

// ═══════════════════════════════════════════════════════════════
// SECTION 3: CERTAINTY EQUIVALENCE DEMO
// ═══════════════════════════════════════════════════════════════

// Deterministic path (c=0) vs stochastic — same F
const deterministicPath = computed(() => {
  const T = sim_T.value
  const a = lq_a.value
  const b = lq_b.value
  const F = analyticF.value

  const x: number[] = [sim_x0.value]
  for (let t = 0; t < T; t++) {
    x.push(a * x[t] + b * F * x[t])
  }
  return x
})

// ═══════════════════════════════════════════════════════════════
// SECTION 4: PERMANENT INCOME (LQ)
// ═══════════════════════════════════════════════════════════════

const pi_r_income = ref(0.05) // interest rate
const pi_sigma = ref(0.2)     // income shock std
const pi_T = ref(80)
const pi_seed = ref(33)
const pi_rho = ref(0.9)       // income persistence

const permanentIncome = computed(() => {
  const rng = useSeededRNG(pi_seed.value)
  const T = pi_T.value
  const r = pi_r_income.value
  // β = 1/(1+r) — permanent income hypothesis: β(1+r)=1
  const sigma = pi_sigma.value
  const rho = pi_rho.value

  const ws = rng.normal(T, 0, sigma)

  // Income process: y_{t+1} = rho * y_t + w_t
  const y: number[] = [1.0]
  for (let t = 0; t < T; t++) {
    y.push(rho * y[t] + ws[t])
  }

  // Under permanent income hypothesis with β(1+r)=1:
  // c_t = r/(1+r) * [a_t + (1+r) y_t/(1+r-rho)] = r/(1+r) a_t + r/(1+r-rho) y_t
  // (annuity value of financial + human wealth), a_{t+1} = (1+r)(a_t + y_t - c_t)
  const a: number[] = [0]  // initial assets
  const c: number[] = []

  for (let t = 0; t < T; t++) {
    const humanWealth = y[t] / (1 + r - rho)  // simplified PDV of income
    const ct = (r / (1 + r)) * a[t] + r * humanWealth
    c.push(ct)
    a.push((1 + r) * (a[t] + y[t] - ct))
  }

  return { y, c, a }
})

const piW = 700
const piH = 220
const piM = { t: 12, r: 16, b: 32, l: 50 }
const piIW = piW - piM.l - piM.r
const piIH = piH - piM.t - piM.b

const piXScale = computed(() =>
  d3.scaleLinear().domain([0, pi_T.value]).range([0, piIW])
)
const piYScale = computed(() => {
  const allVals = [...permanentIncome.value.y, ...permanentIncome.value.c]
  const [lo, hi] = d3.extent(allVals) as [number, number]
  const pad = Math.max((hi - lo) * 0.12, 0.1)
  return d3.scaleLinear().domain([lo - pad, hi + pad]).range([piIH, 0])
})
const piXTicks = computed(() => piXScale.value.ticks(8))
const piYTicks = computed(() => piYScale.value.ticks(5))

// ═══════════════════════════════════════════════════════════════
// SECTION 6: POLICY IMPROVEMENT vs RICCATI ITERATION (§5.2.2–5.2.3)
// Book sign convention: u_t = −F x_t, v(x) = −P x². Normalisation b = r = 1
// (P scales with r; rescaling u absorbs b), so only a, q, β matter.
// ═══════════════════════════════════════════════════════════════

const hw_a = ref(1.0)
const hw_q = ref(1.0)
const hw_beta = ref(0.95)
const hw_F0 = ref(1.6)

/** Policy evaluation (5.2.10), scalar: P_F = (r + qF²) / (1 − β(a − bF)²), ∞ if F is not stabilizing */
function hwEval(F: number): number {
  const g = hw_a.value - F
  const den = 1 - hw_beta.value * g * g
  return den > 0 ? (1 + hw_q.value * F * F) / den : Infinity
}
/** Policy improvement (5.2.11), scalar: F = βabP / (q + βb²P) */
function hwImprove(P: number): number {
  return (hw_beta.value * hw_a.value * P) / (hw_q.value + hw_beta.value * P)
}
/** Riccati map (5.2.9), scalar */
function hwRiccati(P: number): number {
  const a = hw_a.value, q = hw_q.value, be = hw_beta.value
  return 1 + be * a * a * P - (be * a * P) ** 2 / (q + be * P)
}

// Closed form: βb²P² + [q(1 − βa²) − βb²r]P − rq = 0 (positive root)
const hwPstar = computed(() => {
  const a = hw_a.value, q = hw_q.value, be = hw_beta.value
  const B = q * (1 - be * a * a) - be
  return (-B + Math.sqrt(B * B + 4 * be * q)) / (2 * be)
})
const hwFstar = computed(() => hwImprove(hwPstar.value))
const hwRoot = computed(() => hw_a.value - hwFstar.value)
const hwStable = computed((): [number, number] => {
  const s = 1 / Math.sqrt(hw_beta.value)
  return [hw_a.value - s, hw_a.value + s]
})
const hwF0ok = computed(() => Number.isFinite(hwEval(hw_F0.value)))

const hwHoward = computed(() => {
  const out: { F: number; P: number }[] = []
  if (!hwF0ok.value) return out
  let F = hw_F0.value
  for (let j = 0; j < 12; j++) {
    const P = hwEval(F)
    out.push({ F, P })
    if (Math.abs(P - hwPstar.value) < 1e-13 * Math.max(1, hwPstar.value)) break
    F = hwImprove(P)
  }
  return out
})
const hwRiccatiPath = computed(() => {
  const out: number[] = [0]
  let P = 0
  for (let j = 0; j < 400; j++) {
    P = hwRiccati(P)
    out.push(P)
    if (Math.abs(P - hwPstar.value) < 1e-13 * Math.max(1, hwPstar.value)) break
  }
  return out
})
const hwTol = 1e-8
const hwRicIters = computed(() => hwRiccatiPath.value.findIndex((P) => Math.abs(P - hwPstar.value) < hwTol))
const hwHowIters = computed(() => hwHoward.value.findIndex((s) => Math.abs(s.P - hwPstar.value) < hwTol))

const hwCostCap = computed(() => {
  const P0 = hwHoward.value.length ? hwHoward.value[0].P : 0
  return Math.min(Math.max(3 * hwPstar.value, 1.15 * P0), 12 * hwPstar.value)
})
const hwCostSeries = computed((): PlotSeries[] => {
  const [lo, hi] = hwStable.value
  const pts: [number, number][] = []
  const N = 240
  for (let i = 1; i < N; i++) {
    const F = lo + ((hi - lo) * i) / N
    const P = hwEval(F)
    pts.push([F, P <= hwCostCap.value ? P : NaN])
  }
  return [{ name: 'P(F): cost of rule u = −Fx', points: pts, color: colors.accent }]
})
const hwCostMarkers = computed((): PlotMarker[] => {
  const out: PlotMarker[] = hwHoward.value.slice(0, 3).map((s, j) => ({
    x: s.F, y: s.P, label: j < 2 ? `F${'₀₁'[j]}` : undefined, color: colors.cyan, r: 4.5,
  }))
  out.push({ x: hwFstar.value, y: hwPstar.value, label: 'F*', color: colors.yellow, r: 5.5 })
  return out
})
const hwConvSeries = computed((): PlotSeries[] => {
  const lg = (e: number) => Math.log10(Math.max(e, 1e-14))
  const ric: [number, number][] = hwRiccatiPath.value.map((P, j) => [j, lg(Math.abs(P - hwPstar.value))])
  const how: [number, number][] = hwHoward.value.map((s, j) => [j, lg(Math.abs(s.P - hwPstar.value))])
  const out: PlotSeries[] = [{ name: 'Riccati iteration (5.2.9), P₀ = 0', points: ric, color: colors.accent }]
  if (how.length) {
    out.push({ name: 'policy improvement (5.2.10–11)', points: how, color: colors.cyan, width: 2.4 })
    out.push({ points: how, color: colors.cyan, kind: 'scatter', r: 3.5 })
  }
  return out
})
const hwConvXMax = computed(() => Math.max(10, Math.min(hwRiccatiPath.value.length - 1, 120)))

// ── Worked example 1: scalar Riccati equation in closed form
const ex5_a = ref(0.9)
const ex5_b = ref(1.0)
const ex5_r = ref(1.0)
const ex5_q = ref(0.5)
const ex5_beta = ref(0.95)
const ex5_c = ref(0.5)

const ex5RiccatiSteps = computed((): ExampleStep[] => {
  const a = ex5_a.value, b = ex5_b.value, r = ex5_r.value, q = ex5_q.value, be = ex5_beta.value, c = ex5_c.value
  const A2 = be * b * b
  const B1 = q * (1 - be * a * a) - be * b * b * r
  const C0 = -r * q
  const disc = B1 * B1 - 4 * A2 * C0
  const P = (-B1 + Math.sqrt(disc)) / (2 * A2)
  const F = (be * a * b * P) / (q + be * b * b * P)
  const root = a - b * F
  const d = (be * c * c * P) / (1 - be)
  const sgn = (x: number) => (x < 0 ? `- ${fmt(-x, 4)}` : `+ ${fmt(x, 4)}`)
  return [
    { title: 'Scalar Riccati equation (5.2.9 at a fixed point)', text: 'With one state and one control, $A = a$, $B = b$, $R = r$, $Q = q$, and the Riccati equation reads', latex: `P = r + \\beta a^2 P - \\frac{\\beta^2 a^2 b^2 P^2}{q + \\beta b^2 P}` },
    { title: 'Clear the denominator', text: 'Multiply both sides by $q + \\beta b^2 P$. The $\\beta^2 a^2 b^2 P^2$ terms cancel and a quadratic in $P$ is left:', latex: `\\beta b^2 P^2 + \\bigl[q(1-\\beta a^2) - \\beta b^2 r\\bigr]P - rq = 0 \\;\\Longrightarrow\\; ${fmt(A2, 4)}P^2 ${sgn(B1)}P ${sgn(C0)} = 0` },
    { title: 'Take the positive root', text: 'The constant term $-rq$ is negative, so the roots have opposite signs. The value function $-Px^2$ must be concave, so we keep the positive root:', latex: `P = \\frac{${fmt(-B1, 4)} + \\sqrt{${fmt(disc, 4)}}}{${fmt(2 * A2, 4)}}`, result: `P = ${fmt(P, 4)}` },
    { title: 'Feedback rule (5.3.6)', text: 'The optimal rule is $u_t = -Fx_t$ with', latex: `F = \\frac{\\beta a b P}{q + \\beta b^2 P} = \\frac{${fmt(be * a * b * P, 4)}}{${fmt(q + be * b * b * P, 4)}} = ${fmt(F, 4)}, \\qquad a - bF = ${fmt(root, 4)}`, result: `F = ${fmt(F, 4)}` },
    { title: 'Noise only shifts the constant (5.3.5)', text: `The closed-loop root $a - bF$ has modulus ${Math.abs(root) < 1 ? 'below one, so the controlled state returns to zero' : 'at least one, so the state is not stabilised (possible when $\\beta a^2$ is close to one and control is very costly)'}. With shock loading $c$, the value function is $v(x) = -Px^2 - d$ with`, latex: `d = \\frac{\\beta c^2 P}{1-\\beta} = \\frac{${fmt(be, 3)} \\times ${fmt(c * c, 4)} \\times ${fmt(P, 4)}}{${fmt(1 - be, 3)}} = ${fmt(d, 4)}`, result: `d = ${fmt(d, 4)}` },
  ]
})

// ── Worked example 2: policy improvement by hand (uses the section-6 sliders)
const ex5HowardSteps = computed((): ExampleStep[] => {
  const a = hw_a.value, q = hw_q.value, be = hw_beta.value
  const it = hwHoward.value
  const steps: ExampleStep[] = [
    { title: 'Policy evaluation (5.2.10)', text: 'For a fixed rule $u = -Fx$ the state follows $x_{t+1} = (a - bF)x_t$, so the cost is $P_F x_0^2$ with $P_F = r + qF^2 + \\beta(a-bF)^2 P_F$. With $b = r = 1$:', latex: `P_F = \\frac{1 + ${fmt(q, 2)}F^2}{1 - ${fmt(be, 3)}(${fmt(a, 2)} - F)^2}` },
  ]
  if (!it.length) {
    steps.push({ title: 'Starting rule is not stabilizing', text: `With $F_0 = ${fmt(hw_F0.value, 2)}$ we get $\\beta(a - F_0)^2 = ${fmt(be * (a - hw_F0.value) ** 2, 4)} \\ge 1$, so the discounted cost is infinite. Policy improvement must start from a rule in $(${fmt(hwStable.value[0], 3)},\\, ${fmt(hwStable.value[1], 3)})$.` })
    return steps
  }
  for (let j = 0; j < Math.min(3, it.length - 1); j++) {
    const s = it[j], nxt = it[j + 1]
    steps.push({
      title: `Round ${j + 1}`,
      text: `Evaluate $F_${j} = ${fmt(s.F, 4)}$, then improve with (5.2.11): $F_${j + 1} = \\beta a P_${j}/(q + \\beta P_${j})$.`,
      latex: `P_${j} = ${fmt(s.P, 6)} \\;\\Longrightarrow\\; F_${j + 1} = \\frac{${fmt(be * a * s.P, 4)}}{${fmt(q + be * s.P, 4)}} = ${fmt(nxt.F, 6)}`,
    })
  }
  const last = it[Math.min(3, it.length - 1)]
  steps.push({
    title: 'Compare with the Riccati solution',
    text: `After ${Math.min(3, it.length - 1)} improvement step(s) the error is $|P - P^*| = ${Math.abs(last.P - hwPstar.value).toExponential(2)}$. Riccati iteration from $P_0 = 0$ needs ${hwRicIters.value} steps to get within $10^{-8}$.`,
    result: `P^* = ${fmt(hwPstar.value, 6)},\\; F^* = ${fmt(hwFstar.value, 6)}`,
  })
  return steps
})
</script>

<template>
  <div class="chapter-page">
    <!-- Header -->
    <header class="ch-header">
      <div class="ch-num mono">Chapter 5</div>
      <h1 class="ch-title">LQ Dynamic Programming</h1>
      <p class="ch-subtitle">
        Linear-Quadratic regulator, Riccati equation, certainty equivalence, permanent income.
        <span class="text-accent">The workhorse of linear macro theory.</span>
      </p>
    </header>

    <ChapterIntro
      overview="Chapter 5 studies the special case where state transitions are linear and the return function is quadratic. This LQ structure yields closed-form solutions: the optimal policy is linear in the state, and the value function is quadratic. LQ DP is the workhorse for DSGE linearization, optimal control, and Ricardian equivalence proofs."
      :keyIdeas="[
        'The LQ problem: minimize Σ β^t (x\'Qx + u\'Ru) subject to x_{t+1} = Ax_t + Bu_t. The solution is a linear feedback rule u_t = -Fx_t where F depends on Q, R, A, B via the algebraic Riccati equation.',
        'The Riccati equation P = Q + β A\'PA − β A\'PB(R + β B\'PB)^{-1}B\'PA can be solved by iterating from P=0 (value function iteration for LQ problems). Convergence is guaranteed when (A,B) is stabilizable.',
        'LQ DP underlies the Kalman filter: the dual problem of optimal state estimation under Gaussian noise has exactly the same mathematical structure as optimal control, with the Riccati equation appearing in both.',
        'Certainty equivalence: in LQ models, optimal decisions don\'t depend on the variance of shocks — only their means matter. This breaks down with nonlinearities or non-quadratic preferences.'
      ]"
    />

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 1: RICCATI CONVERGENCE                           -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Riccati Convergence
        <span class="section-badge">FLAGSHIP VISUALIZATION</span>
      </h2>
      <p class="section-desc">
        The discrete algebraic Riccati equation (DARE) gives the value function's curvature P*.
        Starting from P₀ = 0, iterate the Riccati operator until convergence.
        The optimal feedback gain F* = -(βabP*)/(q + βb²P*) stabilizes the system.
      </p>

      <!-- Key equations -->
      <div class="eq-grid">
        <EquationCard
          latex="P_{n+1} = r + \beta a^2 P_n - \frac{(\beta a b P_n)^2}{q + \beta b^2 P_n}"
          label="Riccati Iteration (Scalar)"
          tag="5.2.9"
          description="Iterating this operator from P₀=0 converges monotonically to P*."
          :highlight="true"
          purpose="The matrix-valued fixed-point equation whose solution P gives the optimal value function V(x) = x'Px."
          intuition="This is the LQ analogue of the Bellman equation. Solving for P is equivalent to finding the optimal value function. The unique positive-definite solution exists whenever (A,B) is stabilizable and (A,Q^{1/2}) is detectable."
          notation="P — value matrix (V(x) = x'Px); Q — state cost; R — control cost; A — state transition; B — control matrix; β — discount factor"
        />
        <EquationCard
          latex="u_t^* = F x_t, \quad F = -\frac{\beta a b P^*}{q + \beta b^2 P^*}"
          label="Optimal Linear Feedback"
          tag="5.3.6"
          description="The certainty-equivalent optimal control is linear in the state."
          color="var(--cyan)"
          purpose="The optimal control is a linear feedback rule: control u depends linearly on the current state x."
          intuition="The gain matrix F is computed from P via F = β(R+βB'PB)^{-1}B'PA. Certainty equivalence says this same rule is optimal under uncertainty (stochastic shocks) — the optimal response to the state doesn't depend on shock variance."
          notation="u_t — optimal control vector; F — feedback gain matrix; x_t — state vector; P — solution to Riccati equation"
        />
        <EquationCard
          latex="V(x) = -P^* x^2 - d, \quad d = \frac{\beta c^2 P^*}{1 - \beta}"
          label="Value Function"
          tag="5.3.4–5.3.5"
          description="Quadratic in x with curvature P*. The constant d captures future noise costs."
          color="var(--yellow)"
          purpose="Defines the quadratic stage return: Q penalizes state deviations, R penalizes control costs."
          intuition="The quadratic form is special: it means the optimal policy will be linear in the state. Small deviations are penalized lightly (quadratic near zero), large deviations heavily — a natural loss function for control problems."
          notation="x — state vector; u — control vector; Q — state penalty matrix (positive semidefinite); R — control penalty matrix (positive definite)"
        />
      </div>

      <!-- Parameters -->
      <div class="params-grid">
        <SliderControl v-model="lq_a" :min="0.1" :max="1.5" :step="0.05" label="a \text{ (state transition)}" />
        <SliderControl v-model="lq_b" :min="0.1" :max="2.0" :step="0.05" label="b \text{ (control effect)}" />
        <SliderControl v-model="lq_c" :min="0.0" :max="2.0" :step="0.05" label="c \text{ (noise scale)}" />
        <SliderControl v-model="lq_r" :min="0.1" :max="5.0" :step="0.1" label="r \text{ (state cost)}" />
        <SliderControl v-model="lq_q" :min="0.01" :max="2.0" :step="0.01" label="q \text{ (control cost)}" />
        <SliderControl v-model="lq_beta" :min="0.80" :max="0.99" :step="0.005" label="\beta \text{ (discount)}" />
      </div>

      <!-- Analytic reference values -->
      <div class="analytic-callout">
        <span class="text-muted">Analytic: </span>
        <span v-html="renderMath(`P^* = ${analyticP.toFixed(4)}`, false)" />
        <span class="sep" />
        <span v-html="renderMath(`F^* = ${analyticF.toFixed(4)}`, false)" />
        <span class="sep" />
        <span v-html="renderMath(`|a + bF^*| = ${Math.abs(lq_a + lq_b * analyticF).toFixed(4)}`, false)" />
        <span class="text-muted" style="font-size: 11px;">
          ({{ Math.abs(lq_a + lq_b * analyticF) < 1 ? 'stable' : 'UNSTABLE' }})
        </span>
      </div>

      <!-- Animation controls -->
      <StepAnimator
        :state="riccatiAnim.state.value"
        :iter="riccatiAnim.iter.value"
        :convergence="riccatiErrors.at(-1) ?? null"
        convergenceLabel="|P_{n+1}−P_n|"
        :maxIter="120"
        @play="riccatiAnim.play()"
        @pause="riccatiAnim.pause()"
        @step="riccatiAnim.step()"
        @reset="() => { riccatiAnim.reset(); resetRiccati() }"
      />

      <!-- Riccati P and Gain F charts side by side -->
      <div class="charts-row">
        <div class="chart-panel">
          <div class="chart-label">Riccati Value P<sub>n</sub> → P*</div>
          <svg viewBox="0 0 480 260" style="width:100%; height:auto">
            <g :transform="`translate(${ricM.l},${ricM.t})`">
              <!-- Grid -->
              <line v-for="t in ricXTicks" :key="'rxg-'+t"
                :x1="ricXScale(t)" :x2="ricXScale(t)" :y1="0" :y2="ricIH"
                stroke="var(--border)" />
              <line v-for="y in ricYTicks" :key="'ryg-'+y"
                :x1="0" :x2="ricIW" :y1="ricYScale(y)" :y2="ricYScale(y)"
                stroke="var(--border)" />

              <!-- P* reference line -->
              <line :x1="0" :x2="ricIW"
                :y1="ricYScale(analyticP)" :y2="ricYScale(analyticP)"
                stroke="var(--cyan)" stroke-dasharray="5 3" stroke-width="1.5" opacity="0.7" />
              <text :x="ricIW + 2" :y="ricYScale(analyticP) + 4"
                font-size="9" fill="var(--cyan)">P*</text>

              <!-- P path -->
              <path :d="makeRicPath()" fill="none" stroke="var(--accent)" stroke-width="2.5" />

              <!-- Dots at each iteration -->
              <circle v-for="(p, i) in riccatiHistory" :key="'pd-'+i"
                :cx="ricXScale(i)" :cy="ricYScale(p)"
                r="3" :fill="colors.accent"
                :opacity="i === riccatiHistory.length - 1 ? 1 : 0.4"
              />

              <!-- Legend -->
              <g transform="translate(4,4)">
                <rect x="0" y="0" width="90" height="36" rx="3" fill="var(--panel)" opacity="0.9" />
                <line x1="5" x2="20" y1="11" y2="11" stroke="var(--accent)" stroke-width="2.5" />
                <text x="24" y="14" font-size="9" fill="var(--muted)">P_n iterate</text>
                <line x1="5" x2="20" y1="25" y2="25" stroke="var(--cyan)" stroke-width="1.5" stroke-dasharray="5 3" />
                <text x="24" y="28" font-size="9" fill="var(--muted)">P* (DARE)</text>
              </g>

              <!-- Axes -->
              <g :transform="`translate(0,${ricIH})`">
                <line :x2="ricIW" stroke="var(--border)" />
                <text v-for="t in ricXTicks" :key="'rxt-'+t"
                  :x="ricXScale(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t }}</text>
                <text :x="ricIW/2" y="28" text-anchor="middle" font-size="9" fill="var(--muted)">iteration n</text>
              </g>
              <g>
                <line :y2="ricIH" stroke="var(--border)" />
                <text v-for="y in ricYTicks" :key="'ryt-'+y"
                  x="-5" :y="ricYScale(y)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ y.toFixed(2) }}</text>
              </g>
            </g>
          </svg>
        </div>

        <div class="chart-panel">
          <div class="chart-label">Optimal Gain F<sub>n</sub> → F*</div>
          <svg viewBox="0 0 480 260" style="width:100%; height:auto">
            <g :transform="`translate(${ricM.l},${ricM.t})`">
              <line v-for="t in ricXTicks" :key="'fxg-'+t"
                :x1="ricXScale(t)" :x2="ricXScale(t)" :y1="0" :y2="ricIH"
                stroke="var(--border)" />

              <!-- F* reference -->
              <line :x1="0" :x2="ricIW"
                :y1="gainYScale(analyticF)" :y2="gainYScale(analyticF)"
                stroke="var(--cyan)" stroke-dasharray="5 3" stroke-width="1.5" opacity="0.7" />
              <text :x="ricIW + 2" :y="gainYScale(analyticF) + 4"
                font-size="9" fill="var(--cyan)">F*</text>

              <!-- F path -->
              <path :d="makeGainPath()" fill="none" stroke="var(--yellow)" stroke-width="2.5" />

              <circle v-for="(f, i) in riccatiF" :key="'fd-'+i"
                :cx="ricXScale(i)" :cy="gainYScale(f)"
                r="3" :fill="colors.yellow"
                :opacity="i === riccatiF.length - 1 ? 1 : 0.4"
              />

              <g :transform="`translate(0,${ricIH})`">
                <line :x2="ricIW" stroke="var(--border)" />
                <text v-for="t in ricXTicks" :key="'fxt-'+t"
                  :x="ricXScale(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t }}</text>
                <text :x="ricIW/2" y="28" text-anchor="middle" font-size="9" fill="var(--muted)">iteration n</text>
              </g>
              <g>
                <line :y2="ricIH" stroke="var(--border)" />
                <text v-for="y in gainYScale.ticks(5)" :key="'fyt-'+y"
                  x="-5" :y="gainYScale(y)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ y.toFixed(3) }}</text>
              </g>
            </g>
          </svg>
        </div>
      </div>

      <!-- Convergence monitor -->
      <div class="convergence-row">
        <ConvergenceMonitor :errors="riccatiErrors" :width="400" :height="130" label="|P_{n+1} − P_n|" />
        <div class="iteration-insight">
          <div class="insight-label">Riccati Insight</div>
          <p>
            The Riccati iteration converges <strong>monotonically</strong> from below: 0 = P₀ ≤ P₁ ≤ ... ≤ P*.
            Near P* the error shrinks by a factor of about β(a + bF*)² = {{ (lq_beta * (lq_a + lq_b * analyticF) ** 2).toFixed(3) }} per iteration.
          </p>
          <p class="mt-8">
            The closed-loop eigenvalue |a + bF*| = {{ Math.abs(lq_a + lq_b * analyticF).toFixed(4) }}
            controls how fast state disturbances decay.
            <template v-if="lq_q > lq_r">
              <br/><strong>High control cost q/r = {{ (lq_q / lq_r).toFixed(2) }}</strong> →
              weak feedback (|F| small), slow stabilization.
</template>
            <template v-else>
              <br/><strong>Low control cost q/r = {{ (lq_q / lq_r).toFixed(2) }}</strong> →
              aggressive feedback (|F| large), fast stabilization.
            </template>
          </p>
        </div>
      </div>
    </section>

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 2: OPTIMAL CONTROL PATH                          -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Optimal Control Simulation</h2>
      <p class="section-desc">
        The terracotta path shows x<sub>t</sub> under optimal feedback u<sub>t</sub> = F*x<sub>t</sub>.
        The dim path shows what happens with no control (u=0) — same noise realization.
      </p>

      <div class="params-grid">
        <SliderControl v-model="sim_x0" :min="-3" :max="5" :step="0.1" label="x_0 \text{ (initial state)}" />
        <SliderControl v-model="sim_T" :min="20" :max="200" :step="5" label="T \text{ (horizon)}" :decimals="0" />
        <SliderControl v-model="sim_seed" :min="1" :max="999" :step="1" label="\text{seed}" :decimals="0" />
      </div>

      <div class="charts-row">
        <!-- State path -->
        <div class="chart-panel">
          <div class="chart-label">State x<sub>t</sub></div>
          <svg viewBox="0 0 520 240" style="width:100%; height:auto">
            <g :transform="`translate(${simM.l},${simM.t})`">
              <line v-for="t in simXTicks" :key="'sxg-'+t"
                :x1="simXScale(t)" :x2="simXScale(t)" :y1="0" :y2="simIH"
                stroke="var(--border)" />
              <line v-for="y in simYTicksX" :key="'syg-'+y"
                :x1="0" :x2="simIW" :y1="simYScaleX(y)" :y2="simYScaleX(y)"
                stroke="var(--border)" />

              <!-- Zero line -->
              <line :x1="0" :x2="simIW" :y1="simYScaleX(0)" :y2="simYScaleX(0)"
                stroke="var(--dim)" stroke-dasharray="3 3" />

              <!-- Uncontrolled (dim) -->
              <path :d="makeLine(uncontrolledPath, simXScale, simYScaleX)" fill="none"
                stroke="var(--dim)" stroke-width="1.5" stroke-dasharray="4 3" opacity="0.6" />

              <!-- Optimal (accent) -->
              <path :d="makeLine(optimalPath.x, simXScale, simYScaleX)" fill="none"
                stroke="var(--accent)" stroke-width="2.5" />

              <!-- Deterministic CE path (cyan dashed) -->
              <path :d="makeLine(deterministicPath, simXScale, simYScaleX)" fill="none"
                stroke="var(--cyan)" stroke-width="1.5" stroke-dasharray="5 3" opacity="0.6" />

              <!-- Legend -->
              <g transform="translate(4,4)">
                <rect x="0" y="0" width="130" height="52" rx="3" fill="var(--panel)" opacity="0.9" />
                <line x1="5" x2="20" y1="11" y2="11" stroke="var(--accent)" stroke-width="2.5" />
                <text x="24" y="14" font-size="9" fill="var(--muted)">Optimal (F*x)</text>
                <line x1="5" x2="20" y1="25" y2="25" stroke="var(--dim)" stroke-width="1.5" stroke-dasharray="4 3" />
                <text x="24" y="28" font-size="9" fill="var(--muted)">No control</text>
                <line x1="5" x2="20" y1="39" y2="39" stroke="var(--cyan)" stroke-width="1.5" stroke-dasharray="5 3" />
                <text x="24" y="42" font-size="9" fill="var(--muted)">CE (det.)</text>
              </g>

              <g :transform="`translate(0,${simIH})`">
                <line :x2="simIW" stroke="var(--border)" />
                <text v-for="t in simXTicks" :key="'sxt-'+t"
                  :x="simXScale(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t }}</text>
                <text :x="simIW/2" y="28" text-anchor="middle" font-size="9" fill="var(--muted)">t</text>
              </g>
              <g>
                <line :y2="simIH" stroke="var(--border)" />
                <text v-for="y in simYTicksX" :key="'syt-'+y"
                  x="-5" :y="simYScaleX(y)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ y.toFixed(1) }}</text>
              </g>
            </g>
          </svg>
        </div>

        <!-- Control path -->
        <div class="chart-panel">
          <div class="chart-label">Control u<sub>t</sub> = F*x<sub>t</sub></div>
          <svg viewBox="0 0 520 240" style="width:100%; height:auto">
            <g :transform="`translate(${simM.l},${simM.t})`">
              <line v-for="t in simXTicks" :key="'uxg-'+t"
                :x1="simXScale(t)" :x2="simXScale(t)" :y1="0" :y2="simIH"
                stroke="var(--border)" />

              <!-- Zero line -->
              <line :x1="0" :x2="simIW" :y1="simYScaleU(0)" :y2="simYScaleU(0)"
                stroke="var(--dim)" stroke-dasharray="3 3" />

              <!-- Control path -->
              <path :d="makeLine(optimalPath.u, simXScale, simYScaleU)" fill="none"
                stroke="var(--yellow)" stroke-width="2" />

              <g :transform="`translate(0,${simIH})`">
                <line :x2="simIW" stroke="var(--border)" />
                <text v-for="t in simXTicks" :key="'uxt-'+t"
                  :x="simXScale(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t }}</text>
                <text :x="simIW/2" y="28" text-anchor="middle" font-size="9" fill="var(--muted)">t</text>
              </g>
              <g>
                <line :y2="simIH" stroke="var(--border)" />
                <text v-for="y in simYTicksU" :key="'uyt-'+y"
                  x="-5" :y="simYScaleU(y)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ y.toFixed(2) }}</text>
              </g>
            </g>
          </svg>
        </div>
      </div>

      <!-- Cost summary -->
      <div class="cost-summary">
        <div class="cost-item">
          <span class="cost-label">Total discounted cost</span>
          <span class="cost-val mono" v-html="renderMath(`\\sum \\beta^t (r x_t^2 + q u_t^2) = ${totalCost.toFixed(4)}`, false)" />
        </div>
        <div class="cost-item">
          <span class="cost-label">Theoretical minimum</span>
          <span class="cost-val mono" v-html="renderMath(`P^* x_0^2 + d = ${(analyticP * sim_x0 * sim_x0 + lq_beta * lq_c * lq_c * analyticP / (1 - lq_beta)).toFixed(4)}`, false)" />
        </div>
      </div>
    </section>

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 3: CERTAINTY EQUIVALENCE                         -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Certainty Equivalence</h2>

      <EquationCard
        latex="F^* = -\frac{\beta a b P^*}{q + \beta b^2 P^*} \quad \text{does not depend on } c"
        label="Certainty Equivalence Principle"
        tag="5.4.1"
        description="The optimal feedback gain F* is the same whether c=0 (deterministic) or c>0 (stochastic). The noise only affects the value function constant d, not the policy."
        :highlight="true"
        color="var(--green)"
        purpose="The optimal control is a linear feedback rule: control u depends linearly on the current state x."
        intuition="The gain matrix F is computed from P via F = β(R+βB'PB)^{-1}B'PA. Certainty equivalence says this same rule is optimal under uncertainty (stochastic shocks) — the optimal response to the state doesn't depend on shock variance."
        notation="u_t — optimal control vector; F — feedback gain matrix; x_t — state vector; P — solution to Riccati equation"
      />

      <div class="ce-insight">
        <div class="insight-label">Why This Matters</div>
        <p>
          The cyan dashed path in the state chart above is the <strong>deterministic</strong> optimum
          (same F*, c=0). The terracotta path is the stochastic realization with noise c={{ lq_c.toFixed(2) }}.
        </p>
        <p class="mt-8">
          <strong>Same policy</strong>, different outcomes. The planner doesn't "hedge" — the LQ structure
          guarantees that the optimal action at each state x<sub>t</sub> is the same regardless of future uncertainty.
          This is a special property of quadratic preferences + linear dynamics.
        </p>
        <p class="mt-8">
          In nonlinear models (Ch. 3), certainty equivalence fails — precautionary savings, risk premia,
          and state-dependent policies emerge. The LQ framework is the tractable benchmark.
        </p>
      </div>
    </section>

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 4: PERMANENT INCOME                              -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Permanent Income (Hall's Random Walk)</h2>
      <p class="section-desc">
        When β(1+r)=1, the LQ permanent income model yields Hall's result:
        consumption follows a random walk. Income fluctuations are smoothed via saving/borrowing.
      </p>

      <EquationCard
        latex="c_t = \frac{r}{1+r}\, a_t + \frac{r}{1+r-\rho}\, y_t \quad \Rightarrow \quad c_{t+1} - c_t = \frac{r}{1+r-\rho}\, w_{t+1}"
        label="Permanent Income Consumption"
        tag="5.6.3"
        description="Consumption = annuity value of total wealth (financial + human). Changes only with news about permanent income."
        color="var(--magenta)"
        purpose="The optimal consumption level equals the annuity value of all expected future income plus current wealth."
        intuition="Hall's (1978) insight: under quadratic utility, consumption today equals lifetime average income. News about future income causes a permanent shift in consumption — the random-walk result. Temporary windfalls barely move consumption."
        notation="c_t — consumption; r — real interest rate; a_t — financial assets; y_t — current income; ρ — income persistence parameter"
      />

      <div class="params-grid">
        <SliderControl v-model="pi_r_income" :min="0.01" :max="0.15" :step="0.005" label="r \text{ (interest rate)}" />
        <SliderControl v-model="pi_rho" :min="0.5" :max="0.99" :step="0.01" label="\rho \text{ (income persistence)}" />
        <SliderControl v-model="pi_sigma" :min="0.05" :max="0.5" :step="0.01" label="\sigma \text{ (income shock)}" />
        <SliderControl v-model="pi_seed" :min="1" :max="999" :step="1" label="\text{seed}" :decimals="0" />
      </div>

      <div class="chart-panel">
        <div class="chart-label">Income y<sub>t</sub> vs Consumption c<sub>t</sub></div>
        <svg viewBox="0 0 700 220" style="width:100%; height:auto">
          <g :transform="`translate(${piM.l},${piM.t})`">
            <line v-for="t in piXTicks" :key="'pixg-'+t"
              :x1="piXScale(t)" :x2="piXScale(t)" :y1="0" :y2="piIH"
              stroke="var(--border)" />
            <line v-for="y in piYTicks" :key="'piyg-'+y"
              :x1="0" :x2="piIW" :y1="piYScale(y)" :y2="piYScale(y)"
              stroke="var(--border)" />

            <!-- Income (volatile) -->
            <path :d="makeLine(permanentIncome.y, piXScale, piYScale)" fill="none"
              stroke="var(--dim)" stroke-width="1.5" opacity="0.7" />

            <!-- Consumption (smooth) -->
            <path :d="makeLine(permanentIncome.c, piXScale, piYScale)" fill="none"
              stroke="var(--magenta)" stroke-width="2.5" />

            <!-- Legend -->
            <g transform="translate(4,4)">
              <rect x="0" y="0" width="100" height="36" rx="3" fill="var(--panel)" opacity="0.9" />
              <line x1="5" x2="20" y1="11" y2="11" stroke="var(--dim)" stroke-width="1.5" />
              <text x="24" y="14" font-size="9" fill="var(--muted)">Income y_t</text>
              <line x1="5" x2="20" y1="25" y2="25" stroke="var(--magenta)" stroke-width="2.5" />
              <text x="24" y="28" font-size="9" fill="var(--muted)">Consumption c_t</text>
            </g>

            <g :transform="`translate(0,${piIH})`">
              <line :x2="piIW" stroke="var(--border)" />
              <text v-for="t in piXTicks" :key="'pixt-'+t"
                :x="piXScale(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t }}</text>
              <text :x="piIW/2" y="28" text-anchor="middle" font-size="9" fill="var(--muted)">t</text>
            </g>
            <g>
              <line :y2="piIH" stroke="var(--border)" />
              <text v-for="y in piYTicks" :key="'piyt-'+y"
                x="-5" :y="piYScale(y)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ y.toFixed(2) }}</text>
            </g>
          </g>
        </svg>
      </div>

      <div class="iteration-insight">
        <div class="insight-label">Permanent Income Insight</div>
        <p>
          <strong>High ρ = {{ pi_rho.toFixed(2) }}</strong>: income shocks are persistent →
          consumption tracks income more closely (both have similar variance).
        </p>
        <p class="mt-8">
          <strong>Low ρ</strong>: income shocks are transitory → consumption is much smoother than income
          (the consumer "sees through" temporary fluctuations).
        </p>
        <p class="mt-8">
          This LQ permanent income model is the foundation for the self-insurance problem (Ch. 17)
          and Bewley models (Ch. 18), where borrowing constraints break certainty equivalence.
        </p>
      </div>
    </section>

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 5: LQ MATRIX EQUATIONS                           -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">LQ Control — General Matrix Equations</h2>
      <p class="section-desc">
        The scalar results above extend directly to the multivariate case. These are the equations
        implemented in QuantEcon's <code>LQ</code> class and used throughout the book for
        Stackelberg problems (Ch. 19), Ramsey policy (Ch. 20), and credible plans (Ch. 24–25).
      </p>
      <div class="eq-grid">
        <EquationCard
          latex="-\sum_{t=0}^{\infty} \beta^t (x_t' R x_t + u_t' Q u_t), \quad x_{t+1} = Ax_t + Bu_t + C\varepsilon_{t+1}"
          label="Discounted LQ Objective"
          tag="5.2.8"
          description="General multivariate optimal linear regulator. R penalizes states, Q penalizes controls. The stochastic term C does not affect the policy."
          :highlight="true"
          purpose="Defines the quadratic stage return: Q penalizes state deviations, R penalizes control costs."
          intuition="The quadratic form is special: it means the optimal policy will be linear in the state. Small deviations are penalized lightly (quadratic near zero), large deviations heavily — a natural loss function for control problems."
          notation="x — state vector; u — control vector; Q — state penalty matrix (positive semidefinite); R — control penalty matrix (positive definite)"
        />
        <EquationCard
          latex="P = R + \beta A'PA - \beta^2 A'PB(Q + \beta B'PB)^{-1}B'PA"
          label="Matrix Riccati Equation (DARE)"
          tag="5.2.9"
          description="The fixed point P* is found by iterating P_{n+1} = T(P_n) starting from P_0 = 0. Guarantees convergence under stabilizability."
          color="var(--cyan)"
          purpose="The matrix-valued fixed-point equation whose solution P gives the optimal value function V(x) = x'Px."
          intuition="This is the LQ analogue of the Bellman equation. Solving for P is equivalent to finding the optimal value function. The unique positive-definite solution exists whenever (A,B) is stabilizable and (A,Q^{1/2}) is detectable."
          notation="P — value matrix (V(x) = x'Px); Q — state cost; R — control cost; A — state transition; B — control matrix; β — discount factor"
        />
        <EquationCard
          latex="F = \beta(Q + \beta B'PB)^{-1} B'PA"
          label="Optimal Feedback Gain (Matrix)"
          tag="5.3.6"
          description="The optimal control u_t = -Fx_t. Same F for stochastic and deterministic problems — certainty equivalence."
          color="var(--yellow)"
          purpose="The optimal control is a linear feedback rule: control u depends linearly on the current state x."
          intuition="The gain matrix F is computed from P via F = β(R+βB'PB)^{-1}B'PA. Certainty equivalence says this same rule is optimal under uncertainty (stochastic shocks) — the optimal response to the state doesn't depend on shock variance."
          notation="u_t — optimal control vector; F — feedback gain matrix; x_t — state vector; P — solution to Riccati equation"
        />
        <EquationCard
          latex="d = \beta(1-\beta)^{-1}\operatorname{trace}(PCC')"
          label="Value Function Constant"
          tag="5.3.5"
          description="The noise enters only the additive constant d = β trace(PCC')/(1−β). The policy F is unchanged, confirming certainty equivalence."
          color="var(--green)"
          purpose="Defines the quadratic stage return: Q penalizes state deviations, R penalizes control costs."
          intuition="The quadratic form is special: it means the optimal policy will be linear in the state. Small deviations are penalized lightly (quadratic near zero), large deviations heavily — a natural loss function for control problems."
          notation="d — value function constant; P — Riccati solution; C — noise matrix; β — discount factor; trace(PCC') — noise-weighted curvature"
        />
      </div>
    </section>

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 6: POLICY IMPROVEMENT vs RICCATI ITERATION        -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Policy Improvement vs. Riccati Iteration
        <span class="section-badge">NEW</span>
      </h2>
      <p class="section-desc">
        Section 5.2.3 gives a second way to compute P: start from any stabilizing rule u = −F<sub>0</sub>x, find its cost
        P<sub>0</sub> by solving the Lyapunov-type equation (5.2.10), improve the rule with (5.2.11), and repeat. This is Howard's
        policy improvement algorithm. The left chart plots the cost P(F) of every stabilizing constant rule; the right chart
        compares how fast the two algorithms reach P*. This section uses the book's sign convention u = −Fx (so its F equals minus
        the F* shown in the Riccati section above) and normalises b = r = 1, which loses no generality because P scales with r
        and rescaling u absorbs b.
      </p>

      <div class="eq-grid">
        <EquationCard
          :latex="'P_j = R + F_j\' Q F_j + \\beta (A - BF_j)\' P_j (A - BF_j)'"
          label="Policy evaluation"
          tag="5.2.10"
          color="var(--cyan)"
          purpose="Gives the cost matrix P_j of following the fixed rule u = −F_j x forever, so that the discounted loss from state x is x′P_j x."
          intuition="Today's loss under the rule is x′(R + F′QF)x; tomorrow the state is (A − BF)x and the same rule costs P_j again, discounted by β. In the scalar case it solves to P = (r + qF²)/(1 − β(a − bF)²), finite only if β(a − bF)² < 1."
          notation="P_j — cost matrix of rule F_j; F_j — feedback rule u = −F_j x; R — state penalty; Q — control penalty; A, B — transition matrices; β — discount factor"
        />
        <EquationCard
          :latex="'F_{j+1} = \\beta (Q + \\beta B\' P_j B)^{-1} B\' P_j A'"
          label="Policy improvement"
          tag="5.2.11"
          color="var(--yellow)"
          purpose="Picks the best one-period deviation when the continuation is valued with the cost P_j of the current rule."
          intuition="This is a Newton step on the Riccati equation. Every new rule costs no more than the old one, and close to the solution the error is roughly squared at each round, so a handful of rounds is enough."
          notation="F_{j+1} — improved rule; P_j — cost of the current rule from (5.2.10); Q — control penalty; A, B — transition matrices; β — discount factor"
        />
        <EquationCard
          :latex="'A\'VA + C = V'"
          label="Discrete Lyapunov equation"
          purpose="The linear equation that the policy-evaluation step (5.2.10) has to solve, with A replaced by √β(A − BF) and C by R + F′QF."
          intuition="Its solution is V = Σ_k (A′)^k C A^k, which converges when all eigenvalues of A are inside the unit circle. That is why policy improvement must start from a stabilizing rule."
          notation="V — unknown symmetric matrix; A — stable square matrix; C — symmetric matrix"
        />
      </div>

      <div class="params-grid">
        <SliderControl v-model="hw_a" :min="0.5" :max="1.5" :step="0.05" label="a" />
        <SliderControl v-model="hw_q" :min="0.05" :max="5" :step="0.05" label="q \text{ (control cost)}" />
        <SliderControl v-model="hw_beta" :min="0.8" :max="0.99" :step="0.01" label="\beta" />
        <SliderControl v-model="hw_F0" :min="-0.5" :max="2.6" :step="0.05" label="F_0 \text{ (initial rule)}" />
      </div>

      <div class="stats-row">
        <div class="stat-card"><div class="stat-label">P* (positive root)</div><div class="stat-val" :style="{ color: colors.yellow }">{{ fmt(hwPstar, 4) }}</div></div>
        <div class="stat-card"><div class="stat-label">F* (u = −F*x)</div><div class="stat-val" :style="{ color: colors.yellow }">{{ fmt(hwFstar, 4) }}</div></div>
        <div class="stat-card"><div class="stat-label">closed-loop root a − F*</div><div class="stat-val" :style="{ color: colors.green }">{{ fmt(hwRoot, 4) }}</div></div>
        <div class="stat-card"><div class="stat-label">stabilizing F range</div><div class="stat-val" :style="{ color: colors.muted }">({{ fmt(hwStable[0], 2) }}, {{ fmt(hwStable[1], 2) }})</div></div>
        <div class="stat-card"><div class="stat-label">steps to |P − P*| &lt; 1e−8</div>
          <div class="stat-val">
            <span :style="{ color: colors.accent }">Riccati {{ hwRicIters >= 0 ? hwRicIters : '>400' }}</span>
            <span :style="{ color: colors.muted }"> · </span>
            <span :style="{ color: colors.cyan }">Howard {{ hwF0ok ? (hwHowIters >= 0 ? hwHowIters : '>11') : '—' }}</span>
          </div>
        </div>
      </div>
      <p v-if="!hwF0ok" class="section-desc" :style="{ color: colors.red }">
        F₀ = {{ fmt(hw_F0, 2) }} is not stabilizing: β(a − F₀)² = {{ fmt(hw_beta * (hw_a - hw_F0) ** 2, 3) }} ≥ 1, so its cost is infinite
        and policy improvement cannot start there. Move F₀ into the stabilizing range.
      </p>

      <div class="two-charts">
        <PlotXY :series="hwCostSeries" :markers="hwCostMarkers"
          :hlines="[{ value: hwPstar, label: 'P*', color: colors.yellow, dashed: true }]"
          :x-domain="hwStable" :y-domain="[0, hwCostCap]"
          x-label="feedback rule F (u = −Fx)" y-label="cost P(F)"
          title="Cost of each stabilizing rule (5.2.10)" legend="none" />
        <PlotXY :series="hwConvSeries" :x-domain="[0, hwConvXMax]" :y-domain="[-14, 1.5]" :y-decimals="0"
          x-label="iteration j" y-label="log₁₀ |P_j − P*|"
          title="Convergence to P*" legend="top-right" />
      </div>
      <p class="section-desc">
        Riccati iterates rise to P* from below (P<sub>j</sub> is the cost of a j-period problem), while policy-improvement iterates
        fall to P* from above (each P<sub>j</sub> is the cost of an actual stabilizing rule). The Riccati error shrinks by a roughly
        constant factor per step, close to β(a − F*)²; the policy-improvement error is roughly squared each round.
      </p>
    </section>

    <!-- WORKED EXAMPLES -->
    <section class="section">
      <h2 class="section-title">Worked Examples</h2>
      <WorkedExample title="Solving a scalar Riccati equation in closed form" reference="§5.2–5.3"
        problem="A scalar regulator has law of motion $x_{t+1} = ax_t + bu_t + c\,\epsilon_{t+1}$ and loss $\sum_t \beta^t (r x_t^2 + q u_t^2)$. Find $P$, the feedback rule $F$ and the constant $d$ in $v(x) = -Px^2 - d$ without iterating. Move the sliders to redo the calculation."
        :steps="ex5RiccatiSteps"
        conclusion="In the scalar case the algebraic Riccati equation is a quadratic, so $P$ has a closed form. The shock loading $c$ appears only in $d$, never in $P$ or $F$: this is certainty equivalence (§5.3.1).">
        <SliderControl v-model="ex5_a" :min="0.5" :max="1.5" :step="0.05" label="a" />
        <SliderControl v-model="ex5_b" :min="0.2" :max="2" :step="0.05" label="b" />
        <SliderControl v-model="ex5_r" :min="0.1" :max="3" :step="0.1" label="r" />
        <SliderControl v-model="ex5_q" :min="0.05" :max="3" :step="0.05" label="q" />
        <SliderControl v-model="ex5_beta" :min="0.8" :max="0.99" :step="0.01" label="\beta" />
        <SliderControl v-model="ex5_c" :min="0" :max="2" :step="0.05" label="c" />
      </WorkedExample>
      <WorkedExample title="Three rounds of policy improvement" reference="§5.2.3"
        problem="Using $a$, $q$, $\beta$ and the starting rule $F_0$ set by the sliders in the policy-improvement section above (with $b = r = 1$), run the algorithm (5.2.10)–(5.2.11) by hand."
        :steps="ex5HowardSteps"
        conclusion="Each round evaluates the current rule exactly and then improves it. Because the improvement step is a Newton step on the Riccati equation, the number of correct digits roughly doubles per round once the rule is close to $F^*$." />
    </section>

    <!-- EXERCISES -->
    <section class="section">
      <h2 class="section-title">Exercises</h2>
      <ExerciseCard number="5.A" title="The undiscounted scalar regulator" difficulty="easy" reference="eq. 5.2.6"
        prompt="Take the undiscounted problem ($\beta = 1$) with $A = B = R = Q = 1$. Solve the algebraic Riccati equation $P = R + A'PA - A'PB(Q + B'PB)^{-1}B'PA$ for the positive $P$."
        :answer="(1 + Math.sqrt(5)) / 2" answer-label="$P =$"
        :hints="['In the scalar case the equation is $P = 1 + P - P^2/(1+P)$.', 'Cancel $P$ on both sides: $P^2 = 1 + P$.']"
        :solution="['Substituting the scalars gives $P = 1 + P - \\frac{P^2}{1+P}$, so $\\frac{P^2}{1+P} = 1$, i.e. $P^2 - P - 1 = 0$.', 'The positive root is $P = (1 + \\sqrt5)/2 \\approx 1.6180$, the golden ratio. The rule is $F = P/(1+P) \\approx 0.6180$ and the closed-loop root is $1 - F \\approx 0.382$.']" />
      <ExerciseCard number="5.B" title="The cost of noise" difficulty="easy" reference="eq. 5.3.5"
        prompt="A scalar regulator has $P = 2$, $\beta = 0.95$ and shock loading $C = 0.5$. Compute the constant $d = \beta(1-\beta)^{-1}\operatorname{trace}(PCC')$ in $v(x) = -x'Px - d$."
        :answer="0.95 * 0.25 * 2 / 0.05" answer-label="$d =$"
        :hints="['In the scalar case $\\operatorname{trace}(PCC\') = PC^2$.']"
        :solution="['$PC^2 = 2 \\times 0.25 = 0.5$ and $\\beta/(1-\\beta) = 0.95/0.05 = 19$.', 'So $d = 19 \\times 0.5 = 9.5$. This is the expected discounted loss caused by shocks that the planner cannot offset; it does not affect the rule $F$.']" />
      <ExerciseCard number="5.C" title="Evaluating a suboptimal rule" difficulty="medium" reference="eq. 5.2.10"
        prompt="Let $a = b = r = q = 1$ and $\beta = 0.95$. The planner follows the fixed rule $u_t = -0.5\,x_t$. Compute the cost coefficient $P_F$ such that the discounted loss from state $x_0$ is $P_F x_0^2$."
        :answer="1.25 / (1 - 0.95 * 0.25)" answer-label="$P_F =$"
        :hints="['Under the rule the state follows $x_{t+1} = (a - bF)x_t = 0.5\\,x_t$.', 'Scalar (5.2.10): $P_F = r + qF^2 + \\beta(a - bF)^2 P_F$.']"
        :solution="['Per-period loss is $(r + qF^2)x_t^2 = 1.25\\,x_t^2$ and $x_t = 0.5^t x_0$.', '$P_F = 1.25 + 0.95 \\times 0.25\\,P_F$, so $P_F = 1.25/0.7625 \\approx 1.6393$.', 'The optimal cost is $P^* \\approx 1.6037$, so this rule is slightly worse than optimal, as it must be.']" />
      <ExerciseCard number="5.D" title="One step of policy improvement" difficulty="hard" reference="eq. 5.2.11"
        prompt="Continue Exercise 5.C. Apply one policy-improvement step $F_1 = \beta(Q + \beta B'P_0B)^{-1}B'P_0A$ with $P_0 = P_F$ from 5.C. What is $F_1$?"
        :answer="0.95 * (1.25 / 0.7625) / (1 + 0.95 * (1.25 / 0.7625))" answer-label="$F_1 =$"
        :hints="['Scalar form: $F_1 = \\beta a b P_0/(q + \\beta b^2 P_0)$.', 'Use $P_0 \\approx 1.6393$ and $\\beta P_0 \\approx 1.5574$.']"
        :solution="['$\\beta P_0 = 0.95 \\times 1.6393 = 1.5574$, so $F_1 = 1.5574/2.5574 \\approx 0.6090$.', 'The optimal rule is $F^* \\approx 0.6037$. One step moved the rule from an error of $0.104$ to $0.005$; a second step (evaluate $F_1$, improve again) gives $F_2 \\approx 0.60374$, an error of about $10^{-5}$.']" />
      <ExerciseCard number="5.E" title="Doubling the shock loading" difficulty="easy" reference="§5.3.1"
        prompt="In the stochastic optimal linear regulator, the volatility matrix $C$ is replaced by $2C$ and nothing else changes. What happens to the optimal rule $F$ and to the constant $d$?"
        :choices="['$F$ doubles and $d$ doubles.', '$F$ is unchanged and $d$ is multiplied by 4.', '$F$ is unchanged and $d$ doubles.', 'Both $F$ and $d$ are unchanged.']"
        :correct-choice="1"
        :hints="['Which of the formulas (5.3.5) and (5.3.6) contain $C$?']"
        :solution="['$F = \\beta(Q + \\beta B\'PB)^{-1}B\'PA$ and the Riccati equation for $P$ do not involve $C$, so the rule is unchanged (certainty equivalence).', '$d = \\beta(1-\\beta)^{-1}\\operatorname{trace}(PCC\')$ is quadratic in $C$, so replacing $C$ by $2C$ multiplies $d$ by 4.']" />
      <ExerciseCard number="5.F" title="Consumption response to an income shock" difficulty="medium"
        prompt="In the permanent-income model above, $\beta(1+r) = 1$, income follows $y_{t+1} = \rho y_t + w_{t+1}$, and wealth evolves as $a_{t+1} = (1+r)(a_t + y_t - c_t)$, so $c_t = \frac{r}{1+r}a_t + \frac{r}{1+r-\rho}y_t$. With $r = 0.04$ and $\rho = 0.9$, by how much does consumption rise after a unit income innovation $w_{t+1} = 1$?"
        :answer="0.04 / 0.14" answer-label="$\Delta c =$"
        :hints="['Consumption changes only with news: $c_{t+1} - c_t = \\frac{r}{1+r-\\rho}\\,w_{t+1}$.', 'Equivalently, the innovation raises human wealth by $(1+r)/(1+r-\\rho)$ and consumption is the annuity value $r/(1+r)$ of that.']"
        :solution="['A unit innovation raises the present value of future income by $\\sum_j \\rho^j/(1+r)^j = (1+r)/(1+r-\\rho) = 1.04/0.14 = 7.4286$.', 'Consumption rises by the annuity value $\\frac{r}{1+r} \\times 7.4286 = \\frac{0.04}{1.04} \\times 7.4286 \\approx 0.2857 = r/(1+r-\\rho)$.', 'With $\\rho = 0$ the response would be only $r/(1+r) \\approx 0.038$; with $\\rho \\to 1$ it approaches 1.']" />
    </section>

  <EquationDrawer :chapter="5" />
  </div>
</template>

<style scoped>

.ch-header { border-bottom: 1px solid var(--border); padding-bottom: 20px; }
.ch-num { font-size: 11px; color: var(--accent); font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; margin-bottom: 4px; }
.ch-title { font-size: 26px; font-weight: 700; color: var(--text); margin-bottom: 6px; }
.ch-subtitle { font-size: 14px; color: var(--muted); }

.section { display: flex; flex-direction: column; gap: 16px; }
.section-title {
  font-size: 17px; font-weight: 600; color: var(--text);
  display: flex; align-items: center; gap: 10px;
}
.section-badge {
  font-size: 9px; font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase;
  color: var(--accent);
  background: color-mix(in srgb, var(--accent) 12%, transparent);
  border: 1px solid color-mix(in srgb, var(--accent) 30%, transparent);
  border-radius: 3px; padding: 2px 6px;
}
.section-desc { font-size: 13px; color: var(--muted); line-height: 1.6; }

.eq-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
  gap: 12px;
}

.params-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
  gap: 16px;
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 16px;
}

.analytic-callout {
  background: var(--panel);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 8px 14px;
  font-size: 12px;
  color: var(--muted);
  display: flex;
  align-items: center;
  gap: 12px;
  flex-wrap: wrap;
}
.sep { width: 1px; height: 16px; background: var(--border); }

.charts-row { display: flex; gap: 16px; flex-wrap: wrap; align-items: flex-start; }
.chart-panel {
  background: var(--card); border: 1px solid var(--border);
  border-radius: var(--radius); overflow: hidden; flex: 1; min-width: 300px;
}
.chart-label {
  padding: 8px 14px; font-size: 11px; font-weight: 600; color: var(--muted);
  border-bottom: 1px solid var(--border);
  text-transform: uppercase; letter-spacing: 0.06em;
}

.convergence-row { display: flex; gap: 16px; align-items: flex-start; flex-wrap: wrap; }

.iteration-insight, .ce-insight {
  flex: 1; min-width: 200px;
  background: var(--panel); border: 1px solid var(--border); border-radius: var(--radius);
  padding: 14px 16px; font-size: 12.5px; color: var(--muted); line-height: 1.7;
  display: flex; flex-direction: column; gap: 8px;
}
.insight-label {
  font-size: 10px; font-weight: 700; text-transform: uppercase;
  letter-spacing: 0.07em; color: var(--dim);
}

.cost-summary {
  display: flex; gap: 16px; flex-wrap: wrap;
}
.cost-item {
  background: var(--panel); border: 1px solid var(--border); border-radius: var(--radius);
  padding: 10px 16px; display: flex; flex-direction: column; gap: 4px; flex: 1; min-width: 200px;
}
.cost-label { font-size: 10px; color: var(--dim); text-transform: uppercase; letter-spacing: 0.06em; }
.cost-val { font-size: 13px; color: var(--text); }

.mt-8 { margin-top: 8px; }
.text-accent { color: var(--accent); }
.text-muted { color: var(--muted); }

.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; margin-top: 12px; }
.stats-row { display: flex; gap: 10px; flex-wrap: wrap; }
.stat-card {
  background: var(--panel); border: 1px solid var(--border); border-radius: var(--radius);
  padding: 8px 14px; flex: 1; min-width: 150px;
}
.stat-label { font-size: 10px; color: var(--dim); text-transform: uppercase; letter-spacing: 0.06em; margin-bottom: 4px; }
.stat-val { font-size: 15px; font-family: var(--font-mono, monospace); font-weight: 600; }
</style>