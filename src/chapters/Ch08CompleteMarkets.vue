<script setup lang="ts">
/**
 * Chapter 8: Complete Markets
 * Visualizations:
 *   1. Edgeworth Box — endowment, indifference curves, contract curve, AD equilibrium (flagship)
 *   2. Arrow-Debreu State Prices — q(s) = π(s)·u'(c*(s)), price sensitivity to risk aversion
 */

import { ref, computed } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import { colors } from '@/theme/anthropic'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import PlotXY, { type PlotSeries, type PlotMarker } from '@/components/PlotXY.vue'
import WorkedExample, { type ExampleStep } from '@/components/WorkedExample.vue'
import ExerciseCard from '@/components/ExerciseCard.vue'
import { fmt } from '@/composables/useMath'

// ═══════════════════════════════════════════════════════════════
// PARAMETERS
// ═══════════════════════════════════════════════════════════════

const pi1   = ref(0.50)
const oA1   = ref(0.70)
const oA2   = ref(0.30)
const oB1   = ref(0.30)
const oB2   = ref(0.70)
const sigma = ref(1.0)

const pi2  = computed(() => 1 - pi1.value)
const Om1  = computed(() => oA1.value + oB1.value)
const Om2  = computed(() => oA2.value + oB2.value)

// Equilibrium Pareto weight for A (from budget balance under AD prices)
const lambda_A = computed(() => {
  const s = sigma.value
  const q1r = pi1.value * Math.pow(Math.max(Om1.value, 1e-8), -s)
  const q2r = pi2.value * Math.pow(Math.max(Om2.value, 1e-8), -s)
  const WA = q1r * oA1.value + q2r * oA2.value
  const W  = q1r * Om1.value + q2r * Om2.value
  return W > 0 ? WA / W : 0.5
})

const cA1star = computed(() => lambda_A.value * Om1.value)
const cA2star = computed(() => lambda_A.value * Om2.value)
const cB1star = computed(() => (1 - lambda_A.value) * Om1.value)
const cB2star = computed(() => (1 - lambda_A.value) * Om2.value)

const q1raw = computed(() => pi1.value * Math.pow(Math.max(Om1.value, 1e-8), -sigma.value))
const q2raw = computed(() => pi2.value * Math.pow(Math.max(Om2.value, 1e-8), -sigma.value))
const qSum  = computed(() => q1raw.value + q2raw.value)
const q1    = computed(() => q1raw.value / qSum.value)
const q2    = computed(() => q2raw.value / qSum.value)

// ═══════════════════════════════════════════════════════════════
// EDGEWORTH BOX
// ═══════════════════════════════════════════════════════════════

const ebMargin = { top: 30, right: 30, bottom: 48, left: 56 }
const ebW = 460, ebH = 400
const ebIW = ebW - ebMargin.left - ebMargin.right
const ebIH = ebH - ebMargin.top  - ebMargin.bottom

const xSc = computed(() => d3.scaleLinear().domain([0, Om1.value]).range([0, ebIW]))
const ySc = computed(() => d3.scaleLinear().domain([0, Om2.value]).range([ebIH, 0]))

function utilVal(c1: number, c2: number, p1: number, p2: number, sig: number): number {
  if (c1 <= 0 || c2 <= 0) return -Infinity
  if (Math.abs(sig - 1) < 1e-6) return p1 * Math.log(c1) + p2 * Math.log(c2)
  return (p1 * Math.pow(c1, 1 - sig) + p2 * Math.pow(c2, 1 - sig)) / (1 - sig)
}

function c2FromUtil(U: number, c1: number, p1: number, p2: number, sig: number): number {
  if (c1 <= 1e-8) return NaN
  if (Math.abs(sig - 1) < 1e-6) {
    const val = (U - p1 * Math.log(c1)) / p2
    return Math.exp(val)
  }
  const val = (U * (1 - sig) - p1 * Math.pow(c1, 1 - sig)) / p2
  if (val <= 0) return NaN
  return Math.pow(val, 1 / (1 - sig))
}

const lineGen = d3.line<[number, number]>()
function svgPath(pts: Array<[number, number]>, xs: d3.ScaleLinear<number,number>, ys: d3.ScaleLinear<number,number>): string {
  return lineGen.x(p => xs(p[0])).y(p => ys(p[1]))(pts) ?? ''
}

function icA(U: number): Array<[number, number]> {
  const p1 = pi1.value, p2 = pi2.value, sig = sigma.value
  const pts: Array<[number, number]> = []
  for (let i = 1; i < 100; i++) {
    const c1 = (i / 100) * Om1.value * 0.99
    const c2 = c2FromUtil(U, c1, p1, p2, sig)
    if (!isFinite(c2) || c2 < 0 || c2 > Om2.value * 1.05) continue
    pts.push([c1, c2])
  }
  return pts
}

function icB(U: number): Array<[number, number]> {
  const p1 = pi1.value, p2 = pi2.value, sig = sigma.value
  const Om1v = Om1.value, Om2v = Om2.value
  const pts: Array<[number, number]> = []
  for (let i = 1; i < 100; i++) {
    const cB1 = (i / 100) * Om1v * 0.99
    const cB2 = c2FromUtil(U, cB1, p1, p2, sig)
    if (!isFinite(cB2) || cB2 < 0 || cB2 > Om2v * 1.05) continue
    pts.push([Om1v - cB1, Om2v - cB2])
  }
  return pts
}

const UA_endt  = computed(() => utilVal(oA1.value, oA2.value, pi1.value, pi2.value, sigma.value))
const UA_equil = computed(() => utilVal(cA1star.value, cA2star.value, pi1.value, pi2.value, sigma.value))
const UB_endt  = computed(() => utilVal(oB1.value, oB2.value, pi1.value, pi2.value, sigma.value))
const UB_equil = computed(() => utilVal(cB1star.value, cB2star.value, pi1.value, pi2.value, sigma.value))

const icA_endt  = computed(() => icA(UA_endt.value))
const icA_equil = computed(() => icA(UA_equil.value))
const icB_endt  = computed(() => icB(UB_endt.value))
const icB_equil = computed(() => icB(UB_equil.value))

const contractCurve = computed((): Array<[number, number]> => [[0, 0], [Om1.value, Om2.value]])

const budgetLine = computed((): Array<[number, number]> => {
  const w = q1.value * oA1.value + q2.value * oA2.value
  const c1lo = 0
  const c2lo = Math.min(w / q2.value, Om2.value * 1.2)
  const c1hi = Om1.value
  const c2hi = (w - q1.value * c1hi) / q2.value
  return [[c1lo, c2lo], [c1hi, c2hi]]
})

const ebXTicks = computed(() => xSc.value.ticks(5))
const ebYTicks = computed(() => ySc.value.ticks(5))

