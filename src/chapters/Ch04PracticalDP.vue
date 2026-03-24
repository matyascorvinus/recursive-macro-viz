<script setup lang="ts">
/**
 * Chapter 4: Practical Dynamic Programming
 * Visualizations:
 *   1. Algorithm Race — VFI vs Modified PI (k-step) vs Full Howard PI on Brock-Mirman
 *   2. Grid Accuracy Explorer — uniform vs Chebyshev nodes, log-log error vs N
 */

import { ref, computed, watch, onUnmounted } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import StepAnimator from '@/components/StepAnimator.vue'
import { useAnimation } from '@/composables/useAnimation'
import { colors } from '@/theme/anthropic'
import { renderMath } from '@/composables/useMath'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'

// ── Shared Brock-Mirman Parameters ────────────────────────────
const beta  = ref(0.95)
const alpha = ref(0.36)
const A     = ref(1.0)
const gridN = ref(80)
const kMin  = 0.01
const kMax  = 4.0

function linspace(lo: number, hi: number, n: number): number[] {
  return Array.from({ length: n }, (_, i) => lo + (i / (n - 1)) * (hi - lo))
}

const grid = computed(() => linspace(kMin, kMax, gridN.value))

// Analytic solution (Brock-Mirman closed form)
const F_star = computed(() => alpha.value / (1 - alpha.value * beta.value))
const E_star = computed(() => {
  const F = F_star.value
  const b = beta.value
  const al = alpha.value
  const Av = A.value
  return (1 / (1 - b)) * (Math.log(1 - al * b) + (F * b * Math.log(al * b * Av)) / (1 - b))
})
const vAnalytic = computed(() =>
  grid.value.map((k) => E_star.value + F_star.value * Math.log(Math.max(k, 1e-10)))
)

// ═══════════════════════════════════════════════════════════════
// SECTION 1: ALGORITHM RACE
// ═══════════════════════════════════════════════════════════════

const mpiK = ref(20)  // evaluation steps per improvement cycle

// Per-algorithm state
const vfiV   = ref<number[]>([])
const mpiV   = ref<number[]>([])
const piV    = ref<number[]>([])
const vfiErrors = ref<number[]>([])
const mpiErrors = ref<number[]>([])
const piErrors  = ref<number[]>([])
const vfiIter = ref(0)
const mpiIter = ref(0)
const piIter  = ref(0)

// ── Core subroutines ──────────────────────────────────────────

/** Bellman operator: returns new V, policy (index array), sup-norm error */
function bellmanStep(V: number[], g: number[]): { newV: number[]; policy: number[]; err: number } {
  const n = g.length
  const newV = new Array<number>(n)
  const policy = new Array<number>(n)
  const al = alpha.value
  const b = beta.value
  const Av = A.value

  for (let i = 0; i < n; i++) {
    let bestVal = -Infinity
    let bestJ = 0
    const out = Av * Math.pow(g[i], al)
    for (let j = 0; j < n; j++) {
      const c = out - g[j]
      if (c <= 1e-10) continue
      const val = Math.log(c) + b * V[j]
      if (val > bestVal) { bestVal = val; bestJ = j }
    }
    newV[i] = isFinite(bestVal) ? bestVal : V[i]
    policy[i] = bestJ
  }

  let err = 0
  for (let i = 0; i < n; i++) err = Math.max(err, Math.abs(newV[i] - V[i]))
  return { newV, policy, err }
}

/** One policy evaluation step: V_{n+1}(i) = r(i,σ(i)) + β V_n(σ(i)) */
function policyEvalStep(V: number[], policy: number[], g: number[]): number[] {
  const n = g.length
  const newV = new Array<number>(n)
  const al = alpha.value
  const b = beta.value
  const Av = A.value
  for (let i = 0; i < n; i++) {
    const j = policy[i]
    const c = Av * Math.pow(g[i], al) - g[j]
    newV[i] = c > 1e-10 ? Math.log(c) + b * V[j] : V[i]
  }
  return newV
}

/** Converge policy evaluation: run up to maxEval steps until ε < tol */
function evaluatePolicy(
  V: number[], policy: number[], g: number[],
  maxEval: number, tol = 1e-10
): number[] {
  let v = V
  for (let s = 0; s < maxEval; s++) {
    const v2 = policyEvalStep(v, policy, g)
    let evalErr = 0
    for (let i = 0; i < v.length; i++) evalErr = Math.max(evalErr, Math.abs(v2[i] - v[i]))
    v = v2
    if (evalErr < tol) break
  }
  return v
}

/** sup-norm error between two vectors */
function supNorm(a: number[], b: number[]): number {
  let err = 0
  for (let i = 0; i < a.length; i++) err = Math.max(err, Math.abs(a[i] - b[i]))
  return err
}

