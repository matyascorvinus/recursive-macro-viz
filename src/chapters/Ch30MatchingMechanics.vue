<script setup lang="ts">
// Chapter 30: Matching Model Mechanics — Shimer Puzzle, Hagedorn-Manovskii
import { ref, computed } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import { colors } from '@/theme/anthropic'
import { useSeededRNG } from '@/composables/useSeededRNG'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'

// ── Shared DMP parameters ─────────────────────────────────────────────────────
const mu   = ref(0.60)
const eta  = ref(0.50)
const s    = ref(0.03)
const r    = ref(0.04)
const k    = ref(0.20)
const beta = ref(0.50)
const yBar = ref(1.00)   // mean productivity

function fTheta(theta: number, muV: number, etaV: number): number {
  return muV * Math.pow(Math.max(theta, 1e-9), 1 - etaV)
}
function qTheta(theta: number, muV: number, etaV: number): number {
  return muV * Math.pow(Math.max(theta, 1e-9), -etaV)
}
function nashWage(theta: number, yV: number, kV: number, bV: number, betaV: number): number {
  return betaV * (yV + kV * theta) + (1 - betaV) * bV
}
// Free entry (29.3.6): (y − w)q(θ) = (r + s)k; with the Nash wage this is (30.2.2):
//   (1 − φ)(y − z)/c = (r + s)/q(θ) + φθ
function freeEntryResidual(theta: number, yV: number, kV: number, bV: number,
  betaV: number, muV: number, etaV: number, rV: number, sV: number): number {
  const w = nashWage(theta, yV, kV, bV, betaV)
  return (yV - w) * qTheta(theta, muV, etaV) - (rV + sV) * kV
}
function solveTheta(yV: number, kV: number, bV: number, betaV: number,
  muV: number, etaV: number, rV: number, sV: number): number {
  const f = (t: number) => freeEntryResidual(t, yV, kV, bV, betaV, muV, etaV, rV, sV)
  let lo = 1e-6, hi = 100
  if (f(lo) <= 0) return lo
  if (f(hi) <= 0) {
    // binary search
    for (let i = 0; i < 80; i++) {
      const mid = (lo + hi) / 2
      if (f(mid) <= 0) hi = mid; else lo = mid
    }
    return (lo + hi) / 2
  }
  return hi  // no solution: very loose market
}

// ── Section 1: Shimer Puzzle ──────────────────────────────────────────────────
// Simulate AR(1) productivity shocks; compute u_t for each y_t
// Compare std(log u)/std(log y) in model vs data (~20)

const rhoY  = ref(0.95)   // AR(1) persistence
const sigY  = ref(0.01)   // AR(1) volatility
const bShim = ref(0.40)   // flow value of unemployment (standard calibration)
const T_SIM = 200          // quarters

const { normal } = useSeededRNG(42)

// Simulate productivity series and equilibrium unemployment
const shimSim = computed(() => {
  const muV = mu.value, etaV = eta.value, sV = s.value, rV = r.value
  const kV = k.value, betaV = beta.value, bV = bShim.value
  const rho = rhoY.value, sig = sigY.value

  const yArr: number[] = new Array(T_SIM)
  const uArr: number[] = new Array(T_SIM)
  const shocks = normal(T_SIM)

  yArr[0] = yBar.value
  for (let t = 1; t < T_SIM; t++) {
    yArr[t] = yBar.value + rho * (yArr[t-1] - yBar.value) + sig * shocks[t]
  }
  for (let t = 0; t < T_SIM; t++) {
    const th = solveTheta(yArr[t], kV, bV, betaV, muV, etaV, rV, sV)
    const fR  = fTheta(th, muV, etaV)
    uArr[t]   = sV / (sV + fR)
  }

  // Log volatilities
  const logY = yArr.map(v => Math.log(v))
  const logU = uArr.map(v => Math.log(Math.max(v, 1e-9)))
  const meanLogY = logY.reduce((a,b) => a+b, 0) / T_SIM
  const meanLogU = logU.reduce((a,b) => a+b, 0) / T_SIM
  const stdLogY = Math.sqrt(logY.reduce((a,v) => a + (v-meanLogY)**2, 0) / T_SIM)
  const stdLogU = Math.sqrt(logU.reduce((a,v) => a + (v-meanLogU)**2, 0) / T_SIM)
  const amplification = stdLogY > 0 ? stdLogU / stdLogY : 0

  return { yArr, uArr, logY, logU, stdLogY, stdLogU, amplification }
})

// Shimer (2005, Table 1), US 1951–2003, quarterly HP-filtered: std(log u) = 0.190,
// std(log v/u) = 0.382, std(log p) = 0.020. So the unemployment ratio is ≈ 9.5 and the
// market-tightness ratio ≈ 19 (the latter is the target for dlogθ/dlogy in Section 2).
const DATA_AMP = 9.5        // std(log u)/std(log y)
const THETA_DATA_AMP = 19   // std(log θ)/std(log y)

// Scatter chart: (y_t, u_t)
const SVG1_W = 420, SVG1_H = 300
const mg1 = { top: 20, right: 20, bottom: 44, left: 56 }

const yMin1 = computed(() => Math.min(...shimSim.value.yArr) * 0.998)
const yMax1 = computed(() => Math.max(...shimSim.value.yArr) * 1.002)
const uMin1 = computed(() => Math.min(...shimSim.value.uArr) * 0.98)
const uMax1 = computed(() => Math.max(...shimSim.value.uArr) * 1.02)

