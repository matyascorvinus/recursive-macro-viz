<script setup lang="ts">
// Chapter 29: Search and Matching — Diamond-Mortensen-Pissarides
import { ref, computed, watch, onUnmounted } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import StepAnimator from '@/components/StepAnimator.vue'
import { colors } from '@/theme/anthropic'
import type { AnimationState } from '@/composables/useAnimation'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'

// ── DMP Model Parameters ─────────────────────────────────────────────────────
const mu    = ref(0.60)   // matching efficiency
const eta   = ref(0.50)   // matching elasticity (Cobb-Douglas)
const s     = ref(0.03)   // separation rate
const y     = ref(1.00)   // worker productivity
const b     = ref(0.40)   // unemployment benefit (flow value)
const k     = ref(0.20)   // vacancy posting cost
const beta  = ref(0.50)   // worker bargaining power
const r     = ref(0.04)   // interest rate

// ── DMP Functions ─────────────────────────────────────────────────────────────
// f(θ) = μ · θ^(1-η)   job finding rate
// q(θ) = μ · θ^(-η)    vacancy filling rate
// w = β(y + k·θ) + (1-β)·b   Nash wage
// Free entry (29.3.6): (y - w)·q(θ) = (r + s)·k   [book: w = y − (r+s)c/q(θ), c ≡ k]
// → solve for θ*

function fTheta(theta: number, muV: number, etaV: number): number {
  return muV * Math.pow(Math.max(theta, 1e-9), 1 - etaV)
}
function qTheta(theta: number, muV: number, etaV: number): number {
  return muV * Math.pow(Math.max(theta, 1e-9), -etaV)
}
function nashWage(theta: number, yV: number, kV: number, bV: number, betaV: number): number {
  return betaV * (yV + kV * theta) + (1 - betaV) * bV
}
function freeEntryResidual(theta: number,
  yV: number, kV: number, bV: number, betaV: number,
  muV: number, etaV: number, rV: number, sV: number): number {
  const w = nashWage(theta, yV, kV, bV, betaV)
  const q = qTheta(theta, muV, etaV)
  return (yV - w) * q - (rV + sV) * kV
}

// Bisection solver for θ*
function solveTheta(yV: number, kV: number, bV: number, betaV: number,
  muV: number, etaV: number, rV: number, sV: number): number {
  const f = (t: number) => freeEntryResidual(t, yV, kV, bV, betaV, muV, etaV, rV, sV)
  let lo = 1e-6, hi = 50
  if (f(lo) * f(hi) > 0) return f(lo) > 0 ? hi : lo
  for (let i = 0; i < 80; i++) {
    const mid = (lo + hi) / 2
    if (f(mid) * f(lo) <= 0) hi = mid; else lo = mid
  }
  return (lo + hi) / 2
}

function equilibrium(yV: number, kV: number, bV: number, betaV: number,
  muV: number, etaV: number, sV: number, rV: number) {
  const theta = solveTheta(yV, kV, bV, betaV, muV, etaV, rV, sV)
  const fR    = fTheta(theta, muV, etaV)
  const uStar = sV / (sV + fR)
  const vStar = theta * uStar
  const wStar = nashWage(theta, yV, kV, bV, betaV)
  return { theta, f: fR, u: uStar, v: vStar, w: wStar }
}

const eq = computed(() =>
  equilibrium(y.value, k.value, b.value, beta.value, mu.value, eta.value, s.value, r.value))

// ── Section 1: Beveridge Curve ────────────────────────────────────────────────
// Beveridge curve: for a range of θ (parameterized), compute (u,v)
// Each θ gives: u = s/(s+f(θ)), v = θ·u

const SVG1_W = 480, SVG1_H = 360
const mg1 = { top: 24, right: 24, bottom: 48, left: 56 }

// Build Beveridge curve points (vary θ)
const beveridgeCurve = computed(() => {
  const muV = mu.value, etaV = eta.value, sV = s.value
  return d3.range(0.02, 20, 0.1).map(th => {
    const fR = fTheta(th, muV, etaV)
    const u  = sV / (sV + fR)
    const v  = th * u
    return { u, v, theta: th }
  })
})

// θ isocurves (rays from origin)
const thetaIsoCurves = computed(() => {
  return [0.5, 1.0, 2.0, 5.0].map(th => {
    const uVals = d3.range(0.01, 0.35, 0.01)
    return { th, pts: uVals.map(u => ({ u, v: th * u })) }
  })
})

