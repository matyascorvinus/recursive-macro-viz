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
import PlotXY, { type PlotSeries } from '@/components/PlotXY.vue'
import WorkedExample, { type ExampleStep } from '@/components/WorkedExample.vue'
import ExerciseCard from '@/components/ExerciseCard.vue'
import { fmt } from '@/composables/useMath'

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

// ═══════════════════════════════════════════════════════════════
// SECTION 3: EFFICIENCY, LAYOFF TAXES AND MONEY (§29.3.2, §29.7.1, §29.8.2)
// (a) Hosios: θ(φ) from the job-creation condition (29.3.14); the planner's θ solves the same
//     equation with φ = α (29.3.19). In this file η plays the role of the book's α.
// (b) Employment lotteries with layoff taxes, p ~ U[0, 1], p0 = 1, u = ln c (29.7.5, 29.7.11–29.7.15):
//     p̄(τ) = 1 − (1 − βξ)τ,  w(τ) = 1 − β(1 − ξ)τ[1 − (1 − βξ)τ/2],
//     average productivity X(p̄) = p̄ + (1 − p̄²)/2,  employment N = w/(A X),  so N(τ)/N(0) = w/X
// (c) Kiyotaki–Wright welfare (29.8.6): W ∝ (1 − M̄)x[M̄ + (1 − M̄)x], maximised at M̄ = (1/2 − x)/(1 − x)
// ═══════════════════════════════════════════════════════════════

const hosiosSeries = computed((): PlotSeries[] => {
  const th: [number, number][] = []
  for (let i = 0; i <= 80; i++) {
    const phi = 0.05 + 0.9 * i / 80
    th.push([phi, 100 * equilibrium(y.value, k.value, b.value, phi, mu.value, eta.value, s.value, r.value).u])
  }
  return [{ name: 'u(φ) (%)', points: th, color: colors.accent }]
})
const eqEff = computed(() => equilibrium(y.value, k.value, b.value, eta.value, mu.value, eta.value, s.value, r.value))

const loBeta = ref(0.95)   // β
const loXi   = ref(0.9)    // ξ: probability that productivity p stays the same next period
const loTau  = ref(1.0)    // τ: layoff tax (used by the stats and worked example)

const loTauMax = computed(() => 1 / (1 - loBeta.value * loXi.value))   // p̄ hits 0
function layoffOutcome(tau: number, beta0: number, xi: number) {
  const pbar = 1 - (1 - beta0 * xi) * tau
  const w = 1 - beta0 * (1 - xi) * tau * (1 - (1 - beta0 * xi) * tau / 2)
  const X = pbar + (1 - pbar * pbar) / 2
  return { pbar, w, X, emp: w / X }
}
const loNow = computed(() => layoffOutcome(Math.min(loTau.value, loTauMax.value), loBeta.value, loXi.value))
const layoffSeries = computed((): PlotSeries[] => {
  const P: [number, number][] = [], W: [number, number][] = [], X: [number, number][] = [], N: [number, number][] = []
  const tMax = loTauMax.value
  for (let i = 0; i <= 100; i++) {
    const t = tMax * i / 100, o = layoffOutcome(t, loBeta.value, loXi.value)
    P.push([t, o.pbar]); W.push([t, o.w]); X.push([t, o.X]); N.push([t, o.emp])
  }
  return [
    { name: 'layoff threshold p̄(τ)', points: P, color: colors.magenta },
    { name: 'wage w(τ)', points: W, color: colors.yellow },
    { name: 'avg productivity X(τ)', points: X, color: colors.cyan },
    { name: 'employment N(τ)/N(0)', points: N, color: colors.green, width: 3 },
  ]
})

const kwX = ref(0.2)   // x: probability that a randomly met agent's good is one you want
const kwMstar = computed(() => kwX.value < 0.5 ? (0.5 - kwX.value) / (1 - kwX.value) : 0)
const kwW = (M: number, x: number) => (1 - M) * x * (M + (1 - M) * x)
const kwSeries = computed((): PlotSeries[] => {
  const pts: [number, number][] = []
  for (let i = 0; i <= 100; i++) { const M = i / 100; pts.push([M, kwW(M, kwX.value)]) }
  return [{ name: 'W(M̄) / [θ(U − ε)/(1 − β)]', points: pts, color: colors.accent }]
})

