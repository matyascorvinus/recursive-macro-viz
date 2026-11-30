<script setup lang="ts">
/**
 * Chapter 11: Fiscal Policies in a Growth Model
 * Visualizations:
 *   1. Shooting Algorithm — saddle path in (k, c) phase diagram with capital tax (flagship)
 *   2. Term Structure — yield curves under Markov fiscal shocks (high-g vs low-g states)
 */

import { ref, computed, onUnmounted } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import StepAnimator from '@/components/StepAnimator.vue'
import { useAnimation } from '@/composables/useAnimation'
import { colors } from '@/theme/anthropic'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'

// ═══════════════════════════════════════════════════════════════
// PARAMETERS
// ═══════════════════════════════════════════════════════════════

const alpha = ref(0.33)
const beta  = ref(0.96)
const delta = ref(0.08)
const sigma = ref(1.50)
const tauK  = ref(0.20)
const g     = ref(0.10)

// ═══════════════════════════════════════════════════════════════
// SECTION 1: SHOOTING ALGORITHM — PHASE DIAGRAM
// ═══════════════════════════════════════════════════════════════

// Book (11.2.5): capital is taxed on rentals net of a depreciation allowance,
// so the household's gross after-tax return is 1 + (1-τ_k)(f'(k) - δ).
// Euler: c_{t+1} = c_t * [β((1-τ_k)(α k_t^{α-1} - δ) + 1)]^{1/σ}
// Resource: k' = (1-δ)k + k^α - c - g  (τ_k is a wedge in the Euler only)

function fProd(k: number, a: number): number {
  return Math.pow(Math.max(k, 1e-9), a)
}
function fPrime(k: number, a: number): number {
  return a * Math.pow(Math.max(k, 1e-9), a - 1)
}

// Steady state: solve simultaneously
//   (11.6.7): δ + ρ/(1-τ_k) = f'(k) = α k^{α-1},  ρ = 1/β - 1
//   →  k* = [α(1-τ_k) / (ρ + δ(1-τ_k))]^{1/(1-α)}
//   k^α - δk - g = c  (resource balance at steady state)
const kSS = computed(() => {
  const rho = 1 / beta.value - 1
  const omt = 1 - tauK.value
  return Math.pow((alpha.value * omt) / (rho + delta.value * omt), 1 / (1 - alpha.value))
})
const cSS = computed(() => Math.max(fProd(kSS.value, alpha.value) - delta.value * kSS.value - g.value, 0.001))

// System dynamics
function stepSystem(k: number, c: number, a: number, b: number, d: number, s: number, tk: number, gv: number): [number, number] {
  const rk = fPrime(k, a)
  const euler = Math.pow(b * ((1 - tk) * (rk - d) + 1), 1 / s)
  const kp = (1 - d) * k + fProd(k, a) - c - gv
  const cp = c * euler
  return [Math.max(kp, 1e-9), Math.max(cp, 1e-9)]
}

// Shooting: try N different c0 values, integrate forward T steps, see which converges
const N_GUESSES = 7
const T_SIM = 40
const kMax = computed(() => Math.max(kSS.value * 2.5, 0.5))
const cMax = computed(() => Math.max(cSS.value * 2.5, 0.2))

function shootPath(c0: number): Array<[number, number]> {
  const a = alpha.value, b = beta.value, d = delta.value, s = sigma.value, tk = tauK.value, gv = g.value
  const path: Array<[number, number]> = [[kSS.value * 0.3, c0]]
  let k = kSS.value * 0.3, c = c0
  for (let t = 0; t < T_SIM; t++) {
    const [kp, cp] = stepSystem(k, c, a, b, d, s, tk, gv)
    if (!isFinite(kp) || !isFinite(cp) || kp > kMax.value * 1.5 || cp > cMax.value * 2) break
    path.push([kp, cp])
    k = kp; c = cp
  }
  return path
}

// Generate c0 guesses around cSS
const guesses = computed(() => {
  const base = cSS.value
  return Array.from({ length: N_GUESSES }, (_, i) => base * (0.3 + i * 0.25))
})