// ═══════════════════════════════════════════════════════════════
// STATE PRICE SCHEDULE
// ═══════════════════════════════════════════════════════════════

const spW = 360, spH = 280
const spMargin = { top: 8, right: 12, bottom: 36, left: 50 }
const spIW = spW - spMargin.left - spMargin.right
const spIH = spH - spMargin.top  - spMargin.bottom

const sigmaLines = [0.5, 1.0, 2.0, 4.0]
const sigmaColors = [colors.muted, colors.accent, colors.cyan, colors.yellow]

function spQ1(Om1v: number, Om2v: number, p1: number, sig: number): number {
  const p2 = 1 - p1
  const q1r = p1 * Math.pow(Math.max(Om1v, 1e-8), -sig)
  const q2r = p2 * Math.pow(Math.max(Om2v, 1e-8), -sig)
  return q1r / (q1r + q2r)
}

const spXSc = computed(() => d3.scaleLinear().domain([0.2, 1.8]).range([0, spIW]))
const spYSc = computed(() => d3.scaleLinear().domain([0, 1]).range([spIH, 0]))

function spPath(sig: number): string {
  const Om_total = Om1.value + Om2.value
  const pts: Array<[number, number]> = []
  for (let i = 0; i <= 100; i++) {
    const Om1v = 0.2 + (i / 100) * (1.8 - 0.2)
    const Om2v = Om_total - Om1v
    if (Om2v < 0.05) continue
    pts.push([Om1v, spQ1(Om1v, Om2v, pi1.value, sig)])
  }
  return lineGen.x(p => spXSc.value(p[0])).y(p => spYSc.value(p[1]))(pts) ?? ''
}

const spXTicks = computed(() => spXSc.value.ticks(5))
const spYTicks = computed(() => spYSc.value.ticks(5))

// ═══════════════════════════════════════════════════════════════
// SECTION 3: TERM STRUCTURE IN A MARKOV ENDOWMENT ECONOMY (§8.7, §8.11)
// Aggregate endowment grows by g(s) ∈ {g_H, g_L}; s follows a 2-state Markov chain.
// With CRRA u and complete markets, c ∝ aggregate endowment, so the one-period
// pricing kernel is m(s') = β g(s')^{−γ}. Zero-coupon bond prices:
//   p_τ(s) = Σ_{s'} P(s, s') β g(s')^{−γ} p_{τ−1}(s'),  p_0 = 1;  yields ρ_τ = −log p_τ / τ  (8.11.1)
// ═══════════════════════════════════════════════════════════════

const ts_beta = ref(0.96)
const ts_gamma = ref(2)
const ts_gH = ref(1.04)
const ts_gL = ref(0.98)
const ts_pHH = ref(0.8)
const ts_pLL = ref(0.7)
const TS_T = 40

function tsBondPrices(beta: number, gamma: number, gH: number, gL: number, pHH: number, pLL: number, T: number) {
  const g = [gH, gL]
  const P = [[pHH, 1 - pHH], [1 - pLL, pLL]]
  const m = g.map((x) => beta * Math.pow(x, -gamma))
  let p = [1, 1]
  const out: { tau: number; pH: number; pL: number }[] = []
  for (let tau = 1; tau <= T; tau++) {
    p = [0, 1].map((s) => P[s][0] * m[0] * p[0] + P[s][1] * m[1] * p[1])
    out.push({ tau, pH: p[0], pL: p[1] })
  }
  return out
}

const tsPrices = computed(() =>
  tsBondPrices(ts_beta.value, ts_gamma.value, ts_gH.value, ts_gL.value, ts_pHH.value, ts_pLL.value, TS_T),
)
const tsYieldSeries = computed((): PlotSeries[] => [
  { name: 'current state H (high growth)', points: tsPrices.value.map((r) => [r.tau, (-Math.log(r.pH) / r.tau) * 100]), color: colors.green },
  { name: 'current state L (low growth)', points: tsPrices.value.map((r) => [r.tau, (-Math.log(r.pL) / r.tau) * 100]), color: colors.magenta },
])
const tsStatH = computed(() => (1 - ts_pLL.value) / (2 - ts_pHH.value - ts_pLL.value))
const tsShortH = computed(() => -Math.log(tsPrices.value[0].pH) * 100)
const tsShortL = computed(() => -Math.log(tsPrices.value[0].pL) * 100)
const tsLongH = computed(() => (-Math.log(tsPrices.value[TS_T - 1].pH) / TS_T) * 100)
const tsLongL = computed(() => (-Math.log(tsPrices.value[TS_T - 1].pL) / TS_T) * 100)

const tsGammaSeries = computed((): PlotSeries[] => {
  const H: [number, number][] = []
  const L: [number, number][] = []
  for (let i = 0; i <= 80; i++) {
    const ga = (10 * i) / 80
    const r = tsBondPrices(ts_beta.value, ga, ts_gH.value, ts_gL.value, ts_pHH.value, ts_pLL.value, 1)[0]
    H.push([ga, -Math.log(r.pH) * 100])
    L.push([ga, -Math.log(r.pL) * 100])
  }
  return [
    { name: 'from state H', points: H, color: colors.green },
    { name: 'from state L', points: L, color: colors.magenta },
  ]
})
const tsGammaMarkers = computed((): PlotMarker[] => [
  { x: ts_gamma.value, y: tsShortH.value, color: colors.green, r: 5 },
  { x: ts_gamma.value, y: tsShortL.value, color: colors.magenta, r: 5 },
])