const xDomain1 = computed(() => [0, Math.min(0.35, Math.max(0.05, eq.value.u * 3))])
const yDomain1 = computed(() => [0, Math.min(0.25, Math.max(0.02, eq.value.v * 4))])

const xS1 = computed(() => d3.scaleLinear(xDomain1.value, [mg1.left, SVG1_W - mg1.right]))
const yS1 = computed(() => d3.scaleLinear(yDomain1.value, [SVG1_H - mg1.bottom, mg1.top]))

const beveridgePath = computed(() => {
  const pts = beveridgeCurve.value.filter(p =>
    p.u >= xDomain1.value[0] && p.u <= xDomain1.value[1] &&
    p.v >= yDomain1.value[0] && p.v <= yDomain1.value[1])
  return pts.map((p, i) =>
    `${i === 0 ? 'M' : 'L'}${xS1.value(p.u).toFixed(1)},${yS1.value(p.v).toFixed(1)}`).join(' ')
})

const xTicks1 = computed(() =>
  d3.ticks(xDomain1.value[0], xDomain1.value[1], 5).map(v => ({
    v: (v * 100).toFixed(0) + '%', x: xS1.value(v), y: SVG1_H - mg1.bottom
  })))
const yTicks1 = computed(() =>
  d3.ticks(yDomain1.value[0], yDomain1.value[1], 5).map(v => ({
    v: (v * 100).toFixed(0) + '%', x: mg1.left, y: yS1.value(v)
  })))

// ── Animation: shift y → trace equilibrium ────────────────────────────────────
const MAX_ITER = 20
const running  = ref(false)
const iter     = ref(0)
const animPts  = ref<Array<{u: number; v: number; y: number}>>([])
let   animTimer: ReturnType<typeof setTimeout> | null = null

const animState = computed<AnimationState>(() =>
  iter.value === 0 ? 'idle' : running.value ? 'playing' : iter.value >= MAX_ITER ? 'done' : 'paused')

function animStep() {
  if (iter.value >= MAX_ITER) { running.value = false; return }
  const yAnim = 0.7 + (iter.value / (MAX_ITER - 1)) * 0.6  // y from 0.7 to 1.3
  const e = equilibrium(yAnim, k.value, b.value, beta.value, mu.value, eta.value, s.value, r.value)
  animPts.value.push({ u: e.u, v: e.v, y: yAnim })
  iter.value++
  if (running.value && iter.value < MAX_ITER) {
    animTimer = setTimeout(animStep, 200)
  } else {
    running.value = false
  }
}
function play()  { if (iter.value >= MAX_ITER) return; running.value = true; animStep() }
function pause() { running.value = false; if (animTimer) clearTimeout(animTimer) }
function step()  { if (iter.value >= MAX_ITER || running.value) return; animStep() }
function reset() { running.value = false; if (animTimer) clearTimeout(animTimer); iter.value = 0; animPts.value = [] }
onUnmounted(() => { if (animTimer) clearTimeout(animTimer) })

// Watch param changes → reset animation
watch([mu, eta, s, k, b, beta, r], reset)

// ── Section 2: Layoff Tax Experiment ─────────────────────────────────────────
const tauF  = ref(0.5)   // firing cost
const y2    = ref(1.00)
const beta2 = ref(0.50)

// Firing cost τ_f: increases effective vacancy cost (since firing risk lowers profit)
// Model: effective k' = k + τ_f · s  (firms bear expected future firing cost)
// Also: effective separation rate s' = s / (1 + τ_f)  (firms delay firing)
function eqLayoff(tauFV: number, yV: number, betaV: number) {
  const kEff = k.value + tauFV * s.value
  const sEff = s.value / (1 + tauFV * 0.5)
  return equilibrium(yV, kEff, b.value, betaV, mu.value, eta.value, sEff, r.value)
}

const layoffCurve = computed(() => {
  return d3.range(0, 5.01, 0.1).map(tf => {
    const e = eqLayoff(tf, y2.value, beta2.value)
    return { tau: tf, u: e.u, v: e.v, w: e.w, theta: e.theta }
  })
})

const eqUS  = computed(() => eqLayoff(0,   y2.value, beta2.value))
const eqEU  = computed(() => eqLayoff(2,   y2.value, beta2.value))
const eqCur = computed(() => eqLayoff(tauF.value, y2.value, beta2.value))

const SVG2_W = 480, SVG2_H = 320
const mg2    = { top: 24, right: 24, bottom: 48, left: 60 }

