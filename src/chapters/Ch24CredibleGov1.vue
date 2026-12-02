<script setup lang="ts">
// Chapter 24: Credible Government Policies I
// APS apparatus, B(W) operator, SPE value set, grim trigger
import { ref, computed, watch, onUnmounted } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import StepAnimator from '@/components/StepAnimator.vue'
import { colors } from '@/theme/anthropic'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import PlotXY, { type PlotSeries, type PlotMarker } from '@/components/PlotXY.vue'
import WorkedExample, { type ExampleStep } from '@/components/WorkedExample.vue'
import ExerciseCard from '@/components/ExerciseCard.vue'
import { fmt } from '@/composables/useMath'

// ── Parameters ────────────────────────────────────────────────────────────────
const beta = ref(0.85)
const lam  = ref(2.5)   // λ: output weight (Barro-Gordon)
const kk   = ref(0.4)   // k: output-target wedge

// ── Barro-Gordon repeated game payoffs (welfare = -loss) ─────────────────────
// u_C: Ramsey outcome (π=0, π_e=0)  → loss = λk²/2
// u_D: one-shot deviation (π=λk/(1+λ), π_e=0) → loss = λk²/[2(1+λ)]
// u_N: Nash outcome (π=λk) → loss = (λ²+λ)k²/2
const uC = computed(() => -lam.value * kk.value ** 2 / 2)
const uD = computed(() => -lam.value * kk.value ** 2 / (2 * (1 + lam.value)))
const uN = computed(() => -(lam.value ** 2 + lam.value) * kk.value ** 2 / 2)

// Analytical credibility threshold: β̲ = 1/(λ+2)
const betaThresh = computed(() => 1 / (lam.value + 2))
const credible   = computed(() => beta.value >= betaThresh.value)

// ONE value convention throughout: the book's (1−δ)-normalised values (24.5.1),
// V = (1−β) Σ β^t r_t, so an outcome repeated forever is worth its per-period
// payoff. Hence repeated Ramsey = u_C, repeated Nash = u_N (= v^N), and u_D is
// the largest one-period payoff, an upper bound on every value.
const vCoop = computed(() => uC.value)   // value of repeated Ramsey
const vNash = computed(() => uN.value)   // value of repeated Nash (Nash-reversion punishment v^N)
const vDev  = computed(() => uD.value)   // one-period deviation payoff: initial upper bound v̄_0

// Minimum continuation w that satisfies IC under Nash-reversion punishment v^N
// IC: (1-β)u_C + β·w ≥ (1-β)u_D + β·v^N  → w ≥ w_min
const wMin = computed(() =>
  (1 - beta.value) * (uD.value - uC.value) / beta.value + vNash.value)

// Welfare stats
const perPeriodGain = computed(() => uC.value - uN.value)          // cooperation premium per period

// ── Section 1: Credibility Landscape (λ-β plane) ─────────────────────────────
const LAM_MAX = 6
const S1W = 360, S1H = 320
const mg1 = { top: 20, right: 20, bottom: 44, left: 52 }

const xS1 = computed(() => d3.scaleLinear([0.5, LAM_MAX], [mg1.left, S1W - mg1.right]))
const yS1 = computed(() => d3.scaleLinear([0, 1], [S1H - mg1.bottom, mg1.top]))

// Credibility frontier: β̲(λ) = 1/(λ+2)
const frontierPts = computed(() =>
  d3.range(0.5, LAM_MAX + 0.01, 0.05).map(l => [xS1.value(l), yS1.value(1 / (l + 2))]))

const frontierPath = computed(() =>
  frontierPts.value.map((p, i) => `${i === 0 ? 'M' : 'L'}${p[0].toFixed(1)},${p[1].toFixed(1)}`).join(' '))

// Shaded credible region (above frontier)
const credibleShade = computed(() => {
  const top = yS1.value(1)
  return `M${xS1.value(0.5)},${top} ` +
    frontierPts.value.map(p => `L${p[0].toFixed(1)},${p[1].toFixed(1)}`).join(' ') +
    ` L${xS1.value(LAM_MAX)},${top} Z`
})

// Hatched Nash-only region (below frontier)
const nashShade = computed(() => {
  const bot = yS1.value(0)
  return `M${xS1.value(0.5)},${bot} ` +
    frontierPts.value.map(p => `L${p[0].toFixed(1)},${p[1].toFixed(1)}`).join(' ') +
    ` L${xS1.value(LAM_MAX)},${bot} Z`
})

const curX1 = computed(() => xS1.value(lam.value))
const curY1 = computed(() => yS1.value(beta.value))

const xTicks1 = computed(() =>
  d3.ticks(0.5, LAM_MAX, 6).map(v => ({ v, x: xS1.value(v), y: S1H - mg1.bottom })))
const yTicks1 = computed(() =>
  d3.ticks(0, 1, 6).map(v => ({ v: v.toFixed(2), x: mg1.left, y: yS1.value(v) })))

// SPE interval bar (right-side indicator)
const SPE_BAR_H = 240
const sVmin = computed(() => vNash.value)
const sVmax = computed(() => vDev.value)
const normV  = (v: number) => (v - sVmin.value) / (sVmax.value - sVmin.value + 1e-9)
const barY = (norm: number) => S1H - mg1.bottom - norm * SPE_BAR_H

const barCoopY  = computed(() => barY(normV(vCoop.value)))
const barNashY  = computed(() => barY(normV(vNash.value)))
const barTopY   = computed(() => credible.value ? barCoopY.value : barNashY.value)
const barBotY   = computed(() => barNashY.value)
const barX = S1W + 40

// ── Section 2: B(W) Operator Iteration ───────────────────────────────────────
const APS_MAX = 200
const apsIter   = ref(0)
const apsRunning = ref(false)
let apsTimer: ReturnType<typeof setInterval> | null = null

// Upper bound of B(W) restricted to the two candidate actions (Ramsey or Nash),
// punishment fixed at v^N:
//   v̄_{n+1} = (1-β)u_C + β·v̄_n  if v̄_n ≥ w_min (Ramsey passes IC), else v^N.
// On the cooperative branch v̄_n − u_C = β^n (u_D − u_C) → 0, so the fixed point is u_C.
const apsPath = computed(() => {
  const b = beta.value, uc = uC.value, vN = vNash.value, wM = wMin.value
  const tol = 1e-6 * (vDev.value - vNash.value)   // scale-free stopping rule
  let vHi = vDev.value   // v̄_0 = u_D bounds every attainable value
  const path = [vHi]
  for (let i = 0; i < APS_MAX; i++) {
    const next = vHi >= wM
      ? (1 - b) * uc + b * vHi
      : vN
    path.push(next)
    if (Math.abs(next - path[path.length - 2]) < tol) break
    vHi = next
  }
  return path
})

const visAps = computed(() => apsPath.value.slice(0, apsIter.value + 1))

const apsState = computed<'idle' | 'playing' | 'paused' | 'done'>(() =>
  apsIter.value === 0 ? 'idle'
  : apsRunning.value ? 'playing'
  : apsIter.value >= apsPath.value.length - 1 ? 'done'
  : 'paused')

function apsStep(n = 1) {
  const last = apsPath.value.length - 1
  if (apsIter.value < last) apsIter.value = Math.min(last, apsIter.value + n)
  else stopAps()
}
function startAps() {
  if (apsRunning.value) return
  apsRunning.value = true
  // Patient governments need many iterations (β^n decays slowly); keep playback ≲ 80 ticks.
  apsTimer = setInterval(() => apsStep(Math.max(1, Math.ceil(apsPath.value.length / 80))), 160)
}
function stopAps() {
  apsRunning.value = false
  if (apsTimer) { clearInterval(apsTimer); apsTimer = null }
}
function resetAps() { stopAps(); apsIter.value = 0 }
watch([beta, lam, kk], resetAps)
onUnmounted(stopAps)

// APS chart SVG
const S2W = 520, S2H = 240
const mg2 = { top: 20, right: 30, bottom: 40, left: 64 }

const xS2 = computed(() => d3.scaleLinear([0, apsPath.value.length - 1], [mg2.left, S2W - mg2.right]))
const yExt2 = computed(() => {
  const lo = Math.min(vNash.value, ...apsPath.value)
  const hi = Math.max(vDev.value,  ...apsPath.value)
  const pad = (hi - lo) * 0.08
  return { lo: lo - pad, hi: hi + pad }
})
const yS2 = computed(() => d3.scaleLinear([yExt2.value.lo, yExt2.value.hi], [S2H - mg2.bottom, mg2.top]))

