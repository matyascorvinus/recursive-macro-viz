<script setup lang="ts">
/**
 * Chapter 3: Dynamic Programming
 * Flagship visualization: Value Function Iteration animation
 * + Euler Equation Residuals + Benveniste-Scheinkman formula
 *
 * Model: Brock-Mirman (1972) — log utility, Cobb-Douglas technology
 *   V(k) = max_{k'} { log(Ak^α - k') + β V(k') }
 *   Closed-form: V*(k) = E + F ln(k),  F = α/(1-αβ)
 *   Policy:       k'*(k) = αβ A k^α
 */

import { ref, computed, watch, onUnmounted } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import StepAnimator from '@/components/StepAnimator.vue'
import ConvergenceMonitor from '@/components/ConvergenceMonitor.vue'
import { useAnimation } from '@/composables/useAnimation'
import { colors } from '@/theme/anthropic'
import { renderMath } from '@/composables/useMath'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import PlotXY, { type PlotSeries, type PlotMarker } from '@/components/PlotXY.vue'
import WorkedExample, { type ExampleStep } from '@/components/WorkedExample.vue'
import ExerciseCard from '@/components/ExerciseCard.vue'
import { fmt } from '@/composables/useMath'
import { useSeededRNG } from '@/composables/useSeededRNG'

// ── Parameters ──────────────────────────────────────────────
const beta  = ref(0.95)
const alpha = ref(0.36)
const A     = ref(1.0)
const gridN = ref(80)
const kMin  = ref(0.01)
const kMax  = ref(4.0)

// ── Grid + Analytic solution ─────────────────────────────────
function linspace(lo: number, hi: number, n: number): number[] {
  return Array.from({ length: n }, (_, i) => lo + (i / (n - 1)) * (hi - lo))
}

const grid = computed(() => linspace(kMin.value, kMax.value, gridN.value))

// Brock-Mirman closed form
const F_analytic = computed(() => alpha.value / (1 - alpha.value * beta.value))
const E_analytic = computed(() => {
  const Fv = F_analytic.value
  const b = beta.value
  const al = alpha.value
  const Av = A.value
  // v(k) = (1−β)^{-1} { ln[A(1−βα)] + βF ln(Aβα) } + F ln k   (book, §3.1.2)
  return (Math.log(Av * (1 - al * b)) + Fv * b * Math.log(al * b * Av)) / (1 - b)
})

const vAnalytic = computed(() =>
  grid.value.map((k) => E_analytic.value + F_analytic.value * Math.log(Math.max(k, 1e-10)))
)

const policyAnalytic = computed(() =>
  grid.value.map((k) => alpha.value * beta.value * A.value * Math.pow(k, alpha.value))
)

// ── VFI State Machine ────────────────────────────────────────
const vCurrent = ref<number[]>(new Array(gridN.value).fill(0))
const pCurrent = ref<number[]>(new Array(gridN.value).fill(0))
const errors = ref<number[]>([])
const vHistory = ref<number[][]>([[]])  // all past V for ghost trails

// Perform one Bellman iteration, return sup-norm error
function bellmanStep(V: number[], g: number[]): { newV: number[]; policy: number[]; err: number } {
  const n = g.length
  const newV = new Array(n)
  const policy = new Array(n)

  for (let i = 0; i < n; i++) {
    let bestVal = -Infinity
    let bestK = g[0]
    const out = A.value * Math.pow(g[i], alpha.value)

    for (let j = 0; j < n; j++) {
      const c = out - g[j]
      if (c <= 1e-10) continue
      const val = Math.log(c) + beta.value * V[j]
      if (val > bestVal) {
        bestVal = val
        bestK = g[j]
      }
    }
    newV[i] = isFinite(bestVal) ? bestVal : V[i]
    policy[i] = bestK
  }

  const err = Math.max(...newV.map((v, i) => Math.abs(v - V[i])))
  return { newV, policy, err }
}

// Reset VFI to initial state
function resetVFI() {
  vCurrent.value = new Array(gridN.value).fill(0)
  pCurrent.value = new Array(gridN.value).fill(0)
  errors.value = []
  vHistory.value = [vCurrent.value.slice()]
}

// Watch param changes → reset
watch([beta, alpha, A, gridN], () => {
  anim.reset()
  resetVFI()
})

// Animation
const anim = useAnimation({
  maxIter: 200,
  frameMs: 80,
  onStep: (iter) => {
    const g = grid.value
    const { newV, policy, err } = bellmanStep(vCurrent.value, g)
    vCurrent.value = newV
    pCurrent.value = policy
    errors.value = [...errors.value, err]
    // Keep last 8 iterations as ghost trails
    vHistory.value = [...vHistory.value.slice(-7), newV.slice()]
    return err > 1e-6
  },
})

onUnmounted(() => anim.reset())

// ── SVG dimensions ───────────────────────────────────────────
const W = 480
const H = 300
const m = { t: 16, r: 20, b: 40, l: 52 }
const iW = W - m.l - m.r
const iH = H - m.t - m.b

// ── Value Function Chart ─────────────────────────────────────
const xSc = computed(() =>
  d3.scaleLinear().domain([kMin.value, kMax.value]).range([0, iW])
)

const yScV = computed(() => {
  const allVals = [...vCurrent.value, ...vAnalytic.value].filter(isFinite)
  const [lo, hi] = d3.extent(allVals) as [number, number]
  return d3.scaleLinear().domain([lo * 1.02, hi * 0.98]).range([iH, 0]).nice()
})

function makePath(vals: number[]): string {
  const line = d3.line<number>()
    .x((_, i) => xSc.value(grid.value[i]))
    .y((v) => yScV.value(v))
    .defined((v) => isFinite(v))
    .curve(d3.curveBasis)
  return line(vals) ?? ''
}

const vCurrentPath   = computed(() => makePath(vCurrent.value))
const vAnalyticPath  = computed(() => makePath(vAnalytic.value))

// Ghost trail paths: older iterations dimmer
const ghostPaths = computed(() =>
  vHistory.value.slice(0, -1).map((vh, i) => ({
    d: makePath(vh),
    opacity: 0.08 + (i / vHistory.value.length) * 0.18,
  }))
)

const xTicks = computed(() => xSc.value.ticks(5))
const yTicksV = computed(() => yScV.value.ticks(5))

// ── Policy Function Chart ────────────────────────────────────
const yScP = computed(() => {
  const maxK = kMax.value * 0.9
  return d3.scaleLinear().domain([0, maxK]).range([iH, 0])
})

function makePolicyPath(vals: number[]): string {
  const line = d3.line<number>()
    .x((_, i) => xSc.value(grid.value[i]))
    .y((v) => yScP.value(v))
    .defined((v) => isFinite(v) && v >= 0)
    .curve(d3.curveBasis)
  return line(vals) ?? ''
}

const pCurrentPath  = computed(() => makePolicyPath(pCurrent.value))
const pAnalyticPath = computed(() => makePolicyPath(policyAnalytic.value))

const yTicksP = computed(() => yScP.value.ticks(5))

// 45-degree line
const diagPath = computed(() => {
  const lo = kMin.value
  const hi = Math.min(kMax.value, yScP.value.domain()[1])
  return `M${xSc.value(lo)},${yScP.value(lo)} L${xSc.value(hi)},${yScP.value(hi)}`
})

