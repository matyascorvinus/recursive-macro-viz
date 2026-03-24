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
function freeEntryResidual(theta: number, yV: number, kV: number, bV: number,
  betaV: number, muV: number, etaV: number, rV: number): number {
  const w = nashWage(theta, yV, kV, bV, betaV)
  return (yV - w) * qTheta(theta, muV, etaV) - rV * kV
}
function solveTheta(yV: number, kV: number, bV: number, betaV: number,
  muV: number, etaV: number, rV: number): number {
  const f = (t: number) => freeEntryResidual(t, yV, kV, bV, betaV, muV, etaV, rV)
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
    const th = solveTheta(yArr[t], kV, bV, betaV, muV, etaV, rV)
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

const DATA_AMP = 20   // empirical amplification ratio (Shimer 2005)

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
// Amplification ratio ≈ dlog(θ)/dlog(y) ≈ y / (y - b)  [fundamental surplus]
// Chart: amplification vs b/y for b/y ∈ [0.5, 0.99]

const byRatio  = ref(0.72)   // b/y ratio (slider)
const sHM      = ref(0.03)
const rHM      = ref(0.04)

function amplificationRatio(by: number, etaV: number): number {
  // Mortensen-Nagypál approximation: Δlog(θ)/Δlog(y) ≈ y/(y-b) × 1/(1-η·β_worker)
  // With Nash wage: amp ≈ y/FS where FS = y-b (fundamental surplus)
  const fs = 1 - by   // normalized: y=1, FS = 1 - b/y
  return fs > 0.001 ? 1 / fs : 999
}

// Exact numerical amplification via dθ/dy finite difference
function exactAmp(by: number, etaV: number, kV: number, betaV: number, muV: number, rV: number): number {
  const dy = 0.001
  const b1 = by, b2 = by  // b/y fixed, so b changes with y
  const y1 = 1.0 - dy/2, y2 = 1.0 + dy/2
  const th1 = solveTheta(y1, kV, y1*b1, betaV, muV, etaV, rV)
  const th2 = solveTheta(y2, kV, y2*b2, betaV, muV, etaV, rV)
  if (th1 <= 0 || th2 <= 0) return 0
  return (Math.log(th2) - Math.log(th1)) / (Math.log(y2) - Math.log(y1))
}

const ampCurveData = computed(() => {
  const etaV = eta.value, kV = k.value, betaV = beta.value, muV = mu.value, rV = r.value
  return d3.range(0.50, 0.995, 0.005).map(by => ({
    by,
    amp: exactAmp(by, etaV, kV, betaV, muV, rV),
    approx: amplificationRatio(by, etaV)
  }))
})

const ampAtCurrent = computed(() =>
  exactAmp(byRatio.value, eta.value, k.value, beta.value, mu.value, rHM.value))

const SVG2_W = 460, SVG2_H = 300
const mg2 = { top: 24, right: 24, bottom: 48, left: 60 }

const ampMax = computed(() => Math.min(60, Math.max(...ampCurveData.value.filter(p => isFinite(p.amp)).map(p => p.amp)) * 1.1))
const xS2 = computed(() => d3.scaleLinear([0.50, 0.99], [mg2.left, SVG2_W - mg2.right]))
const yS2 = computed(() => d3.scaleLinear([0, ampMax.value], [SVG2_H - mg2.bottom, mg2.top]))

const ampPath = computed(() => {
  const pts = ampCurveData.value.filter(p => isFinite(p.amp) && p.amp <= ampMax.value)
  return pts.map((p, i) =>
    `${i === 0 ? 'M' : 'L'}${xS2.value(p.by).toFixed(1)},${yS2.value(p.amp).toFixed(1)}`).join(' ')
})

const xTicks2 = computed(() =>
  d3.ticks(0.5, 0.99, 6).map(v => ({ v: v.toFixed(2), x: xS2.value(v), y: SVG2_H - mg2.bottom })))
const yTicks2 = computed(() =>
  d3.ticks(0, ampMax.value, 5).map(v => ({ v: v.toFixed(0), x: mg2.left, y: yS2.value(v) })))

// Reference points
const ampStandard = computed(() => exactAmp(0.40, eta.value, k.value, beta.value, mu.value, rHM.value))
const ampHM       = computed(() => exactAmp(0.95, eta.value, k.value, beta.value, mu.value, rHM.value))

// Equations
const eqAR1    = 'y_t = \\bar{y} + \\rho(y_{t-1} - \\bar{y}) + \\sigma_y \\varepsilon_t'
const eqUstar  = 'u_t = \\dfrac{s}{s + f(\\theta^*(y_t))}'
const eqFS     = '\\text{FS} = y - b \\approx 0 \\implies \\frac{d\\log\\theta}{d\\log y} \\approx \\frac{y}{y-b}'
const eqNMamp  = '\\frac{d\\log\\theta^*}{d\\log y} \\approx \\frac{y}{y - b}'
// Additional catalog equations — Ch30
// Market tightness elasticity: Nash bargaining (30.2.3)
const eqElasThetaY = '\\frac{d\\theta}{dy} = \\frac{\\frac{1-\\phi}{\\phi}}{\\frac{cq\'(\\theta)(r+s)}{q(\\theta)^2} + \\phi}'
// Hosios condition for efficiency: φ = α (matching elasticity)
const eqHosios = '\\phi = \\alpha \\implies \\text{decentralised equilibrium is efficient (Hosios 1990)}'
// Firm surplus with fixed matching cost (30.2.12)
const eqFirmSurplus = 'c = [\\beta q(\\theta)]\\,S_f \\implies S_f = \\dfrac{c}{\\beta q(\\theta)}'
// Market tightness JC condition with fixed matching cost (30.2.13)
const eqJCFixed = '\\frac{1-\\phi}{\\phi}[y - z - \\beta(r+s)H] = \\frac{r+s}{q(\\theta)} + \\phi\\theta'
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
        Data target: std(log u)/std(log y) ≈ {{ DATA_AMP }}.
      </p>

      <div class="eq-grid">
        <EquationCard label="AR(1) productivity" :latex="eqAR1" />
        <EquationCard label="Equilibrium unemployment" :latex="eqUstar" />
        <EquationCard label="Hosios efficiency condition" :latex="eqHosios" tag="Hosios" color="green" description="Worker bargaining power φ must equal the matching elasticity α for the decentralised equilibrium to be efficient."
          purpose="States the condition under which the decentralized search equilibrium achieves the social optimum."
          intuition="The matching process creates externalities: more vacancies help workers (thick market) but hurt existing firms (congestion). When φ = α, these externalities exactly cancel — the worker's bargaining share internalizes the matching externalities. When φ ≠ α, there are too many or too few vacancies."
          notation="φ — worker bargaining share; α — elasticity of matching function M(u,v) with respect to v; u — unemployment; v — vacancies"
        />
        <EquationCard label="Nash share / worker surplus (30.4.8)" :latex="eqNashShare" tag="30.4.8" color="cyan" description="Age-dependent Nash bargaining: worker surplus equals φ/(1−φ) times firm's match value." />
        <EquationCard label="Market tightness elasticity (30.2.3)" :latex="eqElasThetaY" tag="30.2.3" color="yellow" description="Shimer puzzle: small numerator (1−φ)/φ, large denominator → tiny dθ/dy → little unemployment volatility."
          purpose="Gives the elasticity of market tightness (and hence unemployment) with respect to productivity — the key to the Shimer puzzle."
          intuition="The Shimer puzzle: dθ/dy in the standard DMP model is approximately (1-φ)/φ divided by the fundamental surplus f = (y-z)/y. With calibrated parameters, this elasticity is small, generating only 1/10 of observed unemployment volatility. The model needs high z (close to y) to amplify."
          notation="θ — market tightness; y — productivity; φ — bargaining share; f — fundamental surplus fraction; z — value of non-employment"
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
        The Mortensen-Nagypál formula gives dlog(θ)/dlog(y) ≈ y/(y−b).
        Standard calibration (b/y = 0.40) gives amplification ≈ 1.7×;
        HM calibration (b/y = 0.95) can reach 20×.
      </p>

      <div class="eq-grid">
        <EquationCard label="Fundamental surplus" :latex="eqFS" tag="FS"
          purpose="Defines the fraction of output left after paying the worker's outside option — the key to DMP volatility."
          intuition="The fundamental surplus f = (y-z)/y measures how much of output is 'up for grabs' in a match. When z ≈ y, f is small and the model is highly sensitive to productivity shocks — small changes in y cause large changes in surplus and tightness. This is the Hagedorn-Manovskii amplification mechanism."
          notation="f — fundamental surplus fraction; y — match productivity; z — value of non-employment; 1-f — worker's outside option as fraction of output"
        />
        <EquationCard label="Mortensen-Nagypál amplification" :latex="eqNMamp" tag="MN amp." />
        <EquationCard label="Firm surplus / free entry (30.2.12)" :latex="eqFirmSurplus" tag="30.2.12" color="cyan" description="Free-entry condition with fixed matching cost H: amortised cost equals discounted firm's match surplus."
          purpose="The free-entry condition with a fixed matching cost: the per-period cost of recruiting equals the discounted firm surplus."
          intuition="When firms pay a fixed cost H to match (instead of a flow cost c), the free-entry condition changes. The amortized cost H·(r+s) must equal the discounted surplus (y-w)/(r+s). This gives a different sensitivity of market tightness to productivity shocks."
          notation="H — fixed matching cost; r — discount rate; s — separation rate; y — productivity; w — wage; θ — market tightness"
        />
        <EquationCard label="JC curve with matching cost (30.2.13)" :latex="eqJCFixed" tag="30.2.13" color="yellow" description="Job-creation condition: profitability gap y−z−β(r+s)H must cover tightness-related costs." />
        <EquationCard label="Sticky wage (30.2.15)" :latex="eqStickyW" tag="30.2.15" color="green" description="Hall (2005): any constant wage in [z, y−(r+s)c] supports an equilibrium — wages need not move with y." />
        <EquationCard label="Sticky wage amplification (30.2.16)" :latex="eqStickyAmp" tag="30.2.16" color="magenta" description="Sticky wages amplify: elasticity is γ·y/(y−ŵ) >> Nash bargaining elasticity because ŵ stays fixed." />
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
              <div class="hm-label">Data target</div>
              <div class="hm-val" :style="{color: colors.cyan}">~20×</div>
            </div>
            <div class="hm-card">
              <div class="hm-label">Current (b/y={{ byRatio.toFixed(2) }})</div>
              <div class="hm-val" :style="{color: colors.accent}">
                {{ isFinite(ampAtCurrent) && ampAtCurrent < 200 ? ampAtCurrent.toFixed(1) : '>100' }}×
              </div>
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

          <!-- Data target line (y=20) -->
          <line v-if="20 <= ampMax"
            :x1="mg2.left" :y1="yS2(20)" :x2="SVG2_W-mg2.right" :y2="yS2(20)"
            :stroke="colors.cyan" stroke-width="1.5" stroke-dasharray="6,3" />
          <text v-if="20 <= ampMax"
            :x="SVG2_W-mg2.right-4" :y="yS2(20)-4"
            text-anchor="end" :fill="colors.cyan" font-size="10">data target ≈20×</text>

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