const xS2 = computed(() => d3.scaleLinear([0, 5], [mg2.left, SVG2_W - mg2.right]))
const yMaxU = computed(() => Math.min(0.5, Math.max(...layoffCurve.value.map(p => p.u)) * 1.1))
const yS2u  = computed(() => d3.scaleLinear([0, yMaxU.value], [SVG2_H - mg2.bottom, mg2.top]))
const yMaxV = computed(() => Math.max(...layoffCurve.value.map(p => p.v)) * 1.2)
const yS2v  = computed(() => d3.scaleLinear([0, yMaxV.value], [SVG2_H - mg2.bottom, mg2.top]))

const uPath2 = computed(() =>
  layoffCurve.value.map((p, i) =>
    `${i === 0 ? 'M' : 'L'}${xS2.value(p.tau).toFixed(1)},${yS2u.value(p.u).toFixed(1)}`).join(' '))
const vPath2 = computed(() =>
  layoffCurve.value.map((p, i) =>
    `${i === 0 ? 'M' : 'L'}${xS2.value(p.tau).toFixed(1)},${yS2v.value(p.v).toFixed(1)}`).join(' '))

const xTicks2 = computed(() =>
  d3.ticks(0, 5, 6).map(v => ({ v: v.toFixed(1), x: xS2.value(v), y: SVG2_H - mg2.bottom })))

// Equations
const eqBeveridge = 'u = \\dfrac{s}{s + f(\\theta)}, \\quad v = \\theta \\cdot u'
const eqMatching  = 'f(\\theta) = \\mu \\theta^{1-\\eta},\\quad q(\\theta) = \\mu \\theta^{-\\eta}'
const eqNashWage  = 'w = \\beta(y + k\\theta) + (1-\\beta)b'
const eqFreeEntry = '(y - w)\\,q(\\theta) = (r + s)\\,k'
// Additional catalog equations — Ch29
// Free entry / job creation (29.3.5): J = c / (β q(θ))
const eqFreeEntryJ = 'J = \\dfrac{c}{\\beta q(\\theta)}'
// Wage from firm surplus (29.3.6)
const eqWageSurplus = 'w = y - \\dfrac{r+s}{q(\\theta)}\\,c'
// Worker value of employment (29.3.7)
const eqEmpValue = 'E = w + \\beta[s\\,U + (1-s)E]'
// Worker value of unemployment (29.3.8)
const eqUnempValue = 'U = z + \\beta[\\theta q(\\theta)E + (1-\\theta q(\\theta))U]'
// Nash bargaining solution (29.3.10)
const eqNashBarg = 'E - U = \\phi S \\quad \\text{and} \\quad J = (1-\\phi)S'
// Nash wage with outside value (29.3.11)
const eqNashWage2 = 'w = \\dfrac{r}{1+r}U + \\phi\\!\\left(y - \\dfrac{r}{1+r}U\\right)'
</script>

