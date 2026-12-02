<script setup lang="ts">
/**
 * Chapter 7: Recursive Competitive Equilibrium I
 * Visualizations:
 *   1. Cobweb / Rational Expectations Convergence (flagship)
 *   2. Cournot Nash Tatonnement → Markov Perfect Equilibrium
 */

import { ref, computed, watch, onUnmounted } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import StepAnimator from '@/components/StepAnimator.vue'
import { useAnimation } from '@/composables/useAnimation'
import { colors } from '@/theme/anthropic'
import { renderMath, fmt } from '@/composables/useMath'
import PlotXY, { type PlotSeries, type PlotMarker } from '@/components/PlotXY.vue'
import WorkedExample, { type ExampleStep } from '@/components/WorkedExample.vue'
import ExerciseCard from '@/components/ExerciseCard.vue'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'

// ═══════════════════════════════════════════════════════════════
// SECTION 1: COBWEB / RE CONVERGENCE
// ═══════════════════════════════════════════════════════════════

// Model: p = a - q  (demand: q_d = a - p)
//        q = d_s * E[p]  (supply: responds to expected price)
// Market clearing: q_t = d_s * E_t[p_t],  p_t = a - q_t
// RE equilibrium:  p* = a / (1 + d_s)

const cb_a   = ref(5.0)   // demand intercept
const cb_ds  = ref(0.70)  // supply slope (> 1 → unstable cobweb)
const cb_p0  = ref(4.2)   // initial price (starting point)
const cb_phi = ref(0.35)  // adaptive weight φ ∈ (0,1)
const cbType = ref<'naive' | 'adaptive' | 're'>('naive')

const CB_STEPS = 22

// RE equilibrium
const cbPStar = computed(() => cb_a.value / (1 + cb_ds.value))
const cbQStar = computed(() => cb_ds.value * cbPStar.value)

// Cobweb path in (q, p) space:
//   supply point:  (ds*e_t, e_t)  on supply curve p = q/ds
//   demand point:  (ds*e_t, a - ds*e_t) on demand curve p = a - q
function buildCobweb(a: number, ds: number, p0: number, phi: number, type: string, n: number) {
  const pts: Array<[number, number]> = []
  let e = p0  // expected price

  // first point on supply curve
  pts.push([ds * e, e])

  for (let t = 0; t < n; t++) {
    const q   = ds * e
    const pNew = a - q

    if (type === 're') {
      pts.push([cbQStar.value, cbPStar.value])
      break
    }

    // vertical: same q, price moves to demand curve
    pts.push([q, pNew])

    // update expectation
    if (type === 'naive') {
      e = pNew
    } else {
      e = phi * pNew + (1 - phi) * e
    }

    // horizontal: same p, q moves to supply curve
    pts.push([ds * e, pNew])
  }
  return pts
}

const cobwebFull = computed(() =>
  buildCobweb(cb_a.value, cb_ds.value, cb_p0.value, cb_phi.value, cbType.value, CB_STEPS)
)

// Time-series: p_t for all three types
const cbTimeSeries = computed(() => {
  const a = cb_a.value, ds = cb_ds.value, p0 = cb_p0.value, phi = cb_phi.value
  const n = CB_STEPS + 1
  const naive: number[] = [p0]
  const adapt: number[] = [p0]
  const re = Array(n).fill(cbPStar.value)
  let pN = p0, pA = p0, eA = p0

  for (let t = 1; t < n; t++) {
    pN = a - ds * pN
    naive.push(pN)
    const qA = ds * eA
    const pANew = a - qA
    eA = phi * pANew + (1 - phi) * eA
    pA = pANew
    adapt.push(pA)
  }
  return { naive, adapt, re }
})

// SVG layout
const cbMargin = { top: 12, right: 12, bottom: 36, left: 44 }
const cbW = 380, cbH = 320
const cbIW = cbW - cbMargin.left - cbMargin.right
const cbIH = cbH - cbMargin.top - cbMargin.bottom

const cbPMax = computed(() => Math.max(cb_a.value, cb_p0.value + 0.5) * 1.1)
const cbQMax = computed(() => cb_ds.value * cbPMax.value * 1.05)

const cbXSc = computed(() => d3.scaleLinear().domain([0, cbQMax.value]).range([0, cbIW]))
const cbYSc = computed(() => d3.scaleLinear().domain([0, cbPMax.value]).range([cbIH, 0]))

const cbDemandPts = computed((): Array<[number, number]> => {
  const n = 60
  return Array.from({ length: n + 1 }, (_, i) => {
    const q = (i / n) * Math.min(cb_a.value, cbQMax.value)
    return [q, cb_a.value - q] as [number, number]
  }).filter(([, p]) => p >= 0 && p <= cbPMax.value)
})

const cbSupplyPts = computed((): Array<[number, number]> => {
  const n = 60
  return Array.from({ length: n + 1 }, (_, i) => {
    const q = (i / n) * cbQMax.value
    const p = q / cb_ds.value
    return [q, p] as [number, number]
  }).filter(([, p]) => p <= cbPMax.value)
})

const lineGen = d3.line<[number, number]>()
function svgPath(pts: Array<[number, number]>, xSc: d3.ScaleLinear<number,number>, ySc: d3.ScaleLinear<number,number>): string {
  return lineGen.x(p => xSc(p[0])).y(p => ySc(p[1]))(pts) ?? ''
}

const cbXTicks = computed(() => cbXSc.value.ticks(5))
const cbYTicks = computed(() => cbYSc.value.ticks(5))

// Time-series SVG
const tsMargin = { top: 8, right: 12, bottom: 30, left: 44 }
const tsW = 380, tsH = 180
const tsIW = tsW - tsMargin.left - tsMargin.right
const tsIH = tsH - tsMargin.top - tsMargin.bottom

const tsXSc = computed(() => d3.scaleLinear().domain([0, CB_STEPS]).range([0, tsIW]))
const tsYSc = computed(() => {
  const allP = [
    ...cbTimeSeries.value.naive,
    ...cbTimeSeries.value.adapt,
    cbPStar.value,
  ]
  const [lo, hi] = d3.extent(allP) as [number, number]
  return d3.scaleLinear().domain([Math.min(lo, cbPStar.value) * 0.9, Math.max(hi, cbPStar.value) * 1.1]).range([tsIH, 0])
})

function tsPath(arr: number[]): string {
  const pts = arr.map((p, t) => [t, p] as [number, number])
  return svgPath(pts, tsXSc.value, tsYSc.value)
}

const tsXTicks = computed(() => tsXSc.value.ticks(5))
const tsYTicks = computed(() => tsYSc.value.ticks(4))

// Animation
const cbAnimStep = ref(0)
const cobwebVisible = computed(() => cobwebFull.value.slice(0, cbAnimStep.value + 1))

const cbAnim = useAnimation({
  frameMs: 320,
  maxIter: CB_STEPS * 2 + 4,
  onStep() {
    cbAnimStep.value = Math.min(cbAnimStep.value + 1, cobwebFull.value.length - 1)
    return cbAnimStep.value < cobwebFull.value.length - 1
  },
})

function resetCobweb() {
  cbAnim.reset()
  cbAnimStep.value = 0
}

watch([cb_a, cb_ds, cb_p0, cb_phi, cbType], resetCobweb)

// ═══════════════════════════════════════════════════════════════
// SECTION 2: COURNOT NASH TATONNEMENT → MPE
// ═══════════════════════════════════════════════════════════════

// Inverse demand: p = A - (q1 + q2), marginal cost c
// Profit: π_i = (p - c) * q_i
// Best response: q_i = (A - c - q_j) / 2

const cn_A   = ref(5.0)
const cn_c   = ref(1.0)
const cn_q10 = ref(2.8)  // initial q1
const cn_q20 = ref(0.2)  // initial q2

const CN_STEPS = 28

// Equilibrium benchmarks
const cnACminus = computed(() => cn_A.value - cn_c.value)
const cnQNash    = computed(() => cnACminus.value / 3)
const cnQCollude = computed(() => cnACminus.value / 4)   // each firm in collusion
const cnQCompete = computed(() => cnACminus.value / 2)   // Bertrand competitive

function cnBR(qj: number): number {
  return Math.max(0, (cnACminus.value - qj) / 2)
}

