<script setup lang="ts">
import { ref, computed, watch, onUnmounted } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import StepAnimator from '@/components/StepAnimator.vue'
import ConvergenceMonitor from '@/components/ConvergenceMonitor.vue'
import EquationCard from '@/components/EquationCard.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import type { AnimationState } from '@/composables/useAnimation'
import type { WorkerRunMsg, WorkerStepMsg, WorkerDoneMsg } from '@/workers/domega.worker'
import { renderMath } from '@/composables/useMath'

const heroEqHtml = renderMath('\\Omega^* = \\bigcap_{n=0}^{\\infty} D^n(\\Omega_0)', true)

// ── Parameters ────────────────────────────────────────────────────────────────
const beta   = ref(0.70)
const alpha  = ref(0.60)
const mBar   = ref(2.0)
const nGrid  = ref(40)
const maxIter = ref(80)
const tol    = ref(1e-5)

// ── Animation / Worker state ──────────────────────────────────────────────────
const animState   = ref<AnimationState>('idle')
const iter        = ref(0)
const currentLo   = ref<number | null>(null)
const currentHi   = ref<number | null>(null)
const history     = ref<Array<{ lo: number; hi: number }>>([])
const errors      = ref<number[]>([])
const lastError   = ref<number | null>(null)
const workerError = ref<string | null>(null)

let worker: Worker | null = null

function launchWorker() {
  if (worker) { worker.terminate(); worker = null }
  worker = new Worker(new URL('../workers/domega.worker.ts', import.meta.url), { type: 'module' })
  workerError.value = null

  worker.onmessage = (evt: MessageEvent<WorkerStepMsg | WorkerDoneMsg | { type: 'error'; message: string }>) => {
    const msg = evt.data
    if (msg.type === 'step') {
      iter.value = msg.iter
      currentLo.value = msg.lo
      currentHi.value = msg.hi
      lastError.value = msg.error
      errors.value.push(msg.error)
    } else if (msg.type === 'done') {
      iter.value = msg.iter
      currentLo.value = msg.lo
      currentHi.value = msg.hi
      history.value = msg.history
      errors.value = msg.errors
      lastError.value = msg.errors.at(-1) ?? null
      animState.value = 'done'
    } else if (msg.type === 'error') {
      workerError.value = msg.message
      animState.value = 'idle'
    }
  }

  worker.onerror = (e) => {
    workerError.value = e.message
    animState.value = 'idle'
  }
}

function play() {
  if (animState.value === 'done') return
  animState.value = 'playing'

  // Reset and relaunch worker with fresh params
  iter.value = 0
  errors.value = []
  history.value = []
  currentLo.value = null
  currentHi.value = null
  lastError.value = null

  launchWorker()

  const msg: WorkerRunMsg = {
    type: 'run',
    beta: beta.value,
    alpha: alpha.value,
    mBar: mBar.value,
    nGrid: nGrid.value,
    maxIter: maxIter.value,
    tol: tol.value,
  }
  worker!.postMessage(msg)
}

function pause() {
  if (worker) { worker.terminate(); worker = null }
  if (animState.value === 'playing') animState.value = 'paused'
}