// ── Worked example 1: periodic endowments, no aggregate uncertainty (§8.6.4)
const ex8_beta = ref(0.9)
const ex8PeriodicSteps = computed((): ExampleStep[] => {
  const be = ex8_beta.value
  const W1 = 1 / (1 - be * be)
  const W2 = be / (1 - be * be)
  const c1 = 1 / (1 + be)
  const c2 = be / (1 + be)
  return [
    { title: 'Prices without aggregate risk (8.6.3)', text: 'Agent 1 receives the whole endowment of 1 in even periods, agent 2 in odd periods. The aggregate endowment is 1 every period, so consumption of each agent is constant and the first-order condition gives prices proportional to $\\beta^t$. Normalise $q_0^0 = 1$:', latex: `q_t^0 = \\beta^t, \\qquad \\sum_{t\\ge0} q_t^0 = \\frac{1}{1-\\beta} = ${fmt(1 / (1 - be), 4)}` },
    { title: 'Value of each endowment stream', text: 'Agent 1 owns dates $0, 2, 4, \\ldots$; agent 2 owns dates $1, 3, 5, \\ldots$:', latex: `\\sum_{j\\ge0}\\beta^{2j} = \\frac{1}{1-\\beta^2} = ${fmt(W1, 4)}, \\qquad \\sum_{j\\ge0}\\beta^{2j+1} = \\frac{\\beta}{1-\\beta^2} = ${fmt(W2, 4)}` },
    { title: 'Constant consumption (8.6.4)', text: 'A constant consumption stream $\\bar c$ costs $\\bar c/(1-\\beta)$, so $\\bar c^i = (1-\\beta)\\times$ wealth:', latex: `\\bar c^1 = \\frac{1-\\beta}{1-\\beta^2} = \\frac{1}{1+\\beta} = ${fmt(c1, 4)}, \\qquad \\bar c^2 = \\frac{\\beta}{1+\\beta} = ${fmt(c2, 4)}`, result: `\\bar c^1 + \\bar c^2 = 1` },
    { title: 'Implied trades', text: `In even periods agent 1 gives up $1 - \\bar c^1 = ${fmt(1 - c1, 4)}$ of her endowment to agent 2; in odd periods she receives $\\bar c^1 = ${fmt(c1, 4)}$. Agent 1 is richer only because her endowment arrives first, one period earlier, and that head start is worth a factor $1/\\beta = ${fmt(1 / be, 4)}$.` },
  ]
})

// ── Worked example 2: pricing one- and two-period bonds (uses the section-3 sliders)
const ex8BondSteps = computed((): ExampleStep[] => {
  const be = ts_beta.value, ga = ts_gamma.value, gH = ts_gH.value, gL = ts_gL.value
  const pHH = ts_pHH.value, pLL = ts_pLL.value
  const mH = be * Math.pow(gH, -ga), mL = be * Math.pow(gL, -ga)
  const [r1, r2] = tsPrices.value
  return [
    { title: 'Pricing kernel', text: 'With complete markets and identical CRRA preferences every agent consumes a constant share of the aggregate endowment, so (8.7.5) gives a one-period kernel that depends only on next period’s growth rate:', latex: `m(s') = \\beta g(s')^{-\\gamma}:\\quad m_H = ${fmt(be, 3)}\\times${fmt(gH, 3)}^{-${fmt(ga, 2)}} = ${fmt(mH, 5)}, \\quad m_L = ${fmt(mL, 5)}` },
    { title: 'One-period bonds (8.7.7)', text: 'A one-period bond pays 1 in every state next period:', latex: `p_1(H) = ${fmt(pHH, 2)}(${fmt(mH, 5)}) + ${fmt(1 - pHH, 2)}(${fmt(mL, 5)}) = ${fmt(r1.pH, 5)}, \\qquad p_1(L) = ${fmt(1 - pLL, 2)}(${fmt(mH, 5)}) + ${fmt(pLL, 2)}(${fmt(mL, 5)}) = ${fmt(r1.pL, 5)}` },
    { title: 'Two-period bonds', text: 'A two-period bond is worth next period whatever a one-period bond is worth then:', latex: `p_2(s) = \\sum_{s'} P(s,s')\\, m(s')\\, p_1(s'):\\quad p_2(H) = ${fmt(r2.pH, 5)}, \\quad p_2(L) = ${fmt(r2.pL, 5)}` },
    { title: 'Yields (8.11.1)', text: '$\\rho_\\tau(s) = -\\log p_\\tau(s)/\\tau$:', latex: `\\rho_1(H) = ${fmt(-Math.log(r1.pH) * 100, 3)}\\%,\\; \\rho_2(H) = ${fmt((-Math.log(r2.pH) / 2) * 100, 3)}\\%; \\quad \\rho_1(L) = ${fmt(-Math.log(r1.pL) * 100, 3)}\\%,\\; \\rho_2(L) = ${fmt((-Math.log(r2.pL) / 2) * 100, 3)}\\%` },
  ]
})
</script>

