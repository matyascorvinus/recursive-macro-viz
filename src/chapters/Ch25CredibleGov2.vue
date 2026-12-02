<script setup lang="ts">
// Chapter 25: Credible Government Policies II
// Chang's monetary model, D(Z)/D̃(Z) operators, Roman debasement application
import { ref, computed } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import { colors } from '@/theme/anthropic'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import PlotXY, { type PlotSeries, type PlotMarker } from '@/components/PlotXY.vue'
import WorkedExample, { type ExampleStep } from '@/components/WorkedExample.vue'
import ExerciseCard from '@/components/ExerciseCard.vue'
import { fmt } from '@/composables/useMath'

// ── Section 1: Seigniorage Laffer Curve + Fiscal Threshold ───────────────────
// Reduced-form overlay on Chang's model (NOT in the book: Chang has no g or τ_max).
// Notation: the book's h ≡ M_{t-1}/M_t is inverse money growth. The app's
// debasement (new-issue) rate is d ≡ 1 − h = (M_t − M_{t-1})/M_t ∈ [0,1].
// Book seigniorage (25.2.4): −x = m(1 − h) = m·d. With the stylised money demand
// m = h·M = (1 − d)M this gives the Laffer curve s(d) = d(1 − d)M.
// Government budget overlay: g = τ + s(d)
// Maximum seigniorage: s* = M/4 at d* = 1/2 (h = 1/2)
// Fiscal threshold: g* = τ_max + s*
// For g > g*: no d balances the budget → no competitive equilibrium → Ω = ∅

const tauMax  = ref(0.25)   // max tax revenue (normalised)
const M_money = ref(1.0)    // real money stock at zero debasement (normalised)
const gFiscal = ref(0.35)   // current fiscal pressure g

// Laffer curve: s(d) = d(1-d)·M
function laffer(d: number, M: number): number { return d * (1 - d) * M }

const sMax  = computed(() => M_money.value / 4)           // peak seigniorage
const dStar = computed(() => 0.5)                          // argmax of laffer (h = 1 − d* = 1/2)
const gStar = computed(() => tauMax.value + sMax.value)   // fiscal threshold

// For given g, minimum debasement needed: solve d(1-d)M = s = g - τ_max
// Quadratic: Md² - Md + s = 0  → d = (1 ± √(1 - 4s/M)) / 2
function dMin(g: number): number | null {
  const s = g - tauMax.value
  if (s <= 0) return 0
  const disc = 1 - 4 * s / M_money.value
  if (disc < 0) return null   // infeasible (g > g*)
  return (1 - Math.sqrt(disc)) / 2
}
function dMax(g: number): number | null {
  const s = g - tauMax.value
  if (s <= 0) return 0
  const disc = 1 - 4 * s / M_money.value
  if (disc < 0) return null
  return (1 + Math.sqrt(disc)) / 2
}

// Current regime status: budget feasibility (a competitive-equilibrium condition, not credibility)
const dMinCur  = computed(() => dMin(gFiscal.value))
const feasible = computed(() => dMinCur.value !== null)

// Laffer chart
const SVG1_W = 500, SVG1_H = 280
const mg1 = { top: 20, right: 24, bottom: 44, left: 56 }

const xS1 = computed(() => d3.scaleLinear([0, 1], [mg1.left, SVG1_W - mg1.right]))
const yS1 = computed(() => d3.scaleLinear([0, sMax.value * 1.15], [SVG1_H - mg1.bottom, mg1.top]))

// Laffer curve path
const lafferPath = computed(() => {
  const pts = d3.range(0, 1.01, 0.01).map(d => [xS1.value(d), yS1.value(laffer(d, M_money.value))])
  return pts.map((p, i) => `${i === 0 ? 'M' : 'L'}${p[0].toFixed(1)},${p[1].toFixed(1)}`).join(' ')
})

// Horizontal lines: s_needed = g - τ_max, and s_max
const sNeeded = computed(() => Math.max(0, gFiscal.value - tauMax.value))
const yNeeded = computed(() => yS1.value(sNeeded.value))
const yPeak   = computed(() => yS1.value(sMax.value))

// Shaded feasible region (below Laffer, above s_needed)
const feasibleShade = computed(() => {
  if (!feasible.value) return ''
  const pts = d3.range(0, 1.01, 0.01).map(d => ({
    d, s: laffer(d, M_money.value)
  })).filter(p => p.s >= sNeeded.value)
  if (!pts.length) return ''
  const first = pts[0], last = pts[pts.length - 1]
  const topPath = pts.map((p, i) =>
    `${i === 0 ? 'M' : 'L'}${xS1.value(p.d).toFixed(1)},${yS1.value(p.s).toFixed(1)}`).join(' ')
  return topPath +
    ` L${xS1.value(last.d).toFixed(1)},${yNeeded.value.toFixed(1)}` +
    ` L${xS1.value(first.d).toFixed(1)},${yNeeded.value.toFixed(1)} Z`
})

// Intersection points (d where laffer(d)=s_needed)
const dMinPt = computed(() => dMin(gFiscal.value))
const dMaxPt = computed(() => dMax(gFiscal.value))

const xTicks1 = computed(() =>
  d3.ticks(0, 1, 6).map(v => ({ v: v.toFixed(1), x: xS1.value(v), y: SVG1_H - mg1.bottom })))
const yTicks1 = computed(() =>
  d3.ticks(0, sMax.value * 1.1, 5).map(v => ({ v: v.toFixed(2), x: mg1.left, y: yS1.value(v) })))

// ── Section 2: Roman Debasement Application ──────────────────────────────────
// Historical data: denarius fineness % over time
// Sources: Walker (1976), Butcher & Ponting (2014), NGC Ancients (post-235)
// `fineness` = silver content in % (a level), not Chang's h (a per-period money-growth ratio).
const romanData: Array<{label: string; year: number; fineness: number; regime: string}> = [
  { label: 'Augustus',      year: -27, fineness: 97,  regime: 'stable' },
  { label: 'Tiberius',      year:  14, fineness: 98,  regime: 'stable' },
  { label: 'Claudius',      year:  43, fineness: 98,  regime: 'stable' },
  { label: 'Nero',          year:  64, fineness: 90,  regime: 'stable' },
  { label: 'Domitian',      year:  85, fineness: 98,  regime: 'stable' },
  { label: 'Trajan',        year: 105, fineness: 93,  regime: 'stable' },
  { label: 'Hadrian',       year: 125, fineness: 87,  regime: 'stable' },
  { label: 'Ant. Pius',     year: 150, fineness: 79,  regime: 'erosion' },
  { label: 'M. Aurelius',   year: 175, fineness: 75,  regime: 'erosion' },
  { label: 'Commodus',      year: 190, fineness: 74,  regime: 'erosion' },
  { label: 'Septimius S.',  year: 205, fineness: 56,  regime: 'erosion' },
  { label: 'Caracalla',     year: 215, fineness: 52,  regime: 'erosion' },
  { label: 'Gordian III',   year: 241, fineness: 40,  regime: 'collapse' },
  { label: 'Trajan Decius', year: 250, fineness: 41,  regime: 'collapse' },
  { label: 'Treb. Gallus',  year: 252, fineness: 35,  regime: 'collapse' },
  { label: 'Valerian',      year: 255, fineness: 20,  regime: 'collapse' },
  { label: 'Gallienus',     year: 264, fineness:  5,  regime: 'collapse' },
  { label: 'Gallienus late',year: 267, fineness:  2,  regime: 'collapse' },
  { label: 'Aurelian',      year: 274, fineness:  5,  regime: 'collapse' },
  { label: 'Diocl. (rad.)', year: 289, fineness:  0,  regime: 'collapse' },
  { label: 'Diocl. (arg.)', year: 296, fineness: 95,  regime: 'recommit' },
]

// Model line (stylised mapping, app-specific): fineness_t = 100·(1 − d_min(g_t)) = 100·h_t,
// i.e. the coin is read as carrying the silver share h of the budget-feasible
// low-debasement root d_min(g_t).
// Stable: g_t well below g* → d_min small, fineness high
// Erosion: g_t approaches g* → d_min rises toward 1/2, fineness falls toward 50%
// Collapse: g_t > g* → no d balances the budget (Ω = ∅); plotted as 0
// Recommitment: Diocletian reduces g + introduces argenteus at 95% silver

// Slider: fiscal shock scale (shifts g_t path)
const antoninePlague = ref(0.10)  // fiscal shock from Antonine Plague (165 CE)
const crisisShock    = ref(0.20)  // fiscal shock from 3rd century crisis (235+)

// Compute model g_t path
const yearRange = [-27, 305]
function modelGt(year: number, g0: number, plague: number, crisis: number): number {
  let g = g0
  if (year >= 165) g += plague * Math.min((year - 165) / 70, 1)
  if (year >= 235) g += crisis * Math.min((year - 235) / 40, 1)
  if (year >= 285) g -= crisis * 0.7 * Math.min((year - 285) / 20, 1)  // Diocletian reform
  return Math.max(g, 0)
}

const g0Base = computed(() => tauMax.value)  // baseline fiscal pressure = just τ_max (no seigniorage)

