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
import PlotXY, { type PlotSeries, type PlotMarker } from '@/components/PlotXY.vue'
import WorkedExample, { type ExampleStep } from '@/components/WorkedExample.vue'
import ExerciseCard from '@/components/ExerciseCard.vue'
import { fmt } from '@/composables/useMath'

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
// Inside money: bank deposits D, backed by loans L + reserves ℛ (script R, to avoid clashing with the return R)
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
const eqRealBills  = 'D_t \\leq L_t + \\mathcal{R}_t,\\quad rr = \\mathcal{R}_t/D_t \\;\\text{(fragility when } rr\\to 0\\text{)}'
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

// ═══════════════════════════════════════════════════════════════
// SECTION 4: THE BOOK'S TURNPIKE ECONOMY WITH CRRA UTILITY (§28.4–28.7)
// Odd agents get endowment {1,0,1,0,…}, even agents {0,1,0,1,…}; u(c) = c^{1−δ}/(1−δ).
// Money growth τ, R = 1/(1+τ) (28.6.2):  (1 − c0)/c0 = (βR)^{1/δ}
// Inflationary finance (28.7.7–28.7.8):   m̃(R) = (βR^{1−δ})^{1/δ} / (1 + (βR^{1−δ})^{1/δ}),  m̃(R)(1 − R) = g
// ═══════════════════════════════════════════════════════════════

const tpBeta  = ref(0.9)    // β
const tpDelta = ref(0.5)    // δ (CRRA coefficient)
const tpG     = ref(0.05)   // g (real government purchases financed by printing money)

const tpU = (c: number, d: number) => Math.abs(d - 1) < 1e-9 ? Math.log(c) : Math.pow(c, 1 - d) / (1 - d)
/** Real balances per money holder in the inflationary-finance equilibrium (28.7.7) */
function tpMtilde(R: number, b: number, d: number): number {
  const x = Math.pow(b * Math.pow(R, 1 - d), 1 / d)
  return x / (1 + x)
}
/** c0 of the money-growth economy (28.6.2): (1 − c0)/c0 = (βR)^{1/δ}, R = 1/(1+τ) */
const tpC0 = (tau: number, b: number, d: number) => 1 / (1 + Math.pow(b / (1 + tau), 1 / d))

/** All R ∈ (0, 1) solving m̃(R)(1 − R) = g, found by a grid scan plus bisection */
function tpRoots(g: number, b: number, d: number): number[] {
  const h = (R: number) => tpMtilde(R, b, d) * (1 - R) - g
  const out: number[] = [], N = 400
  let prevR = 1e-4, prevH = h(prevR)
  for (let i = 1; i <= N; i++) {
    const R = 1e-4 + (1 - 2e-4) * i / N, hv = h(R)
    if (prevH * hv <= 0 && prevH !== hv) {
      let lo = prevR, hi = R
      for (let k = 0; k < 50; k++) { const mid = (lo + hi) / 2; if (h(lo) * h(mid) <= 0) hi = mid; else lo = mid }
      out.push((lo + hi) / 2)
    }
    prevR = R; prevH = hv
  }
  return out
}

const tpRootsNow = computed(() => tpRoots(tpG.value, tpBeta.value, tpDelta.value))
const tpPeak = computed(() => {
  let best = 0, bestR = 0
  for (let i = 1; i < 400; i++) {
    const R = i / 400, s = tpMtilde(R, tpBeta.value, tpDelta.value) * (1 - R)
    if (s > best) { best = s; bestR = R }
  }
  return { R: bestR, s: best }
})

const tpLafferSeries = computed((): PlotSeries[] => {
  const pts: [number, number][] = []
  for (let i = 1; i <= 200; i++) {
    const R = i / 200
    pts.push([R, tpMtilde(R, tpBeta.value, tpDelta.value) * (1 - R)])
  }
  return [{ name: 'm̃(R)(1 − R)', points: pts, color: colors.accent }]
})
const tpLafferMarkers = computed((): PlotMarker[] => tpRootsNow.value.map((R, i, arr) => ({
  x: R, y: tpG.value, label: arr.length > 1 ? (i === arr.length - 1 ? 'R_hi' : 'R_lo') : 'R', color: i === arr.length - 1 ? colors.green : colors.magenta,
})))

// Welfare of odd and even agents as money growth τ varies, τ ∈ [β − 1, 0.5]
const tpWelfareSeries = computed((): PlotSeries[] => {
  const b = tpBeta.value, d = tpDelta.value
  const odd: [number, number][] = [], even: [number, number][] = []
  const lo = b - 1, hi = 0.5, N = 120
  for (let i = 0; i <= N; i++) {
    const tau = lo + (hi - lo) * i / N, c0 = tpC0(tau, b, d)
    odd.push([tau, (tpU(c0, d) + b * tpU(1 - c0, d)) / (1 - b * b)])
    even.push([tau, (tpU(1 - c0, d) + b * tpU(c0, d)) / (1 - b * b)])
  }
  return [
    { name: 'U^o (odd agents)', points: odd, color: colors.accent },
    { name: 'U^e (even agents)', points: even, color: colors.cyan },
  ]
})