const xS1 = computed(() => d3.scaleLinear([yMin1.value, yMax1.value], [mg1.left, SVG1_W - mg1.right]))
const yS1 = computed(() => d3.scaleLinear([uMin1.value, uMax1.value], [SVG1_H - mg1.bottom, mg1.top]))

// Time series chart
const SVG1b_W = 420, SVG1b_H = 200
const mg1b = { top: 16, right: 20, bottom: 36, left: 56 }
const xSt  = computed(() => d3.scaleLinear([0, T_SIM - 1], [mg1b.left, SVG1b_W - mg1b.right]))
const yStu = computed(() => d3.scaleLinear([uMin1.value, uMax1.value], [SVG1b_H - mg1b.bottom, mg1b.top]))

const uTsPath = computed(() =>
  shimSim.value.uArr.map((u, t) =>
    `${t === 0 ? 'M' : 'L'}${xSt.value(t).toFixed(1)},${yStu.value(u).toFixed(1)}`).join(' '))

// Regression line for scatter
const scatterLine = computed(() => {
  const { yArr, uArr } = shimSim.value
  const n = yArr.length
  const mx = yArr.reduce((a,b)=>a+b,0)/n, my = uArr.reduce((a,b)=>a+b,0)/n
  const num = yArr.reduce((a,v,i) => a + (v-mx)*(uArr[i]-my), 0)
  const den = yArr.reduce((a,v) => a + (v-mx)**2, 0)
  const slope = den > 0 ? num/den : 0
  return { slope, intercept: my - slope*mx }
})

// ── Section 2: Hagedorn-Manovskii Fix ────────────────────────────────────────
// L&S (30.2.4): η_{θ,y} = Υ^Nash · y/(y − z),  Υ^Nash = [(r+s) + φθq] / [α(r+s) + φθq] ∈ [1, 1/α]
// Chart: exact elasticity vs b/y, with y normalised to 1 and b held FIXED IN LEVELS
// (only y moves), as in the fundamental-surplus comparative static.

const byRatio  = ref(0.72)   // b/y ratio (slider)
const sHM      = ref(0.03)
const rHM      = ref(0.04)

// Book closed form (30.2.4) at y = 1, b = by (α = η here since q(θ) = μθ^{−η})
function bookElasticity(by: number, etaV: number, kV: number, betaV: number, muV: number,
  rV: number, sV: number): number {
  const th = solveTheta(1, kV, by, betaV, muV, etaV, rV, sV)
  const fR = fTheta(th, muV, etaV)
  const ups = ((rV + sV) + betaV * fR) / (etaV * (rV + sV) + betaV * fR)
  return ups / (1 - by)
}

// Exact numerical amplification via dθ/dy finite difference
// b is held fixed in levels at b = by·ȳ (ȳ = 1); only y is perturbed. (Holding b/y fixed
// would move b with y and leave only the bounded factor Υ ≈ 1.)
function exactAmp(by: number, etaV: number, kV: number, betaV: number, muV: number,
  rV: number, sV: number): number {
  const dy = 0.001
  const bLevel = by
  const y1 = 1.0 - dy/2, y2 = 1.0 + dy/2
  const th1 = solveTheta(y1, kV, bLevel, betaV, muV, etaV, rV, sV)
  const th2 = solveTheta(y2, kV, bLevel, betaV, muV, etaV, rV, sV)
  if (th1 <= 0 || th2 <= 0) return 0
  return (Math.log(th2) - Math.log(th1)) / (Math.log(y2) - Math.log(y1))
}

const ampCurveData = computed(() => {
  const etaV = eta.value, kV = k.value, betaV = beta.value, muV = mu.value, rV = rHM.value, sV = s.value
  return d3.range(BY_MIN, 0.995, 0.005).map(by => ({
    by,
    amp: exactAmp(by, etaV, kV, betaV, muV, rV, sV),
    book: bookElasticity(by, etaV, kV, betaV, muV, rV, sV)
  }))
})

const ampAtCurrent = computed(() =>
  exactAmp(byRatio.value, eta.value, k.value, beta.value, mu.value, rHM.value, s.value))
const upsAtCurrent = computed(() =>
  bookElasticity(byRatio.value, eta.value, k.value, beta.value, mu.value, rHM.value, s.value) * (1 - byRatio.value))

const SVG2_W = 460, SVG2_H = 300
const mg2 = { top: 24, right: 24, bottom: 48, left: 60 }

const BY_MIN = 0.30
const ampMax = computed(() => Math.min(60, Math.max(...ampCurveData.value.filter(p => isFinite(p.amp)).map(p => p.amp)) * 1.1))
const xS2 = computed(() => d3.scaleLinear([BY_MIN, 0.99], [mg2.left, SVG2_W - mg2.right]))
const yS2 = computed(() => d3.scaleLinear([0, ampMax.value], [SVG2_H - mg2.bottom, mg2.top]))

const ampPath = computed(() => {
  const pts = ampCurveData.value.filter(p => isFinite(p.amp) && p.amp <= ampMax.value)
  return pts.map((p, i) =>
    `${i === 0 ? 'M' : 'L'}${xS2.value(p.by).toFixed(1)},${yS2.value(p.amp).toFixed(1)}`).join(' ')
})