// Classify: above, on, or below saddle path
function classifyGuess(c0: number): 'above' | 'saddle' | 'below' {
  const path = shootPath(c0)
  const last = path[path.length - 1]
  const kv = kSS.value
  // If k diverges far from kSS, classify as divergent
  if (last[0] > kv * 1.8) return 'above'
  if (last[0] < kv * 0.2 || last[1] < 0.001) return 'below'
  return 'saddle'
}

// SVG layout
const phMargin = { top: 28, right: 24, bottom: 52, left: 60 }
const phW = 480, phH = 400
const phIW = phW - phMargin.left - phMargin.right
const phIH = phH - phMargin.top  - phMargin.bottom

const xScP = computed(() => d3.scaleLinear([0, kMax.value], [0, phIW]))
const yScP = computed(() => d3.scaleLinear([0, cMax.value], [phIH, 0]))
const xTicksP = computed(() => xScP.value.ticks(5))
const yTicksP = computed(() => yScP.value.ticks(5))

function pathToSvg(pts: Array<[number, number]>): string {
  return pts.map(([k, c], i) =>
    `${i === 0 ? 'M' : 'L'}${xScP.value(Math.min(k, kMax.value))},${yScP.value(Math.min(c, cMax.value))}`
  ).join(' ')
}

// Nullcline k̇ = 0: c = f(k) - δk - g
const kDotZeroPath = computed(() => {
  const N = 100
  const pts: string[] = []
  for (let i = 1; i <= N; i++) {
    const k = (i / N) * kMax.value * 0.98
    const c = fProd(k, alpha.value) - delta.value * k - g.value
    if (c < 0 || c > cMax.value) continue
    pts.push(`${pts.length === 0 ? 'M' : 'L'}${xScP.value(k)},${yScP.value(c)}`)
  }
  return pts.join(' ')
})

// Nullcline ċ = 0: vertical line at k_ss
const cDotZeroX = computed(() => xScP.value(Math.min(kSS.value, kMax.value * 0.99)))

// Shooting animation
const MAX_ITER = N_GUESSES

const anim = useAnimation({
  maxIter: MAX_ITER,
  frameMs: 400,
  onStep: () => { /* iter tracked by composable */ },
})

onUnmounted(() => anim.reset())

const shownGuesses = computed(() => guesses.value.slice(0, anim.iter.value))

const kSSX = computed(() => xScP.value(Math.min(kSS.value, kMax.value * 0.99)))
const cSSY = computed(() => yScP.value(Math.min(cSS.value, cMax.value * 0.99)))

// Guess colors
const guessColors = [colors.muted, colors.dim, colors.cyan, colors.yellow, colors.accent, colors.dim, colors.muted]

// ═══════════════════════════════════════════════════════════════
// SECTION 2: TERM STRUCTURE
// ═══════════════════════════════════════════════════════════════

const betaTS  = ref(0.96)
const sigmaTS = ref(1.50)
const gHi     = ref(0.25)
const gLo     = ref(0.10)
const pHiHi   = ref(0.80)

// Markov transition: P = [[p, 1-p],[1-p, p]] symmetric for simplicity
const pLoHi = computed(() => 1 - pHiHi.value)
const pHiLo = computed(() => 1 - pHiHi.value)
const pLoLo = computed(() => pHiHi.value)

// Steady-state capital for each g state (same α, β, δ, σ, τ_k=0 for term structure)
function kSSForG(gv: number): number {
  const rhs = (1 / betaTS.value - 1 + delta.value) / alpha.value
  const kv = Math.pow(rhs, 1 / (alpha.value - 1))
  // consumption at steady state
  return Math.max(fProd(kv, alpha.value) - delta.value * kv - gv, 0.001)
}

const cHi = computed(() => kSSForG(gHi.value))
const cLo = computed(() => kSSForG(gLo.value))

// Zero-coupon bond price q_n = β^n * E[u'(c_{t+n})/u'(c_t)]
// In each steady state, c is constant, so q_n = β^n (flat)
// With Markov shocks: compute iteratively using state-dependent prices
// State 0 = hi-g, state 1 = lo-g
// q_n(s) = β * Σ_s' P(s'|s) * [c(s)/c(s')]^σ * q_{n-1}(s')
// Yield: y_n = -log(q_n) / n

