<script setup lang="ts">
/**
 * Chapter 15: Economic Growth
 * Visualizations:
 *   1. Solow Model Phase Diagram — sf(k) vs δk, animated convergence, golden rule
 *   2. AK Model vs Solow — endogenous growth, level vs growth effect over 50 periods
 */

import { ref, computed, watch, onUnmounted } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import StepAnimator from '@/components/StepAnimator.vue'
import { colors } from '@/theme/anthropic'
import type { AnimationState } from '@/composables/useAnimation'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import PlotXY, { type PlotSeries, type PlotMarker } from '@/components/PlotXY.vue'
import WorkedExample, { type ExampleStep } from '@/components/WorkedExample.vue'
import ExerciseCard from '@/components/ExerciseCard.vue'
import { fmt } from '@/composables/useMath'

// ═══════════════════════════════════════════════════════════════
// SECTION 1: SOLOW PHASE DIAGRAM
// ═══════════════════════════════════════════════════════════════

const s     = ref(0.30)    // saving rate
const alpha = ref(0.33)    // capital share
const delta = ref(0.07)    // depreciation
const k0    = ref(0.5)     // initial capital

// Solow f(k) = k^α
function f(k: number, a: number): number { return Math.pow(Math.max(k, 1e-9), a) }

// Steady state k* : s·k*^α = δ·k*  →  k* = (s/δ)^(1/(1-α))
const kStar = computed(() => Math.pow(s.value / delta.value, 1 / (1 - alpha.value)))
// Golden Rule: α·k_GR^(α-1) = δ  →  k_GR = (α/δ)^(1/(1-α))
const kGolden = computed(() => Math.pow(alpha.value / delta.value, 1 / (1 - alpha.value)))

const yStar = computed(() => f(kStar.value, alpha.value))
const cStar = computed(() => (1 - s.value) * yStar.value)

// Phase diagram grid
const K_MAX_FACTOR = 2.2
const kMax = computed(() => Math.max(kStar.value * K_MAX_FACTOR, k0.value * 1.3, 3))
const kGrid = computed(() => Array.from({ length: 120 }, (_, i) => (i / 119) * kMax.value))

// sf(k) and δk curves
const sfCurve = computed(() =>
  kGrid.value.map(k => ({ k, y: s.value * f(k, alpha.value) }))
)
const dkCurve = computed(() =>
  kGrid.value.map(k => ({ k, y: delta.value * k }))
)

// Animated convergence path
const MAX_ITER = 60
const running  = ref(false)
const iter     = ref(0)
let   animTimer: ReturnType<typeof setInterval> | null = null

// Build full convergence path from k0
const kPath = computed(() => {
  const path: number[] = [k0.value]
  let k = k0.value
  for (let t = 0; t < MAX_ITER; t++) {
    k = k + s.value * f(k, alpha.value) - delta.value * k
    k = Math.max(0.001, k)
    path.push(k)
    if (Math.abs(k - kStar.value) < 1e-4) break
  }
  return path
})

const animState = computed<AnimationState>(() =>
  iter.value === 0 ? 'idle'
  : running.value ? 'playing'
  : iter.value >= kPath.value.length - 1 ? 'done'
  : 'paused'
)

function start() {
  if (iter.value >= kPath.value.length - 1) iter.value = 0
  running.value = true
  animTimer = setInterval(() => {
    if (iter.value >= kPath.value.length - 1) { stop(); return }
    iter.value++
  }, 80)
}
function stop() {
  running.value = false
  if (animTimer) { clearInterval(animTimer); animTimer = null }
}
function step() { if (iter.value < kPath.value.length - 1) iter.value++ }
function reset() { stop(); iter.value = 0 }

onUnmounted(stop)
watch([s, alpha, delta, k0], () => { stop(); iter.value = 0 })

// Chart geometry
const pdW = 500, pdH = 320
const pdM = { top: 14, right: 16, bottom: 40, left: 54 }
const pdIW = pdW - pdM.left - pdM.right
const pdIH = pdH - pdM.top  - pdM.bottom

const pdXSc = computed(() => d3.scaleLinear().domain([0, kMax.value]).range([0, pdIW]))
const pdYSc = computed(() => {
  const maxSF = s.value * f(kMax.value, alpha.value)
  const maxDK = delta.value * kMax.value
  return d3.scaleLinear().domain([0, Math.max(maxSF, maxDK) * 1.05]).range([pdIH, 0])
})
const pdXTicks = computed(() => pdXSc.value.ticks(6))
const pdYTicks = computed(() => pdYSc.value.ticks(5))

const lineGen = d3.line<{ k: number; y: number }>()
const sfPath = computed(() =>
  lineGen.x(d => pdXSc.value(d.k)).y(d => pdYSc.value(d.y))(sfCurve.value) ?? ''
)
const dkPath = computed(() =>
  lineGen.x(d => pdXSc.value(d.k)).y(d => pdYSc.value(d.y))(dkCurve.value) ?? ''
)

// Current k in animation
const curK = computed(() => kPath.value[Math.min(iter.value, kPath.value.length - 1)])
const curSF = computed(() => s.value * f(curK.value, alpha.value))
const curDK = computed(() => delta.value * curK.value)

// Arrow direction
const arrowDir = computed(() => curSF.value > curDK.value ? 1 : -1) // 1=rightward, -1=leftward

// Convergence path as SVG polyline points (capital path on x-axis level)
const kPathPoints = computed(() => {
  const pts = kPath.value.slice(0, iter.value + 1)
  return pts.map(k => `${pdXSc.value(k)},${pdYSc.value(delta.value * k)}`).join(' ')
})

// ═══════════════════════════════════════════════════════════════
// SECTION 2: AK MODEL VS SOLOW
// ═══════════════════════════════════════════════════════════════

const A_ak   = ref(0.12)   // AK productivity
const s2     = ref(0.30)   // saving rate (shared with Solow for comparison)
const alpha2 = ref(0.33)
const delta2 = ref(0.07)
const k0_2   = ref(1.0)    // initial capital for both
const T_PERIODS = 50

// AK model: k_{t+1} = (1-δ)k_t + s·A·k_t = [1 + s·A - δ]·k_t
// Growth rate: γ_AK = s·A - δ (net)
const gammaAK = computed(() => s2.value * A_ak.value - delta2.value)

// Solow path: k_{t+1} = k_t + s·k_t^α - δ·k_t
function solow50(k0v: number, sv: number, av: number, dv: number): number[] {
  const path: number[] = [k0v]
  let k = k0v
  for (let t = 0; t < T_PERIODS; t++) {
    k = k + sv * Math.pow(Math.max(k, 1e-9), av) - dv * k
    k = Math.max(0.001, k)
    path.push(k)
  }
  return path
}

// AK path: k_{t+1} = k_t · (1 + s·A - δ)
function ak50(k0v: number, sv: number, Av: number, dv: number): number[] {
  const g = 1 + sv * Av - dv
  return Array.from({ length: T_PERIODS + 1 }, (_, t) => k0v * Math.pow(Math.max(g, 0.001), t))
}

const solowPath = computed(() => solow50(k0_2.value, s2.value, alpha2.value, delta2.value))
const akPath    = computed(() => ak50(k0_2.value, s2.value, A_ak.value, delta2.value))

// GDP paths (y = f(k))
const solowGDP = computed(() => solowPath.value.map(k => Math.pow(Math.max(k, 1e-9), alpha2.value)))
const akGDP    = computed(() => akPath.value.map(k => A_ak.value * k))

// Chart
const gpW = 500, gpH = 280
const gpM = { top: 12, right: 16, bottom: 40, left: 58 }
const gpIW = gpW - gpM.left - gpM.right
const gpIH = gpH - gpM.top  - gpM.bottom

const gpXSc = computed(() => d3.scaleLinear().domain([0, T_PERIODS]).range([0, gpIW]))
const gpYSc = computed(() => {
  const allY = [...solowGDP.value, ...akGDP.value]
  const hi = Math.min(d3.max(allY) ?? 10, 50)
  return d3.scaleLinear().domain([0, hi * 1.05]).range([gpIH, 0])
})
const gpXTicks = computed(() => gpXSc.value.ticks(6))
const gpYTicks = computed(() => gpYSc.value.ticks(5))

