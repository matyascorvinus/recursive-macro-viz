<script setup lang="ts">
// Appendix B: Linear Projections and Hidden Markov Models
// Visualizations: Projection Geometry, Hidden Markov Filter
import { ref, computed, watch, onMounted } from 'vue'
import * as d3 from 'd3'
import EquationCard from '@/components/EquationCard.vue'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import SliderControl from '@/components/SliderControl.vue'
import StepAnimator from '@/components/StepAnimator.vue'
import { useAnimation } from '@/composables/useAnimation'
import { useSeededRNG } from '@/composables/useSeededRNG'
import { colors } from '@/theme/anthropic'
import { renderMath, fmt } from '@/composables/useMath'
import PlotXY, { type PlotSeries, type PlotMarker } from '@/components/PlotXY.vue'
import WorkedExample, { type ExampleStep } from '@/components/WorkedExample.vue'
import ExerciseCard from '@/components/ExerciseCard.vue'

// ── Catalog equations ──
const eqOrthog = 'E[\\hat{Y} - Y | X] = 0 \\quad \\Leftrightarrow \\quad \\text{projection residual} \\perp X'
const eqOLS = '\\hat{\\beta} = (X\'X)^{-1}X\'Y,\\quad \\hat{Y} = X\\hat{\\beta} = P_X Y'
const eqHMM = 'x_{t+1} = P\'x_t + v_{t+1},\\quad y_t = Q\'x_t + u_t'
const eqBayesFilter = '\\mu_t(i) = \\Pr\\{x_t = i \\mid y_1,\\ldots,y_t\\}'
const eqRecursive = '\\hat{\\mu}(t+1) = \\operatorname{diag}(Q_j)\\,P\'\\mu(t),\\quad \\mu(t+1) = \\frac{\\hat{\\mu}(t+1)}{\\langle\\hat{\\mu}(t+1), \\mathbf{1}\\rangle}'

// ══════════════════════════════════════════════════
// VIZ 1: Projection Geometry
// ══════════════════════════════════════════════════
const projSvg = ref<SVGSVGElement | null>(null)
const yAngle = ref(55)
const xAngle = ref(15)

const W1 = 480, H1 = 400
const cx = W1 / 2, cy = H1 / 2
const vecLen = 150

const deg2rad = (d: number) => (d * Math.PI) / 180

const yVec = computed(() => {
  const r = deg2rad(yAngle.value)
  return { x: Math.cos(r) * vecLen, y: -Math.sin(r) * vecLen }
})
const xDir = computed(() => {
  const r = deg2rad(xAngle.value)
  return { x: Math.cos(r), y: -Math.sin(r) }
})
// Projection of Y onto X direction: proj = (Y . Xhat) Xhat
const projVec = computed(() => {
  const dot = yVec.value.x * xDir.value.x + yVec.value.y * xDir.value.y
  return { x: xDir.value.x * dot, y: xDir.value.y * dot }
})
const residualVec = computed(() => ({
  x: yVec.value.x - projVec.value.x,
  y: yVec.value.y - projVec.value.y,
}))
const residualNorm = computed(() => {
  const r = residualVec.value
  return Math.sqrt(r.x * r.x + r.y * r.y)
})

// Right-angle marker
const rightAnglePoints = computed(() => {
  const px = projVec.value.x, py = projVec.value.y
  const rx = residualVec.value.x, ry = residualVec.value.y
  const rn = residualNorm.value || 1
  const xn = Math.sqrt(px * px + py * py) || 1
  const sz = 12
  // Unit vectors
  const ux = px / xn, uy = py / xn
  const ur = rx / rn, ury = ry / rn
  const p0x = cx + px, p0y = cy + py
  return `${p0x + ur * sz},${p0y + ury * sz} ${p0x + ur * sz + ux * sz},${p0y + ury * sz + uy * sz} ${p0x + ux * sz},${p0y + uy * sz}`
})

// Subspace line endpoints (extend X direction across SVG)
const subspaceLineLen = 220
const xLineStart = computed(() => ({
  x: cx - xDir.value.x * subspaceLineLen,
  y: cy - xDir.value.y * subspaceLineLen,
}))
const xLineEnd = computed(() => ({
  x: cx + xDir.value.x * subspaceLineLen,
  y: cy + xDir.value.y * subspaceLineLen,
}))

const residualNormDisplay = computed(() => residualNorm.value.toFixed(2))
const projLabel = computed(() => renderMath('\\hat{Y} = P_X Y'))
const residLabel = computed(() => renderMath('e = Y - \\hat{Y}'))
const normLabel = computed(() => renderMath('\\|e\\|^2'))
const residualNormSq = computed(() => (residualNorm.value ** 2).toFixed(1))

// Arrow head helper
function arrowHead(x1: number, y1: number, x2: number, y2: number, size = 8): string {
  const dx = x2 - x1, dy = y2 - y1
  const len = Math.sqrt(dx * dx + dy * dy) || 1
  const ux = dx / len, uy = dy / len
  const px = -uy, py = ux
  return `${x2},${y2} ${x2 - ux * size + px * size * 0.4},${y2 - uy * size + py * size * 0.4} ${x2 - ux * size - px * size * 0.4},${y2 - uy * size - py * size * 0.4}`
}

// ══════════════════════════════════════════════════
// VIZ 2: Hidden Markov Filter
// ══════════════════════════════════════════════════
const hmmSvg = ref<SVGSVGElement | null>(null)
const W2 = 480, H2 = 300
const m2 = { t: 16, r: 20, b: 40, l: 52 }
const iW2 = W2 - m2.l - m2.r, iH2 = H2 - m2.t - m2.b

const nStates = 3
const stateColors = [colors.cyan, colors.accent, colors.green]
const stateNames = ['S₁', 'S₂', 'S₃']

// Transition matrix P (rows = from, cols = to) — editable via preset
const presetIdx = ref(0)
const presets = [
  { label: 'Persistent', P: [[0.8, 0.15, 0.05], [0.1, 0.8, 0.1], [0.05, 0.15, 0.8]] },
  { label: 'Fast mixing', P: [[0.4, 0.3, 0.3], [0.3, 0.4, 0.3], [0.3, 0.3, 0.4]] },
  { label: 'Cyclic', P: [[0.1, 0.8, 0.1], [0.1, 0.1, 0.8], [0.8, 0.1, 0.1]] },
]
const transMatrix = computed(() => presets[presetIdx.value].P)

// Emission: Gaussian with per-state mean, shared sigma
const emissionMeans = [-2, 0, 3]
const emissionSigma = 1.0

function gaussPdf(x: number, mu: number, sigma: number): number {
  const z = (x - mu) / sigma
  return Math.exp(-0.5 * z * z) / (sigma * Math.sqrt(2 * Math.PI))
}

// Generate sequence
const seqLen = 30
const { seed: rngSeed, normal, categorical } = useSeededRNG(42)

interface HMMSequence {
  trueStates: number[]
  observations: number[]
}

function generateSequence(): HMMSequence {
  rngSeed.value = 42
  const trueStates: number[] = []
  const observations: number[] = []
  let s = categorical([1 / 3, 1 / 3, 1 / 3])
  for (let t = 0; t < seqLen; t++) {
    if (t > 0) {
      s = categorical(transMatrix.value[s])
    }
    trueStates.push(s)
    const obs = normal(1, emissionMeans[s], emissionSigma)[0]
    observations.push(obs)
  }
  return { trueStates, observations }
}