function resetRace() {
  const n = gridN.value
  vfiV.value   = new Array<number>(n).fill(0)
  mpiV.value   = new Array<number>(n).fill(0)
  piV.value    = new Array<number>(n).fill(0)
  vfiErrors.value = []
  mpiErrors.value = []
  piErrors.value  = []
  vfiIter.value = 0
  mpiIter.value = 0
  piIter.value  = 0
}

const TOL = 1e-6

const raceAnim = useAnimation({
  maxIter: 300,
  frameMs: 90,
  onStep: () => {
    const g = grid.value
    let anyRunning = false

    // VFI — one Bellman step
    if ((vfiErrors.value.at(-1) ?? Infinity) > TOL) {
      const prev = vfiV.value
      const { newV, err } = bellmanStep(prev, g)
      vfiV.value = newV
      vfiErrors.value = [...vfiErrors.value, err]
      vfiIter.value++
      anyRunning = true
    }

    // Modified PI — one improvement + k evaluation steps
    if ((mpiErrors.value.at(-1) ?? Infinity) > TOL) {
      const prev = mpiV.value
      const { newV: improved, policy } = bellmanStep(prev, g)
      const evaluated = evaluatePolicy(improved, policy, g, mpiK.value - 1)
      const err = supNorm(evaluated, prev)
      mpiV.value = evaluated
      mpiErrors.value = [...mpiErrors.value, err]
      mpiIter.value++
      anyRunning = true
    }

    // Full Howard PI — one improvement + full convergence
    if ((piErrors.value.at(-1) ?? Infinity) > TOL) {
      const prev = piV.value
      const { newV: improved, policy } = bellmanStep(prev, g)
      const evaluated = evaluatePolicy(improved, policy, g, 500, 1e-12)
      const err = supNorm(evaluated, prev)
      piV.value = evaluated
      piErrors.value = [...piErrors.value, err]
      piIter.value++
      anyRunning = true
    }

    return anyRunning
  },
})

watch([beta, alpha, A, gridN], () => {
  raceAnim.reset()
  resetRace()
})

onUnmounted(() => raceAnim.reset())

// ── Race chart geometry ───────────────────────────────────────
const W = 520
const H = 280
const Hconv = 200
const m = { t: 12, r: 20, b: 36, l: 52 }
const iW = W - m.l - m.r
const iH = H - m.t - m.b
const iHc = Hconv - m.t - m.b

// Value function chart scales
const xSc = computed(() => d3.scaleLinear().domain([kMin, kMax]).range([0, iW]))
const ySc = computed(() => {
  const allV = [...vfiV.value, ...vAnalytic.value].filter(isFinite)
  const [lo, hi] = d3.extent(allV) as [number, number]
  return d3.scaleLinear().domain([lo * 1.02, hi * 0.98]).range([iH, 0]).nice()
})

function makePath(vals: number[]): string {
  const g = grid.value
  const line = d3.line<number>()
    .x((_, i) => xSc.value(g[i]))
    .y((v) => ySc.value(v))
    .defined((v) => isFinite(v))
    .curve(d3.curveBasis)
  return line(vals) ?? ''
}

const xTicks = computed(() => xSc.value.ticks(5))
const yTicks = computed(() => ySc.value.ticks(5))

// Multi-series convergence chart
const convXSc = computed(() => {
  const maxLen = Math.max(vfiErrors.value.length, mpiErrors.value.length, piErrors.value.length, 1)
  return d3.scaleLinear().domain([0, maxLen]).range([0, iW])
})
const convYSc = computed(() => {
  const allErrs = [...vfiErrors.value, ...mpiErrors.value, ...piErrors.value].filter(v => v > 0)
  const lo = d3.min(allErrs) ?? 1e-8
  const hi = d3.max(allErrs) ?? 1
  return d3.scaleLog().domain([Math.min(lo, TOL * 0.5), hi * 2]).range([iHc, 0]).clamp(true)
})
const convXTicks = computed(() => convXSc.value.ticks(6))
const convYTicks = computed(() => convYSc.value.ticks(4))

function makeConvPath(errors: number[]): string {
  if (errors.length < 2) return ''
  const line = d3.line<number>()
    .x((_, i) => convXSc.value(i))
    .y((v) => convYSc.value(Math.max(v, 1e-15)))
    .curve(d3.curveMonotoneX)
  return line(errors) ?? ''
}

// Speed multiplier display
const speedVFI_MPI = computed(() => {
  const vDone = vfiErrors.value.at(-1) !== undefined && vfiErrors.value.at(-1)! <= TOL
  const mDone = mpiErrors.value.at(-1) !== undefined && mpiErrors.value.at(-1)! <= TOL
  if (!vDone || !mDone) return null
  return (vfiIter.value / Math.max(mpiIter.value, 1)).toFixed(1)
})
const speedVFI_PI = computed(() => {
  const vDone = vfiErrors.value.at(-1) !== undefined && vfiErrors.value.at(-1)! <= TOL
  const pDone = piErrors.value.at(-1) !== undefined && piErrors.value.at(-1)! <= TOL
  if (!vDone || !pDone) return null
  return (vfiIter.value / Math.max(piIter.value, 1)).toFixed(1)
})