const xTicks2 = computed(() =>
  d3.ticks(BY_MIN, 0.99, 7).map(v => ({ v: v.toFixed(2), x: xS2.value(v), y: SVG2_H - mg2.bottom })))
const yTicks2 = computed(() =>
  d3.ticks(0, ampMax.value, 5).map(v => ({ v: v.toFixed(0), x: mg2.left, y: yS2.value(v) })))

// Reference points
const ampStandard = computed(() => exactAmp(0.40, eta.value, k.value, beta.value, mu.value, rHM.value, s.value))
const ampHM       = computed(() => exactAmp(0.95, eta.value, k.value, beta.value, mu.value, rHM.value, s.value))

// Equations
const eqAR1    = 'y_t = \\bar{y} + \\rho(y_{t-1} - \\bar{y}) + \\sigma_y \\varepsilon_t'
const eqUstar  = 'u_t = \\dfrac{s}{s + f(\\theta^*(y_t))}'
const eqFS     = '\\text{FS fraction} = \\frac{y - z}{y}, \\qquad \\eta_{\\theta,y} = \\Upsilon^{\\text{Nash}}\\,\\frac{y}{y-z}, \\quad 1 \\le \\Upsilon^{\\text{Nash}} \\le \\frac{1}{\\alpha}'
const eqNMamp  = '\\eta_{\\theta,y} = \\frac{(r+s) + \\phi\\,\\theta q(\\theta)}{\\alpha(r+s) + \\phi\\,\\theta q(\\theta)}\\;\\frac{y}{y-z} \\equiv \\Upsilon^{\\text{Nash}}\\,\\frac{y}{y-z}'
// Additional catalog equations — Ch30
// Market tightness elasticity: Nash bargaining (30.2.3)
const eqElasThetaY = '\\frac{d\\theta}{dy} = \\frac{\\frac{1-\\phi}{c}}{\\frac{-q\'(\\theta)(r+s)}{q(\\theta)^2} + \\phi} = \\Upsilon^{\\text{Nash}}\\,\\frac{\\theta}{y-z}'
// Hosios condition for efficiency: φ = α (matching elasticity)
const eqHosios = '\\phi = \\alpha \\implies \\text{decentralised equilibrium is efficient (Hosios 1990)}'
// Firm surplus with fixed matching cost (30.2.12)
const eqFirmSurplus = 'c = [\\beta q(\\theta)]\\,S_f \\implies S_f = \\dfrac{c}{\\beta q(\\theta)}'
// Market tightness JC condition with fixed matching cost (30.2.13)
const eqJCFixed = '\\frac{1-\\phi}{c}[y - z - \\beta(r+s)H] = \\frac{r+s}{q(\\theta)} + \\phi\\theta'
// Sticky wage equilibrium (30.2.15)
const eqStickyW = '\\hat{w} = y - \\dfrac{r+s}{q(\\theta)}\\,c'
// Sticky wage amplification elasticity (30.2.16)
const eqStickyAmp = '\\eta_{\\theta,y} = \\dfrac{1}{\\alpha} \\cdot \\dfrac{y}{y - \\hat{w}} = \\gamma^{\\text{sticky}} \\dfrac{y}{y - \\hat{w}}'
// Nash bargaining surplus share (30.4.8)
const eqNashShare = 'E_i(\\varepsilon) - U_i = \\phi S_i(\\varepsilon) = \\dfrac{\\phi}{1-\\phi}J_i(\\varepsilon)'
</script>