const apsSvgPath = computed(() => {
  if (!visAps.value.length) return ''
  return visAps.value.map((v, i) =>
    `${i === 0 ? 'M' : 'L'}${xS2.value(i).toFixed(1)},${yS2.value(v).toFixed(1)}`).join(' ')
})

const vCoopY2 = computed(() => yS2.value(vCoop.value))
const vNashY2 = computed(() => yS2.value(vNash.value))

const xTicks2 = computed(() =>
  d3.ticks(0, apsPath.value.length - 1, 8).map(v => ({ v: Math.round(v), x: xS2.value(v), y: S2H - mg2.bottom })))
const yTicks2 = computed(() =>
  d3.ticks(yExt2.value.lo, yExt2.value.hi, 5).map(v => ({ v: v.toFixed(2), x: mg2.left, y: yS2.value(v) })))

// w_min reference line (only drawn when it falls inside the chart's y-range)
const wMinY2 = computed(() =>
  wMin.value >= yExt2.value.lo && wMin.value <= yExt2.value.hi ? yS2.value(wMin.value) : null)

// Convergence status. Same units as the path: the cooperative branch never drops
// below w_min (it decreases monotonically toward u_C ≥ w_min), while a collapse lands
// on v^N < w_min. So "last ≥ w_min" identifies the branch even when β is close to 1
// and the geometric approach to u_C is still under way at APS_MAX.
const convergedTo = computed(() => {
  const last = apsPath.value[apsPath.value.length - 1]
  return last >= wMin.value ? 'V_coop' : 'V_Nash'
})

// Equations (all values (1−β)-normalised, as in the book's (24.5.1))
const eqBThresh = '\\beta_* = \\dfrac{u_D - u_C}{u_D - u_N} = \\dfrac{1}{\\lambda + 2}'
const eqBW      = 'B(W) = \\bigl\\{v : \\exists\\, a,\\, w\\in W\\text{ s.t. }v=(1-\\beta)u(a)+\\beta w,\\; \\mathrm{IC}\\bigr\\}'
const eqSPE     = '\\bar{v}^{\\,NR} = u_C\\ \\ (\\text{if } \\beta \\ge \\beta_*),\\qquad v^N = u_N'
const eqIC      = 'w \\geq v^N + \\frac{(1-\\beta)(u_D - u_C)}{\\beta} \\equiv w_{\\min}'
// Additional Ch24 equations from catalog
const eqRecurVal  = 'V_g(\\vec{x},\\vec{y}) = (1-\\delta)r(x_1,y_1)+\\delta V_g(\\{x_t\\}_{t=2}^{\\infty},\\{y_t\\}_{t=2}^{\\infty})'
const eqAdmiss    = '(1-\\delta)r(x,y)+\\delta w_1 \\geq (1-\\delta)r(x,q)+\\delta w_2, \\quad \\forall\\,q\\in Y'
const eqSPEIC     = '(1-\\delta)r(x_t,y_t)+\\delta V_g(\\sigma|_{(x_t,y_t,\\ldots)}) \\geq (1-\\delta)r(x_t,q)+\\delta V_g(\\sigma|_{(x_t,q,\\ldots)})'
const eqTrigger   = '\\hat{v} = (1-\\delta)r(\\hat{x},\\hat{y})+\\delta\\hat{v} \\geq (1-\\delta)r(\\hat{x},q)+\\delta v^N, \\quad \\forall q\\in Y'
const eqBGWelfare = 'r(x,y) = -\\tfrac{1}{2}(U^2+y^2) = -\\tfrac{1}{2}[(U^*-\\theta(y-x))^2+y^2]'
const eqVWorst    = '\\begin{aligned}\\underline{v} &= \\min_{y\\in Y,\\,v_1\\in V}\\bigl\\{(1-\\delta)\\,r[h(y),y]+\\delta v_1\\bigr\\}\\\\ \\text{s.t. } (1-\\delta)\\,r[h(y),y]+\\delta v_1 &\\geq (1-\\delta)\\,r\\{h(y),H[h(y)]\\}+\\delta\\,\\underline{v}\\end{aligned}'
const eqVBest     = '\\begin{aligned}\\bar{v} &= \\max_{y\\in Y}\\; r[h(y),y]\\\\ \\text{s.t. }\\; r[h(y),y] &\\geq (1-\\delta)\\,r\\{h(y),H[h(y)]\\}+\\delta\\,\\underline{v}\\end{aligned}'

// ═══════════════════════════════════════════════════════════════
// SECTION 3: KYDLAND–PRESCOTT ECONOMY — NASH REVERSION (§24.12, §24.16)
// r(x, y) = −½[(U* − θ(y − x))² + y²]; private sector h(y) = y; government best response H(x).
// Discount factor δ as in the book's chapter 24.
// ═══════════════════════════════════════════════════════════════

const kpU = ref(5)
const kpTheta = ref(1)
const kpDelta = ref(0.2)
const kpYsharp = ref(8)

function kpR(x: number, y: number, U: number, th: number): number { return -0.5 * ((U - th * (y - x)) ** 2 + y ** 2) }
function kpH(x: number, U: number, th: number): number { return th * (U + th * x) / (1 + th * th) }
// value of the one-period best response when the public expects x
function kpD(x: number, U: number, th: number): number { return kpR(x, kpH(x, U, th), U, th) }

function kpSolve(U: number, th: number, d: number) {
  const yN = th * U
  const vN = kpR(yN, yN, U, th)
  const vR = kpR(0, 0, U, th)
  const K = d / (1 - d) * (1 + th * th)
  const yb = Math.max(0, yN * (1 - K) / (1 + K))
  return { yN, vN, vR, yb, vb: kpR(yb, yb, U, th), dStar: 1 / (2 + th * th) }
}
const kp = computed(() => kpSolve(kpU.value, kpTheta.value, kpDelta.value))

const kpBRSeries = computed((): PlotSeries[] => {
  const U = kpU.value, th = kpTheta.value, xMax = 1.3 * th * U
  const pts: [number, number][] = []
  for (let i = 0; i <= 60; i++) { const x = xMax * i / 60; pts.push([x, kpH(x, U, th)]) }
  return [{ name: 'government best response H(x)', points: pts, color: colors.accent, width: 2.4 }]
})
const kpBRMarkers = computed((): PlotMarker[] => {
  const S = kp.value
  return [
    { x: S.yN, y: S.yN, label: 'Nash', color: colors.red, r: 5.5 },
    { x: 0, y: 0, label: 'Ramsey', color: colors.green, r: 5.5 },
    { x: S.yb, y: S.yb, label: 'y^b', color: colors.yellow, r: 5.5 },
  ]
})
const kpBRArrows = computed(() => {
  const S = kp.value
  const yDev = kpH(S.yb, kpU.value, kpTheta.value)
  return Math.abs(yDev - S.yb) > 1e-6 ? [{ x1: S.yb, y1: S.yb, x2: S.yb, y2: yDev, color: colors.yellow }] : []
})

// gain from deviating vs. discounted loss from Nash reversion along the diagonal x = y
const kpGLSeries = computed((): PlotSeries[] => {
  const U = kpU.value, th = kpTheta.value, d = kpDelta.value, S = kp.value
  const gain: [number, number][] = [], loss: [number, number][] = []
  for (let i = 0; i <= 80; i++) {
    const y = S.yN * i / 80
    gain.push([y, kpD(y, U, th) - kpR(y, y, U, th)])
    loss.push([y, d / (1 - d) * (kpR(y, y, U, th) - S.vN)])
  }
  return [
    { name: 'gain: r(y, H(y)) − r(y, y)', points: gain, color: colors.accent, width: 2.2 },
    { name: 'loss: δ/(1−δ)·(r(y, y) − v^N)', points: loss, color: colors.cyan, width: 2.2 },
  ]
})