// Tatonnement path: alternate best-response updates
const cnTatPath = computed((): Array<[number, number]> => {
  const pts: Array<[number, number]> = []
  let q1 = cn_q10.value, q2 = cn_q20.value
  pts.push([q1, q2])

  for (let t = 0; t < CN_STEPS; t++) {
    if (t % 2 === 0) {
      q1 = cnBR(q2)
    } else {
      q2 = cnBR(q1)
    }
    pts.push([q1, q2])
  }
  return pts
})

// SVG layout
const cnMargin = { top: 12, right: 12, bottom: 36, left: 44 }
const cnW = 360, cnH = 320
const cnIW = cnW - cnMargin.left - cnMargin.right
const cnIH = cnH - cnMargin.top - cnMargin.bottom

const cnQMax = computed(() => cnACminus.value * 0.65)
const cnXSc  = computed(() => d3.scaleLinear().domain([0, cnQMax.value]).range([0, cnIW]))
const cnYSc  = computed(() => d3.scaleLinear().domain([0, cnQMax.value]).range([cnIH, 0]))

// BR1 curve in (q1, q2) space: q1 = (A-c-q2)/2  →  as q2 from 0 to A-c
const cnBR1Pts = computed((): Array<[number, number]> => [
  [cnBR(0), 0],
  [cnBR(cnQMax.value), cnQMax.value],
])
// BR2 curve: q2 = (A-c-q1)/2  →  as q1 from 0 to A-c
const cnBR2Pts = computed((): Array<[number, number]> => [
  [0, cnBR(0)],
  [cnQMax.value, cnBR(cnQMax.value)],
])

const cnXTicks = computed(() => cnXSc.value.ticks(4))
const cnYTicks = computed(() => cnYSc.value.ticks(4))

// Animation
const cnAnimStep = ref(0)
const cnPathVisible = computed(() => cnTatPath.value.slice(0, cnAnimStep.value + 1))

const cnAnim = useAnimation({
  frameMs: 220,
  maxIter: CN_STEPS + 1,
  onStep() {
    cnAnimStep.value = Math.min(cnAnimStep.value + 1, cnTatPath.value.length - 1)
    return cnAnimStep.value < cnTatPath.value.length - 1
  },
})

function resetCN() {
  cnAnim.reset()
  cnAnimStep.value = 0
}

watch([cn_A, cn_c, cn_q10, cn_q20], resetCN)

onUnmounted(() => {
  cbAnim.reset()
  cnAnim.reset()
})

// ── Profitability at Nash vs Collusion ─────────────────────────
const cnProfitNash    = computed(() => {
  const q = cnQNash.value
  const p = cn_A.value - 2 * q
  return (p - cn_c.value) * q
})
const cnProfitCollude = computed(() => {
  const q = cnQCollude.value
  const p = cn_A.value - 2 * q
  return (p - cn_c.value) * q
})

// ═══════════════════════════════════════════════════════════════
// SECTION 3: INDUSTRY WITH ADJUSTMENT COSTS (§7.2)
// Planner: V(Y) = max_{Y'} { A0 Y − A1 Y²/2 − .5 d (Y' − Y)² + β V(Y') }   (7.2.13)
// Euler (7.2.16): βA0 + dY_t − [βA1 + d(1+β)] Y_{t+1} + dβ Y_{t+2} = 0
// Stable root λ of dβλ² − [βA1 + d(1+β)]λ + d = 0 gives Y_{t+1} = H0 + H1 Y_t,
// H1 = λ, H0 = (1 − λ) A0/A1. One representative price-taking firm (n = 1).
// ═══════════════════════════════════════════════════════════════

const ac_A0 = ref(10)
const ac_A1 = ref(1)
const ac_d = ref(2)
const ac_beta = ref(0.95)
const ac_Y0 = ref(2)

/** Roots of dβλ² − [βA1 + d(1+β)]λ + d = 0 */
function acRoots(A1: number, d: number, beta: number) {
  const a = d * beta, b = beta * A1 + d * (1 + beta), c = d
  const disc = b * b - 4 * a * c
  const sq = Math.sqrt(disc)
  return { lo: (b - sq) / (2 * a), hi: (b + sq) / (2 * a), a, b, c, disc }
}
/** Actual slope of the aggregate law when firms perceive Y' − Ȳ = H(Y − Ȳ) */
function acT(H: number, A1: number, d: number, beta: number): number {
  return 1 - (beta * A1 * H) / (d * (1 - beta * H))
}

const acR = computed(() => acRoots(ac_A1.value, ac_d.value, ac_beta.value))
const acH1 = computed(() => acR.value.lo)
const acYbar = computed(() => ac_A0.value / ac_A1.value)
const acH0 = computed(() => (1 - acH1.value) * acYbar.value)
const acHalfLife = computed(() => (acH1.value > 0 ? Math.log(0.5) / Math.log(acH1.value) : 0))
const acTslope = computed(() => -(ac_beta.value * ac_A1.value) / (ac_d.value * (1 - ac_beta.value * acH1.value) ** 2))

const acPathSeries = computed((): PlotSeries[] => {
  const T = 20
  const mk = (d: number) => {
    const l = acRoots(ac_A1.value, d, ac_beta.value).lo
    const pts: [number, number][] = []
    let Y = ac_Y0.value
    for (let t = 0; t <= T; t++) { pts.push([t, Y]); Y = acYbar.value + l * (Y - acYbar.value) }
    return pts
  }
  return [
    { name: `d = ${fmt(ac_d.value / 4, 2)} (cheap adjustment)`, points: mk(ac_d.value / 4), color: colors.green, dashed: true },
    { name: `d = ${fmt(ac_d.value, 2)}`, points: mk(ac_d.value), color: colors.accent, width: 2.6 },
    { name: `d = ${fmt(ac_d.value * 4, 2)} (costly adjustment)`, points: mk(ac_d.value * 4), color: colors.cyan, dashed: true },
  ]
})

const acTSeries = computed((): PlotSeries[] => {
  const pts: [number, number][] = []
  for (let i = 0; i <= 100; i++) {
    const H = 0.99 * (i / 100)
    pts.push([H, acT(H, ac_A1.value, ac_d.value, ac_beta.value)])
  }
  return [{ name: 'actual slope T(H₁)', points: pts, color: colors.accent }]
})
const acTMarkers = computed((): PlotMarker[] => [
  { x: acH1.value, y: acH1.value, label: 'H₁ = T(H₁)', color: colors.yellow, r: 5.5 },
])

// ── Worked example 1: solving the Euler equation (uses the section-3 sliders)
const ex7EulerSteps = computed((): ExampleStep[] => {
  const A0 = ac_A0.value, A1 = ac_A1.value
  const r = acR.value
  const Y0 = ac_Y0.value
  const Y1 = acH0.value + acH1.value * Y0
  const Y2 = acH0.value + acH1.value * Y1
  return [
    { title: 'Euler equation (7.2.16)', text: 'Combine the first-order condition (7.2.14) with the envelope condition (7.2.15) and lead one period:', latex: `\\beta A_0 + dY_t - [\\beta A_1 + d(1+\\beta)]Y_{t+1} + d\\beta Y_{t+2} = 0` },
    { title: 'Steady state', text: 'Set $Y_t = Y_{t+1} = Y_{t+2} = \\bar Y$. The $d$ terms cancel, leaving $\\beta A_0 = \\beta A_1 \\bar Y$:', latex: `\\bar Y = \\frac{A_0}{A_1} = \\frac{${fmt(A0, 2)}}{${fmt(A1, 2)}} = ${fmt(acYbar.value, 3)}`, result: `\\bar Y = ${fmt(acYbar.value, 3)}, \\quad p = A_0 - A_1\\bar Y = 0` },
    { title: 'Characteristic polynomial', text: 'Deviations $Y_t - \\bar Y = \\lambda^t$ solve the homogeneous equation if', latex: `d\\beta\\lambda^2 - [\\beta A_1 + d(1+\\beta)]\\lambda + d = 0 \\;\\Longrightarrow\\; ${fmt(r.a, 3)}\\lambda^2 - ${fmt(r.b, 4)}\\lambda + ${fmt(r.c, 3)} = 0` },
    { title: 'Pick the stable root', text: `The roots multiply to $1/\\beta$, so one is below 1 and the other above $1/\\beta$. The explosive root violates the transversality condition and is discarded.`, latex: `\\lambda_1 = \\frac{${fmt(r.b, 4)} - \\sqrt{${fmt(r.disc, 4)}}}{${fmt(2 * r.a, 3)}} = ${fmt(r.lo, 4)}, \\qquad \\lambda_2 = ${fmt(r.hi, 4)} = \\frac{1}{\\beta\\lambda_1}`, result: `H_1 = ${fmt(r.lo, 4)}, \\; H_0 = (1-H_1)\\bar Y = ${fmt(acH0.value, 4)}` },
    { title: 'Iterate the law of motion', text: `From $Y_0 = ${fmt(Y0, 2)}$, output closes the fraction $1 - H_1 = ${fmt(1 - r.lo, 3)}$ of the remaining gap each period:`, latex: `Y_1 = ${fmt(acH0.value, 3)} + ${fmt(r.lo, 4)}(${fmt(Y0, 2)}) = ${fmt(Y1, 4)}, \\qquad Y_2 = ${fmt(Y2, 4)}` },
  ]
})