// ── Worked example 1: complete markets vs the monetary equilibrium (28.3.5, 28.4.4–28.4.5)
const exMN = ref(1.0)   // M/N
const tpCmSteps = computed((): ExampleStep[] => {
  const b = tpBeta.value, d = tpDelta.value
  const co = 1 / (1 + b), c0 = tpC0(0, b, d)
  const UoCM = tpU(co, d) / (1 - b), UeCM = tpU(1 - co, d) / (1 - b)
  const Uo = (tpU(c0, d) + b * tpU(1 - c0, d)) / (1 - b * b), Ue = (tpU(1 - c0, d) + b * tpU(c0, d)) / (1 - b * b)
  return [
    { title: 'Complete markets (28.3.5)', text: 'With $q_t^0 = \\beta^t$, the odd agent’s wealth is $\\sum_{t\\,\\text{even}} \\beta^t = 1/(1-\\beta^2)$, and she consumes a constant amount:', latex: `c^o = \\frac{1}{1+\\beta} = ${fmt(co, 4)}, \\qquad c^e = \\frac{\\beta}{1+\\beta} = ${fmt(1 - co, 4)}` },
    { title: 'Monetary equilibrium (28.4.4)', text: `With a constant money supply, $\\beta u'(1-c_0) = u'(c_0)$. For $u'(c) = c^{-\\delta}$ this gives $(1-c_0)/c_0 = \\beta^{1/\\delta}$:`, latex: `c_0 = \\frac{1}{1 + \\beta^{1/\\delta}} = \\frac{1}{1 + ${fmt(Math.pow(b, 1 / d), 4)}} = ${fmt(c0, 4)}` },
    { title: 'Price level (28.4.5)', text: 'Each agent with the endowment sells $1 - c_0$ goods for currency, so the $N$ sellers absorb the money stock:', latex: `p = \\frac{M}{N(1-c_0)} = \\frac{${fmt(exMN.value, 2)}}{${fmt(1 - c0, 4)}} = ${fmt(exMN.value / (1 - c0), 4)}` },
    { title: 'Welfare comparison', text: 'Odd agents start rich; values are $\\sum_t \\beta^t u(c_t)$ for each allocation.', latex: `U^o_{CM} = ${fmt(UoCM, 3)},\\; U^o_{\\$} = ${fmt(Uo, 3)}; \\qquad U^e_{CM} = ${fmt(UeCM, 3)},\\; U^e_{\\$} = ${fmt(Ue, 3)}` },
    { title: 'Interpretation', text: `Currency pays a gross real return of $1$, while the complete-markets interest rate is $1/\\beta > 1$. Odd agents lend first, so a low return on their savings hurts them (${Uo < UoCM ? 'here they lose' : 'here they gain'}), and even agents, who borrow implicitly in complete markets, ${Ue > UeCM ? 'gain' : 'lose'}. Consumption also alternates between $c_0$ and $1 - c_0$ instead of being smooth.` },
  ]
})

