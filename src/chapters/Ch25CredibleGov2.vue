<script setup lang="ts">
// Chapter 25: Credible Government Policies II
// Chang's monetary model, D(Ω) operator, Roman debasement application
import { ref, computed } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import { colors } from '@/theme/anthropic'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'

// ── Section 1: Seigniorage Laffer Curve + Fiscal Threshold ───────────────────
// Simplified Chang model:
// Government budget: g = τ + s  (expenditure = tax + seigniorage)
// Seigniorage Laffer: s(h) = h(1-h)·M  where h = debasement rate ∈ [0,1]
// Maximum seigniorage: s_max = M/4  at h* = 0.5
// Fiscal threshold: g* = τ_max + s_max
// For g > g*: no feasible seigniorage plan → Ω = ∅ (collapse)

const tauMax  = ref(0.25)   // max tax revenue (normalised)
const M_money = ref(1.0)    // real money stock (normalised)
const betaC   = ref(0.92)   // discount factor (affects Ω size)
const gFiscal = ref(0.35)   // current fiscal pressure g

// Laffer curve: r(h) = h(1-h)·M
function laffer(h: number, M: number): number { return h * (1 - h) * M }

const sMax  = computed(() => M_money.value / 4)           // peak seigniorage
const hStar = computed(() => 0.5)                          // argmax of laffer
const gStar = computed(() => tauMax.value + sMax.value)   // fiscal threshold

// For given g, minimum debasement needed: solve h(1-h)M = s = g - τ_max
// Quadratic: Mh² - Mh + s = 0  → h = (1 ± √(1 - 4s/M)) / 2
function hMin(g: number): number | null {
  const s = g - tauMax.value
  if (s <= 0) return 0
  const disc = 1 - 4 * s / M_money.value
  if (disc < 0) return null   // infeasible (g > g*)
  return (1 - Math.sqrt(disc)) / 2
}
function hMax(g: number): number | null {
  const s = g - tauMax.value
  if (s <= 0) return 0
  const disc = 1 - 4 * s / M_money.value
  if (disc < 0) return null
  return (1 + Math.sqrt(disc)) / 2
}

// Current regime status
const hMinCur  = computed(() => hMin(gFiscal.value))
const feasible = computed(() => hMinCur.value !== null)

// Credibility region width (simplified: proportional to β and distance from g*)
const omegaWidth = computed(() =>
  feasible.value ? Math.max(0, (gStar.value - gFiscal.value) * betaC.value) : 0)

// Laffer chart
const SVG1_W = 500, SVG1_H = 280
const mg1 = { top: 20, right: 24, bottom: 44, left: 56 }

const xS1 = computed(() => d3.scaleLinear([0, 1], [mg1.left, SVG1_W - mg1.right]))
const yS1 = computed(() => d3.scaleLinear([0, sMax.value * 1.15], [SVG1_H - mg1.bottom, mg1.top]))

// Laffer curve path
const lafferPath = computed(() => {
  const pts = d3.range(0, 1.01, 0.01).map(h => [xS1.value(h), yS1.value(laffer(h, M_money.value))])
  return pts.map((p, i) => `${i === 0 ? 'M' : 'L'}${p[0].toFixed(1)},${p[1].toFixed(1)}`).join(' ')
})

// Horizontal lines: s_needed = g - τ_max, and s_max
const sNeeded = computed(() => Math.max(0, gFiscal.value - tauMax.value))
const yNeeded = computed(() => yS1.value(sNeeded.value))
const yPeak   = computed(() => yS1.value(sMax.value))

// Shaded feasible region (below Laffer, above s_needed)
const feasibleShade = computed(() => {
  if (!feasible.value) return ''
  const pts = d3.range(0, 1.01, 0.01).map(h => ({
    h, s: laffer(h, M_money.value)
  })).filter(p => p.s >= sNeeded.value)
  if (!pts.length) return ''
  const first = pts[0], last = pts[pts.length - 1]
  const topPath = pts.map((p, i) =>
    `${i === 0 ? 'M' : 'L'}${xS1.value(p.h).toFixed(1)},${yS1.value(p.s).toFixed(1)}`).join(' ')
  return topPath +
    ` L${xS1.value(last.h).toFixed(1)},${yNeeded.value.toFixed(1)}` +
    ` L${xS1.value(first.h).toFixed(1)},${yNeeded.value.toFixed(1)} Z`
})