type GdpPt = { t: number; y: number }
const lineGen2 = d3.line<GdpPt>()

const solowGDPPath = computed(() => {
  const pts: GdpPt[] = solowGDP.value.map((y, t) => ({ t, y }))
  return lineGen2.x(d => gpXSc.value(d.t)).y(d => gpYSc.value(d.y))(pts) ?? ''
})
const akGDPPath = computed(() => {
  const pts: GdpPt[] = akGDP.value.map((y, t) => ({ t, y }))
  return lineGen2.x(d => gpXSc.value(d.t)).y(d => gpYSc.value(d.y))(pts) ?? ''
})

// Solow steady state GDP level
const kStar2 = computed(() => Math.pow(s2.value / delta2.value, 1 / (1 - alpha2.value)))
const yStar2 = computed(() => Math.pow(kStar2.value, alpha2.value))
const yStarLine = computed(() => gpYSc.value(yStar2.value))

// Growth gap at t=50
const gap50 = computed(() => {
  const ak = akGDP.value[T_PERIODS]
  const sl = solowGDP.value[T_PERIODS]
  return ((ak / sl - 1) * 100).toFixed(1)
})

// ═══════════════════════════════════════════════════════════════
// SECTION 3: RESEARCH AND MONOPOLISTIC COMPETITION (§15.6)
// Market: R_m κ = Ω_m(R_m) (15.6.10), planner: R_s κ = Ω_s(R_s) (15.6.14),
// growth (c'/c)^σ = β(1+R) (15.6.11, 15.6.13).
// ═══════════════════════════════════════════════════════════════

const rdAlpha = ref(0.5)
const rdKappa = ref(1.0)
const rdL = ref(1.0)
const rdBeta = ref(0.96)
const rdSigma = ref(2.0)

// Ω_s(R) = (1−α)(α/(1+R))^{α/(1−α)} L ; Ω_m(R) = α^{1/(1−α)} Ω_s(R)
function omegaS(R: number, a: number, L: number) { return (1 - a) * Math.pow(a / (1 + R), a / (1 - a)) * L }
function omegaM(R: number, a: number, L: number) { return Math.pow(a, 1 / (1 - a)) * omegaS(R, a, L) }
// Root of Ω(R) − Rκ = 0 (Ω decreasing, Rκ increasing ⇒ unique positive root)
function solveR(om: (R: number) => number, kappa: number): number {
  let lo = 0, hi = 1
  while (om(hi) - hi * kappa > 0 && hi < 1e6) hi *= 2
  for (let i = 0; i < 80; i++) {
    const mid = (lo + hi) / 2
    if (om(mid) - mid * kappa > 0) lo = mid; else hi = mid
  }
  return (lo + hi) / 2
}
// Growth factor minus one; research stops (zero growth) when β(1+R) < 1
const rdGrowth = (R: number) => Math.max(0, Math.pow(rdBeta.value * (1 + R), 1 / rdSigma.value) - 1)

function rdSolve(a: number, kappa: number, L: number) {
  const Rm = solveR(R => omegaM(R, a, L), kappa)
  const Rs = solveR(R => omegaS(R, a, L), kappa)
  return { Rm, Rs, gm: rdGrowth(Rm), gs: rdGrowth(Rs) }
}
const rdNow = computed(() => rdSolve(rdAlpha.value, rdKappa.value, rdL.value))
const rdZm = computed(() => Math.pow(rdAlpha.value ** 2 / (1 + rdNow.value.Rm), 1 / (1 - rdAlpha.value)) * rdL.value)
const rdZs = computed(() => Math.pow(rdAlpha.value / (1 + rdNow.value.Rs), 1 / (1 - rdAlpha.value)) * rdL.value)

const rdXMax = computed(() => Math.max(0.1, rdNow.value.Rs * 1.8))
const rdValueSeries = computed((): PlotSeries[] => {
  const a = rdAlpha.value, L = rdL.value, N = 160
  const m: [number, number][] = [], s: [number, number][] = []
  for (let i = 1; i <= N; i++) {
    const R = rdXMax.value * (i / N)
    m.push([R, omegaM(R, a, L) / R])
    s.push([R, omegaS(R, a, L) / R])
  }
  return [
    { name: 'market Ω_m(R)/R', points: m, color: colors.accent },
    { name: 'planner Ω_s(R)/R', points: s, color: colors.green },
  ]
})
const rdValueMarkers = computed((): PlotMarker[] => [
  { x: rdNow.value.Rm, y: rdKappa.value, label: 'R_m', color: colors.accent, r: 5 },
  { x: rdNow.value.Rs, y: rdKappa.value, label: 'R_s', color: colors.green, r: 5 },
])
const rdScaleSeries = computed((): PlotSeries[] => {
  const m: [number, number][] = [], s: [number, number][] = []
  for (let i = 0; i <= 80; i++) {
    const L = 0.1 + 4.9 * (i / 80)
    const r = rdSolve(rdAlpha.value, rdKappa.value, L)
    m.push([L, 100 * r.gm])
    s.push([L, 100 * r.gs])
  }
  return [
    { name: 'market growth', points: m, color: colors.accent },
    { name: 'planner growth', points: s, color: colors.green },
  ]
})

// ── Worked example 1: exogenous growth balanced path (15.3.1)
const egMu = ref(0.02)
const egSigma = ref(2)
const egBeta = ref(0.96)
const egDelta = ref(0.08)
const egAlpha = ref(0.36)
const egSteps = computed((): ExampleStep[] => {
  const mu = egMu.value, sg = egSigma.value, b = egBeta.value, d = egDelta.value, a = egAlpha.value
  const gross = Math.pow(1 + mu, sg) / b
  const fp = gross - 1 + d
  const K = Math.pow(a / fp, 1 / (1 - a))
  const y = Math.pow(K, a)
  const sRate = (mu + d) * K / y
  const Kgr = Math.pow(a / (mu + d), 1 / (1 - a))
  return [
    { title: 'Required return', text: 'On a balanced path consumption per unit of $X$ is constant, so per-capita consumption grows by the factor $c_{t+1}/c_t = 1+\\mu$. Solve (15.3.1) for the marginal product:',
      latex: `f'(\\hat K^*) = \\frac{(1+\\mu)^{\\sigma}}{\\beta} - 1 + \\delta = \\frac{${fmt(1 + mu, 3)}^{${fmt(sg, 1)}}}{${fmt(b, 3)}} - ${fmt(1 - d, 3)}`, result: `f'(\\hat K^*) = ${fmt(fp, 5)}` },
    { title: 'Capital per effective worker', text: 'With $f(\\hat K) = \\hat K^{\\alpha}$, $f\'(\\hat K) = \\alpha \\hat K^{\\alpha - 1}$:',
      latex: `\\hat K^* = \\left(\\frac{\\alpha}{f'(\\hat K^*)}\\right)^{1/(1-\\alpha)} = \\left(\\frac{${fmt(a, 2)}}{${fmt(fp, 5)}}\\right)^{${fmt(1 / (1 - a), 4)}}`, result: `\\hat K^* = ${fmt(K, 4)},\\quad f(\\hat K^*) = ${fmt(y, 4)}` },
    { title: 'Implied saving rate', text: 'Capital grows at rate $\\mu$ on the balanced path, so gross investment is $(\\mu + \\delta)K_t$. As a share of output:',
      latex: `s = \\frac{(\\mu+\\delta)\\hat K^*}{f(\\hat K^*)} = \\frac{${fmt(mu + d, 3)} \\times ${fmt(K, 4)}}{${fmt(y, 4)}}`, result: `s = ${fmt(sRate, 4)}` },
    { title: 'Compare with the Golden Rule', text: 'Consumption per unit of $X$ is $f(\\hat K) - (\\mu+\\delta)\\hat K$, maximized where $f\'(\\hat K) = \\mu + \\delta$:',
      latex: `\\hat K_{GR} = \\left(\\frac{${fmt(a, 2)}}{${fmt(mu + d, 3)}}\\right)^{${fmt(1 / (1 - a), 4)}} = ${fmt(Kgr, 4)}`,
      result: `\\hat K^* ${K < Kgr ? '<' : '\\ge'} \\hat K_{GR}` },
    { title: 'Interpretation', text: `Because $(1+\\mu)^{\\sigma}/\\beta - 1 > \\mu$ whenever $\\beta < 1$ and $\\sigma \\ge 1$, the optimal path keeps the return above $\\mu + \\delta$ and holds less capital than the Golden Rule (the modified Golden Rule). Here the gap in returns is ${fmt(fp - mu - d, 4)}.` },
  ]
})

