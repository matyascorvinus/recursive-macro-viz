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
  return (1 / (1 - b)) * (Math.log(1 - al * b) + (Fv * b * Math.log(al * b * Av)) / (1 - b))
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

    // c'(k') from current policy
    const i2 = Math.min(i + 1, g.length - 2)
    const kPrime2 = pol[i2]
    const cPrime = Av * Math.pow(kPrime, al) - kPrime2

    if (cPrime <= 0) return NaN

    // Euler residual = β u'(c') R' / u'(c) - 1 = β (c'/c)^{-1} α A k'^{α-1} - 1
    const MPK_prime = al * Av * Math.pow(kPrime, al - 1)
    const residual = b * MPK_prime * (cPrime / c) - 1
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
        latex="u'(c_t) = \beta R_{t+1} u'(c_{t+1}) \implies \frac{c_{t+1}}{c_t} = \left(\beta \alpha A k_{t+1}^{\alpha-1}\right)^{1/1}"
        label="Euler Equation (log utility)"
        tag="3.1.6"
        description="With log utility, u'(c)=1/c. The residual plotted below is βαAk'^{α-1}(c'/c) - 1."
        purpose="States that the discounted expected return on any asset, weighted by marginal utility, must equal 1 at an optimum."
        intuition="If βE[R·u'(c')/u'(c)] < 1, you could increase welfare by consuming more today. Equality at the optimum means you are indifferent between consuming now and saving."
        notation="β — discount factor; R_{t+1} = αAk_{t+1}^{α-1} — gross return on capital; u'(c) = 1/c — marginal utility under log utility; c_t — consumption"
      />

      <div class="chart-panel">
        <div class="chart-label">Euler Residual: βαAk'<sup>α-1</sup>(c'/c) − 1  across k</div>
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
        purpose="Gives the exact value function in the Brock-Mirman model, used to verify that VFI algorithms converge correctly."
        intuition="The value function is log-linear in capital. The coefficient F = α/(1-αβ) captures the infinite-horizon return to capital: a 1% increase in capital raises lifetime utility by F%. Use this as a benchmark to check numerical VFI."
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
</style>