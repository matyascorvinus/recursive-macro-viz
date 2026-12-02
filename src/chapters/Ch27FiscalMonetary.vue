<script setup lang="ts">
// Chapter 27: Fiscal-Monetary Theories of Inflation
// Seigniorage Laffer curve, ten monetary doctrines, unpleasant monetarist arithmetic
import { ref, computed, watch, onUnmounted } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import StepAnimator from '@/components/StepAnimator.vue'
import { colors } from '@/theme/anthropic'
import type { AnimationState } from '@/composables/useAnimation'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import PlotXY, { type PlotSeries } from '@/components/PlotXY.vue'
import WorkedExample, { type ExampleStep } from '@/components/WorkedExample.vue'
import ExerciseCard from '@/components/ExerciseCard.vue'
import { fmt } from '@/composables/useMath'

// ── Section 1: Seigniorage Laffer Curve ────────────────────────────────────
// Shopping-time model: money demand M/P = c/(R-1)
// Seigniorage: S(π) = π·m₀/(1+π)·exp(-αm·π)   [elastic demand version]
// Peak where S'(π) = 0 ⇔ π(1+π) = 1/αm ⇔ π* = (−1 + √(1 + 4/αm))/2

const alphaM  = ref(1.5)   // money demand elasticity
const deficit = ref(0.06)  // government deficit d (horizontal line)
const piCur   = ref(0.08)  // current inflation rate

// Seigniorage Laffer function  S(π) = π/(1+π) · exp(-αm·π)
function seigniorage(pi: number, am: number): number {
  if (pi < 0) return 0
  return (pi / (1 + pi)) * Math.exp(-am * pi)
}

// Revenue-maximizing inflation: d ln S/dπ = 1/[π(1+π)] − αm = 0 ⇒ π(1+π) = 1/αm
function peakInflation(am: number): number {
  return (-1 + Math.sqrt(1 + 4 / am)) / 2
}

const piStar  = computed(() => peakInflation(alphaM.value))          // peak inflation
const sStar   = computed(() => seigniorage(piStar.value, alphaM.value)) // peak seigniorage
const sCur    = computed(() => seigniorage(piCur.value, alphaM.value))  // current seigniorage

// Two equilibria: find π where S(π) = deficit using bisection
function findEquil(d: number, am: number): { low: number | null; high: number | null } {
  // S is single-peaked: increasing on [0, π*], decreasing on [π*, ∞)
  const ps = peakInflation(am)
  const sm = seigniorage(ps, am)
  if (d >= sm) return { low: null, high: null }
  // d ≤ 0: π = 0 finances it; S > 0 for every π > 0, so there is no finite high root
  if (d <= 0) return { low: 0, high: null }
  // Low-inflation equilibrium (left of peak)
  let lo = 0, hi = ps
  for (let i = 0; i < 60; i++) {
    const mid = (lo + hi) / 2
    seigniorage(mid, am) < d ? lo = mid : hi = mid
  }
  const piLow = (lo + hi) / 2
  // High-inflation equilibrium (right of peak)
  let lo2 = ps, hi2 = Math.max(10, ps)
  while (seigniorage(hi2, am) > d && hi2 < 1e4) hi2 *= 2   // bracket the right root
  for (let i = 0; i < 60; i++) {
    const mid = (lo2 + hi2) / 2
    seigniorage(mid, am) > d ? lo2 = mid : hi2 = mid
  }
  const piHigh = (lo2 + hi2) / 2
  return { low: piLow, high: piHigh }
}

const equilibria = computed(() => findEquil(deficit.value, alphaM.value))
const feasible   = computed(() => deficit.value < sStar.value)

// Laffer chart geometry
const SVG1_W = 520, SVG1_H = 290
const mg1 = { top: 20, right: 24, bottom: 48, left: 58 }
const PI_MAX_MIN = 4    // default x-range; also covers the π slider (max 3.5)
const PI_MAX_CAP = 60   // safety cap for extremely small deficits

// x-domain widens so the high-inflation equilibrium (and π*) always stay on the chart
const piMax = computed(() => {
  const hi = equilibria.value.high
  const need = Math.max(PI_MAX_MIN, piStar.value * 1.5, hi !== null ? hi * 1.1 : 0)
  return Math.min(PI_MAX_CAP, need)
})

const xS1 = computed(() => d3.scaleLinear([0, piMax.value], [mg1.left, SVG1_W - mg1.right]))
const yS1 = computed(() => d3.scaleLinear([0, sStar.value * 1.25], [SVG1_H - mg1.bottom, mg1.top]))

const lafferPath1 = computed(() => {
  const pts = d3.range(0, piMax.value * 1.0001, piMax.value / 400)
    .map(pi => [xS1.value(pi), yS1.value(seigniorage(pi, alphaM.value))])
  return pts.map((p, i) => `${i === 0 ? 'M' : 'L'}${p[0].toFixed(1)},${p[1].toFixed(1)}`).join(' ')
})

const yDeficit = computed(() => yS1.value(Math.min(deficit.value, sStar.value * 1.22)))
const yPeak1   = computed(() => yS1.value(sStar.value))
const xPiStar  = computed(() => xS1.value(piStar.value))
const xPiCur   = computed(() => xS1.value(piCur.value))
const xPiLow   = computed(() => equilibria.value.low  !== null ? xS1.value(equilibria.value.low)  : null)
const xPiHigh  = computed(() => equilibria.value.high !== null ? xS1.value(equilibria.value.high) : null)

const xTicks1 = computed(() =>
  d3.ticks(0, piMax.value, 8).map(v => ({ v: `${Math.round(v * 100)}%`, x: xS1.value(v), y: SVG1_H - mg1.bottom })))
const yTicks1 = computed(() =>
  d3.ticks(0, sStar.value * 1.2, 5).map(v => ({ v: v.toFixed(3), x: mg1.left, y: yS1.value(v) })))

// ── Ten Monetary Doctrines ─────────────────────────────────────────────────
interface Doctrine {
  id: number
  title: string
  summary: string
  verdict: 'True' | 'False' | 'Depends'
  ref: string
}

const doctrines: Doctrine[] = [
  {
    id: 1, title: 'Monetarism',
    summary: 'Only money growth causes inflation in the long run.',
    verdict: 'True', ref: 'Friedman (1963)'
  },
  {
    id: 2, title: 'Fiscal Theory',
    summary: 'Deficits cause inflation only when monetised (regime-dependent).',
    verdict: 'Depends', ref: 'Sargent-Wallace (1981)'
  },
  {
    id: 3, title: 'Unpleasant Arithmetic',
    summary: 'Tight money today → more bonds → more seigniorage → higher future inflation.',
    verdict: 'True', ref: 'Sargent-Wallace (1981)'
  },
  {
    id: 4, title: 'Friedman Rule',
    summary: 'Optimum: R_m = 0, so π = −r (deflate at real rate).',
    verdict: 'True', ref: 'Friedman (1969)'
  },
  {
    id: 5, title: 'Quantity Theory',
    summary: 'MV = PY; if V stable, π ≈ μ − g (money growth minus output growth).',
    verdict: 'True', ref: 'L&S Ch. 27.1'
  },
  {
    id: 6, title: 'Real Bills Doctrine',
    summary: 'Backing by real productive assets stabilises the price level.',
    verdict: 'False', ref: 'Sargent-Wallace (1982)'
  },
  {
    id: 7, title: 'Currency Board',
    summary: 'Fixed exchange rate eliminates seigniorage and imposes monetary discipline.',
    verdict: 'True', ref: 'L&S Ch. 27.9'
  },
  {
    id: 8, title: 'Legal Restrictions',
    summary: 'Legal restrictions (e.g. reserve requirements) create artificial money demand.',
    verdict: 'Depends', ref: 'Wallace (1983)'
  },
  {
    id: 9, title: 'Backing / FTPL',
    summary: 'Price level determined by present value of government surpluses (fiscal backing).',
    verdict: 'Depends', ref: 'Leeper (1991), Cochrane (2001)'
  },
  {
    id: 10, title: 'Coordination',
    summary: 'Inflation can be a coordination failure — sunspot equilibria exist.',
    verdict: 'True', ref: 'Diamond-Dybvig, Obstfeld'
  },
]

function verdictColor(v: 'True' | 'False' | 'Depends'): string {
  if (v === 'True')   return colors.green
  if (v === 'False')  return colors.magenta
  return colors.yellow
}

// ── Section 2: Unpleasant Monetarist Arithmetic ────────────────────────────
// Gov budget (code timing): d = S_t + B_{t+1} − R·B_t, i.e. B_{t+1} = (1+r)B_t + d − S_t
// S_t = (M_{t+1}−M_t)/p_t = μ_t/(1+μ_t)·(M_{t+1}/p_t), with real balances M_{t+1}/p_t normalized to 1
// Policy A: tight (μ=2%) periods 1-20, forced seigniorage (μ=15%) periods 21-40
// Policy B: moderate (μ=8%) throughout
// Policy C: loose now (μ=12%), tight later (μ=4%)

const T_PERIODS = 40
const MAX_ITER = T_PERIODS

const deficitUMA = ref(0.05)   // primary deficit
const b0         = ref(0.40)   // initial debt/GDP
const realR      = ref(0.03)   // real interest rate
const tightLen   = ref(20)     // tight-period length for Policy A