// ═══════════════════════════════════════════════════════════════
// SECTION 2: GRID ACCURACY EXPLORER
// ═══════════════════════════════════════════════════════════════

const accuracyNvals = [8, 12, 16, 20, 30, 40, 50, 65, 80, 100]

function chebyshevNodes(lo: number, hi: number, n: number): number[] {
  return Array.from({ length: n }, (_, i) => {
    // Standard Chebyshev zeros mapped to [lo, hi]
    const x = Math.cos(Math.PI * (2 * (i + 1) - 1) / (2 * n))
    return (lo + hi) / 2 + (hi - lo) / 2 * x
  }).sort((a, b) => a - b)
}

function computeVFIError(
  testGrid: number[],
  fullAlpha: number, fullBeta: number, fullA: number
): number {
  const n = testGrid.length
  const F = fullAlpha / (1 - fullAlpha * fullBeta)
  const E = (1 / (1 - fullBeta)) * (
    Math.log(1 - fullAlpha * fullBeta) +
    F * fullBeta * Math.log(fullAlpha * fullBeta * fullA) / (1 - fullBeta)
  )

  // VFI to convergence
  let V = new Array<number>(n).fill(0)
  for (let iter = 0; iter < 400; iter++) {
    const newV = new Array<number>(n)
    let err = 0
    for (let i = 0; i < n; i++) {
      let best = -Infinity
      const out = fullA * Math.pow(testGrid[i], fullAlpha)
      for (let j = 0; j < n; j++) {
        const c = out - testGrid[j]
        if (c <= 1e-10) continue
        const val = Math.log(c) + fullBeta * V[j]
        if (val > best) best = val
      }
      newV[i] = isFinite(best) ? best : V[i]
      err = Math.max(err, Math.abs(newV[i] - V[i]))
    }
    V = newV
    if (err < 1e-10) break
  }

  // Sup-norm error vs analytic at grid points
  let maxErr = 0
  for (let i = 0; i < n; i++) {
    const vA = E + F * Math.log(Math.max(testGrid[i], 1e-10))
    maxErr = Math.max(maxErr, Math.abs(V[i] - vA))
  }
  return maxErr
}

// Precompute accuracy curves (reactive to param changes)
const gridAccuracy = computed((): { N: number; uniformErr: number; chebErr: number }[] => {
  const al = alpha.value
  const b  = beta.value
  const Av = A.value
  return accuracyNvals.map((N) => {
    const uniformGrid = linspace(kMin + 0.01, kMax, N)
    const chebGrid    = chebyshevNodes(kMin + 0.01, kMax, N)
    return {
      N,
      uniformErr: computeVFIError(uniformGrid, al, b, Av),
      chebErr:    computeVFIError(chebGrid,    al, b, Av),
    }
  })
})

// Chart for grid accuracy
const accW = 560
const accH = 300
const accM = { t: 12, r: 20, b: 36, l: 64 }
const accIW = accW - accM.l - accM.r
const accIH = accH - accM.t - accM.b

const accXSc = computed(() =>
  d3.scaleLog().domain([accuracyNvals[0], accuracyNvals[accuracyNvals.length - 1]]).range([0, accIW])
)
const accYSc = computed(() => {
  const allErrs = gridAccuracy.value.flatMap((d) => [d.uniformErr, d.chebErr]).filter((v) => v > 0)
  const lo = d3.min(allErrs) ?? 1e-8
  const hi = d3.max(allErrs) ?? 1
  return d3.scaleLog().domain([lo * 0.5, hi * 2]).range([accIH, 0]).clamp(true)
})
const accXTicks = computed(() => accXSc.value.ticks(6))
const accYTicks = computed(() => accYSc.value.ticks(5))

function makeAccPath(key: 'uniformErr' | 'chebErr'): string {
  const data = gridAccuracy.value.filter((d) => d[key] > 0)
  if (data.length < 2) return ''
  const line = d3.line<{ N: number; uniformErr: number; chebErr: number }>()
    .x((d) => accXSc.value(d.N))
    .y((d) => accYSc.value(d[key]))
    .curve(d3.curveMonotoneX)
  return line(data) ?? ''
}
</script>

