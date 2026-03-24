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
import { renderMath } from '@/composables/useMath'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'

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
  // c_t = r * a_t + (r/(1+r-rho)) * y_t  (annuity value of human wealth)
  // a_{t+1} = (1+r)(a_t + y_t - c_t)
  const a: number[] = [0]  // initial assets
  const c: number[] = []

  for (let t = 0; t < T; t++) {
    const humanWealth = y[t] / (1 + r - rho)  // simplified PDV of income
    const ct = r * a[t] + r * humanWealth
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
          tag="5.3.4"
          description="Iterating this operator from P₀=0 converges monotonically to P*."
          :highlight="true"
          purpose="The matrix-valued fixed-point equation whose solution P gives the optimal value function V(x) = x'Px."
          intuition="This is the LQ analogue of the Bellman equation. Solving for P is equivalent to finding the optimal value function. The unique positive-definite solution exists whenever (A,B) is stabilizable and (A,Q^{1/2}) is detectable."
          notation="P — value matrix (V(x) = x'Px); Q — state cost; R — control cost; A — state transition; B — control matrix; β — discount factor"
        />
        <EquationCard
          latex="u_t^* = F x_t, \quad F = -\frac{\beta a b P^*}{q + \beta b^2 P^*}"
          label="Optimal Linear Feedback"
          tag="5.3.7"
          description="The certainty-equivalent optimal control is linear in the state."
          color="var(--cyan)"
          purpose="The optimal control is a linear feedback rule: control u depends linearly on the current state x."
          intuition="The gain matrix F is computed from P via F = β(R+βB'PB)^{-1}B'PA. Certainty equivalence says this same rule is optimal under uncertainty (stochastic shocks) — the optimal response to the state doesn't depend on shock variance."
          notation="u_t — optimal control vector; F — feedback gain matrix; x_t — state vector; P — solution to Riccati equation"
        />
        <EquationCard
          latex="V(x) = -P^* x^2 - d, \quad d = \frac{\beta c^2 P^*}{1 - \beta}"
          label="Value Function"
          tag="5.3.8"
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
            Convergence rate ≈ β = {{ lq_beta.toFixed(3) }}.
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
        latex="c_t = r \cdot a_t + r \cdot \frac{y_t}{1+r-\rho} \quad \Rightarrow \quad \Delta c_t \approx \text{innovation}"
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
</style>