// Intersection points (h where laffer(h)=s_needed)
const hMinPt = computed(() => hMin(gFiscal.value))
const hMaxPt = computed(() => hMax(gFiscal.value))

const xTicks1 = computed(() =>
  d3.ticks(0, 1, 6).map(v => ({ v: v.toFixed(1), x: xS1.value(v), y: SVG1_H - mg1.bottom })))
const yTicks1 = computed(() =>
  d3.ticks(0, sMax.value * 1.1, 5).map(v => ({ v: v.toFixed(2), x: mg1.left, y: yS1.value(v) })))

// ── Section 2: Roman Debasement Application ──────────────────────────────────
// Historical data: denarius fineness % over time
// Sources: Walker (1976), Butcher & Ponting (2014), NGC Ancients (post-235)
const romanData: Array<{label: string; year: number; h: number; regime: string}> = [
  { label: 'Augustus',      year: -27, h: 97,  regime: 'stable' },
  { label: 'Tiberius',      year:  14, h: 98,  regime: 'stable' },
  { label: 'Claudius',      year:  43, h: 98,  regime: 'stable' },
  { label: 'Nero',          year:  64, h: 90,  regime: 'stable' },
  { label: 'Domitian',      year:  85, h: 98,  regime: 'stable' },
  { label: 'Trajan',        year: 105, h: 93,  regime: 'stable' },
  { label: 'Hadrian',       year: 125, h: 87,  regime: 'stable' },
  { label: 'Ant. Pius',     year: 150, h: 79,  regime: 'erosion' },
  { label: 'M. Aurelius',   year: 175, h: 75,  regime: 'erosion' },
  { label: 'Commodus',      year: 190, h: 74,  regime: 'erosion' },
  { label: 'Septimius S.',  year: 205, h: 56,  regime: 'erosion' },
  { label: 'Caracalla',     year: 215, h: 52,  regime: 'erosion' },
  { label: 'Gordian III',   year: 241, h: 40,  regime: 'collapse' },
  { label: 'Trajan Decius', year: 250, h: 41,  regime: 'collapse' },
  { label: 'Treb. Gallus',  year: 252, h: 35,  regime: 'collapse' },
  { label: 'Valerian',      year: 255, h: 20,  regime: 'collapse' },
  { label: 'Gallienus',     year: 264, h:  5,  regime: 'collapse' },
  { label: 'Gallienus late',year: 267, h:  2,  regime: 'collapse' },
  { label: 'Aurelian',      year: 274, h:  5,  regime: 'collapse' },
  { label: 'Diocl. (rad.)', year: 289, h:  0,  regime: 'collapse' },
  { label: 'Diocl. (arg.)', year: 296, h: 95,  regime: 'recommit' },
]

// Model prediction for h_t:
// Stable: g_t < g* → h_t ≈ h*(g_t) = minimum credible debasement
// Erosion: g_t approaches g* → h_t declines
// Collapse: g_t > g* → h_t → 0 (no credible plan)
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