const sequence = computed(() => generateSequence())

// Forward filter state
const beliefs = ref<number[][]>([])  // beliefs[t] = posterior at step t
const predictBelief = ref<number[] | null>(null) // intermediate predict step
const currentStep = ref(0)
const showingPredict = ref(false)

function forwardStep(t: number) {
  const P = transMatrix.value
  const obs = sequence.value.observations[t]

  // Get prior: either initial uniform or previous posterior
  let prior: number[]
  if (t === 0) {
    prior = [1 / 3, 1 / 3, 1 / 3]
  } else {
    prior = beliefs.value[t - 1]
  }

  // Predict step: multiply by P' (transpose)
  const predicted = [0, 0, 0]
  for (let j = 0; j < nStates; j++) {
    for (let i = 0; i < nStates; i++) {
      predicted[j] += P[i][j] * prior[i]
    }
  }
  predictBelief.value = [...predicted]

  // Update step: weight by emission likelihood
  const updated = predicted.map((p, i) => p * gaussPdf(obs, emissionMeans[i], emissionSigma))
  const total = updated.reduce((a, b) => a + b, 0)
  const posterior = updated.map((u) => u / total)

  beliefs.value = [...beliefs.value.slice(0, t), posterior]
}

// Animation
const { iter: hmmIter, state: hmmState, play: hmmPlay, pause: hmmPause, step: hmmStep, reset: hmmReset } = useAnimation({
  maxIter: seqLen,
  frameMs: 600,
  onStep(i: number) {
    showingPredict.value = false
    forwardStep(i)
    currentStep.value = i + 1
  },
})

function doReset() {
  hmmReset()
  beliefs.value = []
  predictBelief.value = null
  currentStep.value = 0
  showingPredict.value = false
}

function doStep() {
  hmmStep()
}

// Current belief for bar chart
const currentBelief = computed(() => {
  if (beliefs.value.length === 0) return [1 / 3, 1 / 3, 1 / 3]
  return beliefs.value[beliefs.value.length - 1]
})

// D3 scales for bar chart
const barX = d3.scaleBand<number>().domain([0, 1, 2]).range([0, iW2]).padding(0.3)
const barY = d3.scaleLinear().domain([0, 1]).range([iH2, 0])

// Watch preset changes to reset
watch(presetIdx, () => { doReset() })

// Observation display range
const obsDisplayStart = computed(() => Math.max(0, currentStep.value - 12))
const obsDisplaySlice = computed(() => {
  const s = obsDisplayStart.value
  const e = Math.min(currentStep.value, seqLen)
  return { start: s, obs: sequence.value.observations.slice(s, e), states: sequence.value.trueStates.slice(s, e) }
})

// ═══════════════════════════════════════════════════════════════
// SECTION 3: TWO-STATE HIDDEN MARKOV CHAIN WITH DISCRETE SIGNALS (§B.2–B.3)
// x_t ∈ {e_1, e_2} with transition matrix P; y_t ∈ {f_1, f_2} with Prob(y = f_j | x = e_i) = Q_ij.
// Filter: μ̂(t+1) = diag(Q_j) P' μ(t), μ(t+1) = μ̂(t+1) / ⟨μ̂(t+1), 1⟩.
// Common random numbers (drawn once) so that moving a slider changes the model, not the luck.
// ═══════════════════════════════════════════════════════════════

const hmP11 = ref(0.9)
const hmP22 = ref(0.8)
const hmQ = ref(0.75)
const HM_T = 150
const hmRng = useSeededRNG(2024)
const hmUx = hmRng.uniform(HM_T)
const hmUy = hmRng.uniform(HM_T)

// one filter step for the probability of state 2 after observing signal j ∈ {1, 2}
function hmPredict2(m2: number, p11: number, p22: number) { return m2 * p22 + (1 - m2) * (1 - p11) }
function hmUpdate2(pred2: number, j: 1 | 2, q: number) {
  const l2 = j === 2 ? q : 1 - q        // Q_{2j}
  const l1 = j === 1 ? q : 1 - q        // Q_{1j}
  const num = pred2 * l2
  return num / (num + (1 - pred2) * l1)
}

const hmSim = computed(() => {
  const p11 = hmP11.value, p22 = hmP22.value, q = hmQ.value
  const pi2 = (1 - p11) / (2 - p11 - p22)
  const x: number[] = [], y: (1 | 2)[] = [], mu: number[] = []
  let state = hmUx[0] < pi2 ? 2 : 1
  for (let t = 0; t < HM_T; t++) {
    if (t > 0) {
      const stay = state === 1 ? p11 : p22
      if (hmUx[t] >= stay) state = state === 1 ? 2 : 1
    }
    x.push(state)
    const sig: 1 | 2 = hmUy[t] < q ? (state as 1 | 2) : (state === 1 ? 2 : 1)
    y.push(sig)
    const prior2 = t === 0 ? pi2 : hmPredict2(mu[t - 1], p11, p22)
    mu.push(hmUpdate2(prior2, sig, q))
  }
  let hits = 0, avgTrue = 0
  for (let t = 0; t < HM_T; t++) {
    if ((mu[t] > 0.5 ? 2 : 1) === x[t]) hits++
    avgTrue += x[t] === 2 ? mu[t] : 1 - mu[t]
  }
  let sigHits = 0
  for (let t = 0; t < HM_T; t++) if (y[t] === x[t]) sigHits++
  return { x, y, mu, pi2, hitRate: hits / HM_T, avgTrue: avgTrue / HM_T, sigRate: sigHits / HM_T }
})

const hmPathSeries = computed((): PlotSeries[] => {
  const s = hmSim.value
  return [
    { name: 'x_t = e₂ (true state)', points: s.x.map((v, t): [number, number] => [t, v === 2 ? 1 : 0]), color: colors.muted, kind: 'step', width: 1.2, opacity: 0.8 },
    { name: 'μ_t(2) = Prob(x_t = e₂ | y^t)', points: s.mu.map((v, t): [number, number] => [t, v]), color: colors.accent, width: 2 },
    { name: 'signal y_t = f₂', points: s.y.map((v, t): [number, number] => [t, v === 2 ? 1.06 : NaN]), color: colors.cyan, kind: 'scatter', r: 1.8 },
    { name: 'signal y_t = f₁', points: s.y.map((v, t): [number, number] => [t, v === 1 ? -0.06 : NaN]), color: colors.yellow, kind: 'scatter', r: 1.8 },
  ]
})