<template>
  <div class="chapter-page">
    <header class="ch-header">
      <div class="ch-num mono">Chapter 8</div>
      <h1 class="ch-title">Complete Markets</h1>
      <p class="ch-subtitle">Arrow-Debreu equilibrium, perfect risk sharing, state prices</p>
    </header>

    <ChapterIntro
      overview="Chapter 8 studies Arrow-Debreu economies where markets for all contingent claims exist. With complete markets, equilibrium is Pareto optimal (first welfare theorem), and risk is shared optimally across agents. The chapter also introduces the Lucas asset pricing model, which prices assets using the stochastic discount factor."
      :keyIdeas="[
        'An Arrow-Debreu equilibrium trades date-event contingent commodities at time 0. With complete markets, the sequential trading equilibrium (assets traded period by period) is equivalent to the Arrow-Debreu equilibrium — markets are dynamically complete.',
        'Optimal risk sharing: with complete markets and separable utility, the consumption ratio between any two agents is constant across all states and dates — consumption of each agent moves in proportion to aggregate consumption.',
        'The stochastic discount factor (SDF) m_{t+1} = β u\'(c_{t+1})/u\'(c_t) prices all assets: p_t = E_t[m_{t+1} x_{t+1}] where x_{t+1} is the asset\'s payoff. The equity premium puzzle asks why observed equity returns require such a volatile m.',
        'The Hansen-Jagannathan bound: the Sharpe ratio of any asset is bounded above by the coefficient of variation of the SDF. This is a model-free restriction that asset pricing models must satisfy.'
      ]"
    />

    <!-- SECTION 1: EDGEWORTH BOX -->
    <section class="section">
      <h2 class="section-title">
        Edgeworth Box: Arrow-Debreu Equilibrium
        <span class="section-badge">FLAGSHIP VISUALIZATION</span>
      </h2>
      <p class="section-desc">
        Two CRRA agents trade Arrow-Debreu securities across two states. Complete markets deliver
        Pareto-efficient full risk sharing: each agent's consumption is proportional to aggregate
        endowment Ω(s) regardless of their individual endowment profile.
      </p>

      <div class="eq-grid">
        <EquationCard
          latex="U_i(c^i) = \sum_{t=0}^{\infty} \sum_{s^t} \beta^t u_i\!\left[c_t^i(s^t)\right] \pi_t(s^t)"
          label="8.2.1 — Consumer utility"
          tag="8.2.1"
          description="Expected discounted utility over histories s^t; the primitive of the complete-markets model"
          purpose="Prices state-contingent claims: q(s'|s) is the price today of one unit of consumption in state s' tomorrow."
          intuition="With complete markets, any consumption stream can be replicated by trading these contingent claims. The SDF m(s'|s) = β Π(s'|s) u'(c(s'))/u'(c(s)) gives the competitive prices that clear all markets."
          notation="U_i — agent i's lifetime utility; c^i — agent i's consumption plan; β — discount factor; u_i — period utility; π_t(s^t) — probability of history s^t"
        />
        <EquationCard
          latex="\frac{u_i'(c_t^i(s^t))}{u_j'(c_t^j(s^t))} = \frac{\lambda_j}{\lambda_i}"
          label="8.4.3 — Pareto optimality condition"
          tag="8.4.3"
          description="Optimal risk sharing: MRS equated across agents in every state — basis for full insurance"
          :highlight="true"
          :color="colors.accent"
          purpose="States that with complete markets, the ratio of marginal utilities is equalized across all agents at all dates and states."
          intuition="Full risk sharing means no agent's consumption is more volatile than aggregate consumption. Every agent's consumption moves in proportion to aggregate consumption — idiosyncratic shocks are completely pooled."
          notation="u'(c_i) — marginal utility of agent i; λ_i — Lagrange multiplier (agent i's wealth); C — aggregate consumption"
        />
      </div>

      <div class="eq-row">
        <EquationCard
          latex="\max_{\{c_s\}} \sum_s \pi_s u(c_s) \;\text{ s.t. }\; \sum_s q_s c_s = \sum_s q_s \omega_s"
          label="Agent's problem"
          purpose="Prices any asset as the expected discounted payoff, using the equilibrium SDF as the discount factor."
          intuition="In equilibrium, no-arbitrage requires p = E[m·x]. Assets that co-vary positively with m (pay off when marginal utility is high, i.e. in recessions) are expensive — they provide insurance. Assets that co-vary negatively are cheap."
          notation="c_s — consumption in state s; π_s — probability of state s; q_s — Arrow-Debreu price; ω_s — endowment in state s"
        />
        <EquationCard
          latex="q_s \propto \pi_s \,\Omega_s^{-\sigma}"
          label="Equilibrium state prices"
          :color="colors.cyan"
          :highlight="true"
          description="Scarce states (low Ω) command high prices — the risk premium"
          purpose="Prices state-contingent claims: q(s'|s) is the price today of one unit of consumption in state s' tomorrow."
          intuition="With complete markets, any consumption stream can be replicated by trading these contingent claims. The SDF m(s'|s) = β Π(s'|s) u'(c(s'))/u'(c(s)) gives the competitive prices that clear all markets."
          notation="q(s'|s) — price of Arrow-Debreu security; m(s'|s) — SDF pricing kernel; β — discount factor; Π — transition probability; u'(c) — marginal utility"
        />
        <EquationCard
          latex="c_A^*(s) = \lambda_A\,\Omega(s)"
          label="Full risk sharing"
          :color="colors.yellow"
          description="Pareto weight λ_A determined by endowment wealth"
          purpose="States that with complete markets, the ratio of marginal utilities is equalized across all agents at all dates and states."
          intuition="Full risk sharing means no agent's consumption is more volatile than aggregate consumption. Every agent's consumption moves in proportion to aggregate consumption — idiosyncratic shocks are completely pooled."
          notation="u'(c_i) — marginal utility of agent i; λ_i — Lagrange multiplier (agent i's wealth); C — aggregate consumption"
        />
      </div>

      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="pi1"   :min="0.1" :max="0.9" :step="0.05" label="\pi_1" />
          <SliderControl v-model="sigma" :min="0.5" :max="4.0" :step="0.1"  label="\sigma" />
          <SliderControl v-model="oA1"   :min="0.1" :max="0.9" :step="0.05" label="\omega_{A1}" />
          <SliderControl v-model="oA2"   :min="0.1" :max="0.9" :step="0.05" label="\omega_{A2}" />
          <SliderControl v-model="oB1"   :min="0.1" :max="0.9" :step="0.05" label="\omega_{B1}" />
          <SliderControl v-model="oB2"   :min="0.1" :max="0.9" :step="0.05" label="\omega_{B2}" />
        </div>

        <div class="stats-col">
          <div class="stat-card">
            <div class="stat-label">λ_A (Pareto weight)</div>
            <div class="stat-val" :style="{ color: colors.accent }">{{ lambda_A.toFixed(3) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">q₁ / q₂</div>
            <div class="stat-val" :style="{ color: colors.cyan }">{{ q1.toFixed(3) }} / {{ q2.toFixed(3) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">A equilibrium (c₁*, c₂*)</div>
            <div class="stat-val" style="font-size:13px">({{ cA1star.toFixed(3) }}, {{ cA2star.toFixed(3) }})</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">B equilibrium (c₁*, c₂*)</div>
            <div class="stat-val" style="font-size:13px">({{ cB1star.toFixed(3) }}, {{ cB2star.toFixed(3) }})</div>
          </div>
        </div>
      </div>

      <div class="chart-panel" style="align-self:flex-start">
        <div class="chart-title">Edgeworth Box — A's frame (↗); B's frame (↙)</div>
        <svg viewBox="0 0 460 400" style="width:100%; height:auto">
          <defs>
            <clipPath id="eb-clip">
              <rect x="0" y="0" :width="ebIW" :height="ebIH" />
            </clipPath>
          </defs>
          <g :transform="`translate(${ebMargin.left},${ebMargin.top})`">
            <rect x="0" y="0" :width="ebIW" :height="ebIH"
              fill="none" stroke="var(--border)" stroke-width="1.5" />

            <g clip-path="url(#eb-clip)">
              <!-- Contract curve diagonal -->
              <path :d="svgPath(contractCurve, xSc, ySc)"
                fill="none" stroke="var(--dim)" stroke-width="1.5" stroke-dasharray="5,3" opacity="0.6" />
              <!-- Budget line -->
              <path :d="svgPath(budgetLine, xSc, ySc)"
                fill="none" stroke="var(--muted)" stroke-width="1.5" stroke-dasharray="8,4" opacity="0.7" />
              <!-- A ICs: thin=endowment, thick=equil -->
              <path :d="svgPath(icA_endt, xSc, ySc)"
                fill="none" :stroke="colors.accent" stroke-width="1.5" opacity="0.45" />
              <path :d="svgPath(icA_equil, xSc, ySc)"
                fill="none" :stroke="colors.accent" stroke-width="2.5" opacity="0.9" />
              <!-- B ICs -->
              <path :d="svgPath(icB_endt, xSc, ySc)"
                fill="none" :stroke="colors.cyan" stroke-width="1.5" opacity="0.45" />
              <path :d="svgPath(icB_equil, xSc, ySc)"
                fill="none" :stroke="colors.cyan" stroke-width="2.5" opacity="0.9" />
            </g>

            <!-- Endowment point -->
            <circle :cx="xSc(oA1)" :cy="ySc(oA2)" r="6"
              fill="var(--panel)" :stroke="colors.yellow" stroke-width="2.5" />
            <text :x="xSc(oA1)+8" :y="ySc(oA2)-6" font-size="11" :fill="colors.yellow">ω</text>

            <!-- Equilibrium point -->
            <circle :cx="xSc(cA1star)" :cy="ySc(cA2star)" r="7"
              :fill="colors.cyan" stroke="var(--bg)" stroke-width="2" />
            <text :x="xSc(cA1star)+8" :y="ySc(cA2star)-6"
              font-size="11" :fill="colors.cyan" font-weight="600">c*</text>

            <!-- A axis labels -->
            <g :transform="`translate(0,${ebIH})`">
              <text v-for="t in ebXTicks" :key="`ext-${t}`"
                :x="xSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t.toFixed(2) }}</text>
              <text :x="ebIW/2" y="32" text-anchor="middle" font-size="11" :fill="colors.accent">A: c₁ →</text>
            </g>
            <g>
              <text v-for="t in ebYTicks" :key="`eyt-${t}`"
                x="-8" :y="ySc(t)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t.toFixed(2) }}</text>
              <text x="-42" :y="ebIH/2" text-anchor="middle" font-size="11" :fill="colors.accent"
                :transform="`rotate(-90,-42,${ebIH/2})`">↑ A: c₂</text>
            </g>
            <!-- B labels -->
            <text :x="ebIW/2" y="-14" text-anchor="middle" font-size="11" :fill="colors.cyan">← B: c₁</text>
            <text :x="ebIW+22" :y="ebIH/2" text-anchor="middle" font-size="11" :fill="colors.cyan"
              :transform="`rotate(90,${ebIW+22},${ebIH/2})`">B: c₂ ↓</text>

            <!-- Legend -->
            <g :transform="`translate(4,4)`">
              <rect width="120" height="58" fill="var(--panel)" rx="3" opacity="0.92" />
              <line x1="6" y1="12" x2="22" y2="12" :stroke="colors.accent" stroke-width="2" />
              <text x="26" y="15" font-size="9" fill="var(--muted)">Agent A ICs</text>
              <line x1="6" y1="26" x2="22" y2="26" :stroke="colors.cyan" stroke-width="2" />
              <text x="26" y="29" font-size="9" fill="var(--muted)">Agent B ICs</text>
              <line x1="6" y1="42" x2="22" y2="42" stroke="var(--muted)" stroke-width="1.5" stroke-dasharray="4,2" />
              <text x="26" y="45" font-size="9" fill="var(--dim)">Budget / Diagonal</text>
            </g>
          </g>
        </svg>
        <p class="chart-note">
          Thin curves pass through endowment ω; thick through equilibrium c*.
          Dashed diagonal = contract curve (full risk-sharing locus).
          At equilibrium the two thick ICs are tangent and both agents gain.
        </p>
      </div>
    </section>

    <!-- SECTION 2: STATE PRICE SCHEDULE -->
    <section class="section">
      <h2 class="section-title">Arrow-Debreu State Price Schedule</h2>
      <p class="section-desc">
        State prices embed both probability and scarcity. Higher risk aversion σ amplifies the
        premium placed on bad states (low aggregate Ω). The plot shows q₁ as Ω₁ varies
        for four values of σ — steeper curves mean stronger precautionary pricing.
      </p>

      <div class="eq-grid">
        <EquationCard
          latex="\beta^t u_i'\!\left[c_t^i(s^t)\right]\pi_t(s^t) = \mu_i\, q_t^0(s^t)"
          label="8.5.4 — Arrow-Debreu pricing"
          tag="8.5.4"
          description="FOC: MU of consumption proportional to Arrow-Debreu price — stochastic discount factor origin"
          :color="colors.yellow"
          purpose="Prices state-contingent claims: q(s'|s) is the price today of one unit of consumption in state s' tomorrow."
          intuition="With complete markets, any consumption stream can be replicated by trading these contingent claims. The SDF m(s'|s) = β Π(s'|s) u'(c(s'))/u'(c(s)) gives the competitive prices that clear all markets."
          notation="q(s'|s) — price of Arrow-Debreu security; m(s'|s) — SDF pricing kernel; β — discount factor; Π — transition probability; u'(c) — marginal utility"
        />
        <EquationCard
          latex="1 = E_\tau\!\left[\frac{\beta u'(c_{\tau+1})}{u'(c_\tau)} R_{\tau+1}\right] \equiv E_\tau[m_{\tau+1} R_{\tau+1}]"
          label="8.7.8 — Stochastic discount factor"
          tag="8.7.8"
          description="SDF m_{t+1} = β u'(c_{t+1})/u'(c_t) prices all assets in equilibrium"
          :highlight="true"
          :color="colors.cyan"
          purpose="Prices any asset as the expected discounted payoff, using the equilibrium SDF as the discount factor."
          intuition="In equilibrium, no-arbitrage requires p = E[m·x]. Assets that co-vary positively with m (pay off when marginal utility is high, i.e. in recessions) are expensive — they provide insurance. Assets that co-vary negatively are cheap."
          notation="p — asset price; m — stochastic discount factor; x — asset payoff; E — expectations operator"
        />
      </div>

      <EquationCard
        latex="q_1 = \frac{\pi_1 \,\Omega_1^{-\sigma}}{\pi_1 \,\Omega_1^{-\sigma} + \pi_2 \,\Omega_2^{-\sigma}}"
        label="Normalised state price"
        :highlight="true"
        description="When Ω₁ is low (state 1 scarce), q₁ > π₁ — the insurance premium"
        purpose="Prices state-contingent claims: q(s'|s) is the price today of one unit of consumption in state s' tomorrow."
        intuition="With complete markets, any consumption stream can be replicated by trading these contingent claims. The SDF m(s'|s) = β Π(s'|s) u'(c(s'))/u'(c(s)) gives the competitive prices that clear all markets."
        notation="q_1 — normalised price of state-1 Arrow-Debreu security; π_1 — probability of state 1; Ω_1 — aggregate endowment in state 1; σ — CRRA coefficient"
      />

      <div class="chart-panel" style="align-self:flex-start">
        <div class="chart-title">q₁(Ω₁) for σ ∈ {0.5, 1, 2, 4} — π₁ = {{ pi1.toFixed(2) }}</div>
        <svg viewBox="0 0 360 280" style="width:100%; height:auto">
          <g :transform="`translate(${spMargin.left},${spMargin.top})`">
            <line v-for="t in spXTicks" :key="`spxg-${t}`"
              :x1="spXSc(t)" :x2="spXSc(t)" :y1="0" :y2="spIH"
              stroke="var(--border)" stroke-width="1" />
            <line v-for="t in spYTicks" :key="`spyg-${t}`"
              :x1="0" :x2="spIW" :y1="spYSc(t)" :y2="spYSc(t)"
              stroke="var(--border)" stroke-width="1" />

            <line :x1="0" :x2="spIW" :y1="spYSc(pi1)" :y2="spYSc(pi1)"
              stroke="var(--dim)" stroke-width="1" stroke-dasharray="4,3" />
            <text :x="spIW-2" :y="spYSc(pi1)-4" text-anchor="end"
              font-size="9" fill="var(--dim)">π₁</text>

            <path v-for="(sig, i) in sigmaLines" :key="`sp-${sig}`"
              :d="spPath(sig)" fill="none" :stroke="sigmaColors[i]" stroke-width="2" opacity="0.9" />

            <circle :cx="spXSc(Om1)" :cy="spYSc(q1)" r="5"
              fill="var(--bg)" :stroke="colors.accent" stroke-width="2" />

            <g :transform="`translate(0,${spIH})`">
              <line :x1="0" :x2="spIW" stroke="var(--border)" />
              <text v-for="t in spXTicks" :key="`spxt-${t}`"
                :x="spXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
              <text :x="spIW/2" y="30" text-anchor="middle" font-size="10" fill="var(--muted)">Ω₁</text>
            </g>
            <g>
              <line :x1="0" :x2="0" :y1="0" :y2="spIH" stroke="var(--border)" />
              <text v-for="t in spYTicks" :key="`spyt-${t}`"
                x="-6" :y="spYSc(t)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t.toFixed(2) }}</text>
              <text x="-38" :y="spIH/2" text-anchor="middle" font-size="10" fill="var(--muted)"
                :transform="`rotate(-90,-38,${spIH/2})`">q₁</text>
            </g>

            <g :transform="`translate(${spIW-78},4)`">
              <rect width="78" height="72" fill="var(--panel)" rx="3" opacity="0.92" />
              <line v-for="(sig, i) in sigmaLines" :key="`leg-${sig}`"
                x1="6" :y1="12+i*14" x2="22" :y2="12+i*14"
                :stroke="sigmaColors[i]" stroke-width="2" />
              <text v-for="(sig, i) in sigmaLines" :key="`legt-${sig}`"
                x="26" :y="15+i*14" font-size="9" fill="var(--muted)">σ = {{ sig }}</text>
            </g>
          </g>
        </svg>
      </div>

      <div class="crosslink-card">
        <div class="crosslink-header">
          <span class="crosslink-icon">→</span>
          <span class="crosslink-label">Foundation for Asset Pricing &amp; Credibility</span>
        </div>
        <p class="crosslink-body">
          Arrow-Debreu state prices are the building block for all downstream chapters.
          <strong>Ch 13</strong> prices the Lucas tree via the SDF m_{t+1} = β·u'(c_{t+1})/u'(c_t).
          <strong>Ch 24–25</strong> extend to strategic environments where the government cannot
          commit — the Pareto frontier is replaced by the SPE value set.
        </p>
        <div class="crosslink-badges">
          <span class="xlink-badge">Ch 13: Lucas tree</span>
          <span class="xlink-badge">Ch 16: Ramsey</span>
          <span class="xlink-badge">Ch 24: SPE</span>
        </div>
      </div>
    </section>

    <!-- SECTION 3: TERM STRUCTURE -->
    <section class="section">
      <h2 class="section-title">
        Term Structure of Risk-Free Yields
        <span class="section-badge">NEW</span>
      </h2>
      <p class="section-desc">
        Aggregate endowment grows by g<sub>H</sub> or g<sub>L</sub> each period, and the growth state follows a two-state Markov
        chain. With complete markets and identical CRRA preferences each agent consumes a constant share of the aggregate endowment,
        so Arrow-Debreu prices are those of a representative agent. Zero-coupon bond prices are computed by backward recursion on
        the one-period pricing kernel β g(s′)<sup>−γ</sup>, and yields follow from (8.11.1). Rates are per period, in percent.
      </p>

      <div class="eq-grid">
        <EquationCard
          :latex="'q_t^\\tau(s^t) = \\beta^{t-\\tau}\\frac{u\'[c_t(s^t)]}{u\'[c_\\tau(s^\\tau)]}\\,\\pi_t(s^t \\mid s^\\tau)'"
          label="Arrow-Debreu prices from date τ"
          tag="8.7.5"
          :color="colors.cyan"
          purpose="Gives the price at date τ of one unit of consumption at a later history s^t, in units of date-τ consumption."
          intuition="A claim is expensive when it pays in histories that are likely and where consumption is scarce (high marginal utility). With CRRA utility and c proportional to the aggregate endowment, the ratio of marginal utilities is (y_t/y_τ) raised to the power −γ."
          notation="q_t^τ — price at τ of a claim on consumption at history s^t; β — discount factor; u′ — marginal utility; π_t(s^t | s^τ) — conditional probability"
        />
        <EquationCard
          :latex="'p_\\tau(s) = \\sum_{s\'} P(s, s\')\\,\\beta g(s\')^{-\\gamma} p_{\\tau-1}(s\'), \\quad p_0 = 1'"
          label="Zero-coupon bond recursion"
          :color="colors.green"
          purpose="Prices a bond paying one unit of consumption τ periods ahead, given the current growth state s."
          intuition="Summing the Arrow-Debreu prices (8.7.5) over all histories τ periods ahead gives the bond price. Because the growth state is Markov, that sum can be computed one period at a time: a τ-period bond becomes a (τ−1)-period bond next period."
          notation="p_τ(s) — price of a τ-period zero-coupon bond in state s; P(s, s′) — transition probability; g(s′) — gross growth of the aggregate endowment; γ — relative risk aversion"
        />
        <EquationCard
          :latex="'\\rho_\\tau(s_t) = \\frac{-\\log p_\\tau(s_t)}{\\tau}'"
          label="Yield to maturity"
          tag="8.11.1"
          :color="colors.yellow"
          purpose="Converts the price of a τ-period zero-coupon bond into an average per-period continuously compounded yield."
          intuition="Plotting ρ_τ against τ gives the yield curve. Short yields depend on the current state; long yields average over the stationary distribution of future growth and so become almost the same in both states."
          notation="ρ_τ(s_t) — yield on a τ-period bond in state s_t; p_τ(s_t) — its price"
        />
      </div>

      <div class="slider-grid params-wide">
        <SliderControl v-model="ts_beta" :min="0.9" :max="0.995" :step="0.005" label="\beta" />
        <SliderControl v-model="ts_gamma" :min="0" :max="10" :step="0.1" label="\gamma \text{ (risk aversion)}" />
        <SliderControl v-model="ts_gH" :min="1" :max="1.08" :step="0.005" label="g_H" />
        <SliderControl v-model="ts_gL" :min="0.92" :max="1.02" :step="0.005" label="g_L" />
        <SliderControl v-model="ts_pHH" :min="0.05" :max="0.98" :step="0.01" label="P(H \mid H)" />
        <SliderControl v-model="ts_pLL" :min="0.05" :max="0.98" :step="0.01" label="P(L \mid L)" />
      </div>

      <div class="stats-row">
        <div class="stat-card"><div class="stat-label">stationary Prob(H)</div><div class="stat-val">{{ fmt(tsStatH, 3) }}</div></div>
        <div class="stat-card"><div class="stat-label">1-period yield in H / L</div><div class="stat-val"><span :style="{ color: colors.green }">{{ fmt(tsShortH, 2) }}%</span> / <span :style="{ color: colors.magenta }">{{ fmt(tsShortL, 2) }}%</span></div></div>
        <div class="stat-card"><div class="stat-label">40-period yield in H / L</div><div class="stat-val"><span :style="{ color: colors.green }">{{ fmt(tsLongH, 2) }}%</span> / <span :style="{ color: colors.magenta }">{{ fmt(tsLongL, 2) }}%</span></div></div>
      </div>

      <div class="two-charts">
        <PlotXY :series="tsYieldSeries" :x-domain="[1, TS_T]" x-label="maturity τ (periods)" y-label="yield ρ_τ (% per period)"
          title="Yield curves by current state" legend="top-right" />
        <PlotXY :series="tsGammaSeries" :markers="tsGammaMarkers" :vlines="[{ value: ts_gamma, color: colors.dim, dashed: true }]"
          x-label="relative risk aversion γ" y-label="one-period yield (%)"
          title="Short rate and risk aversion" legend="top-left" />
      </div>
      <p class="section-desc">
        When growth is persistent, a high-growth state means consumption is expected to grow fast, so agents want to borrow and the
        short rate is high; the yield curve then slopes down toward the long-run level. In the low-growth state it slopes up. In the
        right chart, a larger γ makes agents less willing to substitute consumption over time, so it magnifies the effect of
        expected growth on the short rate: the rate climbs with γ when expected growth is high and falls when expected growth is low
        or negative (from L under the default values, expected growth is 0.3 × 1.04 + 0.7 × 0.98 = 0.998). Uncertainty about next
        period’s growth adds a precautionary motive that pushes both rates down.
      </p>
    </section>

    <!-- WORKED EXAMPLES -->
    <section class="section">
      <h2 class="section-title">Worked Examples</h2>
      <WorkedExample title="Alternating endowments with no aggregate risk" reference="§8.6.4"
        problem="Two agents with the same utility $\sum_t \beta^t u(c_t)$. Agent 1 receives endowment 1 at $t = 0, 2, 4, \ldots$ and 0 otherwise; agent 2 receives 1 at $t = 1, 3, 5, \ldots$ and 0 otherwise. Find the Arrow-Debreu prices and each agent’s consumption."
        :steps="ex8PeriodicSteps"
        conclusion="With no aggregate uncertainty, complete markets let each agent consume the annuity value of her endowment, $\bar c^i = (1-\beta)\sum_t \beta^t y_t^i$, whatever the timing of her income.">
        <SliderControl v-model="ex8_beta" :min="0.5" :max="0.99" :step="0.01" label="\beta" />
      </WorkedExample>
      <WorkedExample title="Pricing one- and two-period bonds" reference="§8.7, §8.11"
        problem="Using the growth rates, transition probabilities, $\beta$ and $\gamma$ set in the term-structure section above, price one- and two-period zero-coupon bonds in each state and compute their yields."
        :steps="ex8BondSteps"
        conclusion="Iterating the same recursion gives the whole yield curve. Each extra period of maturity applies the pricing kernel once more, weighted by the probabilities of moving between growth states." />
    </section>

    <!-- EXERCISES -->
    <section class="section">
      <h2 class="section-title">Exercises</h2>
      <ExerciseCard number="8.A" title="Who gets more?" difficulty="easy" reference="eq. 8.6.5a"
        prompt="In the alternating-endowment economy (agent 1 owns the endowment at even dates, agent 2 at odd dates, aggregate endowment 1), $\beta = 0.9$. What is agent 1’s constant consumption $\bar c^1$?"
        :answer="1 / 1.9" answer-label="$\bar c^1 =$"
        :hints="['Agent 1’s wealth is $\\sum_j \\beta^{2j} = 1/(1-\\beta^2)$ in units of date-0 consumption.', '$\\bar c^1 = (1-\\beta)/(1-\\beta^2)$.']"
        :solution="['Prices are $q_t^0 = \\beta^t$. Agent 1’s wealth is $1/(1-\\beta^2) = 1/0.19 = 5.263$.', '$\\bar c^1 = (1-\\beta)\\times 5.263 = 1/(1+\\beta) = 1/1.9 \\approx 0.5263$, and $\\bar c^2 = 0.9/1.9 \\approx 0.4737$.']" />
      <ExerciseCard number="8.B" title="Consumption shares under CRRA" difficulty="medium" reference="eq. 8.6.1"
        prompt="Two agents have $u(c) = c^{1-\gamma}/(1-\gamma)$ with $\gamma = 2$. In the competitive equilibrium their budget multipliers satisfy $\mu_1/\mu_2 = 4$. The aggregate endowment in some history is 3. How much does agent 1 consume there?"
        :answer="1" answer-label="$c^1 =$"
        :hints="['From (8.6.1), $c^1 = c^2(\\mu_1/\\mu_2)^{-1/\\gamma}$.', '$4^{-1/2} = 1/2$, so $c^1 = c^2/2$.']"
        :solution="['(8.6.1) gives $c^1 = c^2 \\cdot 4^{-1/2} = c^2/2$ in every history.', 'With $c^1 + c^2 = 3$: $c^1 = 1$, $c^2 = 2$. A larger multiplier $\\mu_1$ means each unit of wealth is worth more to agent 1 at the margin, i.e. agent 1 is poorer. The ratio is the same in every history: this is full risk sharing.']" />
      <ExerciseCard number="8.C" title="The risk-free rate with i.i.d. growth" difficulty="medium" reference="eq. 8.7.8"
        prompt="A representative agent has $\beta = 0.96$ and CRRA utility with $\gamma = 2$. Consumption grows by 2% or falls by 2% next period, each with probability 1/2. Compute the gross one-period risk-free return $R$ from $1 = E[\beta (c_{t+1}/c_t)^{-\gamma}]\,R$."
        :answer="1 / (0.96 * (0.5 * Math.pow(1.02, -2) + 0.5 * Math.pow(0.98, -2)))" answer-label="$R =$" :rel-tol="0.001"
        :hints="['$E[(c_{t+1}/c_t)^{-2}] = 0.5(1.02^{-2} + 0.98^{-2})$.', '$1.02^{-2} = 0.96117$ and $0.98^{-2} = 1.04123$.']"
        :solution="['$E[m] = 0.96 \\times 0.5(0.96117 + 1.04123) = 0.96 \\times 1.00120 = 0.96115$.', '$R = 1/0.96115 \\approx 1.0404$, a net rate of about 4.04%.', 'With no growth risk at all, $R$ would be $1/0.96 = 1.0417$. The risk lowers $R$ because $(c_{t+1}/c_t)^{-\\gamma}$ is convex: the precautionary motive makes the safe asset more attractive.']" />
      <ExerciseCard number="8.D" title="A two-period yield" difficulty="hard" reference="eq. 8.11.1"
        prompt="Use $\beta = 0.96$, $\gamma = 2$, $g_H = 1.04$, $g_L = 0.98$, $P(H \mid H) = 0.8$, $P(L \mid L) = 0.7$. Compute the yield $\rho_2(L)$ on a two-period zero-coupon bond when the current state is L. (Answer as a decimal, e.g. 0.05, or a percentage.)"
        :answer="0.0426667" answer-label="$\rho_2(L) =$" :rel-tol="0.005"
        :hints="['Kernel values: $m_H = 0.96 \\times 1.04^{-2} = 0.88757$, $m_L = 0.96 \\times 0.98^{-2} = 0.99958$.', 'First compute $p_1(H)$ and $p_1(L)$, then $p_2(L) = 0.3\\, m_H\\, p_1(H) + 0.7\\, m_L\\, p_1(L)$.']"
        :solution="['$p_1(H) = 0.8(0.88757) + 0.2(0.99958) = 0.90998$ and $p_1(L) = 0.3(0.88757) + 0.7(0.99958) = 0.96598$.', '$p_2(L) = 0.3(0.88757)(0.90998) + 0.7(0.99958)(0.96598) = 0.24230 + 0.67591 = 0.91821$.', '$\\rho_2(L) = -\\ln(0.91821)/2 = 0.08532/2 \\approx 0.04267$, i.e. 4.27% per period, above the one-period yield $\\rho_1(L) = -\\ln 0.96598 = 3.46\\%$: the curve slopes up in the low-growth state.']" />
      <ExerciseCard number="8.E" title="No aggregate uncertainty" difficulty="easy" reference="§8.6.3"
        prompt="In an economy with complete markets the aggregate endowment is the same in every date and state, but individual endowments fluctuate randomly. All agents have the same strictly concave $u$ and the same $\beta$. What does each agent consume?"
        :choices="['Her own endowment in every period, since there is nothing to share.', 'A constant amount, equal to $(1-\\beta)$ times the expected present value of her endowment.', 'An amount that rises over time for agents whose endowments start high.', 'The same amount as every other agent.']"
        :correct-choice="1"
        :hints="['Use (8.4.3): ratios of marginal utilities are constant across histories. What does this imply when the total to be shared never changes?']"
        :solution="['Constant ratios of marginal utilities plus a constant aggregate endowment mean every agent’s consumption is constant across dates and states.', 'Then $q_t^0(s^t) = \\beta^t\\pi_t(s^t)$ (normalised), and the budget constraint gives $c^i = (1-\\beta)\\sum_t\\sum_{s^t}\\beta^t\\pi_t(s^t)y_t^i(s^t)$, equation (8.6.4). Agents differ in consumption only through the value of their endowments.']" />
    </section>

  <EquationDrawer :chapter="8" />
  </div>
</template>

<style scoped>
.ch-header { border-bottom: 1px solid var(--border); padding-bottom: 20px; }
.ch-num { font-size: 11px; color: var(--accent); font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; margin-bottom: 4px; }
.ch-title { font-size: 26px; font-weight: 700; color: var(--text); margin-bottom: 6px; }
.ch-subtitle { font-size: 14px; color: var(--muted); }
.section { display: flex; flex-direction: column; gap: 18px; }
.section-title { font-size: 16px; font-weight: 700; color: var(--text); display: flex; align-items: center; gap: 10px; flex-wrap: wrap; }
.section-badge { font-size: 10px; font-weight: 700; color: var(--accent); background: color-mix(in srgb, var(--accent) 12%, transparent); border: 1px solid var(--accent); border-radius: 4px; padding: 2px 7px; letter-spacing: 0.05em; }
.section-desc { font-size: 13px; color: var(--muted); line-height: 1.6; max-width: 720px; }
.eq-row { display: flex; gap: 12px; flex-wrap: wrap; }
.eq-row > * { flex: 1; min-width: 220px; }
.eq-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(280px, 1fr)); gap: 12px; }
.controls-row { display: flex; gap: 24px; flex-wrap: wrap; align-items: flex-start; }
.slider-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; max-width: 520px; }
.stats-col { display: flex; flex-direction: column; gap: 10px; min-width: 200px; }
.stat-card { background: var(--card); border: 1px solid var(--border); border-radius: var(--radius); padding: 10px 14px; }
.stat-label { font-size: 11px; color: var(--muted); margin-bottom: 3px; }
.stat-val { font-size: 18px; font-weight: 700; color: var(--text); font-family: var(--font-mono); }
.chart-panel { background: var(--card); border: 1px solid var(--border); border-radius: var(--radius-lg); padding: 14px; display: flex; flex-direction: column; gap: 8px; }
.chart-title { font-size: 11px; color: var(--muted); font-weight: 600; letter-spacing: 0.04em; }
.chart-note { font-size: 12px; color: var(--dim); line-height: 1.5; margin: 0; max-width: 460px; }
.crosslink-card { background: var(--card); border: 1px solid var(--border); border-left: 3px solid var(--cyan); border-radius: var(--radius); padding: 14px 18px; display: flex; flex-direction: column; gap: 8px; }
.crosslink-header { display: flex; align-items: center; gap: 8px; }
.crosslink-icon { font-size: 16px; color: var(--cyan); }
.crosslink-label { font-size: 13px; font-weight: 700; color: var(--cyan); }
.crosslink-body { font-size: 13px; color: var(--muted); line-height: 1.6; margin: 0; }
.crosslink-badges { display: flex; gap: 8px; flex-wrap: wrap; }
.xlink-badge { font-size: 11px; padding: 2px 9px; background: color-mix(in srgb, var(--cyan) 12%, transparent); border: 1px solid var(--cyan); border-radius: 20px; color: var(--cyan); }
.mono { font-family: var(--font-mono); }
.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; margin-top: 12px; }
.stats-row { display: flex; gap: 10px; flex-wrap: wrap; }
.stats-row .stat-card { flex: 1; min-width: 150px; }
.params-wide { max-width: none; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); }
</style>