// ── Worked example 1: the steady state of §29.3.1 with the Section 1 parameters
const dmpSteps = computed((): ExampleStep[] => {
  const e = eq.value, A = mu.value, al = eta.value, phi = beta.value
  const q = qTheta(e.theta, A, al)
  const surplus = (r.value + s.value) * k.value / q
  const eff = eqEff.value
  return [
    { title: 'Job creation (29.3.14)', text: `Free entry and Nash bargaining combine into one equation in $\\theta$ alone, with $q(\\theta) = A\\theta^{-\\alpha}$, $A = ${fmt(A, 2)}$, $\\alpha = ${fmt(al, 2)}$:`, latex: `${fmt(y.value - b.value, 2)} = \\frac{${fmt(r.value + s.value, 3)} + ${fmt(phi, 2)}\\,\\theta q(\\theta)}{${fmt(1 - phi, 2)}\\,q(\\theta)}\\times ${fmt(k.value, 2)}`, result: `\\theta = ${fmt(e.theta, 4)}` },
    { title: 'Matching probabilities', latex: `q(\\theta) = ${fmt(A, 2)}\\times ${fmt(e.theta, 4)}^{-${fmt(al, 2)}} = ${fmt(q, 4)}, \\qquad \\theta q(\\theta) = ${fmt(e.f, 4)}` },
    { title: 'Unemployment (29.3.2)', latex: `u = \\frac{s}{s + \\theta q(\\theta)} = \\frac{${fmt(s.value, 3)}}{${fmt(s.value, 3)} + ${fmt(e.f, 4)}} = ${fmt(e.u, 4)}` },
    { title: 'Wage (29.3.13) and check (29.3.6)', latex: `w = z + \\phi(y - z + \\theta c) = ${fmt(e.w, 4)}, \\qquad y - \\frac{r+s}{q(\\theta)}c = ${fmt(y.value - surplus, 4)}` },
    { title: 'Size of the match surplus (29.3.21)', text: `The firm’s per-period surplus $\\epsilon = (r+s)c/q(\\theta) = ${fmt(surplus, 4)}$ is only ${fmt(100 * surplus / y.value, 1)}% of output. A small surplus makes $\\theta$ very sensitive to $y$, the point of §29.3.3.` },
    { title: 'Efficiency (29.3.19)', text: `The planner’s condition is (29.3.14) with $\\phi$ replaced by $\\alpha$. At $\\phi = \\alpha = ${fmt(al, 2)}$, $\\theta^{eff} = ${fmt(eff.theta, 4)}$ and $u^{eff} = ${fmt(100 * eff.u, 2)}\\%$. ${Math.abs(phi - al) < 1e-9 ? 'The equilibrium is efficient.' : phi > al ? 'Workers’ share exceeds $\\alpha$, so there are too few vacancies and too much unemployment.' : 'Workers’ share is below $\\alpha$, so firms post too many vacancies.'}` },
  ]
})