// ── Euler Residuals (across current policy) ──────────────────
const eulerResiduals = computed(() => {
  const g = grid.value
  const pol = pCurrent.value
  const al = alpha.value
  const b = beta.value
  const Av = A.value

  return g.map((k, i) => {
    const kPrime = pol[i]
    const c = Av * Math.pow(k, al) - kPrime
    if (c <= 0 || kPrime <= 0 || kPrime >= kMax.value * 0.98) return NaN

    // c' = A k'^α − g(k'), with g(k') linearly interpolated from the current policy
    let j = 0
    while (j < g.length - 2 && g[j + 1] < kPrime) j++
    const wgt = Math.min(1, Math.max(0, (kPrime - g[j]) / (g[j + 1] - g[j])))
    const kPrime2 = (1 - wgt) * pol[j] + wgt * pol[j + 1]
    const cPrime = Av * Math.pow(kPrime, al) - kPrime2

    if (cPrime <= 0) return NaN

    // Euler residual = β u'(c') f'(k') / u'(c) - 1 = β α A k'^{α-1} (c/c') - 1   (log utility)
    const MPK_prime = al * Av * Math.pow(kPrime, al - 1)
    const residual = b * MPK_prime * (c / cPrime) - 1
    return residual
  })
})

const yScR = computed(() => {
  const vals = eulerResiduals.value.filter(isFinite)
  const maxAbs = Math.max(d3.max(vals.map(Math.abs)) ?? 0.1, 0.01)
  return d3.scaleLinear().domain([-maxAbs, maxAbs]).range([iH, 0])
})

const yTicksR = computed(() => yScR.value.ticks(5))

function makeResidualPath(): string {
  const g = grid.value
  const res = eulerResiduals.value
  const line = d3.line<number>()
    .x((_, i) => xSc.value(g[i]))
    .y((v) => yScR.value(v))
    .defined((v) => isFinite(v))
    .curve(d3.curveBasis)
  return line(res) ?? ''
}

const residualPath = computed(() => makeResidualPath())

// ═══════════════════════════════════════════════════════════════
// SECTION 5: HOWARD POLICY IMPROVEMENT (Exercise 3.1, eqs. 3.1.12–3.1.14)
// Policy k' = h·y with y = A k^α. Value of following h forever (z = ln y, z' = ln A + α ln h + α z):
//   J_h(k) = ln(1−h)/(1−β) + β(ln A + α ln h)/((1−β)(1−αβ)) + (ln A + α ln k)/(1−αβ)
// Improvement: max_{k'} ln(y − k') + β J_h(k')  ⇒  k' = αβ y  for every h.
// ═══════════════════════════════════════════════════════════════
const hwAlpha = ref(0.33)
const hwBeta = ref(0.95)
const hwH0 = ref(0.6)
const hwK = ref(1)
const hwA = 1

function hwJ(h: number, k: number, al = hwAlpha.value, b = hwBeta.value): number {
  return Math.log(1 - h) / (1 - b) + (b * (Math.log(hwA) + al * Math.log(h))) / ((1 - b) * (1 - al * b))
    + (Math.log(hwA) + al * Math.log(k)) / (1 - al * b)
}
const hwStar = computed(() => hwAlpha.value * hwBeta.value)
const hwLoss = computed(() => hwJ(hwStar.value, 1) - hwJ(hwH0.value, 1))

const hwValueSeries = computed((): PlotSeries[] => {
  const pts: [number, number][] = []
  const N = 200
  for (let i = 1; i < N; i++) {
    const h = i / N
    pts.push([h, hwJ(h, hwK.value) - hwJ(hwStar.value, hwK.value)])
  }
  return [{ name: 'J_h(k) − J*(k)', points: pts, color: colors.accent }]
})
const hwValueMarkers = computed((): PlotMarker[] => [
  { x: hwStar.value, y: 0, label: 'h = αβ', color: colors.green, r: 5 },
  { x: hwH0.value, y: hwJ(hwH0.value, hwK.value) - hwJ(hwStar.value, hwK.value), label: 'h₀', color: colors.yellow, r: 5 },
])
const hwValueYMin = computed(() => {
  const atH0 = hwJ(hwH0.value, hwK.value) - hwJ(hwStar.value, hwK.value)
  return Math.max(-60, Math.min(-5, 1.6 * atH0))
})

// Saving rate implied at each iteration.
// VFI from v_0 = 0: v_n = E_n + F_n ln k with F_{n+1} = α(1 + βF_n); greedy policy s_{n+1} = βF_n/(1+βF_n).
// Policy iteration (Howard): s_0 = h₀, then s_1 = αβ (J_h has slope α/(1−αβ) in ln k for every h).
const HW_ITERS = 15
const hwIterSeries = computed((): PlotSeries[] => {
  const al = hwAlpha.value, b = hwBeta.value
  const vfi: [number, number][] = []
  let F = 0
  for (let n = 0; n <= HW_ITERS; n++) {
    vfi.push([n, (b * F) / (1 + b * F)])
    F = al * (1 + b * F)
  }
  const pi: [number, number][] = []
  for (let n = 0; n <= HW_ITERS; n++) pi.push([n, n === 0 ? hwH0.value : al * b])
  return [
    { name: 'value iteration (from v₀ = 0)', points: vfi, color: colors.accent, width: 2 },
    { name: 'policy iteration (from h₀)', points: pi, color: colors.cyan, width: 2, dashed: true },
    { name: '', points: vfi, color: colors.accent, kind: 'scatter', r: 3 },
    { name: '', points: pi, color: colors.cyan, kind: 'scatter', r: 3 },
  ]
})

// ═══════════════════════════════════════════════════════════════
// SECTION 6: STOCHASTIC BROCK–MIRMAN (§3.2, Exercise 3.1 setting)
// k_{t+1} = αβ A k_t^α θ_t, ln θ_t ~ N(0, σ²)  ⇒  ln k_{t+1} = ln(αβA) + α ln k_t + ln θ_t
// stationary ln k ~ N( ln(αβA)/(1−α), σ²/(1−α²) )
// ═══════════════════════════════════════════════════════════════
const sbSigma = ref(0.1)
const sbK0 = ref(0.02)
const sbSeed = ref(3)
const SB_T = 60
const SB_LONG = 4000

const sbMean = computed(() => Math.log(hwAlpha.value * hwBeta.value * hwA) / (1 - hwAlpha.value))
const sbSd = computed(() => sbSigma.value / Math.sqrt(1 - hwAlpha.value ** 2))

const sbSim = computed(() => {
  const al = hwAlpha.value, c0 = Math.log(hwAlpha.value * hwBeta.value * hwA)
  const rng = useSeededRNG(sbSeed.value)
  const eps = rng.normal(SB_LONG, 0, sbSigma.value)
  const path: [number, number][] = [], det: [number, number][] = []
  let lk = Math.log(sbK0.value), ld = Math.log(sbK0.value)
  for (let t = 0; t <= SB_T; t++) {
    path.push([t, Math.exp(lk)]); det.push([t, Math.exp(ld)])
    lk = c0 + al * lk + eps[t]
    ld = c0 + al * ld
  }
  // long run from the stationary mean, for the histogram
  let x = sbMean.value
  const draws: number[] = []
  for (let t = 0; t < SB_LONG; t++) { x = c0 + al * x + eps[t]; draws.push(x) }
  return { path, det, draws }
})
const sbPathSeries = computed((): PlotSeries[] => [
  { name: 'deterministic (σ = 0)', points: sbSim.value.det, color: colors.muted, dashed: true, width: 1.5 },
  { name: 'with TFP shocks', points: sbSim.value.path, color: colors.accent, width: 2 },
])
const sbHistSeries = computed((): PlotSeries[] => {
  const m = sbMean.value, sd = sbSd.value
  const lo = m - 4 * sd, hi = m + 4 * sd, nb = 30, bw = (hi - lo) / nb
  const counts = new Array(nb).fill(0)
  for (const d of sbSim.value.draws) {
    const b = Math.floor((d - lo) / bw)
    if (b >= 0 && b < nb) counts[b]++
  }
  const bars: [number, number][] = counts.map((c, i) => [lo + (i + 0.5) * bw, c / (SB_LONG * bw)])
  const dens: [number, number][] = []
  for (let i = 0; i <= 120; i++) {
    const x = lo + ((hi - lo) * i) / 120
    dens.push([x, Math.exp(-0.5 * ((x - m) / sd) ** 2) / (sd * Math.sqrt(2 * Math.PI))])
  }
  return [
    { name: `simulated ln k (${SB_LONG} periods)`, points: bars, color: colors.accent, kind: 'bar', opacity: 0.6 },
    { name: 'N(mean, σ²/(1−α²))', points: dens, color: colors.cyan, width: 2 },
  ]
})