const MAX_MAT = 20
function computeYieldCurve(startHi: boolean): number[] {
  const b = betaTS.value, s = sigmaTS.value
  const ch = Math.max(cHi.value, 0.001)
  const cl = Math.max(cLo.value, 0.001)
  const P = [[pHiHi.value, pHiLo.value], [pLoHi.value, pLoLo.value]]
  // q[n][s]: bond price for maturity n in state s (0=hi, 1=lo)
  let q = [1.0, 1.0]  // q_0 = 1
  const yields: number[] = []
  const c = [ch, cl]
  for (let n = 1; n <= MAX_MAT; n++) {
    const qNew = [0.0, 0.0]
    for (let si = 0; si < 2; si++) {
      for (let sj = 0; sj < 2; sj++) {
        qNew[si] += b * P[si][sj] * Math.pow(c[si] / c[sj], s) * q[sj]
      }
    }
    q = qNew
    const qn = startHi ? q[0] : q[1]
    const logQ = -Math.log(Math.max(qn, 1e-12)) / n
    yields.push(logQ * 100)  // in percent
  }
  return yields
}

const yieldsHi = computed(() => computeYieldCurve(true))
const yieldsLo = computed(() => computeYieldCurve(false))

const tsW = 420, tsH = 280
const tsMargin = { top: 20, right: 24, bottom: 48, left: 60 }
const tsIW = tsW - tsMargin.left - tsMargin.right
const tsIH = tsH - tsMargin.top  - tsMargin.bottom

const tsYMin = computed(() => Math.min(...yieldsHi.value, ...yieldsLo.value) * 0.9)
const tsYMax = computed(() => Math.max(...yieldsHi.value, ...yieldsLo.value) * 1.1)

const tsXSc = computed(() => d3.scaleLinear([1, MAX_MAT], [0, tsIW]))
const tsYSc = computed(() => d3.scaleLinear([tsYMin.value, tsYMax.value], [tsIH, 0]))
const tsXTicks = computed(() => [1, 5, 10, 15, 20])
const tsYTicks = computed(() => tsYSc.value.ticks(5))

function yieldPath(ys: number[]): string {
  return ys.map((y, i) =>
    `${i === 0 ? 'M' : 'L'}${tsXSc.value(i + 1)},${tsYSc.value(y)}`
  ).join(' ')
}

const pathHi = computed(() => yieldPath(yieldsHi.value))
const pathLo = computed(() => yieldPath(yieldsLo.value))
</script>

