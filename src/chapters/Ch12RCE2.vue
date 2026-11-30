<script setup lang="ts">
/**
 * Chapter 12: Recursive Competitive Equilibrium II — Stochastic Growth
 * Visualizations:
 *   1. Big K Little k — policy functions k'(k, z) and stochastic simulation (flagship)
 *   2. Stochastic IRF — 60-period paths for k, c, r after z shock at t=10
 */

import { ref, computed } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import { useSeededRNG } from '@/composables/useSeededRNG'
import { colors } from '@/theme/anthropic'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'

// ═══════════════════════════════════════════════════════════════
// PARAMETERS
// ═══════════════════════════════════════════════════════════════

const alpha = ref(0.33)
const beta  = ref(0.96)
const zHi   = ref(1.10)
const zLo   = ref(0.90)
const pHiHi = ref(0.80)

// ═══════════════════════════════════════════════════════════════
// ANALYTICS: Log-utility closed form
// Under log utility: V(k,z) = A(z) + B·log(k)
//   B = α/(1-αβ)
//   Policy: k'(k,z) = αβ·z·k^α
//   Consumption: c(k,z) = (1-αβ)·z·k^α
//   Wages: w(K,z) = (1-α)·z·K^α
//   Interest: r(K,z) = α·z·K^{α-1}
// ═══════════════════════════════════════════════════════════════

const B = computed(() => alpha.value / (1 - alpha.value * beta.value))

function policy(k: number, z: number, a: number, b: number): number {
  return a * b * z * Math.pow(Math.max(k, 1e-9), a)
}
function consumption(k: number, z: number, a: number, b: number): number {
  return (1 - a * b) * z * Math.pow(Math.max(k, 1e-9), a)
}
function interest(k: number, z: number, a: number): number {
  return a * z * Math.pow(Math.max(k, 1e-9), a - 1)
}

// Steady-state ranges: E[k'] = k → solve αβ·E[z]·k^α = k
const pHiLo = computed(() => 1 - pHiHi.value)
const pLoHi = computed(() => 1 - pHiHi.value)

const statPi = computed(() => {
  // Stationary dist: π_hi * (1-pHiHi) = π_lo * pLoHi → π_hi = pLoHi/(pLoHi + pHiLo)
  const ph = pLoHi.value / (pLoHi.value + pHiLo.value)
  return { hi: ph, lo: 1 - ph }
})

const zBar = computed(() => statPi.value.hi * zHi.value + statPi.value.lo * zLo.value)

// Stochastic steady state: αβ·zBar·k^{α-1} = 1 → k = (αβ·zBar)^{1/(1-α)}
const kSS = computed(() => Math.pow(alpha.value * beta.value * zBar.value, 1 / (1 - alpha.value)))

// ═══════════════════════════════════════════════════════════════
// SECTION 1: POLICY FUNCTIONS + SIMULATION
// ═══════════════════════════════════════════════════════════════

const pdMargin = { top: 24, right: 24, bottom: 50, left: 58 }
const pdW = 460, pdH = 360
const pdIW = pdW - pdMargin.left - pdMargin.right
const pdIH = pdH - pdMargin.top  - pdMargin.bottom

const kMax = computed(() => Math.max(kSS.value * 2.5, 0.5))

const xSc = computed(() => d3.scaleLinear([0, kMax.value], [0, pdIW]))
const ySc = computed(() => d3.scaleLinear([0, kMax.value], [pdIH, 0]))
const xTicks = computed(() => xSc.value.ticks(5))
const yTicks = computed(() => ySc.value.ticks(5))

// Policy function paths
function policyPath(z: number): string {
  const a = alpha.value, b = beta.value
  const N = 100
  const pts: string[] = []
  for (let i = 1; i <= N; i++) {
    const k = (i / N) * kMax.value * 0.98
    const kp = policy(k, z, a, b)
    pts.push(`${i === 1 ? 'M' : 'L'}${xSc.value(k)},${ySc.value(Math.min(kp, kMax.value))}`)
  }
  return pts.join(' ')
}

const pathHi = computed(() => policyPath(zHi.value))
const pathLo = computed(() => policyPath(zLo.value))

// 45° line
const diagPath = computed(() => {
  const x0 = xSc.value(0), y0 = ySc.value(0)
  const x1 = xSc.value(kMax.value), y1 = ySc.value(kMax.value)
  return `M${x0},${y0} L${x1},${y1}`
})

