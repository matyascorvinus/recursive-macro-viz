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
import { renderMath } from '@/composables/useMath'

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
        <SliderControl v-model="yAngle" :min="0" :max="360" :step="1" label="\\theta_Y" :latex="true" :decimals="0" unit="°" />
        <SliderControl v-model="xAngle" :min="0" :max="360" :step="1" label="\\theta_X" :latex="true" :decimals="0" unit="°" />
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