function step() {
  // Single step: run worker with maxIter=1 relative to current state
  // For simplicity, just nudge the manual computation
  if (animState.value === 'done') return

  // Run 1 iteration synchronously (simple version)
  const { beta: b, alpha: a, mBar: mb, nGrid: ng } = {
    beta: beta.value, alpha: alpha.value, mBar: mBar.value, nGrid: nGrid.value
  }
  const lo0 = currentLo.value ?? 0
  const hi0 = currentHi.value ?? (mb / (1 - b))

  // Apply D once (replicate worker logic inline)
  const uDev = mb / (2 * a) // simplified
  let newLo = Infinity, newHi = -Infinity
  const dm = mb / (ng - 1)
  for (let i = 0; i < ng; i++) {
    const m = i * dm
    const um = m - (a / 2) * m * m
    const wPrimeICLo = (uDev + b * lo0 - um) / b
    const wPrimeFeasLo = Math.max(lo0, wPrimeICLo)
    if (wPrimeFeasLo > hi0 + 1e-10) continue
    newLo = Math.min(newLo, um + b * wPrimeFeasLo)
    newHi = Math.max(newHi, um + b * hi0)
  }
  if (newLo > newHi) { newLo = lo0; newHi = lo0 }

  const err = Math.max(Math.abs(newLo - lo0), Math.abs(newHi - hi0))
  currentLo.value = newLo
  currentHi.value = newHi
  errors.value.push(err)
  lastError.value = err
  iter.value++
  history.value.push({ lo: newLo, hi: newHi })

  if (err < tol.value || iter.value >= maxIter.value) {
    animState.value = 'done'
  } else {
    animState.value = 'paused'
  }
}

function reset() {
  if (worker) { worker.terminate(); worker = null }
  animState.value = 'idle'
  iter.value = 0
  currentLo.value = null
  currentHi.value = null
  history.value = []
  errors.value = []
  lastError.value = null
  workerError.value = null
}

// Reset when params change
watch([beta, alpha, mBar, nGrid], reset)

onUnmounted(() => { if (worker) worker.terminate() })

// ── Chart: D(Ω) interval animation ───────────────────────────────────────────
const W = 540, H = 260
const m_ = { t: 20, r: 24, b: 44, l: 60 }
const iW = W - m_.l - m_.r
const iH = H - m_.t - m_.b

// Value axis — compute sensible bounds from parameters
const vLo = computed(() => -0.5)
const vHi = computed(() => mBar.value / (1 - beta.value) + 0.5)

const yScale = computed(() =>
  d3.scaleLinear().domain([vLo.value, vHi.value]).range([iH, 0])
)

// Iteration axis
const xScale = computed(() => {
  const n = Math.max(history.value.length, maxIter.value)
  return d3.scaleLinear().domain([0, n]).range([0, iW])
})

// Draw history as stacked horizontal bars (lo/hi at each iteration)
const historyBars = computed(() => {
  return history.value.map((h, i) => ({
    x: xScale.value(i),
    yLo: yScale.value(h.hi),   // hi value → lower y (SVG)
    yHi: yScale.value(h.lo),   // lo value → higher y (SVG)
    height: Math.abs(yScale.value(h.lo) - yScale.value(h.hi)),
  }))
})

const barWidth = computed(() => Math.max(2, iW / Math.max(history.value.length, 1) - 1))

const xTicks = computed(() => xScale.value.ticks(6))
const yTicks = computed(() => yScale.value.ticks(5))

// Current interval highlight
const curBar = computed(() => {
  if (currentLo.value === null || currentHi.value === null) return null
  return {
    y:      yScale.value(currentHi.value),
    height: Math.abs(yScale.value(currentLo.value) - yScale.value(currentHi.value)),
  }
})

// Converged flag
const converged = computed(() =>
  lastError.value !== null && lastError.value < tol.value
)

// ── Per-dynasty Ω* comparison (synchronous, static) ──────────────────────────
const DYNASTY_OMEGA_PRESETS = [
  { dynasty: 'Julio-Claudian', bd: 0.82, ad: 0.45, mb: 1.52, color: 'var(--stable)'   },
  { dynasty: 'Nerva-Antonine', bd: 0.72, ad: 0.55, mb: 1.37, color: 'var(--stable)'   },
  { dynasty: 'Severan',        bd: 0.50, ad: 0.65, mb: 0.88, color: 'var(--erosion)'  },
  { dynasty: 'Crisis',         bd: 0.22, ad: 0.80, mb: 0.17, color: 'var(--collapse)' },
  { dynasty: 'Illyrian',       bd: 0.36, ad: 0.70, mb: 0.08, color: 'var(--erosion)'  },
]