// ── Worked example 1: guess and verify (3.1.12–3.1.14)
const gvAlpha = ref(0.33)
const gvBeta = ref(0.95)
const gvA = ref(1)
const guessSteps = computed((): ExampleStep[] => {
  const al = gvAlpha.value, b = gvBeta.value, Av = gvA.value
  const F = al / (1 - al * b)
  const E = (Math.log(Av * (1 - al * b)) + b * F * Math.log(al * b * Av)) / (1 - b)
  const kss = Math.pow(al * b * Av, 1 / (1 - al))
  return [
    { title: 'Guess (3.1.12)', text: 'Guess that the value function has the form $v(k) = E + F\\ln k$. The right side of the Bellman equation is then', latex: '\\max_{k\'}\\; \\ln(Ak^{\\alpha} - k\') + \\beta\\,(E + F \\ln k\')' },
    { title: 'First-order condition (3.1.13)', text: 'Differentiate with respect to $k\'$: $-1/(Ak^{\\alpha} - k\') + \\beta F/k\' = 0$, so', latex: '\\hat k = \\frac{\\beta F}{1 + \\beta F}\\,A k^{\\alpha}' },
    { title: 'Match the coefficient on ln k', text: 'Substitute $\\hat k$ back in. Both $\\ln(Ak^\\alpha - \\hat k)$ and $\\ln \\hat k$ are $\\alpha \\ln k$ plus constants, so the coefficient on $\\ln k$ on the right is $\\alpha(1 + \\beta F)$. Setting it equal to $F$:', latex: `F = \\alpha(1 + \\beta F) \\;\\Rightarrow\\; F = \\frac{\\alpha}{1 - \\alpha\\beta} = \\frac{${fmt(al, 2)}}{1 - ${fmt(al * b, 4)}}`, result: `F = ${fmt(F, 4)}` },
    { title: 'Policy (3.1.14)', text: 'Then $\\beta F/(1 + \\beta F) = \\alpha\\beta$:', latex: `\\hat k = \\alpha\\beta A k^{\\alpha} = ${fmt(al * b * Av, 4)}\\,k^{${fmt(al, 2)}}`, result: `\\text{saving rate } \\alpha\\beta = ${fmt(al * b, 4)}` },
    { title: 'Constant term', text: 'Matching constants gives', latex: `E = \\frac{\\ln[A(1-\\alpha\\beta)] + \\beta F \\ln(A\\alpha\\beta)}{1-\\beta} = \\frac{${fmt(Math.log(Av * (1 - al * b)), 4)} + ${fmt(b * F, 4)}\\times(${fmt(Math.log(al * b * Av), 4)})}{${fmt(1 - b, 3)}}`, result: `E = ${fmt(E, 4)}` },
    { title: 'Steady state', text: 'Setting $\\hat k = k$ in the policy:', latex: `k^* = (\\alpha\\beta A)^{1/(1-\\alpha)} = ${fmt(al * b * Av, 4)}^{${fmt(1 / (1 - al), 3)}}`, result: `k^* = ${fmt(kss, 4)}, \\quad v(k^*) = ${fmt(E + F * Math.log(kss), 4)}` },
  ]
})

// ── Worked example 2: one step of Howard's policy improvement (uses section 5 sliders)
const howardSteps = computed((): ExampleStep[] => {
  const al = hwAlpha.value, b = hwBeta.value, h0 = hwH0.value
  const G0 = Math.log(1 - h0) / (1 - b) + (b * al * Math.log(h0)) / ((1 - b) * (1 - al * b))
  return [
    { title: 'Evaluate the guessed policy', text: `Follow $k_{t+1} = h_0 A k_t^{\\alpha}$ with $h_0 = ${fmt(h0, 2)}$ forever (here $A = 1$). Then $c_t = (1-h_0)y_t$ and $\\ln y_{t+1} = \\ln A + \\alpha\\ln h_0 + \\alpha \\ln y_t$. Summing the discounted logs:`, latex: `J_0(k) = \\underbrace{\\frac{\\ln(1-h_0)}{1-\\beta} + \\frac{\\beta\\alpha\\ln h_0}{(1-\\beta)(1-\\alpha\\beta)}}_{=\\,${fmt(G0, 4)}} + \\frac{\\alpha}{1-\\alpha\\beta}\\ln k` },
    { title: 'Improvement step', text: 'Choose $k\'$ to maximise $\\ln(Ak^\\alpha - k\') + \\beta J_0(k\')$. Only the slope of $J_0$ in $\\ln k\'$ matters, and it is $\\alpha/(1-\\alpha\\beta)$ whatever $h_0$ is:', latex: '\\frac{1}{Ak^{\\alpha} - k\'} = \\frac{\\beta\\alpha}{(1-\\alpha\\beta)\\,k\'}' },
    { title: 'New policy', text: 'Solve the first-order condition for $k\'$:', latex: `k\' = \\alpha\\beta A k^{\\alpha} \\;\\Rightarrow\\; h_1 = \\alpha\\beta = ${fmt(al * b, 4)}`, result: 'h_1 = \\alpha\\beta \\text{ (the optimal policy 3.1.14)}' },
    { title: 'Value gained', text: 'The gain $J_1(k) - J_0(k)$ does not depend on $k$:', latex: `J_1 - J_0 = \\frac{\\ln\\frac{1-\\alpha\\beta}{1-h_0}}{1-\\beta} + \\frac{\\alpha\\beta\\ln\\frac{\\alpha\\beta}{h_0}}{(1-\\beta)(1-\\alpha\\beta)}`, result: `J_1 - J_0 = ${fmt(hwLoss.value, 4)}` },
  ]
})
</script>