<template>
  <div class="chapter-page">
    <!-- Header -->
    <header class="ch-header">
      <div class="ch-num mono">Chapter 4</div>
      <h1 class="ch-title">Practical Dynamic Programming</h1>
      <p class="ch-subtitle">
        Algorithm efficiency: VFI vs Howard Policy Iteration vs Modified PI.
        Grid accuracy: uniform vs Chebyshev nodes.
        <span class="text-accent">Same model as Ch. 3 — now comparing how we solve it.</span>
      </p>
    </header>

    <ChapterIntro
      overview="Chapter 4 bridges theory and computation. It covers the nuts and bolts of numerically solving Bellman equations: discretizing state spaces, interpolation, root-finding for Euler equations, and convergence diagnostics. The chapter also discusses when analytic solutions exist (log utility + Cobb-Douglas capital)."
      :keyIdeas="[
        'Discretizing the state space converts the functional equation into a finite-dimensional fixed-point problem solvable by matrix operations — the foundation of almost all computational macroeconomics.',
        'The curse of dimensionality: doubling the number of state variables squares the number of grid points needed. With n state variables and m grid points each, the state space has m^n points — unworkable beyond 3-4 states without special methods.',
        'Euler equation methods bypass the value function and solve the first-order condition directly, often with far fewer iterations. They rely on the envelope theorem and are the workhorse of modern DSGE computation.',
        'Log utility and Cobb-Douglas production yield a closed-form solution where the policy function is a linear fraction of wealth — useful as a benchmark to verify numerical algorithms.'
      ]"
    />

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 1: ALGORITHM RACE                                -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Algorithm Race: VFI vs Modified PI vs Howard PI
        <span class="section-badge">FLAGSHIP VISUALIZATION</span>
      </h2>
      <p class="section-desc">
        All three algorithms start from V₀ = 0 and solve the same Brock-Mirman problem.
        VFI applies the Bellman operator once per step. Modified PI applies it once, then
        evaluates the policy k times. Howard PI evaluates until full convergence per improvement.
        Watch how dramatically fewer outer iterations PI requires.
      </p>

      <!-- Key equations -->
      <div class="eq-grid">
        <EquationCard
          latex="(TV)(k) = \max_{k'} \left\{ \ln(Ak^\alpha - k') + \beta V(k') \right\}"
          label="Bellman Operator T (VFI)"
          tag="4.2.1"
          description="One application of T per iteration. Convergence rate = β."
          :highlight="true"
          purpose="Decomposes the infinite-horizon problem into a single-period optimization plus a continuation value, giving a functional equation for V."
          intuition="The key insight of dynamic programming: if V* is the true value function, then V*(k) satisfies this equation. Conversely, any solution to this equation is V*. VFI exploits this by iterating T[V] until convergence."
          notation="V(k) — value function given capital k; k' — next-period capital; A — total factor productivity; α — capital share; β — discount factor"
        />
        <EquationCard
          latex="(T_\sigma^k V)(i) = r(i,\sigma(i)) + \beta V(\sigma(i)), \quad k\text{ times}"
          label="Policy Evaluation Step (Modified PI)"
          tag="4.3.2"
          description="After improving the policy, evaluate it k times before the next improvement. k=1 recovers VFI, k=∞ gives full PI."
          color="var(--cyan)"
          purpose="Updates the value estimate by repeatedly applying the current policy without changing it, trading off evaluation cost against iteration count."
          intuition="More evaluation steps (larger k) give a better value estimate before the next policy improvement, reducing the total number of outer iterations. k=∞ solves the policy exactly and yields quadratic convergence."
          notation="T_σ — policy evaluation operator for policy σ; k — number of evaluation steps; r(i,σ(i)) — period return; β — discount factor; V — current value estimate"
        />
        <EquationCard
          latex="V_\sigma = (I - \beta P_\sigma)^{-1} r_\sigma"
          label="Full Policy Evaluation (Howard PI)"
          tag="4.3.5"
          description="Solve the linear system exactly after each policy improvement. 5–8 outer iterations typically suffice."
          color="var(--yellow)"
          purpose="Computes the exact value of a fixed policy by solving a linear system, enabling the next policy improvement to start from the true value."
          intuition="Evaluating a policy exactly is equivalent to summing the geometric series of discounted returns. Since (I-βP_σ) is invertible when β < 1, the solution is direct. This eliminates all inner-loop error and gives Howard PI its speed advantage."
          notation="V_σ — value vector under policy σ; I — identity matrix; β — discount factor; P_σ — transition matrix under σ; r_σ — period-return vector under σ"
        />
      </div>

      <!-- Parameters -->
      <div class="params-grid">
        <SliderControl v-model="beta"  :min="0.80" :max="0.99" :step="0.005" label="\beta" />
        <SliderControl v-model="alpha" :min="0.20" :max="0.60" :step="0.01"  label="\alpha" />
        <SliderControl v-model="A"     :min="0.5"  :max="3.0"  :step="0.05"  label="A \text{ (TFP)}" />
        <SliderControl v-model="gridN" :min="20"   :max="150"  :step="5"     label="N \text{ (grid)}" :decimals="0" />
        <SliderControl v-model="mpiK"  :min="1"    :max="100"  :step="1"     label="k \text{ (eval steps)}" :decimals="0" />
      </div>

      <!-- Animation controls -->
      <StepAnimator
        :state="raceAnim.state.value"
        :iter="raceAnim.iter.value"
        :maxIter="300"
        @play="raceAnim.play()"
        @pause="raceAnim.pause()"
        @step="raceAnim.step()"
        @reset="() => { raceAnim.reset(); resetRace() }"
      />

      <!-- Speed summary cards (shown after convergence) -->
      <div class="speed-cards" v-if="speedVFI_PI !== null">
        <div class="speed-card">
          <span class="speed-num accent">{{ vfiIter }}</span>
          <span class="speed-label">VFI iterations</span>
        </div>
        <div class="speed-card">
          <span class="speed-num cyan">{{ mpiIter }}</span>
          <span class="speed-label">Modified PI (k={{ mpiK }}) improvements</span>
          <span class="speed-ratio">{{ speedVFI_MPI }}× fewer outer iterations</span>
        </div>
        <div class="speed-card">
          <span class="speed-num yellow">{{ piIter }}</span>
          <span class="speed-label">Howard PI improvements</span>
          <span class="speed-ratio">{{ speedVFI_PI }}× fewer outer iterations</span>
        </div>
      </div>

      <!-- Charts row -->
      <div class="charts-row">
        <!-- Value function comparison -->
        <div class="chart-panel">
          <div class="chart-label">Value Function V(k) — all three vs V*</div>
          <svg viewBox="0 0 520 280" style="width:100%; height:auto">
            <g :transform="`translate(${m.l},${m.t})`">
              <line v-for="t in xTicks" :key="'vxg-'+t"
                :x1="xSc(t)" :x2="xSc(t)" :y1="0" :y2="iH"
                stroke="var(--border)" />
              <line v-for="y in yTicks" :key="'vyg-'+y"
                :x1="0" :x2="iW" :y1="ySc(y)" :y2="ySc(y)"
                stroke="var(--border)" />

              <!-- Analytic (dashed white) -->
              <path :d="makePath(vAnalytic)" fill="none"
                stroke="var(--text)" stroke-width="1" stroke-dasharray="5 3" opacity="0.4" />

              <!-- Three algorithms -->
              <path :d="makePath(vfiV)"  fill="none" stroke="var(--accent)" stroke-width="2.5" opacity="0.9" />
              <path :d="makePath(mpiV)"  fill="none" stroke="var(--cyan)"   stroke-width="2"   opacity="0.85" />
              <path :d="makePath(piV)"   fill="none" stroke="var(--yellow)" stroke-width="2"   opacity="0.85" />

              <!-- Legend -->
              <g transform="translate(4,4)">
                <rect x="0" y="0" width="118" height="66" rx="3" fill="var(--panel)" opacity="0.92" />
                <line x1="5" x2="20" y1="12" y2="12" stroke="var(--text)"   stroke-width="1" stroke-dasharray="5 3" opacity="0.5"/>
                <text x="24" y="15" font-size="9" fill="var(--dim)">V* (analytic)</text>
                <line x1="5" x2="20" y1="26" y2="26" stroke="var(--accent)" stroke-width="2.5"/>
                <text x="24" y="29" font-size="9" fill="var(--muted)">VFI</text>
                <line x1="5" x2="20" y1="40" y2="40" stroke="var(--cyan)"   stroke-width="2"/>
                <text x="24" y="43" font-size="9" fill="var(--muted)">Modified PI (k={{ mpiK }})</text>
                <line x1="5" x2="20" y1="54" y2="54" stroke="var(--yellow)" stroke-width="2"/>
                <text x="24" y="57" font-size="9" fill="var(--muted)">Howard PI (full)</text>
              </g>

              <g :transform="`translate(0,${iH})`">
                <line :x2="iW" stroke="var(--border)" />
                <text v-for="t in xTicks" :key="'vxt-'+t"
                  :x="xSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t }}</text>
                <text :x="iW/2" y="30" text-anchor="middle" font-size="9" fill="var(--muted)">k (capital)</text>
              </g>
              <g>
                <line :y2="iH" stroke="var(--border)" />
                <text v-for="y in yTicks" :key="'vyt-'+y"
                  x="-5" :y="ySc(y)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ y.toFixed(1) }}</text>
              </g>
            </g>
          </svg>
        </div>

        <!-- Iteration counters sidebar -->
        <div class="iter-sidebar">
          <div class="iter-block" v-for="(item, idx) in [
            { label: 'VFI', iter: vfiIter, err: vfiErrors.at(-1), color: colors.accent },
            { label: `Mod. PI (k=${mpiK})`, iter: mpiIter, err: mpiErrors.at(-1), color: colors.cyan },
            { label: 'Howard PI', iter: piIter, err: piErrors.at(-1), color: colors.yellow },
          ]" :key="idx" :style="{ '--alg-color': item.color }">
            <div class="iter-label">{{ item.label }}</div>
            <div class="iter-num mono">{{ item.iter }}</div>
            <div class="iter-err mono" v-if="item.err != null">{{ item.err.toExponential(1) }}</div>
            <div class="iter-done" v-if="item.err != null && item.err <= TOL">✓ converged</div>
          </div>
        </div>
      </div>

      <!-- Multi-series convergence chart -->
      <div class="chart-panel">
        <div class="chart-label">Convergence sup‖ΔV‖ — all three algorithms (log scale)</div>
        <svg viewBox="0 0 780 200" style="width:100%; height:auto">
          <g :transform="`translate(${m.l},${m.t})`">
            <!-- Grid -->
            <line v-for="y in convYTicks" :key="'cyg-'+y"
              :x1="0" :x2="iW * 1.5" :y1="convYSc(y)" :y2="convYSc(y)"
              stroke="var(--border)" />
            <!-- Tolerance line -->
            <line :x1="0" :x2="iW * 1.5"
              :y1="convYSc(TOL)" :y2="convYSc(TOL)"
              stroke="var(--green)" stroke-dasharray="4 3" opacity="0.6" />
            <text :x="iW * 1.5 + 2" :y="convYSc(TOL) + 4"
              font-size="9" fill="var(--green)">tol</text>

            <!-- Three convergence paths -->
            <path :d="makeConvPath(vfiErrors)"  fill="none" stroke="var(--accent)" stroke-width="2" />
            <path :d="makeConvPath(mpiErrors)"  fill="none" stroke="var(--cyan)"   stroke-width="2" />
            <path :d="makeConvPath(piErrors)"   fill="none" stroke="var(--yellow)" stroke-width="2" />

            <!-- Axes -->
            <g :transform="`translate(0,${iHc})`">
              <line :x2="iW * 1.5" stroke="var(--border)" />
              <text v-for="t in convXTicks" :key="'cxt-'+t"
                :x="convXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t }}</text>
              <text :x="iW * 0.75" y="30" text-anchor="middle" font-size="9" fill="var(--muted)">outer iteration</text>
            </g>
            <g>
              <line :y2="iHc" stroke="var(--border)" />
              <text v-for="y in convYTicks" :key="'cyt-'+y"
                x="-5" :y="convYSc(y)+4" text-anchor="end" font-size="8" fill="var(--dim)">{{ y.toExponential(0) }}</text>
            </g>
          </g>
        </svg>
      </div>

      <!-- Insight -->
      <div class="insight-box">
        <div class="insight-label">Why Policy Iteration is Faster</div>
        <p>
          VFI converges at rate β = {{ beta.toFixed(3) }} per iteration — a contraction, but slow when β is near 1.
          Howard PI solves <em>any</em> fixed policy exactly (in O(N) evaluation steps), so each outer iteration
          is geometrically more informative. The result: <strong>quadratic convergence</strong> near the fixed point,
          vs linear for VFI. Modified PI (k = {{ mpiK }}) interpolates between the two.
        </p>
        <p class="mt-8">
          <strong>Practical takeaway:</strong> For DSGE-scale problems (N ≥ 500 grid points per state dimension),
          Modified PI with k ≈ 20 is typically optimal — cheap evaluation steps, dramatically fewer outer iterations.
        </p>
      </div>
    </section>

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 2: GRID ACCURACY EXPLORER                        -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Grid Accuracy Explorer</h2>
      <p class="section-desc">
        For fixed β and α, compare the approximation error ‖V_numerical − V*‖∞ at grid points
        as a function of N. Chebyshev nodes concentrate points near the boundaries (where the
        log function curves most), suppressing Runge's phenomenon.
      </p>

      <div class="eq-grid">
        <EquationCard
          latex="x_i^{\text{Cheb}} = \frac{a+b}{2} + \frac{b-a}{2} \cos\!\left(\frac{(2i-1)\pi}{2N}\right), \quad i = 1,\ldots,N"
          label="Chebyshev Nodes"
          tag="4.5.2"
          description="Zeros of the N-th Chebyshev polynomial, mapped to [a,b]. Dense near endpoints, sparse in middle — opposite of intuition, but optimal for smooth functions."
          color="var(--cyan)"
          purpose="Places grid nodes at locations that minimize the maximum interpolation error for smooth functions on [a,b]."
          intuition="Uniform grids over-sample the interior and under-sample the edges where functions curve most. Chebyshev nodes correct this by clustering near the boundaries, halving the approximation error with each added node exponentially fast."
          notation="x_i^Cheb — i-th Chebyshev node; a, b — interval endpoints; N — number of nodes; i — node index"
        />
        <EquationCard
          latex="\|V_N - V^*\|_\infty \sim \mathcal{O}(N^{-2}) \text{ (uniform)}, \quad e^{-cN} \text{ (Chebyshev)}"
          label="Decay Rates"
          tag="4.5.5"
          description="Algebraic decay for uniform grids, exponential for Chebyshev — visible as the steeper slope on the log-log chart."
          purpose="Bounds the discretization error as a function of grid size N, showing how quickly the numerical solution converges to the true value function."
          intuition="Algebraic O(N^{-2}) decay for uniform grids means doubling N halves the error twice. Exponential e^{-cN} decay for Chebyshev means each added node provides a constant multiplicative improvement — far superior for smooth value functions."
          notation="V_N — numerical value function on N-point grid; V* — true value function; N — number of grid points; c — decay constant depending on function smoothness"
        />
      </div>

      <!-- Log-log accuracy chart -->
      <div class="chart-panel">
        <div class="chart-label">‖V_N − V*‖∞ at grid points  vs  N  (log-log)</div>
        <svg viewBox="0 0 560 300" style="width:100%; height:auto">
          <g :transform="`translate(${accM.l},${accM.t})`">
            <!-- Grid -->
            <line v-for="t in accXTicks" :key="'axg-'+t"
              :x1="accXSc(t)" :x2="accXSc(t)" :y1="0" :y2="accIH"
              stroke="var(--border)" />
            <line v-for="y in accYTicks" :key="'ayg-'+y"
              :x1="0" :x2="accIW" :y1="accYSc(y)" :y2="accYSc(y)"
              stroke="var(--border)" />

            <!-- Uniform grid error -->
            <path :d="makeAccPath('uniformErr')" fill="none" stroke="var(--accent)" stroke-width="2.5" />
            <circle
              v-for="d in gridAccuracy" :key="'ua-'+d.N"
              :cx="accXSc(d.N)" :cy="accYSc(Math.max(d.uniformErr, 1e-15))"
              r="4" :fill="colors.accent"
            />

            <!-- Chebyshev grid error -->
            <path :d="makeAccPath('chebErr')" fill="none" stroke="var(--cyan)" stroke-width="2.5" />
            <circle
              v-for="d in gridAccuracy" :key="'ca-'+d.N"
              :cx="accXSc(d.N)" :cy="accYSc(Math.max(d.chebErr, 1e-15))"
              r="4" :fill="colors.cyan"
            />

            <!-- Legend -->
            <g transform="translate(4,4)">
              <rect x="0" y="0" width="130" height="38" rx="3" fill="var(--panel)" opacity="0.92" />
              <line x1="5" x2="20" y1="12" y2="12" stroke="var(--accent)" stroke-width="2.5" />
              <circle cx="12" cy="12" r="4" :fill="colors.accent" />
              <text x="26" y="15" font-size="9" fill="var(--muted)">Uniform grid</text>
              <line x1="5" x2="20" y1="26" y2="26" stroke="var(--cyan)" stroke-width="2.5" />
              <circle cx="12" cy="26" r="4" :fill="colors.cyan" />
              <text x="26" y="29" font-size="9" fill="var(--muted)">Chebyshev nodes</text>
            </g>

            <!-- Axes -->
            <g :transform="`translate(0,${accIH})`">
              <line :x2="accIW" stroke="var(--border)" />
              <text v-for="t in accXTicks" :key="'axt-'+t"
                :x="accXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t }}</text>
              <text :x="accIW/2" y="30" text-anchor="middle" font-size="9" fill="var(--muted)">N (grid points)</text>
            </g>
            <g>
              <line :y2="accIH" stroke="var(--border)" />
              <text v-for="y in accYTicks" :key="'ayt-'+y"
                x="-5" :y="accYSc(y)+4" text-anchor="end" font-size="8" fill="var(--dim)">{{ y.toExponential(0) }}</text>
            </g>
          </g>
        </svg>
      </div>

      <!-- Insight -->
      <div class="insight-box">
        <div class="insight-label">The Curse of Dimensionality</div>
        <p>
          With one state variable, N = 100 grid points gives machine-precision errors in milliseconds.
          With <em>d</em> state variables, a full-grid approach requires N<sup>d</sup> points —
          N = 100, d = 3 means 10⁶ points; d = 5 means 10¹⁰. This is the curse of dimensionality.
        </p>
        <p class="mt-8">
          Chebyshev approximation (and its extensions: sparse grids, polynomial chaos) are the primary
          tools for escaping it in practice. For the DSGE models in Ch. 7–15 with 3–8 state variables,
          perturbation methods (log-linearization) are the most common workaround.
        </p>
      </div>
    </section>

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 3: HOWARD IMPROVEMENT THEORY                     -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Howard Improvement Algorithm — Theory</h2>
      <p class="section-desc">
        The policy improvement algorithm is a form of Newton's method applied to the Bellman operator.
        Each outer iteration solves a linear system, yielding quadratic convergence near the optimum.
      </p>
      <div class="eq-grid">
        <EquationCard
          latex="v_{P} = \max_{P \in \mathcal{M}} \left\{ c_P + \beta P v_P \right\}"
          label="Bellman Equation (Matrix Form)"
          tag="4.4.1"
          description="The value vector v_P satisfies this fixed-point equation. The Bellman operator T maps v to the RHS."
          :highlight="true"
          purpose="Expresses the Bellman equation in matrix form, making the linear-system structure of policy evaluation explicit."
          intuition="Writing v = c_P + βP_σ v as a linear system (I-βP_σ)v = c_P reveals that solving for V under a fixed policy is a simple matrix inversion — no optimization required. This is the key that makes Howard PI fast."
          notation="v_P — value vector; c_P — period-return vector; β — discount factor; P — transition matrix; ℳ — set of admissible policies"
        />
        <EquationCard
          latex="(I - \beta P_n)\, v_{P_n} = c_{P_n}"
          label="Policy Evaluation (Linear System)"
          tag="4.4.3"
          description="Given policy σ_n, evaluate it exactly by solving this linear system. This is the inner loop of Howard PI."
          color="var(--cyan)"
          purpose="Computes the exact value of a fixed policy by solving a linear system, enabling the next policy improvement to start from the true value."
          intuition="Evaluating a policy exactly is equivalent to summing the geometric series of discounted returns. Since (I-βP_σ) is invertible when β < 1, the solution is direct. This eliminates all inner-loop error and gives Howard PI its speed advantage."
          notation="I — identity matrix; β — discount factor; P_n — transition matrix under policy n; v_{P_n} — value vector; c_{P_n} — period-return vector"
        />
        <EquationCard
          latex="v_{P_{n+1}} = v_{P_n} + (I - \beta P_{n+1})^{-1} B v_{P_n}"
          label="Newton Step Interpretation"
          tag="4.4.6"
          description="The policy improvement step is a Newton step on the Bellman fixed-point equation G(v)=Tv-v=0. Explains super-linear convergence."
          color="var(--yellow)"
          purpose="Shows that each Howard PI improvement step is a Newton iteration on the Bellman fixed-point equation, explaining its super-linear convergence rate."
          intuition="Near the true solution, Newton steps halve the residual at each iteration (quadratic convergence). VFI only reduces it by factor β. This is why Howard PI converges in 5–8 iterations regardless of β, while VFI can require hundreds when β ≈ 1."
          notation="v_{P_n} — current value vector; P_{n+1} — improved policy's transition matrix; B — residual matrix; I — identity; β — discount factor"
        />
      </div>
    </section>

  <EquationDrawer :chapter="4" />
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
  display: flex; align-items: center; gap: 10px; flex-wrap: wrap;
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
  grid-template-columns: repeat(auto-fit, minmax(160px, 1fr));
  gap: 16px;
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 16px;
}