// Steady-state intersections: k'(k*,z) = k* → k* = (αβz)^{1/(1-α)}
const kStarHi = computed(() => Math.pow(alpha.value * beta.value * zHi.value, 1 / (1 - alpha.value)))
const kStarLo = computed(() => Math.pow(alpha.value * beta.value * zLo.value, 1 / (1 - alpha.value)))

const kSSHiX = computed(() => xSc.value(Math.min(kStarHi.value, kMax.value * 0.98)))
const kSSHiY = computed(() => ySc.value(Math.min(kStarHi.value, kMax.value * 0.98)))
const kSSLoX = computed(() => xSc.value(Math.min(kStarLo.value, kMax.value * 0.98)))
const kSSLoY = computed(() => ySc.value(Math.min(kStarLo.value, kMax.value * 0.98)))

// 30-period simulation with Markov z
const { uniform } = useSeededRNG(42)

function simPath(T: number, k0: number, zInit: boolean): Array<{ k: number; z: number }> {
  const a = alpha.value, b = beta.value
  const path: Array<{ k: number; z: number }> = []
  let k = k0
  let isHi = zInit
  for (let t = 0; t < T; t++) {
    const z = isHi ? zHi.value : zLo.value
    path.push({ k, z })
    const kp = policy(k, z, a, b)
    k = Math.min(kp, kMax.value * 0.99)
    isHi = isHi ? uniform(1)[0] < pHiHi.value : uniform(1)[0] < pLoHi.value
  }
  return path
}

const SIM_T = 30
const simData = computed(() => simPath(SIM_T, kSS.value * 0.4, false))

// Convert simulation to cobweb SVG path
const simCobweb = computed(() => {
  const data = simData.value
  if (data.length < 2) return ''
  const segs: string[] = []
  for (let t = 0; t < data.length - 1; t++) {
    const k  = data[t].k
    const kp = data[t + 1].k
    segs.push(`M${xSc.value(k)},${ySc.value(k)} L${xSc.value(k)},${ySc.value(kp)}`)
    segs.push(`L${xSc.value(kp)},${ySc.value(kp)}`)
  }
  return segs.join(' ')
})

// Simulation dots colored by z state
const simDots = computed(() =>
  simData.value.map(d => ({
    x: xSc.value(d.k),
    y: ySc.value(d.k),
    hi: d.z > zBar.value
  }))
)

// ═══════════════════════════════════════════════════════════════
// SECTION 2: STOCHASTIC IRF
// ═══════════════════════════════════════════════════════════════

const IRF_T = 60
const SHOCK_T = 10  // shock at t=10

function irfSim(forceHiAt10: boolean): Array<{ t: number; k: number; c: number; r: number; z: number }> {
  const a = alpha.value, b = beta.value
  const path: Array<{ t: number; k: number; c: number; r: number; z: number }> = []
  let k = kSS.value * 0.9
  let isHi = false
  for (let t = 0; t < IRF_T; t++) {
    // At shock time: force hi state in shocked path, force lo in counterfactual
    if (t === SHOCK_T) isHi = forceHiAt10
    const z = isHi ? zHi.value : zLo.value
    const c = consumption(k, z, a, b)
    const rv = interest(k, z, a)
    path.push({ t, k, c, r: rv, z })
    k = Math.min(policy(k, z, a, b), kMax.value * 0.99)
    isHi = isHi ? uniform(1)[0] < pHiHi.value : uniform(1)[0] < pLoHi.value
  }
  return path
}

const irfShocked = computed(() => irfSim(true))
const irfBaseline = computed(() => irfSim(false))

// SVG layout for 3-panel IRF
const irfW = 520, irfPanelH = 130
const irfMargin = { top: 16, right: 20, bottom: 32, left: 58 }
const irfIW = irfW - irfMargin.left - irfMargin.right
const irfIH = irfPanelH - irfMargin.top - irfMargin.bottom

function irfXSc(): d3.ScaleLinear<number, number> {
  return d3.scaleLinear([0, IRF_T - 1], [0, irfIW])
}

function irfYSc(data1: number[], data2: number[]): d3.ScaleLinear<number, number> {
  const lo = Math.min(...data1, ...data2) * 0.95
  const hi = Math.max(...data1, ...data2) * 1.05
  return d3.scaleLinear([lo, hi], [irfIH, 0])
}