// ── Worked example 2: two-sector (Uzawa-Lucas) model (15.5.5–15.5.9)
const ulA = ref(0.10)
const ulBeta = ref(0.96)
const ulSigma = ref(2)
const ulAlpha = ref(0.36)
const ulDelta = ref(0.08)
const ulSteps = computed((): ExampleStep[] => {
  const A = ulA.value, b = ulBeta.value, sg = ulSigma.value, a = ulAlpha.value, d = ulDelta.value
  const prod = b * (1 + A)
  const steps: ExampleStep[] = [
    { title: 'Growth rate (15.5.9)', text: 'Human capital earns gross return $1 + A$ per unit of time moved into schooling, so the Euler equation gives',
      latex: `1+\\mu = [\\beta(1+A)]^{1/\\sigma} = [${fmt(b, 3)} \\times ${fmt(1 + A, 3)}]^{1/${fmt(sg, 1)}} = ${fmt(prod, 4)}^{${fmt(1 / sg, 3)}}`,
      result: `1+\\mu = ${fmt(Math.pow(prod, 1 / sg), 5)}` },
  ]
  if (prod < 1) {
    steps.push({ title: 'No growth', text: `$\\beta(1+A) = ${fmt(prod, 4)} < 1$: schooling does not pay enough, so $\\mu$ would be negative. No time is spent in education ($\\phi = 1$) and human capital stays constant.` })
    return steps
  }
  const mu = Math.pow(prod, 1 / sg) - 1
  const phi = 1 - mu / A
  const mpk = Math.pow(1 + mu, sg) / b - 1 + d
  const kRatio = Math.pow(a / mpk, 1 / (1 - a))
  const cK = (Math.pow(1 + mu, sg) / b - (1 - a) * (1 - d)) / a - (1 + mu)
  steps.push(
    { title: 'Time allocation (15.5.8)', text: 'Human capital grows at $A(1-\\phi)$, so $\\phi = 1 - \\mu/A$:', latex: `\\phi = 1 - \\frac{${fmt(mu, 5)}}{${fmt(A, 3)}}`, result: `\\phi = ${fmt(phi, 4)}` },
    { title: 'Capital intensity (15.5.6)', text: 'The marginal product of physical capital must deliver the same consumption growth. Since $(1+\\mu)^{\\sigma}/\\beta = 1 + A$, the net return on physical capital equals $A$, the return on schooling:',
      latex: `\\alpha\\left(\\frac{K}{\\phi X}\\right)^{\\alpha-1} = \\frac{(1+\\mu)^{\\sigma}}{\\beta} - 1 + \\delta = ${fmt(mpk, 5)}`, result: `\\frac{K}{\\phi X} = ${fmt(kRatio, 4)}` },
    { title: 'Consumption-capital ratio (15.5.7)', text: 'On the balanced path $K_{t+1}/K_t = 1+\\mu$, so',
      latex: `\\frac{C}{K} = \\frac{(1+\\mu)^{\\sigma}\\beta^{-1} - (1-\\alpha)(1-\\delta)}{\\alpha} - (1+\\mu)`, result: `C/K = ${fmt(cK, 4)}` },
  )
  return steps
})
</script>