/** Run D(Ω) to convergence in pure JS — matches domega.worker logic */
function runDomegaSync(bd: number, ad: number, mb: number): { lo: number; hi: number } {
  const uMax = Math.max(0, mb - (ad / 2) * mb * mb)
  let lo = 0, hi = Math.max(uMax / 0.5, 0.01)
  const uDev = (1 / ad) - (ad / 2) * (1 / ad) * (1 / ad) // u(1/α) = 1/α − 1/(2α)
  const nGrid = 40
  const dm = mb / (nGrid - 1)
  for (let iter = 0; iter < 200; iter++) {
    let newLo = Infinity, newHi = -Infinity
    for (let i = 0; i < nGrid; i++) {
      const m = i * dm
      const um = m - (ad / 2) * m * m
      const wICLo = (uDev + bd * lo - um) / bd
      const wFeasLo = Math.max(lo, wICLo)
      if (wFeasLo > hi + 1e-10) continue
      newLo = Math.min(newLo, um + bd * wFeasLo)
      newHi = Math.max(newHi, um + bd * hi)
    }
    if (newLo > newHi) { newLo = lo; newHi = lo }
    const err = Math.max(Math.abs(newLo - lo), Math.abs(newHi - hi))
    lo = newLo; hi = newHi
    if (err < 1e-5) break
  }
  return { lo, hi }
}

const dynastyOmegaData = computed(() =>
  DYNASTY_OMEGA_PRESETS.map(p => ({ ...p, omega: runDomegaSync(p.bd, p.ad, p.mb) }))
)

const OW = 440   // strip chart inner width

const dynastyOmegaScale = computed(() => {
  const allVals = dynastyOmegaData.value.reduce<number[]>((acc, d) => { acc.push(d.omega.lo, d.omega.hi); return acc }, [])
  const vMin = Math.min(...allVals)
  const vMax = Math.max(...allVals)
  const pad = (vMax - vMin) * 0.06
  return d3.scaleLinear().domain([vMin - pad, vMax + pad]).range([0, OW])
})

const omegaXTicks = computed(() =>
  dynastyOmegaScale.value.ticks(5).map(t => ({ value: t, x: dynastyOmegaScale.value(t) }))
)
</script>