// Compute inflation path from money growth path
// Simple quantity theory: π_t ≈ μ_t  (normalize velocity=1, output growth=0)
// Seigniorage: s_t = μ_t · m  where m = 1/(1 + π) ≈ 1/(1+μ) (real balances)
// We solve: in tight phase, s < d, so debt grows; in loose phase, s must service accumulated debt

function computePolicy(tightMu: number, looseMu: number, modMu: number, tLen: number,
                        d: number, B0: number, r: number): number[] {
  const piPath: number[] = []
  let B = B0
  for (let t = 1; t <= T_PERIODS; t++) {
    let mu: number
    if (t <= tLen) {
      mu = tightMu
    } else {
      // In the unconstrained policy, loose money must close the gap
      // Required seigniorage = deficit + debt service - tax revenue
      // s = μ/(1+μ); solve for μ: forced
      const needed = d + B * r   // debt service + deficit
      // S(μ) = μ/(1+μ) ≈ needed → μ = needed/(1-needed)
      mu = Math.max(looseMu, Math.min(needed / Math.max(1 - needed, 0.01), 3.0))
    }
    const pi = mu  // inflation ≈ money growth in quantity theory
    piPath.push(pi)
    // Debt accumulation
    const seigniorage_t = mu / (1 + mu)
    B = B * (1 + r) + d - seigniorage_t
    B = Math.max(B, 0)
  }
  return piPath
}

function computePolicyB(mu: number): number[] {
  return Array(T_PERIODS).fill(mu)
}

function computePolicyC(looseMu: number, tightMu: number, tLen: number): number[] {
  const piPath: number[] = []
  for (let t = 1; t <= T_PERIODS; t++) {
    piPath.push(t <= tLen ? looseMu : tightMu)
  }
  return piPath
}

// Animation state
const iter    = ref(0)
const running = ref(false)
let timer: ReturnType<typeof setInterval> | null = null

const animState = computed<AnimationState>(() =>
  iter.value === 0 ? 'idle' : running.value ? 'playing' : iter.value >= MAX_ITER ? 'done' : 'paused')

function step() { if (iter.value < MAX_ITER) iter.value++ }
function start() {
  if (iter.value >= MAX_ITER) return
  running.value = true
  timer = setInterval(() => {
    if (iter.value >= MAX_ITER) { stop(); return }
    iter.value++
  }, 80)
}
function stop() {
  running.value = false
  if (timer) { clearInterval(timer); timer = null }
}
function reset() { stop(); iter.value = 0 }

onUnmounted(() => { if (timer) clearInterval(timer) })

watch([deficitUMA, b0, realR, tightLen], () => reset())

const policyA = computed(() =>
  computePolicy(0.02, 0.15, 0.08, tightLen.value, deficitUMA.value, b0.value, realR.value))
const policyB = computed(() => computePolicyB(0.08))
const policyC = computed(() =>
  computePolicyC(0.12, 0.04, tightLen.value))

// Chart geometry for UMA
const SVG2_W = 580, SVG2_H = 300
const mg2 = { top: 20, right: 100, bottom: 48, left: 58 }

const periods = computed(() => d3.range(1, iter.value + 1))

const piMax2 = computed(() => {
  const allPi = [...policyA.value, ...policyB.value, ...policyC.value]
  return Math.min(d3.max(allPi) ?? 0.2, 0.5) * 1.15
})

const xS2 = computed(() => d3.scaleLinear([1, T_PERIODS], [mg2.left, SVG2_W - mg2.right]))
const yS2 = computed(() => d3.scaleLinear([0, piMax2.value], [SVG2_H - mg2.bottom, mg2.top]))

function makePath(data: number[], n: number): string {
  return data.slice(0, n).map((pi, i) =>
    `${i === 0 ? 'M' : 'L'}${xS2.value(i + 1).toFixed(1)},${yS2.value(pi).toFixed(1)}`
  ).join(' ')
}

const pathA = computed(() => makePath(policyA.value, iter.value))
const pathB = computed(() => makePath(policyB.value, iter.value))
const pathC = computed(() => makePath(policyC.value, iter.value))

const xTicks2 = computed(() =>
  d3.ticks(1, T_PERIODS, 8).map(v => ({ v, x: xS2.value(v), y: SVG2_H - mg2.bottom })))
const yTicks2 = computed(() =>
  d3.ticks(0, piMax2.value, 5).map(v => ({ v: `${Math.round(v * 100)}%`, x: mg2.left, y: yS2.value(v) })))

const tightLine = computed(() => xS2.value(tightLen.value))
const yFriedman = computed(() => yS2.value(0))  // π = 0 is not Friedman rule but useful reference

// Equations
const eqQT       = 'MV = PY \\implies \\pi = \\mu - g_{\\text{gdp}}'
const eqSeignLaffer = 'S(\\pi) = \\frac{\\pi}{1+\\pi}\\,e^{-\\alpha_m \\pi},\\quad S\'(\\pi^*) = 0 \\iff \\pi^*(1+\\pi^*) = \\frac{1}{\\alpha_m} \\iff \\pi^* = \\frac{-1+\\sqrt{1+4/\\alpha_m}}{2}'
const eqGovBudget  = 'd = S_t + B_{t+1} - R\\,B_t,\\quad S_t = \\frac{M_{t+1}-M_t}{p_t} = \\frac{\\mu_t}{1+\\mu_t}\\,\\frac{M_{t+1}}{p_t} \\;\\overset{M_{t+1}/p_t\\,=\\,1}{=}\\; \\frac{\\mu_t}{1+\\mu_t}'
const eqFriedman   = 'R_m = R = \\beta^{-1} \\iff i = 0 \\implies \\frac{p_{t+1}}{p_t} = \\beta,\\;\\; \\pi^{\\text{opt}} = \\beta - 1 \\approx -r'
// Additional catalog equations — Ch27
// Shopping-time resource constraint (27.2.1)
const eqResourceCon = 'c_t + g_t = y'
// Shopping-time constraint (27.2.3–27.2.4)
const eqShoppingTime = '1 = \\ell_t + s_t,\\quad s_t = H\\!\\left(c_t,\\, \\frac{m_{t+1}}{p_t}\\right) = \\frac{c_t}{m_{t+1}/p_t}'
// Euler equation for bonds (27.2.11) and money demand (27.2.17)
const eqEuler = 'R_t = \\frac{1}{\\beta}\\frac{u_c(t) - u_\\ell(t)H_c(t)}{u_c(t+1)-u_\\ell(t+1)H_c(t+1)},\\quad \\frac{m_{t+1}}{p_t} = F\\!\\left(c_t,\\frac{R_{mt}}{R_t}\\right)'
// Price Level Determination — FTPL (27.2.23)
const eqFTPL = '\\frac{M_0}{p_0} = f(R_m) - (g + B_0 - \\tau_0) + \\frac{B}{R}'
// Stationary equilibrium seigniorage (27.2.22)
const eqStatEq = 'g - \\tau + B\\frac{R-1}{R} = f(R_m)(1 - R_m)'
// Open-market neutrality (27.3.1)
const eqOpenMkt = '\\left(1 - \\tfrac{1}{R}\\right)(\\bar{B} - B) = \\bar{\\tau} - \\tau'

// ═══════════════════════════════════════════════════════════════
// SECTION 3: THE BOOK'S SHOPPING-TIME EXAMPLE (§27.2.5–27.2.7, §27.3)
// u = c^{1−σ}/(1−σ) + ℓ^{1−σ}/(1−σ), H(c, m̂) = c/m̂ (ε = 1 in 27.2.5), y = 1.
// Money demand f(R_m) solves (27.2.16) in a stationary equilibrium with R = 1/β:
//   (1 − βR_m)[(ℓ/c)^σ − 1/m̂] = c/m̂²,   ℓ = 1 − c/m̂,  c = y − g
// Stationary condition (27.2.22): g − τ + B(R − 1)/R = f(R_m)(1 − R_m)
// ═══════════════════════════════════════════════════════════════

const stG     = ref(0.2)    // g
const stTau   = ref(0.17)   // τ
const stB     = ref(1.0)    // B
const stSigma = ref(2.0)    // σ
const stBeta  = ref(0.96)   // β

/** Real balances m̂ = f(R_m) from (27.2.16); bisection on log m̂ over (c, ∞). */
function stMoneyDemand(Rm: number, c: number, sigma: number, beta: number): number {
  const k = 1 - beta * Rm
  if (k <= 0) return Infinity                    // at R_m ≥ R money demand is never satiated
  let lo = Math.log(c), hi = Math.log(c) + 20
  for (let i = 0; i < 60; i++) {
    const mid = (lo + hi) / 2, m = Math.exp(mid), l = 1 - c / m
    const G = k * (Math.pow(l / c, sigma) - 1 / m) - c / (m * m)
    if (G < 0) lo = mid; else hi = mid
  }
  return Math.exp((lo + hi) / 2)
}
const stSeig = (Rm: number, c: number, s: number, b: number) => stMoneyDemand(Rm, c, s, b) * (1 - Rm)
/** Stationary R_m solving (27.2.22). Seigniorage is decreasing in R_m here, so the root is unique. */
function stSolveRm(d: number, c: number, sigma: number, beta: number): number | null {
  let lo = 1e-6, hi = 1 / beta - 1e-9
  if (stSeig(lo, c, sigma, beta) <= d) return null
  for (let i = 0; i < 60; i++) {
    const mid = (lo + hi) / 2
    if (stSeig(mid, c, sigma, beta) > d) lo = mid; else hi = mid
  }
  return (lo + hi) / 2
}