<template>
  <div class="chapter-page">
    <!-- Header -->
    <header class="ch-header">
      <div class="ch-num mono">Chapter 3</div>
      <h1 class="ch-title">Dynamic Programming</h1>
      <p class="ch-subtitle">
        Bellman equation, Value Function Iteration, Euler equations, Benveniste-Scheinkman formula.
        <span class="text-accent">Model: Brock-Mirman (1972) — log utility + Cobb-Douglas.</span>
      </p>
    </header>

    <ChapterIntro
      overview="This is the core mathematical chapter of the book. Dynamic programming transforms an infinite-horizon optimization problem into a single functional equation — the Bellman equation. Chapter 3 proves existence and uniqueness of solutions via the contraction mapping theorem, and shows that value function iteration converges to the true value function."
      :keyIdeas="[
        'The Bellman equation V(x) = max_{a∈Γ(x)} { F(x,a) + βV(T(x,a)) } is a fixed-point equation on the space of bounded continuous functions. The discount factor β < 1 makes the Bellman operator a contraction.',
        'The contraction mapping theorem guarantees a unique fixed point and that iterating from any starting guess converges geometrically — each iteration cuts the error by a factor of β.',
        'The Benveniste-Scheinkman (envelope) theorem gives the derivative of the value function: V\'(x) = F_x(x, a*(x)). This lets us derive Euler equations from the Bellman without differentiating the max operator directly.',
        'Value function iteration vs. policy function iteration: VFI iterates on V; PFI iterates on the policy rule and is often much faster since evaluating a fixed policy only requires solving a linear system.'
      ]"
    />

    <!-- ── Core Equations ── -->
    <section class="section">
      <h2 class="section-title">Key Equations</h2>
      <div class="eq-grid">
        <EquationCard
          latex="V(k) = \max_{k' \in [0,\, Ak^\alpha]} \left\{ \ln(Ak^\alpha - k') + \beta V(k') \right\}"
          label="Bellman Equation"
          tag="3.1.5"
          description="The recursive formulation: today's value = today's utility + discounted tomorrow's value."
          :highlight="true"
          purpose="Decomposes the infinite-horizon problem into a single-period optimization plus a continuation value, giving a functional equation for V."
          intuition="The key insight of dynamic programming: if V* is the true value function, then V*(k) satisfies this equation. Conversely, any solution to this equation is V*. VFI exploits this by iterating T[V] until convergence."
          notation="V(k) — value function: lifetime utility given capital k; k' — next-period capital; A — total factor productivity; α — capital share; β — discount factor"
        />
        <EquationCard
          latex="k_{t+1}^*(k_t) = \alpha\beta A k_t^\alpha"
          label="Closed-Form Policy (Brock-Mirman)"
          tag="3.1.14"
          description="The exact optimal policy when utility is log and technology is Cobb-Douglas."
          color="var(--cyan)"
          purpose="Gives the exact optimal saving rule when utility is log and technology is Cobb-Douglas — a rare analytical solution."
          intuition="The agent always saves a fixed fraction αβ of output, regardless of capital. This is because income and substitution effects cancel exactly under log utility. The policy function is linear — a lucky coincidence."
          notation="k_{t+1}^* — optimal next-period capital; α — capital share in production; β — discount factor; A — TFP; k_t — current capital"
        />
        <EquationCard
          latex="V^*(k) = E + F \ln k, \quad F = \frac{\alpha}{1-\alpha\beta}"
          label="Closed-Form Value Function"
          tag="3.1.12"
          description="The VFI converges to this exact log-linear function. Use it to verify algorithm convergence."
          color="var(--yellow)"
          purpose="Gives the exact value function in the Brock-Mirman model, used to verify that VFI algorithms converge correctly."
          intuition="The value function is log-linear in capital. The coefficient F = α/(1-αβ) captures the infinite-horizon return to capital: a 1% increase in capital raises lifetime utility by F%. Use this as a benchmark to check numerical VFI."
          notation="V*(k) — optimal value function; E — constant term; F = α/(1-αβ) — slope of log-linear value function; k — capital"
        />
      </div>
    </section>

    <!-- ── Parameters ── -->
    <section class="section">
      <h2 class="section-title">Parameters</h2>
      <div class="params-grid">
        <SliderControl v-model="beta"  :min="0.80" :max="0.99" :step="0.005" label="\beta \text{ (discount)}" />
        <SliderControl v-model="alpha" :min="0.20" :max="0.60" :step="0.01"  label="\alpha \text{ (capital share)}" />
        <SliderControl v-model="A"     :min="0.5"  :max="3.0"  :step="0.05"  label="A \text{ (TFP)}" />
        <SliderControl v-model="gridN" :min="20"   :max="200"  :step="5"     label="N \text{ (grid points)}" :latex="true" />
      </div>

      <!-- Analytic F value -->
      <div class="analytic-callout">
        <span class="text-muted">Analytic: </span>
        <span v-html="renderMath(`F = \\frac{\\alpha}{1-\\alpha\\beta} = ${F_analytic.toFixed(4)}`, false)" />
        <span class="sep" />
        <span v-html="renderMath(`k'^* = \\alpha\\beta A k^\\alpha = ${(alpha * beta * A).toFixed(4)} k^\\alpha`, false)" />
      </div>
    </section>

    <!-- ── VFI Animation Controls ── -->
    <section class="section">
      <h2 class="section-title">Value Function Iteration
        <span class="section-badge">FLAGSHIP VISUALIZATION</span>
      </h2>
      <p class="section-desc">
        Watch the Bellman operator T converge to V*. Ghost trails show past iterations (dim = old, bright = new).
        The terracotta curve is the current iterate; the cyan dashed curve is the analytic solution.
      </p>

      <StepAnimator
        :state="anim.state.value"
        :iter="anim.iter.value"
        :convergence="errors.at(-1) ?? null"
        :maxIter="200"
        @play="anim.play()"
        @pause="anim.pause()"
        @step="anim.step()"
        @reset="() => { anim.reset(); resetVFI() }"
      />

      <div class="charts-row">
        <!-- Value Function Chart -->
        <div class="chart-panel">
          <div class="chart-label">Value Function V(k)</div>
          <svg viewBox="0 0 480 300" style="width:100%; height:auto">
            <g :transform="`translate(${m.l},${m.t})`">
              <!-- Grid -->
              <line v-for="t in xTicks" :key="`xg-${t}`"
                :x1="xSc(t)" :x2="xSc(t)" :y1="0" :y2="iH"
                stroke="var(--border)" stroke-width="1" />
              <line v-for="y in yTicksV" :key="`yg-${y}`"
                :x1="0" :x2="iW" :y1="yScV(y)" :y2="yScV(y)"
                stroke="var(--border)" stroke-width="1" />

              <!-- Ghost trails -->
              <path
                v-for="(g, gi) in ghostPaths"
                :key="`ghost-${gi}`"
                :d="g.d"
                fill="none"
                :stroke="colors.accent"
                stroke-width="1"
                :opacity="g.opacity"
              />

              <!-- Analytic solution (dashed cyan) -->
              <path :d="vAnalyticPath" fill="none" stroke="var(--cyan)"
                stroke-width="1.5" stroke-dasharray="5 3" opacity="0.8" />

              <!-- Current iterate (accent) -->
              <path :d="vCurrentPath" fill="none" stroke="var(--accent)" stroke-width="2.5" />

              <!-- Legend -->
              <g transform="translate(4,4)">
                <rect x="0" y="0" width="90" height="36" rx="3" fill="var(--panel)" opacity="0.85" />
                <line x1="5" x2="20" y1="11" y2="11" stroke="var(--accent)" stroke-width="2.5" />
                <text x="24" y="14" font-size="9" fill="var(--muted)">Current V</text>
                <line x1="5" x2="20" y1="25" y2="25" stroke="var(--cyan)"
                  stroke-width="1.5" stroke-dasharray="5 3" />
                <text x="24" y="28" font-size="9" fill="var(--muted)">Analytic V*</text>
              </g>

              <!-- Axes -->
              <g :transform="`translate(0,${iH})`">
                <line :x2="iW" stroke="var(--border)" />
                <text v-for="t in xTicks" :key="`xt-${t}`"
                  :x="xSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t }}</text>
                <text :x="iW/2" y="30" text-anchor="middle" font-size="9" fill="var(--muted)">k (capital)</text>
              </g>
              <g>
                <line :y2="iH" stroke="var(--border)" />
                <text v-for="y in yTicksV" :key="`yt-${y}`"
                  x="-5" :y="yScV(y)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ y.toFixed(1) }}</text>
              </g>
            </g>
          </svg>
        </div>

        <!-- Policy Function Chart -->
        <div class="chart-panel">
          <div class="chart-label">Policy Function k'(k)</div>
          <svg viewBox="0 0 480 300" style="width:100%; height:auto">
            <g :transform="`translate(${m.l},${m.t})`">
              <!-- Grid -->
              <line v-for="t in xTicks" :key="`xg-${t}`"
                :x1="xSc(t)" :x2="xSc(t)" :y1="0" :y2="iH"
                stroke="var(--border)" stroke-width="1" />
              <line v-for="y in yTicksP" :key="`yg-${y}`"
                :x1="0" :x2="iW" :y1="yScP(y)" :y2="yScP(y)"
                stroke="var(--border)" stroke-width="1" />

              <!-- 45° line -->
              <path :d="diagPath" fill="none" stroke="var(--dim)" stroke-width="1" stroke-dasharray="4 3" />

              <!-- Analytic policy (dashed cyan) -->
              <path :d="pAnalyticPath" fill="none" stroke="var(--cyan)"
                stroke-width="1.5" stroke-dasharray="5 3" opacity="0.8" />

              <!-- Current policy (yellow) -->
              <path :d="pCurrentPath" fill="none" stroke="var(--yellow)" stroke-width="2.5" />

              <!-- Steady state: k* where k'=k i.e. αβAk^α = k → k* = (αβA)^{1/(1-α)} -->
              <template v-if="F_analytic > 0">
                <circle
                  :cx="xSc(Math.pow(alpha * beta * A, 1 / (1 - alpha)))"
                  :cy="yScP(Math.pow(alpha * beta * A, 1 / (1 - alpha)))"
                  r="5"
                  fill="var(--green)"
                  stroke="var(--bg)"
                  stroke-width="2"
                />
                <text
                  :x="xSc(Math.pow(alpha * beta * A, 1 / (1 - alpha))) + 7"
                  :y="yScP(Math.pow(alpha * beta * A, 1 / (1 - alpha))) - 5"
                  font-size="9"
                  fill="var(--green)"
                >k*</text>