/* ── Speed cards ── */
.speed-cards {
  display: flex; gap: 12px; flex-wrap: wrap;
}
.speed-card {
  flex: 1; min-width: 160px;
  background: var(--panel); border: 1px solid var(--border); border-radius: var(--radius);
  padding: 12px 16px;
  display: flex; flex-direction: column; gap: 2px;
}
.speed-num {
  font-size: 28px; font-weight: 700; line-height: 1;
  font-family: var(--font-mono);
}
.speed-num.accent { color: var(--accent); }
.speed-num.cyan   { color: var(--cyan); }
.speed-num.yellow { color: var(--yellow); }
.speed-label { font-size: 11px; color: var(--muted); }
.speed-ratio { font-size: 11px; color: var(--green); font-weight: 600; margin-top: 4px; }

/* ── Charts ── */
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

/* ── Iteration sidebar ── */
.iter-sidebar {
  display: flex; flex-direction: column; gap: 10px;
  min-width: 160px;
}
.iter-block {
  background: var(--panel); border: 1px solid var(--border);
  border-left: 3px solid var(--alg-color, var(--border));
  border-radius: var(--radius); padding: 10px 12px;
}
.iter-label { font-size: 10px; color: var(--muted); text-transform: uppercase; letter-spacing: 0.06em; }
.iter-num { font-size: 24px; font-weight: 700; color: var(--alg-color, var(--text)); line-height: 1.2; }
.iter-err { font-size: 11px; color: var(--dim); }
.iter-done { font-size: 10px; color: var(--green); font-weight: 600; margin-top: 2px; }

/* ── Insight ── */
.insight-box {
  background: var(--panel); border: 1px solid var(--border); border-radius: var(--radius);
  padding: 14px 16px; font-size: 12.5px; color: var(--muted); line-height: 1.7;
  display: flex; flex-direction: column; gap: 4px;
}
.insight-label {
  font-size: 10px; font-weight: 700; text-transform: uppercase;
  letter-spacing: 0.07em; color: var(--dim); margin-bottom: 4px;
}
.mt-8 { margin-top: 8px; }
.text-accent { color: var(--accent); }
</style>