const stC = computed(() => 1 - stG.value)
const stR = computed(() => 1 / stBeta.value)
const stInterest = computed(() => stB.value * (stR.value - 1) / stR.value)
const stD = computed(() => stG.value - stTau.value + stInterest.value)
const stRm = computed(() => stSolveRm(stD.value, stC.value, stSigma.value, stBeta.value))
const stF = computed(() => stRm.value === null ? NaN : stMoneyDemand(stRm.value, stC.value, stSigma.value, stBeta.value))
const stF0 = computed(() => stMoneyDemand(1e-6, stC.value, stSigma.value, stBeta.value))
const stInfl = computed(() => stRm.value === null ? NaN : 1 / stRm.value - 1)
const stRmMax = computed(() => 1 + 0.85 * (stR.value - 1))   // right end of the R_m axis, short of R

function stCurve(fn: (Rm: number) => number): [number, number][] {
  const pts: [number, number][] = [], lo = 0.6, hi = stRmMax.value, N = 90
  for (let i = 0; i <= N; i++) {
    const Rm = lo + (hi - lo) * i / N
    pts.push([Rm, fn(Rm)])
  }
  return pts
}
const stDemandSeries = computed((): PlotSeries[] => [
  { name: 'f(R_m)', points: stCurve(Rm => stMoneyDemand(Rm, stC.value, stSigma.value, stBeta.value)), color: colors.cyan },
])
const stSeigSeries = computed((): PlotSeries[] => [
  { name: 'f(R_m)(1 − R_m)', points: stCurve(Rm => stSeig(Rm, stC.value, stSigma.value, stBeta.value)), color: colors.accent },
])
const stUmaSeries = computed((): PlotSeries[] => {
  const pts: [number, number][] = [], N = 40
  const c = stC.value, s = stSigma.value, b = stBeta.value, R = stR.value
  for (let i = 0; i <= N; i++) {
    const B = 3 * i / N
    const Rm = stSolveRm(stG.value - stTau.value + B * (R - 1) / R, c, s, b)
    pts.push([B, Rm === null ? NaN : 100 * (1 / Rm - 1)])
  }
  return [
    { name: 'τ fixed (unpleasant arithmetic)', points: pts, color: colors.magenta },
    { name: 'τ adjusted by (27.3.1)', points: [[stB.value, 100 * stInfl.value], [3, 100 * stInfl.value]], color: colors.green, dashed: true },
  ]
})

// ── Worked example 1: the stationary equilibrium, step by step (uses the Section 3 sliders)
const stSteps = computed((): ExampleStep[] => {
  const c = stC.value, R = stR.value, d = stD.value, b = stBeta.value, s = stSigma.value
  const Rm = stRm.value
  const steps: ExampleStep[] = [
    { title: 'Stationary prices', text: 'With constant consumption the bond Euler equation (27.2.14) gives $R = 1/\\beta$, and the resource constraint (27.2.1) with $y = 1$ gives $c = 1 - g$:', latex: `R = 1/${fmt(b, 2)} = ${fmt(R, 4)}, \\qquad c = 1 - ${fmt(stG.value, 2)} = ${fmt(c, 2)}` },
    { title: 'Deficit to finance', text: 'The left side of (27.2.22) is the net-of-interest deficit plus interest on the stationary debt:', latex: `d = (g - \\tau) + B\\,\\frac{R-1}{R} = ${fmt(stG.value - stTau.value, 3)} + ${fmt(stB.value, 2)}\\times ${fmt((R - 1) / R, 4)} = ${fmt(d, 4)}` },
    { title: 'Money demand (27.2.16)', text: 'With $H = c/\\hat m$ and $u_c/u_\\ell = (\\ell/c)^{\\sigma}$, real balances $\\hat m = f(R_m)$ solve', latex: `(1 - \\beta R_m)\\Bigl[\\Bigl(\\frac{1 - c/\\hat m}{c}\\Bigr)^{${fmt(s, 2)}} - \\frac{1}{\\hat m}\\Bigr] = \\frac{c}{\\hat m^{2}}` },
  ]
  if (Rm === null) {
    steps.push({ title: 'No stationary equilibrium', text: `Seigniorage can never exceed $f(0^+) = ${fmt(stF0.value, 3)}$, the real balances people hold even as inflation becomes extreme, and $d = ${fmt(d, 4)}$ is above that.` })
    return steps
  }
  const f = stF.value
  steps.push(
    { title: 'Solve (27.2.22) for R_m', text: 'Seigniorage $f(R_m)(1-R_m)$ falls as $R_m$ rises in this example, so there is one root. Bisection gives', latex: `f(R_m)(1 - R_m) = ${fmt(f, 4)} \\times ${fmt(1 - Rm, 4)} = ${fmt(f * (1 - Rm), 4)} = d`, result: `R_m = ${fmt(Rm, 4)}` },
    { title: 'Inflation and shopping time', text: 'Gross inflation is $p_{t+1}/p_t = 1/R_m$, and households spend $s = c/\\hat m$ of their time shopping:', latex: `\\pi = \\frac{1}{${fmt(Rm, 4)}} - 1 = ${fmt(100 * (1 / Rm - 1), 2)}\\%, \\qquad s = \\frac{${fmt(c, 2)}}{${fmt(f, 3)}} = ${fmt(c / f, 4)}` },
  )
  return steps
})

// ── Worked example 2: an open market sale with and without the tax change (27.3.1)
const exDeltaB = ref(0.5)
const omoSteps = computed((): ExampleStep[] => {
  const c = stC.value, s = stSigma.value, b = stBeta.value, R = stR.value
  const B0 = stB.value, B1 = B0 + exDeltaB.value
  const d0 = stD.value, d1 = d0 + exDeltaB.value * (R - 1) / R
  const Rm0 = stRm.value, Rm1 = stSolveRm(d1, c, s, b)
  const dTau = (1 - 1 / R) * exDeltaB.value
  const pct = (x: number | null) => x === null ? '\\text{none}' : `${fmt(100 * (1 / x - 1), 2)}\\%`
  return [
    { title: 'Before the sale', text: `Start from the equilibrium set by the section sliders: $\\bar B = ${fmt(B0, 2)}$, $d = ${fmt(d0, 4)}$, inflation $${pct(Rm0)}$.` },
    { title: 'Sell bonds, keep τ fixed', text: `Debt rises to $\\hat B = ${fmt(B1, 2)}$. Interest costs rise by $(1 - 1/R)(\\hat B - \\bar B)$, so the left side of (27.2.22) becomes`, latex: `\\hat d = ${fmt(d0, 4)} + ${fmt((R - 1) / R, 4)}\\times ${fmt(exDeltaB.value, 2)} = ${fmt(d1, 4)}` },
    { title: 'New stationary inflation', text: 'Solving (27.2.22) again with the same money demand:', latex: `R_m = ${Rm1 === null ? '\\text{none}' : fmt(Rm1, 4)} \\;\\Rightarrow\\; \\pi = ${pct(Rm1)}`, result: `\\Delta\\pi = ${Rm0 === null || Rm1 === null ? '\\text{n/a}' : fmt(100 * (1 / Rm1 - 1 / Rm0), 2) + '\\text{ pp}'}` },
    { title: 'Sell bonds and raise τ (27.3.1)', text: 'If the tax rises by the extra interest bill, the left side of (27.2.22) is unchanged, so $R_m$ and inflation stay where they were:', latex: `\\hat\\tau - \\bar\\tau = \\Bigl(1 - \\frac{1}{R}\\Bigr)(\\hat B - \\bar B) = ${fmt((R - 1) / R, 4)} \\times ${fmt(exDeltaB.value, 2)} = ${fmt(dTau, 4)}` },
  ]
})
</script>