// ── Worked example 1: Nash, Ramsey and the best Nash-reversion outcome
const kpWE1 = computed((): ExampleStep[] => {
  const U = kpU.value, th = kpTheta.value, d = kpDelta.value, S = kp.value
  const K = d / (1 - d) * (1 + th * th)
  return [
    { title: 'Best response', text: 'Maximise $r(x, y)$ over $y$ for given expected inflation $x$. The first-order condition $\\theta[U^* - \\theta(y - x)] = y$ gives', latex: `H(x) = \\frac{\\theta(U^* + \\theta x)}{1+\\theta^2} = \\frac{${fmt(th, 2)}(${fmt(U, 2)} + ${fmt(th, 2)}x)}{${fmt(1 + th * th, 3)}}` },
    { title: 'Nash equilibrium', text: 'Rational expectations impose $x = y$, and the government plays $y = H(x)$. Solving $y = H(y)$:', latex: `y^N = \\theta U^* = ${fmt(S.yN, 3)}, \\qquad v^N = r(y^N, y^N) = -\\tfrac12(U^{*2} + \\theta^2 U^{*2}) = ${fmt(S.vN, 4)}` },
    { title: 'Ramsey outcome', text: 'If the government could commit, it would pick the best point on the diagonal $x = y$: $r(y,y) = -\\tfrac12(U^{*2} + y^2)$ is maximised at $y = 0$.', latex: `v^R = -\\tfrac12 U^{*2} = ${fmt(S.vR, 4)}` },
    { title: 'Sustainability condition (24.12.1)', text: 'On the diagonal the one-period gain from deviating is $\\tfrac12(\\theta U^* - y)^2/(1+\\theta^2)$ and the discounted loss is $\\tfrac{\\delta}{1-\\delta}\\cdot\\tfrac12(\\theta U^* - y)(\\theta U^* + y)$. Dividing by $\\theta U^* - y > 0$:', latex: `\\theta U^* - y \\le K(\\theta U^* + y), \\qquad K = \\frac{\\delta(1+\\theta^2)}{1-\\delta} = ${fmt(K, 4)}` },
    { title: 'Best outcome under Nash reversion', text: K >= 1 ? `Since $K \\ge 1$ (equivalently $\\delta \\ge 1/(2+\\theta^2) = ${fmt(S.dStar, 4)}$), the condition holds at $y = 0$: Ramsey is sustainable.` : 'Since $K < 1$, the smallest sustainable inflation rate is', latex: `y^b = \\max\\left\\{0,\\ \\theta U^*\\frac{1-K}{1+K}\\right\\} = ${fmt(S.yb, 4)}, \\qquad v^b = -\\tfrac12(U^{*2} + y^{b\\,2}) = ${fmt(S.vb, 4)}`, result: `y^b = ${fmt(S.yb, 4)}` },
  ]
})

// ── Worked example 2: stick and carrot (24.12.3)
const kpWE2 = computed((): ExampleStep[] => {
  const U = kpU.value, th = kpTheta.value, d = kpDelta.value, S = kp.value, y = kpYsharp.value
  const vt = (1 - d) * kpR(y, y, U, th) + d * S.vR
  const Dy = kpD(y, U, th), D0 = kpD(0, U, th)
  const icStick = vt >= Dy - 1e-12
  const rhsR = (1 - d) * D0 + d * vt
  const icRamsey = S.vR >= rhsR - 1e-12
  return [
    { title: 'Value of the stick', text: `Play the bad outcome $x^\\# = y^\\# = ${fmt(y, 2)}$ once, then Ramsey forever:`, latex: `\\tilde v = (1-\\delta)\\,r(y^\\#, y^\\#) + \\delta v^R = ${fmt(1 - d, 2)}(${fmt(kpR(y, y, U, th), 3)}) + ${fmt(d, 2)}(${fmt(S.vR, 3)})`, result: `\\tilde v = ${fmt(vt, 4)}` },
    { title: 'Will the government take its punishment?', text: 'A deviation during the stick restarts the stick, so (24.12.3) with $v^* = \\tilde v$ reduces to $\\tilde v \\ge r[y^\\#, H(y^\\#)]$:', latex: `\\tilde v = ${fmt(vt, 4)} \\quad\\text{vs}\\quad r[y^\\#, H(y^\\#)] = ${fmt(Dy, 4)}`, result: icStick ? '\\text{satisfied}' : '\\text{violated: } y^\\# \\text{ is too harsh to be self-enforcing}' },
    { title: 'Is Ramsey now sustainable?', text: 'At the Ramsey outcome the deviation payoff is $r[0, H(0)] = -\\tfrac12 U^{*2}/(1+\\theta^2)$, and a deviation triggers the stick:', latex: `v^R = ${fmt(S.vR, 4)} \\quad\\text{vs}\\quad (1-\\delta)\\,r[0, H(0)] + \\delta\\tilde v = ${fmt(1 - d, 2)}(${fmt(D0, 4)}) + ${fmt(d, 2)}(${fmt(vt, 4)}) = ${fmt(rhsR, 4)}`, result: icRamsey ? '\\text{satisfied}' : '\\text{violated: the punishment is too mild}' },
    { title: 'Verdict', text: icStick && icRamsey
      ? `Both constraints hold, so the stick-and-carrot strategy supports Ramsey at $\\delta = ${fmt(d, 2)}$${d < S.dStar ? `, even though Nash reversion cannot (it needs $\\delta \\ge ${fmt(S.dStar, 4)}$)` : ''}.`
      : `With $y^\\# = ${fmt(y, 2)}$ the strategy is not an equilibrium. ${!icRamsey ? 'Raise $y^\\#$ to make the punishment harsher.' : 'Lower $y^\\#$: the stick must be bearable enough that the government accepts it.'}` },
  ]
})
</script>