// ── Worked example 2: the RCE fixed point H ↦ T(H)
const ex7_Hperc = ref(0.3)
const ex7FixedSteps = computed((): ExampleStep[] => {
  const A1 = ac_A1.value, d = ac_d.value, be = ac_beta.value
  const H = ex7_Hperc.value
  const sumCoef = H / (1 - be * H)
  const Tact = acT(H, A1, d, be)
  return [
    { title: 'The firm’s Euler equation', text: 'A price-taking firm with output $y_t$ maximises $\\sum_t \\beta^t[p_t y_t - .5d(y_{t+1}-y_t)^2]$. Its first-order condition, solved forward, says the change in output equals the discounted sum of expected future prices:', latex: `y_{t+1} - y_t = \\frac{\\beta}{d}\\sum_{j=0}^{\\infty}\\beta^j p_{t+1+j}` },
    { title: 'Perceived law of motion', text: `The firm believes $Y_{t+1} - \\bar Y = H_1(Y_t - \\bar Y)$ with $H_1 = ${fmt(H, 3)}$. Since $p = A_0 - A_1 Y$ and $A_0 = A_1\\bar Y$, prices are $p_{t+1+j} = -A_1 H_1^{j+1}(Y_t - \\bar Y)$, so`, latex: `\\sum_{j\\ge0}\\beta^j p_{t+1+j} = -A_1\\frac{H_1}{1-\\beta H_1}(Y_t - \\bar Y) = -${fmt(A1 * sumCoef, 4)}\\,(Y_t - \\bar Y)` },
    { title: 'Actual law of motion', text: 'Impose $y_t = Y_t$ (the representative firm is the industry):', latex: `Y_{t+1} - \\bar Y = \\Bigl[1 - \\frac{\\beta A_1 H_1}{d(1-\\beta H_1)}\\Bigr](Y_t - \\bar Y) = ${fmt(Tact, 4)}\\,(Y_t - \\bar Y)`, result: `T(H_1) = ${fmt(Tact, 4)} \\;${Math.abs(Tact - H) < 0.02 ? '\\approx H_1' : Tact > H ? '> H_1' : '< H_1'}` },
    { title: 'Equilibrium requires T(H₁) = H₁ (7.3.6)', text: `${Math.abs(Tact - H) < 0.02 ? 'Perceived and actual slopes nearly agree: the belief is close to the recursive competitive equilibrium.' : 'The beliefs are not self-confirming: the gap is ' + fmt(Tact - H, 4) + '.'} Setting $T(H_1) = H_1$ and multiplying by $d(1-\\beta H_1)$ gives back exactly the characteristic polynomial of the planner’s Euler equation, so the equilibrium slope is the planner’s stable root:`, latex: `d\\beta H_1^2 - [\\beta A_1 + d(1+\\beta)]H_1 + d = 0 \\;\\Longrightarrow\\; H_1^* = ${fmt(acH1.value, 4)}` },
  ]
})
</script>

