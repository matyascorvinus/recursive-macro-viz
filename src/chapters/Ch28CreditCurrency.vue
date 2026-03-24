<script setup lang="ts">
// Chapter 28: Credit and Currency
// Townsend turnpike model, inside vs outside money, real bills doctrine, banking fragility
import { ref, computed, watch, onUnmounted } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import StepAnimator from '@/components/StepAnimator.vue'
import { colors } from '@/theme/anthropic'
import type { AnimationState } from '@/composables/useAnimation'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'

// ── Section 1: Townsend Turnpike Model ────────────────────────────────────
// Two types of agents: traders (move between locations) + farmers (stay put)
// Traders cannot use credit (no enforcement across locations) — must use currency
// Money demand: M/P = c_trader · N_trader (real balances for transactions)
// Return on money: Q = 1/(1+π)
// Velocity: V = PY/M = (c_t·N_t + c_f·N_f) / (c_t·N_t)  ≈ 1 + (c_f·N_f)/(c_t·N_t)

const piInfl      = ref(0.05)   // inflation rate π
const xiCredit    = ref(0.02)   // monitoring cost for credit ξ
const yRatio      = ref(2.0)    // y_farmer / y_trader income ratio
const nTrader     = ref(0.4)    // fraction of population that are traders

// Return on money
const qMoney = computed(() => 1 / (1 + piInfl.value))

// Credit is used by farmers (stationary, enforceable) — cost = ξ per unit
// Currency is used by traders (mobile, non-enforceable)
// Equilibrium: agents use credit iff return on credit > return on money, net of cost
// Credit share: σ_c = fraction of transactions using credit
// If π > ξ (holding money more costly than credit monitoring): farmers switch to credit
const creditShare = computed(() => {
  // Farmers always prefer credit if π > ξ (money cost exceeds monitoring cost)
  // Traders always use currency (enforcement impossible)
  const farmersCreditPref = piInfl.value > xiCredit.value ? 1.0 : 0.0
  const farmerShare = 1 - nTrader.value
  const traderShare = nTrader.value
  // Total credit transactions = farmer credit share * farmer income weight
  const farmerIncome = farmerShare * yRatio.value
  const traderIncome = traderShare * 1.0
  const total = farmerIncome + traderIncome
  return (farmersCreditPref * farmerIncome) / total
})

const currencyShare = computed(() => 1 - creditShare.value)

// Velocity: V = PY/M; currency users = traders + (1-σ_c) * farmers
// M/P = c_trader demand; at higher π, fewer use currency → V rises
const velocity = computed(() => {
  // V = 1 / currencyShare (normalised: if all use currency V=1, if half use credit V=2)
  return currencyShare.value > 0.001 ? 1 / currencyShare.value : 50
})

// Friedman rule: π = -r → Q = 1/(1-r) ≈ 1+r
// At Friedman rule money and credit are equivalent
const friedmanPi = -0.03  // approximate (r = 3%)

// Chart geometry for turnpike
const SVG1_W = 500, SVG1_H = 280
const mg1 = { top: 24, right: 24, bottom: 44, left: 58 }
const PI_RANGE: [number, number] = [-0.05, 0.5]

const xS1 = computed(() => d3.scaleLinear(PI_RANGE, [mg1.left, SVG1_W - mg1.right]))
const yS1V = computed(() => d3.scaleLinear([0, 6], [SVG1_H - mg1.bottom, mg1.top]))
const yS1C = computed(() => d3.scaleLinear([0, 1.05], [SVG1_H - mg1.bottom, mg1.top]))

// Velocity curve vs π (holding ξ and yRatio fixed, vary π)
const velPath = computed(() => {
  const xi = xiCredit.value
  const yr = yRatio.value
  const nt = nTrader.value
  const pts = d3.range(PI_RANGE[0], PI_RANGE[1] + 0.005, 0.005).map(pi => {
    const farmerCredit = pi > xi ? 1.0 : 0.0
    const farmerShare = 1 - nt
    const fi = farmerShare * yr
    const ti = nt * 1.0
    const total = fi + ti
    const cs = (farmerCredit * fi) / total
    const vv = cs < 0.999 ? 1 / (1 - cs) : 50
    return [xS1.value(pi), yS1V.value(Math.min(vv, 5.5))]
  })
  return pts.map((p, i) => `${i === 0 ? 'M' : 'L'}${p[0].toFixed(1)},${p[1].toFixed(1)}`).join(' ')
})

// Credit share curve vs π
const creditPath = computed(() => {
  const xi = xiCredit.value
  const yr = yRatio.value
  const nt = nTrader.value
  const pts = d3.range(PI_RANGE[0], PI_RANGE[1] + 0.005, 0.005).map(pi => {
    const farmerCredit = pi > xi ? 1.0 : 0.0
    const farmerShare = 1 - nt
    const fi = farmerShare * yr
    const ti = nt * 1.0
    const total = fi + ti
    const cs = (farmerCredit * fi) / total
    return [xS1.value(pi), yS1C.value(cs)]
  })
  return pts.map((p, i) => `${i === 0 ? 'M' : 'L'}${p[0].toFixed(1)},${p[1].toFixed(1)}`).join(' ')
})

const xFriedman = computed(() => xS1.value(friedmanPi))
const xXi       = computed(() => xS1.value(xiCredit.value))
const xPiCur1   = computed(() => xS1.value(piInfl.value))