<template>
  <div class="chapter">
    <h1 class="ch-title">Credible Set D(Ω)</h1>

    <ChapterIntro
      overview="The D(Ω) operator is the central object of Chang's (1998) theory of monetary credibility. Starting from a large set of continuation values, iterated application of D converges to the set of payoffs sustainable under Sustainable Perfect Equilibrium (SPE)."
      :keyIdeas="[
        'D(Ω) is a contraction on compact sets — the fixed point Ω* is the largest SPE set.',
        'A government with high β can sustain the Ramsey (low-inflation) equilibrium because the threat of reversion to the worst SPE is sufficiently credible.',
        'For Rome: the Julio-Claudian β implied Ω* was large; by the Crisis, β had collapsed so far that Ω* shrank to the autarky point.',
        'Try β = 0.3 (Crisis) and β = 0.8 (Augustan) — watch how Ω* changes.',
      ]"
    />

    <!-- Hero equation -->
    <div class="sim-eq-hero">
      <span class="sim-eq-label">Credible Set Fixed Point</span>
      <div class="sim-eq-body" v-html="heroEqHtml" />
      <div class="hero-meta">
        <div class="hmr-row"><span class="hmr-tag">Purpose</span><span class="hmr-body">The largest self-enforcing set of continuation values — applying D(Ω) shrinks any initial guess to the true set of promises a government can credibly make.</span></div>
        <div class="hmr-row"><span class="hmr-tag">Intuition</span><span class="hmr-body">Start with all logically possible values Ω₀. Each pass of D removes (w, θ) pairs where incentive-compatibility fails. The fixed point Ω★ is what remains — the equilibria Rome could actually commit to at each β level.</span></div>
        <div class="hmr-row"><span class="hmr-tag">Notation</span><span class="hmr-body notation">Ω★ — sustainable set (fixed point) · D(Ω) — deletion operator (removes IC-violating pairs) · Ω₀ — initial full-feasibility set · n — iteration count · w — continuation value (discounted seigniorage) · D<sup>n</sup> — n-fold application of D</span></div>
      </div>
    </div>

    <div class="two-col">
      <!-- Controls -->
      <div class="controls-panel">
        <h3 class="panel-title">Parameters</h3>
        <SliderControl v-model="beta"  :min="0.1" :max="0.99" label="\beta" :decimals="2" />
        <SliderControl v-model="alpha" :min="0.1" :max="2.0"  label="\alpha" :decimals="2" />
        <SliderControl v-model="mBar"  :min="0.5" :max="4.0"  label="\bar{m}" :decimals="2" />
        <SliderControl v-model="nGrid" :min="10"  :max="80"   label="N_{\rm grid}" :step="5" :decimals="0" />

        <StepAnimator
          :state="animState"
          :iter="iter"
          :maxIter="maxIter"
          :error="lastError ?? undefined"
          :tolerance="tol"
          label="D(Ω) fixed-point iteration"
          @play="play"
          @pause="pause"
          @step="step"
          @reset="reset"
        />

        <div v-if="workerError" class="error-msg">Worker error: {{ workerError }}</div>

        <!-- Current set display -->
        <div v-if="currentLo !== null" class="set-display">
          <div class="set-row">
            <span class="set-key">Ω current</span>
            <span class="set-val mono">[{{ currentLo.toFixed(4) }}, {{ currentHi?.toFixed(4) ?? '—' }}]</span>
          </div>
          <div class="set-row">
            <span class="set-key">Width</span>
            <span class="set-val mono">{{ (currentHi !== null ? currentHi - currentLo : 0).toFixed(4) }}</span>
          </div>
          <div class="set-row">
            <span class="set-key">Error</span>
            <span class="set-val mono" :style="{ color: converged ? 'var(--recommit)' : 'var(--text)' }">
              {{ lastError !== null ? lastError.toExponential(3) : '—' }}
            </span>
          </div>
        </div>

        <!-- Roman regime presets — β/mBar from DYNASTY_FISCAL calibration -->
        <div class="presets">
          <h4 class="preset-title">Roman Era Presets</h4>
          <div class="preset-note">m̄ anchored to CIRC_V (20,513 M HS at AD 150) scaled by fineness</div>
          <button class="preset-btn" @click="() => { beta = 0.82; alpha = 0.45; mBar = 1.52; reset() }">
            Julio-Claudian β=0.82, m̄=1.52
          </button>
          <button class="preset-btn" @click="() => { beta = 0.72; alpha = 0.55; mBar = 1.37; reset() }">
            Nerva-Antonine β=0.72, m̄=1.37
          </button>
          <button class="preset-btn" @click="() => { beta = 0.50; alpha = 0.65; mBar = 0.88; reset() }">
            Severan β=0.50, m̄=0.88
          </button>
          <button class="preset-btn" @click="() => { beta = 0.22; alpha = 0.80; mBar = 0.17; reset() }">
            Crisis β=0.22, m̄=0.17
          </button>
          <button class="preset-btn" @click="() => { beta = 0.36; alpha = 0.70; mBar = 0.08; reset() }">
            Illyrian β=0.36, m̄=0.08
          </button>
        </div>
      </div>

      <!-- Chart + convergence -->
      <div class="chart-col">
        <h3 class="panel-title">Ω iteration history (value axis)</h3>
        <svg :width="W" :height="H" class="domega-svg">
          <g :transform="`translate(${m_.l},${m_.t})`">
            <!-- Grid -->
            <line v-for="t in yTicks" :key="t"
              :x1="0" :x2="iW" :y1="yScale(t)" :y2="yScale(t)"
              stroke="var(--border)" stroke-width="1" opacity="0.5" />

            <!-- History bars -->
            <rect v-for="(b, i) in historyBars" :key="i"
              :x="b.x" :y="b.yLo" :width="barWidth" :height="b.height"
              fill="var(--accent)" opacity="0.4"
            />

            <!-- Current interval highlight -->
            <rect v-if="curBar"
              :x="0" :y="curBar.y" :width="iW" :height="curBar.height"
              fill="var(--cyan)" opacity="0.12" />
            <line v-if="currentLo !== null"
              :x1="0" :x2="iW" :y1="yScale(currentLo)" :y2="yScale(currentLo)"
              stroke="var(--cyan)" stroke-width="1.5" stroke-dasharray="4 3" />
            <line v-if="currentHi !== null"
              :x1="0" :x2="iW" :y1="yScale(currentHi)" :y2="yScale(currentHi)"
              stroke="var(--cyan)" stroke-width="1.5" />

            <!-- Converged marker -->
            <text v-if="converged"
              :x="iW - 4" :y="12"
              text-anchor="end" font-size="11" font-weight="700" fill="var(--recommit)">
              ✓ Ω* converged
            </text>

            <!-- X axis -->
            <g :transform="`translate(0,${iH})`">
              <line :x1="0" :x2="iW" stroke="var(--border)" />
              <text v-for="t in xTicks" :key="t" :x="xScale(t)" y="16"
                text-anchor="middle" font-size="10" fill="var(--dim)">{{ t }}</text>
              <text :x="iW / 2" y="34" text-anchor="middle" font-size="11" fill="var(--muted)">Iteration</text>
            </g>

            <!-- Y axis -->
            <g>
              <line :x1="0" :x2="0" :y1="0" :y2="iH" stroke="var(--border)" />
              <text v-for="t in yTicks" :key="t" x="-8" :y="yScale(t) + 4"
                text-anchor="end" font-size="10" fill="var(--dim)">{{ t.toFixed(1) }}</text>
              <text x="-44" :y="iH / 2" text-anchor="middle" font-size="11" fill="var(--muted)"
                :transform="`rotate(-90, -44, ${iH/2})`">w (value)</text>
            </g>
          </g>
        </svg>

        <ConvergenceMonitor
          v-if="errors.length > 1"
          :errors="errors"
          :width="540"
          :height="110"
          :tolerance="tol"
          label="‖Ω_{n+1} − Ω_n‖ (sup)"
        />
      </div>
    </div>

    <!-- Dynasty Ω* comparison strip chart -->
    <div class="dynasty-omega-section">
      <h3 class="panel-title">Sustainable set Ω* by dynasty — D(Ω) iterated to convergence</h3>
      <p class="omega-note">Each bar shows [w_lo*, w_hi*] using dynasty-calibrated (β, α, m̄). Notice how the set collapses: the Julio-Claudian Ω* spans a large welfare range; by the Crisis, it has shrunk to near a point — no credible low-inflation plan survives.</p>
      <div class="omega-strip-wrap">
        <div v-for="d in dynastyOmegaData" :key="d.dynasty" class="omega-row">
          <div class="omega-label">
            <span class="omega-dynasty">{{ d.dynasty }}</span>
            <span class="omega-params mono">β={{ d.bd.toFixed(2) }} · α={{ d.ad.toFixed(2) }}</span>
          </div>
          <svg :width="OW" height="22" class="omega-bar-svg">
            <!-- track -->
            <rect x="0" y="3" :width="OW" height="16" fill="var(--card)" rx="2" />
            <!-- bar -->
            <rect
              :x="dynastyOmegaScale(d.omega.lo)"
              y="3"
              :width="Math.max(2, dynastyOmegaScale(d.omega.hi) - dynastyOmegaScale(d.omega.lo))"
              height="16"
              :fill="d.color" opacity="0.65" rx="1"
            />
            <!-- lo edge -->
            <line :x1="dynastyOmegaScale(d.omega.lo)" y1="2"
                  :x2="dynastyOmegaScale(d.omega.lo)" y2="20"
                  :stroke="d.color" stroke-width="1.5" />
            <!-- hi edge -->
            <line :x1="dynastyOmegaScale(d.omega.hi)" y1="2"
                  :x2="dynastyOmegaScale(d.omega.hi)" y2="20"
                  :stroke="d.color" stroke-width="1.5" />
          </svg>
          <div class="omega-vals mono" :style="{ color: d.color }">
            {{ d.omega.lo.toFixed(2) }} – {{ d.omega.hi.toFixed(2) }}
          </div>
        </div>
        <!-- X axis -->
        <div class="omega-row">
          <div class="omega-label" />
          <svg :width="OW" height="22" class="omega-bar-svg">
            <line x1="0" :x2="OW" y1="1" y2="1" stroke="var(--border)" />
            <g v-for="t in omegaXTicks" :key="t.value">
              <line :x1="t.x" :x2="t.x" y1="1" y2="5" stroke="var(--border)" />
              <text :x="t.x" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t.value.toFixed(0) }}</text>
            </g>
            <text :x="OW / 2" y="22" text-anchor="middle" font-size="9" fill="var(--muted)">w  (lifetime welfare value)</text>
          </svg>
          <div class="omega-vals" />
        </div>
      </div>
    </div>

    <!-- Equation cards -->
    <div class="eq-grid">
      <EquationCard
        :latex="'D(\\Omega) = \\{ w \\in \\mathbb{R} : \\exists\\, (m, w\') \\text{ s.t. } w = u(m) + \\beta w\', \\; w\' \\in \\Omega, \\; \\text{IC holds} \\}'"
        tag="3.1" label="D(Ω) Operator"
        purpose="Maps a set of continuation values Ω to the set of today's values that can be credibly supported."
        intuition="The incentive constraint (IC) prevents the government from exploiting private sector expectations. Only policies that are self-enforcing given Ω survive."
        :notation="'w — today\'s promised welfare (present value of utility); w\' — next-period continuation value; u(m) — period utility from money balances m; β — government patience; IC — incentive compatibility (no profitable one-shot deviation)'"
      />
      <EquationCard
        :latex="'\\Omega^* = \\bigcap_{n=0}^{\\infty} D^n(\\Omega_0)'"
        tag="3.2" label="SPE Fixed Point"
        purpose="The largest SPE set Ω* is obtained by iterating D to convergence from any sufficiently large initial set Ω₀."
        intuition="D is a contraction on compact convex sets. Starting from a generous Ω₀, successive application shrinks the set until it stabilises at Ω*."
        color="var(--cyan)"
        :highlight="converged"
        :notation="'\\Omega_0 — initial large set (e.g. all finite values); D^n — D applied n times; \\Omega^* — largest credible equilibrium set'"
      />
      <EquationCard
        :latex="'w \\geq V_{\\rm dev}(\\theta) \\equiv \\max_{h_0} \\left[ u(h_0,m) + \\beta\\, w_{\\rm worst} \\right]'"
        tag="3.3" label="Incentive Constraint (IC)"
        purpose="The government must prefer staying inside the credible equilibrium to deviating optimally today and receiving the worst continuation value tomorrow."
        intuition="If this fails, the government would cheat — inflate above the promised rate — destroying credibility. The IC is what makes Ω* smaller than the full feasibility set."
        color="var(--erosion)"
        :notation="'V_{\\rm dev} — payoff from one-shot deviation; h_0 — deviation debasement rate chosen by govt; w_{\\rm worst} — worst SPE continuation (punishment phase); m — current money stock'"
      />
      <EquationCard
        :latex="'\\theta = u^{\\prime}(c) \\cdot (m + x), \\quad x = m(h-1)'"
        tag="3.4" label="State Variable θ"
        purpose="θ is the promised marginal utility of money times the tax base — it indexes which competitive equilibrium the economy is in."
        intuition="Higher θ means higher inflation expectations. The government\'s promise is to deliver a continuation that keeps θ in Ω*. When θ rises beyond Ω*, no credible plan exists."
        color="var(--yellow)"
        :notation="'\\theta — inflation-expectation index (state var); u^{\\prime}(c) — marginal utility of consumption; m — real balances; x = m(h-1) — seigniorage tax base; h — debasement rate (h>1 = inflation)'"
      />
    </div>
  </div>