<template>
  <div class="ch30-wrap">

    <!-- ══ Header ══════════════════════════════════════════════════════════ -->
    <header class="ch-header">
      <div class="ch-num mono">Chapter 30</div>
      <h1 class="ch-title">Matching Model Mechanics</h1>
      <p class="ch-subtitle">Shimer puzzle · Fundamental surplus · Hagedorn-Manovskii amplification</p>
    </header>

    <ChapterIntro
      overview="Chapter 30 digs deeper into the mechanics of matching models — heterogeneous workers and firms, directed search (workers choose where to apply), and multi-worker firms. It also covers the Shimer (2005) puzzle: the standard DMP model generates too little unemployment volatility relative to productivity shocks, motivating extensions with wage rigidity or on-the-job search."
      :keyIdeas="[
        'The Shimer puzzle: standard DMP generates unemployment volatility only 1/10 of observed fluctuations in response to productivity shocks. The model needs implausibly large shocks to match business cycle unemployment swings.',
        'Hagedorn-Manovskii fix: if the value of non-employment b is close to productivity p, match surplus is small and unemployment becomes very sensitive to productivity shocks. But this requires b ≈ 0.95p — implying very high welfare from unemployment.',
        'Directed search (Moen 1997): workers choose which submarkets to enter based on posted wages and vacancy ratios. In equilibrium, wages adjust so that all submarkets offer equal expected utility — the directed search version of the Hosios condition is automatically satisfied.',
        'On-the-job search: employed workers continue searching and can move to better-paying firms. This generates wage dispersion among identical workers (the Burdett-Mortensen model) and an endogenous wage-tenure profile as workers climb the job ladder.',
      ]"
    />

    <!-- ══ Section 1: Shimer Puzzle ════════════════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">The Shimer Puzzle: Too Little Unemployment Volatility</h2>
      <p class="section-desc">
        Shimer (2005) showed that the standard DMP model with Nash bargaining generates
        unemployment fluctuations only ~1/10th as large as in the data. With standard
        calibration (b/y ≈ 0.40), profits per match are large, so small productivity
        shocks barely move market tightness θ*. The
        <span :style="{color: colors.accent}">scatter plot</span> shows near-vertical
        fit — almost no co-movement between y and u in the model.
        Data target: std(log u)/std(log y) ≈ {{ DATA_AMP }} (Shimer 2005, Table 1: 0.19/0.02, quarterly HP-filtered;
        the corresponding ratio for θ = v/u is ≈ {{ THETA_DATA_AMP }}).
      </p>

      <div class="eq-grid">
        <EquationCard
          label="AR(1) productivity"
          :latex="eqAR1"
          description="Labor productivity mean-reverts to ȳ with persistence ρ and Gaussian shocks of size σ_y."
          purpose="Generates the exogenous productivity series that drives the Shimer-puzzle simulation."
          intuition="High ρ makes shocks long-lived, so each period's y is close to a permanent level shift — the setting in which a steady-state comparative static dθ*/dy is a good guide to dynamics. σ_y scales the volatility of log y, the denominator of the amplification ratio std(log u)/std(log y). Changing σ_y moves both series proportionally and leaves the ratio almost unchanged: amplification is a property of the matching block, not of the shock process."
          notation="y_t — labor productivity in period t; \bar{y} — mean productivity; \rho — persistence; \sigma_y — shock standard deviation; \varepsilon_t — i.i.d. standard normal shock"
        />
        <EquationCard
          label="Equilibrium unemployment"
          :latex="eqUstar"
          description="Each period unemployment is set at the steady-state level implied by the tightness that free entry delivers for current productivity."
          purpose="Maps simulated productivity into unemployment through equilibrium tightness, so the chart can compare model and data volatility."
          intuition="For each y_t the code solves the free-entry and Nash-wage conditions for θ*(y_t) and plugs the job-finding rate f(θ*) into the flow-balance formula. With Nash bargaining and a modest b/y the wage absorbs most of a productivity gain, so θ* barely moves and u_t is nearly flat — the scatter is almost vertical. Raising b toward y shrinks the fundamental surplus and makes θ*, hence u_t, far more responsive."
          notation="u_t — unemployment rate; s — separation rate; f(\theta) — job-finding rate; \theta^*(y_t) — equilibrium market tightness given productivity y_t"
        />
        <EquationCard label="Hosios efficiency condition" :latex="eqHosios" tag="Hosios" color="green" description="Worker bargaining power φ must equal the matching elasticity α for the decentralised equilibrium to be efficient."
          purpose="States the condition under which the decentralized search equilibrium achieves the social optimum."
          intuition="The matching process creates externalities: more vacancies help workers (thick market) but hurt existing firms (congestion). When φ = α, these externalities exactly cancel — the worker's bargaining share internalizes the matching externalities. When φ ≠ α, there are too many or too few vacancies."
          notation="φ — worker bargaining share; α — elasticity of matching function M(u,v) with respect to v; u — unemployment; v — vacancies"
        />
        <EquationCard
          label="Nash share / worker surplus (30.4.8)"
          :latex="eqNashShare"
          tag="30.4.8"
          color="cyan"
          description="Age-dependent Nash bargaining: worker surplus equals φ/(1−φ) times firm's match value."
          purpose="Splits the match surplus between a worker of age i and the firm in the overlapping-generations matching model of §30.4."
          intuition="The total surplus S_i(ε) = J_i(ε) + E_i(ε) − U_i of a job with productivity ε is shared in fixed proportions, so the worker's and firm's gains are proportional: E − U = φS and J = (1 − φ)S. Because older workers have fewer future periods to enjoy a match, their surplus is smaller, which raises their reservation productivity R_i and lowers their wage. The proportional split also means that firms' incentive to post vacancies depends on the age mix of the unemployed through J_i."
          notation="E_i(\varepsilon) — value of employment for a worker of age i in a job of productivity ε; U_i — value of unemployment at age i; \phi — worker bargaining weight; S_i(\varepsilon) — total match surplus; J_i(\varepsilon) — firm's value of the filled job"
        />
        <EquationCard label="Market tightness elasticity (30.2.3)" :latex="eqElasThetaY" tag="30.2.3" color="yellow" description="Implicit differentiation of (30.2.2): dθ/dy = Υ^Nash·θ/(y − z), so the elasticity is Υ^Nash·y/(y − z)."
          purpose="Differentiates the Nash-bargaining equilibrium condition (30.2.2), (1 − φ)(y − z)/c = (r + s)/q(θ) + φθ, to get the response of market tightness to productivity — the first step to the Shimer puzzle."
          intuition="A rise in y raises the left side of (30.2.2) by (1 − φ)/c; tightness must rise until longer vacancy durations, −q′(θ)(r + s)/q², and higher wages, φ, absorb it. Using α = −q′θ/q rewrites the result as Υ^Nash·θ/(y − z): a bounded factor times θ divided by the fundamental surplus. With z well below y the implied elasticity (dθ/dy)·y/θ is only about 1–2, far below the ≈ 19 in the data — Shimer's critique. A high z (Hagedorn-Manovskii) is needed to amplify."
          notation="θ — market tightness; y — productivity; φ — worker bargaining weight; c — vacancy cost per period; q(θ), q'(θ) — vacancy-filling probability and its derivative; r — interest rate; s — separation rate; \Upsilon^{\text{Nash}} — bounded factor in [1, 1/α]; z — value of leisure"
        />
      </div>

      <div class="s1-layout">
        <div class="controls-col">
          <SliderControl label="\rho \text{ (AR(1) persist.)}" :min="0.5" :max="0.99" :step="0.01" v-model="rhoY" :decimals="2" />
          <SliderControl label="\sigma_y \text{ (shock vol.)}" :min="0.001" :max="0.05" :step="0.001" v-model="sigY" :decimals="3" />
          <SliderControl label="b \text{ (UI benefit)}" :min="0.1" :max="0.9" :step="0.02" v-model="bShim" :decimals="2" />
          <SliderControl label="\eta \text{ (match elast.)}" :min="0.1" :max="0.9" :step="0.02" v-model="eta" :decimals="2" />
          <SliderControl label="s \text{ (separation)}" :min="0.01" :max="0.10" :step="0.005" v-model="s" :decimals="3" />

          <div class="amp-card">
            <div class="amp-row">
              <span class="amp-label">Model amplification</span>
              <span class="amp-val" :style="{color: colors.accent}">
                {{ shimSim.amplification.toFixed(2) }}
              </span>
            </div>
            <div class="amp-row">
              <span class="amp-label">Data target (Shimer)</span>
              <span class="amp-val" :style="{color: colors.cyan}">~{{ DATA_AMP }}</span>
            </div>
            <div class="amp-row">
              <span class="amp-label">std(log y)</span>
              <span class="amp-val" :style="{color: colors.muted}">{{ shimSim.stdLogY.toFixed(4) }}</span>
            </div>
            <div class="amp-row">
              <span class="amp-label">std(log u)</span>
              <span class="amp-val" :style="{color: colors.muted}">{{ shimSim.stdLogU.toFixed(4) }}</span>
            </div>
            <div class="amp-gap">
              <div class="amp-bar-bg">
                <div class="amp-bar-fill"
                  :style="{width: Math.min(100, shimSim.amplification/DATA_AMP*100) + '%',
                    background: shimSim.amplification < DATA_AMP*0.5 ? colors.magenta : colors.green}" />
              </div>
              <span class="amp-pct">{{ Math.min(100, (shimSim.amplification/DATA_AMP*100)).toFixed(0) }}% of data</span>
            </div>
          </div>
        </div>

        <div class="chart-col">
          <!-- Scatter (y_t, u_t) -->
          <svg viewBox="0 0 420 300" style="width:100%; height:auto">
            <text :x="(mg1.left+SVG1_W-mg1.right)/2" :y="mg1.top-4"
              text-anchor="middle" :fill="colors.muted" font-size="11">Scatter: (y_t, u_t)</text>

            <!-- Scatter dots -->
            <circle v-for="(y_, t) in shimSim.yArr" :key="'sc'+t"
              :cx="xS1(y_)" :cy="yS1(shimSim.uArr[t])" r="2"
              :fill="colors.accent" opacity="0.5" />

            <!-- Regression line -->
            <line
              :x1="xS1(yMin1)" :y1="yS1(scatterLine.slope*yMin1 + scatterLine.intercept)"
              :x2="xS1(yMax1)" :y2="yS1(scatterLine.slope*yMax1 + scatterLine.intercept)"
              :stroke="colors.yellow" stroke-width="1.8" />

            <!-- Axes -->
            <line :x1="mg1.left" :y1="SVG1_H-mg1.bottom" :x2="SVG1_W-mg1.right" :y2="SVG1_H-mg1.bottom"
              stroke="#555" stroke-width="1" />
            <line :x1="mg1.left" :y1="mg1.top" :x2="mg1.left" :y2="SVG1_H-mg1.bottom"
              stroke="#555" stroke-width="1" />

            <text :x="(mg1.left+SVG1_W-mg1.right)/2" :y="SVG1_H-4"
              text-anchor="middle" :fill="colors.muted" font-size="10">y (productivity)</text>
            <text :x="12" :y="(mg1.top+SVG1_H-mg1.bottom)/2"
              text-anchor="middle" :fill="colors.muted" font-size="10"
              transform="rotate(-90,12,150)">u (unemployment)</text>
          </svg>

          <!-- Time series of u_t -->
          <svg viewBox="0 0 420 200" style="width:100%; height:auto">
            <text :x="mg1b.left" :y="mg1b.top-2" :fill="colors.muted" font-size="10">u_t over 200 quarters</text>
            <path :d="uTsPath" fill="none" :stroke="colors.cyan" stroke-width="1.5" />
            <line :x1="mg1b.left" :y1="SVG1b_H-mg1b.bottom" :x2="SVG1b_W-mg1b.right" :y2="SVG1b_H-mg1b.bottom"
              stroke="#555" stroke-width="1" />
            <line :x1="mg1b.left" :y1="mg1b.top" :x2="mg1b.left" :y2="SVG1b_H-mg1b.bottom"
              stroke="#555" stroke-width="1" />
          </svg>
        </div>
      </div>
    </section>

    <!-- ══ Section 2: Hagedorn-Manovskii Fix ═══════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Fundamental Surplus and Hagedorn-Manovskii (2008)</h2>
      <p class="section-desc">
        Hagedorn and Manovskii (2008) calibrate b ≈ y (UI benefit nearly as large as output),
        making the <em>fundamental surplus</em> FS = y − b ≈ 0.
        A 1% change in y → large % change in profits per match → amplified response in θ*.
        L&amp;S (30.2.4) give dlog(θ)/dlog(y) = Υ<sup>Nash</sup>·y/(y−b), where the bounded factor
        Υ<sup>Nash</sup> ∈ [1, 1/α] stays close to 1, so the inverse fundamental-surplus fraction does the work.
        The curve below holds b fixed in levels and moves only y. At the default parameters the standard
        calibration (b/y = 0.40) gives ≈ 1.8×, while the HM calibration (b/y = 0.95) gives ≈ 25×, enough to match
        the ≈ {{ THETA_DATA_AMP }}× volatility of θ relative to productivity in Shimer's data.
      </p>

      <div class="eq-grid">
        <EquationCard label="Fundamental surplus" :latex="eqFS" tag="FS"
          purpose="Defines the fundamental surplus fraction (y − z)/y — the share of output the invisible hand can allocate to vacancy creation — and states that its inverse, times a bounded factor, is the elasticity of tightness."
          intuition="Workers must receive at least the value of leisure z, so only y − z is available to reward vacancy creation. A 1% change in y is a y/(y − z) percent change in that surplus. Because the first factor Υ^Nash is bounded between 1 and 1/α, a large elasticity of θ requires a small fundamental surplus fraction — the Hagedorn-Manovskii high-z calibration, and the common thread L&amp;S find behind sticky wages and fixed matching costs."
          notation="y — match productivity; z — value of leisure (b in the sliders); \eta_{\theta,y} — elasticity of market tightness with respect to productivity; \Upsilon^{\text{Nash}} — bounded first factor; \alpha — elasticity of matching with respect to unemployment"
        />
        <EquationCard
          label="Elasticity of tightness (30.2.4)"
          :latex="eqNMamp"
          tag="30.2.4"
          description="Exact elasticity: bounded factor Υ^Nash times the inverse fundamental surplus fraction y/(y − z)."
          purpose="Isolates the single number that governs how much a matching model amplifies productivity shocks."
          intuition="The first factor Υ^Nash lies between 1 and 1/α; because the job-finding rate θq(θ) is large relative to r + s, it is close to 1 (about 1.07 at b/y = 0.40 and 1.23 at b/y = 0.95 with the default parameters). The action therefore comes from y/(y − z): with b/y = 0.4 the elasticity is about 1.8, with b/y = 0.95 about 25. The chart computes it by perturbing y with b held fixed; holding b/y fixed instead would cancel the second factor and leave only Υ ≈ 1. Raising the benefit-ratio slider pushes the curve up steeply as the fundamental surplus approaches zero."
          notation="\eta_{\theta,y} — elasticity of market tightness with respect to productivity; r — interest rate; s — separation rate; \phi — worker bargaining weight; \theta q(\theta) — job-finding rate; \alpha — elasticity of matching with respect to unemployment (η in the sliders); y — productivity; z — value of leisure (b in the sliders); \Upsilon^{\text{Nash}} — bounded first factor"
        />
        <EquationCard label="Firm surplus / free entry (30.2.12)" :latex="eqFirmSurplus" tag="30.2.12" color="cyan" description="Free-entry condition with fixed matching cost H: amortised cost equals discounted firm's match surplus."
          purpose="Zero-profit condition for vacancy creation in the fixed-matching-cost model of §30.2.6: the vacancy cost c paid today equals the discounted expected firm surplus from a match next period."
          intuition="A vacancy costs c this period and is filled next period with probability q(θ), delivering the firm's match surplus S_f, discounted by β. Entry continues until c = βq(θ)S_f. In this model the firm also pays a fixed cost H once a match forms, which lowers S_f in (30.2.11) by the annuity β(r + s)H; combining the two expressions for S_f gives (30.2.13)."
          notation="c — vacancy posting cost per period; \beta — discount factor, 1/(1+r); q(θ) — vacancy-filling probability; S_f — firm's match surplus; θ — market tightness"
        />
        <EquationCard
          label="JC curve with matching cost (30.2.13)"
          :latex="eqJCFixed"
          tag="30.2.13"
          color="yellow"
          description="Job-creation condition: profitability gap y−z−β(r+s)H must cover tightness-related costs."
          purpose="Combines Nash bargaining with free entry to pin down equilibrium tightness when firms also pay a fixed cost H on matching."
          intuition="The left side is the firm's share (1 − φ) of the fundamental surplus net of the annuity value β(r+s)H of the fixed matching cost, measured in units of the vacancy cost c; the right side rises with θ through longer vacancy durations (r + s)/q(θ) and the wage term φθ. With H = 0 it reduces to (30.2.2). Subtracting β(r+s)H shrinks the fundamental surplus, so by (30.2.14) the elasticity of θ with respect to y rises — Pissarides's (2009) amplification result. The effect is large only when y − z is already small."
          notation="\phi — worker bargaining weight; c — vacancy posting cost per period; y — productivity; z — value of leisure; \beta — discount factor, 1/(1+r); r — interest rate; s — separation rate; H — fixed matching cost; q(\theta) — vacancy-filling probability; \theta — market tightness"
        />
        <EquationCard
          label="Sticky wage (30.2.15)"
          :latex="eqStickyW"
          tag="30.2.15"
          color="green"
          description="Hall (2005): any constant wage in [z, y−(r+s)c] supports an equilibrium — wages need not move with y."
          purpose="Gives the zero-profit condition for vacancy creation when the wage is a fixed norm ŵ rather than a bargaining outcome."
          intuition="With ŵ fixed, all of a productivity increase flows to the firm's profit y − ŵ, so vacancies must expand until the longer expected vacancy duration 1/q(θ) eats the gain. Nothing in the match forces wages to adjust because any ŵ between z and y − (r + s)c leaves both sides better off than separating. This is Hall's response to the Shimer critique."
          notation="\hat{w} — constant wage norm; y — productivity; r — interest rate; s — separation rate; q(\theta) — vacancy-filling probability; c — vacancy posting cost per period"
        />
        <EquationCard
          label="Sticky wage amplification (30.2.16)"
          :latex="eqStickyAmp"
          tag="30.2.16"
          color="magenta"
          description="Sticky wages amplify: elasticity is γ·y/(y−ŵ) >> Nash bargaining elasticity because ŵ stays fixed."
          purpose="Computes the elasticity of tightness under a constant wage and shows it again factors into a bounded term times an inverse fundamental surplus."
          intuition="The first factor attains its upper bound 1/α, but that bound is modest, so as L&amp;S stress the amplification still comes from y/(y − ŵ). A wage norm close to y makes the relevant surplus y − ŵ small and θ very volatile; setting ŵ = z reproduces the Nash elasticity with φ = 0. Sticky wages thus work by shrinking the appropriately defined fundamental surplus, not by a separate mechanism."
          notation="\eta_{\theta,y} — elasticity of market tightness with respect to productivity; \alpha — elasticity of matching with respect to unemployment; y — productivity; \hat{w} — constant wage norm; \gamma^{\text{sticky}} — bounded first factor, equal to 1/α"
        />
      </div>

      <div class="s2-layout">
        <div class="controls-col">
          <SliderControl label="b/y \text{ (benefit ratio)}" :min="0.50" :max="0.99" :step="0.01" v-model="byRatio" :decimals="2" />
          <SliderControl label="\eta \text{ (match elast.)}" :min="0.1" :max="0.9" :step="0.02" v-model="eta" :decimals="2" />
          <SliderControl label="s \text{ (separation)}" :min="0.01" :max="0.10" :step="0.005" v-model="s" :decimals="3" />

          <div class="hm-card-grid">
            <div class="hm-card">
              <div class="hm-label">Standard (b/y=0.40)</div>
              <div class="hm-val" :style="{color: colors.magenta}">
                {{ isFinite(ampStandard) ? ampStandard.toFixed(1) : '>100' }}×
              </div>
            </div>
            <div class="hm-card">
              <div class="hm-label">HM (b/y=0.95)</div>
              <div class="hm-val" :style="{color: colors.green}">
                {{ isFinite(ampHM) && ampHM < 200 ? ampHM.toFixed(1) : '>100' }}×
              </div>
            </div>
            <div class="hm-card">
              <div class="hm-label">Data: std log θ / std log y</div>
              <div class="hm-val" :style="{color: colors.cyan}">~{{ THETA_DATA_AMP }}×</div>
            </div>
            <div class="hm-card">
              <div class="hm-label">Current (b/y={{ byRatio.toFixed(2) }})</div>
              <div class="hm-val" :style="{color: colors.accent}">
                {{ isFinite(ampAtCurrent) && ampAtCurrent < 200 ? ampAtCurrent.toFixed(1) : '>100' }}×
              </div>
            </div>
            <div class="hm-card">
              <div class="hm-label">Υ<sup>Nash</sup> at current b/y</div>
              <div class="hm-val" :style="{color: colors.muted}">{{ upsAtCurrent.toFixed(3) }}</div>
            </div>
          </div>
        </div>

        <svg viewBox="0 0 460 300" style="width:100%; height:auto">
          <!-- Grid -->
          <line v-for="t in xTicks2" :key="'g2x'+t.v"
            :x1="t.x" :y1="mg2.top" :x2="t.x" :y2="SVG2_H-mg2.bottom"
            stroke="#1e1e1e" stroke-width="0.8" />
          <line v-for="t in yTicks2" :key="'g2y'+t.v"
            :x1="mg2.left" :y1="t.y" :x2="SVG2_W-mg2.right" :y2="t.y"
            stroke="#1e1e1e" stroke-width="0.8" />

          <!-- Amplification curve -->
          <path :d="ampPath" fill="none" :stroke="colors.accent" stroke-width="2.5" />

          <!-- Data target line: std(log θ)/std(log y) ≈ 19 (Shimer 2005) -->
          <line v-if="THETA_DATA_AMP <= ampMax"
            :x1="mg2.left" :y1="yS2(THETA_DATA_AMP)" :x2="SVG2_W-mg2.right" :y2="yS2(THETA_DATA_AMP)"
            :stroke="colors.cyan" stroke-width="1.5" stroke-dasharray="6,3" />
          <text v-if="THETA_DATA_AMP <= ampMax"
            :x="SVG2_W-mg2.right-4" :y="yS2(THETA_DATA_AMP)-4"
            text-anchor="end" :fill="colors.cyan" font-size="10">data (θ) ≈{{ THETA_DATA_AMP }}×</text>

          <!-- Standard calibration marker (b/y=0.40) -->
          <line :x1="xS2(0.40)" :y1="mg2.top" :x2="xS2(0.40)" :y2="SVG2_H-mg2.bottom"
            :stroke="colors.magenta" stroke-width="1.5" stroke-dasharray="4,3" opacity="0.8" />
          <text :x="xS2(0.40)+3" :y="mg2.top+18" :fill="colors.magenta" font-size="9">Standard</text>

          <!-- HM calibration marker (b/y=0.95) -->
          <line :x1="xS2(0.95)" :y1="mg2.top" :x2="xS2(0.95)" :y2="SVG2_H-mg2.bottom"
            :stroke="colors.green" stroke-width="1.5" stroke-dasharray="4,3" opacity="0.8" />
          <text :x="xS2(0.95)-4" :y="mg2.top+18" text-anchor="end" :fill="colors.green" font-size="9">HM</text>

          <!-- Current b/y slider marker -->
          <line :x1="xS2(byRatio)" :y1="mg2.top" :x2="xS2(byRatio)" :y2="SVG2_H-mg2.bottom"
            :stroke="colors.yellow" stroke-width="2" opacity="0.8" />
          <circle v-if="ampAtCurrent <= ampMax && xS2(byRatio) >= mg2.left"
            :cx="xS2(byRatio)" :cy="yS2(Math.min(ampAtCurrent, ampMax))" r="6"
            :fill="colors.yellow" stroke="#1a1815" stroke-width="1.5" />

          <!-- Axes -->
          <line :x1="mg2.left" :y1="SVG2_H-mg2.bottom" :x2="SVG2_W-mg2.right" :y2="SVG2_H-mg2.bottom"
            stroke="#555" stroke-width="1" />
          <line :x1="mg2.left" :y1="mg2.top" :x2="mg2.left" :y2="SVG2_H-mg2.bottom"
            stroke="#555" stroke-width="1" />

          <text v-for="t in xTicks2" :key="'x2l'+t.v"
            :x="t.x" :y="t.y+14" text-anchor="middle" :fill="colors.muted" font-size="10">{{ t.v }}</text>
          <text v-for="t in yTicks2" :key="'y2l'+t.v"
            :x="t.x-4" :y="t.y+4" text-anchor="end" :fill="colors.muted" font-size="10">{{ t.v }}</text>

          <text :x="(mg2.left+SVG2_W-mg2.right)/2" :y="SVG2_H-4"
            text-anchor="middle" :fill="colors.muted" font-size="11">b/y (UI benefit ratio)</text>
          <text :x="14" :y="(mg2.top+SVG2_H-mg2.bottom)/2"
            text-anchor="middle" :fill="colors.muted" font-size="11"
            transform="rotate(-90,14,150)">Amplification dlogθ/dlogy</text>
        </svg>
      </div>
    </section>

  <EquationDrawer :chapter="30" />

  </div>