function mkPath(data: number[], xsc: d3.ScaleLinear<number,number>, ysc: d3.ScaleLinear<number,number>): string {
  return data.map((v, i) => `${i === 0 ? 'M' : 'L'}${xsc(i)},${ysc(v)}`).join(' ')
}

const irfXScV  = computed(() => irfXSc())
const irfXTicksV = computed(() => [0, 10, 20, 30, 40, 50, 60])

// Panel data
const kShocked  = computed(() => irfShocked.value.map(d => d.k))
const kBase     = computed(() => irfBaseline.value.map(d => d.k))
const cShocked  = computed(() => irfShocked.value.map(d => d.c))
const cBase     = computed(() => irfBaseline.value.map(d => d.c))
const rShocked  = computed(() => irfShocked.value.map(d => d.r))
const rBase     = computed(() => irfBaseline.value.map(d => d.r))

const kYSc = computed(() => irfYSc(kShocked.value, kBase.value))
const cYSc = computed(() => irfYSc(cShocked.value, cBase.value))
const rYSc = computed(() => irfYSc(rShocked.value, rBase.value))

const kPathSh   = computed(() => mkPath(kShocked.value,  irfXScV.value, kYSc.value))
const kPathBase = computed(() => mkPath(kBase.value,     irfXScV.value, kYSc.value))
const cPathSh   = computed(() => mkPath(cShocked.value,  irfXScV.value, cYSc.value))
const cPathBase = computed(() => mkPath(cBase.value,     irfXScV.value, cYSc.value))
const rPathSh   = computed(() => mkPath(rShocked.value,  irfXScV.value, rYSc.value))
const rPathBase = computed(() => mkPath(rBase.value,     irfXScV.value, rYSc.value))

const shockX = computed(() => irfXScV.value(SHOCK_T))

const kYTicks = computed(() => kYSc.value.ticks(3))
const cYTicks = computed(() => cYSc.value.ticks(3))
const rYTicks = computed(() => rYSc.value.ticks(3))
</script>