<template>
  <div class="ch24-wrap">

    <header class="ch-header">
      <div class="ch-num mono">Chapter 24</div>
      <h1 class="ch-title">Credible Government Policies I</h1>
      <p class="ch-subtitle">APS sustainable equilibria, trigger strategies, Barro-Gordon reputation, SPE payoff sets</p>
    </header>

    <ChapterIntro
      overview="Chapter 24 studies how governments can make policy announcements credible when they face time-consistency problems. The key concept is a 'sustainable equilibrium' where the government keeps its promises not because of legal enforcement but because deviating would trigger a bad continuation equilibrium that the government prefers to avoid."
      :keyIdeas="[
        'The classic example: a government announces low inflation to anchor expectations, but once agents have set nominal wages, it is tempted to inflate (surprise inflation boosts output via the Phillips curve). Without commitment, the equilibrium is high inflation — the \'inflation bias\'.',
        'Sustainable plans: a policy sequence is sustainable if the government never strictly prefers to deviate at any history, given that deviations trigger a continuation equilibrium the government dislikes — Nash reversion, or the worst SPE, which can be harsher still. The set of sustainable allocations may be much larger than the one-shot Nash outcome.',
        'Reputation equilibria: if the game repeats indefinitely, the folk theorem applies — patient governments can sustain good outcomes as subgame-perfect equilibria. Credibility comes from the value of a reputation for keeping promises.',
        'Markov perfect equilibrium as a lower bound: if reputation is not possible (finite horizon or limited memory), equilibrium degenerates to MPE — governments tax capital heavily, provide excessive inflation, or default on debt. Repeated one-period Nash is always an SPE, but §24.13 shows it need not be the worst one.'
      ]"
    />

    <!-- ══ Section 1: Credibility Landscape ════════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">The Credibility Landscape: When Can Governments Commit?</h2>
      <p class="section-desc">
        The APS (Abreu-Pearce-Stacchetti) apparatus characterises all self-enforcing equilibria.
        Under Nash-reversion trigger strategies, repeated Ramsey (zero inflation) is credible exactly
        when β ≥ β̲(λ) = 1/(λ+2). The threshold <em>falls</em> as λ rises: a larger output weight raises
        the one-period temptation to inflate, but it raises the Nash inflation bias λk — the
        punishment — even faster, so the temptation-to-punishment ratio shrinks. The output wedge k
        cancels and does not move the threshold. The shaded region is the <em>credibility zone</em>.
        The right bar shows the Nash-reversion value range [v<sup>N</sup>, v̄] in (1−β)-normalised units,
        where repeating an outcome forever is worth its per-period payoff. The true worst SPE
        value can lie below v<sup>N</sup> (§24.13).
      </p>

      <div class="s1-layout">
        <!-- Controls -->
        <div class="controls-col">
          <SliderControl label="\beta \text{ (discount)}" :min="0.1" :max="0.99" :step="0.01" v-model="beta" />
          <SliderControl label="\lambda \text{ (output wt.)}" :min="0.5" :max="5.5" :step="0.1" v-model="lam" />
          <SliderControl label="k \text{ (output wedge)}" :min="0.05" :max="1" :step="0.05" v-model="kk" />

          <!-- Credibility status card -->
          <div class="regime-card" :class="credible ? 'regime-ok' : 'regime-fail'">
            <div class="regime-icon">{{ credible ? '✓' : '✗' }}</div>
            <div>
              <div class="regime-title">{{ credible ? 'Ramsey credible (Nash reversion)' : 'Nash reversion cannot sustain Ramsey' }}</div>
              <div class="regime-sub">β̲ = {{ betaThresh.toFixed(3) }}, current β = {{ beta.toFixed(2) }}</div>
            </div>
          </div>

          <div class="stat-grid">
            <div class="stat-card">
              <span class="stat-label">u_C (Ramsey/period)</span>
              <span class="stat-value" :style="{color: colors.cyan}">{{ uC.toFixed(4) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">u_D (deviation)</span>
              <span class="stat-value" :style="{color: colors.yellow}">{{ uD.toFixed(4) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">u_N (Nash)</span>
              <span class="stat-value" :style="{color: colors.magenta}">{{ uN.toFixed(4) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">Coop. premium Δu</span>
              <span class="stat-value" :style="{color: colors.green}">{{ perPeriodGain.toFixed(4) }}</span>
            </div>
          </div>
        </div>

        <!-- Landscape chart -->
        <svg viewBox="0 0 360 320" style="width:100%; height:auto">
          <!-- Credible region (above frontier) -->
          <path :d="credibleShade" :fill="colors.green" opacity="0.12" />
          <!-- Nash-only region -->
          <path :d="nashShade" :fill="colors.magenta" opacity="0.08" />
          <!-- Grid -->
          <line v-for="t in xTicks1" :key="'gx1'+t.v"
            :x1="t.x" :y1="mg1.top" :x2="t.x" :y2="S1H-mg1.bottom"
            stroke="#1e1e1e" stroke-width="0.8" />
          <line v-for="t in yTicks1" :key="'gy1'+t.v"
            :x1="mg1.left" :y1="t.y" :x2="S1W-mg1.right" :y2="t.y"
            stroke="#1e1e1e" stroke-width="0.8" />
          <!-- Frontier -->
          <path :d="frontierPath" :stroke="colors.accent" stroke-width="2.5" fill="none" />
          <!-- Current point -->
          <circle :cx="curX1" :cy="curY1" r="7" :fill="credible ? colors.green : colors.magenta" />
          <circle :cx="curX1" :cy="curY1" r="4" fill="#111" />
          <!-- Axes -->
          <line :x1="mg1.left" :y1="S1H-mg1.bottom" :x2="S1W-mg1.right" :y2="S1H-mg1.bottom" stroke="#555" stroke-width="1.5" />
          <line :x1="mg1.left" :y1="mg1.top" :x2="mg1.left" :y2="S1H-mg1.bottom" stroke="#555" stroke-width="1.5" />
          <!-- Ticks -->
          <g v-for="t in xTicks1" :key="'tx1'+t.v">
            <text :x="t.x" :y="S1H-mg1.bottom+14" text-anchor="middle" fill="#888" font-size="10">{{ t.v.toFixed(1) }}</text>
          </g>
          <g v-for="t in yTicks1" :key="'ty1'+t.v">
            <text :x="mg1.left-6" :y="t.y+4" text-anchor="end" fill="#888" font-size="10">{{ t.v }}</text>
          </g>
          <!-- Labels -->
          <text :x="S1W/2" :y="S1H-4" text-anchor="middle" fill="#aaa" font-size="12">λ (output stabilization weight)</text>
          <text :x="16" :y="S1H/2" text-anchor="middle" fill="#aaa" font-size="12"
            transform="rotate(-90,16,160)">β (discount factor)</text>
          <text :x="S1W-mg1.right-4" :y="mg1.top+16" text-anchor="end" :fill="colors.green" font-size="10" font-weight="600">CREDIBLE</text>
          <text :x="S1W-mg1.right-4" :y="S1H-mg1.bottom-8" text-anchor="end" :fill="colors.magenta" font-size="10">Nash only</text>
        </svg>

        <!-- SPE value bar (right panel) -->
        <div class="spe-bar-wrap">
          <svg viewBox="0 0 80 320" style="width:100%; height:auto">
            <text x="40" y="14" text-anchor="middle" fill="#aaa" font-size="11" font-weight="600">NR values</text>
            <!-- Background bar -->
            <rect x="28" :y="mg1.top + 4" width="24" :height="S1H - mg1.bottom - mg1.top - 4"
              fill="#1a1a1a" stroke="#333" stroke-width="1" rx="3" />
            <!-- Suspension range -->
            <rect x="28" :y="barTopY" width="24" :height="barBotY - barTopY"
              :fill="credible ? colors.green : colors.magenta" opacity="0.45" rx="2" />
            <!-- V_coop line -->
            <line x1="24" :y1="barCoopY" x2="56" :y2="barCoopY" :stroke="colors.cyan" stroke-width="1.5" />
            <text x="60" :y="barCoopY + 4" fill="#aaa" font-size="9">u_C</text>
            <!-- V_Nash line -->
            <line x1="24" :y1="barNashY" x2="56" :y2="barNashY" :stroke="colors.magenta" stroke-width="1.5" />
            <text x="60" :y="barNashY + 4" fill="#aaa" font-size="9">vᴺ</text>
            <!-- Current sustainable top -->
            <line x1="20" :y1="barTopY" x2="60" :y2="barTopY"
              :stroke="credible ? colors.green : colors.magenta" stroke-width="2" />
            <text x="40" :y="barTopY - 4" text-anchor="middle"
              :fill="credible ? colors.green : colors.magenta" font-size="9" font-weight="600">V̄</text>
          </svg>
        </div>
      </div>

      <div class="eq-row">
        <EquationCard
          label="Credibility threshold"
          :latex="eqBThresh"
          description="Minimum discount factor at which Nash-reversion trigger strategies sustain zero inflation in the repeated Barro-Gordon game."
          purpose="Gives the smallest β at which the Ramsey (zero-inflation) outcome is sustainable when any surprise inflation is punished by permanent reversion to the Nash inflation bias π = λk."
          intuition="In (1−β)-normalised values the IC is u_C ≥ (1−β)u_D + βu_N, so credibility requires β ≥ (u_D − u_C)/(u_D − u_N): one-period temptation over temptation plus per-period punishment. With the quadratic loss ½π² + ½λ(π − πᵉ − k)², u_D − u_C = λ²k²/[2(1+λ)] and u_D − u_N = λ²(λ+2)k²/[2(1+λ)], so k² cancels and the output wedge does not move the threshold. A larger λ raises the temptation to inflate but raises the Nash inflation bias λk even faster, so β_* falls: in this model a government that cares more about output is easier, not harder, to discipline. Points above the curve in the λ–β chart are credible."
          notation="\beta_* — critical discount factor (β̲ in the chart); u_C — per-period payoff from the Ramsey outcome (π = πᵉ = 0); u_D — per-period payoff from the best one-shot surprise (π = λk/(1+λ), πᵉ = 0); u_N — per-period payoff from the Nash outcome (π = πᵉ = λk); \lambda — weight on the output gap in the government loss function"
        />
        <EquationCard
          label="IC constraint (w_min)"
          :latex="eqIC"
          description="Lowest continuation value that still deters a one-shot deviation from the Ramsey action."
          purpose="Rearranges the incentive constraint (1−β)u_C + βw ≥ (1−β)u_D + βv^N to show how large the (1−β)-normalised reward for compliance must be when deviations are punished by Nash reversion."
          intuition="The discounted reward βw for keeping the promise must cover the one-period temptation (1−β)(u_D − u_C) on top of the punishment v^N. A more patient government needs a smaller premium, since (1−β)/β shrinks as β rises. Replacing v^N with any harsher credible punishment — the worst SPE value v̲ ≤ v^N of §24.13 — lowers w_min one-for-one, which is why APS look for punishments worse than Nash. In the B(W) iteration below, the upper bound v̄_n supports the Ramsey action only while it stays above w_min (dashed line); once it drops below, cooperation unravels to Nash."
          notation="w — continuation value promised after compliance; w_{\min} — smallest continuation value satisfying IC; v^N — Nash-reversion punishment value (= u_N, repeated Nash); \beta — discount factor; u_D — one-period payoff from the best deviation (surprise inflation); u_C — one-period payoff from the Ramsey action"
        />
        <EquationCard
          label="Nash-reversion value bounds"
          :latex="eqSPE"
          description="Top and bottom of the values supported by Nash-reversion trigger strategies: repeated Ramsey and repeated Nash. Not the full SPE set."
          purpose="Brackets the government values shown in the bar: perpetual Ramsey at the top (when credible), perpetual Nash (inflation bias) at the bottom. Values are (1−β)-normalised, so each equals a per-period payoff."
          intuition="Each bound is a constant per-period payoff received forever, which in the book's normalisation (24.5.1) is just that payoff. When β ≥ β_*, Nash reversion supports Ramsey forever and the bar spans [v^N, u_C]; when β falls below β_*, Nash reversion is too weak and the bar collapses to v^N. These are bounds for Nash-reversion strategies only: §24.13 shows the worst SPE value v̲ can lie below v^N (e.g. Abreu's stick-and-carrot punishments), and that harsher threat can support Ramsey or near-Ramsey outcomes at lower β than this chart shows."
          notation="\bar{v}^{\,NR} — best value sustainable under Nash reversion (repeated Ramsey); v^N — Nash-reversion punishment value (repeated Nash); u_C — per-period Ramsey payoff; u_N — per-period Nash payoff; \beta — discount factor; \beta_* — credibility threshold"
        />
      </div>

      <div class="eq-grid">
        <EquationCard
          label="Recursive value (24.5.2)"
          :latex="eqRecurVal"
          tag="24.5.2"
          description="Decompose infinite-horizon payoff into current period plus continuation value"
          purpose="Decomposes the infinite-horizon government payoff into current-period gain plus discounted continuation value."
          intuition="This recursive decomposition is the key to analyzing sustainable equilibria. By writing payoffs recursively, we can characterize sustainability period by period: a policy is sustainable if (current payoff + continuation value) ≥ deviation payoff + worst punishment."
          notation="V_g — government (1−δ)-normalised value of an outcome path; \vec{x},\vec{y} — private-sector and government action sequences; r(x_1,y_1) — first-period return; \delta — discount factor (β in this chapter's charts)"
        />
        <EquationCard
          label="Trigger strategy condition"
          :latex="eqTrigger"
          tag="24.7.2"
          description="Cooperation is credible if one-period gain from deviation ≤ discounted loss from Nash reversion"
          color="yellow"
          purpose="The incentive constraint for cooperation: one-period gain from cheating must not exceed the discounted cost of being punished forever."
          intuition="This is the folk theorem condition for repeated games. Repeating (x̂, ŷ) is sustainable if δ is high enough (patient players care about the future) and the punishment v^N is bad enough. In the Barro-Gordon chart above, the same inequality gives the critical discount factor β_* = (u_D − u_C)/(u_D − u_N)."
          notation="\hat{v} — value of repeating the target outcome; (\hat{x},\hat{y}) — target competitive-equilibrium outcome; q — any alternative government action; r(x,y) — government one-period return; v^N — value of repeated one-period Nash (the punishment); \delta — discount factor; Y — set of government actions"
        />
        <EquationCard
          label="Kydland-Prescott return (Exercise 24.3)"
          :latex="eqBGWelfare"
          tag="Ex. 24.3 (3)"
          description="Government one-period return in the Kydland-Prescott Phillips-curve example of Exercise 24.3."
          color="magenta"
          purpose="Gives the government a quadratic loss in unemployment and inflation, with unemployment determined by the expectations-augmented Phillips curve U = U* − θ(y − x)."
          intuition="Only surprise inflation y − x lowers unemployment below the natural rate U*. Given the public's forecast x, the government is tempted to set y > x; rational private agents anticipate this and set x = y, so in the one-shot Nash outcome inflation is positive but unemployment stays at U* — inflation with no employment gain. Exercise 24.3 uses this return to compute the worst and best SPE values. The chart above uses the analogous Barro-Gordon loss ½π² + ½λ(π − πᵉ − k)² in output-gap form."
          notation="r(x,y) — government one-period return; U — unemployment rate; U^* — natural rate of unemployment; \theta — slope of the Phillips curve; y — inflation rate set by the government; x — public's expected inflation (average forecast)"
        />
        <EquationCard
          label="Worst SPE value"
          :latex="eqVWorst"
          tag="24.13.1–2"
          description="The worst equilibrium is self-enforcing: minimise the government's value subject to an IC that uses the worst value v̲ itself as the punishment."
          color="cyan"
          purpose="Turns the search for the harshest credible punishment into a programming problem: pick the government action and continuation value that make the government worst off while it still prefers to comply."
          intuition="The IC (24.13.2) uses v̲ itself as the punishment — the worst SPE is self-enforcing (Proposition 2): deviating just restarts it. The constraint binds at the optimum, so v̲ = min_y r{h(y), H[h(y)]}: the government is held to its best-response payoff under the worst expectations the public can hold. Because v̲ can lie below repeated Nash v^N, it is a stronger deterrent than Nash reversion and enlarges the set of sustainable outcomes; the book computes v̲ first and then uses it to find the best value v̄."
          notation="\underline{v} — worst SPE value for the government; y — government action; h(y) — private-sector competitive-equilibrium response to y; H(x) — government best response to private action x; r(x,y) — government one-period return; \delta — discount factor; v_1 — continuation value promised after compliance; Y — set of government actions; V — set of SPE values"
        />
      </div>
    </section>

    <!-- ══ Section 2: B(W) Operator Iteration ══════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">B(W) Operator: Iterating to the SPE Value Set</h2>
      <p class="section-desc">
        Start from a candidate set W₀ = [v<sup>N</sup>, u_D] whose upper bound v̄₀ = u_D, the one-period
        deviation payoff, exceeds every attainable (1−β)-normalised value. Each step keeps only values
        (1−β)u_C + βv̄_n that satisfy the incentive constraint (IC) with Nash-reversion punishment
        v<sup>N</sup>, i.e. while v̄_n ≥ w_min (dashed line). The upper bound then falls geometrically to u_C
        (repeated Ramsey) when β ≥ β̲, or collapses to v<sup>N</sup> when the IC fails. This simplified
        iteration only compares the Ramsey and Nash actions and fixes the punishment at v<sup>N</sup>; the full
        APS iteration also updates the lower bound, which can fall below v<sup>N</sup> (§24.13).
      </p>

      <div class="s2-layout">
        <StepAnimator
          :state="apsState"
          :iter="apsIter"
          :max-iter="apsPath.length - 1"
          @play="startAps"
          @pause="stopAps"
          @step="apsStep()"
          @reset="resetAps"
        />
        <div class="converge-badge" :class="apsIter >= apsPath.length - 1 ? (convergedTo === 'V_coop' ? 'good' : 'bad') : 'pending'">
          {{ apsIter < apsPath.length - 1 ? 'Iterating…' : convergedTo === 'V_coop' ? 'v̄_n → u_C: Ramsey credible' : 'Collapsed → vᴺ (Nash only)' }}
        </div>
      </div>

      <svg viewBox="0 0 520 240" style="width:100%;height:auto">
        <!-- Grid -->
        <line v-for="t in xTicks2" :key="'gx2'+t.v"
          :x1="t.x" :y1="mg2.top" :x2="t.x" :y2="S2H-mg2.bottom"
          stroke="#1e1e1e" stroke-width="0.8" />
        <line v-for="t in yTicks2" :key="'gy2'+t.v"
          :x1="mg2.left" :y1="t.y" :x2="S2W-mg2.right" :y2="t.y"
          stroke="#1e1e1e" stroke-width="0.8" />
        <!-- Reference lines -->
        <line :x1="mg2.left" :y1="vCoopY2" :x2="S2W-mg2.right" :y2="vCoopY2"
          :stroke="colors.cyan" stroke-width="1.5" stroke-dasharray="6,4" />
        <text :x="S2W-mg2.right+4" :y="vCoopY2+4" :fill="colors.cyan" font-size="10">u_C</text>
        <line :x1="mg2.left" :y1="vNashY2" :x2="S2W-mg2.right" :y2="vNashY2"
          :stroke="colors.magenta" stroke-width="1.5" stroke-dasharray="6,4" />
        <text :x="S2W-mg2.right+4" :y="vNashY2+4" :fill="colors.magenta" font-size="10">vᴺ</text>
        <template v-if="wMinY2 !== null">
          <line :x1="mg2.left" :y1="wMinY2" :x2="S2W-mg2.right" :y2="wMinY2"
            :stroke="colors.yellow" stroke-width="1" stroke-dasharray="2,3" />
          <text :x="mg2.left+4" :y="wMinY2-4" :fill="colors.yellow" font-size="9">w_min</text>
        </template>
        <!-- B(W) path -->
        <path :d="apsSvgPath" :stroke="colors.accent" stroke-width="2.5" fill="none" stroke-linejoin="round" />
        <!-- Current value dot -->
        <circle v-if="visAps.length"
          :cx="xS2(apsIter)" :cy="yS2(visAps[visAps.length-1])"
          r="5" :fill="colors.accent" />
        <!-- Axes -->
        <line :x1="mg2.left" :y1="S2H-mg2.bottom" :x2="S2W-mg2.right" :y2="S2H-mg2.bottom" stroke="#555" stroke-width="1.5" />
        <line :x1="mg2.left" :y1="mg2.top" :x2="mg2.left" :y2="S2H-mg2.bottom" stroke="#555" stroke-width="1.5" />
        <g v-for="t in xTicks2" :key="'tx2'+t.v">
          <text :x="t.x" :y="S2H-mg2.bottom+13" text-anchor="middle" fill="#888" font-size="10">{{ t.v }}</text>
        </g>
        <g v-for="t in yTicks2" :key="'ty2'+t.v">
          <text :x="mg2.left-6" :y="t.y+4" text-anchor="end" fill="#888" font-size="10">{{ t.v }}</text>
        </g>
        <text :x="S2W/2" :y="S2H-2" text-anchor="middle" fill="#aaa" font-size="11">B(W) iteration n</text>
        <text :x="mg2.left-52" :y="S2H/2+4" text-anchor="middle" fill="#aaa" font-size="11"
          :transform="`rotate(-90,${mg2.left-52},${S2H/2})`">v̄_n (upper bound)</text>
      </svg>

      <div class="eq-row">
        <EquationCard
          label="B(W) operator"
          :latex="eqBW"
          purpose="Defines the APS set-valued operator that maps a set of equilibrium payoffs into achievable payoffs given continuation values in that set."
          intuition="The fixed point W* = B(W*) is the set of all subgame-perfect equilibrium payoffs. Starting from a large initial set W_0 ⊃ W* and iterating B gives a nested sequence that converges to W*. This is the APS algorithm — the fixed-point analogue of value function iteration."
          notation="B(W) — image of set W under APS operator; W — candidate set of continuation values; v — value generated today; a — current action profile (a competitive-equilibrium outcome); u(a) — government one-period payoff from a; w — continuation value drawn from W; \beta — discount factor; \mathrm{IC} — no profitable one-shot deviation, with the deviation punished by a value in W"
        />
      </div>

      <div class="eq-grid">
        <EquationCard
          label="Admissibility condition (24.8.2)"
          :latex="eqAdmiss"
          tag="24.8.2"
          description="4-tuple (x,y,w₁,w₂) is admissible w.r.t. W if (x,y)∈C, (w₁,w₂)∈W×W, IC holds"
          color="accent"
          purpose="Defines when a first-period outcome plus a reward w₁ for compliance and a punishment w₂ for deviation, both drawn from a candidate set W, form a valid building block of an equilibrium."
          intuition="This is the one-shot deviation test written with continuation values instead of strategies: for any alternative q, the gain r(x,q) − r(x,y) today must be outweighed by the discounted spread w₁ − w₂. Private agents have already chosen x, so x is the same on both sides — a deviation changes only the government action this period. The values (1−δ)r(x,y) + δw₁ of all admissible tuples make up B(W); the wider the spread between the best and worst values in W, the more outcomes pass."
          notation="x — private sector action (a competitive-equilibrium response); y — prescribed government action; q — any alternative government action; w_1 — continuation value after compliance; w_2 — continuation value after a deviation; r(x,y) — government one-period return; \delta — discount factor; Y — set of government actions"
        />
        <EquationCard
          label="SPE incentive constraint"
          :latex="eqSPEIC"
          tag="24.6.2"
          description="For each subgame: current payoff + continuation ≥ deviation payoff + worst continuation"
          color="cyan"
          purpose="States subgame perfection for the government: after every history, following the strategy must be at least as good as any one-period deviation followed by whatever continuation the strategy prescribes after that deviation."
          intuition="Both sides share the same x_t because private agents act on expectations formed before the government moves. The continuation strategy after a deviation can be harsher than after compliance; that history dependence is what lets reputation substitute for legal commitment. Because the condition must hold after every history, including off-path ones, punishments must themselves be equilibria — which is why §24.10–24.13 hunt for the worst SPE value."
          notation="x_t — private sector action at t; y_t — prescribed government action at t; q — alternative government action; r(\cdot,\cdot) — government one-period return; V_g — government (1−δ)-normalised discounted value; \sigma|_{(\cdot)} — continuation strategy profile after the indicated history; \delta — discount factor"
        />
        <EquationCard
          label="Best SPE value"
          :latex="eqVBest"
          tag="§24.13"
          description="Best equilibrium is self-rewarding: v̄ uses itself as the continuation value after compliance and the worst value v̲ after a deviation."
          color="green"
          purpose="Computes the best SPE value once the worst value v̲ is known, using the fact that the best equilibrium can reward compliance with itself."
          intuition="Because the best SPE is self-rewarding, its continuation after compliance is v̄, so v̄ = (1−δ)r[h(y),y] + δv̄ reduces to v̄ = r[h(y),y]: the best sustainable outcome repeated forever. The constraint is the IC with deviations punished by the worst value v̲: one period of the best response H[h(y)] followed by v̲ must not beat r[h(y),y]. If the Ramsey action passes, v̄ is the Ramsey value; if not, the best y (y^b in the book) trades off inflation bias against temptation, and a lower v̲ (harsher punishment) relaxes the constraint and pushes v̄ up toward Ramsey."
          notation="\bar{v} — best SPE value; \underline{v} — worst SPE value (the punishment); y — government action; Y — set of government actions; h(y) — private-sector competitive-equilibrium response to y; H(x) — government best response to private action x; r(x,y) — government one-period return; \delta — discount factor"
        />
      </div>

      <div class="insight-box">
        <strong>Key insight:</strong> The SPE value set [v̲, v̄] is the <em>largest</em> self-generating set.
        B(W) is monotone: W₀ ⊇ W₁ ⊇ … → W*. When β &lt; β̲, the iteration hits the IC constraint
        (v̄_n &lt; w_min) and cooperation collapses. For the Roman application, note what this model
        does and does not say: k cancels from β̲ = 1/(λ+2), so a larger output-target wedge (a
        bigger fiscal or military motive to inflate) scales temptation and punishment together and
        leaves the threshold unchanged. Within this model, a loss of credibility has to come from a
        fall in the effective discount factor β (e.g. shorter, less secure reigns) or from a smaller λ,
        not from a larger k.
      </div>

      <div class="crosslink-card">
        <div class="crosslink-icon">→</div>
        <div>
          <strong>Ch. 25 Chang:</strong> Replace the abstract stage game with Chang's monetary model:
          the government's action is h = M<sub>t−1</sub>/M<sub>t</sub> (inverse money growth), and the APS
          object becomes a set of pairs (w, θ) — promised household value w and promised marginal
          utility of money θ. Chang's operator D̃(Z), Z ⊂ W × Ω, is the monetary analogue of B(W).
        </div>
        <div class="crosslink-sep"></div>
        <div>
          <strong>Ch. 19 Stackelberg:</strong> The Nash equilibrium here (inflation bias π* = λk)
          is the lower bound of the Nash-reversion values, not necessarily of the SPE set: the worst
          SPE value can be lower (§24.13). Commitment shifts outcomes to the Ramsey value u_C.
        </div>
      </div>
    </section>

    <!-- ══ Section 3: Kydland–Prescott economy ═════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Kydland–Prescott Economy: Which Outcomes Can Nash Reversion Sustain? <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        The book’s running example (§24.16): unemployment follows U = U* − θ(y − x), where y is inflation chosen by the government and x the
        inflation the public expects, and the government’s one-period return is r(x, y) = −½[(U* − θ(y − x))² + y²]. Rational expectations
        put every equilibrium outcome on the diagonal x = y. The left chart shows the government’s best response H(x) and the outcomes it
        implies; the right chart checks the trigger-strategy condition (24.12.1) at every inflation rate between Ramsey (0) and Nash (θU*).
        This is the model behind the λ–β chart above, with λ = θ².
      </p>
      <div class="eq-grid">
        <EquationCard :latex="'r(x,y) = -.5(U^2 + y^2) = -.5[(U^* - \\theta(y-x))^2 + y^2]'" label="Government’s one-period return" tag="24.16 (3)" color="accent"
          purpose="Loss from unemployment and inflation, with unemployment replaced by the expectations-augmented Phillips curve U = U* − θ(y − x)."
          intuition="Surprise inflation (y > x) lowers unemployment, so for any fixed expectation x the government wants some inflation: H(x) = θ(U* + θx)/(1 + θ²). In equilibrium the public anticipates this, so the only one-shot outcome is Nash inflation θU*, which buys no unemployment reduction."
          notation="U — unemployment; U^* — natural rate; \theta — slope of the Phillips curve; y — actual inflation; x — expected inflation" />
        <EquationCard :latex="'r\\left[x^b, H(x^b)\\right] - r(x^b, y^b) \\leq \\frac{\\delta}{1-\\delta}(v^b - v^N)'" label="Sustainable under Nash reversion" tag="24.12.1" color="cyan"
          purpose="An outcome (x^b, y^b) can be repeated forever if the one-period gain from cheating is no larger than the discounted cost of losing v^b − v^N every period afterwards."
          intuition="In the right chart the orange curve is the gain and the blue curve the loss. Both vanish at the Nash rate. Moving toward Ramsey raises the temptation and the stake together; the lowest inflation rate where the loss still covers the gain is y^b."
          notation="x^b, y^b — expected and actual inflation of the candidate outcome (x^b = y^b); H — government best response; v^b = r(x^b, y^b); v^N — Nash value; \delta — discount factor" />
        <EquationCard :latex="'v^b = r(x^b, y^b) = (1-\\delta) r\\left[x^b, H(x^b)\\right] + \\delta v^N > v^N'" label="Best Nash-reversion value" tag="24.12.2" color="yellow"
          purpose="At the best outcome supportable by reverting to Nash, the incentive constraint binds."
          intuition="For this economy the binding constraint has a closed form: y^b = θU*(1 − K)/(1 + K) with K = δ(1 + θ²)/(1 − δ). Ramsey (y = 0) is reached when K ≥ 1, i.e. δ ≥ 1/(2 + θ²)."
          notation="v^b — value of the best outcome sustained by Nash reversion; v^N — Nash value; \delta — discount factor; H(x^b) — best one-period deviation" />
        <EquationCard :latex="'\\tilde v = (1-\\delta) r(x^\\#, y^\\#) + \\delta\\, v^R \\geq (1-\\delta) r\\left[x^\\#, H(x^\\#)\\right] + \\delta\\, v^*'" label="Stick and carrot" tag="24.12.3" color="magenta"
          purpose="Abreu’s punishment: one period of a bad outcome (x^#, y^#), then Ramsey forever. If the government deviates during the punishment, the punishment starts over."
          intuition="A punishment worse than Nash makes cheating at Ramsey less attractive, so Ramsey can be supported at a lower δ than with Nash reversion. The second worked example checks both incentive constraints for a chosen y^#."
          notation="\tilde v — value of the stick-and-carrot path; x^\#, y^\# — the one-period punishment outcome; v^R — Ramsey value; v^* — punishment value after a deviation (here \tilde v itself)" />
      </div>
      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="kpU" :min="1" :max="10" :step="0.5" label="U^*" />
          <SliderControl v-model="kpTheta" :min="0.2" :max="2" :step="0.05" label="\theta" />
          <SliderControl v-model="kpDelta" :min="0.02" :max="0.9" :step="0.01" label="\delta" />
        </div>
        <div class="stat-grid stat-grid-wide">
          <div class="stat-card"><span class="stat-label">Nash inflation y^N = θU*</span><span class="stat-value" :style="{ color: colors.red }">{{ fmt(kp.yN, 3) }}</span></div>
          <div class="stat-card"><span class="stat-label">best sustainable y^b</span><span class="stat-value" :style="{ color: colors.yellow }">{{ fmt(kp.yb, 4) }}</span></div>
          <div class="stat-card"><span class="stat-label">v^N / v^b / v^R</span><span class="stat-value" :style="{ color: colors.cyan }">{{ fmt(kp.vN, 2) }} / {{ fmt(kp.vb, 2) }} / {{ fmt(kp.vR, 2) }}</span></div>
          <div class="stat-card"><span class="stat-label">Ramsey needs δ ≥ 1/(2+θ²)</span><span class="stat-value" :style="{ color: kpDelta >= kp.dStar ? colors.green : colors.magenta }">{{ fmt(kp.dStar, 4) }}</span></div>
        </div>
      </div>
      <div class="two-charts">
        <PlotXY :series="kpBRSeries" :markers="kpBRMarkers" :arrows="kpBRArrows" diagonal
          :x-domain="[0, 1.3 * kpTheta * kpU]" :y-domain="[0, 1.3 * kpTheta * kpU]"
          x-label="expected inflation x" y-label="inflation y" title="Best response H(x) and the diagonal x = y" legend="top-left" />
        <PlotXY :series="kpGLSeries" :vlines="[{ value: kp.yb, label: 'y^b', color: colors.yellow }]"
          x-label="inflation y on the diagonal" y-label="utility units" title="Gain from cheating vs. loss from reversion (24.12.1)" legend="top-right" />
      </div>
      <div class="insight-box">
        <strong>Reading the charts:</strong> the arrow on the left is the one-period deviation from y<sup>b</sup> to H(y<sup>b</sup>). On the right,
        outcomes to the right of y<sup>b</sup> satisfy (24.12.1). With U* = 5, θ = 1, δ = 0.2 the best Nash-reversion outcome has y<sup>b</sup> = 5/3;
        raising δ to 1/3 or more makes Ramsey sustainable and the blue curve lies above the orange one everywhere.
      </div>
    </section>

    <!-- ══ Worked examples ═══════════════════════════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Worked Examples</h2>
      <WorkedExample title="Nash, Ramsey and the best Nash-reversion outcome" reference="§24.12"
        problem="In the Kydland–Prescott economy $r(x,y) = -\tfrac12[(U^* - \theta(y-x))^2 + y^2]$ with the parameters set in the section above, compute the Nash outcome, the Ramsey outcome and the lowest inflation rate that can be sustained by the threat of reverting to Nash forever."
        :steps="kpWE1"
        conclusion="Nash inflation $\theta U^*$ is the price of discretion: it buys no unemployment reduction because it is expected. Reputation, in the form of the threat of Nash reversion, lowers inflation to $y^b$ and reaches Ramsey once $\delta \ge 1/(2+\theta^2)$.">
        <SliderControl v-model="kpDelta" :min="0.02" :max="0.9" :step="0.01" label="\delta" />
      </WorkedExample>
      <WorkedExample title="Stick and carrot" reference="§24.12.3"
        problem="Instead of reverting to Nash, punish a deviation with one period of high inflation $y^\#$ (fully expected), then return to Ramsey. Check whether this supports Ramsey for the $U^*$, $\theta$, $\delta$ set above and the $y^\#$ on the slider."
        :steps="kpWE2"
        conclusion="The punishment must be harsh enough to deter cheating at Ramsey, but not so harsh that the government would rather deviate during the punishment. Because the punishment ends with Ramsey, the government accepts a stick that is much worse than Nash.">
        <SliderControl v-model="kpYsharp" :min="0" :max="25" :step="0.1" label="y^\#" />
        <SliderControl v-model="kpDelta" :min="0.02" :max="0.9" :step="0.01" label="\delta" />
      </WorkedExample>
    </section>

    <!-- ══ Exercises ═════════════════════════════════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Exercises</h2>
      <ExerciseCard number="24.A" title="Value of the Nash outcome" difficulty="easy" reference="§24.16"
        prompt="In the Kydland–Prescott economy with $U^* = 5$ and $\theta = 1$, compute the Nash value $v^N = r(y^N, y^N)$."
        :answer="-25" answer-label="$v^N =$"
        :hints="['With $x = y$, $r(y, y) = -\\tfrac12(U^{*2} + y^2)$, and Nash inflation is $y^N = \\theta U^*$.']"
        :solution="['$y^N = \\theta U^* = 5$.', '$v^N = -\\tfrac12(25 + 25) = -25$. The Ramsey value is $-\\tfrac12 \\times 25 = -12.5$.']" />
      <ExerciseCard number="24.B" title="Patience needed for Ramsey" difficulty="medium" reference="eq. 24.12.1"
        prompt="With $\theta = 0.5$, find the smallest discount factor $\delta$ at which the Ramsey outcome ($x = y = 0$) is sustainable by Nash reversion."
        :answer="1 / (2 + 0.25)" answer-label="$\delta \ge$"
        :hints="['At $y = 0$: gain $= \\tfrac12 U^{*2}\\theta^2/(1+\\theta^2)$ and loss $= \\tfrac{\\delta}{1-\\delta}\\cdot\\tfrac12\\theta^2U^{*2}$.', 'The condition becomes $\\delta/(1-\\delta) \\ge 1/(1+\\theta^2)$.']"
        :solution="['Gain from cheating at Ramsey: $r[0, H(0)] - r(0, 0) = -\\tfrac12\\frac{U^{*2}}{1+\\theta^2} + \\tfrac12 U^{*2} = \\tfrac12 U^{*2}\\frac{\\theta^2}{1+\\theta^2}$.', 'Loss: $\\frac{\\delta}{1-\\delta}(v^R - v^N) = \\frac{\\delta}{1-\\delta}\\cdot\\tfrac12\\theta^2U^{*2}$. The condition is $\\delta/(1-\\delta) \\ge 1/(1+\\theta^2)$, i.e. $\\delta \\ge 1/(2+\\theta^2)$.', 'With $\\theta = 0.5$: $\\delta \\ge 1/2.25 \\approx 0.4444$.']" />
      <ExerciseCard number="24.C" title="Best inflation rate under Nash reversion" difficulty="medium" reference="eq. 24.12.2"
        prompt="With $U^* = 5$, $\theta = 1$ and $\delta = 0.2$, Ramsey is not sustainable by Nash reversion. Find the lowest sustainable inflation rate $y^b$."
        :answer="5 / 3" answer-label="$y^b =$"
        :hints="['Write the condition (24.12.1) on the diagonal and divide by $\\theta U^* - y$.', '$\\theta U^* - y \\le K(\\theta U^* + y)$ with $K = \\delta(1+\\theta^2)/(1-\\delta)$.']"
        :solution="['$K = 0.2 \\times 2/0.8 = 0.5$.', 'The binding condition $5 - y = 0.5(5 + y)$ gives $1.5y = 2.5$, so $y^b = 5/3 \\approx 1.667$.']" />
      <ExerciseCard number="24.D" title="Checking the binding constraint" difficulty="medium" reference="eq. 24.12.2"
        prompt="Same economy ($U^* = 5$, $\theta = 1$, $\delta = 0.2$, $y^b = 5/3$). Compute $v^b = (1-\delta)\,r[y^b, H(y^b)] + \delta v^N$ and confirm that it equals $r(y^b, y^b)$."
        :answer="-0.5 * (25 + 25 / 9)" answer-label="$v^b =$"
        :hints="['$r[x, H(x)] = -\\tfrac12(U^* + \\theta x)^2/(1+\\theta^2)$.', '$H(5/3) = (5 + 5/3)/2 = 10/3$.']"
        :solution="['$r[y^b, H(y^b)] = -\\tfrac12(5 + 5/3)^2/2 = -\\tfrac14(20/3)^2 = -11.111$.', '$v^b = 0.8(-11.111) + 0.2(-25) = -8.889 - 5 = -13.889$.', 'Directly: $r(y^b, y^b) = -\\tfrac12(25 + 25/9) = -13.889$. The two agree, so the incentive constraint binds.']" />
      <ExerciseCard number="24.E" title="How harsh must the stick be?" difficulty="hard" reference="eq. 24.12.3"
        prompt="$U^* = 5$, $\theta = 1$, $\delta = 0.3$ (below the Nash-reversion threshold $1/3$). Using a one-period stick $x^\# = y^\#$ followed by Ramsey, find the smallest $y^\#$ for which a deviation from Ramsey is deterred, i.e. $v^R \ge (1-\delta)r[0, H(0)] + \delta\tilde v$."
        :answer="Math.sqrt(((12.5 - 0.7 * 6.25) / 0.3 - 12.5) / 0.35)" answer-label="$y^\# \ge$"
        :hints="['$v^R = -12.5$ and $r[0, H(0)] = -\\tfrac12 \\times 25/2 = -6.25$.', '$\\tilde v = 0.7 \\times (-\\tfrac12)(25 + y^{\\#2}) + 0.3 \\times (-12.5) = -12.5 - 0.35\\,y^{\\#2}$.']"
        :solution="['The Ramsey constraint is $-12.5 \\ge 0.7(-6.25) + 0.3\\tilde v$, i.e. $\\tilde v \\le -27.083$.', 'With $\\tilde v = -12.5 - 0.35\\,y^{\\#2}$ this needs $0.35\\,y^{\\#2} \\ge 14.583$, so $y^\\# \\ge 6.455$.', 'The stick must also be self-enforcing: $\\tilde v \\ge r[y^\\#, H(y^\\#)] = -\\tfrac14(5 + y^\\#)^2$, which holds for $y^\\# \\in [2.82, 22.18]$. So any $y^\\# \\in [6.455, 22.18]$ supports Ramsey at $\\delta = 0.3$.']" />
      <ExerciseCard number="24.F" title="Why punishments matter" difficulty="medium" reference="§24.12–24.13"
        prompt="Why can the stick-and-carrot strategy support the Ramsey outcome at discount factors where Nash reversion cannot?"
        :choices="['Because it lowers the temptation to deviate from Ramsey.', 'Because its punishment value is below $v^N$, which raises the cost of deviating; it remains credible because the government is rewarded with Ramsey after accepting the punishment.', 'Because the public stops forming rational expectations during the punishment.', 'Because the punishment lasts forever.']"
        :correct-choice="1"
        :solution="['The temptation $r[0, H(0)] - v^R$ is the same under both strategies; only the punishment differs.', 'Nash reversion punishes with $v^N$. The stick-and-carrot punishment $\\tilde v$ can be far below $v^N$ and is still subgame perfect, because refusing the stick only restarts it while accepting it brings back Ramsey. The worst SPE value $\\underline v$ of §24.13 is the harshest such punishment.']" />
    </section>

  <EquationDrawer :chapter="24" />

  </div>
</template>

<style scoped>
.ch24-wrap { padding: 1rem 1.5rem; }
.ch-header { border-bottom: 1px solid var(--border); padding-bottom: 20px; }
.ch-num { font-size: 11px; color: var(--accent); font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; margin-bottom: 4px; }
.ch-title { font-size: 26px; font-weight: 700; color: var(--text); margin-bottom: 6px; }
.ch-subtitle { font-size: 14px; color: var(--muted); }
.viz-section {
  background: #111; border: 1px solid #2a2a2a; border-radius: 10px;
  padding: 1.5rem; margin-bottom: 2rem;
}
.section-title { font-size: 1.15rem; font-weight: 600; color: #e8e8e8; margin: 0 0 0.4rem; }
.section-desc { font-size: 0.88rem; color: #999; margin: 0 0 1.2rem; line-height: 1.55; }

.s1-layout { display: flex; gap: 1.5rem; align-items: flex-start; }
.controls-col { flex: 0 0 240px; display: flex; flex-direction: column; gap: 0.6rem; }

.regime-card {
  border-radius: 8px; padding: 0.7rem 0.8rem; display: flex; gap: 0.6rem;
  align-items: center; border: 1px solid;
}
.regime-ok   { background: #0d1f14; border-color: #1e5c30; }
.regime-fail { background: #1f0d14; border-color: #5c1e30; }
.regime-icon { font-size: 1.2rem; font-weight: 700; }
.regime-ok   .regime-icon { color: v-bind('colors.green'); }
.regime-fail .regime-icon { color: v-bind('colors.magenta'); }
.regime-title { font-size: 0.85rem; font-weight: 600; color: #ddd; }
.regime-sub   { font-size: 0.76rem; color: #888; margin-top: 2px; }

.stat-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 0.4rem; }
.stat-card {
  background: #181818; border: 1px solid #2a2a2a; border-radius: 6px;
  padding: 0.4rem 0.6rem; display: flex; flex-direction: column; gap: 0.1rem;
}
.stat-label { font-size: 0.72rem; color: #666; }
.stat-value { font-size: 0.95rem; font-weight: 700; font-variant-numeric: tabular-nums; }

.spe-bar-wrap { flex-shrink: 0; }

.s2-layout { display: flex; align-items: center; gap: 1.5rem; margin-bottom: 0.75rem; }
.converge-badge {
  padding: 0.4rem 0.9rem; border-radius: 20px; font-size: 0.82rem; font-weight: 600;
  border: 1px solid;
}
.converge-badge.good    { background: #0d1f14; border-color: #1e5c30; color: v-bind('colors.green'); }
.converge-badge.bad     { background: #1f0d14; border-color: #5c1e30; color: v-bind('colors.magenta'); }
.converge-badge.pending { background: #181818; border-color: #333; color: #888; }

.section-badge { font-size: 11px; font-weight: 600; background: #1a3a2a; color: #4ade80; padding: 2px 8px; border-radius: 4px; letter-spacing: .04em; margin-left: 8px; vertical-align: middle; }
.controls-row { display: flex; gap: 24px; align-items: flex-start; flex-wrap: wrap; margin-bottom: 0.6rem; }
.slider-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; min-width: 280px; flex: 1 1 360px; }
.stat-grid-wide { flex: 1 1 300px; }
.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; margin: 12px 0; }
.eq-row { display: flex; flex-wrap: wrap; gap: 0.6rem; margin: 0.8rem 0; }

.eq-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
  gap: 0.6rem;
  margin: 0.8rem 0;
}

.insight-box {
  background: #0f1a14; border-left: 3px solid v-bind('colors.green');
  padding: 0.75rem 1rem; font-size: 0.87rem; color: #bbb;
  border-radius: 0 6px 6px 0; line-height: 1.55; margin-bottom: 1rem;
}

.crosslink-card {
  display: flex; gap: 1rem; background: #161620; border: 1px solid #2a2a40;
  border-radius: 8px; padding: 0.9rem 1rem; font-size: 0.85rem; color: #bbb;
  line-height: 1.5; align-items: flex-start;
}
.crosslink-icon { font-size: 1.4rem; color: v-bind('colors.accent'); flex-shrink: 0; }
.crosslink-sep  { width: 1px; background: #333; align-self: stretch; flex-shrink: 0; }
</style>