const xTicks1 = computed(() =>
  d3.ticks(PI_RANGE[0], PI_RANGE[1], 8).map(v => ({ v: `${(v * 100).toFixed(0)}%`, x: xS1.value(v), y: SVG1_H - mg1.bottom })))
const yTicksV = computed(() =>
  [1, 2, 3, 4, 5].map(v => ({ v: `${v}`, x: mg1.left, y: yS1V.value(v) })))

// ── Section 2: Inside vs Outside Money & Banking Fragility ─────────────────
// Outside money M (fiat, government-created)
// Inside money: bank deposits D, backed by loans L + reserves R_r
// Balance sheet: D = L + R_r
// Money multiplier: M2 = M + D = M·(1 + 1/rr) where rr = reserve ratio = R_r/D

const outsideM   = ref(100)    // outside money M (normalised)
const reserveRr  = ref(0.10)   // reserve ratio rr
const productivity = ref(1.0)  // output Y (for quantity theory)

const deposits  = computed(() => outsideM.value / reserveRr.value - outsideM.value)
const loans     = computed(() => deposits.value * (1 - reserveRr.value))
const m2        = computed(() => outsideM.value + deposits.value)
const multiplier = computed(() => m2.value / outsideM.value)

// Quantity theory: P = M2·V / Y (with V = 1 normalised)
const priceLevel = computed(() => m2.value / (productivity.value * 100))

// Multiplier curve vs reserve ratio
const SVG2_W = 500, SVG2_H = 260
const mg2 = { top: 24, right: 24, bottom: 44, left: 58 }

const xS2 = computed(() => d3.scaleLinear([0.01, 1.0], [mg2.left, SVG2_W - mg2.right]))
const yS2 = computed(() => d3.scaleLinear([0, 105], [SVG2_H - mg2.bottom, mg2.top]))

const multPath = computed(() => {
  const pts = d3.range(0.01, 1.01, 0.01).map(rr => {
    const mult = 1 / rr
    return [xS2.value(rr), yS2.value(Math.min(mult, 100))]
  })
  return pts.map((p, i) => `${i === 0 ? 'M' : 'L'}${p[0].toFixed(1)},${p[1].toFixed(1)}`).join(' ')
})

const xRrCur = computed(() => xS2.value(reserveRr.value))
const yMultCur = computed(() => yS2.value(Math.min(multiplier.value, 100)))

const xTicks2 = computed(() =>
  d3.ticks(0.1, 1.0, 9).map(v => ({ v: `${(v * 100).toFixed(0)}%`, x: xS2.value(v), y: SVG2_H - mg2.bottom })))
const yTicks2 = computed(() =>
  [1, 5, 10, 20, 50, 100].filter(v => v <= multiplier.value * 1.3 + 2)
    .map(v => ({ v: `${v}x`, x: mg2.left, y: yS2.value(Math.min(v, 100)) })))

// ── Section 3: Banking Crisis Animation (simplified bank run) ──────────────
// Reserve shock → depositors withdraw → bank liquidates loans → fire sale
// Fragility threshold: when rr < rr_critical, bank cannot meet withdrawal demand

const MAX_ITER2 = 30
const iter2    = ref(0)
const running2 = ref(false)
let timer2: ReturnType<typeof setInterval> | null = null

const animState2 = computed<AnimationState>(() =>
  iter2.value === 0 ? 'idle' : running2.value ? 'playing' : iter2.value >= MAX_ITER2 ? 'done' : 'paused')

function step2()  { if (iter2.value < MAX_ITER2) iter2.value++ }
function start2() {
  if (iter2.value >= MAX_ITER2) return
  running2.value = true
  timer2 = setInterval(() => {
    if (iter2.value >= MAX_ITER2) { stop2(); return }
    iter2.value++
  }, 120)
}
function stop2() {
  running2.value = false
  if (timer2) { clearInterval(timer2); timer2 = null }
}
function reset2() { stop2(); iter2.value = 0 }

onUnmounted(() => { if (timer2) clearInterval(timer2) })

const rrShock    = ref(0.05)   // initial reserve shock Δrr
const withdrawFrac = ref(0.15) // fraction of depositors withdrawing per period

// Simulate bank run: rr declines as depositors withdraw
// At each period: rr_t = rr_0 - cumulative withdrawals (as fraction of deposits)
// If rr_t < 0: bank fails (fire sale, resolution)
function computeRunPath(rr0: number, wf: number, shock: number): Array<{t: number; rr: number; deposits: number; failed: boolean}> {
  const result = []
  let rrCur = rr0 - shock
  let dep = 1.0  // normalised deposits = 1
  for (let t = 0; t <= MAX_ITER2; t++) {
    const failed = rrCur < 0.005
    result.push({ t, rr: Math.max(rrCur, 0), deposits: Math.max(dep, 0), failed })
    if (failed) {
      for (let tt = t + 1; tt <= MAX_ITER2; tt++) result.push({ t: tt, rr: 0, deposits: 0, failed: true })
      break
    }
    // Withdrawals accelerate as rr declines (panic dynamic)
    const panicMultiplier = rrCur < 0.05 ? 3.0 : rrCur < 0.10 ? 1.5 : 1.0
    const withdrawn = Math.min(wf * panicMultiplier * dep, dep * rrCur)
    dep -= withdrawn
    rrCur = dep > 0.001 ? (rrCur * (dep + withdrawn) - withdrawn) / dep : 0
  }
  return result
}