const hmMapSeries = computed((): PlotSeries[] => {
  const p11 = hmP11.value, p22 = hmP22.value, q = hmQ.value
  const grid = Array.from({ length: 101 }, (_, i) => i / 100)
  const s = hmSim.value
  const pairs: [number, number][] = []
  for (let t = 1; t < HM_T; t++) pairs.push([s.mu[t - 1], s.mu[t]])
  return [
    { name: 'after y = f₂', points: grid.map((m): [number, number] => [m, hmUpdate2(hmPredict2(m, p11, p22), 2, q)]), color: colors.cyan, width: 2 },
    { name: 'after y = f₁', points: grid.map((m): [number, number] => [m, hmUpdate2(hmPredict2(m, p11, p22), 1, q)]), color: colors.yellow, width: 2 },
    { name: 'prediction P′μ only', points: grid.map((m): [number, number] => [m, hmPredict2(m, p11, p22)]), color: colors.muted, dashed: true, width: 1.2 },
    { name: 'simulated (μ_{t−1}, μ_t)', points: pairs, color: colors.accent, kind: 'scatter', r: 2.4, opacity: 0.7 },
  ]
})
const hmMapMarkers = computed((): PlotMarker[] => [{ x: hmSim.value.pi2, y: hmSim.value.pi2, label: 'π₂', color: colors.muted, r: 4 }])

const clean0 = (v: number) => (Math.abs(v) < 5e-9 ? 0 : v)

// ── Worked example 1: projection on two regressors (§B.1), all variables standardized, zero means
const lpR1 = ref(0.5)
const lpR2 = ref(0.4)
const lpR12 = ref(0.6)
const lpSteps = computed((): ExampleStep[] => {
  const r1 = lpR1.value, r2 = lpR2.value, r12 = lpR12.value
  const det3 = 1 - r1 * r1 - r2 * r2 - r12 * r12 + 2 * r1 * r2 * r12
  const steps: ExampleStep[] = [
    { title: 'Second moments', text: '$Y$, $X_1$, $X_2$ have mean zero and unit variance. The projection needs only their covariances:', latex: `E[XX^{\\prime}] = \\begin{bmatrix} 1 & ${fmt(r12, 2)} \\\\ ${fmt(r12, 2)} & 1 \\end{bmatrix}, \\qquad E[XY] = \\begin{bmatrix} ${fmt(r1, 2)} \\\\ ${fmt(r2, 2)} \\end{bmatrix}` },
  ]
  if (det3 <= 1e-9) {
    steps.push({ title: 'Not a covariance matrix', text: `These three correlations are not jointly possible: the determinant of the $3\\times 3$ correlation matrix is $${fmt(det3, 4)} \\le 0$. Move the sliders closer to each other.` })
    return steps
  }
  const d = 1 - r12 * r12
  const b1 = (r1 - r12 * r2) / d, b2 = (r2 - r12 * r1) / d
  const r2fit = b1 * r1 + b2 * r2
  steps.push(
    { title: 'Normal equations', text: 'Orthogonality $E[(Y - b^{\\prime}X)X^{\\prime}] = 0$ gives $E[XX^{\\prime}]\\,b = E[XY]$, so', latex: `b = E[XX^{\\prime}]^{-1}E[XY] = \\frac{1}{1 - ${fmt(r12, 2)}^2}\\begin{bmatrix} ${fmt(r1, 2)} - ${fmt(r12, 2)}\\times ${fmt(r2, 2)} \\\\ ${fmt(r2, 2)} - ${fmt(r12, 2)}\\times ${fmt(r1, 2)} \\end{bmatrix}`, result: `b_1 = ${fmt(b1, 4)},\\quad b_2 = ${fmt(b2, 4)}` },
    { title: 'Check orthogonality', text: 'The residual $\\varepsilon = Y - b_1X_1 - b_2X_2$ is uncorrelated with each regressor:', latex: `E[\\varepsilon X_1] = ${fmt(r1, 2)} - ${fmt(b1, 4)} - ${fmt(b2, 4)}\\times ${fmt(r12, 2)} = ${fmt(clean0(r1 - b1 - b2 * r12), 4)}, \\qquad E[\\varepsilon X_2] = ${fmt(r2, 2)} - ${fmt(b1, 4)}\\times ${fmt(r12, 2)} - ${fmt(b2, 4)} = ${fmt(clean0(r2 - b1 * r12 - b2), 4)}` },
    { title: 'Mean squared error', latex: `E[\\varepsilon^2] = E[Y^2] - b^{\\prime}E[XY] = 1 - (${fmt(b1, 4)}\\times ${fmt(r1, 2)} + ${fmt(b2, 4)}\\times ${fmt(r2, 2)}) = ${fmt(1 - r2fit, 4)}` },
    { title: 'Compare with one regressor', text: `Projecting $Y$ on $X_1$ alone gives coefficient $${fmt(r1, 2)}$ and MSE $${fmt(1 - r1 * r1, 4)}$. Adding $X_2$ changes the coefficient on $X_1$ to $${fmt(b1, 4)}$ because $X_1$ no longer stands in for the part of $X_2$ it is correlated with.` },
  )
  return steps
})

// ── Worked example 2: one step of the discrete filter (§B.3), using the sliders of Section 3
const flPrior = ref(0.5)
const flSignal = ref(2)
const flSteps = computed((): ExampleStep[] => {
  const p11 = hmP11.value, p22 = hmP22.value, q = hmQ.value, m2 = flPrior.value
  const j = (flSignal.value >= 1.5 ? 2 : 1) as 1 | 2
  const m1 = 1 - m2
  const pred1 = p11 * m1 + (1 - p22) * m2, pred2 = (1 - p11) * m1 + p22 * m2
  const l1 = j === 1 ? q : 1 - q, l2 = j === 2 ? q : 1 - q
  const h1 = l1 * pred1, h2 = l2 * pred2
  return [
    { title: 'Ingredients', text: `Prior $\\mu(t) = (${fmt(m1, 2)}, ${fmt(m2, 2)})^{\\prime}$, signal $y_{t+1} = f_${j}$, and`, latex: `P = \\begin{bmatrix} ${fmt(p11, 2)} & ${fmt(1 - p11, 2)} \\\\ ${fmt(1 - p22, 2)} & ${fmt(p22, 2)} \\end{bmatrix}, \\qquad Q = \\begin{bmatrix} ${fmt(q, 2)} & ${fmt(1 - q, 2)} \\\\ ${fmt(1 - q, 2)} & ${fmt(q, 2)} \\end{bmatrix}` },
    { title: 'Predict', text: 'Before seeing the signal, the state distribution moves with $P^{\\prime}$:', latex: `P^{\\prime}\\mu(t) = \\begin{bmatrix} ${fmt(p11, 2)}\\times ${fmt(m1, 2)} + ${fmt(1 - p22, 2)}\\times ${fmt(m2, 2)} \\\\ ${fmt(1 - p11, 2)}\\times ${fmt(m1, 2)} + ${fmt(p22, 2)}\\times ${fmt(m2, 2)} \\end{bmatrix} = \\begin{bmatrix} ${fmt(pred1, 4)} \\\\ ${fmt(pred2, 4)} \\end{bmatrix}` },
    { title: 'Weight by the likelihood', text: `Multiply by column $j = ${j}$ of $Q$, the probability of the observed signal in each state:`, latex: `\\hat\\mu(t+1) = \\operatorname{diag}(Q_${j})P^{\\prime}\\mu(t) = \\begin{bmatrix} ${fmt(l1, 2)}\\times ${fmt(pred1, 4)} \\\\ ${fmt(l2, 2)}\\times ${fmt(pred2, 4)} \\end{bmatrix} = \\begin{bmatrix} ${fmt(h1, 4)} \\\\ ${fmt(h2, 4)} \\end{bmatrix}` },
    { title: 'Normalize', text: `The sum $${fmt(h1 + h2, 4)}$ is the predictive probability of observing $f_${j}$.`, latex: `\\mu(t+1) = \\frac{\\hat\\mu(t+1)}{\\langle \\hat\\mu(t+1), \\mathbf{1}\\rangle} = \\begin{bmatrix} ${fmt(h1 / (h1 + h2), 4)} \\\\ ${fmt(h2 / (h1 + h2), 4)} \\end{bmatrix}`, result: `\\Pr(x_{t+1} = e_2 \\mid y^{t+1}) = ${fmt(h2 / (h1 + h2), 4)}` },
  ]
})
</script>