<template>
  <div class="chapter-page">
    <header class="ch-header">
      <div class="ch-num mono">Chapter 11</div>
      <h1 class="ch-title">Fiscal Policies in a Growth Model</h1>
      <p class="ch-subtitle">Capital taxation, shooting algorithm, saddle paths, term structure of interest rates</p>
    </header>

    <ChapterIntro
      overview="Chapter 11 embeds fiscal policy in growth models. It studies how government spending, taxation, and debt affect the steady-state capital stock and the transition path. Key results include the growth effects of capital income taxes, the optimal tax on capital (Chamley-Judd zero in the long run), and how debt dynamics constrain fiscal space."
      :keyIdeas="[
        'A capital income tax τ_k drives a wedge in the Euler equation: u\'(c_t) = β(1 + (1-τ_k)r_{t+1})u\'(c_{t+1}). Higher τ_k lowers the after-tax return, reducing saving and the long-run capital stock.',
        'The Chamley-Judd result: the optimal long-run capital tax is zero. Taxing capital income is equivalent to taxing future consumption at an ever-growing rate — an infinite effective tax rate on distant consumption.',
        'Labor income taxes distort labor supply but not the intertemporal margin directly. In models with endogenous labor, optimal tax design balances these margins according to inverse-elasticity rules (Ramsey taxation).',
        'Debt dynamics: the government budget constraint g_t + r_t b_t = τ_t + (b_{t+1} - b_t). Sustainable debt requires primary surpluses when r > g; when r < g (dynamic inefficiency), the government can run Ponzi schemes — a controversial possibility in OLG economies.'
      ]"
    />

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 1: SHOOTING ALGORITHM                             -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">
        Capital Tax &amp; Saddle Path: Shooting Algorithm
        <span class="section-badge">FLAGSHIP VISUALIZATION</span>
      </h2>
      <p class="section-desc">
        A capital income tax τ<sub>k</sub> drives a wedge in the Euler equation, shifting the steady state.
        The saddle path is found by the shooting algorithm: try different c<sub>0</sub> values and integrate
        forward — paths above diverge upward, paths below diverge to zero. Hit play to reveal each guess.
      </p>

      <div class="eq-grid">
        <EquationCard
          latex="\sum_{t=0}^{\infty} \beta^t U(c_t, 1-n_t), \quad \beta \in (0,1)"
          label="11.2.1 — Household objective"
          tag="11.2.1"
          description="Representative household over consumption and leisure; no uncertainty"
          purpose="The household maximizes discounted utility over consumption and leisure in a production economy."
          intuition="Including labor supply n_t makes this richer than the Ramsey model: taxes on labor income distort the leisure-consumption margin, and taxes on capital distort the intertemporal margin. Optimal fiscal policy must balance both."
          notation="β — discount factor; U(c,1-n) — utility over consumption and leisure; c_t — consumption; n_t — labor supply; 1-n_t — leisure"
        />
        <EquationCard
          latex="\eta_{t+1} = \delta + \frac{r_{t+1}}{1-\tau_{k,t+1}}"
          label="11.5.5 — User cost of capital"
          tag="11.5.5"
          description="Capital tax τ_k drives a wedge between pre-tax return and required return; shifts steady-state k*"
          :color="colors.cyan"
          purpose="Defines the required pre-tax return on capital, which includes the capital income tax τ_k and depreciation."
          intuition="Because the tax falls on rentals net of the depreciation allowance, the after-tax net return on capital is (1−τ_k)(η−δ), and no-arbitrage with bonds sets it equal to r. Solving gives η = δ + r/(1−τ_k): depreciation is passed through untaxed, while the net return must be grossed up by 1/(1−τ_k). A higher τ_k raises the required rental rate and so lowers the equilibrium capital stock."
          notation="η_{t+1} — user cost of capital (gross rental rate); δ — depreciation rate; r_{t+1} — net one-period real interest rate r_{t,t+1}; τ_{k,t+1} — capital income tax rate, levied on rentals net of the depreciation allowance δk"
        />
        <EquationCard
          latex="r_{0,t} = t^{-1}(r_{0,1} + r_{1,2} + \cdots + r_{t-1,t})"
          label="11.3.2 — Term structure"
          tag="11.3.2"
          description="Long rate = average of expected short rates — the Expectations Hypothesis embedded in equilibrium prices"
          purpose="Defines the t-period yield to maturity on a zero-coupon bond and shows that it is the average of the one-period rates along the equilibrium path."
          intuition="Since q_t = q_0 exp(−r_{0,1}) ⋯ exp(−r_{t−1,t}), and the t-period yield is defined by q_t/q_0 = exp(−t r_{0,t}), the long rate is just the mean of the short rates over the life of the loan. In this perfect-foresight economy the expectations theory holds exactly, with no term premia. A fiscal change announced for the future, such as a later rise in g or τ_k, shifts future short rates and so tilts today's yield curve before anything real happens."
          notation="r_{0,t} — net t-period yield at time 0 on a zero-coupon bond maturing at t; r_{s,s+1} — net one-period interest rate between s and s+1; t — maturity"
          :color="colors.yellow"
        />
      </div>

      <div class="eq-row">
        <EquationCard
          :latex="'\\dfrac{c_{t+1}}{c_t} = \\Bigl[\\beta\\bigl(1 + (1-\\tau_k)(\\alpha k_{t+1}^{\\alpha-1} - \\delta)\\bigr)\\Bigr]^{1/\\sigma}'"
          label="Euler with capital tax"
          purpose="The consumption growth equation when capital income is taxed as in (11.2.5): only the after-tax return net of depreciation drives intertemporal substitution."
          intuition="The government taxes rentals net of a depreciation allowance δk, so the gross after-tax return on a unit saved is 1 + (1−τ_k)(f′(k) − δ). A lower after-tax return makes households save less and consume more today — the tax drives a wedge in the Euler equation. (The simulation evaluates the return at the current k_t, a one-period-timing simplification of the shooting system.)"
          notation="c_{t+1}/c_t — consumption growth; β — discount factor; τ_k — capital income tax on rentals net of depreciation; α — capital share; k_{t+1} — capital; δ — depreciation; σ — CRRA coefficient (1/σ is the IES)"
        />
        <EquationCard
          :latex="'k_{t+1} = (1-\\delta)k_t + k_t^\\alpha - c_t - g'"
          label="Resource constraint"
          :color="colors.cyan"
          purpose="The economy-wide goods market clearing condition: output must equal consumption plus investment plus government spending."
          intuition="Every unit of output is either consumed privately, consumed publicly (government), or invested. Fiscal policy choices that raise g crowd out private consumption and investment — the 'crowding out' effect captured by this equation."
          notation="k_{t+1} — next-period capital; δ — depreciation; k_t — current capital; α — capital share; c_t — private consumption; g — government spending"
        />
        <EquationCard
          :latex="'\\delta + \\dfrac{\\rho}{1-\\tau_k} = \\alpha k^{*\\,\\alpha-1} \\;\\Rightarrow\\; k^* = \\Bigl[\\tfrac{\\alpha(1-\\tau_k)}{\\rho + \\delta(1-\\tau_k)}\\Bigr]^{1/(1-\\alpha)}'"
          label="11.6.7 — Steady-state capital"
          tag="11.6.7"
          :highlight="true"
          :color="colors.yellow"
          description="Higher τ_k → lower k*"
          purpose="Book steady state (11.6.7) with Cobb-Douglas f(k) = k^α: setting c_{t+1} = c_t forces the after-tax net return (1 − τ_k)(f′(k) − δ) to equal the rate of time preference ρ."
          intuition="Households hold capital in a steady state only if the after-tax return net of depreciation equals ρ = 1/β − 1. Because depreciation is deductible, the tax grosses up only ρ, not δ: f′(k) = δ + ρ/(1 − τ_k). A higher τ_k raises the required marginal product and so lowers k*, but by less than if gross rentals were taxed. Neither σ nor g enters: with inelastic labour, government spending crowds out consumption in the steady state, not capital."
          notation="k^* — steady-state capital; \rho — rate of time preference, 1/β − 1; \tau_k — capital income tax on rentals net of depreciation; \alpha — capital share; \beta — discount factor; \delta — depreciation rate"
        />
      </div>

      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="alpha" :min="0.20" :max="0.50" :step="0.01" label="\alpha" />
          <SliderControl v-model="beta"  :min="0.85" :max="0.99" :step="0.01" label="\beta" />
          <SliderControl v-model="delta" :min="0.02" :max="0.15" :step="0.01" label="\delta" />
          <SliderControl v-model="sigma" :min="0.50" :max="4.00" :step="0.10" label="\sigma" />
          <SliderControl v-model="tauK"  :min="0.00" :max="0.50" :step="0.02" label="\tau_k" />
          <SliderControl v-model="g"     :min="0.00" :max="0.30" :step="0.01" label="g" />
        </div>

        <div class="stats-col">
          <div class="stat-card">
            <div class="stat-label">Steady-state k*</div>
            <div class="stat-val" :style="{ color: colors.accent }">{{ kSS.toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Steady-state c*</div>
            <div class="stat-val" :style="{ color: colors.cyan }">{{ cSS.toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">After-tax net return (1-τ_k)(αk^{α-1}-δ) = ρ</div>
            <div class="stat-val" :style="{ color: colors.yellow }">
              {{ ((1 - tauK) * (alpha * Math.pow(Math.max(kSS, 0.001), alpha - 1) - delta)).toFixed(4) }}
            </div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Guesses shown</div>
            <div class="stat-val" :style="{ color: colors.muted }">{{ anim.iter.value }} / {{ MAX_ITER }}</div>
          </div>
        </div>
      </div>

      <StepAnimator
        :state="anim.state.value"
        :iter="anim.iter.value"
        :max-iter="MAX_ITER"
        @play="anim.play"
        @pause="anim.pause"
        @step="anim.step"
        @reset="anim.reset"
      />

      <div class="chart-center">
        <svg viewBox="0 0 480 400" style="width:100%;height:auto;overflow:visible">
          <g :transform="`translate(${phMargin.left},${phMargin.top})`">
            <!-- Grid -->
            <line v-for="t in xTicksP" :key="'px'+t"
              :x1="xScP(t)" y1="0" :x2="xScP(t)" :y2="phIH"
              stroke="#2a2a2a" stroke-width="0.8" />
            <line v-for="t in yTicksP" :key="'py'+t"
              x1="0" :y1="yScP(t)" :x2="phIW" :y2="yScP(t)"
              stroke="#2a2a2a" stroke-width="0.8" />

            <!-- Nullcline k̇=0: c = f(k) - δk - g -->
            <path :d="kDotZeroPath" fill="none" :stroke="colors.muted" stroke-width="1.5" stroke-dasharray="5,3" />

            <!-- Nullcline ċ=0: vertical at k_ss -->
            <line :x1="cDotZeroX" y1="0" :x2="cDotZeroX" :y2="phIH"
              :stroke="colors.dim" stroke-width="1.5" stroke-dasharray="5,3" />

            <!-- Shooting paths -->
            <path
              v-for="(c0, gi) in shownGuesses"
              :key="'g'+gi"
              :d="pathToSvg(shootPath(c0))"
              fill="none"
              :stroke="gi === Math.floor(N_GUESSES / 2) ? colors.accent : guessColors[gi]"
              :stroke-width="gi === Math.floor(N_GUESSES / 2) ? 2.5 : 1.2"
              :stroke-dasharray="gi === Math.floor(N_GUESSES / 2) ? 'none' : '4,4'"
              stroke-opacity="0.8"
            />

            <!-- Steady-state point -->
            <circle :cx="kSSX" :cy="cSSY" r="7" :fill="colors.yellow" stroke="#0d0d0d" stroke-width="2" />
            <text :x="kSSX + 10" :y="cSSY - 10" fill="#e0e0e0" font-size="11" font-family="monospace">
              SS ({{ kSS.toFixed(2) }}, {{ cSS.toFixed(2) }})
            </text>

            <!-- Axes -->
            <line x1="0" :y1="phIH" :x2="phIW" :y2="phIH" stroke="#888" stroke-width="1.5" />
            <line x1="0" y1="0" x2="0" :y2="phIH" stroke="#888" stroke-width="1.5" />
            <g v-for="t in xTicksP" :key="'pxl'+t" :transform="`translate(${xScP(t)},${phIH})`">
              <line y2="5" stroke="#888" />
              <text y="18" text-anchor="middle" fill="#999" font-size="11">{{ t.toFixed(2) }}</text>
            </g>
            <g v-for="t in yTicksP" :key="'pyl'+t" :transform="`translate(0,${yScP(t)})`">
              <line x2="-5" stroke="#888" />
              <text x="-10" dy="4" text-anchor="end" fill="#999" font-size="11">{{ t.toFixed(2) }}</text>
            </g>
            <text :x="phIW/2" :y="phIH + 42" text-anchor="middle" fill="#bbb" font-size="13">k (capital)</text>
            <text :x="-42" :y="phIH/2" text-anchor="middle" fill="#bbb" font-size="13" :transform="`rotate(-90,-42,${phIH/2})`">c (consumption)</text>

            <!-- Legend -->
            <g transform="translate(10,8)">
              <line x1="0" y1="8" x2="22" y2="8" :stroke="colors.muted" stroke-width="1.5" stroke-dasharray="5,3" />
              <text x="26" y="12" fill="#bbb" font-size="10">ċ=0 or k̇=0 nullclines</text>
              <line x1="0" y1="22" x2="22" y2="22" :stroke="colors.accent" stroke-width="2.5" />
              <text x="26" y="26" fill="#bbb" font-size="10">Saddle path guess</text>
              <line x1="0" y1="36" x2="22" y2="36" :stroke="colors.dim" stroke-width="1.2" stroke-dasharray="4,4" />
              <text x="26" y="40" fill="#bbb" font-size="10">Diverging paths</text>
            </g>
          </g>
        </svg>
      </div>
    </section>

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 2: TERM STRUCTURE                                 -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Term Structure of Interest Rates under Fiscal Shocks</h2>
      <p class="section-desc">
        Zero-coupon bond yields y<sub>n</sub> = −log(q<sub>n</sub>)/n depend on expected consumption
        growth paths. Under Markov fiscal shocks (high-g recession vs low-g boom),
        the yield curve tilts differently: higher government spending today → lower consumption today → consumption expected to recover → the ratio (c<sub>t</sub>/c<sub>t+1</sub>)<sup>σ</sup> falls → lower bond prices (higher short yields).
      </p>

      <div class="eq-row">
        <EquationCard
          :latex="'q_n(s) = \\beta \\sum_{s\'} P(s\'|s)\\left(\\frac{c(s)}{c(s\')}\\right)^\\sigma q_{n-1}(s\')'"
          label="Recursive bond pricing"
          purpose="Prices an n-period zero-coupon bond by backward induction: today it is a claim to an (n−1)-period bond next period, valued with the stochastic discount factor."
          intuition="With CRRA utility the one-period discount factor is β(c(s')/c(s))^{−σ}, starting from q_0 = 1. In the high-g state consumption is temporarily low and is expected to recover, so (c(s)/c(s'))^σ < 1, bond prices are low, and short yields are high. As the Markov state is expected to revert, the high-g curve slopes down and the low-g curve slopes up. A larger σ makes households less willing to substitute over time, which magnifies the gap between the two curves."
          notation="q_n(s) — price in state s of one unit of consumption delivered n periods ahead; \beta — discount factor; P(s'|s) — transition probability of the fiscal state; c(s) — consumption in state s; \sigma — CRRA coefficient; q_{n-1}(s') — next-period price of the remaining (n−1)-period bond"
        />
        <EquationCard
          :latex="'y_n = -\\dfrac{\\log q_n}{n}'"
          label="Zero-coupon yield"
          :highlight="true"
          :color="colors.accent"
          purpose="Converts the n-period bond price into a per-period continuously compounded yield, the quantity plotted on the yield curve."
          intuition="Since q_n = exp(−n y_n), the yield is the average per-period discount rate, the stochastic counterpart of the averaging formula (11.3.2). Short maturities reflect the current fiscal state. At long maturities the Markov chain forgets where it started, so both curves converge to the same long rate, which here is −log β because consumption has no trend."
          notation="y_n — n-period zero-coupon yield; q_n — price of an n-period zero-coupon bond; n — maturity in periods"
        />
      </div>

      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="betaTS"  :min="0.85" :max="0.99" :step="0.01" label="\beta" />
          <SliderControl v-model="sigmaTS" :min="0.50" :max="4.00" :step="0.10" label="\sigma" />
          <SliderControl v-model="gHi"     :min="0.10" :max="0.40" :step="0.02" label="g_{\text{hi}}" />
          <SliderControl v-model="gLo"     :min="0.02" :max="0.20" :step="0.02" label="g_{\text{lo}}" />
          <SliderControl v-model="pHiHi"   :min="0.50" :max="0.99" :step="0.01" label="P(\text{hi}|\text{hi})" />
        </div>

        <div class="stats-col">
          <div class="stat-card">
            <div class="stat-label">c (high-g state)</div>
            <div class="stat-val" :style="{ color: colors.magenta }">{{ cHi.toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">c (low-g state)</div>
            <div class="stat-val" :style="{ color: colors.cyan }">{{ cLo.toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">y₁ high-g / low-g (%)</div>
            <div class="stat-val" :style="{ color: colors.accent }">
              {{ yieldsHi[0]?.toFixed(2) }} / {{ yieldsLo[0]?.toFixed(2) }}
            </div>
          </div>
          <div class="stat-card">
            <div class="stat-label">y₂₀ high-g / low-g (%)</div>
            <div class="stat-val" :style="{ color: colors.yellow }">
              {{ yieldsHi[19]?.toFixed(2) }} / {{ yieldsLo[19]?.toFixed(2) }}
            </div>
          </div>
        </div>
      </div>

      <div class="chart-center">
        <svg viewBox="0 0 420 280" style="width:100%;height:auto;overflow:visible">
          <g :transform="`translate(${tsMargin.left},${tsMargin.top})`">
            <!-- Grid -->
            <line v-for="t in tsXTicks" :key="'tx'+t"
              :x1="tsXSc(t)" y1="0" :x2="tsXSc(t)" :y2="tsIH"
              stroke="#2a2a2a" stroke-width="0.8" />
            <line v-for="t in tsYTicks" :key="'ty'+t"
              x1="0" :y1="tsYSc(t)" :x2="tsIW" :y2="tsYSc(t)"
              stroke="#2a2a2a" stroke-width="0.8" />

            <!-- High-g yield curve -->
            <path :d="pathHi" fill="none" :stroke="colors.magenta" stroke-width="2.5" />
            <!-- Low-g yield curve -->
            <path :d="pathLo" fill="none" :stroke="colors.cyan" stroke-width="2.5" />

            <!-- Dots at each maturity -->
            <circle v-for="(y, i) in yieldsHi" :key="'dh'+i"
              :cx="tsXSc(i + 1)" :cy="tsYSc(y)" r="3"
              :fill="colors.magenta" stroke="#0d0d0d" stroke-width="1" />
            <circle v-for="(y, i) in yieldsLo" :key="'dl'+i"
              :cx="tsXSc(i + 1)" :cy="tsYSc(y)" r="3"
              :fill="colors.cyan" stroke="#0d0d0d" stroke-width="1" />

            <!-- Axes -->
            <line x1="0" :y1="tsIH" :x2="tsIW" :y2="tsIH" stroke="#888" stroke-width="1.5" />
            <line x1="0" y1="0" x2="0" :y2="tsIH" stroke="#888" stroke-width="1.5" />
            <g v-for="t in tsXTicks" :key="'txl'+t" :transform="`translate(${tsXSc(t)},${tsIH})`">
              <line y2="5" stroke="#888" />
              <text y="18" text-anchor="middle" fill="#999" font-size="11">{{ t }}</text>
            </g>
            <g v-for="t in tsYTicks" :key="'tyl'+t" :transform="`translate(0,${tsYSc(t)})`">
              <line x2="-5" stroke="#888" />
              <text x="-10" dy="4" text-anchor="end" fill="#999" font-size="11">{{ t.toFixed(2) }}</text>
            </g>
            <text :x="tsIW/2" :y="tsIH + 40" text-anchor="middle" fill="#bbb" font-size="13">Maturity (periods)</text>
            <text :x="-42" :y="tsIH/2" text-anchor="middle" fill="#bbb" font-size="13" :transform="`rotate(-90,-42,${tsIH/2})`">Yield y_n (%)</text>

            <!-- Legend -->
            <g :transform="`translate(${tsIW - 160}, 8)`">
              <line x1="0" y1="8" x2="22" y2="8" :stroke="colors.magenta" stroke-width="2.5" />
              <text x="26" y="12" fill="#bbb" font-size="11">High-g (recession)</text>
              <line x1="0" y1="24" x2="22" y2="24" :stroke="colors.cyan" stroke-width="2.5" />
              <text x="26" y="28" fill="#bbb" font-size="11">Low-g (boom)</text>
            </g>
          </g>
        </svg>
      </div>
    </section>

  <EquationDrawer :chapter="11" />
  </div>
</template>

<style scoped>
.ch-header { margin-bottom: 40px; }
.ch-num { color: #666; font-size: 13px; margin-bottom: 6px; }
.ch-title { font-size: 28px; font-weight: 700; color: #e0e0e0; margin: 0 0 8px; }
.ch-subtitle { color: #888; font-size: 15px; margin: 0; }
.section { margin-bottom: 56px; }
.section-title { font-size: 18px; font-weight: 600; color: #ccc; margin-bottom: 10px; display: flex; align-items: center; gap: 12px; flex-wrap: wrap; }
.section-badge { font-size: 11px; font-weight: 600; background: #1a3a2a; color: #4ade80; padding: 2px 8px; border-radius: 4px; letter-spacing: .04em; }
.section-desc { color: #888; font-size: 14px; line-height: 1.6; margin-bottom: 20px; max-width: 760px; }
.eq-row { display: flex; gap: 12px; flex-wrap: wrap; margin-bottom: 20px; }
.eq-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(280px, 1fr)); gap: 12px; margin-bottom: 16px; }
.controls-row { display: flex; gap: 32px; align-items: flex-start; margin-bottom: 20px; flex-wrap: wrap; }
.slider-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; min-width: 300px; }
.stats-col { display: flex; flex-direction: column; gap: 10px; min-width: 200px; }
.stat-card { background: #111; border: 1px solid #222; border-radius: 8px; padding: 10px 14px; }
.stat-label { font-size: 11px; color: #666; margin-bottom: 4px; }
.stat-val { font-size: 17px; font-family: monospace; font-weight: 600; }
.chart-center { display: flex; justify-content: center; margin-top: 16px; }
.mono { font-family: monospace; }
</style>