const runPath = computed(() => computeRunPath(reserveRr.value, withdrawFrac.value, rrShock.value))

const SVG3_W = 500, SVG3_H = 240
const mg3 = { top: 20, right: 24, bottom: 44, left: 58 }

const xS3 = computed(() => d3.scaleLinear([0, MAX_ITER2], [mg3.left, SVG3_W - mg3.right]))
const yS3 = computed(() => d3.scaleLinear([0, 1.05], [SVG3_H - mg3.bottom, mg3.top]))

const rrRunPath = computed(() => {
  const pts = runPath.value.slice(0, iter2.value + 1)
  return pts.map((p, i) => `${i === 0 ? 'M' : 'L'}${xS3.value(p.t).toFixed(1)},${yS3.value(p.rr / reserveRr.value).toFixed(1)}`).join(' ')
})

const depRunPath = computed(() => {
  const pts = runPath.value.slice(0, iter2.value + 1)
  return pts.map((p, i) => `${i === 0 ? 'M' : 'L'}${xS3.value(p.t).toFixed(1)},${yS3.value(p.deposits).toFixed(1)}`).join(' ')
})

const failPeriod = computed(() => runPath.value.find(p => p.failed)?.t ?? null)
const bankFailed = computed(() => failPeriod.value !== null && iter2.value >= (failPeriod.value ?? MAX_ITER2))

const xTicks3 = computed(() =>
  d3.ticks(0, MAX_ITER2, 6).map(v => ({ v, x: xS3.value(v), y: SVG3_H - mg3.bottom })))

watch([reserveRr, rrShock, withdrawFrac], () => reset2())

// Equations
const eqTurnpike   = 'Q = \\frac{1}{1+\\pi},\\quad \\text{use currency iff } \\pi < \\xi'
const eqVelocity   = 'V = \\frac{PY}{M} = \\frac{1}{\\sigma_{\\text{currency}}(\\pi,\\xi)}'
const eqMult       = 'M_2 = M \\cdot \\frac{1}{rr},\\quad P = \\frac{M_2 \\cdot V}{Y}'
const eqRealBills  = 'D_t \\leq L_t + R_t,\\quad rr = R_t/D_t \\;\\text{(fragility when } rr\\to 0\\text{)}'
// Additional catalog equations — Ch28
// Pareto social welfare (28.3.1)
const eqPareto = '\\theta \\sum_{t=0}^{\\infty} \\beta^t u(c_t^o) + (1-\\theta) \\sum_{t=0}^{\\infty} \\beta^t u(c_t^e)'
// Market clearing (28.3.2)
const eqMktClear = 'c_t^o + c_t^e = 1, \\quad t \\geq 0'
// Complete-markets equilibrium consumption (28.3.5)
const eqCMEq = 'c^o = \\dfrac{1}{\\beta+1}, \\qquad c^e = \\dfrac{\\beta}{\\beta+1}'
// Price level under monetary economy (28.4.5)
const eqPriceLevel = 'p = \\dfrac{M}{N(1-c_0)}'
// Inflationary finance government budget (28.7.2)
const eqInflFin = '\\tilde{m}_t = R_{t-1}\\tilde{m}_{t-1} + g'
// Friedman rule condition (28.6.4)
const eqFriedmanCond = '\\dfrac{u\'(c_0)}{\\beta u\'(1-c_0)} = 1'
// Commodity money equilibrium allocation (28.7.4)
const eqCommodMoney = '\\beta R = \\dfrac{u\'(c_0)}{u\'(1-c_0-g)},\\quad R = \\dfrac{1-c_0-g}{1-c_0}'
</script>

