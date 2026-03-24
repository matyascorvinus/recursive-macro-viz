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
</style>