<template>
  <div class="chapter-page">
    <header class="ch-header">
      <div class="ch-num mono">Chapter 7</div>
      <h1 class="ch-title">Recursive Competitive Equilibrium I</h1>
      <p class="ch-subtitle">Rational expectations equilibrium, Markov perfect equilibrium, cobweb theorem</p>
    </header>

    <ChapterIntro
      overview="Chapter 7 formalizes what it means for a dynamic competitive equilibrium to be 'recursive' — characterized by value functions and policy rules that depend on a minimal state variable. The key insight is that in a representative-agent economy, the aggregate state (capital stock) is also the state for individual decisions, making equilibrium recursive."
      :keyIdeas="[
        'A recursive competitive equilibrium (RCE) consists of: (1) a value function V(k,K) where k is individual capital and K is aggregate capital; (2) policy functions; (3) a law of motion H(K) for aggregate capital; (4) factor prices w(K), r(K) — all consistent with each other.',
        'In equilibrium, individual and aggregate behavior must be consistent: if everyone follows the same policy, then K\' = H(K). This fixed-point condition pins down H from individual optimization.',
        'The \'Big K, little k\' trick: households take aggregate capital K as given when optimizing over their own k. In equilibrium k=K, but the household doesn\'t internalize the effect of their saving on prices.',
        'Recursive equilibria are appealing because they can be computed: iterate on the law of motion H until it is consistent with individual optimization — the Krusell-Smith algorithm does exactly this.'
      ]"
    />

    <!-- ═══ SECTION 1: COBWEB / RE ═══════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">
        Cobweb Theorem &amp; Rational Expectations Convergence
        <span class="section-badge">FLAGSHIP VISUALIZATION</span>
      </h2>
      <p class="section-desc">
        Under naive expectations producers set supply based on last period's price, creating the cobweb
        spiral. Adaptive expectations (weight φ on last actual price) dampens oscillations.
        Rational expectations immediately coordinates on the unique fixed point p*.
      </p>

      <div class="eq-grid">
        <EquationCard
          latex="v(x, X, Z) = \max_u \{ R(x, X, Z, u) + \beta\, v(x', X', Z') \}"
          label="7.3.1 — RCE Bellman equation"
          tag="7.3.1"
          description="Representative agent's Bellman: x = individual state, X = aggregate state, Z = exogenous shocks"
          :highlight="true"
          :color="colors.accent"
          purpose="Defines the individual agent's value function in the recursive competitive equilibrium, taking aggregate dynamics as given."
          intuition="The agent takes X (aggregate capital) as exogenous when solving their own problem. Equilibrium requires that when every agent acts this way and x=X, the actual law of motion for X matches what agents expect. This 'big K, little k' discipline pins down equilibrium prices."
          notation="v — individual value function; x — individual state (e.g. capital); X — aggregate state; Z — exogenous shock; u — individual control; R — period return; β — discount factor"
        />
        <EquationCard
          latex="X' = G_A(X, Z)"
          label="7.3.6 — Actual aggregate law of motion"
          tag="7.3.6"
          description="Consistency: perceived law G must equal actual law G_A when x=X — the 'big K, little k' discipline"
          :color="colors.cyan"
          purpose="Defines the law of motion H(K) for aggregate capital that must be consistent with individual optimization in the RCE."
          intuition="In equilibrium, when all agents are identical (x=X), their optimal saving decisions must collectively generate the aggregate capital law of motion G_A. Finding G_A such that G = G_A is the equilibrium-consistency condition — the core of RCE computation."
          notation="X' — next-period aggregate state; G_A — actual aggregate law of motion; X — current aggregate state; Z — exogenous shock"
        />
      </div>

      <div class="eq-row">
        <EquationCard
          latex="p_t = a - q_t \qquad q_t = d_s \cdot \mathbb{E}_t[p_t]"
          label="Supply-demand"
          description="Unit demand slope; supply responds to expected price"
          purpose="Defines the factor price functions w(K) and r(K) that clear markets in the recursive competitive equilibrium."
          intuition="In the RCE, factor prices are determined by the aggregate capital stock K alone. Firms pay the marginal product of labor and capital, which are functions of K through the production technology. Individual agents take these prices as given."
          notation="p_t — market price; a — demand intercept; q_t — quantity supplied; d_s — supply elasticity; 𝔼_t — expectations operator"
        />
        <EquationCard
          latex="p^* = \dfrac{a}{1+d_s}"
          label="RE fixed point"
          :color="colors.cyan"
          :highlight="true"
          description="Stable cobweb iff d_s < 1"
          purpose="Defines the factor price functions w(K) and r(K) that clear markets in the recursive competitive equilibrium."
          intuition="Under rational expectations, agents immediately coordinate on the unique fixed point p*. No learning dynamics are needed — the equilibrium price is the only one consistent with both market clearing and correct beliefs about prices."
          notation="p* — rational expectations equilibrium price; a — demand intercept; d_s — supply slope"
        />
        <EquationCard
          latex="p_{t+1} = a - d_s \, p_t \quad \text{(naive)}"
          label="Cobweb recursion"
          :color="colors.yellow"
          description="Converges ↔ d_s < 1; oscillation amplitude ∝ |d_s − 1|"
          purpose="Defines the individual agent's value function in the recursive competitive equilibrium, taking aggregate dynamics as given."
          intuition="With naive expectations, producers use last period's price to forecast this period's price, generating the cobweb spiral. Convergence requires the supply curve to be steeper than the demand curve (|d_s| < 1). This is the classic example of expectational instability."
          notation="p_{t+1} — next-period price; a — demand intercept; d_s — supply slope; p_t — current price"
        />
      </div>

      <!-- Expectation type selector -->
      <div class="toggle-row">
        <span class="toggle-label">Expectations:</span>
        <button
          v-for="t in (['naive', 'adaptive', 're'] as const)"
          :key="t"
          class="toggle-btn"
          :class="{ active: cbType === t }"
          @click="cbType = t"
        >{{ t === 're' ? 'Rational' : t.charAt(0).toUpperCase() + t.slice(1) }}</button>
      </div>

      <div class="slider-grid">
        <SliderControl v-model="cb_a"   :min="2.0" :max="8.0" :step="0.1"  label="a \text{ (demand intercept)}" />
        <SliderControl v-model="cb_ds"  :min="0.3" :max="1.8" :step="0.05" label="d_s \text{ (supply slope)}" />
        <SliderControl v-model="cb_p0"  :min="0.5" :max="7.0" :step="0.1"  label="p_0 \text{ (initial price)}" />
        <SliderControl v-model="cb_phi" :min="0.05" :max="0.95" :step="0.05"
          label="\varphi \text{ (adaptive weight)}"
          :class="{ 'slider-dim': cbType !== 'adaptive' }"
        />
      </div>

      <StepAnimator
        :state="cbAnim.state.value"
        :iter="cbAnimStep"
        :convergence="null"
        @play="cbAnim.play()"
        @pause="cbAnim.pause()"
        @step="cbAnim.step()"
        @reset="resetCobweb()"
      />

      <div class="chart-row wrap">
        <!-- Cobweb Phase Diagram -->
        <div class="chart-panel">
          <div class="chart-title">Phase Diagram (q, p) — {{ cbType === 're' ? 'Rational' : cbType }} expectations</div>
          <svg viewBox="0 0 380 320" style="width:100%; height:auto">
            <g :transform="`translate(${cbMargin.left},${cbMargin.top})`">
              <!-- Grid -->
              <line v-for="t in cbXTicks" :key="`xg-${t}`"
                :x1="cbXSc(t)" :x2="cbXSc(t)" :y1="0" :y2="cbIH"
                stroke="var(--border)" stroke-width="1" />
              <line v-for="t in cbYTicks" :key="`yg-${t}`"
                :x1="0" :x2="cbIW" :y1="cbYSc(t)" :y2="cbYSc(t)"
                stroke="var(--border)" stroke-width="1" />

              <!-- Demand curve: p = a - q -->
              <path
                :d="svgPath(cbDemandPts, cbXSc, cbYSc)"
                fill="none" :stroke="colors.accent" stroke-width="2" opacity="0.9"
              />
              <!-- Supply curve: p = q/ds -->
              <path
                :d="svgPath(cbSupplyPts, cbXSc, cbYSc)"
                fill="none" :stroke="colors.cyan" stroke-width="2" opacity="0.9"
              />

              <!-- Cobweb path -->
              <path
                :d="svgPath(cobwebVisible, cbXSc, cbYSc)"
                fill="none" stroke="var(--yellow)" stroke-width="1.5"
                stroke-dasharray="4,2" opacity="0.85"
              />
              <!-- Animated head dot -->
              <circle
                v-if="cobwebVisible.length > 0"
                :cx="cbXSc(cobwebVisible[cobwebVisible.length - 1][0])"
                :cy="cbYSc(cobwebVisible[cobwebVisible.length - 1][1])"
                r="4" :fill="colors.yellow"
              />

              <!-- Equilibrium (p*, q*) -->
              <circle :cx="cbXSc(cbQStar)" :cy="cbYSc(cbPStar)" r="5"
                :fill="colors.cyan" stroke="var(--bg)" stroke-width="1.5" />
              <line :x1="cbXSc(cbQStar)" :x2="cbXSc(cbQStar)" :y1="0" :y2="cbIH"
                stroke="var(--dim)" stroke-width="1" stroke-dasharray="3,3" />
              <line :x1="0" :x2="cbIW" :y1="cbYSc(cbPStar)" :y2="cbYSc(cbPStar)"
                stroke="var(--dim)" stroke-width="1" stroke-dasharray="3,3" />
              <text :x="cbXSc(cbQStar) + 6" :y="cbYSc(cbPStar) - 6"
                font-size="10" fill="var(--cyan)">p*={{ cbPStar.toFixed(2) }}</text>

              <!-- Axes -->
              <g :transform="`translate(0,${cbIH})`">
                <line :x1="0" :x2="cbIW" stroke="var(--border)" />
                <text v-for="t in cbXTicks" :key="`xt-${t}`"
                  :x="cbXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
                <text :x="cbIW / 2" y="30" text-anchor="middle" font-size="10" fill="var(--muted)">quantity q</text>
              </g>
              <g>
                <line :x1="0" :x2="0" :y1="0" :y2="cbIH" stroke="var(--border)" />
                <text v-for="t in cbYTicks" :key="`yt-${t}`"
                  x="-6" :y="cbYSc(t) + 4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
              </g>
              <!-- Legend -->
              <g :transform="`translate(${cbIW - 90}, 4)`">
                <rect width="90" height="40" fill="var(--panel)" rx="3" opacity="0.9" />
                <line x1="6" y1="12" x2="20" y2="12" :stroke="colors.accent" stroke-width="2" />
                <text x="24" y="15" font-size="9" fill="var(--muted)">Demand</text>
                <line x1="6" y1="28" x2="20" y2="28" :stroke="colors.cyan" stroke-width="2" />
                <text x="24" y="31" font-size="9" fill="var(--muted)">Supply</text>
              </g>
            </g>
          </svg>
        </div>

        <!-- Time Series -->
        <div class="chart-panel">
          <div class="chart-title">Price dynamics p_t over time</div>
          <svg viewBox="0 0 380 180" style="width:100%; height:auto">
            <g :transform="`translate(${tsMargin.left},${tsMargin.top})`">
              <line v-for="t in tsXTicks" :key="`txg-${t}`"
                :x1="tsXSc(t)" :x2="tsXSc(t)" :y1="0" :y2="tsIH"
                stroke="var(--border)" stroke-width="1" />
              <line v-for="t in tsYTicks" :key="`tyg-${t}`"
                :x1="0" :x2="tsIW" :y1="tsYSc(t)" :y2="tsYSc(t)"
                stroke="var(--border)" stroke-width="1" />

              <!-- p* horizontal -->
              <line :x1="0" :x2="tsIW" :y1="tsYSc(cbPStar)" :y2="tsYSc(cbPStar)"
                stroke="var(--cyan)" stroke-width="1" stroke-dasharray="4,3" opacity="0.7" />
              <text :x="tsIW - 2" :y="tsYSc(cbPStar) - 4"
                text-anchor="end" font-size="9" fill="var(--cyan)">p*</text>

              <!-- Naive -->
              <path :d="tsPath(cbTimeSeries.naive)"
                fill="none" :stroke="colors.accent" stroke-width="1.5" opacity="0.8" />
              <!-- Adaptive -->
              <path :d="tsPath(cbTimeSeries.adapt)"
                fill="none" :stroke="colors.yellow" stroke-width="1.5" opacity="0.8" />
              <!-- RE -->
              <path :d="tsPath(cbTimeSeries.re)"
                fill="none" :stroke="colors.cyan" stroke-width="2" opacity="0.9" />

              <!-- Axes -->
              <g :transform="`translate(0,${tsIH})`">
                <line :x1="0" :x2="tsIW" stroke="var(--border)" />
                <text v-for="t in tsXTicks" :key="`txt-${t}`"
                  :x="tsXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t }}</text>
                <text :x="tsIW / 2" y="28" text-anchor="middle" font-size="10" fill="var(--muted)">period t</text>
              </g>
              <g>
                <line :x1="0" :x2="0" :y1="0" :y2="tsIH" stroke="var(--border)" />
                <text v-for="t in tsYTicks" :key="`tyt-${t}`"
                  x="-6" :y="tsYSc(t) + 4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
              </g>
            </g>
          </svg>
          <!-- Legend -->
          <div class="ts-legend">
            <span class="leg-item"><span class="leg-dot" :style="{ background: colors.accent }"></span>Naive</span>
            <span class="leg-item"><span class="leg-dot" :style="{ background: colors.yellow }"></span>Adaptive (φ={{ cb_phi.toFixed(2) }})</span>
            <span class="leg-item"><span class="leg-dot" :style="{ background: colors.cyan }"></span>Rational</span>
          </div>

          <!-- Stability indicator -->
          <div class="info-box" :class="cb_ds < 1 ? 'info-ok' : 'info-warn'">
            <span class="info-icon">{{ cb_ds < 1 ? '✓' : '⚠' }}</span>
            <span v-if="cb_ds < 1">
              Stable cobweb — naive expectations converge (d_s={{ cb_ds.toFixed(2) }} &lt; 1)
            </span>
            <span v-else>
              Explosive cobweb — naive expectations diverge (d_s={{ cb_ds.toFixed(2) }} &gt; 1).
              RE still coordinates on p* instantly.
            </span>
          </div>
        </div>
      </div>

      <!-- Key insight card -->
      <div class="insight-card">
        <div class="insight-title">The RE Fixed-Point Argument</div>
        <p class="insight-body">
          A Recursive Competitive Equilibrium requires that agents' perceived law of motion equals
          the actual law of motion. The RE price p* is the unique fixed point of T: p ↦ a − d_s p.
          Rational agents immediately select this fixed point, bypassing the cobweb dynamics
          entirely. This is the key discipline that RCE imposes over ad-hoc expectations.
        </p>
      </div>
    </section>

    <!-- ═══ SECTION 2: COURNOT TATONNEMENT ══════════════════════ -->
    <section class="section">
      <h2 class="section-title">Cournot Nash Tatonnement &amp; MPE</h2>
      <p class="section-desc">
        In a Markov Perfect Equilibrium each firm's strategy conditions only on payoff-relevant
        state. For the static duopoly this reduces to iterating best responses (tatonnement),
        converging to the Cournot-Nash equilibrium from any starting point.
      </p>

      <div class="eq-grid">
        <EquationCard
          latex="v_i(y_{it}, y_{-i,t}) = \max_{y_{it+1}} \{ R_{it} + \beta\, v_i(y_{it+1}, y_{-i,t+1}) \}"
          label="7.6.4 — MPE Bellman equation"
          tag="7.6.4"
          description="Markov perfect: each firm's value depends only on payoff-relevant state (y_i, y_{-i})"
          :highlight="true"
          :color="colors.yellow"
          purpose="Defines each firm's value function in the Markov Perfect Equilibrium, conditioning only on payoff-relevant state variables."
          intuition="In an MPE, strategies depend only on the current state (y_i, y_{-i}), not the full history. This Markovian restriction rules out complex punishment strategies but yields a tractable equilibrium concept where each firm's Bellman equation can be solved given the other firm's policy."
          notation="v_i — firm i's value function; y_{it} — firm i's state; y_{-i,t} — rival firm's state; R_{it} — period profit; β — discount factor"
        />
        <EquationCard
          latex="F_{1t} = (B_{1t}' P_{1t+1} B_{1t} + Q_1)^{-1} B_{1t}' P_{1t+1}(A_t - B_{2t} F_{2t})"
          label="7.7.4 — Linear MPE policy rule"
          tag="7.7.4"
          description="Stacked Riccati solution — nnash algorithm in QuantEcon"
          :color="colors.cyan"
          purpose="Gives the linear feedback policy for each firm in the LQ Markov Perfect Equilibrium, solved via coupled Riccati equations."
          intuition="When payoffs are quadratic and transitions are linear, each firm's MPE policy is linear in the state. But the two firms' Riccati equations are coupled — firm 1's gain depends on firm 2's gain and vice versa. The nnash algorithm solves this fixed-point system iteratively."
          notation="F_{1t} — firm 1's feedback gain matrix; B_{it} — firm i's control matrix; P_{it} — firm i's Riccati solution; Q_i — firm i's cost matrix; A_t — state transition matrix"
        />
      </div>

      <div class="eq-row">
        <EquationCard
          latex="p = A - q_1 - q_2 \qquad \pi_i = (p-c)\,q_i"
          label="Duopoly model"
          purpose="Defines the factor price functions w(K) and r(K) that clear markets in the recursive competitive equilibrium."
          intuition="In the RCE, factor prices are determined by the aggregate capital stock K alone. Firms pay the marginal product of labor and capital, which are functions of K through the production technology. Individual agents take these prices as given."
          notation="p — market price; A — demand intercept; q_1, q_2 — firm quantities; π_i — firm i's profit; c — marginal cost"
        />
        <EquationCard
          latex="\text{BR}_i(q_j) = \dfrac{A - c - q_j}{2}"
          label="Best response"
          :color="colors.cyan"
          purpose="Defines each firm's value function in the Markov Perfect Equilibrium, conditioning only on payoff-relevant state variables."
          intuition="In an MPE, strategies depend only on the current state (y_i, y_{-i}), not the full history. This Markovian restriction rules out complex punishment strategies but yields a tractable equilibrium concept where each firm's Bellman equation can be solved given the other firm's policy."
          notation="BR_i — best response of firm i; A — demand intercept; c — marginal cost; q_j — rival's quantity"
        />
        <EquationCard
          latex="q^* = \dfrac{A-c}{3} \quad \text{(Nash)}"
          label="Symmetric Nash"
          :color="colors.yellow"
          :highlight="true"
          description="Collusive: (A-c)/4 each.  Competitive: (A-c)/2 each."
          purpose="Defines the law of motion H(K) for aggregate capital that must be consistent with individual optimization in the RCE."
          intuition="In equilibrium, when all agents are identical (x=X), their optimal saving decisions must collectively generate the aggregate capital law of motion G_A. Finding G_A such that G = G_A is the equilibrium-consistency condition — the core of RCE computation."
          notation="q* — symmetric Nash equilibrium quantity; A — demand intercept; c — marginal cost"
        />
      </div>

      <div class="slider-grid">
        <SliderControl v-model="cn_A"   :min="2.0" :max="8.0" :step="0.1" label="A \text{ (demand intercept)}" />
        <SliderControl v-model="cn_c"   :min="0.5" :max="3.5" :step="0.1" label="c \text{ (marginal cost)}" />
        <SliderControl v-model="cn_q10" :min="0.0" :max="4.0" :step="0.1" label="q_1^0 \text{ (initial firm 1)}" />
        <SliderControl v-model="cn_q20" :min="0.0" :max="4.0" :step="0.1" label="q_2^0 \text{ (initial firm 2)}" />
      </div>

      <StepAnimator
        :state="cnAnim.state.value"
        :iter="cnAnimStep"
        :convergence="null"
        @play="cnAnim.play()"
        @pause="cnAnim.pause()"
        @step="cnAnim.step()"
        @reset="resetCN()"
      />

      <div class="chart-row wrap">
        <!-- Phase diagram (q1, q2) -->
        <div class="chart-panel">
          <div class="chart-title">Reaction Functions &amp; Tatonnement Path</div>
          <svg viewBox="0 0 360 320" style="width:100%; height:auto">
            <g :transform="`translate(${cnMargin.left},${cnMargin.top})`">
              <!-- Grid -->
              <line v-for="t in cnXTicks" :key="`cxg-${t}`"
                :x1="cnXSc(t)" :x2="cnXSc(t)" :y1="0" :y2="cnIH"
                stroke="var(--border)" stroke-width="1" />
              <line v-for="t in cnYTicks" :key="`cyg-${t}`"
                :x1="0" :x2="cnIW" :y1="cnYSc(t)" :y2="cnYSc(t)"
                stroke="var(--border)" stroke-width="1" />

              <!-- 45° diagonal (symmetric locus) -->
              <line :x1="cnXSc(0)" :x2="cnXSc(cnQMax)" :y1="cnYSc(0)" :y2="cnYSc(cnQMax)"
                stroke="var(--dim)" stroke-width="1" stroke-dasharray="4,3" />

              <!-- BR1: firm 1's reaction curve -->
              <path :d="svgPath(cnBR1Pts, cnXSc, cnYSc)"
                fill="none" :stroke="colors.accent" stroke-width="2" />
              <!-- BR2: firm 2's reaction curve -->
              <path :d="svgPath(cnBR2Pts, cnXSc, cnYSc)"
                fill="none" :stroke="colors.cyan" stroke-width="2" />

              <!-- Tatonnement path -->
              <path :d="svgPath(cnPathVisible, cnXSc, cnYSc)"
                fill="none" stroke="var(--yellow)" stroke-width="2"
                stroke-dasharray="5,2" opacity="0.9" />
              <circle
                v-if="cnPathVisible.length > 0"
                :cx="cnXSc(cnPathVisible[cnPathVisible.length - 1][0])"
                :cy="cnYSc(cnPathVisible[cnPathVisible.length - 1][1])"
                r="4" :fill="colors.yellow"
              />

              <!-- Nash equilibrium -->
              <circle :cx="cnXSc(cnQNash)" :cy="cnYSc(cnQNash)" r="6"
                :fill="colors.cyan" stroke="var(--bg)" stroke-width="2" />
              <text :x="cnXSc(cnQNash) + 8" :y="cnYSc(cnQNash) - 4"
                font-size="10" fill="var(--cyan)">Nash</text>

              <!-- Collusive point -->
              <circle :cx="cnXSc(cnQCollude)" :cy="cnYSc(cnQCollude)" r="4"
                :fill="colors.green" stroke="var(--bg)" stroke-width="1.5" />
              <text :x="cnXSc(cnQCollude) - 8" :y="cnYSc(cnQCollude) - 6"
                font-size="9" fill="var(--green)" text-anchor="end">Collusive</text>

              <!-- Axes -->
              <g :transform="`translate(0,${cnIH})`">
                <line :x1="0" :x2="cnIW" stroke="var(--border)" />
                <text v-for="t in cnXTicks" :key="`cxt-${t}`"
                  :x="cnXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
                <text :x="cnIW / 2" y="30" text-anchor="middle" font-size="10" fill="var(--muted)">q₁</text>
              </g>
              <g>
                <line :x1="0" :x2="0" :y1="0" :y2="cnIH" stroke="var(--border)" />
                <text v-for="t in cnYTicks" :key="`cyt-${t}`"
                  x="-6" :y="cnYSc(t) + 4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
                <text x="-30" :y="cnIH / 2" text-anchor="middle" font-size="10" fill="var(--muted)"
                  transform="rotate(-90, -30, 160)">q₂</text>
              </g>
              <!-- Legend -->
              <g :transform="`translate(4, 4)`">
                <rect width="100" height="44" fill="var(--panel)" rx="3" opacity="0.9" />
                <line x1="6" y1="12" x2="20" y2="12" :stroke="colors.accent" stroke-width="2" />
                <text x="24" y="15" font-size="9" fill="var(--muted)">BR₁ (firm 1)</text>
                <line x1="6" y1="28" x2="20" y2="28" :stroke="colors.cyan" stroke-width="2" />
                <text x="24" y="31" font-size="9" fill="var(--muted)">BR₂ (firm 2)</text>
              </g>
            </g>
          </svg>
        </div>

        <!-- Stats panel -->
        <div class="stats-col">
          <div class="stat-card">
            <div class="stat-label">Nash quantity (each)</div>
            <div class="stat-val" :style="{ color: colors.cyan }">{{ cnQNash.toFixed(3) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Collusive quantity (each)</div>
            <div class="stat-val" :style="{ color: colors.green }">{{ cnQCollude.toFixed(3) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Profit at Nash</div>
            <div class="stat-val">{{ cnProfitNash.toFixed(3) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Profit at Collusion</div>
            <div class="stat-val" :style="{ color: colors.green }">{{ cnProfitCollude.toFixed(3) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Prisoners' Dilemma gain</div>
            <div class="stat-val" :style="{ color: colors.yellow }">
              {{ (cnProfitCollude - cnProfitNash).toFixed(3) }} per firm
            </div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Tatonnement steps</div>
            <div class="stat-val mono">{{ cnAnimStep }}</div>
          </div>
        </div>
      </div>

      <!-- MPE cross-link card -->
      <div class="crosslink-card">
        <div class="crosslink-header">
          <span class="crosslink-icon">→</span>
          <span class="crosslink-label">MPE &amp; Folk Theorem</span>
        </div>
        <p class="crosslink-body">
          The static Cournot-Nash outcome is the Markov Perfect Equilibrium of the repeated game
          under δ = 0. For δ &gt; 0, firms can sustain collusion via trigger strategies — the
          folk theorem. The boundary of the self-generating (SPE) value set is computed in
          <strong>Chapter 24</strong> using the B(W) operator.
        </p>
        <div class="crosslink-badges">
          <span class="xlink-badge">Ch 24: APS + SPE</span>
          <span class="xlink-badge">Ch 25: Chang monetary MPE</span>
        </div>
      </div>
    </section>

    <!-- ═══ SECTION 3: ADJUSTMENT COSTS ═══════════════════════════ -->
    <section class="section">
      <h2 class="section-title">
        Industry with Adjustment Costs: Planner and Equilibrium
        <span class="section-badge">NEW</span>
      </h2>
      <p class="section-desc">
        Section 7.2 studies an industry facing inverse demand p = A₀ − A₁Y whose output can only be changed at a quadratic cost
        .5d(Y′ − Y)². The planner maximises consumer plus producer surplus (7.2.11); its Euler equation (7.2.16) is a second-order
        difference equation whose stable root gives the law of motion Y′ = H₀ + H₁Y. A recursive competitive equilibrium needs a
        perceived law of motion that, when every price-taking firm acts on it, reproduces itself. The right chart plots that map from
        perceived to actual slope; its fixed point is the planner’s root. (One representative firm, n = 1.)
      </p>

      <div class="eq-grid">
        <EquationCard
          :latex="'\\begin{aligned} V(Y) = \\max_{Y\'}\\bigl\\{ &A_0 Y - \\tfrac{A_1}{2}Y^2 \\\\ &- .5d(Y\' - Y)^2 + \\beta V(Y\')\\bigr\\} \\end{aligned}'"
          label="Planner's Bellman equation"
          tag="7.2.13"
          :color="colors.cyan"
          purpose="States the planning problem recursively: the area under the demand curve, minus adjustment costs, plus the discounted value of next period's output."
          intuition="The first two terms are the integral of the demand curve from 0 to Y, i.e. consumer plus producer surplus with zero production cost. Changing output is costly, so the planner moves Y toward its target A₀/A₁ gradually."
          notation="V — planner's value; Y — industry output; A₀, A₁ — demand intercept and slope; d — adjustment-cost parameter; β — discount factor"
        />
        <EquationCard
          :latex="'\\beta A_0 + dY_t - [\\beta A_1 + d(1+\\beta)]Y_{t+1} + d\\beta Y_{t+2} = 0'"
          label="Euler equation"
          tag="7.2.16"
          :color="colors.accent"
          purpose="Combines the first-order condition (7.2.14) and the envelope condition (7.2.15) into a second-order difference equation for output."
          intuition="Its characteristic roots multiply to 1/β, so one is stable and one explosive. Solving the stable root forward gives Y′ = H₀ + H₁Y with H₁ equal to the stable root and steady state A₀/A₁."
          notation="Y_t — industry output; A₀, A₁ — demand parameters; d — adjustment cost; β — discount factor"
        />
        <EquationCard
          :latex="'X\' = G_A(X, Z) = G(X, Z)'"
          label="Equilibrium consistency"
          tag="7.3.6"
          :color="colors.yellow"
          purpose="Requires the actual law of motion of the aggregate state, produced by individual decisions, to equal the law of motion that individuals assumed."
          intuition="Here the aggregate state is Y. Firms believe Y′ − Ȳ = H₁(Y − Ȳ); their optimal choices then imply an actual slope T(H₁) = 1 − βA₁H₁/[d(1 − βH₁)]. Equilibrium is the fixed point T(H₁) = H₁."
          notation="X — aggregate state; Z — exogenous state; G — perceived law of motion; G_A — actual law of motion"
        />
      </div>

      <div class="slider-grid params-4">
        <SliderControl v-model="ac_A0" :min="2" :max="20" :step="0.5" label="A_0" />
        <SliderControl v-model="ac_A1" :min="0.2" :max="3" :step="0.1" label="A_1" />
        <SliderControl v-model="ac_d" :min="0.1" :max="10" :step="0.1" label="d \text{ (adjustment cost)}" />
        <SliderControl v-model="ac_beta" :min="0.8" :max="0.99" :step="0.01" label="\beta" />
        <SliderControl v-model="ac_Y0" :min="0" :max="20" :step="0.5" label="Y_0" />
      </div>

      <div class="stats-row">
        <div class="stat-card"><div class="stat-label">Ȳ = A₀/A₁</div><div class="stat-val" :style="{ color: colors.text }">{{ fmt(acYbar, 3) }}</div></div>
        <div class="stat-card"><div class="stat-label">H₁ (stable root)</div><div class="stat-val" :style="{ color: colors.yellow }">{{ fmt(acH1, 4) }}</div></div>
        <div class="stat-card"><div class="stat-label">H₀ = (1 − H₁)Ȳ</div><div class="stat-val" :style="{ color: colors.accent }">{{ fmt(acH0, 4) }}</div></div>
        <div class="stat-card"><div class="stat-label">half-life of a gap</div><div class="stat-val" :style="{ color: colors.cyan }">{{ fmt(acHalfLife, 2) }} periods</div></div>
        <div class="stat-card"><div class="stat-label">slope T′(H₁*)</div><div class="stat-val" :style="{ color: colors.muted }">{{ fmt(acTslope, 3) }}</div></div>
      </div>

      <div class="two-charts">
        <PlotXY :series="acPathSeries" :hlines="[{ value: acYbar, label: 'Ȳ = A₀/A₁', color: colors.yellow, dashed: true }]"
          :x-domain="[0, 20]" x-label="period t" y-label="industry output Y_t"
          title="Equilibrium output paths" legend="bottom-right" />
        <PlotXY :series="acTSeries" :markers="acTMarkers" diagonal :x-domain="[0, 1]" :y-domain="[-1, 1]"
          x-label="perceived slope H₁" y-label="actual slope T(H₁)"
          title="Perceived → actual law of motion" legend="none" />
      </div>
      <p class="section-desc">
        Higher adjustment costs d push H₁ toward 1 and slow the approach to Ȳ; as d → 0 output jumps to Ȳ at once.
        The map T is downward sloping: if firms expect the industry to adjust slowly, prices are expected to stay high for longer,
        each firm expands faster, and actual adjustment is quick. The equilibrium is found by solving T(H₁) = H₁; since |T′(H₁*)| is
        often above 1 (see the stat card), simply re-feeding actual laws back as beliefs need not converge.
      </p>
    </section>

    <!-- WORKED EXAMPLES -->
    <section class="section">
      <h2 class="section-title">Worked Examples</h2>
      <WorkedExample title="Solving the planner’s Euler equation" reference="§7.2.1"
        problem="Using the demand parameters $A_0, A_1$, adjustment cost $d$, discount factor $\beta$ and initial output $Y_0$ set in the section above, find the steady state, the law of motion $Y_{t+1} = H_0 + H_1 Y_t$, and the first two periods of the output path."
        :steps="ex7EulerSteps"
        conclusion="Because the planner’s problem and the competitive equilibrium share the same Euler equation, the same $H_0, H_1$ describe the equilibrium of the industry. This is the sense in which the competitive equilibrium is efficient here." />
      <WorkedExample title="Is a perceived law of motion an equilibrium?" reference="§7.3"
        problem="Firms believe industry output follows $Y_{t+1} - \bar Y = H_1(Y_t - \bar Y)$ for the value of $H_1$ chosen with the slider. Compute the actual law of motion their choices produce, and find the $H_1$ that confirms itself. ($A_1$, $d$, $\beta$ come from the section above.)"
        :steps="ex7FixedSteps"
        conclusion="The equilibrium belief is the one that is not contradicted by the outcomes it produces. Moving the slider toward $H_1^*$ shrinks the gap between the perceived and actual slopes to zero.">
        <SliderControl v-model="ex7_Hperc" :min="0" :max="0.98" :step="0.01" label="H_1 \text{ (perceived)}" />
      </WorkedExample>
    </section>

    <!-- EXERCISES -->
    <section class="section">
      <h2 class="section-title">Exercises</h2>
      <ExerciseCard number="7.A" title="Long-run industry output" difficulty="easy" reference="eq. 7.2.16"
        prompt="Inverse demand is $p_t = A_0 - A_1 Y_t$ with $A_0 = 100$ and $A_1 = 0.05$; output faces adjustment costs $.5d(Y_{t+1} - Y_t)^2$. What is the steady-state output $\bar Y$?"
        :answer="2000" answer-label="$\bar Y =$" :answer-decimals="0"
        :hints="['Set $Y_t = Y_{t+1} = Y_{t+2}$ in (7.2.16). The terms in $d$ cancel.']"
        :solution="['In a steady state (7.2.16) becomes $\\beta A_0 - \\beta A_1 \\bar Y = 0$, so $\\bar Y = A_0/A_1 = 100/0.05 = 2000$.', 'At $\\bar Y$ the price is zero: with no production cost, the industry expands until the marginal unit is worth nothing. Adjustment costs affect only the speed, not the destination.']" />
      <ExerciseCard number="7.B" title="Speed of adjustment" difficulty="medium" reference="eq. 7.2.16"
        prompt="With $A_0 = 100$, $A_1 = 0.05$, $\beta = 0.95$ and $d = 10$, compute the slope $H_1$ of the equilibrium law of motion $Y_{t+1} = H_0 + H_1 Y_t$."
        :answer="(19.5475 - Math.sqrt(19.5475 * 19.5475 - 380)) / 19" answer-label="$H_1 =$"
        :hints="['$H_1$ is the root below one of $d\\beta\\lambda^2 - [\\beta A_1 + d(1+\\beta)]\\lambda + d = 0$.', 'Numerically: $9.5\\lambda^2 - 19.5475\\lambda + 10 = 0$.']"
        :solution="['The coefficients are $d\\beta = 9.5$, $\\beta A_1 + d(1+\\beta) = 0.0475 + 19.5 = 19.5475$ and $d = 10$.', 'The discriminant is $19.5475^2 - 4(9.5)(10) = 382.105 - 380 = 2.1052$, with square root $1.4509$.', '$H_1 = (19.5475 - 1.4509)/19 \\approx 0.9525$. The other root is $1/(\\beta H_1) \\approx 1.105$. Output closes under 5% of the gap to $\\bar Y$ per period.']" />
      <ExerciseCard number="7.C" title="The intercept of the law of motion" difficulty="easy"
        prompt="Continuing Exercise 7.B, compute the intercept $H_0$ in $Y_{t+1} = H_0 + H_1 Y_t$."
        :answer="(1 - (19.5475 - Math.sqrt(19.5475 * 19.5475 - 380)) / 19) * 2000" answer-label="$H_0 =$" :rel-tol="0.005" :answer-decimals="2"
        :hints="['The steady state must be a fixed point of the law of motion: $\\bar Y = H_0 + H_1\\bar Y$.']"
        :solution="['$H_0 = (1 - H_1)\\bar Y = (1 - 0.95246) \\times 2000 \\approx 95.08$.']" />
      <ExerciseCard number="7.D" title="Beliefs that are not self-confirming" difficulty="hard" reference="§7.3"
        prompt="Let $A_1 = 1$, $d = 2$, $\beta = 0.95$ and $A_0 = A_1\bar Y$. Every firm believes $Y_{t+1} - \bar Y = 0.5\,(Y_t - \bar Y)$. Each firm sets $y_{t+1} - y_t = \frac{\beta}{d}\sum_{j\ge0}\beta^j p_{t+1+j}$ (its Euler equation solved forward). Imposing $y_t = Y_t$, what is the actual slope of the law of motion?"
        :answer="1 - (0.95 * 0.5) / (2 * (1 - 0.95 * 0.5))" answer-label="$T(0.5) =$"
        :hints="['Expected prices are $p_{t+1+j} = -A_1 H_1^{j+1}(Y_t - \\bar Y)$.', '$\\sum_j \\beta^j H_1^{j+1} = H_1/(1 - \\beta H_1)$.']"
        :solution="['The discounted sum of prices is $-A_1 \\frac{H_1}{1-\\beta H_1}(Y_t - \\bar Y) = -\\frac{0.5}{0.525}(Y_t - \\bar Y) = -0.9524\\,(Y_t - \\bar Y)$.', 'So $Y_{t+1} - Y_t = \\frac{0.95}{2}(-0.9524)(Y_t - \\bar Y) = -0.4524(Y_t - \\bar Y)$, i.e. $Y_{t+1} - \\bar Y = 0.5476\\,(Y_t - \\bar Y)$.', 'Since $0.5476 \\neq 0.5$ the belief is not an equilibrium. The fixed point is $H_1^* \\approx 0.5171$, the stable root of $1.9\\lambda^2 - 4.85\\lambda + 2 = 0$.']" />
      <ExerciseCard number="7.E" title="What makes an equilibrium recursive?" difficulty="medium" reference="§7.3"
        prompt="In a recursive competitive equilibrium, each agent solves $v(x, X, Z) = \max_u\{R(x,X,Z,u) + \beta v(x', X', Z')\}$ taking a law of motion $X' = G(X, Z)$ as given. Which condition closes the model?"
        :choices="['Each agent chooses $X\'$ directly, internalising its effect on prices.', 'The law of motion implied by agents’ decisions when $x = X$, $G_A$, equals the perceived law $G$.', 'The individual state $x$ must be constant over time.', 'Prices are set by a planner who knows $G$.']"
        :correct-choice="1"
        :hints="['Agents are price takers: they treat $X$ as outside their control. What has to be true of their beliefs?']"
        :solution="['Agents take the aggregate state as given (big $X$, little $x$). Imposing $x = X$ on their decision rule $u = h(x, X, Z)$ produces an actual law $X\' = G_A(X, Z)$.', 'Equilibrium requires $G_A = G$ (7.3.6): beliefs about the aggregate law of motion are confirmed by the outcome. In the adjustment-cost example this is $T(H_1) = H_1$.']" />
    </section>

  <EquationDrawer :chapter="7" />
  </div>
</template>

<style scoped>

.ch-header { border-bottom: 1px solid var(--border); padding-bottom: 20px; }
.ch-num { font-size: 11px; color: var(--accent); font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; margin-bottom: 4px; }
.ch-title { font-size: 26px; font-weight: 700; color: var(--text); margin-bottom: 6px; }
.ch-subtitle { font-size: 14px; color: var(--muted); }

.section { display: flex; flex-direction: column; gap: 18px; }
.section-title {
  font-size: 16px; font-weight: 700; color: var(--text);
  display: flex; align-items: center; gap: 10px; flex-wrap: wrap;
}
.section-badge {
  font-size: 10px; font-weight: 700; color: var(--accent);
  background: color-mix(in srgb, var(--accent) 12%, transparent);
  border: 1px solid var(--accent);
  border-radius: 4px; padding: 2px 7px; letter-spacing: 0.05em;
}
.section-desc { font-size: 13px; color: var(--muted); line-height: 1.6; max-width: 720px; }

.eq-row { display: flex; gap: 12px; flex-wrap: wrap; }
.eq-row > * { flex: 1; min-width: 220px; }
.eq-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(280px, 1fr)); gap: 12px; }

.slider-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; max-width: 600px; }
.slider-dim { opacity: 0.4; pointer-events: none; }

.toggle-row {
  display: flex; align-items: center; gap: 8px; flex-wrap: wrap;
}
.toggle-label { font-size: 12px; color: var(--muted); }
.toggle-btn {
  font-size: 12px; padding: 4px 14px;
  background: var(--panel); border: 1px solid var(--border);
  border-radius: 20px; color: var(--muted); cursor: pointer;
  transition: all 0.15s;
}
.toggle-btn.active {
  background: color-mix(in srgb, var(--accent) 15%, transparent);
  border-color: var(--accent); color: var(--accent);
}

.chart-row {
  display: flex; gap: 24px; align-items: flex-start;
}
.chart-row.wrap { flex-wrap: wrap; }
.chart-panel {
  background: var(--card); border: 1px solid var(--border);
  border-radius: var(--radius-lg); padding: 14px; display: flex; flex-direction: column; gap: 8px;
}
.chart-title { font-size: 11px; color: var(--muted); font-weight: 600; letter-spacing: 0.04em; }

.ts-legend {
  display: flex; gap: 14px; flex-wrap: wrap;
}
.leg-item {
  display: flex; align-items: center; gap: 5px;
  font-size: 11px; color: var(--muted);
}
.leg-dot { width: 10px; height: 10px; border-radius: 50%; flex-shrink: 0; }

.info-box {
  display: flex; align-items: center; gap: 8px;
  font-size: 12px; padding: 8px 12px;
  border-radius: var(--radius); border: 1px solid;
}
.info-ok { background: color-mix(in srgb, #4caf50 10%, transparent); border-color: #4caf50; color: #4caf50; }
.info-warn { background: color-mix(in srgb, #f3df31 10%, transparent); border-color: #f3df31; color: #f3df31; }
.info-icon { font-size: 14px; }

.stats-col { display: flex; flex-direction: column; gap: 10px; min-width: 200px; }
.stat-card {
  background: var(--card); border: 1px solid var(--border);
  border-radius: var(--radius); padding: 10px 14px;
}
.stat-label { font-size: 11px; color: var(--muted); margin-bottom: 3px; }
.stat-val { font-size: 18px; font-weight: 700; color: var(--text); font-family: var(--font-mono); }

.insight-card {
  background: var(--card); border: 1px solid var(--border);
  border-left: 3px solid var(--accent); border-radius: var(--radius);
  padding: 14px 18px;
}
.insight-title { font-size: 13px; font-weight: 700; color: var(--accent); margin-bottom: 6px; }
.insight-body { font-size: 13px; color: var(--muted); line-height: 1.6; margin: 0; }

.crosslink-card {
  background: var(--card); border: 1px solid var(--border);
  border-left: 3px solid var(--cyan); border-radius: var(--radius);
  padding: 14px 18px; display: flex; flex-direction: column; gap: 8px;
}
.crosslink-header { display: flex; align-items: center; gap: 8px; }
.crosslink-icon { font-size: 16px; color: var(--cyan); }
.crosslink-label { font-size: 13px; font-weight: 700; color: var(--cyan); }
.crosslink-body { font-size: 13px; color: var(--muted); line-height: 1.6; margin: 0; }
.crosslink-badges { display: flex; gap: 8px; flex-wrap: wrap; }
.xlink-badge {
  font-size: 11px; padding: 2px 9px;
  background: color-mix(in srgb, var(--cyan) 12%, transparent);
  border: 1px solid var(--cyan); border-radius: 20px; color: var(--cyan);
}

.mono { font-family: var(--font-mono); }
.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; margin-top: 12px; }
.stats-row { display: flex; gap: 10px; flex-wrap: wrap; }
.stats-row .stat-card { flex: 1; min-width: 150px; }
.params-4 { max-width: none; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); }
</style>