<template>
  <div class="chapter-page">
    <header class="ch-header">
      <div class="ch-num mono">Chapter 12</div>
      <h1 class="ch-title">Recursive Competitive Equilibrium II</h1>
      <p class="ch-subtitle">Stochastic growth, Big K little k, closed-form policy functions, IRFs</p>
    </header>

    <ChapterIntro
      overview="Chapter 12 extends the RCE framework to heterogeneous-agent economies where the distribution of wealth and income is itself a state variable. The Krusell-Smith algorithm shows how to approximate the (infinite-dimensional) wealth distribution with a few moments — making large-scale heterogeneous-agent models computationally tractable."
      :keyIdeas="[
        'With heterogeneous agents, the aggregate state is no longer a single number K but the entire distribution Φ of individual asset holdings. The law of motion H maps distributions: Φ_{t+1} = H(Φ_t, z_t).',
        'Krusell-Smith approximation: replace the infinite-dimensional distribution with its first few moments (mean, variance). Accuracy is checked by how well the approximate law of motion H predicts actual moments — empirically, the mean alone fits remarkably well (\'approximate aggregation\').',
        'Individual value functions still satisfy V(a, z, Φ) = max u(c) + β E[V(a\', z\', H(Φ, z\'))] — but now the value function and policy rules depend on the aggregate distribution Φ, making the problem high-dimensional.',
        'Approximate aggregation is not guaranteed by theory but holds in standard calibrations because precautionary saving motives create a distribution concentrated near the borrowing constraint, making higher moments nearly redundant.'
      ]"
    />

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 1: BIG K LITTLE k                                 -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">
        Big K Little k: Policy Functions &amp; Stochastic Simulation
        <span class="section-badge">FLAGSHIP VISUALIZATION</span>
      </h2>
      <p class="section-desc">
        Under log utility and Cobb-Douglas production, the RCE has a closed form.
        Individual capital choice k' = αβ·z·k<sup>α</sup> is independent of the aggregate state K in
        equilibrium (since K = k). The phase diagram shows the two policy functions — one for each
        TFP state — with their deterministic steady states and a stochastic cobweb simulation.
      </p>

      <div class="eq-grid">
        <EquationCard
          latex="\sum_{t=0}^{\infty}\sum_{s^t} \beta^t u(c_t(s^t), \ell_t(s^t))\,\pi_t(s^t)"
          label="12.2.1 — Stochastic growth objective"
          tag="12.2.1"
          description="Representative household maximises expected discounted utility over stochastic histories s^t"
          purpose="The household maximizes expected discounted utility over consumption and leisure across all histories of aggregate shocks."
          intuition="Summing over all date-event histories s^t (rather than just time paths) is the Arrow-Debreu approach to stochastic problems. This formulation is equivalent to the recursive Bellman approach but makes the role of uncertainty explicit."
          notation="β — discount factor; u(c,ℓ) — period utility; s^t — history of shocks up to time t; π_t(s^t) — probability of history s^t; c_t, ℓ_t — consumption and leisure at history s^t"
        />
        <EquationCard
          latex="u_c(s^t)\,\pi_t(s^t) = \beta \sum_{s^{t+1}} u_c(s^{t+1})\,\pi_{t+1}(s^{t+1})\!\left[A_{t+1}F_k(s^{t+1}) + (1-\delta)\right]"
          label="12.3.1c — Stochastic Euler equation"
          tag="12.3.1c"
          description="Planner's intertemporal optimality: expected future MU discounted by stochastic return to capital"
          :highlight="true"
          :color="colors.accent"
          purpose="The optimality condition for capital: the cost of saving one more unit must equal the expected discounted benefit."
          intuition="In a stochastic model, you invest in capital today and receive a state-contingent return tomorrow. The Euler equation says the expected discounted marginal product of capital — averaged across all future states weighted by marginal utility — must equal the marginal cost of investment today."
          notation="u_c(s^t) — marginal utility of consumption at history s^t; π_t — probability; A_{t+1} — TFP shock; F_k — marginal product of capital; δ — depreciation"
        />
        <EquationCard
          latex="\hat{Q}_t(s_{t+1}|s^t) = \beta\,\frac{u_c(\hat{c}_{t+1}(s^{t+1}), 1-\hat{n}_{t+1})}{u_c(\hat{c}_t(s^t), 1-\hat{n}_t)}\,\pi(s_{t+1}|s^t)"
          label="12.5.3b — Sequential trading price"
          tag="12.5.3b"
          description="One-period Arrow-Debreu price in sequential trading: stochastic discount factor × transition probability"
          :color="colors.cyan"
          purpose="The Arrow-Debreu price of one unit of consumption in state s_{t+1} in sequential trading equilibrium."
          intuition="In sequential trading (assets retraded each period), the price of a contingent claim equals the SDF — the ratio of next-period to this-period marginal utility, times the transition probability. This is the recursive foundation of complete-markets asset pricing."
          notation="Q̂_t — Arrow-Debreu price; β — discount factor; u_c — marginal utility; c^hat — equilibrium consumption; π(s'|s) — transition probability"
        />
      </div>

      <div class="eq-row">
        <EquationCard
          :latex="'k\'(k,z) = \\alpha\\beta\\, z\\, k^\\alpha'"
          label="Policy function (log utility)"
          :highlight="true"
          :color="colors.accent"
          description="Closed form — no VFI needed"
          purpose="The exact optimal investment rule when utility is log and shocks are multiplicative: always invest fraction αβ of output."
          intuition="With log utility, income and substitution effects on saving cancel, giving a constant saving rate αβ regardless of the shock realization. This makes the model analytically tractable — a rare gift in stochastic dynamic programming."
          notation="k' — next-period capital; α — capital share; β — discount factor; z — TFP shock; k — current capital"
        />
        <EquationCard
          :latex="'B = \\dfrac{\\alpha}{1-\\alpha\\beta} = ' + B.toFixed(3)"
          label="Value fn. slope"
          :color="colors.cyan"
          purpose="The coefficient on log k in the closed-form value function v(k, z) = A + B log k + D log z of the stochastic log/Cobb-Douglas growth model."
          intuition="B solves B = α + αβB: a 1% rise in k raises output by α% today, and because the agent saves the fixed fraction αβ, it raises next period's capital by α% as well. Summing the geometric chain gives B = α Σ(αβ)^t = α/(1 − αβ). B rises with both α and β, because more productive capital and more patient households make extra capital worth more over the lifetime. The value shown updates with the sliders."
          notation="B — slope of the value function in log k (∂v/∂log k); \alpha — capital share; \beta — discount factor"
        />
        <EquationCard
          :latex="'r(K,z) = \\alpha z K^{\\alpha-1},\\quad w(K,z)=(1-\\alpha)zK^\\alpha'"
          label="Market-clearing prices"
          :color="colors.yellow"
          purpose="Competitive factor prices written as functions of the aggregate state (K, z), which households take as given in the recursive competitive equilibrium."
          intuition="A single household cannot move K, so it forecasts prices through the aggregate law of motion K' = G(K, z). Equilibrium requires that law to match the individual policy evaluated at k = K, which here is K' = αβzK^α. With constant returns and labour fixed at 1, rK + w = zK^α, so factor payments exhaust output. A good shock raises both prices, while more aggregate capital lowers r and raises w."
          notation="r(K,z) — rental rate of capital; w(K,z) — wage; K — aggregate capital per worker; z — TFP shock; \alpha — capital share"
        />
      </div>

      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="alpha" :min="0.20" :max="0.50" :step="0.01" label="\alpha" />
          <SliderControl v-model="beta"  :min="0.85" :max="0.99" :step="0.01" label="\beta" />
          <SliderControl v-model="zHi"   :min="1.01" :max="1.30" :step="0.01" label="z_{\text{hi}}" />
          <SliderControl v-model="zLo"   :min="0.70" :max="0.99" :step="0.01" label="z_{\text{lo}}" />
          <SliderControl v-model="pHiHi" :min="0.50" :max="0.99" :step="0.01" label="P(\text{hi}|\text{hi})" />
        </div>

        <div class="stats-col">
          <div class="stat-card">
            <div class="stat-label">E[z] (stationary)</div>
            <div class="stat-val" :style="{ color: colors.accent }">{{ zBar.toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">k* (stochastic SS)</div>
            <div class="stat-val" :style="{ color: colors.yellow }">{{ kSS.toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">k* (hi-z det. SS)</div>
            <div class="stat-val" :style="{ color: colors.accent }">{{ kStarHi.toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">k* (lo-z det. SS)</div>
            <div class="stat-val" :style="{ color: colors.muted }">{{ kStarLo.toFixed(4) }}</div>
          </div>
        </div>
      </div>

      <div class="chart-center">
        <svg viewBox="0 0 460 360" style="width:100%;height:auto;overflow:visible">
          <g :transform="`translate(${pdMargin.left},${pdMargin.top})`">
            <!-- Grid -->
            <line v-for="t in xTicks" :key="'px'+t"
              :x1="xSc(t)" y1="0" :x2="xSc(t)" :y2="pdIH"
              stroke="#2a2a2a" stroke-width="0.8" />
            <line v-for="t in yTicks" :key="'py'+t"
              x1="0" :y1="ySc(t)" :x2="pdIW" :y2="ySc(t)"
              stroke="#2a2a2a" stroke-width="0.8" />

            <!-- 45° line -->
            <path :d="diagPath" fill="none" :stroke="colors.dim" stroke-width="1.5" stroke-dasharray="6,4" />

            <!-- Policy functions -->
            <path :d="pathHi" fill="none" :stroke="colors.accent" stroke-width="2.5" />
            <path :d="pathLo" fill="none" :stroke="colors.muted"  stroke-width="2"   />

            <!-- Stochastic cobweb -->
            <path :d="simCobweb" fill="none" :stroke="colors.cyan" stroke-width="1" stroke-opacity="0.6" />

            <!-- Sim dots -->
            <circle
              v-for="(d, i) in simDots"
              :key="'sd'+i"
              :cx="d.x" :cy="d.y" r="3"
              :fill="d.hi ? colors.accent : colors.muted"
              stroke="#0d0d0d" stroke-width="0.8"
              fill-opacity="0.8"
            />

            <!-- Steady-state intersections -->
            <circle :cx="kSSHiX" :cy="kSSHiY" r="7" :fill="colors.accent" stroke="#0d0d0d" stroke-width="2" />
            <circle :cx="kSSLoX" :cy="kSSLoY" r="7" :fill="colors.muted"  stroke="#0d0d0d" stroke-width="2" />

            <text :x="kSSHiX + 10" :y="kSSHiY - 8" fill="#e0e0e0" font-size="11" font-family="monospace">k*(z_hi)</text>
            <text :x="kSSLoX + 10" :y="kSSLoY + 16" fill="#bbb" font-size="11" font-family="monospace">k*(z_lo)</text>

            <!-- Axes -->
            <line x1="0" :y1="pdIH" :x2="pdIW" :y2="pdIH" stroke="#888" stroke-width="1.5" />
            <line x1="0" y1="0" x2="0" :y2="pdIH" stroke="#888" stroke-width="1.5" />
            <g v-for="t in xTicks" :key="'pxl'+t" :transform="`translate(${xSc(t)},${pdIH})`">
              <line y2="5" stroke="#888" />
              <text y="18" text-anchor="middle" fill="#999" font-size="11">{{ t.toFixed(2) }}</text>
            </g>
            <g v-for="t in yTicks" :key="'pyl'+t" :transform="`translate(0,${ySc(t)})`">
              <line x2="-5" stroke="#888" />
              <text x="-10" dy="4" text-anchor="end" fill="#999" font-size="11">{{ t.toFixed(2) }}</text>
            </g>
            <text :x="pdIW/2" :y="pdIH + 40" text-anchor="middle" fill="#bbb" font-size="13">k_t (current capital)</text>
            <text :x="-44" :y="pdIH/2" text-anchor="middle" fill="#bbb" font-size="13" :transform="`rotate(-90,-44,${pdIH/2})`">k_{t+1}</text>

            <!-- Legend -->
            <g transform="translate(8,8)">
              <line x1="0" y1="8" x2="22" y2="8" :stroke="colors.accent" stroke-width="2.5" />
              <text x="26" y="12" fill="#bbb" font-size="10">k'(k, z_hi)</text>
              <line x1="0" y1="22" x2="22" y2="22" :stroke="colors.muted" stroke-width="2" />
              <text x="26" y="26" fill="#bbb" font-size="10">k'(k, z_lo)</text>
              <line x1="0" y1="36" x2="22" y2="36" :stroke="colors.dim" stroke-width="1.5" stroke-dasharray="6,4" />
              <text x="26" y="40" fill="#bbb" font-size="10">45° line</text>
              <line x1="0" y1="50" x2="22" y2="50" :stroke="colors.cyan" stroke-width="1" />
              <text x="26" y="54" fill="#bbb" font-size="10">Stochastic simulation</text>
            </g>
          </g>
        </svg>
      </div>
    </section>

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 2: STOCHASTIC IRF                                 -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Stochastic Impulse Response Functions</h2>
      <p class="section-desc">
        Starting from the stochastic steady state with z = z<sub>lo</sub>, a positive TFP shock
        (z → z<sub>hi</sub>) arrives at period t = 10. Three panels show how capital k<sub>t</sub>,
        consumption c<sub>t</sub>, and the interest rate r<sub>t</sub> respond compared to the
        counterfactual (no shock, stays at z<sub>lo</sub>).
      </p>

      <div class="eq-grid">
        <EquationCard
          latex="F(k,n) \equiv n\,f\!\left(\tfrac{k}{n}\right), \quad F_k = f'(\hat{k}), \quad F_n = f(\hat{k}) - f'(\hat{k})\hat{k}"
          label="12.2.4–12.2.5 — CRS production"
          tag="12.2.4"
          description="Constant returns to scale: factor prices depend only on capital-labour ratio k̂ = k/n"
          purpose="Uses linear homogeneity of F to express output per worker and both marginal products as functions of the capital-labour ratio alone."
          intuition="Doubling k and n doubles output, so the first derivatives of F are homogeneous of degree zero: they depend only on k̂ = k/n, not on the scale of the firm. Then F_k k + F_n n = F (Euler's theorem): paying factors their marginal products exhausts output, profits are zero, and firm ownership does not matter. In this panel n = 1 and f(k̂) = zk̂^α, which gives the r and w formulas."
          notation="F(k,n) — constant-returns production function; n — labour input; f(\hat{k}) — output per unit of labour; \hat{k} — capital-labour ratio k/n; F_k — marginal product of capital; F_n — marginal product of labour"
          :color="colors.muted"
        />
      </div>

      <div class="eq-row">
        <EquationCard
          :latex="'c_t = (1-\\alpha\\beta)\\,z_t\\,k_t^\\alpha'"
          label="Consumption policy"
          :color="colors.cyan"
          purpose="With log utility and full depreciation, consumption is the constant fraction 1 − αβ of output, the complement of the saving rule k' = αβzk^α."
          intuition="Since the consumption share never changes, log consumption moves one-for-one with log output. When z jumps at t = 10, consumption jumps on impact through z_t, because capital is predetermined. It keeps rising while the higher capital stock builds up, then settles as k_t converges. The gap between the shocked and baseline paths is therefore the output response scaled by (1 − αβ)."
          notation="c_t — consumption; \alpha — capital share; \beta — discount factor; z_t — TFP shock; k_t — capital"
        />
        <EquationCard
          :latex="'r_t = \\alpha\\,z_t\\,k_t^{\\alpha-1}'"
          label="Interest rate"
          :color="colors.yellow"
          purpose="The rental rate of capital (its marginal product), which with full depreciation is also the gross one-period return on capital."
          intuition="Because k_t is fixed when the shock hits, r_t jumps with z_t on impact. Capital then accumulates, diminishing returns (α − 1 < 0) push r_t back down, and the impact effect is partly undone. So the interest-rate response overshoots and decays, unlike the slow, steady build-up of capital."
          notation="r_t — rental rate (marginal product) of capital; \alpha — capital share; z_t — TFP shock; k_t — capital"
        />
      </div>

      <!-- Three stacked panels -->
      <div class="irf-panels">

        <!-- Panel: k -->
        <div class="irf-panel">
          <div class="irf-label">Capital k<sub>t</sub></div>
          <svg viewBox="0 0 520 130" style="width:100%;height:auto;overflow:visible">
            <g :transform="`translate(${irfMargin.left},${irfMargin.top})`">
              <line v-for="t in kYTicks" :key="'kgy'+t"
                x1="0" :y1="kYSc(t)" :x2="irfIW" :y2="kYSc(t)"
                stroke="#2a2a2a" stroke-width="0.8" />
              <path :d="kPathBase" fill="none" :stroke="colors.muted" stroke-width="1.5" stroke-dasharray="5,3" />
              <path :d="kPathSh"   fill="none" :stroke="colors.accent" stroke-width="2.5" />
              <line :x1="shockX" y1="0" :x2="shockX" :y2="irfIH" :stroke="colors.yellow" stroke-width="1.5" stroke-dasharray="4,3" />
              <text :x="shockX + 4" y="12" :fill="colors.yellow" font-size="10">shock</text>
              <line x1="0" :y1="irfIH" :x2="irfIW" :y2="irfIH" stroke="#666" stroke-width="1" />
              <line x1="0" y1="0" x2="0" :y2="irfIH" stroke="#666" stroke-width="1" />
              <g v-for="t in kYTicks" :key="'kyl'+t" :transform="`translate(0,${kYSc(t)})`">
                <line x2="-4" stroke="#666" />
                <text x="-8" dy="4" text-anchor="end" fill="#888" font-size="10">{{ t.toFixed(3) }}</text>
              </g>
              <g v-for="t in irfXTicksV" :key="'kxl'+t" :transform="`translate(${irfXScV(t)},${irfIH})`">
                <line y2="4" stroke="#666" />
                <text y="14" text-anchor="middle" fill="#888" font-size="10">{{ t }}</text>
              </g>
            </g>
          </svg>
        </div>

        <!-- Panel: c -->
        <div class="irf-panel">
          <div class="irf-label">Consumption c<sub>t</sub></div>
          <svg viewBox="0 0 520 130" style="width:100%;height:auto;overflow:visible">
            <g :transform="`translate(${irfMargin.left},${irfMargin.top})`">
              <line v-for="t in cYTicks" :key="'cgy'+t"
                x1="0" :y1="cYSc(t)" :x2="irfIW" :y2="cYSc(t)"
                stroke="#2a2a2a" stroke-width="0.8" />
              <path :d="cPathBase" fill="none" :stroke="colors.muted" stroke-width="1.5" stroke-dasharray="5,3" />
              <path :d="cPathSh"   fill="none" :stroke="colors.cyan"  stroke-width="2.5" />
              <line :x1="shockX" y1="0" :x2="shockX" :y2="irfIH" :stroke="colors.yellow" stroke-width="1.5" stroke-dasharray="4,3" />
              <line x1="0" :y1="irfIH" :x2="irfIW" :y2="irfIH" stroke="#666" stroke-width="1" />
              <line x1="0" y1="0" x2="0" :y2="irfIH" stroke="#666" stroke-width="1" />
              <g v-for="t in cYTicks" :key="'cyl'+t" :transform="`translate(0,${cYSc(t)})`">
                <line x2="-4" stroke="#666" />
                <text x="-8" dy="4" text-anchor="end" fill="#888" font-size="10">{{ t.toFixed(3) }}</text>
              </g>
              <g v-for="t in irfXTicksV" :key="'cxl'+t" :transform="`translate(${irfXScV(t)},${irfIH})`">
                <line y2="4" stroke="#666" />
                <text y="14" text-anchor="middle" fill="#888" font-size="10">{{ t }}</text>
              </g>
            </g>
          </svg>
        </div>

        <!-- Panel: r -->
        <div class="irf-panel">
          <div class="irf-label">Interest rate r<sub>t</sub></div>
          <svg viewBox="0 0 520 130" style="width:100%;height:auto;overflow:visible">
            <g :transform="`translate(${irfMargin.left},${irfMargin.top})`">
              <line v-for="t in rYTicks" :key="'rgy'+t"
                x1="0" :y1="rYSc(t)" :x2="irfIW" :y2="rYSc(t)"
                stroke="#2a2a2a" stroke-width="0.8" />
              <path :d="rPathBase" fill="none" :stroke="colors.muted"   stroke-width="1.5" stroke-dasharray="5,3" />
              <path :d="rPathSh"   fill="none" :stroke="colors.magenta" stroke-width="2.5" />
              <line :x1="shockX" y1="0" :x2="shockX" :y2="irfIH" :stroke="colors.yellow" stroke-width="1.5" stroke-dasharray="4,3" />
              <line x1="0" :y1="irfIH" :x2="irfIW" :y2="irfIH" stroke="#666" stroke-width="1" />
              <line x1="0" y1="0" x2="0" :y2="irfIH" stroke="#666" stroke-width="1" />
              <g v-for="t in rYTicks" :key="'ryl'+t" :transform="`translate(0,${rYSc(t)})`">
                <line x2="-4" stroke="#666" />
                <text x="-8" dy="4" text-anchor="end" fill="#888" font-size="10">{{ t.toFixed(3) }}</text>
              </g>
              <g v-for="t in irfXTicksV" :key="'rxl'+t" :transform="`translate(${irfXScV(t)},${irfIH})`">
                <line y2="4" stroke="#666" />
                <text y="14" text-anchor="middle" fill="#888" font-size="10">{{ t }}</text>
              </g>
            </g>
          </svg>
        </div>

      </div>

      <!-- Shared legend -->
      <div class="irf-legend">
        <span class="legend-item">
          <svg width="28" height="12"><line x1="0" y1="6" x2="28" y2="6" :stroke="colors.accent" stroke-width="2.5" /></svg>
          k (shock to z_hi)
        </span>
        <span class="legend-item">
          <svg width="28" height="12"><line x1="0" y1="6" x2="28" y2="6" :stroke="colors.cyan" stroke-width="2.5" /></svg>
          c (shock to z_hi)
        </span>
        <span class="legend-item">
          <svg width="28" height="12"><line x1="0" y1="6" x2="28" y2="6" :stroke="colors.magenta" stroke-width="2.5" /></svg>
          r (shock to z_hi)
        </span>
        <span class="legend-item">
          <svg width="28" height="12"><line x1="0" y1="6" x2="28" y2="6" :stroke="colors.muted" stroke-width="1.5" stroke-dasharray="5,3" /></svg>
          Counterfactual (stay z_lo)
        </span>
      </div>
    </section>

  <EquationDrawer :chapter="12" />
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
.slider-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; min-width: 280px; }
.stats-col { display: flex; flex-direction: column; gap: 10px; min-width: 200px; }
.stat-card { background: #111; border: 1px solid #222; border-radius: 8px; padding: 10px 14px; }
.stat-label { font-size: 11px; color: #666; margin-bottom: 4px; }
.stat-val { font-size: 17px; font-family: monospace; font-weight: 600; }
.chart-center { display: flex; justify-content: center; margin-top: 16px; }
.irf-panels { display: flex; flex-direction: column; gap: 4px; margin-top: 16px; }
.irf-panel { display: flex; align-items: center; gap: 12px; }
.irf-label { width: 130px; font-size: 13px; color: #aaa; text-align: right; flex-shrink: 0; }
.irf-legend { display: flex; gap: 24px; flex-wrap: wrap; margin-top: 16px; align-items: center; }
.legend-item { display: flex; align-items: center; gap: 8px; font-size: 12px; color: #aaa; }
.mono { font-family: monospace; }
</style>