<template>
  <div class="chapter-page">
    <header class="ch-header">
      <div class="ch-num mono">Appendix B</div>
      <h1 class="ch-title">Linear Projections and Hidden Markov Models</h1>
      <p class="ch-subtitle">Linear projections in L2, hidden Markov models, forward algorithm</p>
    </header>

    <ChapterIntro
      overview="Appendix B covers the linear algebra of projection — the mathematical foundation for least-squares estimation, Kalman filtering, and linear-quadratic control. The key insight is that OLS is a geometric operation: projecting the dependent variable onto the column space of the regressors. This unifies seemingly disparate tools used across the book."
      :keyIdeas="[
        'The orthogonal projection of y onto a subspace V is the unique point ŷ ∈ V that minimizes ||y - ŷ||. In OLS, ŷ = X(X\'X)^{-1}X\'y is the projection of y onto the column space of X. The residual y - ŷ is orthogonal to every column of X.',
        'The Frisch-Waugh theorem: in a regression y = X₁β₁ + X₂β₂ + ε, the OLS estimate of β₂ equals the regression of M₁y on M₁X₂ where M₁ = I - X₁(X₁\'X₁)^{-1}X₁\' is the residual maker. Partialling out is equivalent to including controls.',
        'Least-squares projections and conditional expectations: if (y, x) are jointly normal, E[y|x] = μy + Σ_{yx}Σ_{xx}^{-1}(x - μx) — a linear projection. The Kalman filter is a recursive application of this formula as new observations arrive.',
        'The Gram-Schmidt process constructs an orthonormal basis from any set of linearly independent vectors. It underlies QR factorization — the numerically stable way to compute OLS — and the recursive structure of the Kalman filter.',
      ]"
    />

    <!-- Key Equations section -->
    <section class="section">
      <h2 class="cs-title" style="text-align:left; margin-bottom: 8px;">Key Equations</h2>
      <p class="cs-desc" style="text-align:left; margin-bottom: 12px;">
        Linear projection theory and the recursive Bayesian filter used throughout the
        textbook for Kalman filtering, rational expectations, and hidden-state inference.
      </p>

      <div class="eq-grid">
        <EquationCard
          label="Orthogonality principle (projection theorem)"
          :latex="eqOrthog"
          tag="Proj. thm."
          color="cyan"
          description="The projection Ŷ = P_X Y minimises mean-squared error; residuals are orthogonal to all predictors. Foundation of the Kalman filter and rational expectations."
          purpose="The fundamental theorem of least squares: the OLS residual is orthogonal to the space of regressors."
          intuition="Geometrically, OLS finds the closest point in the column space of X to y. 'Closest' means the residual e = y - Xβ̂ is perpendicular to every column of X. This orthogonality is equivalent to X'e = 0 — the normal equations. All least-squares results follow from this single geometric fact."
          notation="ŷ = Xβ̂ — OLS fitted values (projection); e = y - ŷ — residual vector; X — regressor matrix; span(X) — column space of X"
        />
        <EquationCard
          label="OLS / projection formula"
          :latex="eqOLS"
          tag="OLS"
          color="yellow"
          description="Best linear predictor: β̂ = (X'X)^{-1}X'Y. The hat matrix P_X = X(X'X)^{-1}X' projects Y onto the column space of X."
          purpose="Gives the explicit formula for the OLS estimator as a matrix expression."
          intuition="β̂ = (X'X)^{-1}X'y is the solution to the normal equations X'Xβ = X'y. The hat matrix P_X = X(X'X)^{-1}X' is the projection matrix onto span(X) — it is symmetric and idempotent (P²=P). The residual maker M_X = I - P_X is also idempotent and projects onto the orthogonal complement."
          notation="β̂ — OLS estimator; X — regressor matrix; y — dependent variable; P_X = X(X'X)^{-1}X' — projection matrix; M_X = I - P_X — residual maker"
        />
        <EquationCard
          label="Hidden Markov state-space (B.2)"
          :latex="eqHMM"
          tag="B.2 HMM"
          color="green"
          description="Linear state-space form of a hidden Markov chain: transition noise v_{t+1} and observation noise u_t. Used in Ch. 2 (Kalman) and Ch. 14 (asset pricing with hidden states)."
          purpose="Defines a linear state-space model where the state is unobserved but observations depend linearly on it — the setting for the Kalman filter."
          intuition="Economic applications: the true GDP growth rate (hidden state) generates noisy measurements. The Kalman filter optimally estimates the hidden state from noisy observations using exactly the OLS projection formula applied recursively — Bayesian updating in the Gaussian case."
          notation="x_t — hidden state vector; A — state transition matrix; y_t — observed measurement vector; G — measurement matrix; w_t — state noise; v_t — measurement noise"
        />
        <EquationCard
          label="Conditional state distribution"
          :latex="eqBayesFilter"
          tag="Filter"
          description="The hidden-state posterior μ_t(i) = Pr{x_t=i | history} is the quantity the nonlinear filter tracks recursively."
          purpose="The Kalman filter's prediction: the distribution of the hidden state conditional on all past observations."
          intuition="Before seeing y_t, the best estimate of x_t is its conditional mean μ_{t|t-1} with covariance Σ_{t|t-1}. After observing y_t, we update using Bayes' rule — which for Gaussians is just a linear projection. The Kalman gain K_t determines how much to update the estimate."
          notation="μ_{t|t-1} — predicted state mean; Σ_{t|t-1} — predicted state covariance; y_t — observation; G — measurement matrix; R — measurement noise covariance"
        />
        <EquationCard
          label="Recursive Bayesian update"
          :latex="eqRecursive"
          tag="B.3 update"
          color="magenta"
          description="Forward algorithm: predict (multiply by P') then update (weight by emission Q_j) then normalise. Exact analogue of the Kalman filter for discrete hidden states."
          purpose="The Kalman filter update step: revises the state estimate after observing new data."
          intuition="The innovation y_t - Gμ_{t|t-1} is the 'surprise' in the new observation. The Kalman gain K_t = Σ_{t|t-1}G'(GΣG'+R)^{-1} determines how much this surprise shifts the state estimate. Higher measurement noise (R) → lower K → less updating. This is Bayesian inference made recursive."
          notation="K_t — Kalman gain matrix; Σ — state covariance; G — measurement matrix; R — measurement noise covariance; y_t - G\mu_{t|t-1} — innovation (forecast error of the observation)"
        />
      </div>
    </section>

    <!-- ═══ VIZ 1: Projection Geometry ═══ -->
    <section class="section">
      <div class="section-badge">Interactive</div>
      <h2 class="section-title">Projection Geometry in R²</h2>
      <p class="section-desc">
        Drag the sliders to change the direction of Y and the subspace X. The projection
        <span v-html="projLabel" /> is the closest point on X to Y, and the residual
        <span v-html="residLabel" /> is always orthogonal to X.
      </p>

      <div class="params-grid">
        <SliderControl v-model="yAngle" :min="0" :max="360" :step="1" label="\theta_Y" :latex="true" :decimals="0" unit="°" />
        <SliderControl v-model="xAngle" :min="0" :max="360" :step="1" label="\theta_X" :latex="true" :decimals="0" unit="°" />
      </div>

      <div class="charts-row">
        <div class="chart-panel">
          <div class="chart-label">Projection diagram</div>
          <svg ref="projSvg" :viewBox="`0 0 ${W1} ${H1}`" class="viz-svg">
            <!-- Grid / axes -->
            <line :x1="cx" :y1="10" :x2="cx" :y2="H1-10" class="axis-line" />
            <line :x1="10" :y1="cy" :x2="W1-10" :y2="cy" class="axis-line" />

            <!-- Subspace X (extended line) -->
            <line
              :x1="xLineStart.x" :y1="xLineStart.y"
              :x2="xLineEnd.x" :y2="xLineEnd.y"
              :stroke="colors.dim" stroke-width="1.5" stroke-dasharray="6,4" opacity="0.6"
            />
            <text :x="xLineEnd.x + 4" :y="xLineEnd.y - 4" fill="var(--dim)" font-size="12" class="mono">X subspace</text>

            <!-- Projection vector Ŷ (cyan) -->
            <line
              :x1="cx" :y1="cy"
              :x2="cx + projVec.x" :y2="cy + projVec.y"
              :stroke="colors.cyan" stroke-width="2.5"
            />
            <polygon
              :points="arrowHead(cx, cy, cx + projVec.x, cy + projVec.y)"
              :fill="colors.cyan"
            />
            <text
              :x="cx + projVec.x * 0.5 - 14" :y="cy + projVec.y * 0.5 - 10"
              :fill="colors.cyan" font-size="13" font-weight="600" class="mono"
            >Ŷ</text>

            <!-- Residual e (magenta), from proj tip to Y tip -->
            <line
              :x1="cx + projVec.x" :y1="cy + projVec.y"
              :x2="cx + yVec.x" :y2="cy + yVec.y"
              :stroke="colors.magenta" stroke-width="2" stroke-dasharray="5,3"
            />
            <polygon
              :points="arrowHead(cx + projVec.x, cy + projVec.y, cx + yVec.x, cy + yVec.y)"
              :fill="colors.magenta"
            />
            <text
              :x="cx + (projVec.x + yVec.x) / 2 + 6" :y="cy + (projVec.y + yVec.y) / 2 - 4"
              :fill="colors.magenta" font-size="13" font-weight="600" class="mono"
            >e</text>

            <!-- Right angle marker -->
            <polyline
              :points="rightAnglePoints"
              fill="none" :stroke="colors.magenta" stroke-width="1.5" opacity="0.8"
            />

            <!-- Vector Y (accent) -->
            <line
              :x1="cx" :y1="cy"
              :x2="cx + yVec.x" :y2="cy + yVec.y"
              :stroke="colors.accent" stroke-width="2.5"
            />
            <polygon
              :points="arrowHead(cx, cy, cx + yVec.x, cy + yVec.y)"
              :fill="colors.accent"
            />
            <text
              :x="cx + yVec.x + 8" :y="cy + yVec.y - 2"
              :fill="colors.accent" font-size="14" font-weight="700" class="mono"
            >Y</text>

            <!-- Origin dot -->
            <circle :cx="cx" :cy="cy" r="3" fill="var(--text)" />

            <!-- Norm display -->
            <rect :x="W1 - 130" :y="10" width="120" height="36" rx="6" fill="var(--card)" stroke="var(--border)" />
            <text :x="W1 - 120" :y="30" fill="var(--muted)" font-size="11" class="mono">‖e‖² =</text>
            <text :x="W1 - 62" :y="30" :fill="colors.magenta" font-size="13" font-weight="600" class="mono">{{ residualNormSq }}</text>
          </svg>
        </div>
      </div>
    </section>

    <!-- ═══ VIZ 2: Hidden Markov Filter ═══ -->
    <section class="section">
      <div class="section-badge">Interactive</div>
      <h2 class="section-title">Hidden Markov Filter (Forward Algorithm)</h2>
      <p class="section-desc">
        Step through Bayesian filtering on a 3-state HMM. At each step the filter
        predicts (multiply by P') then updates (weight by emission likelihood) then normalises.
      </p>

      <div class="params-grid">
        <div class="preset-selector">
          <span class="preset-label">Transition preset:</span>
          <button
            v-for="(p, i) in presets" :key="i"
            class="preset-btn" :class="{ active: presetIdx === i }"
            @click="presetIdx = i"
          >{{ p.label }}</button>
        </div>
      </div>

      <!-- Observation sequence strip -->
      <div class="obs-strip" v-if="currentStep > 0">
        <div class="obs-strip-label mono">Observations (t = {{ obsDisplaySlice.start }}..{{ obsDisplaySlice.start + obsDisplaySlice.obs.length - 1 }}):</div>
        <div class="obs-cells">
          <div
            v-for="(obs, idx) in obsDisplaySlice.obs" :key="idx"
            class="obs-cell"
            :style="{ borderBottom: `3px solid ${stateColors[obsDisplaySlice.states[idx]]}` }"
          >
            <span class="obs-val mono">{{ obs.toFixed(1) }}</span>
            <span class="obs-state mono" :style="{ color: stateColors[obsDisplaySlice.states[idx]] }">{{ stateNames[obsDisplaySlice.states[idx]] }}</span>
          </div>
        </div>
      </div>

      <StepAnimator
        :state="hmmState"
        :iter="hmmIter"
        :max-iter="seqLen"
        convergence-label="step"
        @play="hmmPlay"
        @pause="hmmPause"
        @step="doStep"
        @reset="doReset"
      />

      <div class="charts-row">
        <div class="chart-panel">
          <div class="chart-label">Posterior belief μ_t(i) — step {{ currentStep }} / {{ seqLen }}</div>
          <svg ref="hmmSvg" :viewBox="`0 0 ${W2} ${H2}`" class="viz-svg">
            <g :transform="`translate(${m2.l},${m2.t})`">
              <!-- Y axis -->
              <line x1="0" :y1="0" x2="0" :y2="iH2" stroke="var(--border)" />
              <text
                v-for="tick in [0, 0.25, 0.5, 0.75, 1.0]" :key="tick"
                :x="-8" :y="barY(tick) + 4"
                text-anchor="end" fill="var(--dim)" font-size="10" class="mono"
              >{{ tick }}</text>

              <!-- X axis -->
              <line :x1="0" :y1="iH2" :x2="iW2" :y2="iH2" stroke="var(--border)" />

              <!-- Bars -->
              <g v-for="s in [0, 1, 2]" :key="s">
                <!-- True state indicator -->
                <rect
                  v-if="currentStep > 0 && sequence.trueStates[currentStep - 1] === s"
                  :x="(barX(s) ?? 0) - 2"
                  :y="-4"
                  :width="(barX.bandwidth?.() ?? 60) + 4"
                  :height="iH2 + 4"
                  fill="none"
                  :stroke="stateColors[s]"
                  stroke-width="2"
                  stroke-dasharray="4,2"
                  rx="3"
                  opacity="0.5"
                />
                <!-- Belief bar -->
                <rect
                  :x="barX(s) ?? 0"
                  :y="barY(currentBelief[s])"
                  :width="barX.bandwidth?.()"
                  :height="iH2 - barY(currentBelief[s])"
                  :fill="stateColors[s]"
                  opacity="0.85"
                  rx="2"
                />
                <!-- Label -->
                <text
                  :x="(barX(s) ?? 0) + (barX.bandwidth?.() ?? 60) / 2"
                  :y="iH2 + 18"
                  text-anchor="middle" :fill="stateColors[s]" font-size="12" font-weight="600" class="mono"
                >{{ stateNames[s] }}</text>
                <!-- Value -->
                <text
                  :x="(barX(s) ?? 0) + (barX.bandwidth?.() ?? 60) / 2"
                  :y="barY(currentBelief[s]) - 6"
                  text-anchor="middle" :fill="stateColors[s]" font-size="11" class="mono"
                >{{ currentBelief[s].toFixed(3) }}</text>
              </g>

              <!-- True state label -->
              <text
                v-if="currentStep > 0"
                :x="iW2 / 2" :y="-2"
                text-anchor="middle" fill="var(--muted)" font-size="11"
              >
                True state: <tspan :fill="stateColors[sequence.trueStates[currentStep - 1]]" font-weight="600">{{ stateNames[sequence.trueStates[currentStep - 1]] }}</tspan>
                — obs: <tspan fill="var(--text)" class="mono">{{ sequence.observations[currentStep - 1].toFixed(2) }}</tspan>
              </text>
            </g>
          </svg>
        </div>

        <!-- Predict vs Update breakdown -->
        <div class="chart-panel chart-panel-sm" v-if="predictBelief">
          <div class="chart-label">Predict vs Update</div>
          <div class="predict-update-table">
            <div class="pu-header">
              <span></span>
              <span class="mono" style="color:var(--yellow)">Predict</span>
              <span class="mono" style="color:var(--cyan)">Posterior</span>
            </div>
            <div v-for="s in [0, 1, 2]" :key="s" class="pu-row">
              <span class="mono" :style="{ color: stateColors[s] }">{{ stateNames[s] }}</span>
              <span class="mono" style="color:var(--yellow)">{{ predictBelief[s].toFixed(4) }}</span>
              <span class="mono" :style="{ color: stateColors[s] }">{{ currentBelief[s].toFixed(4) }}</span>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- ═══ SECTION 3: Discrete-signal hidden Markov chain (§B.2–B.3) ═══ -->
    <section class="section">
      <div class="section-badge new-badge">New</div>
      <h2 class="section-title">Filtering a Two-State Markov Chain from Discrete Signals</h2>
      <p class="section-desc">
        This is the setting of §B.2–B.3 exactly: the hidden state x<sub>t</sub> ∈ {e<sub>1</sub>, e<sub>2</sub>} follows a Markov chain
        with transition matrix P, and each period the agent sees a signal y<sub>t</sub> ∈ {f<sub>1</sub>, f<sub>2</sub>} that matches the
        state with probability q, so Q = [[q, 1 − q], [1 − q, q]]. The left panel simulates {{ HM_T }} periods and runs the
        filter. The right panel plots the filter as a map from yesterday’s belief μ<sub>t−1</sub>(2) to today’s: there is one curve for each
        signal, and every simulated pair lies on one of them. When signals are uninformative (q = 0.5) both curves collapse onto the prediction
        line P′μ, and beliefs converge to the stationary probability π<sub>2</sub>.
      </p>
      <div class="eq-grid">
        <EquationCard :latex="'x_{t+1} = P^{\\prime} x_t + v_{t+1}, \\qquad E[v_{t+1} \\mid x_t] = 0'" label="Markov chain as a linear system" tag="B.2" color="cyan"
          purpose="Writes a finite-state Markov chain as a first-order vector autoregression whose disturbance is a martingale difference."
          intuition="With states coded as unit vectors e_i, E[x_{t+1} | x_t] = P′x_t, the column of next-period probabilities. The forecast error v_{t+1} is not normal and its conditional covariance diag(P′x_t) − P′diag(x_t)P depends on the state, but it has mean zero, so linear-projection tools still apply."
          notation="x_t — state vector, equal to e_i in state i; P — transition matrix, P_{ij} = Prob(x_{t+1} = e_j | x_t = e_i); v_{t+1} — martingale difference" />
        <EquationCard :latex="'\\hat{\\mu}(t+1) = \\operatorname{diag}(Q_j)\\,P^{\\prime}\\mu(t), \\qquad \\mu(t+1) = \\frac{\\hat{\\mu}(t+1)}{\\langle\\hat{\\mu}(t+1), \\mathbf{1}\\rangle}'" label="Nonlinear filter" tag="B.3" color="green"
          purpose="Updates the probability distribution over hidden states after observing the signal y_{t+1} = f_j."
          intuition="P′μ(t) is the prediction: where the chain is likely to be before looking at the signal. Multiplying elementwise by column j of Q weights each state by how likely it was to produce f_j; dividing by the sum is Bayes’ rule. The filter is nonlinear in μ because of the normalization, which is why the update curves on the right bend."
          notation="\mu(t) — vector of state probabilities given y_1, …, y_t; Q_j — column j of Q, Q_{ij} = Prob(y = f_j | x = e_i); \mathbf{1} — vector of ones" />
      </div>
      <div class="params-grid">
        <SliderControl v-model="hmP11" :min="0.5" :max="0.99" :step="0.01" label="P_{11}" :decimals="2" />
        <SliderControl v-model="hmP22" :min="0.5" :max="0.99" :step="0.01" label="P_{22}" :decimals="2" />
        <SliderControl v-model="hmQ" :min="0.5" :max="0.95" :step="0.01" label="q \text{ (signal accuracy)}" :decimals="2" />
      </div>
      <div class="stat-row">
        <div class="stat-chip"><span class="chip-label">stationary π₂</span><span class="chip-val" :style="{ color: colors.muted }">{{ fmt(hmSim.pi2, 3) }}</span></div>
        <div class="stat-chip"><span class="chip-label">signal matches state</span><span class="chip-val" :style="{ color: colors.cyan }">{{ fmt(hmSim.sigRate * 100, 1) }}%</span></div>
        <div class="stat-chip"><span class="chip-label">filter (μ &gt; ½) matches state</span><span class="chip-val" :style="{ color: colors.accent }">{{ fmt(hmSim.hitRate * 100, 1) }}%</span></div>
        <div class="stat-chip"><span class="chip-label">mean prob. on true state</span><span class="chip-val" :style="{ color: colors.green }">{{ fmt(hmSim.avgTrue, 3) }}</span></div>
      </div>
      <div class="two-charts">
        <PlotXY :series="hmPathSeries" :y-domain="[-0.1, 1.12]" x-label="period t" y-label="probability of state e₂"
          title="Hidden state, signals and filtered belief" legend="none" :x-decimals="0" />
        <PlotXY :series="hmMapSeries" :markers="hmMapMarkers" diagonal :x-domain="[0, 1]" :y-domain="[0, 1]"
          x-label="μ_{t−1}(2)" y-label="μ_t(2)" title="The filter as a belief map" legend="top-left" />
      </div>
      <p class="section-desc">
        Left panel: grey step = true state (1 when x<sub>t</sub> = e<sub>2</sub>), orange = filtered probability μ<sub>t</sub>(2),
        cyan dots at the top = signals f<sub>2</sub>, yellow dots at the bottom = signals f<sub>1</sub>.
      </p>
    </section>

    <!-- ═══ Worked examples ═══ -->
    <section class="section">
      <h2 class="section-title">Worked Examples</h2>
      <WorkedExample title="Projecting on two correlated regressors" reference="§B.1"
        problem="Let $Y$, $X_1$, $X_2$ have mean zero and unit variance, with $\operatorname{corr}(Y, X_1) = \rho_1$, $\operatorname{corr}(Y, X_2) = \rho_2$ and $\operatorname{corr}(X_1, X_2) = r$. Compute the linear projection $\widehat{E}[Y \mid X_1, X_2] = b_1X_1 + b_2X_2$, verify the orthogonality condition, and find the mean squared error."
        :steps="lpSteps"
        conclusion="The projection is pinned down by second moments only, through the normal equations. The residual is orthogonal to both regressors by construction. It need not be independent of them, and the projection coincides with the conditional expectation only in special cases such as joint normality.">
        <SliderControl v-model="lpR1" :min="-0.9" :max="0.9" :step="0.05" label="\rho_1" :decimals="2" />
        <SliderControl v-model="lpR2" :min="-0.9" :max="0.9" :step="0.05" label="\rho_2" :decimals="2" />
        <SliderControl v-model="lpR12" :min="-0.9" :max="0.9" :step="0.05" label="r" :decimals="2" />
      </WorkedExample>
      <WorkedExample title="One step of the hidden Markov filter" reference="§B.3"
        problem="Use $P$ and $Q$ from the sliders of the section above. Given the current belief $\mu(t)$ and the signal observed at $t+1$, compute $\mu(t+1)$ with the recursion of §B.3."
        :steps="flSteps"
        conclusion="Persistence in $P$ pulls the prediction toward the current state; the signal then tilts the belief toward the state that makes it more likely. With $q = 0.5$ the likelihood column is $(0.5, 0.5)^{\prime}$ and the update leaves the prediction unchanged.">
        <SliderControl v-model="flPrior" :min="0" :max="1" :step="0.01" label="\mu_t(2)" :decimals="2" />
        <SliderControl v-model="flSignal" :min="1" :max="2" :step="1" label="j \text{ (signal } f_j)" :decimals="0" />
      </WorkedExample>
    </section>

    <!-- ═══ Exercises ═══ -->
    <section class="section">
      <h2 class="section-title">Exercises</h2>
      <ExerciseCard number="B.A" title="Projection error variance" difficulty="easy" reference="§B.1"
        prompt="$X$ and $Y$ have mean zero, $\operatorname{Var}(X) = 4$, $\operatorname{Cov}(X, Y) = 2$ and $\operatorname{Var}(Y) = 3$. Compute the variance of the projection error $Y - \widehat{E}[Y \mid X]$."
        :answer="3 - 0.5 * 2" answer-label="$E[\varepsilon^2] =$"
        :hints="['The projection coefficient is $b = \\operatorname{Cov}(X,Y)/\\operatorname{Var}(X)$.', 'Use $E[\\varepsilon^2] = \\operatorname{Var}(Y) - b\\,\\operatorname{Cov}(X,Y)$.']"
        :solution="['$b = 2/4 = 0.5$.', 'Because $\\varepsilon$ is orthogonal to $X$, $\\operatorname{Var}(Y) = b^2\\operatorname{Var}(X) + E[\\varepsilon^2]$, so $E[\\varepsilon^2] = 3 - 0.25 \\times 4 = 2$.']" />
      <ExerciseCard number="B.B" title="Stationary distribution of a two-state chain" difficulty="easy" reference="§B.2"
        prompt="A two-state chain has $P_{11} = 0.9$ and $P_{22} = 0.8$. What is the stationary probability $\pi_2$ of state 2?"
        :answer="0.1 / 0.3" answer-label="$\pi_2 =$"
        :hints="['Solve $\\pi^{\\prime} = \\pi^{\\prime}P$: the flow out of state 1 equals the flow into it.']"
        :solution="['Balance: $\\pi_1(1 - P_{11}) = \\pi_2(1 - P_{22})$, i.e. $0.1\\,\\pi_1 = 0.2\\,\\pi_2$.', 'With $\\pi_1 + \\pi_2 = 1$: $\\pi_2 = 0.1/(0.1 + 0.2) = 1/3$.']" />
      <ExerciseCard number="B.C" title="A filter update" difficulty="medium" reference="§B.3"
        prompt="$P = \begin{bmatrix} 0.9 & 0.1 \\ 0.2 & 0.8 \end{bmatrix}$, $Q = \begin{bmatrix} 0.8 & 0.2 \\ 0.3 & 0.7 \end{bmatrix}$, $\mu(t) = (0.5, 0.5)^{\prime}$, and the agent observes $y_{t+1} = f_2$. Compute $\mu_{t+1}(2)$, the posterior probability of state 2."
        :answer="0.315 / 0.425" answer-label="$\mu_{t+1}(2) =$"
        :hints="['Predict first: $P^{\\prime}\\mu(t) = (0.55, 0.45)^{\\prime}$.', 'Multiply by the second column of $Q$, $(0.2, 0.7)^{\\prime}$, then normalize.']"
        :solution="['$P^{\\prime}\\mu(t) = (0.9 \\times 0.5 + 0.2 \\times 0.5,\\; 0.1 \\times 0.5 + 0.8 \\times 0.5)^{\\prime} = (0.55, 0.45)^{\\prime}$.', '$\\hat\\mu(t+1) = (0.2 \\times 0.55,\\; 0.7 \\times 0.45)^{\\prime} = (0.11, 0.315)^{\\prime}$, which sums to $0.425$.', '$\\mu_{t+1}(2) = 0.315/0.425 \\approx 0.7412$.']" />
      <ExerciseCard number="B.D" title="Omitted-variable effect in a projection" difficulty="medium" reference="§B.1"
        prompt="Standardized variables with $\operatorname{corr}(Y, X_1) = 0.5$, $\operatorname{corr}(Y, X_2) = 0.4$ and $\operatorname{corr}(X_1, X_2) = 0.6$. Compute the coefficient $b_1$ on $X_1$ in $\widehat{E}[Y \mid X_1, X_2]$."
        :answer="(0.5 - 0.6 * 0.4) / (1 - 0.36)" answer-label="$b_1 =$"
        :hints="['Solve the normal equations $\\begin{bmatrix} 1 & r \\\\ r & 1 \\end{bmatrix} b = (\\rho_1, \\rho_2)^{\\prime}$.']"
        :solution="['$b_1 = (\\rho_1 - r\\rho_2)/(1 - r^2) = (0.5 - 0.24)/0.64 = 0.40625$.', 'The coefficient in the projection on $X_1$ alone would be $0.5$; part of that is $X_1$ standing in for the correlated $X_2$ ($b_2 = (0.4 - 0.3)/0.64 = 0.15625$).']" />
      <ExerciseCard number="B.E" title="Conditional covariance of the Markov shock" difficulty="hard" reference="§B.3"
        prompt="A three-state chain has second row of $P$ equal to $(0.2, 0.5, 0.3)$. Using $E[v_{t+1}v_{t+1}^{\prime} \mid x_t] = \operatorname{diag}(P^{\prime}x_t) - P^{\prime}\operatorname{diag}(x_t)\,P$, compute the $(2,3)$ element of this matrix when $x_t = e_2$."
        :answer="-0.15" answer-label="$(2,3)$ element $=$"
        :hints="['With $x_t = e_2$, $P^{\\prime}x_t$ is the second row of $P$ written as a column, and $P^{\\prime}\\operatorname{diag}(e_2)P = (P^{\\prime}e_2)(P^{\\prime}e_2)^{\\prime}$.', 'Off-diagonal elements of $\\operatorname{diag}(\\cdot)$ are zero.']"
        :solution="['$P^{\\prime}e_2 = (0.2, 0.5, 0.3)^{\\prime} = p$, so the matrix is $\\operatorname{diag}(p) - pp^{\\prime}$, the covariance matrix of a single multinomial draw.', 'The $(2,3)$ element is $0 - 0.5 \\times 0.3 = -0.15$. The diagonal elements are $p_i(1 - p_i)$, e.g. $0.25$ for state 2.']" />
      <ExerciseCard number="B.F" title="What orthogonality buys" difficulty="medium" reference="§B.1"
        prompt="Let $\varepsilon = Y - \widehat{E}[Y \mid X]$ be the error of the linear least-squares projection of $Y$ on $X$ (including a constant). Which statement is always true?"
        :choices="['$\\varepsilon$ is independent of $X$.', '$E[\\varepsilon X] = 0$ and $E[\\varepsilon] = 0$, but $\\varepsilon$ can still be predictable from nonlinear functions of $X$.', '$\\widehat{E}[Y \\mid X] = E[Y \\mid X]$ for any joint distribution.', 'The projection error has the same variance as $Y$.']"
        :correct-choice="1"
        :solution="['The normal equations impose only $E[\\varepsilon X^{\\prime}] = 0$; with a constant among the regressors this includes $E[\\varepsilon] = 0$.', 'Nothing rules out $E[\\varepsilon \\mid X] \\ne 0$: if $Y = X^2$ with $X$ symmetric around zero, the projection on $(1, X)$ is the constant $E[X^2]$ and the error $X^2 - E[X^2]$ is a deterministic function of $X$. Linear projection equals conditional expectation when, for example, $(Y, X)$ are jointly normal.']" />
    </section>

    <EquationDrawer :chapter="33" />
  </div>
</template>


<style scoped>
.ch-header { border-bottom: 1px solid var(--border); padding-bottom: 20px; }
.ch-num { font-size: 11px; color: var(--accent); font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; margin-bottom: 4px; }
.ch-title { font-size: 26px; font-weight: 700; color: var(--text); margin-bottom: 6px; }
.ch-subtitle { font-size: 14px; color: var(--muted); }
.section { display: flex; flex-direction: column; gap: 16px; }
.cs-title { font-size: 18px; font-weight: 600; color: var(--text); }
.cs-desc { font-size: 13px; color: var(--muted); }
code { font-family: var(--font-mono); color: var(--accent); }
.eq-grid { display: flex; gap: 12px; flex-wrap: wrap; margin: 0.8rem 0; }
.section-badge.new-badge { color: #4ade80; background: #1a3a2a; border-color: #1a3a2a; }
.stat-row { display: flex; gap: 10px; flex-wrap: wrap; }
.stat-chip { background: var(--card); border: 1px solid var(--border); border-radius: var(--radius); padding: 8px 12px; display: flex; flex-direction: column; gap: 2px; min-width: 150px; }
.chip-label { font-size: 11px; color: var(--muted); }
.chip-val { font-size: 16px; font-weight: 600; font-family: var(--font-mono); }
.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; margin-top: 12px; }

/* Viz styles */
.section-badge {
  align-self: flex-start;
  font-size: 10px;
  font-weight: 600;
  text-transform: uppercase;
  letter-spacing: 0.08em;
  color: var(--cyan);
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 2px 8px;
}
.section-title {
  font-size: 18px;
  font-weight: 600;
  color: var(--text);
  margin: 0;
}
.section-desc {
  font-size: 13px;
  color: var(--muted);
  line-height: 1.5;
  margin: 0;
}
.params-grid {
  display: flex;
  flex-wrap: wrap;
  gap: 16px;
  align-items: flex-end;
}
.charts-row {
  display: flex;
  flex-wrap: wrap;
  gap: 16px;
}
.chart-panel {
  flex: 1 1 400px;
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: var(--radius-lg);
  padding: 12px;
  min-width: 0;
}
.chart-panel-sm {
  flex: 0 1 200px;
  min-width: 180px;
}
.chart-label {
  font-size: 11px;
  color: var(--dim);
  text-transform: uppercase;
  letter-spacing: 0.06em;
  margin-bottom: 8px;
}
.viz-svg {
  width: 100%;
  height: auto;
  display: block;
}
.axis-line {
  stroke: var(--border);
  stroke-width: 1;
  opacity: 0.5;
}

/* Preset selector */
.preset-selector {
  display: flex;
  align-items: center;
  gap: 8px;
}
.preset-label {
  font-size: 12px;
  color: var(--muted);
}
.preset-btn {
  font-size: 11px;
  padding: 4px 10px;
  border-radius: var(--radius);
  border: 1px solid var(--border);
  background: var(--card);
  color: var(--muted);
  cursor: pointer;
  transition: all 0.15s;
}
.preset-btn.active {
  background: var(--accent);
  border-color: var(--accent);
  color: #fff;
}
.preset-btn:hover:not(.active) {
  border-color: var(--dim);
  color: var(--text);
}

/* Observation strip */
.obs-strip {
  background: var(--panel);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 8px 12px;
  overflow-x: auto;
}
.obs-strip-label {
  font-size: 10px;
  color: var(--dim);
  text-transform: uppercase;
  letter-spacing: 0.06em;
  margin-bottom: 6px;
}
.obs-cells {
  display: flex;
  gap: 4px;
}
.obs-cell {
  display: flex;
  flex-direction: column;
  align-items: center;
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: 4px;
  padding: 3px 6px;
  min-width: 40px;
}
.obs-val {
  font-size: 11px;
  color: var(--text);
}
.obs-state {
  font-size: 9px;
}

/* Predict/Update table */
.predict-update-table {
  display: flex;
  flex-direction: column;
  gap: 6px;
}
.pu-header, .pu-row {
  display: grid;
  grid-template-columns: 36px 1fr 1fr;
  gap: 6px;
  font-size: 12px;
  align-items: center;
}
.pu-header {
  border-bottom: 1px solid var(--border);
  padding-bottom: 4px;
  font-size: 10px;
  text-transform: uppercase;
  letter-spacing: 0.05em;
}
</style>