</template>

              <!-- Axes -->
              <g :transform="`translate(0,${iH})`">
                <line :x2="iW" stroke="var(--border)" />
                <text v-for="t in xTicks" :key="`xt-${t}`"
                  :x="xSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t }}</text>
                <text :x="iW/2" y="30" text-anchor="middle" font-size="9" fill="var(--muted)">k (capital)</text>
              </g>
              <g>
                <line :y2="iH" stroke="var(--border)" />
                <text v-for="y in yTicksP" :key="`yt-${y}`"
                  x="-5" :y="yScP(y)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ y.toFixed(2) }}</text>
                <text x="-36" :y="iH/2" text-anchor="middle" font-size="9" fill="var(--muted)">k'(k)</text>
              </g>
            </g>
          </svg>
        </div>
      </div>

      <!-- Convergence monitor -->
      <div class="convergence-row">
        <ConvergenceMonitor :errors="errors" :width="500" :height="130" />
        <div class="iteration-insight">
          <div class="insight-label">Iteration insight</div>
          <p>
            VFI converges at rate <strong>β = {{ beta.toFixed(3) }}</strong>.
            The contraction mapping theorem guarantees convergence since T is a
            contraction with modulus β on (C(K), ‖·‖<sub>∞</sub>).
          </p>
          <p class="mt-8">
            <strong>Howard's policy improvement</strong> (Ch.4) achieves the same
            V* in <em>dramatically</em> fewer iterations by switching from value
            evaluation to policy evaluation after each step.
          </p>
        </div>
      </div>
    </section>

    <!-- ── Euler Residuals ── -->
    <section class="section">
      <h2 class="section-title">Euler Equation Residuals</h2>
      <p class="section-desc">
        The Euler equation must hold exactly at the true optimum.
        These residuals measure how close the current VFI iterate is —
        they should collapse to zero as VFI converges.
      </p>

      <EquationCard
        latex="u'(c_t) = \beta R_{t+1} u'(c_{t+1}) \implies \frac{c_{t+1}}{c_t} = \beta \alpha A k_{t+1}^{\alpha-1}"
        label="Euler Equation (log utility)"
        tag="3.1 (Euler)"
        description="With log utility, u'(c)=1/c. The residual plotted below is βαAk'^{α-1}(c/c') - 1, with c' computed from the current policy at k'."
        purpose="States that the discounted expected return on any asset, weighted by marginal utility, must equal 1 at an optimum."
        intuition="If βE[R·u'(c')/u'(c)] < 1, you could increase welfare by consuming more today. Equality at the optimum means you are indifferent between consuming now and saving."
        notation="β — discount factor; R_{t+1} = αAk_{t+1}^{α-1} — gross return on capital; u'(c) = 1/c — marginal utility under log utility; c_t — consumption"
      />

      <div class="chart-panel">
        <div class="chart-label">Euler Residual: βαAk'<sup>α-1</sup>(c/c') − 1  across k</div>
        <svg viewBox="0 0 672 255" style="width:100%; height:auto">
          <g :transform="`translate(${m.l},${m.t})`">
            <line v-for="t in xTicks" :key="`xg-${t}`"
              :x1="xSc(t)" :x2="xSc(t)" :y1="0" :y2="iH * 0.85"
              stroke="var(--border)" stroke-width="1" />

            <!-- Zero line -->
            <line :x1="0" :x2="iW * 1.4 - m.l - m.r" :y1="yScR(0)" :y2="yScR(0)"
              stroke="var(--green)" stroke-width="1" stroke-dasharray="4 3" opacity="0.7" />

            <path :d="residualPath" fill="none" stroke="var(--magenta)" stroke-width="2" />

            <g :transform="`translate(0,${iH * 0.85})`">
              <line :x2="iW" stroke="var(--border)" />
              <text v-for="t in xTicks" :key="`xt-${t}`"
                :x="xSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t }}</text>
              <text :x="iW/2" y="30" text-anchor="middle" font-size="9" fill="var(--muted)">k</text>
            </g>
            <g>
              <line :y2="iH * 0.85" stroke="var(--border)" />
              <text v-for="y in yTicksR" :key="`yt-${y}`"
                x="-5" :y="yScR(y)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ y.toFixed(3) }}</text>
            </g>
          </g>
        </svg>
      </div>
    </section>

    <!-- ── Benveniste-Scheinkman ── -->
    <section class="section">
      <h2 class="section-title">Benveniste-Scheinkman Formula</h2>
      <EquationCard
        latex="V'(k) = u'(c^*(k)) \cdot f'(k) = \frac{1}{c^*(k)} \cdot \alpha A k^{\alpha-1}"
        label="Envelope Theorem for Value Functions"
        tag="3.2.5"
        description="The derivative of the value function equals today's marginal utility times the marginal product of capital. No need to differentiate through the policy function — the envelope theorem eliminates that term."
        :highlight="true"
        color="var(--yellow)"
        purpose="Gives the slope of the value function using only the current-period return, evaluated at the optimal policy."
        intuition="A small extra unit of capital can be consumed today, which is worth u'(c)f'(k). Any re-optimization of k' has only a second-order effect at the optimum, so it drops out. In the Brock-Mirman model this gives V'(k) = α/[(1−αβ)k] = F/k, the slope of the closed form."
        notation="V'(k) — derivative of value function; u'(c*) — marginal utility at optimal consumption; f'(k) — marginal product of capital; α — capital share; A — TFP"
      />
      <p class="section-desc">
        This formula is the bridge between the value-function approach and the Euler-equation approach.
        It underlies the stochastic Euler equation used throughout the book.
        In the Brock-Mirman case: V'(k) = F/k where F = α/(1-αβ).
      </p>
    </section>

    <!-- ── Stochastic Control & Additional Equations ── -->
    <section class="section">
      <h2 class="section-title">Stochastic Control &amp; Sequential Problems</h2>
      <p class="section-desc">
        Extending deterministic DP to stochastic environments. The objective and transition equation
        now include random shocks ε, but the Bellman structure is preserved.
      </p>
      <div class="eq-grid">
        <EquationCard
          latex="V(x_0) = \max_{\{u_t\}} \sum_{t=0}^{\infty} \beta^t r(x_t, u_t)"
          label="Sequential Problem"
          tag="3.1.3"
          description="Choose a policy sequence to maximize discounted sum of period returns. The DP approach converts this into a fixed-point problem."
          :highlight="true"
          purpose="Decomposes the infinite-horizon problem into a single-period optimization plus a continuation value, giving a functional equation for V."
          intuition="The key insight of dynamic programming: if V* is the true value function, then V*(k) satisfies this equation. Conversely, any solution to this equation is V*. VFI exploits this by iterating T[V] until convergence."
          notation="V(x_0) — lifetime value from initial state x_0; u_t — control at time t; x_t — state at time t; r(x,u) — period return; β — discount factor"
        />
        <EquationCard
          latex="E_0 \sum_{t=0}^{\infty} \beta^t r(x_t, u_t), \quad x_{t+1} = g(x_t, u_t, \varepsilon_{t+1})"
          label="Stochastic Control"
          tag="3.2.1"
          description="Adding uncertainty: the state transition now includes an i.i.d. shock. The Bellman operator becomes a conditional expectation."
          color="var(--cyan)"
          purpose="Decomposes the infinite-horizon problem into a single-period optimization plus a continuation value, giving a functional equation for V."
          intuition="The key insight of dynamic programming: if V* is the true value function, then V*(k) satisfies this equation. Conversely, any solution to this equation is V*. VFI exploits this by iterating T[V] until convergence."
          notation="E_0 — expectation at time 0; r(x_t,u_t) — period return; g — state transition; ε_{t+1} — i.i.d. shock; β — discount factor"
        />
        <EquationCard
          latex="v(k) = E + F \ln k, \quad \hat{k} = \beta\alpha A k^\alpha"
          label="Brock-Mirman Closed Form"
          tag="3.1.12–14"
          description="With log utility and Cobb-Douglas tech, the value function is log-linear and the policy is a fixed fraction αβ of output."
          color="var(--yellow)"
          purpose="Gives the exact value function in the Brock-Mirman model, used to verify that VFI algorithms converge correctly."
          intuition="The value function is log-linear in capital. The coefficient F = α/(1-αβ) captures the infinite-horizon return to capital: a 1% increase in capital raises lifetime utility by F%. Use this as a benchmark to check numerical VFI."
          notation="V*(k) — optimal value function; E — constant term; F = α/(1-αβ) — slope; k̂ — optimal next-period capital; α — capital share; β — discount factor; A — TFP"
        />
        <EquationCard
          latex="1 = \beta \frac{u'(c_{t+1})}{u'(c_t)} f'(k_{t+1})"
          label="Ramsey Euler Equation"
          tag="3.1 (Euler)"
          description="The stochastic Euler equation derived via Benveniste-Scheinkman. In equilibrium, discounted marginal utility gain from saving = 1."
          color="var(--green)"
          purpose="States that the discounted expected return on any asset, weighted by marginal utility, must equal 1 at an optimum."
          intuition="If βE[R·u'(c')/u'(c)] < 1, you could increase welfare by consuming more today. Equality at the optimum means you are indifferent between consuming now and saving."
          notation="β — discount factor; u'(c) — marginal utility of consumption; f'(k_{t+1}) — marginal product of capital (gross return); c_t — consumption"
        />
      </div>
    </section>

    <!-- ── SECTION 5: HOWARD POLICY IMPROVEMENT ── -->
    <section class="section">
      <h2 class="section-title">Policy Improvement in the Brock–Mirman Model <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        Exercise 3.1 asks you to start from an arbitrary saving rule k′ = h<sub>0</sub>Ak<sup>α</sup> and apply Howard's improvement step.
        The value of following any constant-saving-rate rule forever has the same log-linear form J<sub>h</sub>(k) = G(h) + α ln k/(1 − αβ);
        only the constant G(h) depends on h. Because the improvement step uses only the slope of J in ln k′, a single step lands exactly on the
        optimal rule αβ (3.1.14), whatever h<sub>0</sub> was. Value iteration from v<sub>0</sub> = 0 gets there only gradually. Here A = 1.
      </p>
      <div class="eq-grid">
        <EquationCard :latex="'J_0(k_0) = \\sum_{t=0}^{\\infty}\\beta^t \\ln\\left(A k_t^{\\alpha} - h_0 A k_t^{\\alpha}\\right)'" label="Value of a guessed policy (Exercise 3.1)"
          purpose="Evaluates the lifetime utility of following the fixed rule k_{t+1} = h₀Ak_t^α forever."
          intuition="Consumption is the share 1 − h₀ of output, and log output follows a linear difference equation. Summing gives G(h₀) + α ln k/(1 − αβ)."
          notation="h₀ — guessed saving rate; J₀ — value of the guessed policy; A — TFP; α — capital share" />
        <EquationCard :latex="'\\max_{k\'}\\; \\ln(Ak^{\\alpha} - k\') + \\beta J_0(k\')'" label="Improvement step" color="cyan"
          purpose="Chooses a new policy h₁ that is greedy with respect to the value of the old one."
          intuition="The first-order condition is 1/(Ak^α − k′) = βα/[(1 − αβ)k′], so k′ = αβAk^α. The old rule h₀ enters only through the constant G(h₀), which does not affect the maximiser."
          notation="k′ — next-period capital; J₀ — value of the previous policy" />
        <EquationCard :latex="'\\hat k = \\alpha\\beta A k^{\\alpha}'" label="Optimal policy" tag="3.1.14" color="yellow"
          purpose="The fixed point of policy iteration, reached after one improvement step."
          intuition="With log utility, income and substitution effects of a change in the return to saving cancel, so the saving rate is the constant αβ."
          notation="k̂ — optimal next-period capital; αβ — optimal saving rate" />
      </div>
      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="hwH0" :min="0.05" :max="0.95" :step="0.01" label="h_0" :decimals="2" />
          <SliderControl v-model="hwAlpha" :min="0.2" :max="0.6" :step="0.01" label="\alpha" :decimals="2" />
          <SliderControl v-model="hwBeta" :min="0.8" :max="0.99" :step="0.005" label="\beta" />
          <SliderControl v-model="hwK" :min="0.1" :max="3" :step="0.05" label="k" :decimals="2" />
        </div>
        <div class="stats-col">
          <div class="stat-card"><div class="stat-label">optimal saving rate αβ</div><div class="stat-val mono" :style="{ color: colors.green }">{{ fmt(hwStar, 4) }}</div></div>
          <div class="stat-card"><div class="stat-label">J₁(k) − J₀(k) (same for every k)</div><div class="stat-val mono" :style="{ color: colors.yellow }">{{ fmt(hwLoss, 4) }}</div></div>
        </div>
      </div>
      <div class="two-charts">
        <PlotXY :series="hwValueSeries" :markers="hwValueMarkers" :x-domain="[0, 1]" :y-domain="[hwValueYMin, 0.15 * Math.abs(hwValueYMin)]"
          x-label="saving rate h" y-label="J_h(k) − J*(k)" title="Lifetime value of a constant saving rate" legend="none" />
        <PlotXY :series="hwIterSeries" :x-domain="[0, 15]" :y-domain="[0, 1]" :x-decimals="0"
          :hlines="[{ value: hwStar, label: 'αβ', color: colors.green, dashed: true }]"
          x-label="iteration n" y-label="saving rate of the greedy policy" title="Value iteration vs policy iteration" legend="bottom-right" />
      </div>
    </section>

    <!-- ── SECTION 6: STOCHASTIC BROCK–MIRMAN ── -->
    <section class="section">
      <h2 class="section-title">Stochastic Growth: Capital Under TFP Shocks <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        Add an i.i.d. productivity shock, y = Ak<sup>α</sup>θ with ln θ ~ N(0, σ²), as in the stochastic control problem (3.2.1)–(3.2.2).
        With log utility the optimal rule is still k′ = αβy, so ln k<sub>t+1</sub> = ln(αβA) + α ln k<sub>t</sub> + ln θ<sub>t</sub> is an AR(1).
        Capital converges to a stationary distribution instead of a point: ln k ~ N(ln(αβA)/(1 − α), σ²/(1 − α²)).
        The left chart starts from k<sub>0</sub>; the right chart compares a long simulation with that normal density. α and β are shared with the section above.
      </p>
      <div class="eq-grid">
        <EquationCard :latex="'E_0 \\sum_{t=0}^{\\infty} \\beta^t r(x_t, u_t), \\qquad x_{t+1} = g(x_t, u_t, \\epsilon_{t+1})'" label="Stochastic control problem" tag="3.2.1–3.2.2"
          purpose="The planner now maximises expected discounted utility; the state transition depends on a random shock."
          intuition="The Bellman equation becomes V(x) = max_u {r(x,u) + βE[V(g(x,u,ε)) | x]}. Here the state is (k, θ) and only output y = Ak^αθ matters."
          notation="x_t — state (k_t, θ_t); u_t — control k_{t+1}; ε — shock ln θ" />
        <EquationCard :latex="'\\ln k_{t+1} = \\ln(\\alpha\\beta A) + \\alpha \\ln k_t + \\ln\\theta_t'" label="Law of motion of capital" color="cyan"
          purpose="Combines the optimal rule k′ = αβAk^αθ with the shock process."
          intuition="The persistence of log capital is α, the capital share. A shock to TFP today raises output, part αβ of which is saved, so its effect on capital decays at rate α."
          notation="θ_t — TFP shock, ln θ ~ N(0, σ²); α — capital share; β — discount factor" />
      </div>
      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="sbSigma" :min="0" :max="0.3" :step="0.005" label="\sigma" />
          <SliderControl v-model="sbK0" :min="0.005" :max="0.5" :step="0.005" label="k_0" />
          <button class="new-draw" @click="sbSeed++">New shock draw</button>
        </div>
        <div class="stats-col">
          <div class="stat-card"><div class="stat-label">deterministic steady state (αβA)^{1/(1−α)}</div><div class="stat-val mono" :style="{ color: colors.muted }">{{ fmt(Math.exp(sbMean), 4) }}</div></div>
          <div class="stat-card"><div class="stat-label">stationary sd of ln k</div><div class="stat-val mono" :style="{ color: colors.cyan }">{{ fmt(sbSd, 4) }}</div></div>
        </div>
      </div>
      <div class="two-charts">
        <PlotXY :series="sbPathSeries" :x-domain="[0, 60]" x-label="t" y-label="k_t" title="Capital path from k₀" legend="bottom-right" />
        <PlotXY v-if="sbSigma > 0" :series="sbHistSeries" x-label="ln k" y-label="density" title="Stationary distribution of ln k" legend="top-left"
          :vlines="[{ value: sbMean, label: 'mean', color: colors.muted, dashed: true }]" />
        <div v-else class="section-desc">With σ = 0 there is no randomness and capital converges to the deterministic steady state.</div>
      </div>
    </section>

    <!-- ── WORKED EXAMPLES ── -->
    <section class="section">
      <h2 class="section-title">Worked Examples</h2>
      <WorkedExample title="Guess and verify the Brock–Mirman value function" reference="§3.1.2"
        problem="Solve $v(k) = \max_{k'} \{\ln(Ak^{\alpha} - k') + \beta v(k')\}$ by guessing $v(k) = E + F\ln k$. Find $F$, the policy, the constant $E$ and the steady state."
        :steps="guessSteps"
        conclusion="The guess works because log utility and Cobb–Douglas technology keep everything log-linear. These closed forms are what the value-function-iteration animation above converges to.">
        <SliderControl v-model="gvAlpha" :min="0.2" :max="0.6" :step="0.01" label="\alpha" :decimals="2" />
        <SliderControl v-model="gvBeta" :min="0.8" :max="0.99" :step="0.005" label="\beta" />
        <SliderControl v-model="gvA" :min="0.5" :max="3" :step="0.05" label="A" :decimals="2" />
      </WorkedExample>
      <WorkedExample title="One step of Howard's policy improvement" reference="Exercise 3.1"
        problem="Use the sliders of the policy-improvement section above. Start from the rule $k_{t+1} = h_0 A k_t^{\alpha}$, evaluate it, and compute the improved rule $h_1$ and the gain in lifetime utility."
        :steps="howardSteps"
        conclusion="Policy iteration converges in one step here because every constant-saving-rate rule has a value function with the same slope in $\ln k$. In general policy iteration needs a few steps, but far fewer than value iteration." />
    </section>

    <!-- ── EXERCISES ── -->
    <section class="section">
      <h2 class="section-title">Exercises</h2>
      <ExerciseCard number="3.A" title="Steady-state capital" difficulty="easy" reference="eq. 3.1.14"
        prompt="In the Brock–Mirman model with $\alpha = 0.3$, $\beta = 0.95$ and $A = 1$, the optimal policy is $k' = \alpha\beta A k^{\alpha}$. Compute the steady-state capital stock."
        :answer="Math.pow(0.3 * 0.95, 1 / 0.7)" answer-label="$k^* =$"
        :hints="['Set $k = \\alpha\\beta A k^{\\alpha}$ and solve: $k^{1-\\alpha} = \\alpha\\beta A$.']"
        :solution="['$k^{1-\\alpha} = \\alpha\\beta A = 0.285$, so $k^* = 0.285^{1/0.7}$.', '$\\ln k^* = \\ln(0.285)/0.7 = -1.2553/0.7 = -1.7933$, so $k^* \\approx 0.1664$.']" />
      <ExerciseCard number="3.B" title="Slope of the value function" difficulty="easy" reference="eq. 3.1.12"
        prompt="With $\alpha = 0.36$ and $\beta = 0.95$, compute the coefficient $F$ in $v(k) = E + F\ln k$."
        :answer="0.36 / (1 - 0.36 * 0.95)" answer-label="$F =$"
        :hints="['$F = \\alpha/(1 - \\alpha\\beta)$.']"
        :solution="['$\\alpha\\beta = 0.342$, so $F = 0.36/0.658 \\approx 0.5471$.', 'A 1% increase in capital raises lifetime utility by about $0.0055$ utils: the direct effect $\\alpha$ on output today plus the discounted effects on all future output.']" />
      <ExerciseCard number="3.C" title="Benveniste–Scheinkman" difficulty="medium" reference="§3.2"
        prompt="For the same model ($\alpha = 0.36$, $\beta = 0.95$, $A = 1$), use the envelope formula $V'(k) = u'(c(k))\,f'(k)$ with $c(k) = (1-\alpha\beta)Ak^{\alpha}$ to compute $V'(2)$."
        :answer="0.36 / ((1 - 0.36 * 0.95) * 2)" answer-label="$V'(2) =$"
        :hints="['$u\'(c) = 1/c$ and $f\'(k) = \\alpha A k^{\\alpha-1}$.', 'The powers of $k$ cancel: $V\'(k) = \\alpha/[(1-\\alpha\\beta)k]$.']"
        :solution="['$V\'(k) = \\dfrac{\\alpha A k^{\\alpha-1}}{(1-\\alpha\\beta)A k^{\\alpha}} = \\dfrac{\\alpha}{(1-\\alpha\\beta)\\,k} = \\dfrac{F}{k}$.', 'At $k = 2$: $V\'(2) = 0.5471/2 \\approx 0.2736$. This matches the derivative of the closed form $E + F \\ln k$, as it must.']" />
      <ExerciseCard number="3.D" title="How many value iterations?" difficulty="medium" reference="§3.1"
        prompt="The Bellman operator is a contraction with modulus $\beta = 0.95$, so $\|V_n - V^*\| \le \beta^n \|V_0 - V^*\|$. What is the smallest number of iterations $n$ that guarantees the error has shrunk by a factor of $10^{-6}$?"
        :answer="270" :abs-tol="0.5" :rel-tol="0" answer-label="$n =$" :answer-decimals="0"
        :hints="['Solve $0.95^n \\le 10^{-6}$ by taking logs. Remember that $\\ln 0.95 < 0$ flips the inequality.']"
        :solution="['$n \\ln 0.95 \\le \\ln 10^{-6}$ gives $n \\ge \\ln(10^{-6})/\\ln(0.95) = -13.8155/-0.051293 = 269.34$.', 'So $n = 270$. With $\\beta = 0.99$ the same accuracy needs $1375$ iterations, which is why Chapter 4 looks at faster methods such as policy iteration.']" />
      <ExerciseCard number="3.E" title="The cost of a bad saving rule" difficulty="hard" reference="Exercise 3.1"
        prompt="In the Brock–Mirman model with $A = 1$, $\alpha = 0.3$, $\beta = 0.95$, a planner follows $k_{t+1} = 0.5\,k_t^{\alpha}$ forever instead of the optimal rule. Compute the loss in lifetime utility $J^*(k) - J_{0.5}(k)$ (it is the same for every $k$)."
        :answer="-((Math.log(0.5) - Math.log(1 - 0.285)) / 0.05 + 0.285 * (Math.log(0.5) - Math.log(0.285)) / (0.05 * (1 - 0.285)))"
        answer-label="$J^* - J_{0.5} =$"
        :hints="['For a constant saving rate $h$, $J_h(k) = \\dfrac{\\ln(1-h)}{1-\\beta} + \\dfrac{\\alpha\\beta\\ln h}{(1-\\beta)(1-\\alpha\\beta)} + \\dfrac{\\alpha\\ln k}{1-\\alpha\\beta}$ when $A = 1$.', 'Take the difference between $h = \\alpha\\beta = 0.285$ and $h = 0.5$; the $\\ln k$ terms cancel.']"
        :solution="['Consumption term: $[\\ln(0.715) - \\ln(0.5)]/0.05 = (-0.33547 + 0.69315)/0.05 = 7.1535$.', 'Saving term: $0.285\\,[\\ln 0.285 - \\ln 0.5]/(0.05 \\times 0.715) = 0.285 \\times (-0.56212)/0.03575 = -4.4813$.', 'Total: $J^* - J_{0.5} = 7.1535 - 4.4813 \\approx 2.6723$. Over-saving raises future output but costs more in forgone consumption.']" />
      <ExerciseCard number="3.F" title="Where policy improvement lands" difficulty="medium" reference="Exercise 3.1"
        prompt="Start Howard's algorithm in the Brock–Mirman model from any rule $k' = h_0 A k^{\alpha}$ with $h_0 \in (0,1)$. What is the improved rule $h_1$?"
        :choices="['$h_1 = h_0$: one step changes nothing.', '$h_1 = (h_0 + \\alpha\\beta)/2$: it moves halfway to the optimum.', '$h_1 = \\alpha\\beta$ for every $h_0$: it reaches the optimum in one step.', '$h_1$ depends on $k$, so the new rule is no longer a constant saving rate.']"
        :correct-choice="2"
        :hints="['How does $J_0(k)$ depend on $\\ln k$? Does that slope depend on $h_0$?']"
        :solution="['$J_0(k) = G(h_0) + \\frac{\\alpha}{1-\\alpha\\beta}\\ln k$: the slope in $\\ln k$ does not depend on $h_0$.', 'The improvement step maximises $\\ln(Ak^\\alpha - k\') + \\beta G(h_0) + \\frac{\\alpha\\beta}{1-\\alpha\\beta}\\ln k\'$, whose maximiser $k\' = \\alpha\\beta Ak^\\alpha$ does not involve $G(h_0)$. So $h_1 = \\alpha\\beta$, the optimal rule, and the algorithm has converged.']" />
    </section>

  <EquationDrawer :chapter="3" />
  </div>