// Model h_t at each data point
const modelPts = computed(() => {
  const plague = antoninePlague.value
  const crisis = crisisShock.value
  const g0 = g0Base.value
  return romanData.map(d => {
    const g = modelGt(d.year, g0, plague, crisis)
    const hm = hMin(g)
    return {
      ...d,
      gModel: g,
      hModel: hm !== null ? Math.max(0, (1 - hm) * 100) : 0,  // convert to fineness %
      feasModel: hm !== null,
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
    const hm = hMin(g)
    const hPct = hm !== null ? Math.max(0, (1 - hm) * 100) : 0
    return [xS2.value(yr), yS2.value(hPct)]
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

// Credibility threshold line: h* at which g = g*
// (When fineness drops below h_model, no credible plan exists)
const hStarPct = computed(() => (1 - hStar.value) * 100)  // h=0.5 → 50% fineness threshold

// Omega set width annotations (for stable vs collapse)
const stableOmega = computed(() => modelPts.value.find(p => p.year === -27))
const collapseOmega = computed(() => modelPts.value.find(p => p.year === 264))

// Equations
const eqLaffer = 's(h) = h(1-h) \\cdot M,\\quad s^* = \\tfrac{M}{4},\\quad h^* = \\tfrac{1}{2}'
const eqGStar  = 'g^* = \\tau_{\\max} + s^* = \\tau_{\\max} + \\tfrac{M}{4}'
const eqOmega  = '\\Omega = \\{\\theta : \\exists\\,(m,h,\\pi)\\text{ credible s.t. }g = \\tau + h(1-h)M\\}'
const eqDOmega = 'D(\\Omega) = \\{\\theta : \\exists\\,a\\in\\Gamma(\\Omega)\\text{ s.t. IC holds}\\}'
// Additional Ch25 equations from catalog
const eqHHUtil    = '\\sum_{t=0}^{\\infty}\\beta^t\\bigl[u(c_t)+v(q_t M_t)\\bigr]'
const eqGovBC     = '-x_t = m_t(1-h_t) \\quad \\text{(seigniorage budget constraint)}'
const eqTheta     = '\\theta_{t+1} \\equiv u^\\prime(f(x_{t+1}))\\,m_{t+1}\\,h_{t+1}'
const eqJBell     = 'J(\\theta) = \\max_{m,x,h,\\theta^\\prime}\\left\\{u(f(x))+v(m)+\\beta J(\\theta^\\prime)\\right\\}'
const eqJConst1   = '\\theta \\leq u^\\prime(f(x))x + v^\\prime(m)m + \\beta\\theta^\\prime, \\quad =\\text{ if }m<\\bar{m}'
const eqJConst2   = '\\theta = u^\\prime(f(x))(m+x)'
const eqDw1       = 'w = u(f(x(h)))+v(m(h))+\\beta w^\\prime(h)'
const eqDtheta    = '\\theta = u^\\prime(f(x(h)))(m(h)+x(h))'
const eqSustIC    = 'w \\geq u(f(x(h)))+v(m(h))+\\beta w^\\prime(h) \\quad\\forall\\,h\\in CE_h^0'
const eqSustPlan  = 'h_t=h(\\theta_t),\\; m_t=m(\\theta_t),\\; x_t=x(\\theta_t),\\; \\theta_{t+1}=\\Psi(\\theta_t)'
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
        'Best equilibrium (Ramsey outcome): the highest payoff in W* is the best the government can achieve under sustainable policy — the cooperative solution supported by optimal punishment threats.',
        'Worst equilibrium: the lowest payoff in W* is the harshest credible punishment. The spread between best and worst determines how much cooperation is sustainable — wider spread means more scope for reputation.',
        'Recursive characterization: APS shows that the set W* can be computed by iterating B(·) from any initial set containing W*. This provides a constructive algorithm for finding all sustainable equilibria — analogous to value function iteration.'
      ]"
    />

    <!-- ══ Section 1: Seigniorage Laffer + Fiscal Threshold ════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Chang's Credibility Set: The Seigniorage Laffer Curve</h2>
      <p class="section-desc">
        In Chang's monetary model, the government's budget constraint is g = τ + s(h),
        where s(h) = h(1-h)·M is the <em>seigniorage Laffer curve</em> (quadratic in debasement
        rate h). The fiscal threshold g* = τ_max + M/4 is the point beyond which no feasible
        debasement plan exists — the Ω set collapses to ∅.
        The <span :style="{color: colors.green}">green shaded region</span> shows feasible (h, s) pairs
        for the current fiscal pressure g.
      </p>

      <div class="s1-layout">
        <div class="controls-col">
          <SliderControl label="g \text{ (fiscal)}" :min="0.15" :max="0.55" :step="0.01" v-model="gFiscal" />
          <SliderControl label="\tau_{max} \text{ (max tax)}" :min="0.1" :max="0.4" :step="0.01" v-model="tauMax" />
          <SliderControl label="M \text{ (money stock)}" :min="0.5" :max="2" :step="0.05" v-model="M_money" />
          <SliderControl label="\beta \text{ (discount)}" :min="0.7" :max="0.99" :step="0.01" v-model="betaC" />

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
              <span class="stat-label">Ω feasible?</span>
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
                {{ feasible ? `Credible debasement range: h ∈ [${hMinPt?.toFixed(2)}, ${hMaxPt?.toFixed(2)}]` : 'No credible monetary plan exists' }}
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
          <text :x="xS1(0.5)+6" :y="yPeak-6" fill="#ccc" font-size="10">h*=0.5</text>
          <!-- Intersection dots -->
          <circle v-if="hMinPt !== null" :cx="xS1(hMinPt)" :cy="yNeeded" r="5" :fill="colors.green" />
          <circle v-if="hMaxPt !== null" :cx="xS1(hMaxPt)" :cy="yNeeded" r="5" :fill="colors.yellow" />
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
          <text :x="SVG1_W/2" :y="SVG1_H-4" text-anchor="middle" fill="#aaa" font-size="12">h — debasement rate (0 = no debasement)</text>
          <text :x="mg1.left-42" :y="SVG1_H/2+4" text-anchor="middle" fill="#aaa" font-size="12"
            :transform="`rotate(-90,${mg1.left-42},${SVG1_H/2})`">s(h) — seigniorage revenue</text>
        </svg>
      </div>

      <div class="eq-row">
        <EquationCard label="Seigniorage Laffer" :latex="eqLaffer" />
        <EquationCard label="Fiscal threshold" :latex="eqGStar" />
        <EquationCard label="Omega set" :latex="eqOmega" />
        <EquationCard label="D(Ω) operator" :latex="eqDOmega" />
      </div>

      <div class="eq-grid">
        <EquationCard
          label="Household objective (Chang)"
          :latex="eqHHUtil"
          tag="25.2.1"
          description="Utility over consumption and real money balances — money-in-utility setup"
          purpose="The money-in-utility model: households value consumption and real money balances directly."
          intuition="Adding money to the utility function is a shortcut that captures the transaction services of money. The optimal money demand is where the marginal utility of real balances equals the opportunity cost (the nominal interest rate = inflation + real rate)."
          notation="u(c,m) — utility over consumption c and real money balances m; β — discount factor; s_t — money holdings; p_t — price level"
        />
        <EquationCard
          label="Government budget (seigniorage)"
          :latex="eqGovBC"
          tag="25.2.4"
          description="Tax revenue xₜ = −seigniorage: h_t is inverse money growth (silver content)"
          color="yellow"
          purpose="Defines the government's revenue from seigniorage as a function of money growth."
          intuition="The government raises revenue by expanding the money supply. Real seigniorage = (M_{t+1} - M_t)/P_t. The inverse money growth h_t parameterizes the policy: low h means high inflation, high h means low inflation. The seigniorage Laffer curve maps h to revenue."
          notation="x_t — real seigniorage revenue; h_t — inverse money growth rate; m_t — real money balances; g — government expenditure"
        />
        <EquationCard
          label="Trust state variable θ"
          :latex="eqTheta"
          tag="25.2.7"
          description="θ_{t+1} = marginal utility of real balances next period — the key state variable"
          color="magenta"
          purpose="Defines the 'trust' state variable θ as the expected future marginal utility of money — a forward-looking measure of monetary credibility."
          intuition="θ captures how much the public believes in future monetary restraint. High θ means the public expects low future inflation — high real money demand. The Chang model makes θ the state variable, replacing the history of money supply announcements with a single sufficient statistic."
          notation="θ_{t+1} — trust state variable; u_2(·) — marginal utility of real balances; f(x) — money demand function; β — discount factor"
        />
        <EquationCard
          label="Continuation Ramsey Bellman J(θ)"
          :latex="eqJBell"
          tag="25.3.3"
          description="J(θ): value of continuation Ramsey plan given trust level θ"
          color="accent"
          purpose="The Bellman equation for the continuation Ramsey problem with trust θ as the state variable."
          intuition="J(θ) gives the maximum welfare achievable starting with trust level θ. The Ramsey planner chooses current seigniorage x to balance current revenue and the effect on future trust θ'. Higher current inflation erodes trust (lowers θ'), reducing future welfare — the credibility trade-off."
          notation="J(θ) — continuation Ramsey value; θ — trust state; x — seigniorage; u(c,f(x)) — period utility; β — discount factor; θ' — next-period trust"
        />
        <EquationCard label="Feasibility constraint" :latex="eqJConst1" tag="25.3.4a" description="Money demand: marginal utility gap bounded by discounted future trust" color="cyan" />
        <EquationCard label="Implementability (θ definition)" :latex="eqJConst2" tag="25.3.4b" description="θ = u'(f(x))·(m+x): links trust to monetary quantities" color="green" />
      </div>
    </section>

    <!-- ══ Section 2: Roman Debasement Application ═════════════════════════ -->
    <section class="viz-section roman-section">
      <h2 class="section-title">
        Roman Empire Application: Denarius Fineness 27 BCE – 305 CE
      </h2>
      <p class="section-desc">
        Rome provides a complete lifecycle of a credible monetary regime. The Chang model predicts:
        <strong>stable</strong> (g &lt; g*) → credible silver coinage at h*(g);
        <strong>erosion</strong> as military expenditure pushes g → g*;
        <strong>collapse</strong> (g &gt; g*) → Ω = ∅, silver content → 0;
        <strong>recommitment</strong> under Diocletian — argenteus at 95% silver (296 CE).
        Circles are historical metallurgical data; the dashed line is the model's minimum credible fineness.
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
          <circle :cx="xS2(pt.year)" :cy="yS2(pt.h)"
            r="6" :fill="regimeColor(pt.regime)" opacity="0.85" />
          <circle :cx="xS2(pt.year)" :cy="yS2(pt.h)"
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
        <text x="406" y="78" fill="#ccc" font-size="10">Model h*(g_t)</text>
      </svg>

      <!-- Roman narrative insight -->
      <div class="roman-narrative">
        <div class="narrative-phase stable">
          <strong>Stable (27 BCE – 165 CE):</strong> g_t &lt; g* — credibility maintained at
          h_t ≈ 90–98%. Augustus's monetary reform (27 BCE) established the denarius as a
          credible commitment device. The Ω set is large; any deviation from h* triggers
          reversion to worst continuation (coinage collapse).
        </div>
        <div class="narrative-phase erosion">
          <strong>Erosion (165 – 235 CE):</strong> Antonine Plague + Marcomannic Wars push g toward g*.
          The Ω set shrinks — credible plans require lower h_t (more debasement).
          Fineness falls from 75% → 52%. Each emperor inherits a smaller credibility margin.
        </div>
        <div class="narrative-phase collapse">
          <strong>Collapse (235 – 285 CE):</strong> Military anarchy pushes g &gt; g* — Ω = ∅.
          No credible non-inflationary plan exists. Gallienus's antoninianii reach 2–5% silver.
          This is the Chang model's prediction: once g &gt; g*, debasement spirals to 0.
        </div>
        <div class="narrative-phase recommit">
          <strong>Recommitment (285 – 305 CE):</strong> Diocletian's reforms reduce g (military
          reorganisation, tax reform) and introduce the argenteus at 95% silver.
          The model predicts: only if g falls back below g* can h_t be restored.
          Diocletian's argenteus is a credibility-restoring commitment device —
          a new Ω set with h* ≈ 0.95.
        </div>
      </div>

      <div class="eq-grid">
        <EquationCard label="D(Ω): on-path value (25.6.6)" :latex="eqDw1" tag="25.6.6" description="On-path: payoff today + discounted continuation value w'(h) from Ω" color="accent" />
        <EquationCard label="D(Ω): implementability (25.6.7)" :latex="eqDtheta" tag="25.6.7" description="θ = u'(f(x(h)))·(m(h)+x(h)): links each admissible h to trust state θ" color="cyan" />
        <EquationCard label="Sustainable plan IC (25.7.3)" :latex="eqSustIC" tag="25.7.3" description="For all h ∈ CE_h⁰: prescribed plan must be at least as good as any deviation" color="yellow" />
        <EquationCard label="Recursive sustainable plan (25.5.1)" :latex="eqSustPlan" tag="25.5.1" description="Complete recursive representation: policy functions map θ_t into all period-t objects" color="green" />
      </div>

      <div class="crosslink-card">
        <div class="crosslink-icon">→</div>
        <div>
          <strong>Ch. 24 APS:</strong> The D(Ω) operator here is the monetary analogue of B(W).
          Each iteration prunes out (θ, h) pairs that violate the incentive constraint.
          The Roman lifecycle — establishment, erosion, collapse, recommitment —
          traces the full trajectory of the Ω set from large to empty to re-established.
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