</template>

<style scoped>
.sim-eq-hero { border-left: 3px solid var(--accent); padding: 8px 20px 14px; margin-bottom: 24px; }
.sim-eq-label { font-size: 10px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.08em; color: var(--accent); display: block; margin-bottom: 10px; }
.sim-eq-body { text-align: center; overflow-x: auto; }
.hero-meta { margin-top: 16px; padding-top: 12px; border-top: 1px solid var(--border); display: flex; flex-direction: column; gap: 5px; }
.hmr-row { display: flex; gap: 10px; align-items: baseline; font-size: 12px; line-height: 1.55; }
.hmr-tag { font-size: 9px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.07em; color: var(--muted); min-width: 62px; padding-top: 2px; flex-shrink: 0; }
.hmr-body { color: var(--text); }
.hmr-body.notation { color: var(--dim); font-size: 11px; }
.chapter { max-width: 1100px; }
.ch-title { font-size: 22px; font-weight: 700; color: var(--text); margin-bottom: 6px; letter-spacing: -0.02em; }
.panel-title { font-size: 12px; font-weight: 700; color: var(--muted); text-transform: uppercase; letter-spacing: 0.06em; margin-bottom: 12px; }

.two-col { display: grid; grid-template-columns: 300px 1fr; gap: 24px; margin-bottom: 32px; align-items: start; }
.controls-panel { display: flex; flex-direction: column; gap: 14px; background: var(--panel); border: 1px solid var(--border); border-radius: var(--radius); padding: 16px; }
.chart-col { display: flex; flex-direction: column; gap: 12px; }