// Model fineness (100·h = 100·(1 − d_min)) at each data point
const modelPts = computed(() => {
  const plague = antoninePlague.value
  const crisis = crisisShock.value
  const g0 = g0Base.value
  return romanData.map(d => {
    const g = modelGt(d.year, g0, plague, crisis)
    const dm = dMin(g)
    return {
      ...d,
      gModel: g,
      finenessModel: dm !== null ? Math.max(0, (1 - dm) * 100) : 0,  // 100·h, as fineness %
      feasModel: dm !== null,
    }
  })
})

// SVG for Roman chart
const SVG2_W = 640, SVG2_H = 320
const mg2 = { top: 28, right: 24, bottom: 44, left: 56 }

const xS2 = computed(() => d3.scaleLinear(yearRange, [mg2.left, SVG2_W - mg2.right]))
const yS2 = computed(() => d3.scaleLinear([0, 105], [SVG2_H - mg2.bottom, mg2.top]))

// Model line (smoothed)
const modelLinePts = computed(() => {
  const plague = antoninePlague.value
  const crisis = crisisShock.value
  const g0 = g0Base.value
  return d3.range(-27, 306, 5).map(yr => {
    const g = modelGt(yr, g0, plague, crisis)
    const dm = dMin(g)
    const finPct = dm !== null ? Math.max(0, (1 - dm) * 100) : 0
    return [xS2.value(yr), yS2.value(finPct)]
  })
})
const modelLinePath = computed(() =>
  modelLinePts.value.map((p, i) =>
    `${i === 0 ? 'M' : 'L'}${p[0].toFixed(1)},${p[1].toFixed(1)}`).join(' '))

// Regime colours
function regimeColor(regime: string): string {
  if (regime === 'stable')   return colors.cyan
  if (regime === 'erosion')  return colors.yellow
  if (regime === 'collapse') return colors.magenta
  return colors.green  // recommit
}

// Key date vertical lines
const keyDates = [
  { year: 27, label: 'Augustus', color: '#aaa' },
  { year: 165, label: 'Plague', color: colors.yellow },
  { year: 235, label: 'Crisis', color: colors.magenta },
  { year: 285, label: 'Diocletian', color: colors.green },
]

const xTicks2 = computed(() =>
  d3.ticks(yearRange[0], yearRange[1], 8).map(v => ({
    v: v < 0 ? `${Math.abs(v)}BCE` : `${v}CE`, x: xS2.value(v), y: SVG2_H - mg2.bottom
  })))
const yTicks2 = computed(() =>
  [0, 20, 40, 60, 80, 100].map(v => ({ v: `${v}%`, x: mg2.left, y: yS2.value(v) })))

// Note: at g = g*, d_min = d* = 1/2, so the model line never sits strictly between
// 50% and 0% fineness — past g* it drops from 50% to the Ω = ∅ value 0.

// Equations
const eqLaffer = 's(d) = d\\,m(d) = d(1-d)M,\\quad d \\equiv 1-h,\\quad s^* = \\tfrac{M}{4}\\ \\text{at}\\ d^* = \\tfrac{1}{2}'
const eqGStar  = 'g^* = \\tau_{\\max} + s^* = \\tau_{\\max} + \\tfrac{M}{4}'
const eqOmega  = '\\Omega = \\bigl\\{\\theta \\in \\mathbb{R} : \\theta = u^\\prime(f(x_0))(m_0 + x_0)\\ \\text{for some } (\\vec m, \\vec x, \\vec h) \\in CE\\bigr\\}'
const eqDOmega = '\\begin{aligned} D(Z) &= \\bigl\\{(w,\\theta) : \\exists\\, h \\in CE_\\pi^0,\\ (m,x,w^\\prime,\\theta^\\prime)(h) \\in [0,\\bar m]\\times X \\times Z \\text{ with (25.6.6)--(25.6.9)}\\bigr\\} \\\\ \\tilde D(Z) &= \\bigl\\{(w,\\theta) : \\exists\\, \\hat h \\in CE_\\pi^0 \\text{ with (25.7.1)--(25.7.2) and, } \\forall\\, h \\in CE_\\pi^0,\\ \\text{(25.7.3)--(25.7.5)}\\bigr\\} \\end{aligned}'
// Additional Ch25 equations from catalog
const eqHHUtil    = '\\sum_{t=0}^{\\infty}\\beta^t\\bigl[u(c_t)+v(q_t M_t)\\bigr]'
const eqGovBC     = '-x_t = m_t(1-h_t), \\qquad h_t \\equiv \\frac{M_{t-1}}{M_t}'
const eqTheta     = '\\theta_{t+1} \\equiv u^\\prime(f(x_{t+1}))\\,m_{t+1}\\,h_{t+1}'
const eqJBell     = 'J(\\theta) = \\max_{m,x,h,\\theta^\\prime}\\left\\{u(f(x))+v(m)+\\beta J(\\theta^\\prime)\\right\\}'
const eqJConst1   = '\\theta \\leq u^\\prime(f(x))x + v^\\prime(m)m + \\beta\\theta^\\prime, \\quad =\\text{ if }m<\\bar{m}'
const eqJConst2   = '\\theta = u^\\prime(f(x))(m+x)'
const eqDw1       = 'w = u(f(x(h)))+v(m(h))+\\beta w^\\prime(h)'
const eqDtheta    = '\\theta = u^\\prime(f(x(h)))(m(h)+x(h))'
const eqSustIC    = 'w \\geq u(f(x(h)))+v(m(h))+\\beta w^\\prime(h) \\quad\\forall\\,h\\in CE_\\pi^0'
const eqSustPlan  = 'h_t=h(\\theta_t),\\; m_t=m(\\theta_t),\\; x_t=x(\\theta_t),\\; \\theta_{t+1}=\\Psi(\\theta_t)'

// ═══════════════════════════════════════════════════════════════
// SECTION 3: STATIONARY COMPETITIVE EQUILIBRIA OF CHANG'S MODEL (§25.2–25.3)
// Illustrative forms: u(c) = ln c, f(x) = 180 − (κx)², v(m) = (1/500)(m̄ m − m²/2)^{1/2}.
// Constant h: x = m(h − 1) (25.6.8); Euler (25.2.6) at equality ⇒ (1 − βh) u'(f(x)) = v'(m).
// ═══════════════════════════════════════════════════════════════

const chBeta = ref(0.8)
const chMbar = ref(30)
const chKappa = ref(0.4)
const chH = ref(1.0)
const CH_A = 1 / 500

function chModel(beta: number, mbar: number, kap: number) {
  const f = (x: number) => 180 - (kap * x) ** 2
  const v = (m: number) => CH_A * Math.sqrt(Math.max(mbar * m - 0.5 * m * m, 0))
  const vp = (m: number) => CH_A * 0.5 * (mbar - m) / Math.sqrt(mbar * m - 0.5 * m * m)
  const hF = 1 / beta   // Friedman rule
  function stat(h: number) {
    let m: number
    if (h >= hF - 1e-12) m = mbar   // satiation: the Euler inequality holds strictly
    else {
      const F = (mm: number) => vp(mm) - (1 - beta * h) / f(mm * (h - 1))
      let lo = 1e-9, hi = mbar
      for (let k = 0; k < 70; k++) { const mid = 0.5 * (lo + hi); if (F(mid) > 0) lo = mid; else hi = mid }
      m = 0.5 * (lo + hi)
    }
    const x = m * (h - 1), y = f(x)
    return { h, m, x, y, theta: (m + x) / y, flow: Math.log(y) + v(m), w: (Math.log(y) + v(m)) / (1 - beta) }
  }
  return { f, v, vp, hF, stat }
}

const chM = computed(() => chModel(chBeta.value, chMbar.value, chKappa.value))
const chHmin = 0.8
const chGrid = computed(() => {
  const M = chM.value, out = []
  for (let i = 0; i <= 160; i++) out.push(M.stat(chHmin + (M.hF - chHmin) * i / 160))
  return out
})
const chBest = computed(() => chGrid.value.reduce((a, b) => (b.w > a.w ? b : a)))
const chHcur = computed(() => Math.min(chH.value, chM.value.hF))
const chCur = computed(() => chM.value.stat(chHcur.value))

const chMXSeries = computed((): PlotSeries[] => [
  { name: 'real balances m(h)', points: chGrid.value.map((s) => [s.h, s.m]), color: colors.cyan, width: 2.4 },
  { name: 'taxes x(h) = m(h − 1)', points: chGrid.value.map((s) => [s.h, s.x]), color: colors.accent, width: 2.2 },
])
const chWSeries = computed((): PlotSeries[] => [
  { name: 'stationary value w(h)', points: chGrid.value.map((s) => [s.h, s.w]), color: colors.green, width: 2.4 },
])
const chWMarkers = computed((): PlotMarker[] => {
  const B = chBest.value, F = chGrid.value[chGrid.value.length - 1], C = chCur.value
  return [
    { x: B.h, y: B.w, label: 'best stationary h', color: colors.yellow, r: 5.5 },
    { x: F.h, y: F.w, label: 'Friedman rule', color: colors.magenta, r: 5 },
    { x: C.h, y: C.w, label: 'chosen h', color: colors.cyan, r: 4.5 },
  ]
})

