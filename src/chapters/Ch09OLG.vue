<script setup lang="ts">
/**
 * Chapter 9: Overlapping Generations
 * Visualizations:
 *   1. Diamond OLG Phase Diagram — k_{t+1} = s(w(k_t), r(k_t)), animated dynamics (flagship)
 *   2. Dynamic Efficiency — Golden Rule vs OLG steady state, c = f(k) - δk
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
const sigma = ref(1.5)
const delta = ref(0.08)
const k0    = ref(0.10)

// ═══════════════════════════════════════════════════════════════
// SECTION 1: PHASE DIAGRAM
// ═══════════════════════════════════════════════════════════════

function wage(k: number, a: number): number {
  return (1 - a) * Math.pow(Math.max(k, 1e-9), a)
}
function interest(k: number, a: number, d: number): number {
  return a * Math.pow(Math.max(k, 1e-9), a - 1) - d
}
function optSave(w: number, r: number, b: number, s: number): number {
  if (w <= 0) return 0
  const br = Math.pow(Math.max(b, 1e-9), -1 / s)
  const rr = Math.pow(Math.max(1 + r, 1e-9), (s - 1) / s)
  return Math.max(w / (1 + br * rr), 0)
}
function kNext(k: number, a: number, b: number, s: number, d: number): number {
  return optSave(wage(k, a), interest(k, a, d), b, s)
}

const kStar = computed(() => {
  const a = alpha.value, b = beta.value, s = sigma.value, d = delta.value
  let lo = 1e-6, hi = 5.0
  for (let i = 0; i < 60; i++) {
    const mid = (lo + hi) / 2
    if (kNext(mid, a, b, s, d) > mid) lo = mid; else hi = mid
  }
  return (lo + hi) / 2
})

const pdMargin = { top: 24, right: 24, bottom: 48, left: 56 }
const pdW = 480, pdH = 400
const pdIW = pdW - pdMargin.left - pdMargin.right
const pdIH = pdH - pdMargin.top  - pdMargin.bottom

const kMax = computed(() => Math.max(kStar.value * 2.5, 0.5))
const xSc = computed(() => d3.scaleLinear([0, kMax.value], [0, pdIW]))
const ySc = computed(() => d3.scaleLinear([0, kMax.value], [pdIH, 0]))
const xTicks = computed(() => xSc.value.ticks(5))
const yTicks = computed(() => ySc.value.ticks(5))

const kNextPath = computed(() => {
  const a = alpha.value, b = beta.value, s = sigma.value, d = delta.value
  return Array.from({ length: 121 }, (_, i) => i / 120 * kMax.value * 0.98).map((k, i) => {
    const kp = kNext(k, a, b, s, d)
    return `${i === 0 ? 'M' : 'L'}${xSc.value(k)},${ySc.value(Math.min(kp, kMax.value))}`
  }).join(' ')
})

const diagPath = computed(() =>
  `M${xSc.value(0)},${ySc.value(0)} L${xSc.value(kMax.value)},${ySc.value(kMax.value)}`
)

// Animation state managed by useAnimation
const kPath = ref<number[]>([k0.value])
const MAX_ITER = 30

const anim = useAnimation({
  maxIter: MAX_ITER,
  frameMs: 220,
  onStep: () => {
    const last = kPath.value[kPath.value.length - 1]
    const next = kNext(last, alpha.value, beta.value, sigma.value, delta.value)
    kPath.value = [...kPath.value, Math.min(next, kMax.value * 0.99)]
  },
})

onUnmounted(() => anim.reset())

function onReset() {
  anim.reset()
  kPath.value = [k0.value]
}

const cobwebPath = computed(() => {
  const pts = kPath.value
  if (pts.length < 2) return ''
  const segs: string[] = []
  for (let i = 0; i < pts.length - 1; i++) {
    const k = pts[i], kp = pts[i + 1]
    segs.push(`M${xSc.value(k)},${ySc.value(k)} L${xSc.value(k)},${ySc.value(kp)}`)
    segs.push(`L${xSc.value(kp)},${ySc.value(kp)}`)
  }
  return segs.join(' ')
})

const kStarX = computed(() => xSc.value(kStar.value))
const kStarY = computed(() => ySc.value(kStar.value))

// ═══════════════════════════════════════════════════════════════
// SECTION 2: DYNAMIC EFFICIENCY / GOLDEN RULE
// ═══════════════════════════════════════════════════════════════

const kGR = computed(() => Math.pow(alpha.value / delta.value, 1 / (1 - alpha.value)))

const grMargin = { top: 24, right: 24, bottom: 48, left: 60 }
const grW = 420, grH = 320
const grIW = grW - grMargin.left - grMargin.right
const grIH = grH - grMargin.top  - grMargin.bottom

const grKMax = computed(() => Math.max(kGR.value * 2, kStar.value * 1.5, 1.0))
const grCMax = computed(() => {
  let maxC = 0
  for (let i = 1; i <= 100; i++) {
    const k = (i / 100) * grKMax.value
    const c = Math.pow(k, alpha.value) - delta.value * k
    if (c > maxC) maxC = c
  }
  return maxC * 1.2
})

const grXSc = computed(() => d3.scaleLinear([0, grKMax.value], [0, grIW]))
const grYSc = computed(() => d3.scaleLinear([0, Math.max(grCMax.value, 0.01)], [grIH, 0]))
const grXTicks = computed(() => grXSc.value.ticks(5))
const grYTicks = computed(() => grYSc.value.ticks(5))

const grCPath = computed(() => {
  return Array.from({ length: 120 }, (_, i) => (i + 1) / 120 * grKMax.value * 0.98).map((k, i) => {
    const c = Math.pow(k, alpha.value) - delta.value * k
    return `${i === 0 ? 'M' : 'L'}${grXSc.value(k)},${grYSc.value(Math.max(c, 0))}`
  }).join(' ')
})

const cStar = computed(() => Math.max(Math.pow(kStar.value, alpha.value) - delta.value * kStar.value, 0))
const cGR   = computed(() => Math.max(Math.pow(kGR.value,   alpha.value) - delta.value * kGR.value,   0))
const isInefficient = computed(() => kStar.value > kGR.value)

const grKStarX = computed(() => grXSc.value(Math.min(kStar.value, grKMax.value * 0.99)))
const grKGRX   = computed(() => grXSc.value(Math.min(kGR.value,   grKMax.value * 0.99)))
const grCStar  = computed(() => grYSc.value(cStar.value))
const grCGR    = computed(() => grYSc.value(cGR.value))

const inefPath = computed(() => {
  if (!isInefficient.value) return ''
  const klo = kStar.value, khi = Math.min(kGR.value, grKMax.value)
  const N = 40
  const top: string[] = []
  const bot: string[] = []
  for (let i = 0; i <= N; i++) {
    const k = klo + (i / N) * (khi - klo)
    const c = Math.pow(k, alpha.value) - delta.value * k
    top.push(`${i === 0 ? 'M' : 'L'}${grXSc.value(k)},${grYSc.value(Math.max(c, 0))}`)
    bot.unshift(`${grXSc.value(k)},${grYSc.value(0)}`)
  }
  return top.join(' ') + ' L' + bot.join(' L') + ' Z'
})
</script>

<template>
  <div class="chapter-page">
    <header class="ch-header">
      <div class="ch-num mono">Chapter 9</div>
      <h1 class="ch-title">Overlapping Generations</h1>
      <p class="ch-subtitle">Diamond OLG equilibrium, savings dynamics, dynamic efficiency, golden rule</p>
    </header>

    <ChapterIntro
      overview="The overlapping generations (OLG) model places two cohorts — young workers and old retirees — in each period. Unlike the infinitely-lived representative agent, OLG economies can be dynamically inefficient: the capital stock may exceed the Golden Rule level, with everyone made better off by transferring resources from old to young. This is the theoretical foundation for Social Security and intergenerational redistribution."
      :keyIdeas="[
        'Young agents earn wage w(k_t), save s_t, and consume when old. Capital market clearing k_{t+1} = s_t gives the law of motion. The OLG steady state k* solves k = s(w(k)) — it can lie above or below the Golden Rule.',
        'The Golden Rule capital stock k_GR maximizes steady-state consumption: f\'(k_GR) = δ (or n+δ with growth). If k* > k_GR, the economy is dynamically inefficient — investing less would increase consumption for all generations.',
        'Dynamic inefficiency is possible in OLG because there is no bequest motive connecting generations. Each generation saves \'too much\' since they can\'t leave assets to future generations that they care about.',
        'Social Security (pay-as-you-go transfers from young to old) can improve welfare in a dynamically inefficient economy by effectively reducing over-saving — but in an efficient economy it crowds out capital.'
      ]"
    />

    <!-- SECTION 1: PHASE DIAGRAM -->
    <section class="section">
      <h2 class="section-title">
        Diamond OLG: Phase Diagram &amp; Capital Dynamics
        <span class="section-badge">FLAGSHIP VISUALIZATION</span>
      </h2>
      <p class="section-desc">
        Young agents work, earn wage w(k<sub>t</sub>), and save optimally under CRRA preferences.
        Capital market clearing requires k<sub>t+1</sub> = s<sub>t</sub>. The phase diagram shows
        the law of motion — the crossing with the 45° line is the OLG steady state k*.
      </p>

      <div class="eq-grid">
        <EquationCard
          latex="U^i(c^i) = u(c_i^i) + u(c_{i+1}^i), \quad i \geq 1"
          label="9.1.1a — OLG preferences"
          tag="9.1.1a"
          description="Agent i lives for two periods: young (period i) and old (period i+1)"
          purpose="Defines lifetime utility for generation i: they care only about consumption when young and when old."
          intuition="The two-period structure is what makes OLG different from the Ramsey model. Agents don't care about future generations' welfare (no bequest motive), so they save 'just enough' for their own retirement — potentially too much from a social standpoint."
          notation="U^i — lifetime utility of generation i; c_i^i — consumption when young; c_{i+1}^i — consumption when old; u(·) — period utility function"
        />
        <EquationCard
          latex="c_i^i + \frac{m_i^i}{p_i} \leq y_i^i \qquad c_{i+1}^i \leq \frac{m_i^i}{p_{i+1}} + y_{i+1}^i"
          label="9.4.1–9.4.2 — OLG budget with money"
          tag="9.4.1"
          description="Young saves in currency; old decumulates — fiat money valued in OLG when r < n"
          :color="colors.cyan"
          purpose="The young save by holding money; the old redeem money for goods. Money is the only store of value."
          intuition="Money has value in OLG because the young are willing to hold it in exchange for goods from the old next period. This works as an equilibrium because the chain never ends — but there is also an equilibrium where money has no value (sunspot)."
          notation="m_i^i — money held by generation i when young; p_i — price level; y_i^i — young-period endowment; y_{i+1}^i — old-period endowment"
        />
        <EquationCard
          latex="f(R)(1-R) = d"
          label="9.5.5a — Seigniorage Laffer curve"
          tag="9.5.5a"
          description="Steady-state deficit d financed by inflation tax; two solutions R_lo < 1 < R_hi"
          :highlight="true"
          :color="colors.yellow"
          purpose="Relates government revenue from money creation to the inflation rate — a Laffer curve with a revenue-maximizing peak."
          intuition="Higher inflation reduces real money demand f(R), so even though each unit is taxed more, there are fewer units. Revenue first rises then falls with inflation. The peak gives the maximum feasible seigniorage."
          notation="f(R) — real money demand as function of gross inflation R; d — government deficit; R — gross inflation rate (R = 1+π)"
        />
      </div>

      <div class="eq-row">
        <EquationCard
          :latex="'s_t = \\dfrac{w_t}{1 + \\beta^{-1/\\sigma}(1+r_{t+1})^{(\\sigma-1)/\\sigma}}'"
          label="Optimal saving (Euler)"
          purpose="Gives the closed-form saving rate when preferences are CRRA and factor prices follow from Cobb-Douglas production."
          intuition="The saving rate s_t = w_t/(1 + β^{-1/σ}(1+r_{t+1})^{(σ-1)/σ}) depends on the expected return r_{t+1} in a way controlled by σ. When σ = 1 (log utility), the denominator simplifies to 1+1/β — a constant saving rate."
          notation="s_t — savings of generation t; w_t — wage income when young; β — discount factor; σ — CRRA coefficient; r_{t+1} — return to capital when old"
        />
        <EquationCard
          :latex="'k_{t+1} = s\\bigl(w(k_t),\\, r(k_t)\\bigr)'"
          label="Law of motion"
          :highlight="true"
          :color="colors.accent"
          purpose="Closes the OLG model: all saving by the young becomes next period's capital stock."
          intuition="Because the old dissave completely and there is no other asset, capital equals the savings of the young. This simple equation contains the entire dynamics of the model — given k_t, wages and returns are determined, saving follows, and k_{t+1} is pinned down."
          notation="k_{t+1} — capital per worker next period; s(·,·) — saving function; w(k_t) — competitive wage; r(k_t) — competitive return"
        />
        <EquationCard
          :latex="'w(k)=(1-\\alpha)k^\\alpha,\\quad r(k)=\\alpha k^{\\alpha-1}-\\delta'"
          label="Factor prices"
          :color="colors.cyan"
          purpose="Gives the competitive wage and net return on capital that link the young's saving decision to the inherited capital stock."
          intuition="Firms pay each factor its marginal product of f(k) = k^α. A higher k_t raises the wage, so the young earn and save more, but lowers the return they will receive, which is the feedback that bends the law of motion k_{t+1} = s(w(k_t), r(k_t)). The wage is labour's share (1 − α) of output and goes entirely to the young; capital income goes to the old who own k_t. Raising α shifts income toward the old and lowers the wage, which cuts saving and the steady-state k*."
          notation="w(k) — wage per worker (marginal product of labour); r(k) — rental rate of capital net of depreciation; k — capital per worker; \alpha — capital share; \delta — depreciation rate"
        />
      </div>

      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="alpha" :min="0.20" :max="0.50" :step="0.01" label="\alpha" />
          <SliderControl v-model="beta"  :min="0.80" :max="0.99" :step="0.01" label="\beta" />
          <SliderControl v-model="sigma" :min="0.50" :max="4.00" :step="0.10" label="\sigma" />
          <SliderControl v-model="delta" :min="0.02" :max="0.15" :step="0.01" label="\delta" />
          <SliderControl v-model="k0"   :min="0.01" :max="1.00" :step="0.01" label="k_0" />
        </div>
        <div class="stats-col">
          <div class="stat-card">
            <div class="stat-label">Steady-state k*</div>
            <div class="stat-val" :style="{ color: colors.accent }">{{ kStar.toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">w(k*)</div>
            <div class="stat-val" :style="{ color: colors.cyan }">{{ wage(kStar, alpha).toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">r(k*)</div>
            <div class="stat-val" :style="{ color: colors.yellow }">{{ interest(kStar, alpha, delta).toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Step</div>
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
        @reset="onReset"
      />

      <div class="chart-center">
        <svg viewBox="0 0 480 400" style="width:100%;height:auto;overflow:visible">
          <g :transform="`translate(${pdMargin.left},${pdMargin.top})`">
            <line v-for="t in xTicks" :key="'gx'+t" :x1="xSc(t)" y1="0" :x2="xSc(t)" :y2="pdIH" stroke="#333" stroke-width="0.5" />
            <line v-for="t in yTicks" :key="'gy'+t" x1="0" :y1="ySc(t)" :x2="pdIW" :y2="ySc(t)" stroke="#333" stroke-width="0.5" />
            <path :d="diagPath" fill="none" :stroke="colors.muted" stroke-width="1.5" stroke-dasharray="6,4" />
            <path :d="kNextPath" fill="none" :stroke="colors.accent" stroke-width="2.5" />
            <path :d="cobwebPath" fill="none" :stroke="colors.cyan" stroke-width="1.5" stroke-opacity="0.85" />
            <circle :cx="kStarX" :cy="kStarY" r="7" :fill="colors.yellow" stroke="#0d0d0d" stroke-width="1.5" />
            <text :x="kStarX + 10" :y="kStarY - 8" fill="#e0e0e0" font-size="12" font-family="monospace">k* = {{ kStar.toFixed(3) }}</text>
            <circle v-if="kPath.length > 0" :cx="xSc(kPath[0])" :cy="ySc(kPath[0])" r="5" :fill="colors.magenta" stroke="#0d0d0d" stroke-width="1" />
            <line x1="0" :y1="pdIH" :x2="pdIW" :y2="pdIH" stroke="#888" stroke-width="1.5" />
            <line x1="0" y1="0" x2="0" :y2="pdIH" stroke="#888" stroke-width="1.5" />
            <g v-for="t in xTicks" :key="'xl'+t" :transform="`translate(${xSc(t)},${pdIH})`">
              <line y2="5" stroke="#888" />
              <text y="18" text-anchor="middle" fill="#999" font-size="11">{{ t.toFixed(2) }}</text>
            </g>
            <g v-for="t in yTicks" :key="'yl'+t" :transform="`translate(0,${ySc(t)})`">
              <line x2="-5" stroke="#888" />
              <text x="-10" dy="4" text-anchor="end" fill="#999" font-size="11">{{ t.toFixed(2) }}</text>
            </g>
            <text :x="pdIW/2" :y="pdIH+40" text-anchor="middle" fill="#bbb" font-size="13">k_t (current capital)</text>
            <text :x="-42" :y="pdIH/2" text-anchor="middle" fill="#bbb" font-size="13" :transform="`rotate(-90,-42,${pdIH/2})`">k_{t+1}</text>
            <g transform="translate(10,8)">
              <line x1="0" y1="8" x2="22" y2="8" :stroke="colors.accent" stroke-width="2.5" />
              <text x="26" y="12" fill="#bbb" font-size="11">k' = s(w(k), r(k))</text>
              <line x1="0" y1="24" x2="22" y2="24" :stroke="colors.muted" stroke-width="1.5" stroke-dasharray="6,4" />
              <text x="26" y="28" fill="#bbb" font-size="11">45° line</text>
              <line x1="0" y1="40" x2="22" y2="40" :stroke="colors.cyan" stroke-width="1.5" />
              <text x="26" y="44" fill="#bbb" font-size="11">Cobweb dynamics</text>
            </g>
          </g>
        </svg>
      </div>
    </section>

    <!-- SECTION 2: DYNAMIC EFFICIENCY -->
    <section class="section">
      <h2 class="section-title">Dynamic Efficiency &amp; the Golden Rule</h2>
      <p class="section-desc">
        The Golden Rule maximises steady-state consumption c = f(k) − δk, giving k<sub>GR</sub> = (α/δ)<sup>1/(1−α)</sup>.
        If k* &gt; k<sub>GR</sub> the OLG economy is dynamically inefficient. The shaded region shows the
        consumption gain available through Pareto-improving intergenerational transfers.
      </p>

      <div class="eq-grid">
        <EquationCard
          latex="\frac{u'(c_{i+1}^i)}{u'(c_i^i)} = \alpha_i"
          label="9.2.5b — Offer curve condition"
          tag="9.2.5b"
          description="Optimal trade-off between young and old consumption; traces the offer curve"
          purpose="The young household's first-order condition; together with the budget line (9.2.5a), varying α_i traces out the offer curve e(c_i^i, c_{i+1}^i) = 0."
          intuition="Preferences u(c_i^i) + u(c_{i+1}^i) have no discounting, so the household equates the ratio of marginal utilities to the relative price α_i of old-age consumption. At α_i = 1 it consumes equally in both periods, as in the high-interest-rate equilibrium H with c = 0.5. Autarky (equilibrium L) needs α = u'(ε)/u'(1 − ε) > 1: the gross interest rate 1/α must fall below 1 to kill all trade. Each α_i is the slope of a budget line through the endowment point, and the tangency it picks out is one point on the offer curve."
          notation="u'(c_{i+1}^i) — marginal utility of the generation born at i when old; u'(c_i^i) — marginal utility of that generation when young; \alpha_i — q⁰ᵢ₊₁/q⁰ᵢ, price of a time i+1 good in time i goods (reciprocal of the gross one-period interest rate)"
          :color="colors.muted"
        />
      </div>

      <div class="eq-row">
        <EquationCard
          :latex="'c = k^\\alpha - \\delta k'"
          label="Steady-state consumption"
          purpose="Steady-state aggregate consumption per worker: output minus the investment needed to replace depreciated capital, with no population growth."
          intuition="In a steady state the capital stock is constant, so gross investment only covers depreciation δk and everything else is eaten by the young and the old together. Consumption is hump-shaped in k: it rises while the marginal product αk^{α−1} exceeds δ and falls after that. This is the orange curve in the chart, and the competitive k* is the cyan marker on it."
          notation="c — steady-state consumption per worker (young plus old); k — steady-state capital per worker; \alpha — capital share; \delta — depreciation rate"
        />
        <EquationCard
          :latex="'k_{GR} = \\left(\\frac{\\alpha}{\\delta}\\right)^{\\!1/(1-\\alpha)}'"
          label="Golden Rule"
          :highlight="true"
          :color="colors.yellow"
          purpose="The capital stock that maximises steady-state consumption, found by setting dc/dk = αk^{α−1} − δ = 0."
          intuition="At k_GR the net return on capital r(k) = αk^{α−1} − δ equals the population growth rate, which is zero here. It depends only on technology (α, δ), not on preferences: β and σ move the competitive k* but leave k_GR where it is. A higher α raises k_GR and a higher δ lowers it."
          notation="k_{GR} — Golden Rule capital per worker; \alpha — capital share; \delta — depreciation rate"
        />
        <EquationCard
          :latex="'k^* > k_{GR} \\Rightarrow \\text{Inefficient}'"
          label="Efficiency test"
          :color="isInefficient ? colors.magenta : colors.green"
          purpose="Diamond's (1965) test for dynamic inefficiency: a competitive steady state with more capital than the Golden Rule is Pareto-inefficient."
          intuition="k* > k_GR is the same as r(k*) < 0: the return on capital is below the economy's growth rate. Cutting capital toward k_GR then frees resources that raise consumption at every date, including for the current old, so everyone gains. Unbacked government debt or fiat money can deliver that transfer, which is why chapter 9 finds valued currency only in low-interest-rate economies. This matches the Balasko-Shell criterion (9.7.18): with a constant negative net rate, the sum of compounded gross interest rates stays finite, so the allocation is not optimal."
          notation="k^* — competitive steady-state capital per worker; k_{GR} — Golden Rule capital per worker"
        />
      </div>

      <div class="chart-center" style="display:flex;gap:32px;align-items:flex-start;flex-wrap:wrap">
        <svg viewBox="0 0 420 320" style="width:100%;height:auto;overflow:visible">
          <g :transform="`translate(${grMargin.left},${grMargin.top})`">
            <line v-for="t in grXTicks" :key="'grx'+t" :x1="grXSc(t)" y1="0" :x2="grXSc(t)" :y2="grIH" stroke="#333" stroke-width="0.5" />
            <line v-for="t in grYTicks" :key="'gry'+t" x1="0" :y1="grYSc(t)" :x2="grIW" :y2="grYSc(t)" stroke="#333" stroke-width="0.5" />
            <path :d="inefPath" fill="#f59e42" fill-opacity="0.18" />
            <path :d="grCPath" fill="none" :stroke="colors.accent" stroke-width="2.5" />
            <line v-if="grKStarX < grIW * 1.02" :x1="grKStarX" y1="0" :x2="grKStarX" :y2="grIH" :stroke="colors.cyan" stroke-width="1.5" stroke-dasharray="5,3" />
            <circle v-if="grKStarX < grIW * 1.02" :cx="grKStarX" :cy="grCStar" r="6" :fill="colors.cyan" stroke="#0d0d0d" stroke-width="1.5" />
            <line v-if="grKGRX < grIW * 1.02" :x1="grKGRX" y1="0" :x2="grKGRX" :y2="grIH" :stroke="colors.yellow" stroke-width="1.5" stroke-dasharray="5,3" />
            <circle v-if="grKGRX < grIW * 1.02" :cx="grKGRX" :cy="grCGR" r="6" :fill="colors.yellow" stroke="#0d0d0d" stroke-width="1.5" />
            <line x1="0" :y1="grIH" :x2="grIW" :y2="grIH" stroke="#888" stroke-width="1.5" />
            <line x1="0" y1="0" x2="0" :y2="grIH" stroke="#888" stroke-width="1.5" />
            <g v-for="t in grXTicks" :key="'grxl'+t" :transform="`translate(${grXSc(t)},${grIH})`">
              <line y2="5" stroke="#888" />
              <text y="18" text-anchor="middle" fill="#999" font-size="11">{{ t.toFixed(2) }}</text>
            </g>
            <g v-for="t in grYTicks" :key="'gryl'+t" :transform="`translate(0,${grYSc(t)})`">
              <line x2="-5" stroke="#888" />
              <text x="-10" dy="4" text-anchor="end" fill="#999" font-size="11">{{ t.toFixed(2) }}</text>
            </g>
            <text :x="grIW/2" :y="grIH+40" text-anchor="middle" fill="#bbb" font-size="13">k (capital)</text>
            <text :x="-40" :y="grIH/2" text-anchor="middle" fill="#bbb" font-size="13" :transform="`rotate(-90,-40,${grIH/2})`">c = f(k) − δk</text>
            <g :transform="`translate(${grIW - 130}, 8)`">
              <circle cx="8" cy="8" r="5" :fill="colors.cyan" />
              <text x="18" y="12" fill="#bbb" font-size="10">k* = {{ kStar.toFixed(3) }}</text>
              <circle cx="8" cy="24" r="5" :fill="colors.yellow" />
              <text x="18" y="28" fill="#bbb" font-size="10">k_GR = {{ kGR.toFixed(3) }}</text>
            </g>
          </g>
        </svg>

        <div class="stats-col">
          <div class="stat-card">
            <div class="stat-label">k*</div>
            <div class="stat-val" :style="{ color: colors.cyan }">{{ kStar.toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">k_GR</div>
            <div class="stat-val" :style="{ color: colors.yellow }">{{ kGR.toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">c* (OLG SS)</div>
            <div class="stat-val" :style="{ color: colors.accent }">{{ cStar.toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">c_GR (Golden Rule)</div>
            <div class="stat-val" :style="{ color: colors.yellow }">{{ cGR.toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Efficiency</div>
            <div class="stat-val" :style="{ color: isInefficient ? colors.magenta : colors.green }">
              {{ isInefficient ? 'INEFFICIENT' : 'EFFICIENT' }}
            </div>
          </div>
        </div>
      </div>
    </section>

  <EquationDrawer :chapter="9" />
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
.stat-val { font-size: 18px; font-family: monospace; font-weight: 600; }
.chart-center { display: flex; justify-content: center; margin-top: 16px; }
.mono { font-family: monospace; }
</style>