</template>

<style scoped>

.ch-header {
  border-bottom: 1px solid var(--border);
  padding-bottom: 20px;
}
.ch-num { font-size: 11px; color: var(--accent); font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; margin-bottom: 4px; }
.ch-title { font-size: 26px; font-weight: 700; color: var(--text); margin-bottom: 6px; }
.ch-subtitle { font-size: 14px; color: var(--muted); }

.section { display: flex; flex-direction: column; gap: 16px; }
.section-title {
  font-size: 17px; font-weight: 600; color: var(--text);
  display: flex; align-items: center; gap: 10px;
}
.section-badge {
  font-size: 9px;
  font-weight: 700;
  letter-spacing: 0.08em;
  text-transform: uppercase;
  color: var(--accent);
  background: color-mix(in srgb, var(--accent) 12%, transparent);
  border: 1px solid color-mix(in srgb, var(--accent) 30%, transparent);
  border-radius: 3px;
  padding: 2px 6px;
}
.section-desc { font-size: 13px; color: var(--muted); line-height: 1.6; }

.eq-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
  gap: 12px;
}

.params-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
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
.sep {
  width: 1px;
  height: 16px;
  background: var(--border);
}

.charts-row {
  display: flex;
  gap: 16px;
  flex-wrap: wrap;
}
.chart-panel {
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  overflow: hidden;
  flex: 1;
  min-width: 300px;
}
.chart-label {
  padding: 8px 14px;
  font-size: 11px;
  font-weight: 600;
  color: var(--muted);
  border-bottom: 1px solid var(--border);
  text-transform: uppercase;
  letter-spacing: 0.06em;
}