// ── Worked example 2: printing money to pay for g (28.7.7–28.7.8), uses Section 4 sliders
const tpFinSteps = computed((): ExampleStep[] => {
  const b = tpBeta.value, d = tpDelta.value, g = tpG.value
  const roots = tpRootsNow.value
  const steps: ExampleStep[] = [
    { title: 'Money demand (28.7.6–28.7.7)', text: 'A seller saves $m_0$ in currency, consumes $1 - m_0$ today and $Rm_0$ tomorrow. Her Euler equation $\\beta R = u’(1-m_0)/u’(Rm_0)$ (28.7.6) gives', latex: `\\tilde m(R) = \\frac{(\\beta R^{1-\\delta})^{1/\\delta}}{1 + (\\beta R^{1-\\delta})^{1/\\delta}} = \\frac{(${fmt(b, 2)}\\,R^{${fmt(1 - d, 2)}})^{${fmt(1 / d, 3)}}}{1 + (${fmt(b, 2)}\\,R^{${fmt(1 - d, 2)}})^{${fmt(1 / d, 3)}}}` },
    { title: 'Government budget (28.7.8)', text: `In a stationary equilibrium the inflation tax on real balances pays for $g = ${fmt(g, 3)}$:`, latex: `\\tilde m(R)(1 - R) = ${fmt(g, 3)}` },
  ]
  if (roots.length === 0) {
    steps.push({ title: 'No stationary equilibrium', text: `The largest revenue on the curve is about $${fmt(tpPeak.value.s, 4)}$ at $R \\approx ${fmt(tpPeak.value.R, 2)}$, below $g$. No constant inflation rate can finance these purchases.` })
    return steps
  }
  steps.push({ title: roots.length > 1 ? 'Two solutions' : 'One solution', text: roots.length > 1 ? 'With $\\delta < 1$ real balances vanish as $R \\to 0$, so revenue is hump-shaped and two returns finance $g$:' : 'Revenue does not turn down before $R = 0$, so one return finances $g$:', latex: roots.map(R => `R = ${fmt(R, 4)}\\;(\\pi = ${fmt(100 * (1 / R - 1), 1)}\\%)`).join(',\\quad ') })
  const R = roots[roots.length - 1], m0 = tpMtilde(R, b, d)
  steps.push({ title: 'Allocation at the highest R', text: 'Sellers consume $c_0 = 1 - m_0$; next period they spend their balances and consume $Rm_0 = 1 - c_0 - g$ (28.7.5):', latex: `m_0 = ${fmt(m0, 4)},\\quad c_0 = ${fmt(1 - m0, 4)},\\quad Rm_0 = ${fmt(R * m0, 4)} = 1 - ${fmt(1 - m0, 4)} - ${fmt(g, 3)}` })
  return steps
})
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

          <EquationCard
            label="Money return &amp; threshold"
            :latex="eqTurnpike"
            description="Currency's gross real return falls with inflation; agents who can use credit abandon currency once inflation exceeds the cost of credit."
            purpose="Sets up the currency-versus-credit choice behind the chart: holding money costs the inflation tax, using credit costs the monitoring cost ξ."
            intuition="On Townsend's turnpike, agents paired at a trading post never meet again, so IOUs cannot be enforced and currency is the only way to trade across dates. Its gross real return Q = p(t)/p(t+1) = 1/(1+π) falls as inflation rises. In this stylized extension, agents for whom local credit is feasible pay ξ to use it, so they switch as soon as π > ξ, while spatially separated traders must keep holding currency at any π. Raising ξ moves the dashed threshold right and widens the all-currency region."
            notation="Q — gross real return on currency; \pi — inflation rate; \xi — per-unit cost of monitoring and enforcing credit"
          />
          <EquationCard
            label="Velocity"
            :latex="eqVelocity"
            description="Velocity is the inverse of the share of transactions settled with currency."
            purpose="Translates the currency-versus-credit split into the income velocity of money plotted against inflation."
            intuition="If every transaction used currency, real balances would equal real income and V = 1. When inflation pushes credit-eligible agents out of currency, the same income is supported by fewer real balances, so V jumps up at π = ξ. Higher relative income of credit users (the income-ratio slider) makes the jump larger, because a bigger share of spending leaves currency. This is why velocity is not a structural constant: it depends on policy through π."
            notation="V — income velocity of money; P — price level; Y — real income; M — nominal currency stock; \sigma_{\text{currency}} — share of transactions settled in currency; \pi — inflation rate; \xi — cost of credit"
          />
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
          intuition="By varying the welfare weight θ, the planner traces out the Pareto frontier, and every Pareto optimum gives each type constant consumption (28.3.3). The complete-markets equilibrium corresponds to one particular θ; the monetary equilibrium of §28.4, whose consumption alternates between c₀ and 1 − c₀, is not Pareto optimal."
          notation="θ — welfare weight on odd agents; c_t^o, c_t^e — consumption of odd and even agents at t; β — discount factor; u(\cdot) — period utility"
        />
        <EquationCard label="Market clearing (28.3.2)" :latex="eqMktClear" tag="28.3.2" color="cyan" description="Goods market clears each period: odd and even consumption sum to aggregate endowment."
          purpose="Goods market clearing: the total endowment is allocated between odd and even agents each period."
          intuition="Each period exactly one type is endowed with one unit of the good (odd agents at even dates, even agents at odd dates), so the aggregate endowment per pair is always 1. Smoothing consumption requires the endowed type to give goods to the other type, which needs either credit (complete markets) or a medium of exchange such as fiat currency."
          notation="c_t^o, c_t^e — consumption of odd and even agents at t; 1 — aggregate endowment per odd-even pair; t — date"
        />
        <EquationCard label="Complete-markets CE (28.3.5)" :latex="eqCMEq" tag="28.3.5" color="yellow" description="Complete-markets equilibrium: each type consumes a constant amount; odd agents, endowed first (at t = 0), are wealthier and consume more."
          purpose="The allocation when agents can trade claims on all future dates at time 0 — the efficient benchmark against which the monetary equilibrium is judged."
          intuition="There is no risk here, only a deterministic odd-even endowment pattern, so complete markets deliver perfect consumption smoothing. The odd agent's endowment stream (1, 0, 1, 0, …) has present value 1/(1 − β²), versus β/(1 − β²) for the even agent; spending a constant share of wealth gives c^o = 1/(1 + β) and c^e = β/(1 + β). The fiat-money equilibrium cannot reproduce this smooth allocation, which is the welfare cost of shutting down private credit."
          notation="c^o, c^e — constant consumption of odd and even agents; β — discount factor"
        />
        <EquationCard label="Odd agents' preferred allocation (28.6.4)" :latex="eqFriedmanCond" tag="28.6.4" color="green" description="Odd agents' welfare is maximized at the c₀ solving u′(c₀) = βu′(1 − c₀), which by (28.6.2) is the zero-inflation equilibrium τ = 0 — not the Friedman rule."
          purpose="First-order condition U^o′(c₀) = 0 for the odd agents' preferred member of the family of stationary monetary equilibria indexed by c₀ (§28.6.1)."
          intuition="Each money-growth rate τ supports a different c₀. Odd agents, who are endowed at t = 0 and sell goods for currency, prefer the c₀ that equates u′(c₀) with βu′(1 − c₀); by (28.6.2) that is constant money, τ = 0. Even agents would prefer c₀ below 0.5, which no monetary equilibrium can deliver, so their best feasible choice is c₀ = 0.5, attained by the Friedman rule 1 + τ = β (deflation at rate β). Behind a veil of ignorance the ex ante optimum is also c₀ = 0.5, so the Friedman rule is the ex ante preferred policy — yet both types agree that zero inflation beats any positive inflation."
          notation="u'(c_0) — marginal utility of an odd agent's consumption in endowment periods; u'(1-c_0) — marginal utility in non-endowment periods; c_0 — odd agent's consumption when endowed; β — discount factor"
        />
        <EquationCard label="Price level: monetary economy (28.4.5)" :latex="eqPriceLevel" tag="28.4.5" color="magenta" description="Constant price level in the stationary monetary equilibrium: the money stock divided by the real balances that the N agents of the endowed type want to hold."
          purpose="Pins down the price level from the odd agent's time-0 budget constraint: he sells 1 − c₀ of his endowment for the entire money stock M/N per agent."
          intuition="In each period the N endowed agents keep c₀ of their unit endowment and sell 1 − c₀ for currency, which they spend next period when they have nothing. Aggregate real balances are therefore N(1 − c₀), and with a constant money stock the price level is the constant M/[N(1 − c₀)] — a quantity-theory outcome. Because c₀ is set by u′(c₀) = βu′(1 − c₀) independently of M, doubling M doubles p and leaves the allocation unchanged: money is neutral in this turnpike/odd-even economy."
          notation="p — constant price level; M — nominal stock of fiat currency; N — number of agents of each type (odd and even); c_0 — consumption of the endowed agent, so 1 − c_0 is real balances per endowed agent"
        />
        <EquationCard
          label="Inflationary finance equilibrium (28.7.4–5)"
          :latex="eqCommodMoney"
          tag="28.7.4–5"
          description="Inflationary finance: gross money return R and Euler equation pin c₀ and R simultaneously."
          purpose="Solves for the stationary allocation and return on currency when the government prints money to buy g goods per odd agent each period."
          intuition="The first equation is the odd agent's Euler equation for currency: saving 1 − c₀ in money and receiving R per unit must be worth it at the margin. The second is the budget identity of the guessed periodic allocation: balances 1 − c₀ carried forward buy 1 − c₀ − g next period, because the government's purchases absorb g. With g = 0 the second equation gives R = 1 and the first collapses to u′(c₀) = βu′(1 − c₀), the constant-price monetary equilibrium of §28.4. A positive g drives R below one (inflation) and lowers the return on saving; solving the pair amounts to equating inflation-tax revenue m(R)(1 − R) to g, which can have two roots when that revenue is a Laffer curve (Figure 28.7.2)."
          notation="\beta — discount factor; R — gross real return on currency, p(t−1)/p(t); u' — marginal utility; c_0 — odd agent's consumption in endowment periods; g — government purchases per odd agent"
        />
      </div>
    </section>

    <!-- ══ Section 2: Inside vs Outside Money ═══════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Inside vs Outside Money: The Money Multiplier</h2>
      <p class="section-desc">
        <em>Outside money</em> M is created by the government (fiat currency).
        <em>Inside money</em> (bank deposits D) is created by private banks:
        D = L + ℛ (loans plus reserves ℛ; script ℛ so as not to clash with the gross return R used elsewhere in the chapter).
        The <strong>money multiplier</strong> M₂/M = 1/rr amplifies outside money —
        lower reserve ratios create more inside money but increase fragility.
        The <span :style="{color: colors.magenta}">Real Bills Doctrine</span> holds that notes issued
        to buy safe private IOUs are not inflationary; L&amp;S formalize it as the irrelevance of such
        open market operations (§9.8.4, Exercises 18.7 and 28.11). The fragility shown here is a separate,
        liquidity issue: loans are illiquid, so only reserves can meet withdrawals.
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
                  <span>Reserves ℛ</span>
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

          <EquationCard
            label="Money multiplier"
            :latex="eqMult"
            description="Broad money is outside money scaled up by the inverse reserve ratio; the quantity equation then maps broad money into the price level."
            purpose="Links the stock of outside (government) money to inside money created by banks, and hence to the price level in the balance-sheet panel."
            intuition="Each unit of reserves supports 1/rr units of deposits, because banks lend out the fraction 1 − rr of every deposit and those loans are redeposited. Halving rr doubles M₂ for the same outside money M, and with V and Y fixed the price level rises in proportion. L&amp;S's caution (§28.5, footnote on M1) is that such inside money is partly backed by private loans, so it is not the same object as the outside currency m of the model — whether it is inflationary depends on what backs it."
            notation="M_2 — broad money (currency plus deposits); M — outside money; rr — reserve ratio, reserves/deposits; P — price level; V — velocity of broad money; Y — real output"
          />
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
        <strong :style="{color: colors.magenta}">Real Bills Doctrine vs. the Quantity Theory:</strong>
        Adam Smith's doctrine says that issuing notes to purchase safe private IOUs is not inflationary.
        In L&amp;S §9.8.4 this is a theorem: such open market operations leave the allocation, interest rate
        and price level unchanged, because the price level is pinned down by the outside money stock alone.
        Sargent and Wallace (1982) <em>defended</em> a version of the doctrine: with unrestricted
        (laissez-faire) intermediation the equilibrium is efficient, but the price level fluctuates with
        the demand for credit. Legal restrictions that separate money from credit — the quantity-theory
        regime — can stabilize the price level, at a cost in economic efficiency. The traditional
        complaint that "needs of trade" money moves procyclically is a different, older criticism.
      </div>

      <div class="eq-row">
        <EquationCard
          label="Real Bills / fragility"
          :latex="eqRealBills"
          description="Bank balance sheet: deposits must be covered by loans plus reserves, and the reserve ratio measures how much of that cover is liquid."
          purpose="Formalizes the real-bills idea that inside money is backed by private IOUs, and shows where that backing can fail."
          intuition="Under the real bills doctrine, notes issued to buy safe private IOUs are not inflationary because each unit of inside money has an asset behind it (L&amp;S §9.8.4 and Exercise 28.11). The balance sheet stays solvent as long as D ≤ L + ℛ, but loans are illiquid: only reserves can meet withdrawals on demand. As rr falls the multiplier rises and the bank becomes more exposed, because a given wave of withdrawals exhausts a thinner reserve layer."
          notation="D_t — bank deposits (inside money); L_t — loans, backed by private IOUs; \mathcal{R}_t — bank reserves (outside money held by banks, distinct from the gross return R); rr — reserve ratio ℛ_t/D_t"
        />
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

          <EquationCard
            label="Fragility condition"
            :latex="eqRealBills"
            description="The run simulation tracks the reserve ratio as withdrawals drain reserves; the bank fails when reserves hit zero."
            purpose="Gives the failure criterion used by the bank-run animation: the bank survives only while reserves can still meet withdrawals."
            intuition="Withdrawals are paid out of reserves while loans stay locked up, so each period both D and ℛ fall by the amount withdrawn and rr = ℛ/D shrinks faster than deposits. A larger initial shock Δrr or a higher withdrawal fraction w drives rr to zero in fewer periods. The bank can be solvent (D ≤ L + ℛ) yet still fail for lack of liquidity — the sense in which fractional-reserve inside money is fragile."
            notation="D_t — remaining deposits; L_t — illiquid loans; \mathcal{R}_t — reserves (distinct from the gross return R); rr — reserve ratio ℛ_t/D_t"
          />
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
        <EquationCard
          label="Inflationary finance budget (28.7.2)"
          :latex="eqInflFin"
          tag="28.7.2"
          color="yellow"
          description="Government real-balance accumulation: new money g finances government expenditure."
          purpose="Writes the government's budget in real per-odd-agent terms: purchases g are paid for entirely by printing currency."
          intuition="Last period's balances are worth R times as much today because prices changed by p(t−1)/p(t), and the government adds g of new real balances to buy goods. In a stationary equilibrium real balances are constant, so the equation becomes m(1 − R) = g: inflation-tax revenue (base m times rate 1 − R) must equal the deficit. Higher g requires a lower R, i.e. more inflation, until revenue reaches its Laffer peak."
          notation="\tilde{m}_t — real balances per odd agent, M_t/(N p_t); R_{t-1} — gross real return on currency, p_{t-1}/p_t; g — government purchases per odd agent, G/N"
        />
      </div>
    </section>

    <!-- ══ Section 4: The book's turnpike economy with CRRA utility (NEW) ═══ -->
    <section class="section">
      <h2 class="section-title">The Book's Turnpike: Money Growth, Welfare and Inflationary Finance <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        This section computes Townsend's turnpike as set up in §28.2–28.7: odd agents are endowed with one unit of the good
        at even dates, even agents at odd dates, and u(c) = c<sup>1−δ</sup>/(1−δ). In a monetary equilibrium the agent with
        the endowment consumes c<sub>0</sub> and sells 1 − c<sub>0</sub> for currency. The left chart is the welfare of each
        type as the money supply grows at rate τ (28.6.2), from the Friedman rule τ = β − 1 up to 50%. The right chart is the
        inflation-tax revenue m̃(R)(1 − R) when the government prints money to buy g each period (28.7.7–28.7.8).
      </p>
      <div class="eq-grid">
        <EquationCard :latex="'\\frac{1}{1+\\tau} - \\frac{u\'(c_0)}{\\beta u\'(1-c_0)} = 0 \\;\\Longrightarrow\\; \\frac{1-c_0}{c_0} = \\Bigl(\\frac{\\beta}{1+\\tau}\\Bigr)^{1/\\delta}'"
          label="Equilibrium with money growth (28.6.2)" tag="28.6.2" :color="colors.cyan"
          purpose="Determines the consumption of the agent who holds the endowment when the money supply grows at rate τ."
          intuition="Currency returns 1/(1 + τ) per period. A seller gives up u′(c₀) today for β u′(1 − c₀)/(1 + τ) tomorrow. Faster money growth lowers that return, so sellers keep more of their endowment and consumption alternates more. At the Friedman rule, 1 + τ = β, the return on money equals the rate of time preference and c₀ = 1/2: consumption is perfectly smooth."
          notation="\tau — money growth rate, p_t = (1 + τ)p_{t−1}; c_0 — consumption of the agent with the endowment; \delta — coefficient of relative risk aversion; \beta — discount factor" />
        <EquationCard :latex="'\\tilde m(R) = \\frac{(\\beta R^{1-\\delta})^{1/\\delta}}{1 + (\\beta R^{1-\\delta})^{1/\\delta}}, \\qquad \\tilde m(R)(1-R) = g'"
          label="Inflationary finance (28.7.7–28.7.8)" tag="28.7.8" :color="colors.accent"
          purpose="Gives real money demand as a function of the return on currency and the stationary condition that the inflation tax pays for government purchases g."
          intuition="The government buys g each period with new currency (28.7.1). Revenue is the tax rate 1 − R times the base m̃(R). With δ < 1, a lower return makes people hold less money (substitution dominates), so revenue is hump-shaped and two inflation rates raise the same g. With δ = 1, m̃ = β/(1 + β) is constant and revenue is linear in R. With δ > 1, m̃ rises as R falls and revenue increases all the way to R = 0."
          notation="\tilde m(R) — real balances of a money holder; R — gross real return on currency p_t/p_{t+1}; g — real government purchases per period; \delta — CRRA coefficient" />
      </div>
      <div class="s1-layout">
        <div class="controls-col">
          <SliderControl v-model="tpBeta" :min="0.5" :max="0.99" :step="0.01" label="\beta" />
          <SliderControl v-model="tpDelta" :min="0.2" :max="3" :step="0.05" label="\delta" />
          <SliderControl v-model="tpG" :min="0.005" :max="0.2" :step="0.005" label="g" />
        </div>
        <div class="stat-grid stat-grid-3">
          <div class="stat-card"><span class="stat-label">c₀ at τ = 0</span><span class="stat-value" :style="{ color: colors.accent }">{{ fmt(tpC0(0, tpBeta, tpDelta), 4) }}</span></div>
          <div class="stat-card"><span class="stat-label">c₀ at Friedman rule</span><span class="stat-value" :style="{ color: colors.green }">{{ fmt(tpC0(tpBeta - 1, tpBeta, tpDelta), 4) }}</span></div>
          <div class="stat-card"><span class="stat-label">max revenue (R at max)</span><span class="stat-value" :style="{ color: colors.yellow }">{{ fmt(tpPeak.s, 4) }} ({{ fmt(tpPeak.R, 3) }})</span></div>
          <div class="stat-card"><span class="stat-label">stationary R</span><span class="stat-value" :style="{ color: colors.cyan }">{{ tpRootsNow.length ? tpRootsNow.map(r => fmt(r, 3)).join(', ') : 'none' }}</span></div>
          <div class="stat-card"><span class="stat-label">inflation 1/R − 1</span><span class="stat-value" :style="{ color: colors.magenta }">{{ tpRootsNow.length ? tpRootsNow.map(r => fmt(100 * (1 / r - 1), 1) + '%').join(', ') : '—' }}</span></div>
        </div>
      </div>
      <div class="two-charts">
        <PlotXY :series="tpWelfareSeries"
          :vlines="[{ value: tpBeta - 1, label: 'Friedman', color: colors.green, dashed: true }, { value: 0, label: 'τ = 0', color: colors.muted, dashed: true }]"
          x-label="money growth τ" y-label="lifetime utility" title="Welfare of each type vs money growth (28.6.1–28.6.4)" legend="bottom-left" />
        <PlotXY :series="tpLafferSeries" :markers="tpLafferMarkers" :hlines="[{ value: tpG, label: 'g', color: colors.yellow }]"
          :x-domain="[0, 1]" x-label="R = p_t / p_{t+1}" y-label="inflation-tax revenue" title="Financing g by printing money (28.7.8)" legend="top-right" />
      </div>
      <p class="section-desc">
        Odd agents, who hold the endowment at t = 0, are best off at τ = 0 (28.6.4), not at the Friedman rule. Even agents'
        welfare keeps rising as τ falls, so on this range they are best off at the Friedman rule. The two types disagree about
        money growth; the Friedman rule is the rate at which consumption is perfectly smooth (c<sub>0</sub> = 1/2).
      </p>
    </section>

    <!-- WORKED EXAMPLES -->
    <section class="section">
      <h2 class="section-title">Worked Examples</h2>
      <WorkedExample title="Complete markets versus currency" reference="§28.3–28.4"
        problem="Using $\beta$ and $\delta$ from the section above and a constant money supply, compute the complete-markets allocation (28.3.5), the monetary equilibrium (28.4.4), the price level (28.4.5), and each type's lifetime utility under the two arrangements."
        :steps="tpCmSteps"
        conclusion="Currency lets the agents trade across dates when no one can enforce a loan, but it cannot reproduce the complete-markets allocation: its return is fixed by money growth rather than by the rate of time preference.">
        <SliderControl v-model="exMN" :min="0.5" :max="3" :step="0.1" label="M/N" />
      </WorkedExample>
      <WorkedExample title="Printing money to pay for government purchases" reference="§28.7"
        problem="Using $\beta$, $\delta$ and $g$ from the section above, find the stationary returns on currency that finance $g$ and the resulting allocation."
        :steps="tpFinSteps"
        conclusion="When there are two stationary equilibria, the same purchases can be financed at low or at high inflation. Lower $\delta$ makes money demand more sensitive to its return and lowers the maximum revenue." />
    </section>

    <!-- EXERCISES -->
    <section class="section">
      <h2 class="section-title">Exercises</h2>
      <ExerciseCard number="28.A" title="Complete-markets consumption" difficulty="easy" reference="eq. 28.3.5"
        prompt="In the turnpike economy with complete markets and $\beta = 0.95$, how much does an odd agent consume each period?"
        :answer="1 / 1.95" answer-label="$c^o =$"
        :hints="['Prices are $q_t^0 = \\beta^t$; the odd agent’s wealth is $1 + \\beta^2 + \\beta^4 + \\dots$.']"
        :solution="['Wealth is $1/(1-\\beta^2)$ and the cost of a constant stream $c$ is $c/(1-\\beta)$.', 'So $c^o = (1-\\beta)/(1-\\beta^2) = 1/(1+\\beta) = 1/1.95 \\approx 0.5128$.']" />
      <ExerciseCard number="28.B" title="Monetary equilibrium with CRRA utility" difficulty="medium" reference="eq. 28.4.4"
        prompt="Constant money supply, $u(c) = c^{1-\delta}/(1-\delta)$ with $\delta = 2$, $\beta = 0.9$. Find $c_0$, the consumption of the agent who holds the endowment."
        :answer="1 / (1 + Math.sqrt(0.9))" answer-label="$c_0 =$"
        :hints="['(28.4.4) says $u’(c_0) = \\beta u’(1-c_0)$.', 'With $u’(c) = c^{-2}$: $(1-c_0)/c_0 = \\beta^{1/2}$.']"
        :solution="['$c_0^{-2} = 0.9(1-c_0)^{-2}$ gives $(1-c_0)/c_0 = \\sqrt{0.9} = 0.9487$.', '$c_0 = 1/1.9487 \\approx 0.5132$. The seller holds back slightly more than half of her endowment.']" />
      <ExerciseCard number="28.C" title="Consumption at the Friedman rule" difficulty="easy" reference="eq. 28.6.2"
        prompt="The money supply shrinks at the Friedman rule, $1 + \tau = \beta$. What is $c_0$?"
        :choices="['$1/(1+\\beta)$', '$1/2$, whatever the value of $\\delta$', '$\\beta/(1+\\beta)$', 'It depends on $\\delta$']"
        :correct-choice="1"
        :hints="['Set $1 + \\tau = \\beta$ in (28.6.2).']"
        :solution="['(28.6.2) becomes $u’(c_0) = u’(1 - c_0)$, so $c_0 = 1 - c_0 = 1/2$ for any strictly concave $u$.', 'Currency then earns the gross return $1/\\beta$, the same as the complete-markets interest rate, and consumption is perfectly smooth.']" />
      <ExerciseCard number="28.D" title="Inflationary finance with log utility" difficulty="medium" reference="eqs. 28.7.7–28.7.8"
        prompt="Let $\delta = 1$ (log utility), $\beta = 0.95$ and $g = 0.05$. Find the stationary **net inflation rate** $1/R - 1$ that finances $g$."
        :answer="1 / (1 - 0.05 * 1.95 / 0.95) - 1" answer-label="$\pi =$" :answer-decimals="4"
        :hints="['With $\\delta = 1$, $\\tilde m(R) = \\beta/(1+\\beta)$ does not depend on $R$.', 'Solve $\\tfrac{\\beta}{1+\\beta}(1 - R) = g$.']"
        :solution="['$\\tilde m = 0.95/1.95 = 0.48718$, so $1 - R = 0.05/0.48718 = 0.10263$ and $R = 0.89737$.', 'Net inflation is $1/0.89737 - 1 \\approx 0.1144$, about $11.4\\%$ per period. With log utility there is only one solution.']" />
      <ExerciseCard number="28.E" title="Two inflation rates for the same g" difficulty="hard" reference="eqs. 28.7.7–28.7.8"
        prompt="Let $\delta = 1/2$, $\beta = 0.9$ and $g = 0.1$. Find the **higher** stationary return on currency $R$ (the low-inflation equilibrium)."
        :answer="(0.729 + Math.sqrt(0.729 * 0.729 - 0.324)) / 1.62" answer-label="$R =$"
        :hints="['With $\\delta = 1/2$: $(\\beta R^{1/2})^2 = \\beta^2 R$, so $\\tilde m(R) = \\beta^2 R/(1 + \\beta^2 R)$.', 'Multiply out $0.81R(1-R) = 0.1(1 + 0.81R)$.']"
        :solution="['The condition is $0.81R - 0.81R^2 = 0.1 + 0.081R$, i.e. $0.81R^2 - 0.729R + 0.1 = 0$.', 'The discriminant is $0.531441 - 0.324 = 0.207441$, with square root $0.45546$. The roots are $R = (0.729 \\pm 0.45546)/1.62$: $R_{hi} = 0.7311$ (inflation $36.8\\%$) and $R_{lo} = 0.1689$ (inflation $492\\%$).']" />
      <ExerciseCard number="28.F" title="Who likes which money growth rate?" difficulty="medium" reference="§28.6.1"
        prompt="In the money-growth economy of §28.6, which money growth rate maximises the welfare of **odd** agents (endowed at $t = 0$)?"
        :choices="['The Friedman rule, $1 + \\tau = \\beta$', 'Zero money growth, $\\tau = 0$', 'The highest feasible $\\tau$', 'Odd agents are indifferent to $\\tau$']"
        :correct-choice="1"
        :hints="['Odd agents’ welfare is $[u(c_0) + \\beta u(1-c_0)]/(1-\\beta^2)$. Maximise over $c_0$, then use (28.6.2).']"
        :solution="['The first-order condition is $u’(c_0) = \\beta u’(1-c_0)$, which is (28.6.4).', 'Comparing with (28.6.2), $1/(1+\\tau) = u’(c_0)/(\\beta u’(1-c_0)) = 1$, so $\\tau = 0$. The left chart shows the odd agents’ welfare peaking at $\\tau = 0$.']" />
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
.section-badge { font-size: 11px; font-weight: 600; background: #1a3a2a; color: #4ade80; padding: 2px 8px; border-radius: 4px; letter-spacing: .04em; vertical-align: middle; margin-left: 8px; }
.stat-grid-3 { grid-template-columns: repeat(3, 1fr); flex: 1 1 360px; }
.stat-grid-3 .stat-label { text-transform: none; }
.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; }
</style>