<template>
  <div class="chapter-page">
    <header class="ch-header">
      <div class="ch-num mono">Chapter 15</div>
      <h1 class="ch-title">Economic Growth</h1>
      <p class="ch-subtitle">Solow model, AK endogenous growth, convergence dynamics</p>
    </header>

    <ChapterIntro
      overview="Chapter 15 studies long-run growth. The Ramsey-Cass-Koopmans model adds optimal saving to the Solow model, pinning down the saving rate endogenously. The chapter also covers AK models of endogenous growth (where growth continues without diminishing returns) and the role of human capital and R&D in sustaining growth."
      :keyIdeas="[
        'In the Ramsey model, the saving rate is endogenous and governed by the Euler equation c_dot/c = (r - ρ)/σ where ρ is the discount rate and σ is the inverse EIS. The steady state satisfies r = ρ + σ·n (the modified golden rule) — not the golden rule f\'(k) = δ.',
        'The Ramsey model is saddle-path stable: there is a unique initial consumption level that puts the economy on the stable manifold converging to steady state. Any other initial consumption leads to explosive or exhausted paths.',
        'Endogenous growth: the AK model y = Ak has no diminishing returns to capital. Growth is sustained indefinitely at rate g = A/σ - ρ/σ. The level of technology A determines the long-run growth rate — policy can affect growth, not just levels.',
        'Human capital (Lucas 1988): if workers accumulate skills h, production is y = Ak(uh)^α where u is time spent working (1-u in studying). Balanced growth requires both physical and human capital to grow at the same rate.'
      ]"
    />

    <!-- ═══════════════════════════════════════════════════════════ -->
    <!-- SECTION 1: SOLOW PHASE DIAGRAM -->
    <!-- ═══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">
        Solow Model Phase Diagram
        <span class="section-badge">FLAGSHIP VISUALIZATION</span>
      </h2>
      <p class="section-desc">
        Capital accumulates until investment equals depreciation: s·f(k) = δk at k*. Below k*,
        net investment is positive and k rises; above k*, it falls. The Golden Rule maximises
        steady-state consumption: α·k_GR^(α-1) = δ. Click Play to animate convergence from k₀.
      </p>

      <div class="eq-row">
        <EquationCard
          :latex="'k_{t+1} - k_t = s\\,f(k_t) - \\delta k_t, \\quad f(k) = k^\\alpha'"
          label="Capital accumulation"
          description="Steady state where Δk = 0: k* = (s/δ)^{1/(1-α)}"
          purpose="The law of motion for capital per worker in the Solow model: new capital = investment minus depreciation."
          intuition="The steady state k* satisfies s·f(k*) = δ·k*: investment equals depreciation. If k < k*, investment exceeds depreciation and capital accumulates; if k > k*, capital shrinks. The model converges to k* from any starting point."
          notation="k_t — capital per effective worker; s — saving rate; f(k) = k^α — production function; δ — depreciation rate; k* — steady-state capital"
        />
        <EquationCard
          :latex="'k^* = \\left(\\frac{s}{\\delta}\\right)^{\\!\\frac{1}{1-\\alpha}}, \\quad k_{GR} = \\left(\\frac{\\alpha}{\\delta}\\right)^{\\!\\frac{1}{1-\\alpha}}'"
          label="Steady state &amp; Golden Rule"
          :color="colors.yellow"
          :highlight="true"
          purpose="Defines the two key capital levels: the model's steady state k* and the welfare-maximizing Golden Rule k_GR."
          intuition="The Golden Rule maximizes steady-state consumption. If k* < k_GR, the economy is saving too little — raising s increases both output and consumption in the long run. If k* > k_GR (dynamically inefficient, possible in OLG), saving too much."
          notation="k* — steady-state capital; s — saving rate; δ — depreciation; k_GR — Golden Rule capital; α — capital share"
        />
        <EquationCard
          :latex="'c^* = (1-s)\\,f(k^*), \\quad c_{GR} = f(k_{GR}) - \\delta k_{GR}'"
          label="Steady-state consumption"
          :color="colors.cyan"
          purpose="Gives the steady-state level of consumption per worker and the Golden Rule maximum."
          intuition="The Golden Rule saving rate s_GR = α in the Cobb-Douglas case. At s_GR, the marginal product of capital f'(k_GR) = δ — exactly the Solow condition for maximizing consumption. The Ramsey model endogenously approaches the modified Golden Rule (where r = ρ + n), not the Golden Rule."
          notation="c* — steady-state consumption; s — saving rate; f(k*) — output per worker; c_GR — Golden Rule consumption; δ — depreciation"
        />
      </div>

      <div class="eq-grid">
        <EquationCard
          latex="u'(c_t) = \beta u'(c_{t+1})\,(r_{t+1} + 1 - \delta)"
          label="15.2.8 — Euler equation"
          tag="15.2.8"
          description="Intertemporal optimality: MRS equals gross return on capital"
          :color="colors.cyan"
          purpose="The Ramsey model's optimality condition linking current and future marginal utility to the net return on capital."
          intuition="Unlike Solow, the Ramsey model's saving rate is determined by this Euler equation, not assumed. The economy is at the optimum when the return on saving (r+1-δ) equals the cost of delaying consumption (1/β). This gives the modified Golden Rule r* = ρ in steady state."
          notation="u'(c_t) — marginal utility of consumption; β — discount factor; r_{t+1} — return on capital; δ — depreciation rate"
        />
        <EquationCard
          latex="\left(\frac{c_{t+1}}{c_t}\right)^{\sigma} = \beta \left[f'\!\left(\hat{K}_{t+1}\right) + 1 - \delta\right]"
          label="15.2.9 — Consumption growth"
          tag="15.2.9"
          description="CRRA Euler condition: consumption grows when net return exceeds ρ = β^{-1}−1"
          :color="colors.yellow"
          :highlight="true"
          purpose="Determines the optimal consumption growth rate as a function of the net return and the elasticity of intertemporal substitution."
          intuition="This is the continuous-time Ramsey rule: c̃/c = (r-ρ)/σ where σ is the inverse EIS. Higher returns induce more saving (substitution effect). A higher ρ (impatience) means less saving. At steady state, r = ρ and consumption is constant."
          notation="c_{t+1}/c_t — gross consumption growth; σ — CRRA / inverse EIS; β — discount factor; f'(K̂) — marginal product of capital; δ — depreciation"
        />
        <EquationCard
          latex="f'\!\left(\hat{K}^*\right) = \beta^{-1} - (1-\delta)"
          label="15.2.10 — Modified golden rule"
          tag="15.2.10"
          description="Optimal capital intensity balances time preference against net marginal product"
          purpose="Pins down the steady-state capital-labor ratio when the labor input is constant, by setting consumption growth to zero in the Euler equation (15.2.9)."
          intuition="With X_t = L fixed, diminishing returns push f'(K̂) down as capital accumulates, and the Inada condition means the return eventually falls to β^{-1} − 1 + δ, where saving stops. Capital accumulation alone therefore cannot sustain growth. More patience (higher β) or more durable capital (lower δ) raises K̂*, a level effect only — the same logic as the Solow fixed point k* in the phase diagram, where sf(k) meets δk."
          notation="f'(\hat{K}^*) — marginal product of capital at the steady-state capital-labor ratio; \hat{K}^* — steady-state K/X; \beta — discount factor; \delta — depreciation rate"
        />
        <EquationCard
          latex="F(K_t, X_t) = X_t f\!\left(\hat{K}_t\right), \quad \hat{K}_t \equiv \frac{K_t}{X_t}"
          label="15.2.2 — CRS production"
          tag="15.2.2"
          description="Constant returns production function written in intensive form with technology X_t"
          :color="colors.magenta"
          purpose="Sets up the chapter's common production structure: constant returns to scale in capital K and the labor input X, written in per-unit-of-X form."
          intuition="Constant returns let output be scaled by X_t, so everything depends on the single ratio K̂ = K/X. Growth models then differ only in what X_t is and how it grows — fixed labor, exogenous labor-augmenting technology, human capital, or externalities. By Euler's theorem, paying each factor its marginal product exactly exhausts output."
          notation="F(K_t, X_t) — aggregate output; K_t — physical capital; X_t — effective labor input (its meaning varies by model); f(\cdot) — intensive-form production function; \hat{K}_t — capital per unit of X, K_t/X_t"
        />
      </div>

      <div class="slider-grid">
        <SliderControl v-model="s"     :min="0.05" :max="0.60" :step="0.01" label="s \text{ (saving rate)}" />
        <SliderControl v-model="alpha" :min="0.15" :max="0.60" :step="0.01" label="\alpha \text{ (capital share)}" />
        <SliderControl v-model="delta" :min="0.02" :max="0.15" :step="0.01" label="\delta \text{ (depreciation)}" />
        <SliderControl v-model="k0"    :min="0.05" :max="8.0"  :step="0.05" label="k_0 \text{ (initial capital)}" />
      </div>

      <StepAnimator
        :state="animState"
        :iter="iter"
        :max-iter="kPath.length - 1"
        @play="start"
        @pause="stop"
        @step="step"
        @reset="reset"
      />

      <div class="chart-row">
        <div class="chart-panel">
          <div class="chart-title">Phase diagram: sf(k) vs δk</div>
          <svg viewBox="0 0 500 320" style="width:100%; height:auto">
            <g :transform="`translate(${pdM.left},${pdM.top})`">
              <!-- Grid -->
              <line v-for="t in pdXTicks" :key="`xg${t}`"
                :x1="pdXSc(t)" :x2="pdXSc(t)" y1="0" :y2="pdIH"
                stroke="var(--border)" stroke-width="1" />
              <line v-for="t in pdYTicks" :key="`yg${t}`"
                x1="0" :x2="pdIW" :y1="pdYSc(t)" :y2="pdYSc(t)"
                stroke="var(--border)" stroke-width="1" />

              <!-- sf(k) curve -->
              <path :d="sfPath" fill="none" :stroke="colors.cyan" stroke-width="2.5" />
              <!-- δk line -->
              <path :d="dkPath" fill="none" :stroke="colors.accent" stroke-width="2" />

              <!-- Steady state k* -->
              <line :x1="pdXSc(kStar)" :x2="pdXSc(kStar)" y1="0" :y2="pdIH"
                stroke="var(--yellow)" stroke-width="1.5" stroke-dasharray="5,3" />
              <text :x="pdXSc(kStar)+3" y="12" font-size="9" :fill="colors.yellow">k*={{ kStar.toFixed(2) }}</text>

              <!-- Golden Rule k_GR -->
              <line :x1="pdXSc(kGolden)" :x2="pdXSc(kGolden)" y1="0" :y2="pdIH"
                :stroke="colors.green" stroke-width="1.2" stroke-dasharray="3,4" opacity="0.8" />
              <text :x="pdXSc(kGolden)+3" :y="pdIH - 6" font-size="9" :fill="colors.green">k_GR={{ kGolden.toFixed(2) }}</text>

              <!-- Convergence path dots -->
              <polyline v-if="iter > 0"
                :points="kPathPoints"
                fill="none" :stroke="colors.magenta" stroke-width="1.5" stroke-dasharray="3,2" opacity="0.6" />

              <!-- Current k dot -->
              <line v-if="iter > 0"
                :x1="pdXSc(curK)" :x2="pdXSc(curK)" y1="0" :y2="pdIH"
                :stroke="colors.magenta" stroke-width="1" stroke-dasharray="2,3" opacity="0.5" />
              <circle v-if="iter > 0"
                :cx="pdXSc(curK)" :cy="pdYSc(curSF)"
                r="5" :fill="colors.cyan" stroke="var(--bg)" stroke-width="1.5" />
              <circle v-if="iter > 0"
                :cx="pdXSc(curK)" :cy="pdYSc(curDK)"
                r="5" :fill="colors.accent" stroke="var(--bg)" stroke-width="1.5" />

              <!-- Arrow showing direction -->
              <text v-if="iter > 0 && iter < kPath.length - 1"
                :x="pdXSc(curK) + (arrowDir > 0 ? 8 : -16)"
                :y="pdYSc((curSF + curDK) / 2)"
                font-size="14" :fill="colors.magenta">{{ arrowDir > 0 ? '→' : '←' }}</text>

              <!-- k0 marker -->
              <line :x1="pdXSc(k0)" :x2="pdXSc(k0)" y1="0" :y2="pdIH"
                stroke="var(--muted)" stroke-width="1" stroke-dasharray="2,4" opacity="0.5" />
              <text :x="pdXSc(k0)+2" :y="pdIH - 18" font-size="9" fill="var(--dim)">k₀</text>

              <!-- Axes -->
              <g :transform="`translate(0,${pdIH})`">
                <line x1="0" :x2="pdIW" stroke="var(--border)" />
                <text v-for="t in pdXTicks" :key="`xt${t}`"
                  :x="pdXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
                <text :x="pdIW/2" y="32" text-anchor="middle" font-size="10" fill="var(--muted)">capital k</text>
              </g>
              <g>
                <line x1="0" x2="0" y1="0" :y2="pdIH" stroke="var(--border)" />
                <text v-for="t in pdYTicks" :key="`yt${t}`"
                  x="-6" :y="pdYSc(t)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t.toFixed(2) }}</text>
                <text x="-42" :y="pdIH/2" text-anchor="middle" font-size="10" fill="var(--muted)"
                  :transform="`rotate(-90,-42,${pdIH/2})`">investment</text>
              </g>

              <!-- Legend -->
              <g :transform="`translate(${pdIW - 130}, 4)`">
                <rect width="130" height="56" fill="var(--panel)" rx="3" opacity="0.93" />
                <line x1="6" y1="12" x2="22" y2="12" :stroke="colors.cyan" stroke-width="2" />
                <text x="26" y="15" font-size="9" fill="var(--muted)">sf(k) — investment</text>
                <line x1="6" y1="28" x2="22" y2="28" :stroke="colors.accent" stroke-width="2" />
                <text x="26" y="31" font-size="9" fill="var(--muted)">δk — depreciation</text>
                <line x1="6" y1="44" x2="22" y2="44" :stroke="colors.magenta" stroke-width="1.5" stroke-dasharray="3,2" />
                <text x="26" y="47" font-size="9" fill="var(--muted)">convergence path</text>
              </g>
            </g>
          </svg>
          <p class="chart-note">
            sf(k) (cyan) meets δk (red) at k* = {{ kStar.toFixed(3) }}.
            Green dashed line = Golden Rule k_GR = {{ kGolden.toFixed(3) }}.
            {{ s > alpha ? 'Saving rate exceeds capital share: overcapitalization.' : 'Below Golden Rule: raise saving to maximise c*.' }}
          </p>
        </div>

        <!-- Stat cards -->
        <div class="stats-col">
          <div class="stat-card">
            <div class="stat-label">k* (steady state)</div>
            <div class="stat-val" :style="{ color: colors.yellow }">{{ kStar.toFixed(3) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">k_GR (Golden Rule)</div>
            <div class="stat-val" :style="{ color: colors.green }">{{ kGolden.toFixed(3) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">y* = f(k*)</div>
            <div class="stat-val" :style="{ color: colors.cyan }">{{ yStar.toFixed(3) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">c* = (1-s)·y*</div>
            <div class="stat-val" :style="{ color: colors.magenta }">{{ cStar.toFixed(3) }}</div>
          </div>
          <div class="stat-card" v-if="iter > 0">
            <div class="stat-label">Current k (t={{ iter }})</div>
            <div class="stat-val">{{ curK.toFixed(3) }}</div>
          </div>
          <div class="stat-card" v-if="iter > 0">
            <div class="stat-label">Gap to k*</div>
            <div class="stat-val" :style="{ color: colors.accent }">{{ (curK - kStar).toFixed(3) }}</div>
          </div>
        </div>
      </div>
    </section>

    <!-- ═══════════════════════════════════════════════════════════ -->
    <!-- SECTION 2: AK MODEL VS SOLOW -->
    <!-- ═══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">AK Model vs Solow — Endogenous Growth</h2>
      <p class="section-desc">
        The AK model replaces f(k)=k^α with f(k)=Ak (linear), eliminating diminishing returns.
        Solow converges to k* and grows only via exogenous TFP; AK grows perpetually at rate
        γ = sA − δ. Even modest differences in A compound dramatically over time — the "level effect
        vs growth effect" distinction central to policy debates about R&amp;D and education.
      </p>

      <div class="eq-row">
        <EquationCard
          :latex="'\\text{AK: }\\; k_{t+1} = (1 + sA - \\delta)\\,k_t \\implies \\gamma = sA - \\delta'"
          label="AK perpetual growth"
          :highlight="true"
          description="No steady state — capital and output grow without bound"
          purpose="Shows that with a linear technology y = Ak and a constant saving rate, capital grows at a constant rate forever, so long-run growth is endogenous."
          intuition="Because the marginal product A never falls, each extra unit of capital adds the same output, and the gross growth factor 1 + sA − δ is constant. Policies that raise s or A change the growth rate itself, not just the level, so small differences compound exponentially — compare the diverging magenta path with the cyan Solow path in the chart. If sA < δ the economy shrinks steadily."
          notation="k_t — capital per worker; s — saving rate; A — constant marginal (and average) product of capital; \delta — depreciation rate; \gamma — net growth rate of k (and output)"
        />
        <EquationCard
          :latex="'\\text{Solow: }\\; k_{t+1} - k_t = s k_t^\\alpha - \\delta k_t \\to 0 \\text{ as } k\\to k^*'"
          label="Solow convergence"
          :color="colors.cyan"
          description="Convergence to fixed k* — long-run growth requires exogenous TFP"
          purpose="States the Solow law of motion for capital with Cobb-Douglas output, whose fixed point k* = (s/δ)^{1/(1−α)} is the benchmark the AK model breaks."
          intuition="Saving sk^α has diminishing returns while depreciation δk is linear, so the gap closes as capital accumulates and growth dies out. Starting below k*, the economy grows fast at first and slows down; starting above, it shrinks. A higher saving rate raises k* (a level effect) but leaves long-run growth at zero; as α → 1 the curve approaches the AK line and convergence becomes ever slower."
          notation="k_t — capital per worker; s — saving rate; \alpha — capital share; \delta — depreciation rate; k^* — steady-state capital"
        />
      </div>

      <div class="eq-grid">
        <EquationCard
          latex="(1+\mu)^{\sigma} = \beta \left[f'\!\left(\hat{K}^*\right) + 1 - \delta\right]"
          label="15.3.1 — Balanced growth Euler"
          tag="15.3.1"
          description="Exogenous growth: steady-state consumption growth 1+μ satisfies modified Euler condition"
          :color="colors.cyan"
          purpose="Determines the balanced-growth capital-to-effective-labor ratio K̂* when labor-augmenting technology grows exogenously at rate 1+μ."
          intuition="With X_t = A_t L growing at 1+μ, capital and consumption grow at the same rate, so K̂ and the return on capital stay constant. The return must be just high enough to make households choose consumption growth 1+μ. Higher β, lower σ, or lower δ raise K̂* and output levels, but the growth rate stays pinned at the exogenous μ."
          notation="1+\mu — gross growth rate of labor-augmenting technology (and of consumption); \sigma — inverse intertemporal elasticity of substitution; \beta — discount factor; f'(\hat{K}^*) — marginal product of capital on the balanced growth path; \delta — depreciation rate"
        />
        <EquationCard
          latex="1 + \mu = \left[\beta(1+A)\right]^{1/\sigma}"
          label="15.5.9 — Two-sector growth"
          tag="15.5.9"
          description="Lucas-Uzawa two-sector model: balanced growth rate from human capital accumulation"
          :color="colors.yellow"
          purpose="Gives the endogenous balanced growth rate of the Uzawa-Lucas model, where human capital is produced with the linear technology X_{t+1} − X_t = A(1−φ_t)X_t."
          intuition="Equating returns on human and physical capital makes the gross return 1+A, the productivity of the human-capital sector, so the Euler equation gives (1+μ)^σ = β(1+A). Because human capital is accumulated without diminishing returns, it plays the role of the AK model's A: growth rises with patience β and sector productivity A, and falls with σ. Growth is positive when β(1+A) ≥ 1 and feasible only if it stays below 1+A."
          notation="1+\mu — gross balanced growth rate of consumption, physical and human capital; \beta — discount factor; A — productivity of the human-capital accumulation technology (not the AK slider); \sigma — inverse intertemporal elasticity of substitution"
        />
        <EquationCard
          latex="R_{ss}\,\kappa = \Omega_{ss}(R_{ss})"
          label="15.6.10 — Free-entry R&D"
          tag="15.6.10"
          description="Research arbitrage: invention cost κ equals discounted monopoly profit stream"
          :color="colors.magenta"
          purpose="Determines the balanced-growth interest rate in Romer's model of research and monopolistic competition through a free-entry condition on inventing new intermediate inputs."
          intuition="An inventor pays κ once and earns the monopoly profit Ω(R) every period forever, worth Ω(R)/R; free entry drives this value down to κ. Ω(R) is decreasing and convex in R while Rκ rises linearly, so they cross once. A larger labor force L raises profits and hence R — a scale effect — and a higher R raises growth through the Euler equation (15.6.11)."
          notation="R_{ss} — steady-state net interest rate; \kappa — cost of inventing a new intermediate input; \Omega_{ss}(R_{ss}) — per-period monopoly profit of an input producer"
        />
        <EquationCard
          latex="\left(\frac{c_{t+1}}{c_t}\right)^{\sigma} = \beta\,(1+R_{ss})"
          label="15.6.11 — Euler (monopolistic competition)"
          tag="15.6.11"
          description="Consumption Euler equation for Romer-style R&D / monopolistic competition economy"
          purpose="Turns the interest rate pinned down by free entry (15.6.10) into the economy's balanced growth rate of consumption and of the range of inputs."
          intuition="Growth is positive only when 1+R_{ss} > β^{-1}; otherwise invention does not pay, the range of inputs stays fixed and the interest rate equals β^{-1}. Because inventors capture only monopoly profits, not the full social value of a new input, the laissez-faire R_{ss} — and so growth — is below the planner's, which is the room for R&D policy. As in the AK model, anything that raises the return (larger L, lower κ) raises the growth rate, not just the level."
          notation="c_{t+1}/c_t — gross consumption growth; \sigma — inverse intertemporal elasticity of substitution; \beta — discount factor; R_{ss} — steady-state net interest rate from the free-entry condition"
        />
      </div>

      <div class="slider-grid">
        <SliderControl v-model="A_ak"   :min="0.05" :max="0.30" :step="0.005" label="A \text{ (AK productivity)}" />
        <SliderControl v-model="s2"     :min="0.05" :max="0.60" :step="0.01"  label="s \text{ (saving rate)}" />
        <SliderControl v-model="alpha2" :min="0.15" :max="0.60" :step="0.01"  label="\alpha \text{ (Solow share)}" />
        <SliderControl v-model="delta2" :min="0.02" :max="0.15" :step="0.01"  label="\delta \text{ (depreciation)}" />
        <SliderControl v-model="k0_2"   :min="0.1"  :max="5.0"  :step="0.1"   label="k_0 \text{ (initial capital)}" />
      </div>

      <div class="chart-row">
        <div class="chart-panel">
          <div class="chart-title">GDP level over {{ T_PERIODS }} periods: AK (magenta) vs Solow (cyan)</div>
          <svg viewBox="0 0 500 280" style="width:100%; height:auto">
            <g :transform="`translate(${gpM.left},${gpM.top})`">
              <!-- Grid -->
              <line v-for="t in gpXTicks" :key="`gxg${t}`"
                :x1="gpXSc(t)" :x2="gpXSc(t)" y1="0" :y2="gpIH"
                stroke="var(--border)" stroke-width="1" />
              <line v-for="t in gpYTicks" :key="`gyg${t}`"
                x1="0" :x2="gpIW" :y1="gpYSc(t)" :y2="gpYSc(t)"
                stroke="var(--border)" stroke-width="1" />

              <!-- Solow steady-state GDP -->
              <line x1="0" :x2="gpIW" :y1="yStarLine" :y2="yStarLine"
                stroke="var(--yellow)" stroke-width="1" stroke-dasharray="5,4" opacity="0.7" />
              <text :x="gpIW - 4" :y="yStarLine - 4" text-anchor="end"
                font-size="9" :fill="colors.yellow" opacity="0.9">y* Solow</text>

              <!-- GDP paths -->
              <path :d="solowGDPPath" fill="none" :stroke="colors.cyan"    stroke-width="2.5" />
              <path :d="akGDPPath"    fill="none" :stroke="colors.magenta" stroke-width="2.5" />

              <!-- Axes -->
              <g :transform="`translate(0,${gpIH})`">
                <line x1="0" :x2="gpIW" stroke="var(--border)" />
                <text v-for="t in gpXTicks" :key="`gxt${t}`"
                  :x="gpXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t }}</text>
                <text :x="gpIW/2" y="32" text-anchor="middle" font-size="10" fill="var(--muted)">period t</text>
              </g>
              <g>
                <line x1="0" x2="0" y1="0" :y2="gpIH" stroke="var(--border)" />
                <text v-for="t in gpYTicks" :key="`gyt${t}`"
                  x="-6" :y="gpYSc(t)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
                <text x="-46" :y="gpIH/2" text-anchor="middle" font-size="10" fill="var(--muted)"
                  :transform="`rotate(-90,-46,${gpIH/2})`">output y_t</text>
              </g>

              <!-- Legend -->
              <g :transform="`translate(${gpIW - 120}, 4)`">
                <rect width="120" height="42" fill="var(--panel)" rx="3" opacity="0.93" />
                <line x1="6" y1="12" x2="22" y2="12" :stroke="colors.cyan" stroke-width="2.5" />
                <text x="26" y="15" font-size="9" fill="var(--muted)">Solow (y=k^α)</text>
                <line x1="6" y1="28" x2="22" y2="28" :stroke="colors.magenta" stroke-width="2.5" />
                <text x="26" y="31" font-size="9" fill="var(--muted)">AK (y=Ak)</text>
              </g>
            </g>
          </svg>
          <p class="chart-note">
            AK growth rate γ = {{ (gammaAK * 100).toFixed(2) }}% per period.
            {{ gammaAK > 0 ? `AK output at t=50 is ${gap50}% above Solow.` : 'AK declines (sA < δ) — need sA > δ for growth.' }}
            Solow converges to y* = {{ yStar2.toFixed(3) }}.
          </p>
        </div>

        <div class="stats-col">
          <div class="stat-card">
            <div class="stat-label">AK growth rate γ = sA−δ</div>
            <div class="stat-val" :style="{ color: gammaAK > 0 ? colors.magenta : colors.accent }">
              {{ (gammaAK * 100).toFixed(2) }}%
            </div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Solow k* (convergence)</div>
            <div class="stat-val" :style="{ color: colors.cyan }">{{ kStar2.toFixed(3) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Solow y* (long run)</div>
            <div class="stat-val" :style="{ color: colors.yellow }">{{ yStar2.toFixed(3) }}</div>
          </div>
          <div class="stat-card" v-if="gammaAK > 0">
            <div class="stat-label">AK vs Solow at t=50</div>
            <div class="stat-val" :style="{ color: colors.magenta }">+{{ gap50 }}%</div>
          </div>
        </div>
      </div>
    </section>

    <!-- Cross-link -->
    <div class="crosslink-card">
      <div class="crosslink-header">
        <span class="crosslink-icon">→</span>
        <span class="crosslink-label">Growth as Policy Problem (Ch 16, Ch 20)</span>
      </div>
      <p class="crosslink-body">
        The Solow model abstracts away from household optimisation. Ch 16 (Ramsey taxation) asks:
        given that saving responds to after-tax returns, what tax τ_k maximises long-run welfare?
        The Chamley-Judd result (τ_k → 0) turns partly on the AK insight — capital taxes compound
        like a growing wedge. In the Roman model, debasement acts as a capital tax on silver holdings,
        shifting the effective depreciation path.
      </p>
      <div class="crosslink-badges">
        <span class="xlink-badge">Ch 11: Fiscal in growth</span>
        <span class="xlink-badge">Ch 16: Zero capital tax</span>
        <span class="xlink-badge">Ch 20: Recursive Ramsey</span>
      </div>
    </div>

    <!-- SECTION 3: RESEARCH AND MONOPOLISTIC COMPETITION -->
    <section class="section">
      <h2 class="section-title">Research, Monopoly Profits and Growth (§15.6) <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        In Romer’s expanding-variety model, inventing a new intermediate input costs κ and earns monopoly profit Ω<sub>m</sub>(R) forever.
        Free entry sets the present value Ω<sub>m</sub>(R)/R equal to κ (15.6.10), which pins down the interest rate R<sub>m</sub> and,
        through the Euler equation (15.6.11), the growth rate. A planner values a new input at its full social surplus Ω<sub>s</sub>(R),
        which is larger by the factor α<sup>−1/(1−α)</sup>, so it chooses a higher R<sub>s</sub> and faster growth. When β(1 + R) &lt; 1 nobody does
        research and growth is zero. The right panel shows the scale effect: a larger labor force L raises growth.
      </p>
      <div class="eq-grid">
        <EquationCard :latex="'\\Omega_m(R) = (1-\\alpha)\\,\\alpha^{\\frac{1}{1-\\alpha}}\\left(\\frac{\\alpha}{1+R}\\right)^{\\frac{\\alpha}{1-\\alpha}} L'" label="15.6.8 — Monopoly profit flow" tag="15.6.8"
          purpose="Per-period profit of the monopolist that owns one input, when it charges the markup price (1 + R)/α (15.6.7a)."
          intuition="A higher interest rate raises the rental cost of the capital embodied in the input, so the monopolist sells less and earns less. A larger labor force raises demand for every input."
          notation="Ω_m — profit flow; α — elasticity of output with respect to each input; R — interest rate; L — labor force" />
        <EquationCard :latex="'R_m\\,\\kappa = \\Omega_m(R_m)'" label="15.6.10 — Free entry into research" tag="15.6.10" :color="colors.accent"
          purpose="A new input is invented until its cost κ equals the present value of its profits, Ω_m(R)/R (15.6.9)."
          intuition="The left side rises with R and the right side falls, so there is exactly one solution. In the left chart it is where the falling curve Ω_m(R)/R crosses the horizontal line κ."
          notation="R_m — market interest rate; κ — cost of inventing one input; Ω_m(R) — monopoly profit flow" />
        <EquationCard :latex="'R_s\\,\\kappa = (1-\\alpha)\\left(\\frac{\\alpha}{1+R_s}\\right)^{\\frac{\\alpha}{1-\\alpha}} L \\equiv \\Omega_s(R_s)'" label="15.6.14 — Planner’s research condition" tag="15.6.14" :color="colors.green"
          purpose="The social analogue of free entry: the planner supplies each input at marginal cost and credits research with the whole surplus an input creates."
          intuition="Ω_s(R) = α^{−1/(1−α)} Ω_m(R) (compare 15.6.15). With α = 0.5 the social value is four times the private one, so R_s is well above R_m."
          notation="R_s — planner’s rate of return; Ω_s — social surplus per input; α, L, κ — as above" />
        <EquationCard :latex="'\\left(\\frac{c_{t+1}}{c_t}\\right)^{\\sigma} = \\beta\\,(1+R)'" label="15.6.11 / 15.6.13 — Growth rate" tag="15.6.11" :color="colors.cyan"
          purpose="Turns the interest rate on the balanced path into a consumption growth rate."
          intuition="Growth is (β(1+R))^{1/σ} − 1. Since R_s > R_m, the market economy grows too slowly. Subsidizing research or the purchase of inputs can close the gap."
          notation="c_t — consumption; σ — inverse intertemporal elasticity; β — discount factor; R — R_m or R_s" />
      </div>
      <div class="chart-row">
        <div class="slider-grid">
          <SliderControl v-model="rdAlpha" :min="0.2" :max="0.8" :step="0.01" label="\alpha" />
          <SliderControl v-model="rdKappa" :min="0.2" :max="5" :step="0.05" label="\kappa" />
          <SliderControl v-model="rdL" :min="0.1" :max="5" :step="0.05" label="L" />
          <SliderControl v-model="rdBeta" :min="0.9" :max="0.99" :step="0.005" label="\beta" />
          <SliderControl v-model="rdSigma" :min="0.5" :max="4" :step="0.1" label="\sigma" />
        </div>
        <div class="stats-col">
          <div class="stat-card"><div class="stat-label">R_m (market)</div><div class="stat-val" :style="{ color: colors.accent }">{{ fmt(rdNow.Rm, 4) }}</div></div>
          <div class="stat-card"><div class="stat-label">R_s (planner)</div><div class="stat-val" :style="{ color: colors.green }">{{ fmt(rdNow.Rs, 4) }}</div></div>
          <div class="stat-card"><div class="stat-label">growth: market / planner</div><div class="stat-val">{{ fmt(100 * rdNow.gm, 2) }}% / {{ fmt(100 * rdNow.gs, 2) }}%</div></div>
          <div class="stat-card"><div class="stat-label">input per variety Z_m / Z_s</div><div class="stat-val" :style="{ color: colors.cyan }">{{ fmt(rdZm, 3) }} / {{ fmt(rdZs, 3) }}</div></div>
        </div>
      </div>
      <div class="two-charts">
        <PlotXY :series="rdValueSeries" :markers="rdValueMarkers" :hlines="[{ value: rdKappa, label: 'κ', color: colors.yellow }]"
          :x-domain="[0, rdXMax]" :y-domain="[0, 3 * rdKappa]"
          x-label="interest rate R" y-label="value of an input, Ω(R)/R" title="Free entry: Ω(R)/R = κ" legend="top-right" />
        <PlotXY :series="rdScaleSeries" :vlines="[{ value: rdL, label: 'L', color: colors.muted }]"
          :markers="[{ x: rdL, y: 100 * rdNow.gm, color: colors.accent }, { x: rdL, y: 100 * rdNow.gs, color: colors.green }]"
          x-label="labor force L" y-label="growth rate (%)" title="Scale effect: growth vs. L" legend="top-left" :x-domain="[0.1, 5]" />
      </div>
    </section>

    <!-- WORKED EXAMPLES -->
    <section class="section">
      <h2 class="section-title">Worked Examples</h2>
      <WorkedExample title="Balanced growth with exogenous technical change" reference="§15.3"
        problem="Labor-augmenting technology grows at rate $\mu$, utility is CRRA with parameter $\sigma$, and $f(\hat K) = \hat K^{\alpha}$. Use (15.3.1) to find capital per effective worker on the balanced growth path, the saving rate it implies, and compare it with the Golden Rule."
        :steps="egSteps"
        conclusion="Faster technical change raises the required return $(1+\mu)^{\sigma}/\beta - 1 + \delta$ and lowers $\hat K^*$. The saving rate is not a parameter here, as in Solow’s model; it is whatever the Euler equation implies.">
        <SliderControl v-model="egMu" :min="0" :max="0.05" :step="0.005" label="\mu" />
        <SliderControl v-model="egSigma" :min="0.5" :max="4" :step="0.1" label="\sigma" />
        <SliderControl v-model="egBeta" :min="0.9" :max="0.99" :step="0.005" label="\beta" />
        <SliderControl v-model="egDelta" :min="0.02" :max="0.15" :step="0.01" label="\delta" />
        <SliderControl v-model="egAlpha" :min="0.2" :max="0.6" :step="0.01" label="\alpha" />
      </WorkedExample>
      <WorkedExample title="Growth through human capital (two-sector model)" reference="§15.5.2"
        problem="Goods are produced with $K_t^{\alpha}(\phi_t X_t)^{1-\alpha}$, and human capital grows as $X_{t+1} - X_t = A(1-\phi_t)X_t$ (15.5.5). Find the balanced growth rate, the share of time spent working, the capital intensity and the consumption-capital ratio."
        :steps="ulSteps"
        conclusion="Long-run growth depends on the schooling technology $A$ and preferences, and not on $\alpha$ or $\delta$: those only affect ratios such as $K/(\phi X)$ and $C/K$. Because human capital is reproducible, diminishing returns to physical capital do not stop growth.">
        <SliderControl v-model="ulA" :min="0.02" :max="0.2" :step="0.005" label="A" />
        <SliderControl v-model="ulBeta" :min="0.9" :max="0.99" :step="0.005" label="\beta" />
        <SliderControl v-model="ulSigma" :min="0.5" :max="4" :step="0.1" label="\sigma" />
        <SliderControl v-model="ulAlpha" :min="0.2" :max="0.6" :step="0.01" label="\alpha" />
        <SliderControl v-model="ulDelta" :min="0.02" :max="0.15" :step="0.01" label="\delta" />
      </WorkedExample>
    </section>

    <!-- EXERCISES -->
    <section class="section">
      <h2 class="section-title">Exercises</h2>
      <ExerciseCard number="15.A" title="Modified golden rule" difficulty="easy" reference="eq. 15.2.10"
        prompt="With a fixed labor input, $f(\hat K) = \hat K^{0.36}$, $\beta = 0.96$ and $\delta = 0.08$, compute the steady-state capital ratio $\hat K^*$ from $f'(\hat K^*) = \beta^{-1} - (1 - \delta)$."
        :answer="Math.pow(0.36 / (1 / 0.96 - 0.92), 1 / 0.64)" answer-label="$\hat K^* =$"
        :hints="['$\\beta^{-1} - 1 + \\delta = 0.041667 + 0.08 = 0.121667$.', 'Solve $0.36\\,\\hat K^{-0.64} = 0.121667$.']"
        :solution="['$f\'(\\hat K^*) = 1/0.96 - 0.92 = 0.121667$.', '$\\hat K^* = (0.36/0.121667)^{1/0.64} = 2.9589^{1.5625} \\approx 5.447$.']" />
      <ExerciseCard number="15.B" title="Exogenous growth raises the required return" difficulty="medium" reference="eq. 15.3.1"
        prompt="Same technology and $\beta, \delta$ as in 15.A, but labor-augmenting technology now grows at $\mu = 0.02$ and $\sigma = 2$. Compute $\hat K^*$ on the balanced growth path."
        :answer="Math.pow(0.36 / (1.02 * 1.02 / 0.96 - 0.92), 1 / 0.64)" answer-label="$\hat K^* =$"
        :hints="['$f\'(\\hat K^*) = (1+\\mu)^{\\sigma}/\\beta - 1 + \\delta$.', '$(1.02)^2/0.96 = 1.08375$.']"
        :solution="['$f\'(\\hat K^*) = 1.0404/0.96 - 0.92 = 0.16375$.', '$\\hat K^* = (0.36/0.16375)^{1.5625} = 2.1985^{1.5625} \\approx 3.424$, well below the 5.447 of exercise 15.A: households expecting richer futures want to borrow, which requires a higher return on capital.']" />
      <ExerciseCard number="15.C" title="Time spent in production" difficulty="medium" reference="eqs. 15.5.8–15.5.9"
        prompt="In the two-sector model with $\beta = 0.96$, $\sigma = 2$ and schooling productivity $A = 0.1$, find the fraction of time $\phi$ spent producing goods on the balanced growth path."
        :answer="1 - (Math.sqrt(0.96 * 1.1) - 1) / 0.1" answer-label="$\phi =$"
        :hints="['First compute $1 + \\mu = [\\beta(1+A)]^{1/\\sigma}$.', 'Then use $\\mu = A(1-\\phi)$.']"
        :solution="['$1 + \\mu = (0.96 \\times 1.1)^{1/2} = 1.056^{1/2} = 1.027619$, so $\\mu = 0.027619$.', '$\\phi = 1 - \\mu/A = 1 - 0.27619 = 0.7238$: about 28% of time goes to accumulating human capital.']" />
      <ExerciseCard number="15.D" title="Market interest rate with research" difficulty="hard" reference="eqs. 15.6.8, 15.6.10"
        prompt="In the expanding-variety model let $\alpha = 0.5$, $L = 1$ and $\kappa = 1$. Solve the free-entry condition $R_m\kappa = \Omega_m(R_m)$ for $R_m$."
        :answer="(-1 + Math.sqrt(1.25)) / 2" answer-label="$R_m =$"
        :hints="['With $\\alpha = 0.5$: $\\alpha^{1/(1-\\alpha)} = 0.25$ and $\\alpha/(1-\\alpha) = 1$.', 'So $\\Omega_m(R) = 0.5 \\times 0.25 \\times 0.5/(1+R) = 0.0625/(1+R)$.']"
        :solution="['The condition is $R(1+R) = 0.0625$, i.e. $R^2 + R - 0.0625 = 0$.', '$R_m = (-1 + \\sqrt{1.25})/2 \\approx 0.0590$. The planner condition is $R(1+R) = 0.25$, so $R_s = (-1+\\sqrt 2)/2 \\approx 0.2071$. With $\\beta = 0.96$ and $\\sigma = 2$ that is market growth of $(0.96 \\times 1.059)^{1/2} - 1 \\approx 0.83\\%$ against $7.6\\%$ for the planner.']" />
      <ExerciseCard number="15.E" title="Why the market grows too slowly" difficulty="easy" reference="§15.6.2"
        prompt="In the expanding-variety model of §15.6, why is the market growth rate below the planner’s?"
        :choices="['Households in the market economy are less patient than the planner.', 'An inventor captures only the monopoly profit, which is a fraction $\\alpha^{1/(1-\\alpha)}$ of the social surplus a new input creates, so too little research is done.', 'The market economy has diminishing returns to capital and the planner does not.', 'Competition drives profits from new inputs to zero.']"
        :correct-choice="1"
        :solution="['Both use the same $\\beta$ and $\\sigma$, so A is wrong. Each input earns positive monopoly profit forever, so D is wrong.', 'By (15.6.15), $\\Omega_m(R) = \\alpha^{1/(1-\\alpha)}\\Omega_s(R)$. Free entry equates $\\kappa$ to the private value, so the market return $R_m$ and growth $[\\beta(1+R_m)]^{1/\\sigma} - 1$ are below the planner’s. The markup also leads each monopolist to supply less of its input than the planner would ($Z_m < Z_s$ for the parameter values above; compare 15.6.16).']" />
    </section>

  <EquationDrawer :chapter="15" />
  </div>
</template>

<style scoped>
.ch-header { border-bottom: 1px solid var(--border); padding-bottom: 20px; }
.ch-num { font-size: 11px; color: var(--accent); font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; margin-bottom: 4px; }
.ch-title { font-size: 26px; font-weight: 700; color: var(--text); margin-bottom: 6px; }
.ch-subtitle { font-size: 14px; color: var(--muted); }
.section { display: flex; flex-direction: column; gap: 18px; }
.section-title { font-size: 16px; font-weight: 700; color: var(--text); display: flex; align-items: center; gap: 10px; flex-wrap: wrap; }
.section-badge { font-size: 10px; font-weight: 700; color: var(--accent); background: color-mix(in srgb, var(--accent) 12%, transparent); border: 1px solid var(--accent); border-radius: 4px; padding: 2px 7px; }
.section-desc { font-size: 13px; color: var(--muted); line-height: 1.6; max-width: 740px; }
.eq-row { display: flex; gap: 12px; flex-wrap: wrap; }
.eq-row > * { flex: 1; min-width: 220px; }
.eq-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(240px, 1fr)); gap: 12px; }
.slider-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; max-width: 560px; }
.chart-row { display: flex; gap: 24px; flex-wrap: wrap; align-items: flex-start; }
.stats-col { display: flex; flex-direction: column; gap: 10px; min-width: 180px; }
.stat-card { background: var(--card); border: 1px solid var(--border); border-radius: var(--radius); padding: 10px 14px; display: flex; flex-direction: column; gap: 4px; }
.stat-label { font-size: 11px; color: var(--muted); }
.stat-val { font-size: 18px; font-weight: 700; color: var(--text); font-family: var(--font-mono); }
.chart-panel { background: var(--card); border: 1px solid var(--border); border-radius: var(--radius-lg); padding: 14px; display: flex; flex-direction: column; gap: 8px; }
.chart-title { font-size: 11px; color: var(--muted); font-weight: 600; letter-spacing: 0.04em; }
.chart-note { font-size: 12px; color: var(--dim); line-height: 1.5; margin: 0; max-width: 500px; }
.crosslink-card { background: var(--card); border: 1px solid var(--border); border-left: 3px solid var(--cyan); border-radius: var(--radius); padding: 14px 18px; display: flex; flex-direction: column; gap: 8px; }
.crosslink-header { display: flex; align-items: center; gap: 8px; }
.crosslink-icon { font-size: 16px; color: var(--cyan); }
.crosslink-label { font-size: 13px; font-weight: 700; color: var(--cyan); }
.crosslink-body { font-size: 13px; color: var(--muted); line-height: 1.6; margin: 0; }
.crosslink-badges { display: flex; gap: 8px; flex-wrap: wrap; }
.xlink-badge { font-size: 11px; padding: 2px 9px; background: color-mix(in srgb, var(--cyan) 12%, transparent); border: 1px solid var(--cyan); border-radius: 20px; color: var(--cyan); }
.mono { font-family: var(--font-mono); }
.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; margin-top: 12px; }
</style>