.convergence-row {
  display: flex;
  gap: 16px;
  align-items: flex-start;
  flex-wrap: wrap;
}
.iteration-insight {
  flex: 1;
  min-width: 200px;
  background: var(--panel);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 14px 16px;
  font-size: 12.5px;
  color: var(--muted);
  line-height: 1.7;
  display: flex;
  flex-direction: column;
  gap: 8px;
}
.insight-label {
  font-size: 10px;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.07em;
  color: var(--dim);
}
.mt-8 { margin-top: 8px; }

/* New sections (visualizations, examples, exercises) */
.controls-row { display: flex; gap: 32px; align-items: flex-start; flex-wrap: wrap; }
.slider-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 8px 20px; min-width: 300px; flex: 1 1 380px; }
.stats-col { display: flex; flex-direction: column; gap: 10px; min-width: 220px; }
.stat-card { background: var(--card); border: 1px solid var(--border); border-radius: var(--radius); padding: 10px 14px; }
.stat-label { font-size: 11px; color: var(--muted); margin-bottom: 4px; }
.stat-val { font-size: 17px; font-weight: 600; }
.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; }
.new-draw { align-self: center; justify-self: start; background: transparent; border: 1px solid var(--border); color: var(--muted); border-radius: var(--radius); padding: 6px 12px; font-size: 12px; cursor: pointer; }
.new-draw:hover { color: var(--text); border-color: var(--accent); }
</style>