.error-msg { font-size: 11px; color: var(--collapse); background: color-mix(in srgb, var(--collapse) 10%, transparent); border-radius: 4px; padding: 6px 10px; }

.set-display { background: var(--card); border: 1px solid var(--border); border-radius: var(--radius); padding: 10px 12px; display: flex; flex-direction: column; gap: 5px; }
.set-row { display: flex; align-items: baseline; gap: 10px; font-size: 12px; }
.set-key { color: var(--muted); width: 56px; flex-shrink: 0; }
.set-val { color: var(--text); }

.presets { display: flex; flex-direction: column; gap: 6px; }
.preset-title { font-size: 11px; font-weight: 600; color: var(--dim); text-transform: uppercase; letter-spacing: 0.04em; margin-bottom: 4px; }
.preset-btn { background: var(--card); border: 1px solid var(--border); color: var(--text); border-radius: 4px; padding: 5px 10px; font-size: 11px; cursor: pointer; text-align: left; transition: background 0.15s, border-color 0.15s; }
.preset-btn:hover { background: var(--highlight); border-color: var(--accent); }

.domega-svg { display: block; }
.eq-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 12px; }
@media (max-width: 700px) { .two-col { grid-template-columns: 1fr; } .eq-grid { grid-template-columns: 1fr; } }

.dynasty-omega-section { margin-bottom: 24px; }
.omega-note { font-size: 11px; color: var(--dim); font-style: italic; margin-bottom: 14px; line-height: 1.5; max-width: 700px; }
.omega-strip-wrap { max-width: 720px; display: flex; flex-direction: column; gap: 6px; }
.omega-row { display: flex; align-items: center; gap: 12px; }
.omega-label { width: 148px; flex-shrink: 0; }
.omega-dynasty { display: block; font-size: 11px; font-weight: 600; color: var(--text); }
.omega-params { font-size: 9px; color: var(--dim); }
.omega-bar-svg { display: block; flex-shrink: 0; }
.omega-vals { width: 100px; flex-shrink: 0; font-size: 9px; text-align: right; }
</style>