// ── Worked example 1: one stationary equilibrium
const chWE1 = computed((): ExampleStep[] => {
  const M = chM.value, s = chCur.value, b = chBeta.value, mbar = chMbar.value, k = chKappa.value
  const sat = s.h >= M.hF - 1e-12
  return [
    { title: 'Budget constraint (25.6.8)', text: `Hold inverse money growth constant at $h = ${fmt(s.h, 3)}$ (money grows at gross rate $1/h = ${fmt(1 / s.h, 4)}$). Taxes must cover the shrinkage of real balances:`, latex: `x = m(h - 1) = ${fmt(s.h - 1, 3)}\\,m` },
    sat
      ? { title: 'Money demand (25.2.6)', text: 'At the Friedman rule $1 - \\beta h = 0$, so the left side of the Euler inequality must be non-positive: households hold the satiation level.', latex: `m = \\bar m = ${fmt(mbar, 2)}` }
      : { title: 'Money demand (25.2.6)', text: 'With constant $h$, $\\theta_{t+1} = u\'(f(x))\\,m\\,h$ in every period, and the Euler equation (25.2.6) at equality becomes', latex: `(1-\\beta h)\\,u'(f(x)) = v'(m) \\;\\Longrightarrow\\; \\frac{${fmt(1 - b * s.h, 4)}}{180 - (${fmt(k, 2)}x)^2} = \\frac{\\bar m - m}{1000\\sqrt{\\bar m m - m^2/2}}`, result: `m = ${fmt(s.m, 4)}` },
    { title: 'Taxes and output', latex: `x = ${fmt(s.x, 4)}, \\qquad c = f(x) = 180 - (${fmt(k, 2)} \\times ${fmt(s.x, 3)})^2 = ${fmt(s.y, 4)}` },
    { title: 'Promised marginal utility (25.3.1)', latex: `\\theta = u'(f(x))(m + x) = \\frac{${fmt(s.m + s.x, 4)}}{${fmt(s.y, 3)}}`, result: `\\theta = ${fmt(s.theta, 5)}` },
    { title: 'Value', latex: `w = \\frac{\\ln f(x) + v(m)}{1-\\beta} = \\frac{${fmt(Math.log(s.y), 5)} + ${fmt(M.v(s.m), 5)}}{${fmt(1 - b, 2)}} = ${fmt(s.w, 5)}` },
  ]
})

// ── Worked example 2: Friedman rule vs best stationary policy
const chWE2 = computed((): ExampleStep[] => {
  const M = chM.value, b = chBeta.value, F = chGrid.value[chGrid.value.length - 1], B = chBest.value
  const s1 = M.stat(1)
  return [
    { title: 'Friedman rule', text: `Set $h = 1/\\beta = ${fmt(M.hF, 4)}$: money shrinks at the rate of time preference and real balances reach $\\bar m$. The contraction must be financed with taxes:`, latex: `x = \\bar m(1/\\beta - 1) = ${fmt(F.x, 4)}, \\quad f(x) = ${fmt(F.y, 4)}, \\quad w = ${fmt(F.w, 5)}` },
    { title: 'Constant money supply', text: 'At $h = 1$ no taxes are needed, output is at its maximum 180, but money is costly to hold:', latex: `m = ${fmt(s1.m, 4)}, \\quad x = 0, \\quad w = ${fmt(s1.w, 5)}` },
    { title: 'Best constant h', text: 'Searching over a grid of constant $h \\in [0.8, 1/\\beta]$:', latex: `h^* = ${fmt(B.h, 4)}, \\quad m = ${fmt(B.m, 4)}, \\quad x = ${fmt(B.x, 4)}, \\quad w = ${fmt(B.w, 5)}`, result: `h^* = ${fmt(B.h, 4)}` },
    { title: 'Interpretation', text: `Near $h^*$, a little more deflation raises the liquidity value $v(m)$ by as much as the extra tax distortion lowers $\\ln f(x)$. The Friedman rule loses $${fmt(B.w - F.w, 5)}$ relative to $h^*$ because taxes are distorting (unless $\\kappa$ is tiny). With $\\beta = ${fmt(b, 2)}$ the gap shrinks as $\\kappa$ falls.` },
  ]
})
</script>