// ── Worked example 2: layoff taxes in the lottery model (29.7.5, 29.7.15)
const layoffSteps = computed((): ExampleStep[] => {
  const bb = loBeta.value, xi = loXi.value, t = Math.min(loTau.value, loTauMax.value), o = loNow.value
  return [
    { title: 'Firing threshold (29.7.5)', text: 'A firm fires when $V(p) = (p - p_0)/(1 - \\beta\\xi)$ falls below $-\\tau$. With $p_0 = 1$:', latex: `\\bar p = 1 - (1 - \\beta\\xi)\\tau = 1 - ${fmt(1 - bb * xi, 4)}\\times ${fmt(t, 2)} = ${fmt(o.pbar, 4)}` },
    { title: 'Wage (29.7.15)', text: 'Free entry makes a new job worth zero, so the wage absorbs the expected future layoff costs:', latex: `w = 1 - \\beta(1-\\xi)\\tau\\Bigl[1 - \\frac{(1-\\beta\\xi)\\tau}{2}\\Bigr] = 1 - ${fmt(bb * (1 - xi) * t, 4)}\\times ${fmt(1 - (1 - bb * xi) * t / 2, 4)} = ${fmt(o.w, 4)}` },
    { title: 'Output per worker (29.7.11)', text: 'With $G$ uniform on $[0, 1]$, the bracket in (29.7.11) is', latex: `X = \\bar p + \\int_{\\bar p}^{1} p\\,dp = ${fmt(o.pbar, 4)} + \\frac{1 - ${fmt(o.pbar, 4)}^2}{2} = ${fmt(o.X, 4)}` },
    { title: 'Employment (29.7.12)', text: 'With $u = \\ln c$, households choose $c = w/A$; consumption equals output $NX$, so $N = w/(AX)$:', latex: `\\frac{N(\\tau)}{N(0)} = \\frac{w}{X} = \\frac{${fmt(o.w, 4)}}{${fmt(o.X, 4)}}`, result: `N(\\tau)/N(0) = ${fmt(o.emp, 4)}` },
  ]
})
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
          notation="w — Nash wage; y — output per match; φ — worker bargaining share; U — worker value of unemployment; r — interest rate, with β = 1/(1 + r)"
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
          intuition="A matched worker earns w this period. Next period, with probability s the match ends and she is unemployed (value U); with probability 1 − s she is still employed (value E). Future values are discounted by β = 1/(1 + r). This recursive equation, combined with the free-entry condition, determines equilibrium wages and unemployment."
          notation="E — worker value of employment; w — wage; \beta — discount factor, 1/(1+r); s — separation probability; U — value of unemployment"
        />
        <EquationCard label="Unemployment value (29.3.8)" :latex="eqUnempValue" tag="29.3.8" color="magenta" description="Worker value of unemployment: flow benefit z plus probability of finding a job."
          purpose="The Bellman equation for an unemployed worker: flow value of unemployment plus option value of job search."
          intuition="Unemployment yields z (home production, leisure, benefits) plus the expected gain from finding a job. The job-finding probability θq(θ) rises with market tightness θ, so in tight labor markets unemployment spells are short and U is high."
          notation="U — value of unemployment; z — flow value of non-employment; \beta — discount factor; \theta — market tightness; \theta q(\theta) — job-finding probability; E — employment value"
        />
        <EquationCard label="Nash bargaining (29.3.10)" :latex="eqNashBarg" tag="29.3.10" description="Match surplus is split: worker gets φS, firm gets (1−φ)S."
          purpose="States how the match surplus is split between worker and firm according to Nash bargaining."
          intuition="Total match surplus is S = J + E − U (firm value plus worker gain from employment). Nash bargaining gives the worker fraction φ and the firm fraction (1-φ). The Hosios condition ensures the decentralized equilibrium is efficient: φ = α (the matching elasticity)."
          notation="φ — worker bargaining power; S — total match surplus; J — firm surplus; E-U — worker surplus; α — matching function elasticity"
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

    <!-- ══ Section 3: Efficiency, layoff taxes and money (NEW) ══════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Efficiency, Layoff Taxes and Money in Search Models <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        Three results from later in the chapter. Left: equilibrium unemployment as a function of workers' bargaining share φ, computed from tightness θ(φ),
        using the Section 1 parameters (η here is the book's α). The planner's condition (29.3.19) is the job-creation
        condition (29.3.14) with φ replaced by α, so the efficient point is φ = α (Hosios). Middle: Ljungqvist's
        employment-lottery model with layoff taxes (§29.7.1), with productivity p uniform on [0, 1], new jobs at
        p<sub>0</sub> = 1, and u = ln c. Right: welfare in the Kiyotaki–Wright model as a function of the fraction M̄ of agents
        holding money (29.8.6).
      </p>
      <div class="eq-grid">
        <EquationCard :latex="'y - z = \\frac{r + s + \\alpha\\theta q(\\theta)}{(1-\\alpha)q(\\theta)}\\,c'"
          label="Planner's job creation (29.3.19)" tag="29.3.19" :color="colors.green"
          purpose="Gives the tightness a planner would choose; compare it with the equilibrium condition (29.3.14), which has φ in place of α."
          intuition="An extra vacancy raises the chance that unemployed workers find jobs but lowers the chance that other vacancies are filled. The planner weighs both effects using the matching elasticity α. In equilibrium the wage gives workers the share φ of the surplus. If φ = α, firms’ private gain from posting a vacancy equals its social value (the Hosios condition). If φ > α, wages are too high and there are too few vacancies."
          notation="y — output per match; z — value of not working; c — cost of a vacancy per period; q(\theta) — vacancy-filling probability; \alpha — elasticity of matches with respect to unemployment; \phi — worker bargaining share" />
        <EquationCard :latex="'\\bar p = p_0 - (1-\\beta\\xi)\\tau, \\qquad w(\\tau) = 1 - \\beta(1-\\xi)\\tau\\Bigl[1 - \\frac{(1-\\beta\\xi)\\tau}{2}\\Bigr]'"
          label="Layoff threshold and wage (29.7.5, 29.7.15)" tag="29.7.15" :color="colors.magenta"
          purpose="Shows how a layoff tax τ changes which jobs are destroyed and what wage firms can pay under free entry."
          intuition="A firm keeps a job as long as its value (p − p₀)/(1 − βξ) is above −τ, so a higher tax lowers the firing threshold p̄: fewer layoffs, and more low-productivity jobs survive. A new job must break even, so the expected future layoff costs come out of the wage. The second formula uses G uniform on [0, 1] and p₀ = 1."
          notation="p — job productivity; \bar p — layoff threshold; p_0 — productivity of a new job; \xi — probability that p stays unchanged; \tau — layoff tax; \beta — discount factor; w — wage" />
        <EquationCard :latex="'W = \\frac{\\theta(1-\\bar M)x(U-\\epsilon)}{1-\\beta}\\bigl[\\bar M + (1-\\bar M)x\\bigr]'"
          label="Welfare with fiat money (29.8.6)" tag="29.8.6" :color="colors.accent"
          purpose="Average lifetime utility in the Kiyotaki–Wright economy when a fraction M̄ of agents holds money instead of a commodity."
          intuition="Only commodity holders can produce and consume, which accounts for the factor 1 − M̄. A commodity holder trades if the partner holds money (probability M̄) or has a good she wants (probability (1 − M̄)x). More money makes trade easier but leaves fewer producers. By (29.8.7) welfare peaks where M̄ + (1 − M̄)x = 1/2, so money helps only when x < 1/2."
          notation="\bar M — fraction of agents holding money; x — probability that a partner's good is one you want; \theta — meeting probability; U - \epsilon — net gain from consumption; \beta — discount factor" />
      </div>
      <div class="s1-layout">
        <div class="controls-col">
          <SliderControl v-model="loBeta" :min="0.8" :max="0.99" :step="0.01" label="\beta \text{ (lottery model)}" :decimals="2" />
          <SliderControl v-model="loXi" :min="0.3" :max="0.98" :step="0.01" label="\xi \text{ (persistence of } p)" :decimals="2" />
          <SliderControl v-model="loTau" :min="0" :max="5" :step="0.05" label="\tau \text{ (layoff tax)}" :decimals="2" />
          <SliderControl v-model="kwX" :min="0.02" :max="0.9" :step="0.01" label="x \text{ (KW coincidence)}" :decimals="2" />
        </div>
        <div class="stat-grid stat-grid-3">
          <div class="stat-card"><span class="stat-label">θ at current φ</span><span class="stat-value" :style="{ color: colors.cyan }">{{ fmt(eq.theta, 3) }}</span></div>
          <div class="stat-card"><span class="stat-label">efficient θ (φ = η)</span><span class="stat-value" :style="{ color: colors.green }">{{ fmt(eqEff.theta, 3) }}</span></div>
          <div class="stat-card"><span class="stat-label">u vs efficient u</span><span class="stat-value" :style="{ color: colors.accent }">{{ fmt(100 * eq.u, 2) }}% / {{ fmt(100 * eqEff.u, 2) }}%</span></div>
          <div class="stat-card"><span class="stat-label">p̄(τ), w(τ)</span><span class="stat-value" :style="{ color: colors.magenta }">{{ fmt(loNow.pbar, 3) }}, {{ fmt(loNow.w, 3) }}</span></div>
          <div class="stat-card"><span class="stat-label">employment N(τ)/N(0)</span><span class="stat-value" :style="{ color: colors.green }">{{ fmt(loNow.emp, 4) }}</span></div>
          <div class="stat-card"><span class="stat-label">KW optimal M̄*</span><span class="stat-value" :style="{ color: colors.yellow }">{{ fmt(kwMstar, 3) }}</span></div>
        </div>
      </div>
      <div class="three-charts">
        <PlotXY :series="hosiosSeries"
          :vlines="[{ value: eta, label: 'α', color: colors.green, dashed: true }, { value: beta, label: 'φ', color: colors.muted }]"
          :markers="[{ x: eta, y: 100 * eqEff.u, label: 'efficient', color: colors.green }]"
          :x-domain="[0.05, 0.95]" x-label="worker bargaining share φ" y-label="unemployment u (%)" title="Hosios: unemployment vs φ (29.3.14, 29.3.2)" legend="none" />
        <PlotXY :series="layoffSeries" :vlines="loTau <= loTauMax ? [{ value: loTau, label: 'τ', color: colors.muted, dashed: true }] : []"
          :x-domain="[0, loTauMax]" :y-domain="[0, 1.4]" x-label="layoff tax τ" y-label="level (τ = 0 → 1)" title="Layoff taxes in the lottery model (§29.7.1)" legend="bottom-left" />
        <PlotXY :series="kwSeries" :markers="[{ x: kwMstar, y: kwW(kwMstar, kwX), label: 'M̄*', color: colors.yellow }]"
          :x-domain="[0, 1]" x-label="fraction holding money M̄" y-label="scaled welfare" title="Kiyotaki–Wright welfare (29.8.6)" legend="none" />
      </div>
      <p class="section-desc">
        In the middle chart a moderate layoff tax lowers both the wage and employment: fewer layoffs keep low-productivity jobs
        alive, and the expected tax is passed on to workers. For taxes close to the level where nobody is laid off
        (p̄ = 0), employment rises again in this example, because the wage falls more slowly than output per worker.
      </p>
    </section>

    <!-- WORKED EXAMPLES -->
    <section class="viz-section">
      <h2 class="section-title">Worked Examples</h2>
      <WorkedExample title="Steady state of the matching model" reference="§29.3.1–29.3.3"
        problem="Use the parameters set by the Section 1 sliders ($\mu$ is the book's $A$, $\eta$ its $\alpha$, $b$ its $z$, $k$ its $c$, $\beta$ its $\phi$). Solve the job-creation condition for $\theta$, then compute unemployment, the wage and the match surplus, and compare with the efficient allocation."
        :steps="dmpSteps"
        conclusion="Everything follows from one equation in $\theta$. Unemployment comes from the flow balance (29.3.2), the wage from (29.3.13), and the welfare comparison from replacing $\phi$ by $\alpha$." />
      <WorkedExample title="A layoff tax in the lottery model" reference="§29.7.1"
        problem="Productivity $p$ is uniform on $[0, 1]$, new jobs start at $p_0 = 1$, and $p$ is redrawn with probability $1-\xi$ each period. Using $\beta$, $\xi$ and $\tau$ from the sliders in the section above, compute the layoff threshold, the wage, output per worker and employment relative to $\tau = 0$."
        :steps="layoffSteps"
        conclusion="The layoff tax works through two channels: it lowers the wage (the expected tax is paid by workers) and it lowers average productivity (bad jobs are kept). Employment depends on the ratio of the two." />
    </section>

    <!-- EXERCISES -->
    <section class="viz-section">
      <h2 class="section-title">Exercises</h2>
      <ExerciseCard number="29.A" title="Steady-state unemployment" difficulty="easy" reference="eq. 29.3.2"
        prompt="The separation probability is $s = 0.03$ and the job-finding probability is $\theta q(\theta) = 0.45$. What is the steady-state unemployment rate?"
        :answer="0.03 / 0.48" answer-label="$u =$"
        :hints="['Inflows $s(1-u)$ equal outflows $\\theta q(\\theta) u$.']"
        :solution="['$u = s/(s + \\theta q(\\theta)) = 0.03/0.48 = 0.0625$, i.e. $6.25\\%$.']" />
      <ExerciseCard number="29.B" title="Nash wage" difficulty="easy" reference="eq. 29.3.13"
        prompt="With $z = 0.4$, $y = 1$, $\phi = 0.5$, vacancy cost $c = 0.3$ and tightness $\theta = 0.8$, compute the wage $w = z + \phi(y - z + \theta c)$."
        :answer="0.82" answer-label="$w =$"
        :hints="['$\\theta c = 0.24$ is the average hiring cost per unemployed worker, which the worker shares in.']"
        :solution="['$y - z + \\theta c = 0.6 + 0.24 = 0.84$.', '$w = 0.4 + 0.5 \\times 0.84 = 0.82$.']" />
      <ExerciseCard number="29.C" title="Solving for tightness" difficulty="hard" reference="eq. 29.3.14"
        prompt="Let $q(\theta) = 0.3\,\theta^{-1/2}$ (so $A = 0.3$, $\alpha = 1/2$), $\phi = 0.5$, $y - z = 0.6$, $c = 0.2$ and $r + s = 0.05$. Solve (29.3.14) for $\theta$."
        :answer="Math.pow((-1 + Math.sqrt(109)) / 6, 2)" answer-label="$\theta =$"
        :hints="['Let $x = \\theta^{1/2}$, so $q = 0.3/x$ and $\\theta q = 0.3x$.', 'Multiply (29.3.14) through by $(1-\\phi)q$: $0.5 \\cdot 0.6 \\cdot 0.3/x = (0.05 + 0.15x)\\,0.2$.']"
        :solution="['The equation becomes $0.09/x = 0.01 + 0.03x$, i.e. $3x^2 + x - 9 = 0$.', '$x = (-1 + \\sqrt{109})/6 = 1.5734$, so $\\theta = x^2 = 2.4755$.', 'Then $q(\\theta) = 0.1907$ and the job-finding probability is $\\theta q(\\theta) = 0.472$.']" />
      <ExerciseCard number="29.D" title="The Hosios condition" difficulty="medium" reference="eqs. 29.3.14, 29.3.19"
        prompt="The matching function has elasticity $\alpha = 0.5$ with respect to unemployment, and workers' bargaining share is $\phi = 0.7$. Compared with the efficient allocation, the equilibrium has"
        :choices="['too many vacancies and too little unemployment', 'too few vacancies and too much unemployment', 'the efficient allocation, because wages are set by Nash bargaining', 'efficient vacancies but too much unemployment']"
        :correct-choice="1"
        :hints="['The right side of (29.3.14) increases in $\\phi$ for a given $\\theta$. What must happen to $\\theta$ to restore equality?']"
        :solution="['For given $\\theta$, the right side of (29.3.14) increases in $\\phi$. To keep it equal to $y - z$, $\\theta$ must fall, because the right side increases in $\\theta$.', 'The planner’s condition (29.3.19) is the same equation with $\\phi = \\alpha = 0.5$. With $\\phi = 0.7 > \\alpha$ the equilibrium $\\theta$ is below the efficient one: too few vacancies and, by (29.3.2), too much unemployment.']" />
      <ExerciseCard number="29.E" title="Wage under a layoff tax" difficulty="medium" reference="eq. 29.7.15"
        prompt="In the lottery model of §29.7.1 ($p$ uniform on $[0,1]$, $p_0 = 1$), let $\beta = 0.95$, $\xi = 0.9$ and $\tau = 1$. Compute the wage $w(\tau)$."
        :answer="1 - 0.95 * 0.1 * (1 - 0.145 / 2)" answer-label="$w =$"
        :hints="['$1 - \\beta\\xi = 0.145$ and $\\beta(1-\\xi) = 0.095$.']"
        :solution="['$1 - (1-\\beta\\xi)\\tau/2 = 1 - 0.0725 = 0.9275$.', '$w = 1 - 0.095 \\times 0.9275 = 0.9119$. The layoff threshold is $\\bar p = 1 - 0.145 = 0.855$.']" />
      <ExerciseCard number="29.F" title="How much money is optimal?" difficulty="medium" reference="eqs. 29.8.6–29.8.7"
        prompt="In the Kiyotaki–Wright model the probability that a partner's commodity is one you want is $x = 0.2$. What fraction $\bar M$ of agents holding money maximises welfare (29.8.6)?"
        :answer="0.375" answer-label="$\bar M^* =$"
        :hints="['Set (29.8.7) to zero: $\\bar M + (1-\\bar M)x = 1/2$.']"
        :solution="['$\\bar M + 0.2(1 - \\bar M) = 0.5$ gives $0.8\\bar M = 0.3$, so $\\bar M^* = 0.375$.', 'The second derivative (29.8.8) is negative, so this is a maximum. If $x \\ge 1/2$ the derivative is negative at $\\bar M = 0$ and the best fraction is zero: barter works well enough without money.']" />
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
.section-badge { font-size: 11px; font-weight: 600; background: #1a3a2a; color: #4ade80; padding: 2px 8px; border-radius: 4px; letter-spacing: .04em; vertical-align: middle; margin-left: 8px; }
.stat-grid-3 { grid-template-columns: repeat(3, 1fr); flex: 1 1 380px; align-self: flex-start; }
.three-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(320px, 1fr)); gap: 20px; margin: 12px 0; }
.viz-section :deep(.worked), .viz-section :deep(.exercise) { margin-bottom: 1rem; }
</style>