</template>

<style scoped>
.ch30-wrap {
  
  margin: 0 auto;
  padding: 32px 28px 60px;
  display: flex;
  flex-direction: column;
  gap: 36px;
}
.ch-header { border-bottom: 1px solid var(--border); padding-bottom: 20px; }
.ch-num { font-size: 11px; color: var(--accent); font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; margin-bottom: 4px; }
.ch-title { font-size: 26px; font-weight: 700; color: var(--text); margin-bottom: 6px; }
.ch-subtitle { font-size: 14px; color: var(--muted); }

.viz-section { display: flex; flex-direction: column; gap: 16px; }
.section-title { font-size: 17px; font-weight: 600; color: var(--text); margin: 0; }
.section-desc { font-size: 13px; color: var(--muted); line-height: 1.6; margin: 0; }

.eq-row { display: flex; gap: 12px; flex-wrap: wrap; }
.eq-grid { display: flex; gap: 12px; flex-wrap: wrap; }
.s1-layout { display: flex; gap: 24px; align-items: flex-start; flex-wrap: wrap; }
.s2-layout { display: flex; gap: 24px; align-items: flex-start; flex-wrap: wrap; }
.controls-col { display: flex; flex-direction: column; gap: 10px; min-width: 250px; }
.chart-col { display: flex; flex-direction: column; gap: 12px; }

.amp-card {
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 12px 14px;
  display: flex;
  flex-direction: column;
  gap: 6px;
}
.amp-row { display: flex; justify-content: space-between; align-items: center; }
.amp-label { font-size: 11px; color: var(--muted); }
.amp-val { font-size: 14px; font-weight: 600; font-family: var(--font-mono); }
.amp-gap { display: flex; align-items: center; gap: 8px; margin-top: 4px; }
.amp-bar-bg { flex: 1; height: 6px; background: var(--border); border-radius: 3px; overflow: hidden; }
.amp-bar-fill { height: 100%; border-radius: 3px; transition: width 0.3s; }
.amp-pct { font-size: 10px; color: var(--muted); font-family: var(--font-mono); min-width: 60px; }

.hm-card-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 8px;
}
.hm-card {
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 8px 10px;
  display: flex;
  flex-direction: column;
  gap: 3px;
}
.hm-label { font-size: 10px; color: var(--muted); }
.hm-val { font-size: 16px; font-weight: 700; font-family: var(--font-mono); }
</style>