<template>
  <div class="ch25-wrap">

    <header class="ch-header">
      <div class="ch-num mono">Chapter 25</div>
      <h1 class="ch-title">Credible Government Policies II</h1>
      <p class="ch-subtitle">Chang monetary model, APS set-valued operator, seigniorage Laffer, trust as state variable</p>
    </header>

    <ChapterIntro
      overview="Chapter 25 continues the analysis of credibility, focusing on recursive methods for characterizing the set of sustainable equilibria. The Abreu-Pearce-Stacchetti (APS) algorithm computes the entire set of equilibrium payoffs by iterating a set-valued operator, giving both the best and worst sustainable outcomes."
      :keyIdeas="[
        'The APS operator maps a set W of continuation payoffs into a new set B(W): payoffs achievable today given that continuation values must lie in W. The fixed point W* = B(W*) is the set of all subgame-perfect equilibrium payoffs.',
        'Best sustainable value: the highest payoff in the sustainable set is the best a government without commitment can achieve, supported by the harshest credible punishment. It reaches the Ramsey value only if β is high enough — in Chang’s examples the sustainable set grows as β rises from .3 to .8.',
        'Worst equilibrium: the lowest payoff in W* is the harshest credible punishment. The spread between best and worst determines how much cooperation is sustainable — wider spread means more scope for reputation.',
        'Recursive characterization: APS shows that the set W* can be computed by iterating B(·) from any initial set containing W*. This provides a constructive algorithm for finding all sustainable equilibria — analogous to value function iteration.'
      ]"
    />

    <!-- ══ Section 1: Seigniorage Laffer + Fiscal Threshold ════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Fiscal Feasibility in a Chang-Style Model: The Seigniorage Laffer Curve</h2>
      <p class="section-desc">
        In the book, Chang's government chooses h<sub>t</sub> = M<sub>t−1</sub>/M<sub>t</sub> (inverse money growth) and
        seigniorage is −x = m(1 − h) (25.2.4). This panel is an app-specific reduced form: it
        writes d ≡ 1 − h for the <em>debasement (new-issue) rate</em>, assumes money demand
        m = hM = (1 − d)M, and adds an expenditure need g financed by taxes up to τ_max plus seigniorage,
        g = τ + s(d), with the <em>seigniorage Laffer curve</em> s(d) = d(1 − d)M. The fiscal threshold
        g* = τ_max + M/4 is the point beyond which no debasement rate balances the budget: no competitive
        equilibrium exists, so Ω = ∅. This is a feasibility collapse, not a credibility one — credibility
        (Chang's D̃ operator) is a further restriction inside the competitive-equilibrium set.
        The <span :style="{color: colors.green}">green shaded region</span> shows budget-feasible (d, s) pairs
        for the current fiscal pressure g.
      </p>

      <div class="s1-layout">
        <div class="controls-col">
          <SliderControl label="g \text{ (fiscal)}" :min="0.15" :max="0.55" :step="0.01" v-model="gFiscal" />
          <SliderControl label="\tau_{max} \text{ (max tax)}" :min="0.1" :max="0.4" :step="0.01" v-model="tauMax" />
          <SliderControl label="M \text{ (money stock)}" :min="0.5" :max="2" :step="0.05" v-model="M_money" />

          <div class="stat-grid2">
            <div class="stat-card">
              <span class="stat-label">g* (threshold)</span>
              <span class="stat-value" :style="{color: colors.accent}">{{ gStar.toFixed(3) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">s* (max seigniorage)</span>
              <span class="stat-value" :style="{color: colors.cyan}">{{ sMax.toFixed(3) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">s needed (g−τ)</span>
              <span class="stat-value" :style="{color: sNeeded > sMax ? colors.magenta : colors.yellow}">{{ sNeeded.toFixed(3) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">Ω nonempty?</span>
              <span class="stat-value" :style="{color: feasible ? colors.green : colors.magenta}">
                {{ feasible ? 'Yes' : 'Collapsed' }}
              </span>
            </div>
          </div>

          <div class="regime-card2" :class="feasible ? 'regime-ok' : 'regime-fail'">
            <div>
              <div class="regime-title">
                {{ feasible ? `g = ${gFiscal.toFixed(2)} < g* = ${gStar.toFixed(2)}` : `g = ${gFiscal.toFixed(2)} > g* = ${gStar.toFixed(2)}` }}
              </div>
              <div class="regime-sub">
                {{ feasible ? `Budget-feasible debasement rates: d ∈ [${dMinPt?.toFixed(2)}, ${dMaxPt?.toFixed(2)}]` : 'No debasement rate balances the budget: no competitive equilibrium, Ω = ∅' }}
              </div>
            </div>
          </div>
        </div>

        <!-- Laffer chart -->
        <svg viewBox="0 0 500 280" style="width:100%; height:auto">
          <!-- Feasible region -->
          <path v-if="feasibleShade" :d="feasibleShade" :fill="colors.green" opacity="0.18" />
          <!-- Grid -->
          <line v-for="t in xTicks1" :key="'gx1'+t.v"
            :x1="t.x" :y1="mg1.top" :x2="t.x" :y2="SVG1_H-mg1.bottom"
            stroke="#1e1e1e" stroke-width="0.8" />
          <line v-for="t in yTicks1" :key="'gy1'+t.v"
            :x1="mg1.left" :y1="t.y" :x2="SVG1_W-mg1.right" :y2="t.y"
            stroke="#1e1e1e" stroke-width="0.8" />
          <!-- s_max line -->
          <line :x1="mg1.left" :y1="yPeak" :x2="SVG1_W-mg1.right" :y2="yPeak"
            :stroke="colors.cyan" stroke-width="1.2" stroke-dasharray="5,3" />
          <text :x="SVG1_W-mg1.right-2" :y="yPeak-4" text-anchor="end" :fill="colors.cyan" font-size="10">s*</text>
          <!-- s_needed line -->
          <line v-if="sNeeded > 0" :x1="mg1.left" :y1="yNeeded" :x2="SVG1_W-mg1.right" :y2="yNeeded"
            :stroke="sNeeded > sMax ? colors.magenta : colors.yellow" stroke-width="1.5"
            :stroke-dasharray="sNeeded > sMax ? '3,3' : '6,4'" />
          <text v-if="sNeeded > 0" :x="mg1.left+4" :y="yNeeded-4"
            :fill="sNeeded > sMax ? colors.magenta : colors.yellow" font-size="10">
            s = g−τ = {{ sNeeded.toFixed(2) }}
          </text>
          <!-- Laffer curve -->
          <path :d="lafferPath" :stroke="colors.accent" stroke-width="2.5" fill="none" />
          <!-- Peak dot -->
          <circle :cx="xS1(0.5)" :cy="yPeak" r="5" :fill="colors.accent" />
          <text :x="xS1(0.5)+6" :y="yPeak-6" fill="#ccc" font-size="10">d*=0.5 (h=0.5)</text>
          <!-- Intersection dots -->
          <circle v-if="dMinPt !== null" :cx="xS1(dMinPt)" :cy="yNeeded" r="5" :fill="colors.green" />
          <circle v-if="dMaxPt !== null" :cx="xS1(dMaxPt)" :cy="yNeeded" r="5" :fill="colors.yellow" />
          <!-- g* indicator -->
          <text :x="SVG1_W-mg1.right-4" :y="mg1.top+14" text-anchor="end"
            :fill="colors.accent" font-size="10" font-weight="600">
            g* = {{ gStar.toFixed(2) }}
          </text>
          <!-- Axes -->
          <line :x1="mg1.left" :y1="SVG1_H-mg1.bottom" :x2="SVG1_W-mg1.right" :y2="SVG1_H-mg1.bottom" stroke="#555" stroke-width="1.5" />
          <line :x1="mg1.left" :y1="mg1.top" :x2="mg1.left" :y2="SVG1_H-mg1.bottom" stroke="#555" stroke-width="1.5" />
          <g v-for="t in xTicks1" :key="'tx1'+t.v">
            <text :x="t.x" :y="SVG1_H-mg1.bottom+14" text-anchor="middle" fill="#888" font-size="10">{{ t.v }}</text>
          </g>
          <g v-for="t in yTicks1" :key="'ty1'+t.v">
            <text :x="mg1.left-6" :y="t.y+4" text-anchor="end" fill="#888" font-size="10">{{ t.v }}</text>
          </g>
          <text :x="SVG1_W/2" :y="SVG1_H-4" text-anchor="middle" fill="#aaa" font-size="12">d = 1 − h — debasement rate (0 = no new issue)</text>
          <text :x="mg1.left-42" :y="SVG1_H/2+4" text-anchor="middle" fill="#aaa" font-size="12"
            :transform="`rotate(-90,${mg1.left-42},${SVG1_H/2})`">s(d) — seigniorage revenue</text>
        </svg>
      </div>

      <div class="eq-row">
        <EquationCard
          label="Seigniorage Laffer"
          :latex="eqLaffer"
          description="Stylised seigniorage Laffer curve used by the chart: revenue from the debasement rate d = 1 − h on a real money base that shrinks as debasement rises."
          purpose="Gives a reduced-form revenue curve mapping the debasement rate d into seigniorage, with a revenue-maximising peak. It is the book's seigniorage −x = m(1 − h) (25.2.4) written with d = 1 − h and an assumed money demand m(d) = (1 − d)M."
          intuition="Revenue is rate × base: the debasement rate d multiplies a real money base (1 − d)M that the public runs down as debasement rises. Revenue rises with d at first, but beyond d* = 1/2 (h = 1/2) the eroding base dominates, so s* = M/4 is the most the mint can ever raise; a larger M scales the whole curve up. In Chang's model m is pinned down by the household Euler condition (25.2.6), not by this linear rule, so the curve is an illustration rather than the book's equilibrium mapping."
          notation="s(d) — seigniorage revenue at debasement rate d; d — debasement (new-issue) rate, d ≡ 1 − h = (M_t − M_{t−1})/M_t, 0 = no new issue; h — the book's inverse money growth M_{t−1}/M_t; m(d) — real balances held at debasement rate d; M — real money stock at zero debasement; s^* — peak seigniorage; d^* — revenue-maximising debasement rate"
        />
        <EquationCard
          label="Fiscal threshold"
          :latex="eqGStar"
          description="Largest expenditure that maximum taxes plus peak seigniorage can finance."
          purpose="Marks the spending level beyond which no debasement rate balances g = τ + s(d): the reduced-form model then has no competitive equilibrium, so Ω = ∅."
          intuition="For g ≤ τ_max no debasement is needed; for τ_max ≤ g ≤ g*, the shortfall g − τ_max lies under the Laffer curve and is covered by the smaller root d = [1 − √(1 − 4(g − τ_max)/M)]/2, the low-debasement (high-h) side of the curve. As g approaches g* that root climbs to d* = 1/2; above g* no debasement rate balances the budget. More tax capacity τ_max or a larger money base M pushes the threshold out. g, τ_max and M are app constructs: Chang's government has no exogenous spending, and its budget is just −x = m(1 − h)."
          notation="g^* — fiscal threshold (maximum financeable expenditure); \tau_{\max} — maximum tax revenue; s^* — peak seigniorage; M — real money stock"
        />
        <EquationCard
          label="Ω: competitive-equilibrium θ set (§25.6)"
          :latex="eqOmega"
          description="Chang's set of initial promised marginal utilities of money θ that some competitive equilibrium delivers. No credibility requirement."
          purpose="Collects every θ = u′(f(x₀))(m₀ + x₀) attainable at the start of some competitive equilibrium. It is the state space of the recursive representation (25.5.1) and the set from which promises θ′ must be drawn in (25.6.2)."
          intuition="Ω imposes only competitive-equilibrium conditions — household optimality (25.2.6), the budget (25.2.4) and the bounds in E — and nothing about whether the government wants to carry the plan out. Chang shows Ω is a nonempty compact subset of ℝ₊ and computes it by iterating a monotone operator from a large initial guess. Credibility enters later, through Chang's D̃(Z) on (w, θ) pairs. In the app's reduced form, g > g* empties the competitive-equilibrium set, so Ω = ∅: the collapse in the chart is a budget-feasibility collapse, not a loss of credibility."
          notation="\Omega — set of initial marginal utilities of money attainable in some competitive equilibrium; \theta — promised marginal utility of money ('trust' in this app); u^\prime(f(x_0)) — marginal utility of time-0 consumption c_0 = f(x_0); m_0 — time-0 real balances; x_0 — time-0 net tax collections; (\vec m, \vec x, \vec h) — sequences of real balances, net taxes and inverse money growth; CE — set of competitive-equilibrium sequences"
        />
        <EquationCard
          label="D(Z) and Chang's D̃(Z)"
          :latex="eqDOmega"
          description="APS-style operators on (w, θ) pairs: D(Z) generates competitive-equilibrium pairs; Chang's D̃(Z) adds the government's incentive constraint."
          purpose="Monetary analogue of Ch. 24's B(W): given candidate continuation pairs (w′, θ′) in Z ⊂ W × Ω, return the pairs (w, θ) deliverable today. D (§25.6.2) imposes only competitive-equilibrium conditions; D̃ (§25.7) also requires that the prescribed action ĥ beat every one-shot deviation h."
          intuition="D(Z) asks for one action h with a household response m(h), taxes x(h) and a continuation (w′, θ′) ∈ Z satisfying (25.6.6)–(25.6.9); its largest fixed point is S, the set of all competitive-equilibrium pairs. D̃(Z) asks for a prescribed ĥ satisfying (25.7.1)–(25.7.2) and, for every alternative h, a response and continuation in Z satisfying the incentive constraint (25.7.3) plus (25.7.4)–(25.7.5); its largest fixed point is the smaller set of pairs supported by sustainable plans. Both operators are monotone, so iterating from a large enough initial set converges, as with B(W); the fixed point of D is a good starting set for D̃."
          notation="D(Z) — operator without incentive constraint (§25.6.2); \tilde D(Z) — Chang's operator with incentive constraint (§25.7); Z — candidate set of continuation pairs, a subset of W × Ω; w — promised household value; \theta — promised marginal utility of money; h — inverse money growth M_{t−1}/M_t; \hat h — action the plan prescribes; CE_\pi^0 — first-period h consistent with some competitive equilibrium; m(h) — real balances chosen after h; x(h) — net taxes after h; w^\prime, \theta^\prime — continuation pair drawn from Z; \bar m — upper bound on real balances; X — set of feasible tax collections"
        />
      </div>

      <div class="eq-grid">
        <EquationCard
          label="Household objective (Chang)"
          :latex="eqHHUtil"
          tag="25.2.1"
          description="Utility over consumption and real money balances — money-in-utility setup"
          purpose="Household preferences in Chang's model: utility from consumption and from real money balances q_tM_t."
          intuition="Money in the utility function is a shortcut for the transaction services of money. The household's first-order condition q_t[u′(c_t) − v′(m_t)] ≤ βu′(c_{t+1})q_{t+1} says that the consumption given up to hold money must be repaid by its liquidity yield v′ today plus the consumption value of that money tomorrow; it holds with equality unless real balances hit the bound m̄. v has a satiation level m^f with v′(m^f) = 0."
          notation="\beta — discount factor; u(c_t) — utility of consumption; v(q_t M_t) — utility of real balances m_t = q_t M_t; c_t — consumption; q_t — value of money (reciprocal of the price level); M_t — nominal balances carried out of t"
        />
        <EquationCard
          label="Government budget (seigniorage)"
          :latex="eqGovBC"
          tag="25.2.4"
          description="Seigniorage finances net transfers: −x_t = m_t(1 − h_t), where h_t = M_{t−1}/M_t is inverse money growth."
          color="yellow"
          purpose="The government budget constraint −x_t = q_t(M_t − M_{t−1}) rewritten with real balances m_t = q_tM_t and inverse money growth h_t."
          intuition="There is no separate spending: net tax collections x_t plus seigniorage sum to zero. When h_t < 1 the money supply grows, seigniorage m_t(1 − h_t) is positive and finances transfers (x_t < 0); when h_t > 1 the government retires money, which needs positive distorting taxes. Low h means fast money growth and inflation; high h means contraction and deflation. Chang's benevolent government wants gradual deflation to raise real balances but must pay for it with distorting taxes. The Laffer panel above uses the debasement rate d = 1 − h."
          notation="x_t — net tax collections (negative = transfers); h_t — inverse money growth M_{t−1}/M_t; m_t — real balances q_tM_t; M_t — nominal money supply; m_t(1 − h_t) — real seigniorage revenue"
        />
        <EquationCard
          label="Promised marginal utility of money θ"
          :latex="eqTheta"
          tag="25.2.7"
          description="θ_{t+1}: the consumption value of the real balances carried into t+1 — Chang's 'marginal utility of real balances'."
          color="magenta"
          purpose="Defines Chang's state variable θ, the single number through which the future affects today's demand for money."
          intuition="With θ, the Euler inequality becomes m_t[u′(f(x_t)) − v′(m_t)] ≤ βθ_{t+1} (25.2.8): the whole future path of (x, m, h) affects today's real balances only through the scalar θ_{t+1}. A high θ_{t+1} means money carried forward will be valuable — high real balances or low money growth (high h) next period — so households hold more money today. That is why the app calls θ 'trust': it summarises what the public expects about future monetary restraint. The set of attainable θ's is Ω."
          notation="\theta_{t+1} — promised marginal utility of money for t+1; u^\prime(f(x)) — marginal utility of consumption, with c = f(x); f(x) — output as a function of net tax collections x (taxes distort: f″ < 0, f(x) = f(−x)); m_{t+1} — real balances; h_{t+1} — inverse money growth M_t/M_{t+1}"
        />
        <EquationCard
          label="Continuation Ramsey Bellman J(θ)"
          :latex="eqJBell"
          tag="25.3.3"
          description="J(θ): value of continuation Ramsey plan given trust level θ"
          color="accent"
          purpose="The Bellman equation for the continuation Ramsey problem with trust θ as the state variable."
          intuition="J(θ) is the best household welfare a continuation Ramsey planner can deliver when it must honour the promised θ. It chooses real balances m, net taxes x, money growth h and the promise θ′ handed to its successor, subject to (25.3.4): delivering θ today and keeping households willing to hold m. Promising a higher θ′ (future restraint) supports larger real balances today but commits successors to costly deflation paid for with distorting taxes — the intertemporal trade-off at the heart of the chapter."
          notation="J(\theta) — continuation Ramsey value given promised θ; \theta — inherited promise (marginal utility of money); \theta^\prime — promise handed to the next planner; m — real balances; x — net tax collections; h — inverse money growth; u(f(x)) — utility of consumption c = f(x); v(m) — utility of real balances; \beta — discount factor"
        />
        <EquationCard
          label="Feasibility constraint"
          :latex="eqJConst1"
          tag="25.3.4a"
          description="Money demand: marginal utility gap bounded by discounted future trust"
          color="cyan"
          purpose="Recursive form of the household Euler inequality for money (25.3.2): restricts which current choices (m, x) and next-period promise θ′ are consistent with the inherited θ."
          intuition="Substituting θ = u′(f(x))(m + x) turns it into m[u′(f(x)) − v′(m)] ≤ βθ′: the consumption cost of holding real balances must be covered by their liquidity yield v′(m) plus the discounted value of money tomorrow. It holds with equality unless households are at the satiation bound m̄. Promising a higher θ′ (more valuable money tomorrow, i.e. future restraint) lets the planner sustain larger real balances today — this is how trust enters as a state variable."
          notation="\theta — inherited trust state (marginal utility of money); \theta^\prime — trust state promised for next period; u^\prime(f(x)) — marginal utility of consumption c = f(x); f(x) — output net of tax distortions; x — net tax collections; v^\prime(m) — marginal utility of real balances; m — real money balances; \bar{m} — upper bound on real balances; \beta — discount factor"
        />
        <EquationCard
          label="Implementability (θ definition)"
          :latex="eqJConst2"
          tag="25.3.4b"
          description="θ = u'(f(x))·(m+x): links trust to monetary quantities"
          color="green"
          purpose="Promise-keeping constraint: the continuation Ramsey planner must pick today’s (m, x) to deliver exactly the trust level θ promised by its predecessor."
          intuition="Using −x = m(1 − h), m + x = mh, so θ = u′(c)·m·h — the consumption value of the money balances carried into the period, matching (25.2.7). Delivering a high θ means making those balances valuable through high real balances or low money growth (high h), which may require distorting taxes x. The time-0 Ramsey planner chooses θ to maximise J(θ), while later planners must honour the inherited θ; that obligation is the source of the time-inconsistency studied in this chapter."
          notation="\theta — promised trust state (marginal utility of money); u^\prime(f(x)) — marginal utility of consumption; f(x) — output given tax collections x; m — real money balances; x — net taxes"
        />
      </div>
    </section>

    <!-- ══ Section 2: Roman Debasement Application ═════════════════════════ -->
    <section class="viz-section roman-section">
      <h2 class="section-title">
        Roman Empire Application: Denarius Fineness 27 BCE – 305 CE
      </h2>
      <p class="section-desc">
        Rome provides a complete lifecycle of a monetary regime. The app's reduced-form fiscal model
        (above, not Chang's model itself) reads it as:
        <strong>stable</strong> (g well below g*) → little debasement needed, high fineness;
        <strong>erosion</strong> as military expenditure pushes g → g*;
        <strong>collapse</strong> (g &gt; g*) → no budget-feasible plan, Ω = ∅;
        <strong>recommitment</strong> under Diocletian — argenteus at 95% silver (296 CE).
        Circles are historical metallurgical data (fineness, a level). The dashed line is a stylised
        mapping: fineness = 100·(1 − d_min(g_t)) = 100·h, using the budget-feasible low-debasement
        root d_min; it drops to 0 when g_t &gt; g*. Credibility in Chang's sense (D̃) would further
        restrict which feasible plans a government can actually commit to.
      </p>

      <div class="roman-controls">
        <SliderControl label="\Delta g \text{ (Antonine 165)}" :min="0" :max="0.3" :step="0.01" v-model="antoninePlague" />
        <SliderControl label="\Delta g \text{ (crisis 235)}" :min="0" :max="0.4" :step="0.01" v-model="crisisShock" />
      </div>

      <svg viewBox="0 0 640 320" style="width:100%;height:auto">
        <!-- Grid -->
        <line v-for="t in xTicks2" :key="'gx2'+t.v"
          :x1="t.x" :y1="mg2.top" :x2="t.x" :y2="SVG2_H-mg2.bottom"
          stroke="#1e1e1e" stroke-width="0.8" />
        <line v-for="t in yTicks2" :key="'gy2'+t.v"
          :x1="mg2.left" :y1="t.y" :x2="SVG2_W-mg2.right" :y2="t.y"
          stroke="#1e1e1e" stroke-width="0.8" />

        <!-- Phase background fills -->
        <!-- Stable: -27 to 165 -->
        <rect :x="xS2(-27)" :y="mg2.top" :width="xS2(165)-xS2(-27)" :height="SVG2_H-mg2.bottom-mg2.top"
          :fill="colors.cyan" opacity="0.04" />
        <!-- Erosion: 165 to 235 -->
        <rect :x="xS2(165)" :y="mg2.top" :width="xS2(235)-xS2(165)" :height="SVG2_H-mg2.bottom-mg2.top"
          :fill="colors.yellow" opacity="0.05" />
        <!-- Collapse: 235 to 285 -->
        <rect :x="xS2(235)" :y="mg2.top" :width="xS2(285)-xS2(235)" :height="SVG2_H-mg2.bottom-mg2.top"
          :fill="colors.magenta" opacity="0.06" />
        <!-- Recommit: 285 to 305 -->
        <rect :x="xS2(285)" :y="mg2.top" :width="xS2(305)-xS2(285)" :height="SVG2_H-mg2.bottom-mg2.top"
          :fill="colors.green" opacity="0.06" />

        <!-- Key date vertical lines -->
        <g v-for="d in keyDates" :key="d.year">
          <line :x1="xS2(d.year)" :y1="mg2.top" :x2="xS2(d.year)" :y2="SVG2_H-mg2.bottom"
            :stroke="d.color" stroke-width="1" stroke-dasharray="4,4" opacity="0.7" />
          <text :x="xS2(d.year)+3" :y="mg2.top+11" :fill="d.color" font-size="9">{{ d.label }}</text>
        </g>

        <!-- Model prediction line -->
        <path :d="modelLinePath" :stroke="colors.accent" stroke-width="1.5"
          fill="none" stroke-dasharray="8,4" opacity="0.8" />

        <!-- Historical data points -->
        <g v-for="pt in modelPts" :key="pt.year">
          <circle :cx="xS2(pt.year)" :cy="yS2(pt.fineness)"
            r="6" :fill="regimeColor(pt.regime)" opacity="0.85" />
          <circle :cx="xS2(pt.year)" :cy="yS2(pt.fineness)"
            r="6" fill="none" stroke="#111" stroke-width="1" />
        </g>

        <!-- Tooltip-style labels for key points -->
        <text :x="xS2(-27)" :y="yS2(97)-10" text-anchor="middle" fill="#aaa" font-size="8">97%</text>
        <text :x="xS2(264)" :y="yS2(5)-10" text-anchor="middle" fill="#aaa" font-size="8">5%</text>
        <text :x="xS2(296)" :y="yS2(95)-10" text-anchor="middle" fill="#aaa" font-size="8">95%</text>

        <!-- Axes -->
        <line :x1="mg2.left" :y1="SVG2_H-mg2.bottom" :x2="SVG2_W-mg2.right" :y2="SVG2_H-mg2.bottom" stroke="#555" stroke-width="1.5" />
        <line :x1="mg2.left" :y1="mg2.top" :x2="mg2.left" :y2="SVG2_H-mg2.bottom" stroke="#555" stroke-width="1.5" />
        <g v-for="t in xTicks2" :key="'tx2'+t.v">
          <text :x="t.x" :y="SVG2_H-mg2.bottom+14" text-anchor="middle" fill="#888" font-size="9">{{ t.v }}</text>
        </g>
        <g v-for="t in yTicks2" :key="'ty2'+t.v">
          <text :x="mg2.left-6" :y="t.y+4" text-anchor="end" fill="#888" font-size="10">{{ t.v }}</text>
        </g>
        <text :x="SVG2_W/2" :y="SVG2_H-2" text-anchor="middle" fill="#aaa" font-size="11">Year (BCE/CE)</text>
        <text :x="mg2.left-42" :y="SVG2_H/2+4" text-anchor="middle" fill="#aaa" font-size="11"
          :transform="`rotate(-90,${mg2.left-42},${SVG2_H/2})`">Denarius fineness %</text>

        <!-- Legend -->
        <circle cx="390" cy="18" r="5" :fill="colors.cyan" />
        <text x="398" y="22" fill="#ccc" font-size="10">Stable (g &lt; g*)</text>
        <circle cx="390" cy="32" r="5" :fill="colors.yellow" />
        <text x="398" y="36" fill="#ccc" font-size="10">Erosion (g → g*)</text>
        <circle cx="390" cy="46" r="5" :fill="colors.magenta" />
        <text x="398" y="50" fill="#ccc" font-size="10">Collapse (g &gt; g*)</text>
        <circle cx="390" cy="60" r="5" :fill="colors.green" />
        <text x="398" y="64" fill="#ccc" font-size="10">Recommitment</text>
        <line x1="384" y1="74" x2="402" y2="74" :stroke="colors.accent" stroke-width="1.5" stroke-dasharray="5,3" />
        <text x="406" y="78" fill="#ccc" font-size="10">Model 100·(1 − d_min(g_t))</text>
      </svg>

      <!-- Roman narrative insight -->
      <div class="roman-narrative">
        <div class="narrative-phase stable">
          <strong>Stable (27 BCE – 165 CE):</strong> g_t well below g* — fineness held at
          about 90–98%. Augustus's monetary reform (27 BCE) established the denarius as a
          commitment device. In APS/Chang terms, deviating from the promised fineness would be
          punished by a low-value continuation (loss of trust, lower θ).
        </div>
        <div class="narrative-phase erosion">
          <strong>Erosion (165 – 235 CE):</strong> Antonine Plague + Marcomannic Wars push g toward g*.
          Budget balance requires a higher debasement rate d (lower h), and the margin between
          the needed and the maximum seigniorage narrows.
          Fineness falls from 75% → 52%. Each emperor inherits a smaller fiscal margin.
        </div>
        <div class="narrative-phase collapse">
          <strong>Collapse (235 – 285 CE):</strong> Military anarchy pushes g &gt; g* — Ω = ∅.
          In the reduced form no debasement rate balances the budget at all, so no equilibrium plan
          exists. Gallienus's antoninianii reach 2–5% silver. The model line's drop to 0 encodes
          this infeasibility; it is the app's reduced form, not a result derived in the book.
        </div>
        <div class="narrative-phase recommit">
          <strong>Recommitment (285 – 305 CE):</strong> Diocletian's reforms reduce g (military
          reorganisation, tax reform) and introduce the argenteus at 95% silver.
          In the reduced form, fineness can be restored only if g falls back below g*.
          Diocletian's argenteus reads as an attempt to restart trust: a new regime with a
          high promised θ and fineness ≈ 95%.
        </div>
      </div>

      <div class="eq-grid">
        <EquationCard
          label="D(Z): promise keeping (25.6.6)"
          :latex="eqDw1"
          tag="25.6.6"
          description="Promise keeping: payoff today + discounted continuation value w′(h), with (w′, θ′) drawn from Z"
          color="accent"
          purpose="Promise-keeping equation of the operator D(Z): the value w equals today’s utility under money growth h plus the discounted continuation value w′(h) drawn from the candidate set Z."
          intuition="Writing everything as functions of h records how the household responds within the period to the government’s choice: m(h), with taxes x(h) = m(h)(h − 1) from (25.6.8). Together with θ in (25.6.7) and the Euler inequality (25.6.9), each (w, θ) in D(Z) is a competitive-equilibrium value whose continuation (w′, θ′) lies in Z. D(Z) has no incentive constraint yet; Chang’s D̃(Z) adds it through (25.7.3)."
          notation="w — value of the plan (discounted utility); h — inverse money growth M_{t−1}/M_t chosen today; m(h) — real balances chosen in response to h; x(h) — net taxes implied by h; u(f(x)) — utility of consumption c = f(x); v(m) — utility of real balances; w^\prime(h) — continuation value drawn from Z; \beta — discount factor"
        />
        <EquationCard
          label="D(Z): θ consistency (25.6.7)"
          :latex="eqDtheta"
          tag="25.6.7"
          description="θ = u'(f(x(h)))·(m(h)+x(h)): links each admissible h to trust state θ"
          color="cyan"
          purpose="Ties the trust coordinate θ of a generated pair (w, θ) to today’s action: θ must equal the marginal-utility value of money implied by h and the household’s response."
          intuition="Since x(h) = m(h)(h − 1), m(h) + x(h) = m(h)·h, so θ = u′(c)·m(h)·h: the consumption value of the real balances carried into the period. Faster money creation (lower h) or weaker money demand lowers θ — less trust. Paired with (25.6.6), each admissible h maps to a point (w, θ); the set of such points generated from Z is D(Z), whose fixed point S is the competitive-equilibrium value set in Chang’s figures."
          notation="\theta — trust state (marginal utility of money carried into the period); h — inverse money growth; m(h) — real balances chosen in response to h; x(h) — net taxes implied by h; u^\prime(f(x)) — marginal utility of consumption"
        />
        <EquationCard
          label="D̃(Z) incentive constraint (25.7.3)"
          :latex="eqSustIC"
          tag="25.7.3"
          description="For all h ∈ CE_π⁰: the prescribed ĥ must be at least as good as any one-shot deviation h"
          color="yellow"
          purpose="Chang’s incentive constraint: the value w of the prescribed action ĥ must weakly exceed the value of any one-shot deviation h, given the household’s response m(h) and the continuation value w′(h) assigned after that deviation."
          intuition="A deviation is costly in two ways: households react within the period through m(h), and the continuation pair (w′(h), θ′(h)) is drawn from Z, typically a low-value equilibrium — a deviation is punished by a loss of trust. Adding this constraint to D(Z) gives Chang’s operator D̃(Z), whose largest fixed point (the sustainable set) is smaller than the competitive-equilibrium set S. A worse available punishment relaxes the constraint and enlarges the sustainable set — the same APS logic as B(W) in Ch. 24."
          notation="w — value of the prescribed plan; h — any alternative inverse money growth rate; CE_\pi^0 — set of first-period h consistent with some competitive equilibrium; m(h) — real balances after h; x(h) — net taxes after h; u(f(x)) — utility of consumption; v(m) — utility of real balances; w^\prime(h) — continuation value assigned after h; \beta — discount factor"
        />
        <EquationCard
          label="Recursive competitive equilibrium (25.5.1)"
          :latex="eqSustPlan"
          tag="25.5.1"
          description="Policy functions map the single state θ_t into this period's (h, m, x) and next period's θ — a competitive equilibrium, not yet a sustainable plan."
          color="green"
          purpose="Recursive representation of a competitive equilibrium: the single state θ_t pins down this period’s money growth, real balances and taxes, and the next state."
          intuition="θ_t is a sufficient statistic for everything about the future that matters to the household today. Ψ maps Ω into Ω, so iterating it from θ_1 traces out a whole competitive equilibrium; a recursive Ramsey plan is the choice of θ_0 and (h, m, x, Ψ) that maximises welfare among such equilibria. Nothing here asks whether a later government wants to follow the functions. A credible (sustainable) plan (25.5.2) needs a second state: the promised value w, with ĥ_t = h(w_t, θ_t) and m, x, w_{t+1} = χ(·), θ_{t+1} = Ψ(·) depending on the action h_t actually taken, plus the incentive constraint that ĥ_t beat every alternative h_t."
          notation="\theta_t — marginal utility of money (trust state) at t; h(\cdot) — inverse-money-growth policy function; m(\cdot) — real-balances policy function; x(\cdot) — net-tax policy function; \Psi — law of motion for θ, mapping Ω into Ω"
        />
      </div>

      <div class="crosslink-card">
        <div class="crosslink-icon">→</div>
        <div>
          <strong>Ch. 24 APS:</strong> Chang's D̃(Z) operator is the monetary analogue of B(W).
          Each iteration prunes out (w, θ) pairs that cannot be delivered by an action passing the
          incentive constraint (25.7.3); D(Z), without that constraint, yields the competitive-equilibrium set.
          In the app's reduced form, the Roman lifecycle — establishment, erosion, collapse, recommitment —
          maps to Ω going from nonempty to empty (g &gt; g*) and back.
        </div>
        <div class="crosslink-sep"></div>
        <div>
          <strong>Ch. 27 Fiscal-Monetary:</strong> The Laffer curve and g* threshold connect
          directly to the fiscal theory of the price level. When g &gt; g*, the government
          must resort to the inflation tax — the 10 monetary doctrines of Ch. 27 characterise
          the different equilibrium regimes.
        </div>
      </div>
    </section>

    <!-- ══ Section 3: Stationary equilibria of Chang's model ═══════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Chang’s Model: Stationary Competitive Equilibria and the Promised Marginal Utility θ <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        Chang’s economy of §25.2: households value consumption c = f(x) and real balances m, the government chooses inverse money growth h
        and finances the change in real balances with distorting taxes x (25.2.4). This section computes every competitive equilibrium in which h
        is held constant forever. Each one solves the Euler equation (25.2.6) at a constant θ (25.2.7). The forms are illustrative:
        u(c) = ln c, f(x) = 180 − (κx)², v(m) = (1/500)(m̄m − m²/2)<sup>1/2</sup>, so money demand is satiated at m̄.
        The best constant-h equilibrium is not the Ramsey plan, which is time-varying; it shows the trade-off the Ramsey planner faces.
      </p>
      <div class="eq-grid">
        <EquationCard :latex="'m_t\\left[u\'(f(x_t)) - v\'(m_t)\\right] \\le \\beta u\'(f(x_{t+1}))m_{t+1}h_{t+1}, \\quad = \\text{ if } m_t < \\bar m'" label="Euler inequality for money" tag="25.2.6" color="cyan"
          purpose="Holding one more unit of real balances costs u′ of consumption today net of its liquidity value v′, and returns next period’s purchasing power, which depends on next period’s money growth."
          intuition="With h constant this collapses to (1 − βh)u′(f(x)) = v′(m). Higher h (slower money growth, or deflation) lowers the cost of holding money, so m rises toward m̄; at the Friedman rule h = 1/β the cost is zero and money demand is satiated."
          notation="m_t — real balances; x_t — taxes; f(x) — output net of tax distortions; h_{t+1} = M_t/M_{t+1} — inverse money growth; \bar m — satiation level; \beta — discount factor" />
        <EquationCard :latex="'\\theta_t = u\'(f(x_t))(m_t + x_t)'" label="Promised marginal utility of money" tag="25.3.1" color="yellow"
          purpose="θ_t = u′(f(x_t)) m_t h_t, rewritten with the budget constraint m_t h_t = m_t + x_t. It is the value, in utils, of the real balances households carry into period t."
          intuition="Today’s money demand depends on the future only through θ_{t+1}. That is why Chang can use θ as the state: a continuation planner who inherits θ must deliver it, and the stat card shows the θ each stationary policy delivers."
          notation="\theta_t — marginal utility of real balances; u'(f(x_t)) — marginal utility of consumption; m_t — real balances; x_t — taxes" />
        <EquationCard :latex="'x(h) = m(h)(h - 1)'" label="Budget constraint by action" tag="25.6.8" color="accent"
          purpose="Taxes needed to finance the change in real balances implied by the government action h."
          intuition="When h > 1 the money stock shrinks and the government must tax to buy it back; when h < 1 it prints money and hands out subsidies (x < 0). Either way f is reduced, since f is maximised at x = 0."
          notation="x(h) — taxes; m(h) — real balances induced by h; h — inverse gross money growth" />
      </div>
      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="chBeta" :min="0.75" :max="0.95" :step="0.01" label="\beta" />
          <SliderControl v-model="chMbar" :min="10" :max="40" :step="1" label="\bar m" />
          <SliderControl v-model="chKappa" :min="0.1" :max="0.6" :step="0.01" label="\kappa" />
          <SliderControl v-model="chH" :min="0.8" :max="1.3" :step="0.005" label="h" />
        </div>
        <div class="stat-grid stat-grid-wide">
          <div class="stat-card"><span class="stat-label">at chosen h (capped at 1/β): m, x</span><span class="stat-value" :style="{ color: colors.cyan }">{{ fmt(chCur.m, 3) }}, {{ fmt(chCur.x, 3) }}</span></div>
          <div class="stat-card"><span class="stat-label">θ = u′(f(x))(m + x)</span><span class="stat-value" :style="{ color: colors.yellow }">{{ fmt(chCur.theta, 5) }}</span></div>
          <div class="stat-card"><span class="stat-label">best stationary h* (Friedman rule 1/β)</span><span class="stat-value" :style="{ color: colors.green }">{{ fmt(chBest.h, 4) }} ({{ fmt(chM.hF, 4) }})</span></div>
          <div class="stat-card"><span class="stat-label">money growth 1/h* − 1</span><span class="stat-value" :style="{ color: colors.accent }">{{ fmt((1 / chBest.h - 1) * 100, 2) }}%</span></div>
        </div>
      </div>
      <div class="two-charts">
        <PlotXY :series="chMXSeries" :vlines="[{ value: chHcur, label: 'h', color: colors.muted }, { value: chM.hF, label: '1/β', color: colors.magenta, dashed: true }]"
          :hlines="[{ value: chMbar, label: 'm̄', color: colors.cyan, dashed: true }]"
          :x-domain="[0.8, chM.hF + 0.04]" x-label="inverse money growth h" y-label="real balances / taxes" title="Money demand and taxes in stationary equilibria" legend="top-left" />
        <PlotXY :series="chWSeries" :markers="chWMarkers" x-label="inverse money growth h" y-label="value w(h)"
          title="Household value of each constant-h equilibrium" legend="bottom-left" :y-decimals="2" />
      </div>
      <div class="insight-box">
        <strong>The trade-off:</strong> raising h raises real balances (more liquidity services) but requires taxes x = m(h − 1), which lower output.
        The Friedman rule maximises liquidity and the best constant h balances the two. Chang’s Ramsey planner faces the same trade-off but can
        also exploit the timing of promises, which is why the Ramsey plan is not constant and why the continuation planner needs θ as a state.
      </div>
    </section>

    <!-- ══ Worked examples ═══════════════════════════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Worked Examples</h2>
      <WorkedExample title="Computing a stationary competitive equilibrium" reference="§25.2–25.3"
        problem="With the functional forms above and the parameters of the section ($\beta$, $\bar m$, $\kappa$), hold inverse money growth fixed at $h$ (slider). Find real balances, taxes, output, the promised marginal utility $\theta$ and the household value."
        :steps="chWE1"
        conclusion="Every constant $h$ in $[0.8, 1/\beta]$ delivers one stationary competitive equilibrium and one value of $\theta$. In Chang’s notation $\theta$ lies in $\Omega$, and $\Psi(\theta) = \theta$ along such an equilibrium.">
        <SliderControl v-model="chH" :min="0.8" :max="1.3" :step="0.005" label="h" />
      </WorkedExample>
      <WorkedExample title="Friedman rule versus the best constant policy" reference="§25.2"
        problem="Compare three constant policies in the same economy: the Friedman rule $h = 1/\beta$, a constant money supply $h = 1$, and the constant $h$ that maximises the household value."
        :steps="chWE2"
        conclusion="With lump-sum taxes the Friedman rule would be optimal. Here the government must finance deflation with distorting taxes, so the best constant policy stops short of it.">
        <SliderControl v-model="chKappa" :min="0.1" :max="0.6" :step="0.01" label="\kappa" />
      </WorkedExample>
    </section>

    <!-- ══ Exercises ═════════════════════════════════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Exercises</h2>
      <ExerciseCard number="25.A" title="Taxes from the budget constraint" difficulty="easy" reference="eq. 25.2.4"
        prompt="Real balances are $m = 20$ and the government sets $h = M_{t-1}/M_t = 1.1$. How much tax revenue $x$ does it need, using $-x = m(1-h)$?"
        :answer="2" answer-label="$x =$"
        :hints="['$x = m(h - 1)$.']"
        :solution="['$x = 20 \\times (1.1 - 1) = 2$. The money stock shrinks by about 9% (1/1.1 = 0.909), and taxes pay for the real balances withdrawn.']" />
      <ExerciseCard number="25.B" title="Promised marginal utility" difficulty="easy" reference="eq. 25.3.1"
        prompt="Continue 25.A with $u(c) = \ln c$ and $f(x) = 180 - (0.4x)^2$. Compute $\theta = u'(f(x))(m + x)$."
        :answer="22 / (180 - 0.64)" answer-label="$\theta =$"
        :hints="['$f(2) = 180 - 0.8^2 = 179.36$ and $u\'(c) = 1/c$.']"
        :solution="['$\\theta = (20 + 2)/179.36 \\approx 0.12266$.', 'Equivalently $\\theta = u\'(f(x))\\,m\\,h = 20 \\times 1.1/179.36$.']" />
      <ExerciseCard number="25.C" title="Cost of the Friedman rule" difficulty="medium" reference="§25.2"
        prompt="With $\beta = 0.8$, $\bar m = 30$, $f(x) = 180 - (0.4x)^2$, the Friedman rule sets $h = 1/\beta$ and households hold $m = \bar m$. Compute output $f(x)$."
        :answer="180 - Math.pow(0.4 * 30 * 0.25, 2)" answer-label="$f(x) =$"
        :hints="['$x = \\bar m(h - 1)$ with $h = 1.25$.']"
        :solution="['$x = 30 \\times 0.25 = 7.5$.', '$f(7.5) = 180 - (0.4 \\times 7.5)^2 = 180 - 9 = 171$. Consumption is 5% below its maximum.']" />
      <ExerciseCard number="25.D" title="Money demand with a constant money supply" difficulty="hard" reference="eq. 25.2.6"
        prompt="Same economy ($\beta = 0.8$, $\bar m = 30$, $v(m) = \tfrac{1}{500}(\bar m m - m^2/2)^{1/2}$). With $h = 1$ taxes are zero and $c = 180$. Solve $(1 - \beta h)u'(f(x)) = v'(m)$ for $m < \bar m$."
        :answer="(60 + 30 * 100 / 81 - Math.sqrt((60 + 30 * 100 / 81) ** 2 - 3600 * (1 + 50 / 81))) / (2 * (1 + 50 / 81))" answer-label="$m =$"
        :hints="['$v\'(m) = (\\bar m - m)/(1000\\sqrt{\\bar m m - m^2/2})$ and the left side is $0.2/180$.', 'Square both sides: $(30 - m)^2 = (10/9)^2(30m - m^2/2)$, a quadratic in $m$.']"
        :solution="['The condition is $(30 - m)/\\sqrt{30m - m^2/2} = 1000 \\times 0.2/180 = 10/9$.', 'Squaring: $900 - 60m + m^2 = 1.2346(30m - 0.5m^2)$, i.e. $1.6173m^2 - 97.037m + 900 = 0$.', 'The roots are $11.466$ and $48.53$; only $m = 11.466 < \\bar m$ (with $30 - m > 0$) is valid.']" />
      <ExerciseCard number="25.E" title="Why θ is a state variable" difficulty="medium" reference="§25.3"
        prompt="Why does Chang’s continuation planner need the promised marginal utility $\theta$ as a state variable?"
        :choices="['Because $\\theta$ measures the government debt outstanding.', 'Because the household’s money demand at $t-1$ depended on the policy expected at $t$ only through $\\theta_t$; to be consistent with that demand, the planner at $t$ must deliver the inherited $\\theta_t$.', 'Because $\\theta$ is the household’s total wealth, which follows a random walk.', 'Because the government cannot observe real balances.']"
        :correct-choice="1"
        :solution="['By (25.2.8), $m_{t-1}[u\'(f(x_{t-1})) - v\'(m_{t-1})] \\le \\beta\\theta_t$: the whole future enters money demand only through $\\theta_t$.', 'A plan chosen at $t$ must honour the promise built into earlier money holdings, which is the promise-keeping constraint $\\theta = u\'(f(x))(m + x)$ in (25.3.4b). There is no government debt in this model.']" />
    </section>

  <EquationDrawer :chapter="25" />

  </div>
</template>

<style scoped>
.ch25-wrap { padding: 1rem 1.5rem; }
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
.controls-col { flex: 0 0 230px; display: flex; flex-direction: column; gap: 0.6rem; }

.stat-grid2 { display: grid; grid-template-columns: 1fr 1fr; gap: 0.4rem; }
.stat-card {
  background: #181818; border: 1px solid #2a2a2a; border-radius: 6px;
  padding: 0.4rem 0.6rem; display: flex; flex-direction: column; gap: 0.1rem;
}
.stat-label { font-size: 0.72rem; color: #666; }
.stat-value { font-size: 0.95rem; font-weight: 700; font-variant-numeric: tabular-nums; }

.regime-card2 {
  border-radius: 8px; padding: 0.6rem 0.8rem; border: 1px solid;
  font-size: 0.83rem; margin-top: 0.2rem;
}
.regime-ok   { background: #0d1f14; border-color: #1e5c30; }
.regime-fail { background: #1f0d14; border-color: #5c1e30; }
.regime-title { font-weight: 600; color: #ddd; margin-bottom: 2px; }
.regime-sub { color: #888; font-size: 0.78rem; }

.section-badge { font-size: 11px; font-weight: 600; background: #1a3a2a; color: #4ade80; padding: 2px 8px; border-radius: 4px; letter-spacing: .04em; margin-left: 8px; vertical-align: middle; }
.controls-row { display: flex; gap: 24px; align-items: flex-start; flex-wrap: wrap; margin-bottom: 0.6rem; }
.slider-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; min-width: 280px; flex: 1 1 360px; }
.stat-grid-wide { flex: 1 1 300px; }
.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; margin: 12px 0; }
.insight-box { background: #0f1a14; border-left: 3px solid #4caf50; padding: 0.75rem 1rem; font-size: 0.87rem; color: #bbb; border-radius: 0 6px 6px 0; line-height: 1.55; margin-bottom: 1rem; }
.eq-row { display: flex; flex-wrap: wrap; gap: 0.6rem; margin: 0.8rem 0; }

.eq-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
  gap: 0.6rem;
  margin: 0.8rem 0;
}

.roman-section { border-color: #2a2218; }
.roman-controls { display: flex; gap: 2rem; flex-wrap: wrap; margin-bottom: 1rem; }

.roman-narrative {
  display: grid; grid-template-columns: 1fr 1fr;
  gap: 0.6rem; margin: 1rem 0;
}
.narrative-phase {
  padding: 0.7rem 0.9rem; border-radius: 7px; font-size: 0.82rem;
  line-height: 1.5; color: #bbb; border-left: 3px solid;
}
.narrative-phase.stable   { background: #0a1415; border-color: v-bind('colors.cyan'); }
.narrative-phase.erosion  { background: #14130a; border-color: v-bind('colors.yellow'); }
.narrative-phase.collapse { background: #150a0a; border-color: v-bind('colors.magenta'); }
.narrative-phase.recommit { background: #0a1410; border-color: v-bind('colors.green'); }

.crosslink-card {
  display: flex; gap: 1rem; background: #161620; border: 1px solid #2a2a40;
  border-radius: 8px; padding: 0.9rem 1rem; font-size: 0.85rem; color: #bbb;
  line-height: 1.5; align-items: flex-start; margin-top: 0.5rem;
}
.crosslink-icon { font-size: 1.4rem; color: v-bind('colors.accent'); flex-shrink: 0; }
.crosslink-sep  { width: 1px; background: #333; align-self: stretch; flex-shrink: 0; }
</style>