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
            notation="S(\pi) — real seigniorage revenue; \pi — net inflation rate; \frac{\pi}{1+\pi} — inflation-tax rate on real balances; \alpha_m — semi-elasticity of money demand with respect to inflation; \pi^* — revenue-maximizing inflation rate, where S'(\pi^*) = 0"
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
          notation="R_m — gross real return on currency, p_t/p_{t+1}; R — gross real return on bonds, equal to 1/\beta; \beta — discount factor; i — net nominal interest rate, with 1 + i = R/R_m; p_t — price level; \pi^{\text{opt}} — optimal net inflation rate; r — net real interest rate, R − 1"
        />
        <EquationCard label="Resource constraint (27.2.1)" :latex="eqResourceCon" tag="27.2.1" description="Goods market clearing in the shopping-time endowment economy."
          purpose="Goods market clearing in the shopping-time economy: endowment equals consumption plus time spent shopping."
          intuition="Shopping time is the 'real cost' of using money. Higher inflation reduces real balances, forcing households to spend more time shopping and less time producing or enjoying leisure. This is the welfare cost of inflation in the shopping-time model."
          notation="y — endowment; c — consumption; l_s — shopping time; 1 — total time endowment (normalized)"
        />
        <EquationCard label="Shopping-time technology (27.2.3–5)" :latex="eqShoppingTime" tag="27.2.3–5" color="cyan" description="Time budget and the Clower shopping-time constraint: real balances reduce shopping time."
          purpose="Defines how real money balances reduce the time needed for transactions — the micro-foundation for money demand."
          intuition="More real balances (m) reduce shopping time: ∂l_s/∂m < 0. The elasticity of this reduction is αm, the money demand elasticity. Higher αm means more elastic money demand — inflation reduces real balances more, cutting seigniorage revenue faster."
          notation="l_s — shopping time; m = M/P — real money balances; αm — money demand elasticity; v — velocity of money"
        />
        <EquationCard label="Euler + money demand (27.2.14,17)" :latex="eqEuler" tag="27.2.14,17" color="yellow" description="Bond Euler equation and real money demand derived from household optimisation."
          purpose="The household's optimal conditions: the bond Euler equation and the money demand equation derived from shopping-time optimization."
          intuition="Money demand falls with the nominal interest rate i: m = c/(i·αm) approximately. Higher inflation raises i (Fisher effect), reducing m — fewer real balances mean more shopping time, which is the inflation tax. The Euler equation ensures intertemporal smoothing is optimal."
          notation="i — nominal interest rate; π — inflation; r — real interest rate; m — real money balances; c — consumption; αm — money demand elasticity"
        />
        <EquationCard label="Stationary equilibrium seigniorage (27.2.22)" :latex="eqStatEq" tag="27.2.22" color="green" description="Government budget balance in stationary equilibrium: deficit financed by inflation tax."
          purpose="The government's budget balance condition in steady state: the inflation tax must cover the deficit."
          intuition="This pins down the equilibrium inflation rate given a deficit. The Laffer curve shape means there are two solutions (low and high inflation equilibria). The low-inflation equilibrium is stable; the high-inflation equilibrium is unstable — small perturbations cause explosive or deflationary dynamics."
          notation="g — government purchases; \tau — lump-sum tax from t = 1 on; B — stationary real government debt; R — gross real interest rate, equal to 1/\beta; R_m — stationary gross real return on currency, p_t/p_{t+1}; f(R_m) — real money demand; 1 - R_m — inflation-tax rate"
        />
        <EquationCard label="Initial price level (27.2.23)" :latex="eqFTPL" tag="27.2.23" color="magenta" description="Time-0 government budget constraint, which pins down the initial price level p₀ once (27.2.22) has fixed the return on currency R_m."
          purpose="Closes the shopping-time model: (27.2.22) determines R_m, then (27.2.23) determines p₀ — L&amp;S §27.2.7 calls the pair recursive."
          intuition="At t = 0 the government must pay for purchases g and maturing real debt B₀ net of taxes τ₀, raising funds by selling new bonds B/R and new currency M₁/p₀ = f(R_m). The left side is the real value of the inherited nominal money stock M₀; because M₀ is given in dollars, the only way the budget can balance is through p₀. A larger time-0 gross deficit g + B₀ − τ₀, or less new borrowing B/R, lowers M₀/p₀ and so raises the initial price level. This is the book’s fiscal theory of inflation (§27.2.7): the government commits to (g, τ₀, τ, B) and the market determines R_m and p₀; if the right side is not positive, no monetary equilibrium exists."
          notation="M_0 — initial nominal money stock (inherited); p_0 — initial price level; f(R_m) — real money demand M_1/p_0 at return R_m; R_m — stationary gross real return on currency from (27.2.22); g — government purchases; B_0 — initial real government debt; \tau_0 — lump-sum tax at t = 0; B — stationary real debt from t = 1 on; R — gross real interest rate, equal to 1/\beta"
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
            notation="d — constant primary (net-of-interest) deficit; S_t — real seigniorage revenue; B_t — real government debt at the start of t, before interest; R — gross real interest rate, 1 + r; M_t — nominal money stock; p_t — price level; \mu_t — money growth rate, M_{t+1} = (1+\mu_t)M_t; M_{t+1}/p_t — real balances, normalized to 1 in the simulation"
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
</style>