<template>
  <div class="chapter-page">
    <header class="ch-header">
      <div class="ch-num mono">Chapter 28</div>
      <h1 class="ch-title">Credit and Currency</h1>
      <p class="ch-subtitle">Townsend turnpike model, inside vs outside money, real bills doctrine, banking fragility</p>
    </header>

    <ChapterIntro
      overview="Chapter 28 studies the role of money and credit in facilitating exchange. When commitment is limited and anonymity prevents intertemporal trade, money emerges as a medium of exchange. The Lagos-Wright model provides a micro-founded theory of money demand, showing how the Friedman rule (zero nominal interest) eliminates the inflation tax distortion."
      :keyIdeas="[
        'The double coincidence of wants problem: without money, barter requires each trader to want what the other has. Money solves this by being universally accepted — but its value depends entirely on the expectation that it will be accepted in the future.',
        'The Lagos-Wright model: a day market (centralized, competitive) followed by a night market (decentralized, bilateral matching). The day market resets asset holdings to a degenerate distribution, making the model tractable despite heterogeneity in the night market.',
        'The Friedman rule: set the nominal interest rate i = 0 (deflate at rate ρ). This eliminates the opportunity cost of holding money (the inflation tax) and achieves the first-best allocation. Any positive nominal rate creates an inefficient wedge.',
        'Credit vs. currency: credit eliminates the double-coincidence problem if commitment and record-keeping are possible. When anonymity is imperfect, credit and money coexist — money for anonymous transactions, credit for repeated relationships.',
      ]"
    />

    <!-- ══ Section 1: Townsend Turnpike ═════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Townsend Turnpike: Credit vs Currency</h2>
      <p class="section-desc">
        In the turnpike model, agents differ by mobility. <em>Traders</em> move across locations
        and cannot use credit (no cross-location enforcement); they must hold currency.
        <em>Farmers</em> are stationary and can access credit markets at monitoring cost ξ.
        When inflation π exceeds ξ, farmers substitute from currency to credit —
        raising velocity V = PY/M and reducing the fraction of currency transactions.
        At the <span :style="{color: colors.cyan}">Friedman Rule</span> (π = −r ≈ −3%),
        money is costless and credit is equivalent to currency.
      </p>

      <div class="s1-layout">
        <div class="controls-col">
          <SliderControl label="\pi \text{ (inflation)}" :min="-0.05" :max="0.5" :step="0.01" v-model="piInfl" />
          <SliderControl label="\xi \text{ (monitor cost)}" :min="0.0" :max="0.3" :step="0.01" v-model="xiCredit" />
          <SliderControl label="y_f/y_t \text{ (income ratio)}" :min="0.5" :max="5.0" :step="0.1" v-model="yRatio" />
          <SliderControl label="n_t \text{ (trader frac.)}" :min="0.1" :max="0.9" :step="0.05" v-model="nTrader" />

          <div class="stat-grid">
            <div class="stat-card">
              <span class="stat-label">Q = 1/(1+π)</span>
              <span class="stat-value" :style="{color: colors.accent}">{{ qMoney.toFixed(4) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">Currency share</span>
              <span class="stat-value" :style="{color: colors.yellow}">{{ (currencyShare * 100).toFixed(1) }}%</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">Credit share</span>
              <span class="stat-value" :style="{color: colors.cyan}">{{ (creditShare * 100).toFixed(1) }}%</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">Velocity V</span>
              <span class="stat-value" :style="{color: colors.green}">{{ velocity.toFixed(2) }}</span>
            </div>
          </div>

          <div class="regime-card" :class="piInfl > xiCredit ? 'regime-credit' : 'regime-currency'">
            <span class="regime-label">
              {{ piInfl > xiCredit
                ? 'π > ξ: farmers use credit (money costly)'
                : 'π ≤ ξ: all agents use currency' }}
            </span>
          </div>

          <EquationCard label="Money return &amp; threshold" :latex="eqTurnpike" />
          <EquationCard label="Velocity" :latex="eqVelocity" />
        </div>

        <!-- Turnpike chart: velocity + credit share vs π -->
        <svg class="chart-svg" viewBox="0 0 500 280" style="width:100%; height:auto">
          <!-- Grid -->
          <line v-for="t in xTicks1" :key="'gx1'+t.v"
            :x1="t.x" :y1="mg1.top" :x2="t.x" :y2="SVG1_H-mg1.bottom"
            stroke="#1a1a1a" stroke-width="0.8" />
          <line v-for="t in yTicksV" :key="'gy1'+t.v"
            :x1="mg1.left" :y1="t.y" :x2="SVG1_W-mg1.right" :y2="t.y"
            stroke="#1a1a1a" stroke-width="0.8" />

          <!-- Friedman Rule marker -->
          <line :x1="xFriedman" :y1="mg1.top" :x2="xFriedman" :y2="SVG1_H-mg1.bottom"
            :stroke="colors.cyan" stroke-width="1.2" stroke-dasharray="4,3" />
          <text :x="xFriedman+3" :y="mg1.top+12" :fill="colors.cyan" font-size="9">Friedman</text>

          <!-- Credit cost threshold ξ -->
          <line :x1="xXi" :y1="mg1.top" :x2="xXi" :y2="SVG1_H-mg1.bottom"
            :stroke="colors.yellow" stroke-width="1.2" stroke-dasharray="4,3" />
          <text :x="xXi+3" :y="mg1.top+22" :fill="colors.yellow" font-size="9">ξ</text>

          <!-- Credit share curve (right axis, 0-1) -->
          <path :d="creditPath" :stroke="colors.cyan" stroke-width="1.8" fill="none" stroke-dasharray="5,3" />

          <!-- Velocity curve (left axis, 1-5) -->
          <path :d="velPath" :stroke="colors.accent" stroke-width="2.5" fill="none" />

          <!-- Current π indicator -->
          <line :x1="xPiCur1" :y1="mg1.top" :x2="xPiCur1" :y2="SVG1_H-mg1.bottom"
            :stroke="colors.green" stroke-width="1" stroke-dasharray="3,3" opacity="0.7" />
          <circle :cx="xPiCur1" :cy="yS1V(velocity)" r="4" :fill="colors.green" />

          <!-- Legend -->
          <rect :x="SVG1_W-mg1.right-96" :y="mg1.top+4" width="90" height="34" rx="4"
            fill="#1a1815" stroke="#3a352b" stroke-width="1" />
          <line :x1="SVG1_W-mg1.right-90" :y1="mg1.top+16" :x2="SVG1_W-mg1.right-72" :y2="mg1.top+16"
            :stroke="colors.accent" stroke-width="2.5" />
          <text :x="SVG1_W-mg1.right-68" :y="mg1.top+19" fill="#ccc" font-size="9">Velocity V</text>
          <line :x1="SVG1_W-mg1.right-90" :y1="mg1.top+29" :x2="SVG1_W-mg1.right-72" :y2="mg1.top+29"
            :stroke="colors.cyan" stroke-width="1.8" stroke-dasharray="5,3" />
          <text :x="SVG1_W-mg1.right-68" :y="mg1.top+32" fill="#ccc" font-size="9">Credit share</text>

          <!-- Axes -->
          <line :x1="mg1.left" :y1="SVG1_H-mg1.bottom" :x2="SVG1_W-mg1.right" :y2="SVG1_H-mg1.bottom" stroke="#555" stroke-width="1.5" />
          <line :x1="mg1.left" :y1="mg1.top" :x2="mg1.left" :y2="SVG1_H-mg1.bottom" stroke="#555" stroke-width="1.5" />
          <g v-for="t in xTicks1" :key="'tx1'+t.v">
            <text :x="t.x" :y="SVG1_H-mg1.bottom+14" text-anchor="middle" fill="#888" font-size="10">{{ t.v }}</text>
          </g>
          <g v-for="t in yTicksV" :key="'ty1v'+t.v">
            <text :x="mg1.left-6" :y="t.y+4" text-anchor="end" fill="#888" font-size="10">{{ t.v }}</text>
          </g>
          <text :x="SVG1_W/2" :y="SVG1_H-6" text-anchor="middle" fill="#aaa" font-size="12">π — inflation rate</text>
          <text :x="mg1.left-44" :y="SVG1_H/2" text-anchor="middle" fill="#aaa" font-size="12"
            :transform="`rotate(-90,${mg1.left-44},${SVG1_H/2})`">Velocity / Credit share</text>
        </svg>
      </div>

      <div class="eq-grid">
        <EquationCard label="Pareto social welfare (28.3.1)" :latex="eqPareto" tag="28.3.1" description="Planner's objective: weight θ on odd agents, (1−θ) on even agents."
          purpose="Defines the social planner's objective as a weighted sum of odd and even agents' utilities."
          intuition="By varying the welfare weight θ, the planner traces out the Pareto frontier. The competitive monetary equilibrium corresponds to a specific θ — typically not equal to 1/2, meaning the market may not implement the symmetric optimum."
          notation="W — social welfare; θ — welfare weight on odd agents; U^odd, U^even — lifetime utilities of odd and even agents"
        />
        <EquationCard label="Market clearing (28.3.2)" :latex="eqMktClear" tag="28.3.2" color="cyan" description="Goods market clears each period: odd and even consumption sum to aggregate endowment."
          purpose="Goods market clearing: the total endowment is allocated between odd and even agents each period."
          intuition="In a pure exchange economy, total endowment is fixed. Trade between agents improves allocation — young agents trade with old agents. Money facilitates this trade when double coincidence of wants fails."
          notation="c^odd, c^even — consumption of odd and even agents; ω — total endowment; t — time period"
        />
        <EquationCard label="Complete-markets CE (28.3.5)" :latex="eqCMEq" tag="28.3.5" color="yellow" description="Arrow-Debreu equilibrium: odd agents (endowed in even periods) are relatively impatient."
          purpose="The Arrow-Debreu equilibrium allocation when all contingent claims can be traded — the benchmark for efficiency."
          intuition="With complete markets, risk is fully shared and the allocation is Pareto optimal. The difference between complete-markets and monetary equilibrium reveals the welfare cost of using fiat money (which cannot condition on all states) instead of Arrow-Debreu securities."
          notation="c̄^odd, c̄^even — complete-markets consumption; β — discount factor; odd/even — timing of endowment receipt"
        />
        <EquationCard label="Friedman rule optimality (28.6.4)" :latex="eqFriedmanCond" tag="28.6.4" color="green" description="At the Friedman rule the marginal utility ratio equals β — no opportunity cost of holding money."
          purpose="The optimality condition at the Friedman rule: the marginal utility ratio equals β, eliminating the opportunity cost of money."
          intuition="The Friedman rule sets the nominal interest rate to zero: deflate at rate β to make the return on money equal the return on bonds. At this point, agents hold the socially optimal quantity of real balances — the satiation point. Any positive inflation creates a distortion."
          notation="u' — marginal utility; β — discount factor; c — consumption; M/P — real money balances; Friedman rule: i = 0"
        />
        <EquationCard label="Price level: monetary economy (28.4.5)" :latex="eqPriceLevel" tag="28.4.5" color="magenta" description="Quantity theory: price level is M divided by aggregate real demand for currency (N odd agents)."
          purpose="Determines the equilibrium price level as the ratio of money supply to aggregate real money demand."
          intuition="This is the quantity theory of money: P = M·V/Y. In the Lagos-Wright model, real money demand (N·c_0 where c_0 is the old agents' cash demand) is endogenous — it depends on the inflation rate through the Euler equation. Higher inflation reduces demand, raising the price level more than proportionally."
          notation="p_t — price level; M_t — nominal money supply; N — number of old (odd) agents; c_0 — real money demand per old agent"
        />
        <EquationCard label="Commodity money equilibrium (28.7.4–5)" :latex="eqCommodMoney" tag="28.7.4–5" description="Inflationary finance: gross money return R and Euler equation pin c₀ and R simultaneously." />
      </div>
    </section>

    <!-- ══ Section 2: Inside vs Outside Money ═══════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Inside vs Outside Money: The Money Multiplier</h2>
      <p class="section-desc">
        <em>Outside money</em> M is created by the government (fiat currency).
        <em>Inside money</em> (bank deposits D) is created by private banks:
        D = L + R<sub>r</sub> (loans plus reserves).
        The <strong>money multiplier</strong> M₂/M = 1/rr amplifies outside money —
        lower reserve ratios create more inside money but increase fragility.
        The <span :style="{color: colors.magenta}">Real Bills Doctrine</span> (banks only issue
        deposits backed by productive loans) is <em>unstable</em>: a fall in output shrinks loans,
        contracts deposits, and causes deflation.
      </p>

      <div class="s2-layout">
        <div class="controls-col">
          <SliderControl label="M \text{ (outside money)}" :min="50" :max="300" :step="10" v-model="outsideM" />
          <SliderControl label="rr \text{ (reserve ratio)}" :min="0.01" :max="1.0" :step="0.01" v-model="reserveRr" />
          <SliderControl label="Y \text{ (output)}" :min="0.5" :max="3.0" :step="0.1" v-model="productivity" />

          <div class="stat-grid">
            <div class="stat-card">
              <span class="stat-label">M₂ (total money)</span>
              <span class="stat-value" :style="{color: colors.accent}">{{ m2.toFixed(1) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">Multiplier 1/rr</span>
              <span class="stat-value" :style="{color: colors.cyan}">{{ multiplier.toFixed(2) }}×</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">Deposits D</span>
              <span class="stat-value" :style="{color: colors.yellow}">{{ deposits.toFixed(1) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">Price level P</span>
              <span class="stat-value" :style="{color: colors.green}">{{ priceLevel.toFixed(3) }}</span>
            </div>
          </div>

          <!-- Balance sheet display -->
          <div class="balance-sheet">
            <div class="bs-header">Bank Balance Sheet</div>
            <div class="bs-row">
              <div class="bs-col asset">
                <div class="bs-title">Assets</div>
                <div class="bs-item">
                  <span>Loans L</span>
                  <span class="bs-val" :style="{color: colors.accent}">{{ loans.toFixed(1) }}</span>
                </div>
                <div class="bs-item">
                  <span>Reserves R</span>
                  <span class="bs-val" :style="{color: colors.cyan}">{{ (deposits * reserveRr).toFixed(1) }}</span>
                </div>
              </div>
              <div class="bs-col liability">
                <div class="bs-title">Liabilities</div>
                <div class="bs-item">
                  <span>Deposits D</span>
                  <span class="bs-val" :style="{color: colors.yellow}">{{ deposits.toFixed(1) }}</span>
                </div>
              </div>
            </div>
          </div>

          <EquationCard label="Money multiplier" :latex="eqMult" />
        </div>

        <!-- Multiplier chart -->
        <svg class="chart-svg" viewBox="0 0 500 260" style="width:100%; height:auto">
          <!-- Grid -->
          <line v-for="t in xTicks2" :key="'gx2'+t.v"
            :x1="t.x" :y1="mg2.top" :x2="t.x" :y2="SVG2_H-mg2.bottom"
            stroke="#1a1a1a" stroke-width="0.8" />
          <line v-for="t in yTicks2" :key="'gy2'+t.v"
            :x1="mg2.left" :y1="t.y" :x2="SVG2_W-mg2.right" :y2="t.y"
            stroke="#1a1a1a" stroke-width="0.8" />

          <!-- Real Bills Doctrine fragility zone (rr < 0.05) -->
          <rect :x="mg2.left" :y="mg2.top"
            :width="xS2(0.05)-mg2.left" :height="SVG2_H-mg2.bottom-mg2.top"
            :fill="colors.magenta" opacity="0.08" />
          <text :x="xS2(0.025)" :y="mg2.top+12" text-anchor="middle" :fill="colors.magenta" font-size="9">fragile</text>

          <!-- Multiplier curve -->
          <path :d="multPath" :stroke="colors.accent" stroke-width="2.5" fill="none" />

          <!-- Current rr dot -->
          <line :x1="xRrCur" :y1="mg2.top" :x2="xRrCur" :y2="SVG2_H-mg2.bottom"
            :stroke="colors.green" stroke-width="1" stroke-dasharray="4,3" />
          <circle :cx="xRrCur" :cy="yMultCur" r="5" :fill="colors.green" />
          <text :x="xRrCur+6" :y="yMultCur-5" :fill="colors.green" font-size="10">
            {{ multiplier.toFixed(1) }}×
          </text>

          <!-- Axes -->
          <line :x1="mg2.left" :y1="SVG2_H-mg2.bottom" :x2="SVG2_W-mg2.right" :y2="SVG2_H-mg2.bottom" stroke="#555" stroke-width="1.5" />
          <line :x1="mg2.left" :y1="mg2.top" :x2="mg2.left" :y2="SVG2_H-mg2.bottom" stroke="#555" stroke-width="1.5" />
          <g v-for="t in xTicks2" :key="'tx2'+t.v">
            <text :x="t.x" :y="SVG2_H-mg2.bottom+14" text-anchor="middle" fill="#888" font-size="10">{{ t.v }}</text>
          </g>
          <g v-for="t in yTicks2" :key="'ty2'+t.v">
            <text :x="mg2.left-6" :y="t.y+4" text-anchor="end" fill="#888" font-size="10">{{ t.v }}</text>
          </g>
          <text :x="SVG2_W/2" :y="SVG2_H-6" text-anchor="middle" fill="#aaa" font-size="12">rr — reserve ratio</text>
          <text :x="mg2.left-44" :y="SVG2_H/2" text-anchor="middle" fill="#aaa" font-size="12"
            :transform="`rotate(-90,${mg2.left-44},${SVG2_H/2})`">M₂/M — money multiplier</text>
        </svg>
      </div>

      <div class="doctrine-box">
        <strong :style="{color: colors.magenta}">Real Bills Doctrine (False in general):</strong>
        If banks only lend against real productive assets, then a fall in Y → loans contract →
        D contracts → P falls → deflation → further contraction. The "real" anchor amplifies shocks
        rather than stabilising. This is the classic Sargent-Wallace (1982) critique.
      </div>

      <div class="eq-row">
        <EquationCard label="Real Bills / fragility" :latex="eqRealBills" />
      </div>
    </section>

    <!-- ══ Section 3: Banking Crisis Animation ══════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Banking Crisis: Reserve Shock &amp; Bank Run Dynamics</h2>
      <p class="section-desc">
        A reserve shock Δrr (e.g. a liquidity crisis) forces the bank to liquidate loans at a
        discount (fire sale). Depositor panic amplifies the shock: as the reserve ratio falls,
        withdrawal demand accelerates, further eroding reserves. Below a
        <span :style="{color: colors.magenta}">fragility threshold</span>, the bank fails.
        This is a coordination failure — a sunspot equilibrium (Doctrine 10).
      </p>

      <div class="s3-layout">
        <div class="controls-col">
          <SliderControl label="rr \text{ (init. reserve)}" :min="0.05" :max="0.5" :step="0.01" v-model="reserveRr" />
          <SliderControl label="\Delta rr \text{ (shock)}" :min="0.01" :max="0.3" :step="0.005" v-model="rrShock" />
          <SliderControl label="w \text{ (withdrawal frac.)}" :min="0.02" :max="0.3" :step="0.01" v-model="withdrawFrac" />

          <StepAnimator
            :state="animState2"
            :iter="iter2"
            :max-iter="MAX_ITER2"
            @play="start2"
            @pause="stop2"
            @step="step2"
            @reset="reset2"
          />

          <div class="run-status" :class="bankFailed ? 'run-fail' : 'run-ok'">
            <template v-if="iter2 === 0">
              Press play to simulate the bank run
</template>
            <template v-else-if="bankFailed">
              Bank failed at period {{ failPeriod }} — reserves exhausted
            </template>
            <template v-else-if="iter2 >= MAX_ITER2">
              Bank survived {{ MAX_ITER2 }} periods — rr held above threshold
            </template>
            <template v-else>
              Period {{ iter2 }} — rr = {{ ((runPath[iter2]?.rr ?? 0) * 100).toFixed(1) }}%, deposits = {{ ((runPath[iter2]?.deposits ?? 0) * 100).toFixed(0) }}% remaining
            </template>
          </div>

          <EquationCard label="Fragility condition" :latex="eqRealBills" />
        </div>

        <!-- Bank run chart -->
        <svg class="chart-svg" viewBox="0 0 500 240" style="width:100%; height:auto">
          <!-- Grid -->
          <line v-for="t in xTicks3" :key="'gx3'+t.v"
            :x1="t.x" :y1="mg3.top" :x2="t.x" :y2="SVG3_H-mg3.bottom"
            stroke="#1a1a1a" stroke-width="0.8" />

          <!-- Fragility threshold (rr = 0) -->
          <line :x1="mg3.left" :y1="yS3(0)" :x2="SVG3_W-mg3.right" :y2="yS3(0)"
            :stroke="colors.magenta" stroke-width="1.5" stroke-dasharray="4,3" />
          <text :x="mg3.left+4" :y="yS3(0)-4" :fill="colors.magenta" font-size="9">rr = 0 (failure)</text>

          <!-- Initial rr level -->
          <line :x1="mg3.left" :y1="yS3(1)" :x2="SVG3_W-mg3.right" :y2="yS3(1)"
            :stroke="colors.dim" stroke-width="0.8" stroke-dasharray="2,4" />

          <!-- Paths -->
          <path v-if="iter2 > 0" :d="depRunPath" :stroke="colors.cyan" stroke-width="2.2" fill="none" />
          <path v-if="iter2 > 0" :d="rrRunPath" :stroke="colors.yellow" stroke-width="2.2" fill="none" stroke-dasharray="6,3" />

          <!-- Failure marker -->
          <line v-if="bankFailed && failPeriod !== null"
            :x1="xS3(failPeriod)" :y1="mg3.top" :x2="xS3(failPeriod)" :y2="SVG3_H-mg3.bottom"
            :stroke="colors.magenta" stroke-width="2" stroke-dasharray="4,3" />
          <text v-if="bankFailed && failPeriod !== null"
            :x="xS3(failPeriod)+3" :y="mg3.top+14" :fill="colors.magenta" font-size="10">FAIL</text>

          <!-- Legend -->
          <rect :x="SVG3_W-mg3.right-110" :y="mg3.top+4" width="104" height="34" rx="4"
            fill="#1a1815" stroke="#3a352b" stroke-width="1" />
          <line :x1="SVG3_W-mg3.right-104" :y1="mg3.top+16" :x2="SVG3_W-mg3.right-86" :y2="mg3.top+16"
            :stroke="colors.cyan" stroke-width="2.2" />
          <text :x="SVG3_W-mg3.right-82" :y="mg3.top+19" fill="#ccc" font-size="9">Deposits (norm.)</text>
          <line :x1="SVG3_W-mg3.right-104" :y1="mg3.top+29" :x2="SVG3_W-mg3.right-86" :y2="mg3.top+29"
            :stroke="colors.yellow" stroke-width="2.2" stroke-dasharray="6,3" />
          <text :x="SVG3_W-mg3.right-82" :y="mg3.top+32" fill="#ccc" font-size="9">Reserve ratio (norm.)</text>

          <!-- Axes -->
          <line :x1="mg3.left" :y1="SVG3_H-mg3.bottom" :x2="SVG3_W-mg3.right" :y2="SVG3_H-mg3.bottom" stroke="#555" stroke-width="1.5" />
          <line :x1="mg3.left" :y1="mg3.top" :x2="mg3.left" :y2="SVG3_H-mg3.bottom" stroke="#555" stroke-width="1.5" />
          <g v-for="t in xTicks3" :key="'tx3'+t.v">
            <text :x="t.x" :y="SVG3_H-mg3.bottom+14" text-anchor="middle" fill="#888" font-size="10">{{ t.v }}</text>
          </g>
          <text :x="SVG3_W/2" :y="SVG3_H-6" text-anchor="middle" fill="#aaa" font-size="12">Period</text>
          <text :x="mg3.left-44" :y="SVG3_H/2" text-anchor="middle" fill="#aaa" font-size="12"
            :transform="`rotate(-90,${mg3.left-44},${SVG3_H/2})`">Normalised level</text>
        </svg>
      </div>

      <div class="eq-row">
        <EquationCard label="Inflationary finance budget (28.7.2)" :latex="eqInflFin" tag="28.7.2" color="yellow" description="Government real-balance accumulation: new money g finances government expenditure." />
      </div>
    </section>

  <EquationDrawer :chapter="28" />

  </div>
</template>

<style scoped>
.ch-header { border-bottom: 1px solid var(--border); padding-bottom: 20px; }
.ch-num { font-size: 11px; color: var(--accent); font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; margin-bottom: 4px; }
.ch-title { font-size: 26px; font-weight: 700; color: var(--text); margin-bottom: 6px; }
.ch-subtitle { font-size: 14px; color: var(--muted); }

.section {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.section-title {
  font-size: 17px;
  font-weight: 600;
  color: var(--text);
}

.section-desc {
  font-size: 13px;
  color: var(--muted);
  line-height: 1.6;
  margin: 0;
}

/* ── layouts ── */
.s1-layout, .s2-layout, .s3-layout {
  display: flex;
  gap: 24px;
  align-items: flex-start;
  flex-wrap: wrap;
}

.controls-col {
  display: flex;
  flex-direction: column;
  gap: 12px;
  min-width: 260px;
  flex: 0 0 auto;
}

.chart-svg {
  flex-shrink: 0;
}

/* ── stat grid ── */
.stat-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 8px;
}

.stat-card {
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: 6px;
  padding: 8px 10px;
  display: flex;
  flex-direction: column;
  gap: 2px;
}

.stat-label {
  font-size: 10px;
  color: var(--dim);
  text-transform: uppercase;
  letter-spacing: 0.05em;
}

.stat-value {
  font-size: 15px;
  font-weight: 600;
  font-family: monospace;
}

/* ── regime card ── */
.regime-card {
  border-radius: 6px;
  padding: 9px 12px;
  font-size: 12.5px;
  font-weight: 500;
  border: 1px solid;
}

.regime-currency {
  background: color-mix(in srgb, #26c6da 8%, transparent);
  border-color: #26c6da44;
  color: #26c6da;
}

.regime-credit {
  background: color-mix(in srgb, #f3df31 8%, transparent);
  border-color: #f3df3144;
  color: #f3df31;
}

/* ── balance sheet ── */
.balance-sheet {
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: 6px;
  overflow: hidden;
}

.bs-header {
  background: var(--panel);
  border-bottom: 1px solid var(--border);
  padding: 6px 10px;
  font-size: 11px;
  color: var(--dim);
  text-transform: uppercase;
  letter-spacing: 0.05em;
}

.bs-row {
  display: flex;
}

.bs-col {
  flex: 1;
  padding: 8px 10px;
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.bs-col.asset {
  border-right: 1px solid var(--border);
}

.bs-title {
  font-size: 10px;
  color: var(--dim);
  text-transform: uppercase;
  margin-bottom: 2px;
}

.bs-item {
  display: flex;
  justify-content: space-between;
  font-size: 12.5px;
  color: var(--muted);
}

.bs-val {
  font-family: monospace;
  font-weight: 600;
}

/* ── Real Bills doctrine box ── */
.doctrine-box {
  background: var(--card);
  border: 1px solid var(--border);
  border-left: 3px solid #ab47bc;
  border-radius: 6px;
  padding: 12px 16px;
  font-size: 13px;
  color: var(--muted);
  line-height: 1.6;
}

/* ── Bank run status ── */
.run-status {
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: 6px;
  padding: 10px 12px;
  font-size: 13px;
  line-height: 1.5;
  min-height: 44px;
}

.run-ok {
  color: var(--muted);
}

.run-fail {
  color: #ab47bc;
  border-color: #ab47bc44;
  background: color-mix(in srgb, #ab47bc 8%, transparent);
}

.eq-row {
  display: flex;
  gap: 12px;
  flex-wrap: wrap;
}
.eq-grid {
  display: flex;
  gap: 12px;
  flex-wrap: wrap;
}
</style>