<template>
  <div class="ch29-wrap">

    <!-- ══ Header ══════════════════════════════════════════════════════════ -->
    <header class="ch-header">
      <div class="ch-num mono">Chapter 29</div>
      <h1 class="ch-title">Search, Matching, and Lotteries</h1>
      <p class="ch-subtitle">Diamond-Mortensen-Pissarides model · Beveridge curve · Layoff taxes</p>
    </header>

    <ChapterIntro
      overview="Chapter 29 builds the Diamond-Mortensen-Pissarides (DMP) model of equilibrium unemployment. Workers and vacancies are matched stochastically through a matching function. The model delivers an endogenous unemployment rate, explains the co-movement of vacancies and unemployment (Beveridge curve), and quantifies the welfare costs of search frictions."
      :keyIdeas="[
        'The matching function M(u, v) = μ u^α v^{1-α} gives the flow of matches between unemployed workers u and vacancies v. Market tightness θ = v/u determines the matching rates for workers (θq(θ)) and firms (q(θ)) separately.',
        'The Beveridge curve: the steady-state locus in (u, v) space where inflows (job loss) equal outflows (matching). It is downward-sloping — booms have high v and low u; recessions have low v and high u. Shifts in the Beveridge curve indicate changes in matching efficiency.',
        'Nash bargaining over wages: matched workers and firms split surplus according to a Nash bargain. The worker gets fraction β of match surplus J+W-U; the firm gets (1-β). Higher worker bargaining power β raises wages but reduces firm entry — a trade-off between worker and job creation.',
        'The Hosios condition: the bargaining share β should equal the matching elasticity α for the decentralized equilibrium to be socially efficient. If β ≠ α, there are too many or too few vacancies — the market does not internalize search externalities correctly.',
      ]"
    />

    <!-- ══ Section 1: Beveridge Curve ══════════════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">The Beveridge Curve: DMP Steady-State Equilibrium</h2>
      <p class="section-desc">
        In the DMP model, the <em>Beveridge curve</em> traces (u, v) pairs consistent with
        flow equilibrium at different levels of market tightness θ = v/u. Free entry pins down
        the equilibrium θ* where vacancy profits equal posting costs. The
        <span :style="{color: colors.accent}">orange dot</span> is the current equilibrium;
        the faint rays show θ isocurves. Use the animation to shift productivity y and trace
        how the equilibrium moves along the Beveridge curve.
      </p>

      <div class="eq-grid">
        <EquationCard
          label="Beveridge curve"
          :latex="eqBeveridge"
          tag="Bev. curve"
          description="Steady-state unemployment equates inflows s(1 − u) and outflows f(θ)u; vacancies follow from tightness."
          purpose="Traces the (u, v) pairs consistent with flow balance in the labor market, parameterized by market tightness θ."
          intuition="In a steady state the jobs destroyed each period, s(1 − u), equal the jobs created, f(θ)u, so u = s/(s + f(θ)) — the steady-state rate with job-finding probability θq(θ) in L&amp;S §29.3. A tighter market raises f(θ), lowering u while raising v = θu, so the curve slopes down. Shocks to productivity y or posting cost k move the economy along the curve by changing θ*; a higher separation rate s or lower matching efficiency μ shifts the whole curve outward."
          notation="u — unemployment rate; v — vacancy rate; s — job separation rate; f(\theta) — job-finding rate; \theta — market tightness v/u"
        />
        <EquationCard
          label="Matching rates"
          :latex="eqMatching"
          tag="DMP"
          description="Cobb-Douglas matching: job-finding and vacancy-filling rates as functions of tightness."
          purpose="Derives the two meeting probabilities from a constant-returns matching function M(u, v) = μ u^η v^(1−η)."
          intuition="With constant returns, only the ratio θ = v/u matters: f(θ) = M/u and q(θ) = M/v, so f(θ) = θq(θ). More vacancies per searcher make jobs easier for workers to find but harder for firms to fill — the congestion externality at the heart of the DMP model. The elasticity η governs how strongly q falls with θ, and the Hosios condition says bargaining power should equal η for the decentralized θ* to be efficient."
          notation="f(\theta) — job-finding rate per unemployed worker; q(\theta) — vacancy-filling rate; \mu — matching efficiency; \theta — market tightness v/u; \eta — elasticity of matches with respect to unemployment"
        />
        <EquationCard label="Nash wage (29.3.11)" :latex="eqNashWage2" tag="29.3.11" color="cyan" description="Nash wage equals the annuity value of unemployment plus φ share of the total match surplus."
          purpose="The equilibrium wage from Nash bargaining: worker gets unemployment value plus their share of match surplus."
          intuition="The wage splits the surplus between worker and firm. Higher worker bargaining power φ raises wages but reduces firm profit, decreasing vacancy creation and raising unemployment. The Hosios condition φ = α (matching elasticity) is the sweet spot for efficiency."
          notation="w — Nash wage; z — value of non-employment; φ — worker bargaining share; J — firm value of match; W — worker value of employment; U — worker value of unemployment"
        />
        <EquationCard label="Free entry (29.3.5)" :latex="eqFreeEntryJ" tag="29.3.5" color="yellow" description="Free-entry condition: vacancy creation cost equals the discounted value of a filled job."
          purpose="The equilibrium condition for vacancy creation: expected profit from opening a vacancy equals the vacancy posting cost."
          intuition="In equilibrium, the expected value of a filled job, discounted by the matching rate q(θ), equals the cost of posting a vacancy c. This pins down market tightness θ: higher wages or lower productivity reduce J and therefore θ — fewer vacancies, higher unemployment."
          notation="c — vacancy posting cost; q(θ) — firm's matching rate; J — value of filled job; θ — market tightness (v/u)"
        />
        <EquationCard label="Wage from surplus (29.3.6)" :latex="eqWageSurplus" tag="29.3.6" color="green" description="Wage equals output minus the per-period cost of vacancies amortised over the matching rate."
          purpose="The free-entry (job-creation) condition written as a wage: the highest wage at which firms with vacancies break even in expected present value. Combined with the Nash wage it pins down θ."
          intuition="The wage equals output y minus the flow cost of having recruited the worker: the expected hiring cost c/q(θ), annuitized at rate r + s because the match earns interest r and dissolves at rate s. Any wage above this would leave firms with vacancies making losses in expected present value, so entry would stop; any wage below it would draw in more vacancies."
          notation="w — wage; y — output per match; c — vacancy cost per period; q(θ) — vacancy-filling rate; r — interest rate; s — separation rate"
        />
        <EquationCard label="Employment value (29.3.7)" :latex="eqEmpValue" tag="29.3.7" description="Worker value of employment: wage plus continuation probability-weighted continuation values."
          purpose="The Bellman equation for a matched worker: wage income plus the probability-weighted continuation value."
          intuition="A matched worker earns w each period but faces separation rate s. With probability s they become unemployed (value U); with probability 1-s they remain employed (value W). This recursive equation, combined with the free-entry condition, determines equilibrium wages and unemployment."
          notation="W — worker value of employment; w — wage; r — discount rate; s — separation rate; U — value of unemployment"
        />
        <EquationCard label="Unemployment value (29.3.8)" :latex="eqUnempValue" tag="29.3.8" color="magenta" description="Worker value of unemployment: flow benefit z plus probability of finding a job."
          purpose="The Bellman equation for an unemployed worker: flow value of unemployment plus option value of job search."
          intuition="Unemployment has value z (home production, leisure, benefits) plus the expected gain from finding a job. The option value θ·q(θ)·(W-U) is increasing in market tightness θ — in tight labor markets, unemployment is brief and the option value is high."
          notation="U — value of unemployment; z — flow value of non-employment; r — discount rate; θ — market tightness; q(θ) — job-finding rate; W — employment value"
        />
        <EquationCard label="Nash bargaining (29.3.10)" :latex="eqNashBarg" tag="29.3.10" description="Match surplus is split: worker gets φS, firm gets (1−φ)S."
          purpose="States how the match surplus is split between worker and firm according to Nash bargaining."
          intuition="Total match surplus is S = J + W - U (firm value plus worker gain from employment). Nash bargaining gives the worker fraction φ and the firm fraction (1-φ). The Hosios condition ensures the decentralized equilibrium is efficient: φ = α (the matching elasticity)."
          notation="φ — worker bargaining power; S — total match surplus; J — firm surplus; W-U — worker surplus; α — matching function elasticity"
        />
      </div>

      <div class="s1-layout">
        <div class="controls-col">
          <SliderControl label="\mu \text{ (match eff.)}" :min="0.2" :max="1.0" :step="0.02" v-model="mu" :decimals="2" />
          <SliderControl label="\eta \text{ (match elast.)}" :min="0.1" :max="0.9" :step="0.02" v-model="eta" :decimals="2" />
          <SliderControl label="s \text{ (separation)}" :min="0.01" :max="0.10" :step="0.005" v-model="s" :decimals="3" />
          <SliderControl label="y \text{ (productivity)}" :min="0.6" :max="1.5" :step="0.02" v-model="y" :decimals="2" />
          <SliderControl label="b \text{ (UI benefit)}" :min="0.1" :max="0.8" :step="0.02" v-model="b" :decimals="2" />
          <SliderControl label="k \text{ (vacancy cost)}" :min="0.05" :max="0.5" :step="0.01" v-model="k" :decimals="2" />
          <SliderControl label="\beta \text{ (bargaining)}" :min="0.1" :max="0.9" :step="0.02" v-model="beta" :decimals="2" />

          <div class="stat-grid">
            <div class="stat-card">
              <span class="stat-label">θ* (tightness)</span>
              <span class="stat-value" :style="{color: colors.cyan}">{{ eq.theta.toFixed(3) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">u* (unemployment)</span>
              <span class="stat-value" :style="{color: colors.accent}">{{ (eq.u * 100).toFixed(1) }}%</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">v* (vacancies)</span>
              <span class="stat-value" :style="{color: colors.green}">{{ (eq.v * 100).toFixed(1) }}%</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">w* (wage)</span>
              <span class="stat-value" :style="{color: colors.yellow}">{{ eq.w.toFixed(3) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">f(θ*) finding rate</span>
              <span class="stat-value" :style="{color: colors.magenta}">{{ eq.f.toFixed(3) }}</span>
            </div>
          </div>

          <StepAnimator
            :state="animState"
            :iter="iter"
            :maxIter="MAX_ITER"
            :convergence="null"
            convergenceLabel="Shift y: 0.7→1.3"
            @play="play" @pause="pause" @step="step" @reset="reset"
          />
        </div>

        <!-- Beveridge curve chart -->
        <svg viewBox="0 0 480 360" style="width:100%; height:auto">
          <!-- Grid -->
          <line v-for="t in xTicks1" :key="'gx'+t.v"
            :x1="t.x" :y1="mg1.top" :x2="t.x" :y2="SVG1_H-mg1.bottom"
            stroke="#1e1e1e" stroke-width="0.8" />
          <line v-for="t in yTicks1" :key="'gy'+t.v"
            :x1="mg1.left" :y1="t.y" :x2="SVG1_W-mg1.right" :y2="t.y"
            stroke="#1e1e1e" stroke-width="0.8" />

          <!-- θ isocurves (rays from origin) -->
          <line v-for="iso in thetaIsoCurves" :key="'iso'+iso.th"
            :x1="xS1(0)" :y1="yS1(0)"
            :x2="xS1(Math.min(xDomain1[1], yDomain1[1]/iso.th))"
            :y2="yS1(Math.min(yDomain1[1], xDomain1[1]*iso.th))"
            :stroke="colors.dim" stroke-width="0.7" stroke-dasharray="3,3" opacity="0.6" />
          <text v-for="iso in thetaIsoCurves" :key="'isolbl'+iso.th"
            :x="xS1(Math.min(xDomain1[1]*0.8, yDomain1[1]*0.8/iso.th))+4"
            :y="yS1(Math.min(yDomain1[1]*0.8, xDomain1[1]*0.8*iso.th))-3"
            :fill="colors.dim" font-size="9">θ={{ iso.th }}</text>

          <!-- Beveridge curve -->
          <path :d="beveridgePath" fill="none" :stroke="colors.cyan" stroke-width="2.5" />

          <!-- Animation trail -->
          <circle v-for="(pt, i) in animPts" :key="'anim'+i"
            :cx="xS1(pt.u)" :cy="yS1(pt.v)" r="4"
            :fill="d3.interpolatePlasma(pt.y / 1.5)"
            opacity="0.7" />
          <path v-if="animPts.length > 1"
            :d="animPts.map((p,i) => `${i===0?'M':'L'}${xS1(p.u).toFixed(1)},${yS1(p.v).toFixed(1)}`).join(' ')"
            fill="none" :stroke="colors.yellow" stroke-width="1.5" opacity="0.6" stroke-dasharray="4,2" />

          <!-- Equilibrium point -->
          <circle :cx="xS1(eq.u)" :cy="yS1(eq.v)" r="7"
            :fill="colors.accent" stroke="#1a1815" stroke-width="1.5" />
          <text :x="xS1(eq.u)+9" :y="yS1(eq.v)-5" :fill="colors.accent" font-size="10" font-weight="600">
            (u*,v*)
          </text>

          <!-- Axes -->
          <line :x1="mg1.left" :y1="SVG1_H-mg1.bottom" :x2="SVG1_W-mg1.right" :y2="SVG1_H-mg1.bottom"
            stroke="#555" stroke-width="1" />
          <line :x1="mg1.left" :y1="mg1.top" :x2="mg1.left" :y2="SVG1_H-mg1.bottom"
            stroke="#555" stroke-width="1" />

          <!-- Tick labels -->
          <text v-for="t in xTicks1" :key="'xl'+t.v"
            :x="t.x" :y="t.y+14" text-anchor="middle" :fill="colors.muted" font-size="10">{{ t.v }}</text>
          <text v-for="t in yTicks1" :key="'yl'+t.v"
            :x="t.x-4" :y="t.y+4" text-anchor="end" :fill="colors.muted" font-size="10">{{ t.v }}</text>

          <!-- Axis labels -->
          <text :x="(mg1.left + SVG1_W - mg1.right)/2" :y="SVG1_H-4"
            text-anchor="middle" :fill="colors.muted" font-size="11">u (unemployment rate)</text>
          <text :x="14" :y="(mg1.top + SVG1_H - mg1.bottom)/2"
            text-anchor="middle" :fill="colors.muted" font-size="11"
            transform="rotate(-90, 14, 165)">v (vacancy rate)</text>
        </svg>
      </div>
    </section>

    <!-- ══ Section 2: Layoff Tax Experiment ════════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Layoff Tax Experiment: Europe vs. US</h2>
      <p class="section-desc">
        A firing cost τ_f raises the effective cost of posting vacancies (firms anticipate
        future layoff costs) while also reducing equilibrium separation (firms fire less).
        The net effect on u* is <em>ambiguous</em> in general — higher τ_f protects
        existing jobs but suppresses job creation. The
        <span :style="{color: colors.blue}">blue line (u)</span> and
        <span :style="{color: colors.green}">green line (v)</span> show steady-state rates
        as τ_f rises. Vertical markers: US (τ_f = 0) and European benchmark (τ_f = 2).
      </p>

      <div class="s2-layout">
        <div class="controls-col">
          <SliderControl label="\tau_f \text{ (firing cost)}" :min="0" :max="5" :step="0.1" v-model="tauF" :decimals="1" />
          <SliderControl label="\beta \text{ (bargaining)}" :min="0.1" :max="0.9" :step="0.02" v-model="beta2" :decimals="2" />
          <SliderControl label="y \text{ (productivity)}" :min="0.7" :max="1.3" :step="0.02" v-model="y2" :decimals="2" />

          <div class="regime-compare">
            <div class="regime-col">
              <div class="regime-tag" :style="{color: colors.cyan}">US (τ_f = 0)</div>
              <div class="regime-stat">u* = {{ (eqUS.u*100).toFixed(1) }}%</div>
              <div class="regime-stat">v* = {{ (eqUS.v*100).toFixed(1) }}%</div>
              <div class="regime-stat">θ* = {{ eqUS.theta.toFixed(2) }}</div>
            </div>
            <div class="regime-col">
              <div class="regime-tag" :style="{color: colors.yellow}">Europe (τ_f = 2)</div>
              <div class="regime-stat">u* = {{ (eqEU.u*100).toFixed(1) }}%</div>
              <div class="regime-stat">v* = {{ (eqEU.v*100).toFixed(1) }}%</div>
              <div class="regime-stat">θ* = {{ eqEU.theta.toFixed(2) }}</div>
            </div>
            <div class="regime-col">
              <div class="regime-tag" :style="{color: colors.accent}">Current (τ_f = {{ tauF.toFixed(1) }})</div>
              <div class="regime-stat">u* = {{ (eqCur.u*100).toFixed(1) }}%</div>
              <div class="regime-stat">v* = {{ (eqCur.v*100).toFixed(1) }}%</div>
              <div class="regime-stat">θ* = {{ eqCur.theta.toFixed(2) }}</div>
            </div>
          </div>
        </div>

        <svg viewBox="0 0 480 320" style="width:100%; height:auto">
          <!-- Grid -->
          <line v-for="t in xTicks2" :key="'g2x'+t.v"
            :x1="t.x" :y1="mg2.top" :x2="t.x" :y2="SVG2_H-mg2.bottom"
            stroke="#1e1e1e" stroke-width="0.8" />

          <!-- u* path -->
          <path :d="uPath2" fill="none" :stroke="colors.blue" stroke-width="2.2" />
          <!-- v* path -->
          <path :d="vPath2" fill="none" :stroke="colors.green" stroke-width="2.2" stroke-dasharray="6,3" />

          <!-- US reference line τ_f=0 -->
          <line :x1="xS2(0)" :y1="mg2.top" :x2="xS2(0)" :y2="SVG2_H-mg2.bottom"
            :stroke="colors.cyan" stroke-width="1.5" stroke-dasharray="4,3" opacity="0.8" />
          <text :x="xS2(0)+4" :y="mg2.top+12" :fill="colors.cyan" font-size="10">US</text>

          <!-- Europe reference line τ_f=2 -->
          <line :x1="xS2(2)" :y1="mg2.top" :x2="xS2(2)" :y2="SVG2_H-mg2.bottom"
            :stroke="colors.yellow" stroke-width="1.5" stroke-dasharray="4,3" opacity="0.8" />
          <text :x="xS2(2)+4" :y="mg2.top+12" :fill="colors.yellow" font-size="10">Europe</text>

          <!-- Current τ_f marker -->
          <line :x1="xS2(tauF)" :y1="mg2.top" :x2="xS2(tauF)" :y2="SVG2_H-mg2.bottom"
            :stroke="colors.accent" stroke-width="2" opacity="0.7" />

          <!-- u current dot -->
          <circle :cx="xS2(tauF)" :cy="yS2u(eqCur.u)" r="5" :fill="colors.blue" stroke="#1a1815" stroke-width="1" />
          <!-- v current dot -->
          <circle :cx="xS2(tauF)" :cy="yS2v(eqCur.v)" r="5" :fill="colors.green" stroke="#1a1815" stroke-width="1" />

          <!-- Axes -->
          <line :x1="mg2.left" :y1="SVG2_H-mg2.bottom" :x2="SVG2_W-mg2.right" :y2="SVG2_H-mg2.bottom"
            stroke="#555" stroke-width="1" />
          <line :x1="mg2.left" :y1="mg2.top" :x2="mg2.left" :y2="SVG2_H-mg2.bottom"
            stroke="#555" stroke-width="1" />

          <text v-for="t in xTicks2" :key="'x2l'+t.v"
            :x="t.x" :y="t.y+14" text-anchor="middle" :fill="colors.muted" font-size="10">{{ t.v }}</text>

          <!-- Legend -->
          <line :x1="SVG2_W-110" :y1="mg2.top+10" :x2="SVG2_W-90" :y2="mg2.top+10"
            :stroke="colors.blue" stroke-width="2" />
          <text :x="SVG2_W-86" :y="mg2.top+14" :fill="colors.blue" font-size="10">u* (unemployment)</text>
          <line :x1="SVG2_W-110" :y1="mg2.top+26" :x2="SVG2_W-90" :y2="mg2.top+26"
            :stroke="colors.green" stroke-width="2" stroke-dasharray="5,2" />
          <text :x="SVG2_W-86" :y="mg2.top+30" :fill="colors.green" font-size="10">v* (vacancies)</text>

          <!-- Axis label -->
          <text :x="(mg2.left+SVG2_W-mg2.right)/2" :y="SVG2_H-4"
            text-anchor="middle" :fill="colors.muted" font-size="11">τ_f (firing cost)</text>
        </svg>
      </div>

      <div class="eq-row">
        <EquationCard
          label="Nash wage (baseline)"
          :latex="eqNashWage"
          tag="Nash wage"
          color="cyan"
          description="Firing cost τ_f shifts the worker's threat point — raising wages and reducing vacancies (European labour market)."
          purpose="Gives the wage-setting curve: the Nash-bargained wage as a function of tightness, which combines with free entry to pin down θ*."
          intuition="This is L&amp;S (29.3.13) written as w = b + β(y − b + kθ): the worker is compensated for forgone non-market income b and receives a share β of output in excess of b plus the average hiring cost per unemployed worker kθ. A tighter market raises the worker's outside option, so the wage rises with θ. A layoff tax that lowers the firm's threat point (Saint-Paul's specification in §29.7.3) raises the worker's effective share, pushing wages up and vacancies down."
          notation="w — wage; \beta — worker bargaining power (φ in the book); y — match productivity; k — vacancy posting cost per period (c in the book); \theta — market tightness; b — flow value of unemployment (z in the book)"
        />
        <EquationCard
          label="Free entry (job creation, 29.3.6)"
          :latex="eqFreeEntry"
          tag="29.3.6"
          description="With firing cost: the firm's expected profit must cover the expected firing cost as well as the vacancy cost."
          purpose="Gives the job-creation curve: firms post vacancies until the expected value of a filled job just covers the cost of posting."
          intuition="This is L&amp;S (29.3.6), w = y − (r + s)c/q(θ), rearranged. A vacancy costs k per period and takes 1/q(θ) periods to fill on average, so expected hiring cost is k/q(θ); the filled job earns flow profit y − w and is lost at rate s, so its value is (y − w)/(r + s). Free entry equates the two. As more firms enter, θ rises and q(θ) falls, raising hiring costs until entry stops. In the chart the firing cost enters through a higher effective posting cost k + τ_f·s and a lower separation rate, so fewer vacancies are posted at every θ and θ* falls — vacancies drop while lower separations partly offset the rise in unemployment, the ambiguity L&amp;S stress for layoff taxes."
          notation="y — match productivity; w — wage; q(\theta) — vacancy-filling rate; r — interest rate; s — separation rate; k — vacancy posting cost per period (c in the book)"
        />
      </div>
    </section>

  <EquationDrawer :chapter="29" />

  </div>
</template>

<style scoped>
.ch29-wrap {
  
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
.controls-col { display: flex; flex-direction: column; gap: 10px; min-width: 260px; }

.stat-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 8px;
  margin-top: 4px;
}
.stat-card {
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 8px 10px;
  display: flex;
  flex-direction: column;
  gap: 2px;
}
.stat-label { font-size: 10px; color: var(--muted); }
.stat-value { font-size: 15px; font-weight: 600; font-family: var(--font-mono); }

.regime-compare { display: flex; gap: 10px; flex-wrap: wrap; }
.regime-col {
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 10px 12px;
  display: flex;
  flex-direction: column;
  gap: 4px;
  min-width: 110px;
}
.regime-tag { font-size: 11px; font-weight: 700; margin-bottom: 2px; }
.regime-stat { font-size: 12px; color: var(--muted); font-family: var(--font-mono); }
</style>