<template>
  <div class="chapter-page">
    <header class="ch-header">
      <div class="ch-num mono">Chapter 27</div>
      <h1 class="ch-title">Fiscal-Monetary Theories of Inflation</h1>
      <p class="ch-subtitle">Seigniorage Laffer curve, ten monetary doctrines, unpleasant monetarist arithmetic</p>
    </header>

    <ChapterIntro
      overview="Chapter 27 asks what determines inflation in the long run. The fiscal theory of the price level says the government's budget constraint — not just money growth — determines inflation. The seigniorage Laffer curve shows that the government can raise at most a finite amount S* as an inflation tax; beyond the revenue-maximizing inflation rate, higher inflation reduces revenue. Sargent-Wallace's 'unpleasant monetarist arithmetic' shows that tight money today can cause more inflation later if it leads to larger deficits."
      :keyIdeas="[
        'Seigniorage revenue S(π) = (π/1+π)·exp(-αm·π) first rises then falls with inflation — a Laffer curve. The revenue-maximizing inflation rate solves π*(1+π*) = 1/αm, i.e. π* = (−1 + √(1 + 4/αm))/2. Above π*, higher inflation reduces real money balances enough to lower total revenue.',
        'Two equilibria: when the fiscal deficit d < S*, there are two inflation rates that finance it — a stable low-inflation equilibrium (left of peak) and an unstable high-inflation equilibrium (right of peak). The economy must coordinate on one.',
        'Unpleasant monetarist arithmetic (Sargent-Wallace 1981): if a tight monetary policy today requires higher deficits tomorrow (because interest costs rise), the central bank may be forced to monetize a larger debt in the future — generating more inflation overall despite short-run tightness.',
        'The fiscal theory of the price level (Woodford): government debt is valued like equity — the price level adjusts to equate the real value of nominal debt with the present value of future surpluses. Monetary policy alone cannot pin the price level without fiscal backing.',
      ]"
    />

    <!-- ══ Section 1: Seigniorage Laffer Curve ══════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Seigniorage Laffer Curve &amp; Ten Monetary Doctrines</h2>
      <p class="section-desc">
        In the shopping-time model, money demand falls with inflation: M/P ≈ c·e<sup>−α<sub>m</sub>π</sup>.
        Seigniorage revenue S(π) = (π/1+π)·e<sup>−α<sub>m</sub>π</sup> first rises then falls —
        a <em>Laffer curve</em>. The peak S* at π*, where π*(1+π*) = 1/α<sub>m</sub>, is the maximum feasible inflation tax.
        When the deficit d exceeds S*, no stationary equilibrium exists.
        The two intersection points are a <span :style="{color: colors.green}">stable low-inflation</span>
        equilibrium and an <span :style="{color: colors.magenta}">unstable high-inflation</span> equilibrium.
      </p>

      <div class="s1-layout">
        <div class="controls-col">
          <SliderControl label="\alpha_m \text{ (money elast.)}" :min="0.5" :max="3.5" :step="0.05" v-model="alphaM" />
          <SliderControl label="d \text{ (deficit)}" :min="0.00" :max="0.15" :step="0.005" v-model="deficit" />
          <SliderControl label="\pi \text{ (inflation)}" :min="0.0" :max="3.5" :step="0.02" v-model="piCur" />

          <div class="stat-grid">
            <div class="stat-card">
              <span class="stat-label">π* (peak)</span>
              <span class="stat-value" :style="{color: colors.accent}">{{ (piStar * 100).toFixed(0) }}%</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">S* (max revenue)</span>
              <span class="stat-value" :style="{color: colors.cyan}">{{ sStar.toFixed(4) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">S(π_cur)</span>
              <span class="stat-value" :style="{color: colors.yellow}">{{ sCur.toFixed(4) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">Feasible?</span>
              <span class="stat-value" :style="{color: feasible ? colors.green : colors.magenta}">
                {{ feasible ? 'Yes' : 'No (d > S*)' }}
              </span>
            </div>
          </div>

          <div class="equil-panel" v-if="feasible">
            <div class="equil-item">
              <span class="eq-dot" :style="{background: colors.green}"></span>
              <span>Low-π equil: <strong>{{ ((equilibria.low ?? 0) * 100).toFixed(1) }}%</strong> (stable)</span>
            </div>
            <div class="equil-item">
              <span class="eq-dot" :style="{background: colors.magenta}"></span>
              <span>High-π equil: <strong>{{ equilibria.high !== null ? `${(equilibria.high * 100).toFixed(1)}%` : 'none (d = 0)' }}</strong> (unstable)</span>
            </div>
          </div>
          <div class="equil-panel fail" v-else>
            <strong>d &gt; S*:</strong> No stationary monetary equilibrium exists — inflation is unbounded.
          </div>

          <EquationCard
            label="Seigniorage Laffer"
            :latex="eqSeignLaffer"
            description="Inflation-tax revenue when real balances decay exponentially with inflation: revenue rises, peaks, then falls."
            purpose="Shows that money creation can finance at most a finite deficit S*, and that any smaller deficit is financed at two different inflation rates."
            intuition="Revenue is a tax rate times a tax base. The rate π/(1+π) — which is 1 − Rm in L&amp;S notation, with Rm = 1/(1+π) the gross return on currency — rises with inflation, while the base, real balances proportional to exp(−αm·π), shrinks. At low π the rate effect dominates, at high π the base erodes faster, so revenue is hump-shaped like f(Rm)(1 − Rm) in (27.2.22). A larger αm (more elastic money demand) lowers the peak and shifts it left, so the deficit line in the chart stops intersecting the curve sooner. Setting d ln S/dπ = 1/[π(1+π)] − αm to zero gives the peak π*(1+π*) = 1/αm; since 1/[π(1+π)] falls monotonically, the peak is unique and every deficit below S* is met once on each side of it. (π* = 1/αm would be the peak of the Cagan form π·exp(−αm·π), which uses π rather than π/(1+π) as the tax rate.)"
            notation="S(\pi) — real seigniorage revenue; \pi — net inflation rate; \frac{\pi}{1+\pi} — inflation-tax rate on real balances; \alpha_m — semi-elasticity of money demand with respect to inflation; \pi^* — revenue-maximizing inflation rate, where S′(π*) = 0"
          />
        </div>

        <!-- Laffer chart -->
        <svg class="chart-svg" viewBox="0 0 520 290" style="width:100%; height:auto">
          <!-- Grid -->
          <line v-for="t in xTicks1" :key="'gx'+t.v"
            :x1="t.x" :y1="mg1.top" :x2="t.x" :y2="SVG1_H-mg1.bottom"
            stroke="#1a1a1a" stroke-width="0.8" />
          <line v-for="t in yTicks1" :key="'gy'+t.v"
            :x1="mg1.left" :y1="t.y" :x2="SVG1_W-mg1.right" :y2="t.y"
            stroke="#1a1a1a" stroke-width="0.8" />

          <!-- Friedman Rule marker (π = -r ≈ -3%, shown as π = 0 boundary) -->
          <line :x1="xS1(0)" :y1="mg1.top" :x2="xS1(0)" :y2="SVG1_H-mg1.bottom"
            :stroke="colors.dim" stroke-width="1" stroke-dasharray="3,3" />

          <!-- S* (peak) horizontal -->
          <line :x1="mg1.left" :y1="yPeak1" :x2="SVG1_W-mg1.right" :y2="yPeak1"
            :stroke="colors.cyan" stroke-width="1.2" stroke-dasharray="5,3" />
          <text :x="SVG1_W-mg1.right-4" :y="yPeak1-4" text-anchor="end" :fill="colors.cyan" font-size="10">S*</text>

          <!-- Deficit line -->
          <line v-if="deficit > 0" :x1="mg1.left" :y1="yDeficit" :x2="SVG1_W-mg1.right" :y2="yDeficit"
            :stroke="feasible ? colors.yellow : colors.magenta" stroke-width="1.5" stroke-dasharray="6,4" />
          <text v-if="deficit > 0" :x="mg1.left+4" :y="yDeficit-4"
            :fill="feasible ? colors.yellow : colors.magenta" font-size="10">
            d = {{ deficit.toFixed(3) }}
          </text>

          <!-- Laffer curve -->
          <path :d="lafferPath1" :stroke="colors.accent" stroke-width="2.5" fill="none" />

          <!-- Peak dot -->
          <circle :cx="xPiStar" :cy="yPeak1" r="5" :fill="colors.accent" />
          <text :x="xPiStar+6" :y="yPeak1-6" :fill="colors.accent" font-size="10">π*={{ (piStar*100).toFixed(0) }}%</text>

          <!-- Low-inflation equilibrium (stable, green) -->
          <circle v-if="xPiLow !== null && feasible" :cx="xPiLow" :cy="yDeficit" r="6"
            :fill="colors.green" opacity="0.9" />
          <text v-if="xPiLow !== null && feasible" :x="xPiLow" :y="yDeficit+18"
            text-anchor="middle" :fill="colors.green" font-size="10">stable</text>

          <!-- High-inflation equilibrium (unstable, magenta) -->
          <circle v-if="xPiHigh !== null && feasible" :cx="xPiHigh" :cy="yDeficit" r="6"
            :fill="colors.magenta" opacity="0.9" />
          <text v-if="xPiHigh !== null && feasible" :x="xPiHigh" :y="yDeficit+18"
            text-anchor="middle" :fill="colors.magenta" font-size="10">unstable</text>

          <!-- Current π marker -->
          <line :x1="xPiCur" :y1="mg1.top" :x2="xPiCur" :y2="SVG1_H-mg1.bottom"
            :stroke="colors.green" stroke-width="1" stroke-dasharray="3,3" opacity="0.6" />
          <circle :cx="xPiCur" :cy="yS1(sCur)" r="4" :fill="colors.green" />
          <text :x="xPiCur+5" :y="yS1(sCur)-5" :fill="colors.green" font-size="9">now</text>

          <!-- Axes -->
          <line :x1="mg1.left" :y1="SVG1_H-mg1.bottom" :x2="SVG1_W-mg1.right" :y2="SVG1_H-mg1.bottom" stroke="#555" stroke-width="1.5" />
          <line :x1="mg1.left" :y1="mg1.top" :x2="mg1.left" :y2="SVG1_H-mg1.bottom" stroke="#555" stroke-width="1.5" />
          <g v-for="t in xTicks1" :key="'tx1'+t.v">
            <text :x="t.x" :y="SVG1_H-mg1.bottom+14" text-anchor="middle" fill="#888" font-size="10">{{ t.v }}</text>
          </g>
          <g v-for="t in yTicks1" :key="'ty1'+t.v">
            <text :x="mg1.left-6" :y="t.y+4" text-anchor="end" fill="#888" font-size="10">{{ t.v }}</text>
          </g>
          <text :x="SVG1_W/2" :y="SVG1_H-6" text-anchor="middle" fill="#aaa" font-size="12">π — inflation rate</text>
          <text :x="mg1.left-44" :y="SVG1_H/2" text-anchor="middle" fill="#aaa" font-size="12"
            :transform="`rotate(-90,${mg1.left-44},${SVG1_H/2})`">S(π) — seigniorage revenue</text>
        </svg>
      </div>

      <!-- Ten Doctrines grid -->
      <h3 class="subsection-title">Ten Monetary Doctrines (L&amp;S Ch. 27)</h3>
      <div class="doctrines-grid">
        <div v-for="d in doctrines" :key="d.id" class="doctrine-card">
          <div class="doctrine-header">
            <span class="doctrine-num">{{ d.id }}</span>
            <span class="doctrine-title">{{ d.title }}</span>
            <span class="doctrine-verdict" :style="{color: verdictColor(d.verdict), borderColor: verdictColor(d.verdict)}">
              {{ d.verdict }}
            </span>
          </div>
          <p class="doctrine-summary">{{ d.summary }}</p>
          <span class="doctrine-ref">{{ d.ref }}</span>
        </div>
      </div>

      <div class="eq-grid">
        <EquationCard
          label="Quantity Theory"
          :latex="eqQT"
          description="Quantity equation in growth rates: with stable velocity, inflation equals money growth minus real output growth."
          purpose="Provides the monetarist benchmark against which the chapter's fiscal theories of inflation are judged."
          intuition="Taking growth rates of MV = PY with V constant gives π = μ − g_gdp. In L&amp;S §27.3 this quantity-theory outcome survives an open market operation only if taxes adjust as in (27.3.1) to service the new debt; then money and the price level move proportionately and inflation is unchanged. Without that fiscal adjustment the budget constraint (27.2.22), not the money stock, pins down inflation — the doctrine holds only when fiscal policy is passive."
          notation="M — nominal money stock; V — velocity of money; P — price level; Y — real output; \pi — inflation rate; \mu — money growth rate; g_{\text{gdp}} — real output growth rate"
        />
        <EquationCard
          label="Friedman Rule"
          :latex="eqFriedman"
          description="Optimal monetary policy: remove the opportunity cost of holding money by deflating at the real interest rate."
          purpose="States the optimum-quantity-of-money prescription: money should earn the same gross real return as bonds, R_m = R = 1/β, so the net nominal interest rate is zero."
          intuition="In the shopping-time model real balances are socially valuable because they save shopping time, yet households economize on them whenever bonds out-earn currency. Equalizing the two returns — R_m = R = 1/β, equivalently i = 0 by (27.2.8) since 1 + i = R/R_m — removes that wedge. Because R_m = p_t/p_{t+1}, this means the price level falls at gross rate β each period: net inflation β − 1 = −r/(1 + r), roughly minus the real rate r. Under the technology (27.2.5) money demand is never satiated, so the rule can only be approached, and the deflation must be backed by fiscal surpluses or government lending to retire currency."
          notation="R_m — gross real return on currency, p_t/p_{t+1}; R — gross real return on bonds, equal to 1/β; \beta — discount factor; i — net nominal interest rate, with 1 + i = R/R_m; p_t — price level; \pi^{\text{opt}} — optimal net inflation rate; r — net real interest rate, R − 1"
        />
        <EquationCard label="Resource constraint (27.2.1)" :latex="eqResourceCon" tag="27.2.1" description="Goods market clearing in the shopping-time endowment economy."
          purpose="Goods market clearing in the shopping-time economy: the constant endowment y is split between private consumption and government purchases."
          intuition="Output is an endowment, so in a stationary equilibrium with constant g consumption is fixed at c = y − g whatever the inflation rate. Inflation does not reduce goods; it reduces leisure, because lower real balances raise shopping time s = H(c, m̂) in the time constraint (27.2.3). That lost leisure is the welfare cost of inflation in this model."
          notation="y — constant endowment of the single good; c_t — private consumption; g_t — government purchases"
        />
        <EquationCard label="Shopping-time technology (27.2.3–5)" :latex="eqShoppingTime" tag="27.2.3–5" color="cyan" description="Time budget and the Clower shopping-time constraint: real balances reduce shopping time."
          purpose="Defines how real money balances reduce the time needed for transactions — the micro-foundation for money demand."
          intuition="One unit of time is split between leisure ℓ_t and shopping s_t. Shopping time rises with consumption and falls with real balances m_{t+1}/p_t, so money is valued because it saves time. The card shows the book’s example H = c/m̂, the case ε = 1 of (27.2.5); c/m̂ is the velocity of money, so shopping time equals velocity. Since s ≤ 1, real balances can never fall below c."
          notation="\ell_t — leisure; s_t — shopping time; c_t — consumption; m_{t+1}/p_t — real balances carried out of t; H — shopping-time function"
        />
        <EquationCard label="Euler + money demand (27.2.14,17)" :latex="eqEuler" tag="27.2.14,17" color="yellow" description="Bond Euler equation and real money demand derived from household optimisation."
          purpose="The household's optimal conditions: the bond Euler equation and the money demand equation derived from shopping-time optimization."
          intuition="The bond Euler equation (27.2.14) prices bonds using the marginal value of goods net of the shopping time that consumption requires; with constant consumption it gives R = 1/β. Money demand (27.2.17) depends on consumption and on R_m/R = 1/(1 + i): a higher nominal rate makes holding currency costlier, so households hold less and shop more. The NEW section below solves this for the book’s example."
          notation="R_t — gross real interest rate; R_{mt} — gross real return on currency p_t/p_{t+1}; u_c, u_\ell — marginal utilities; H_c — extra shopping time per unit of consumption; F — money demand function; \beta — discount factor"
        />
        <EquationCard label="Stationary equilibrium seigniorage (27.2.22)" :latex="eqStatEq" tag="27.2.22" color="green" description="Government budget balance in stationary equilibrium: deficit financed by inflation tax."
          purpose="The government's budget balance condition in steady state: the inflation tax must cover the deficit."
          intuition="This pins down the equilibrium inflation rate given a deficit. The Laffer curve shape means there are two solutions (low and high inflation equilibria). The low-inflation equilibrium is stable; the high-inflation equilibrium is unstable — small perturbations cause explosive or deflationary dynamics."
          notation="g — government purchases; \tau — lump-sum tax from t = 1 on; B — stationary real government debt; R — gross real interest rate, equal to 1/β; R_m — stationary gross real return on currency, p_t/p_{t+1}; f(R_m) — real money demand; 1 - R_m — inflation-tax rate"
        />
        <EquationCard label="Initial price level (27.2.23)" :latex="eqFTPL" tag="27.2.23" color="magenta" description="Time-0 government budget constraint, which pins down the initial price level p₀ once (27.2.22) has fixed the return on currency R_m."
          purpose="Closes the shopping-time model: (27.2.22) determines R_m, then (27.2.23) determines p₀ — L&amp;S §27.2.7 calls the pair recursive."
          intuition="At t = 0 the government must pay for purchases g and maturing real debt B₀ net of taxes τ₀, raising funds by selling new bonds B/R and new currency M₁/p₀ = f(R_m). The left side is the real value of the inherited nominal money stock M₀; because M₀ is given in dollars, the only way the budget can balance is through p₀. A larger time-0 gross deficit g + B₀ − τ₀, or less new borrowing B/R, lowers M₀/p₀ and so raises the initial price level. This is the book’s fiscal theory of inflation (§27.2.7): the government commits to (g, τ₀, τ, B) and the market determines R_m and p₀; if the right side is not positive, no monetary equilibrium exists."
          notation="M_0 — initial nominal money stock (inherited); p_0 — initial price level; f(R_m) — real money demand M_1/p_0 at return R_m; R_m — stationary gross real return on currency from (27.2.22); g — government purchases; B_0 — initial real government debt; \tau_0 — lump-sum tax at t = 0; B — stationary real debt from t = 1 on; R — gross real interest rate, equal to 1/β"
        />
        <EquationCard
          label="Open-market neutrality (27.3.1)"
          :latex="eqOpenMkt"
          tag="27.3.1"
          description="Bond-for-money swap that leaves inflation unchanged: requires offsetting tax adjustment."
          purpose="Redefines an open market operation so that the monetary authority also adjusts taxes, disarming unpleasant monetarist arithmetic."
          intuition="An open market sale raises debt from B̄ to B and so raises permanent interest costs by (1 − 1/R)(B − B̄) — exactly the change in the B(R − 1)/R term of (27.2.22). Raising the lump-sum tax τ by the same amount keeps the gross-of-interest deficit, and hence the stationary return on currency R_m, unchanged. Money and the price level then fall proportionately: a version of the pure quantity theory is salvaged. Drop the tax adjustment and the same sale permanently raises inflation."
          notation="\bar{B} — real government debt in the initial equilibrium; B — real debt after the operation; \bar{\tau} — initial lump-sum tax from t = 1 on; \tau — lump-sum tax after the operation; R — gross real interest rate, equal to 1/β"
        />
      </div>
    </section>

    <!-- ══ Section 2: Unpleasant Monetarist Arithmetic ══════════════════════ -->
    <section class="section">
      <h2 class="section-title">Unpleasant Monetarist Arithmetic (Sargent-Wallace 1981)</h2>
      <p class="section-desc">
        The government budget constraint d = S<sub>t</sub> + B<sub>t+1</sub> − R·B<sub>t</sub>
        links seigniorage S<sub>t</sub> to debt dynamics (real balances are held fixed at one, so
        S<sub>t</sub> = μ<sub>t</sub>/(1+μ<sub>t</sub>) is just the inflation-tax rate).
        <strong style="color: #4caf50">Policy A</strong>: tight money (μ=2%) for the first
        <em>T</em> periods, then forced to generate seigniorage (μ≈15%) — more inflation in the long run.
        <strong style="color: #26c6da">Policy B</strong>: moderate money (μ=8%) throughout.
        <strong style="color: #ab47bc">Policy C</strong>: loose now (μ=12%), tight later (μ=4%).
        <em>Present value of seigniorage must equal the real value of debt.</em>
        Timing matters even when totals are equal.
      </p>

      <div class="s2-layout">
        <div class="controls-col">
          <SliderControl label="d \text{ (primary deficit)}" :min="0.01" :max="0.12" :step="0.005" v-model="deficitUMA" />
          <SliderControl label="B_0 \text{ (debt/GDP)}" :min="0.1" :max="1.0" :step="0.05" v-model="b0" />
          <SliderControl label="r \text{ (real rate)}" :min="0.01" :max="0.08" :step="0.005" v-model="realR" />
          <SliderControl label="T \text{ (tight period)}" :min="5" :max="35" :step="1" v-model="tightLen" />

          <StepAnimator
            :state="animState"
            :iter="iter"
            :max-iter="MAX_ITER"
            @play="start"
            @pause="stop"
            @step="step"
            @reset="reset"
          />

          <div class="policy-legend">
            <div class="legend-item">
              <span class="legend-line" :style="{background: colors.green}"></span>
              <span>Policy A: tight → forced loose (Sargent-Wallace)</span>
            </div>
            <div class="legend-item">
              <span class="legend-line" :style="{background: colors.cyan}"></span>
              <span>Policy B: moderate throughout</span>
            </div>
            <div class="legend-item">
              <span class="legend-line" :style="{background: colors.magenta}"></span>
              <span>Policy C: loose now, tight later</span>
            </div>
          </div>

          <EquationCard
            label="Gov. budget constraint"
            :latex="eqGovBudget"
            description="Stylized period budget used by the simulation: the constant primary deficit d is financed by seigniorage plus net new borrowing."
            purpose="Drives the unpleasant-arithmetic simulation: any deficit not covered by seigniorage today is borrowed and must be serviced with seigniorage later."
            intuition="Iterated forward, the constraint says the present value of seigniorage must cover initial debt plus the present value of deficits, so tight money only changes timing. Under Policy A the low μ leaves a gap, debt compounds at rate r, and when the tight phase ends at T seigniorage must cover d + rB — a larger burden, hence higher inflation, than if money had been printed earlier. Raising r, B₀ or T makes the eventual inflation jump bigger. In general seigniorage is the inflation-tax rate μ/(1+μ) times the tax base M(t+1)/p(t); the simulation fixes that base at one, so S_t equals the rate alone and real balances do not shrink as μ rises — there is no Laffer curve here, unlike f(R_m)(1 − R_m) in (27.2.22)."
            notation="d — constant primary (net-of-interest) deficit; S_t — real seigniorage revenue; B_t — real government debt at the start of t, before interest; R — gross real interest rate, 1 + r; M_t — nominal money stock; p_t — price level; \mu_t — money growth rate, M_{t+1} = (1 + μ_t)M_t; M_{t+1}/p_t — real balances, normalized to 1 in the simulation"
          />
        </div>

        <!-- UMA chart -->
        <svg class="chart-svg" viewBox="0 0 580 300" style="width:100%; height:auto">
          <!-- Grid -->
          <line v-for="t in xTicks2" :key="'gx2'+t.v"
            :x1="t.x" :y1="mg2.top" :x2="t.x" :y2="SVG2_H-mg2.bottom"
            stroke="#1a1a1a" stroke-width="0.8" />
          <line v-for="t in yTicks2" :key="'gy2'+t.v"
            :x1="mg2.left" :y1="t.y" :x2="SVG2_W-mg2.right" :y2="t.y"
            stroke="#1a1a1a" stroke-width="0.8" />

          <!-- Tight/loose phase divider -->
          <line v-if="iter > 0" :x1="tightLine" :y1="mg2.top" :x2="tightLine" :y2="SVG2_H-mg2.bottom"
            :stroke="colors.dim" stroke-width="1.2" stroke-dasharray="5,4" />
          <text v-if="iter > 0" :x="tightLine+4" :y="mg2.top+14" :fill="colors.dim" font-size="9">tight|loose</text>

          <!-- Policy paths -->
          <path v-if="iter > 0" :d="pathA" :stroke="colors.green" stroke-width="2.2" fill="none" />
          <path v-if="iter > 0" :d="pathB" :stroke="colors.cyan" stroke-width="2.2" fill="none" stroke-dasharray="6,3" />
          <path v-if="iter > 0" :d="pathC" :stroke="colors.magenta" stroke-width="2.2" fill="none" stroke-dasharray="3,3" />

          <!-- Endpoint labels -->
          <text v-if="iter >= T_PERIODS" :x="SVG2_W-mg2.right+4" :y="yS2(policyA[T_PERIODS-1])+4"
            :fill="colors.green" font-size="10">A</text>
          <text v-if="iter >= T_PERIODS" :x="SVG2_W-mg2.right+4" :y="yS2(policyB[T_PERIODS-1])+4"
            :fill="colors.cyan" font-size="10">B</text>
          <text v-if="iter >= T_PERIODS" :x="SVG2_W-mg2.right+4" :y="yS2(policyC[T_PERIODS-1])+4"
            :fill="colors.magenta" font-size="10">C</text>

          <!-- Zero/Friedman reference -->
          <line :x1="mg2.left" :y1="yFriedman" :x2="SVG2_W-mg2.right" :y2="yFriedman"
            :stroke="colors.dim" stroke-width="0.8" stroke-dasharray="2,4" />

          <!-- Axes -->
          <line :x1="mg2.left" :y1="SVG2_H-mg2.bottom" :x2="SVG2_W-mg2.right" :y2="SVG2_H-mg2.bottom" stroke="#555" stroke-width="1.5" />
          <line :x1="mg2.left" :y1="mg2.top" :x2="mg2.left" :y2="SVG2_H-mg2.bottom" stroke="#555" stroke-width="1.5" />
          <g v-for="t in xTicks2" :key="'tx2'+t.v">
            <text :x="t.x" :y="SVG2_H-mg2.bottom+14" text-anchor="middle" fill="#888" font-size="10">{{ t.v }}</text>
          </g>
          <g v-for="t in yTicks2" :key="'ty2'+t.v">
            <text :x="mg2.left-6" :y="t.y+4" text-anchor="end" fill="#888" font-size="10">{{ t.v }}</text>
          </g>
          <text :x="(SVG2_W-mg2.right+mg2.left)/2" :y="SVG2_H-6" text-anchor="middle" fill="#aaa" font-size="12">Period</text>
          <text :x="mg2.left-44" :y="SVG2_H/2" text-anchor="middle" fill="#aaa" font-size="12"
            :transform="`rotate(-90,${mg2.left-44},${SVG2_H/2})`">Inflation rate π<sub>t</sub></text>
        </svg>
      </div>

      <div class="uma-insight">
        <span class="insight-label">Key insight:</span>
        Tighter money today does not reduce total inflation — it shifts it to the future.
        When the present value constraint binds, timing of seigniorage changes but totals do not.
        Cross-links: <em>Ch. 25</em> (fiscal threshold g*) · <em>Ch. 24</em> (credibility commitment).
      </div>

      <div class="eq-row">
        <EquationCard
          label="Gov. budget constraint (27.2.18)"
          :latex="'g_t = \\tau_t + \\frac{B_{t+1}}{R_t} - B_t + \\frac{M_{t+1} - M_t}{p_t}'"
          tag="27.2.18"
          color="yellow"
          description="Consolidated government budget: deficit financed by taxes, bond issuance, or money creation."
          purpose="States the consolidated government's period budget: purchases are paid for by taxes, net new bond issues, or printing currency."
          intuition="B(t+1)/R(t) − B(t) is the real proceeds of new borrowing net of maturing debt, and (M(t+1) − M(t))/p(t) is seigniorage. With only three funding sources, a government that fixes g and τ and caps its debt must accept whatever money creation the constraint implies — the accounting behind unpleasant monetarist arithmetic. Imposing stationarity (27.2.19)–(27.2.21) collapses it to (27.2.22)."
          notation="g_t — government purchases; \tau_t — lump-sum taxes; B_t — government debt denominated in time-t goods, maturing at the start of t; R_t — gross real interest rate from t to t+1; M_t — currency outstanding at the start of t; p_t — price level"
        />
        <EquationCard
          label="Unpleasant Arithmetic: stationary eq."
          :latex="eqStatEq"
          tag="27.2.22"
          color="magenta"
          description="Stationary flow condition: each period, seigniorage must cover the real deficit plus real debt service (Sargent-Wallace)."
          purpose="Determines the stationary gross return on currency R_m (the inverse of gross inflation) that finances a given gross-of-interest deficit."
          intuition="The left side is the operational deficit g − τ plus interest on stationary debt, B(R − 1)/R. The right side is seigniorage: the inflation-tax rate 1 − R_m times the tax base f(R_m), real balances. Because the base shrinks as inflation rises, seigniorage can be a Laffer curve with two roots, and L&amp;S select the higher R_m (lower inflation). A standard open market sale raises B, lifts the left side, and lowers R_m — permanently higher inflation, which is Sargent and Wallace's unpleasant arithmetic."
          notation="g — government purchases; \tau — lump-sum tax from t = 1 on; B — stationary real government debt; R — gross real interest rate, equal to 1/β; R_m — stationary gross real return on currency, p(t)/p(t+1); f(R_m) — demand for real balances m(t+1)/p(t); 1 - R_m — inflation-tax rate"
        />
      </div>
    </section>

    <!-- ══ Section 3: The book's shopping-time example (NEW) ═══════════════ -->
    <section class="section">
      <h2 class="section-title">The Book's Shopping-Time Economy: Money Demand, Seigniorage and Debt <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        This section solves the example of §27.2.7: u = c<sup>1−σ</sup>/(1−σ) + ℓ<sup>1−σ</sup>/(1−σ), shopping time
        H = c/m̂ with m̂ = m<sub>t+1</sub>/p<sub>t</sub>, endowment y = 1. In a stationary equilibrium R = 1/β, and
        (27.2.16) pins down money demand f(R<sub>m</sub>), solved here numerically for each R<sub>m</sub>. The stationary
        return on currency then solves (27.2.22). Because shopping time cannot exceed the time endowment, real balances never fall
        below c, so in this example seigniorage keeps rising with inflation and there is a single equilibrium (no Laffer peak),
        unlike the stylized curve above. The right chart is the unpleasant arithmetic of §27.3: with τ fixed, a higher
        stationary debt B raises the interest bill and therefore inflation; with the tax change (27.3.1) inflation does not move.
      </p>
      <div class="eq-grid">
        <EquationCard :latex="'\\Bigl(1 - \\frac{R_{m}}{R}\\Bigr)\\Bigl[\\frac{u_c}{u_\\ell} - H_c\\Bigr] + H_{m/p} = 0'"
          label="Money demand (27.2.16)" tag="27.2.16" :color="colors.cyan"
          purpose="Combines the household’s first-order conditions into one equation that determines real balances given the return on currency."
          intuition="The first factor, 1 − R_m/R = i/(1 + i), is the cost of holding a unit of real balances instead of bonds. The bracket converts that goods cost into time. The last term is the time saved by one more unit of real balances. With H = c/m̂ and u_c/u_ℓ = (ℓ/c)^σ the condition is (1 − βR_m)[(ℓ/c)^σ − 1/m̂] = c/m̂², which the chart solves for m̂ = f(R_m). For σ = 1 it has the closed form f = c[1 + √(1 + 1/(1 − βR_m))]."
          notation="R_m — gross real return on currency p_t/p_{t+1}; R — gross real return on bonds; u_c, u_\ell — marginal utilities of consumption and leisure; H_c, H_{m/p} — derivatives of shopping time" />
        <EquationCard :latex="'(1 - 1/R)(\\hat{B} - \\bar{B}) = \\hat{\\tau} - \\bar{\\tau}'"
          label="Tax change that neutralises an open market sale (27.3.1)" tag="27.3.1" :color="colors.green"
          purpose="Gives the rise in the stationary tax that leaves the stationary condition (27.2.22), and therefore inflation, unchanged after the debt rises."
          intuition="An open market sale swaps currency for bonds. Bonds pay interest; currency does not. Unless taxes rise to pay that interest, the extra cost must come from seigniorage, which in the long run means more inflation. The dashed green line in the right chart is the case where taxes follow (27.3.1)."
          notation="\bar B, \hat B — stationary debt before and after the operation; \bar\tau, \hat\tau — stationary tax before and after; R — gross real interest rate" />
      </div>
      <div class="s1-layout">
        <div class="controls-col">
          <SliderControl v-model="stG" :min="0.05" :max="0.4" :step="0.01" label="g" />
          <SliderControl v-model="stTau" :min="0" :max="0.4" :step="0.01" label="\tau" />
          <SliderControl v-model="stB" :min="0" :max="3" :step="0.05" label="B" />
          <SliderControl v-model="stSigma" :min="0.5" :max="3" :step="0.1" label="\sigma" />
          <SliderControl v-model="stBeta" :min="0.9" :max="0.99" :step="0.005" label="\beta" />
        </div>
        <div class="stat-grid stat-grid-3">
          <div class="stat-card"><span class="stat-label">deficit d = g − τ + B(R−1)/R</span><span class="stat-value" :style="{ color: colors.yellow }">{{ fmt(stD, 4) }}</span></div>
          <div class="stat-card"><span class="stat-label">R_m (return on currency)</span><span class="stat-value" :style="{ color: colors.accent }">{{ stRm === null ? 'none' : fmt(stRm, 4) }}</span></div>
          <div class="stat-card"><span class="stat-label">inflation 1/R_m − 1</span><span class="stat-value" :style="{ color: colors.magenta }">{{ stRm === null ? '—' : fmt(100 * stInfl, 2) + '%' }}</span></div>
          <div class="stat-card"><span class="stat-label">real balances f(R_m)</span><span class="stat-value" :style="{ color: colors.cyan }">{{ stRm === null ? '—' : fmt(stF, 3) }}</span></div>
          <div class="stat-card"><span class="stat-label">shopping time s = c/f</span><span class="stat-value" :style="{ color: colors.cyan }">{{ stRm === null ? '—' : fmt(stC / stF, 4) }}</span></div>
          <div class="stat-card"><span class="stat-label">max seigniorage f(0⁺)</span><span class="stat-value" :style="{ color: colors.green }">{{ fmt(stF0, 3) }}</span></div>
        </div>
      </div>
      <div class="three-charts">
        <PlotXY :series="stDemandSeries" :markers="stRm === null ? [] : [{ x: stRm, y: stF, label: 'equilibrium', color: colors.accent }]"
          :vlines="[{ value: 1, label: 'π = 0', color: colors.dim, dashed: true }]"
          :x-domain="[0.6, stRmMax]" x-label="R_m = p_t / p_{t+1}" y-label="real balances m̂" title="Money demand f(R_m) from (27.2.16)" legend="top-left" />
        <PlotXY :series="stSeigSeries" :hlines="[{ value: stD, label: 'd', color: colors.yellow }, { value: 0, color: colors.dim }]"
          :markers="stRm === null ? [] : [{ x: stRm, y: stD, label: 'R_m', color: colors.accent }]"
          :x-domain="[0.6, stRmMax]" x-label="R_m = p_t / p_{t+1}" y-label="real seigniorage" title="Stationary condition (27.2.22)" legend="top-right" />
        <PlotXY :series="stUmaSeries" :markers="stRm === null ? [] : [{ x: stB, y: 100 * stInfl, label: 'now', color: colors.magenta }]"
          :x-domain="[0, 3]" x-label="stationary debt B" y-label="inflation (%)" title="Open market sales: inflation vs B" legend="top-left" />
      </div>
    </section>

    <!-- WORKED EXAMPLES -->
    <section class="section">
      <h2 class="section-title">Worked Examples</h2>
      <WorkedExample title="Inflation in a stationary equilibrium" reference="§27.2.5–27.2.7"
        problem="Using $g$, $\tau$, $B$, $\sigma$ and $\beta$ from the sliders above (endowment $y = 1$, $H = c/\hat m$), find the deficit the inflation tax must finance, the return on currency $R_m$ that solves (27.2.22), and the resulting inflation rate and shopping time."
        :steps="stSteps"
        conclusion="Fiscal policy $(g, \tau, B)$ fixes the left side of (27.2.22), and money demand fixes the right side. Together they determine inflation; the central bank has no independent choice of a stationary inflation rate once $g$, $\tau$ and $B$ are set." />
      <WorkedExample title="Open market sale: unpleasant arithmetic" reference="§27.3.4–27.3.5"
        problem="The monetary authority sells $\Delta B$ of extra bonds for currency, permanently raising stationary debt. Compare stationary inflation when the tax $\tau$ is kept fixed with the case where it is raised according to (27.3.1)."
        :steps="omoSteps"
        conclusion="Tight money today in the form of an open market sale buys less currency now at the cost of a permanently larger interest bill. Unless the fiscal authority raises taxes, that bill is paid with seigniorage and inflation is permanently higher.">
        <SliderControl v-model="exDeltaB" :min="0.05" :max="2" :step="0.05" label="\Delta B" />
      </WorkedExample>
    </section>

    <!-- EXERCISES -->
    <section class="section">
      <h2 class="section-title">Exercises</h2>
      <ExerciseCard number="27.A" title="Fiscal prerequisite of zero inflation" difficulty="easy" reference="§27.3.3"
        prompt="With $\beta = 0.95$ (so $R = 1/\beta$) and a stationary primary surplus $\tau - g = 0.02$, what stationary debt $B$ is consistent with zero inflation ($R_m = 1$, so no seigniorage)?"
        :answer="0.02 / 0.05" answer-label="$B =$"
        :hints="['Set the right side of (27.2.22) to zero: $g - \\tau + B(R-1)/R = 0$.', '$R/(R-1) = 1/(1-\\beta)$.']"
        :solution="['With $R_m = 1$ seigniorage is zero, so $B = \\frac{R}{R-1}(\\tau - g) = \\sum_{t \\ge 1} R^{-t}(\\tau - g)$.', '$R/(R-1) = 1/(1 - 0.95) = 20$, so $B = 20 \\times 0.02 = 0.4$. Debt must equal the present value of future surpluses.']" />
      <ExerciseCard number="27.B" title="Tax increase behind a neutral open market sale" difficulty="easy" reference="eq. 27.3.1"
        prompt="The gross real interest rate is $R = 1.04$. An open market sale raises stationary debt by $\hat B - \bar B = 0.5$. By how much must the stationary tax rise to leave inflation unchanged?"
        :answer="(1 - 1 / 1.04) * 0.5" answer-label="$\hat\tau - \bar\tau =$"
        :hints="['Use $(1 - 1/R)(\\hat B - \\bar B) = \\hat\\tau - \\bar\\tau$.']"
        :solution="['$1 - 1/1.04 = 0.03846$.', '$\\hat\\tau - \\bar\\tau = 0.03846 \\times 0.5 = 0.01923$: the tax covers the interest on the new debt.']" />
      <ExerciseCard number="27.C" title="Stationary return on currency with a simple money demand" difficulty="medium" reference="eq. 27.2.22"
        prompt="Suppose money demand is $f(R_m) = 2R_m$, $B = 0$ and $g - \tau = 0.1$. Stationary equilibria solve $f(R_m)(1 - R_m) = 0.1$. Following the book, select the equilibrium with the **higher** $R_m$ (lower inflation). What is it?"
        :answer="(1 + Math.sqrt(0.8)) / 2" answer-label="$R_m =$"
        :hints="['$2R(1-R) = 0.1$ is $R^2 - R + 0.05 = 0$.']"
        :solution="['The roots are $R = \\tfrac12(1 \\pm \\sqrt{1 - 0.2}) = \\tfrac12(1 \\pm 0.8944)$.', 'The higher root is $R_m = 0.9472$, so gross inflation is $1/0.9472 = 1.0557$, about $5.6\\%$. The other root, $R_m = 0.0528$, is a high-inflation equilibrium on the other side of the Laffer curve.']" />
      <ExerciseCard number="27.D" title="Unpleasant arithmetic in numbers" difficulty="hard" reference="§27.3.4"
        prompt="Same money demand $f(R_m) = 2R_m$ and $g - \tau = 0.1$, with $R = 1.05$. An open market sale raises $B$ from $0$ to $1$ and taxes do not change. Find the new (higher) stationary $R_m$."
        :answer="(1 + Math.sqrt(1 - 2 * (0.1 + 0.05 / 1.05))) / 2" answer-label="$R_m =$"
        :hints="['The left side of (27.2.22) becomes $0.1 + 1 \\times (R-1)/R = 0.1 + 0.05/1.05$.', 'Then solve $2R_m(1 - R_m) = d$, i.e. $R_m = \\tfrac12\\bigl(1 + \\sqrt{1 - 2d}\\bigr)$.']"
        :solution="['$d = 0.1 + 0.047619 = 0.147619$.', '$R_m = \\tfrac12(1 + \\sqrt{1 - 0.295238}) = \\tfrac12(1 + 0.83950) = 0.91975$.', 'Inflation rises from $5.57\\%$ to $1/0.91975 - 1 = 8.73\\%$: selling bonds for currency today raises inflation permanently.']" />
      <ExerciseCard number="27.E" title="Money demand with log utility" difficulty="hard" reference="eq. 27.2.16"
        prompt="In the example with $\sigma = 1$ and $H = c/\hat m$, condition (27.2.16) is $(1 - \beta R_m)\bigl[(1 - c/\hat m)/c - 1/\hat m\bigr] = c/\hat m^2$. Show that $\hat m = c\bigl[1 + \sqrt{1 + 1/k}\bigr]$ with $k = 1 - \beta R_m$, and evaluate it for $c = 0.8$, $\beta = 0.96$, $R_m = 0.98$."
        :answer="0.8 * (1 + Math.sqrt(1 + 1 / (1 - 0.96 * 0.98)))" answer-label="$\hat m =$"
        :hints="['Simplify the bracket to $1/c - 2/\\hat m$ and multiply both sides by $c\\hat m^2$.', 'You get the quadratic $k(\\hat m^2 - 2c\\hat m) = c^2$; take the root above $c$.']"
        :solution="['The bracket is $1/c - 2/\\hat m$. Multiplying by $c\\hat m^2$ gives $k(\\hat m^2 - 2c\\hat m) = c^2$, i.e. $(\\hat m - c)^2 = c^2(1 + 1/k)$, so $\\hat m = c[1 + \\sqrt{1 + 1/k}]$.', '$k = 1 - 0.9408 = 0.0592$, $1/k = 16.892$, $\\sqrt{17.892} = 4.2299$, so $\\hat m = 0.8 \\times 5.2299 = 4.184$.', 'As $R_m \\to 0$, $k \\to 1$ and $\\hat m \\to c(1 + \\sqrt2) = 1.931$: real balances stay bounded away from zero, which is why seigniorage has no interior peak in this example.']" />
      <ExerciseCard number="27.F" title="Fiscal determination of the initial price level" difficulty="medium" reference="eq. 27.2.23"
        prompt="Hold $R_m$, $B$ and $M_0$ fixed and raise the time-0 tax $\tau_0$. According to $M_0/p_0 = f(R_m) - (g + B_0 - \tau_0) + B/R$, what happens to $p_0$?"
        :choices="['It rises, because higher taxes reduce money demand.', 'It falls, because the right side rises and $M_0$ is fixed.', 'It does not change: only money growth affects prices.', 'It is not determined by this equation.']"
        :correct-choice="1"
        :hints="['Which side of the equation does $\\tau_0$ enter, and with which sign?']"
        :solution="['A higher $\\tau_0$ shrinks the time-0 gross deficit $g + B_0 - \\tau_0$, so the right side, the real value of the initial money stock, rises.', 'With $M_0$ given in dollars, $M_0/p_0$ can rise only if $p_0$ falls. Fiscal policy at date 0 pins down the initial price level.']" />
    </section>

  <EquationDrawer :chapter="27" />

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

.subsection-title {
  font-size: 15px;
  font-weight: 600;
  color: var(--muted);
  margin: 8px 0 0;
}

.section-desc {
  font-size: 13px;
  color: var(--muted);
  line-height: 1.6;
  margin: 0;
}

/* ── Section 1 layout ── */
.s1-layout, .s2-layout {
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

.equil-panel {
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: 6px;
  padding: 10px 12px;
  display: flex;
  flex-direction: column;
  gap: 6px;
  font-size: 13px;
  color: var(--text);
}

.equil-panel.fail {
  border-color: #ab47bc44;
  color: var(--muted);
}

.equil-item {
  display: flex;
  align-items: center;
  gap: 8px;
}

.eq-dot {
  width: 10px;
  height: 10px;
  border-radius: 50%;
  display: inline-block;
  flex-shrink: 0;
}

/* ── Ten Doctrines grid ── */
.doctrines-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 12px;
}

.doctrine-card {
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: 8px;
  padding: 12px 14px;
  display: flex;
  flex-direction: column;
  gap: 6px;
}

.doctrine-header {
  display: flex;
  align-items: center;
  gap: 8px;
  flex-wrap: wrap;
}

.doctrine-num {
  font-size: 11px;
  color: var(--dim);
  font-family: monospace;
  background: var(--panel);
  border-radius: 3px;
  padding: 1px 5px;
  flex-shrink: 0;
}

.doctrine-title {
  font-size: 13px;
  font-weight: 600;
  color: var(--text);
  flex: 1;
}

.doctrine-verdict {
  font-size: 11px;
  font-weight: 600;
  border: 1px solid;
  border-radius: 4px;
  padding: 1px 7px;
  flex-shrink: 0;
}

.doctrine-summary {
  font-size: 12.5px;
  color: var(--muted);
  line-height: 1.55;
  margin: 0;
}

.doctrine-ref {
  font-size: 10.5px;
  color: var(--dim);
  font-style: italic;
}

/* ── UMA section ── */
.policy-legend {
  display: flex;
  flex-direction: column;
  gap: 8px;
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: 6px;
  padding: 10px 12px;
}

.legend-item {
  display: flex;
  align-items: center;
  gap: 10px;
  font-size: 12.5px;
  color: var(--muted);
}

.legend-line {
  width: 24px;
  height: 3px;
  border-radius: 2px;
  display: inline-block;
  flex-shrink: 0;
}

.uma-insight {
  background: var(--card);
  border: 1px solid var(--border);
  border-left: 3px solid var(--accent);
  border-radius: 6px;
  padding: 12px 16px;
  font-size: 13px;
  color: var(--muted);
  line-height: 1.6;
}

.insight-label {
  color: var(--accent);
  font-weight: 600;
  margin-right: 6px;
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
.stat-grid-3 { grid-template-columns: repeat(3, 1fr); align-self: flex-start; flex: 1 1 auto; }
.stat-grid-3 .stat-label { text-transform: none; }
.three-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(320px, 1fr)); gap: 20px; }
</style>