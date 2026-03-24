<script setup lang="ts">
/**
 * Chapter 7: Recursive Competitive Equilibrium I
 * Visualizations:
 *   1. Cobweb / Rational Expectations Convergence (flagship)
 *   2. Cournot Nash Tatonnement → Markov Perfect Equilibrium
 */

import { ref, computed, watch, onUnmounted } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import StepAnimator from '@/components/StepAnimator.vue'
import { useAnimation } from '@/composables/useAnimation'
import { colors } from '@/theme/anthropic'
import { renderMath } from '@/composables/useMath'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'

// ═══════════════════════════════════════════════════════════════
// SECTION 1: COBWEB / RE CONVERGENCE
// ═══════════════════════════════════════════════════════════════

// Model: p = a - q  (demand: q_d = a - p)
//        q = d_s * E[p]  (supply: responds to expected price)
// Market clearing: q_t = d_s * E_t[p_t],  p_t = a - q_t
// RE equilibrium:  p* = a / (1 + d_s)

const cb_a   = ref(5.0)   // demand intercept
const cb_ds  = ref(0.70)  // supply slope (> 1 → unstable cobweb)
const cb_p0  = ref(4.2)   // initial price (starting point)
const cb_phi = ref(0.35)  // adaptive weight φ ∈ (0,1)
const cbType = ref<'naive' | 'adaptive' | 're'>('naive')

const CB_STEPS = 22

// RE equilibrium
const cbPStar = computed(() => cb_a.value / (1 + cb_ds.value))
const cbQStar = computed(() => cb_ds.value * cbPStar.value)

// Cobweb path in (q, p) space:
//   supply point:  (ds*e_t, e_t)  on supply curve p = q/ds
//   demand point:  (ds*e_t, a - ds*e_t) on demand curve p = a - q
function buildCobweb(a: number, ds: number, p0: number, phi: number, type: string, n: number) {
  const pts: Array<[number, number]> = []
  let e = p0  // expected price

  // first point on supply curve
  pts.push([ds * e, e])

  for (let t = 0; t < n; t++) {
    const q   = ds * e
    const pNew = a - q

    if (type === 're') {
      pts.push([cbQStar.value, cbPStar.value])
      break
    }

    // vertical: same q, price moves to demand curve
    pts.push([q, pNew])

    // update expectation
    if (type === 'naive') {
      e = pNew
    } else {
      e = phi * pNew + (1 - phi) * e
    }

    // horizontal: same p, q moves to supply curve
    pts.push([ds * e, pNew])
  }
  return pts
}

const cobwebFull = computed(() =>
  buildCobweb(cb_a.value, cb_ds.value, cb_p0.value, cb_phi.value, cbType.value, CB_STEPS)
)

// Time-series: p_t for all three types
const cbTimeSeries = computed(() => {
  const a = cb_a.value, ds = cb_ds.value, p0 = cb_p0.value, phi = cb_phi.value
  const n = CB_STEPS + 1
  const naive: number[] = [p0]
  const adapt: number[] = [p0]
  const re = Array(n).fill(cbPStar.value)
  let pN = p0, pA = p0, eA = p0

  for (let t = 1; t < n; t++) {
    pN = a - ds * pN
    naive.push(pN)
    const qA = ds * eA
    const pANew = a - qA
    eA = phi * pANew + (1 - phi) * eA
    pA = pANew
    adapt.push(pA)
  }
  return { naive, adapt, re }
})

// SVG layout
const cbMargin = { top: 12, right: 12, bottom: 36, left: 44 }
const cbW = 380, cbH = 320
const cbIW = cbW - cbMargin.left - cbMargin.right
const cbIH = cbH - cbMargin.top - cbMargin.bottom

const cbPMax = computed(() => Math.max(cb_a.value, cb_p0.value + 0.5) * 1.1)
const cbQMax = computed(() => cb_ds.value * cbPMax.value * 1.05)

const cbXSc = computed(() => d3.scaleLinear().domain([0, cbQMax.value]).range([0, cbIW]))
const cbYSc = computed(() => d3.scaleLinear().domain([0, cbPMax.value]).range([cbIH, 0]))

const cbDemandPts = computed((): Array<[number, number]> => {
  const n = 60
  return Array.from({ length: n + 1 }, (_, i) => {
    const q = (i / n) * Math.min(cb_a.value, cbQMax.value)
    return [q, cb_a.value - q] as [number, number]
  }).filter(([, p]) => p >= 0 && p <= cbPMax.value)
})

const cbSupplyPts = computed((): Array<[number, number]> => {
  const n = 60
  return Array.from({ length: n + 1 }, (_, i) => {
    const q = (i / n) * cbQMax.value
    const p = q / cb_ds.value
    return [q, p] as [number, number]
  }).filter(([, p]) => p <= cbPMax.value)
})

const lineGen = d3.line<[number, number]>()
function svgPath(pts: Array<[number, number]>, xSc: d3.ScaleLinear<number,number>, ySc: d3.ScaleLinear<number,number>): string {
  return lineGen.x(p => xSc(p[0])).y(p => ySc(p[1]))(pts) ?? ''
}

const cbXTicks = computed(() => cbXSc.value.ticks(5))
const cbYTicks = computed(() => cbYSc.value.ticks(5))

// Time-series SVG
const tsMargin = { top: 8, right: 12, bottom: 30, left: 44 }
const tsW = 380, tsH = 180
const tsIW = tsW - tsMargin.left - tsMargin.right
const tsIH = tsH - tsMargin.top - tsMargin.bottom

const tsXSc = computed(() => d3.scaleLinear().domain([0, CB_STEPS]).range([0, tsIW]))
const tsYSc = computed(() => {
  const allP = [
    ...cbTimeSeries.value.naive,
    ...cbTimeSeries.value.adapt,
    cbPStar.value,
  ]
  const [lo, hi] = d3.extent(allP) as [number, number]
  return d3.scaleLinear().domain([Math.min(lo, cbPStar.value) * 0.9, Math.max(hi, cbPStar.value) * 1.1]).range([tsIH, 0])
})

function tsPath(arr: number[]): string {
  const pts = arr.map((p, t) => [t, p] as [number, number])
  return svgPath(pts, tsXSc.value, tsYSc.value)
}

const tsXTicks = computed(() => tsXSc.value.ticks(5))
const tsYTicks = computed(() => tsYSc.value.ticks(4))

// Animation
const cbAnimStep = ref(0)
const cobwebVisible = computed(() => cobwebFull.value.slice(0, cbAnimStep.value + 1))

const cbAnim = useAnimation({
  frameMs: 320,
  maxIter: CB_STEPS * 2 + 4,
  onStep() {
    cbAnimStep.value = Math.min(cbAnimStep.value + 1, cobwebFull.value.length - 1)
    return cbAnimStep.value < cobwebFull.value.length - 1
  },
})

function resetCobweb() {
  cbAnim.reset()
  cbAnimStep.value = 0
}

watch([cb_a, cb_ds, cb_p0, cb_phi, cbType], resetCobweb)

// ═══════════════════════════════════════════════════════════════
// SECTION 2: COURNOT NASH TATONNEMENT → MPE
// ═══════════════════════════════════════════════════════════════

// Inverse demand: p = A - (q1 + q2), marginal cost c
// Profit: π_i = (p - c) * q_i
// Best response: q_i = (A - c - q_j) / 2

const cn_A   = ref(5.0)
const cn_c   = ref(1.0)
const cn_q10 = ref(2.8)  // initial q1
const cn_q20 = ref(0.2)  // initial q2

const CN_STEPS = 28

// Equilibrium benchmarks
const cnACminus = computed(() => cn_A.value - cn_c.value)
const cnQNash    = computed(() => cnACminus.value / 3)
const cnQCollude = computed(() => cnACminus.value / 4)   // each firm in collusion
const cnQCompete = computed(() => cnACminus.value / 2)   // Bertrand competitive

function cnBR(qj: number): number {
  return Math.max(0, (cnACminus.value - qj) / 2)
}

// Tatonnement path: alternate best-response updates
const cnTatPath = computed((): Array<[number, number]> => {
  const pts: Array<[number, number]> = []
  let q1 = cn_q10.value, q2 = cn_q20.value
  pts.push([q1, q2])

  for (let t = 0; t < CN_STEPS; t++) {
    if (t % 2 === 0) {
      q1 = cnBR(q2)
    } else {
      q2 = cnBR(q1)
    }
    pts.push([q1, q2])
  }
  return pts
})

// SVG layout
const cnMargin = { top: 12, right: 12, bottom: 36, left: 44 }
const cnW = 360, cnH = 320
const cnIW = cnW - cnMargin.left - cnMargin.right
const cnIH = cnH - cnMargin.top - cnMargin.bottom

const cnQMax = computed(() => cnACminus.value * 0.65)
const cnXSc  = computed(() => d3.scaleLinear().domain([0, cnQMax.value]).range([0, cnIW]))
const cnYSc  = computed(() => d3.scaleLinear().domain([0, cnQMax.value]).range([cnIH, 0]))

// BR1 curve in (q1, q2) space: q1 = (A-c-q2)/2  →  as q2 from 0 to A-c
const cnBR1Pts = computed((): Array<[number, number]> => [
  [cnBR(0), 0],
  [cnBR(cnQMax.value), cnQMax.value],
])
// BR2 curve: q2 = (A-c-q1)/2  →  as q1 from 0 to A-c
const cnBR2Pts = computed((): Array<[number, number]> => [
  [0, cnBR(0)],
  [cnQMax.value, cnBR(cnQMax.value)],
])

const cnXTicks = computed(() => cnXSc.value.ticks(4))
const cnYTicks = computed(() => cnYSc.value.ticks(4))

// Animation
const cnAnimStep = ref(0)
const cnPathVisible = computed(() => cnTatPath.value.slice(0, cnAnimStep.value + 1))

const cnAnim = useAnimation({
  frameMs: 220,
  maxIter: CN_STEPS + 1,
  onStep() {
    cnAnimStep.value = Math.min(cnAnimStep.value + 1, cnTatPath.value.length - 1)
    return cnAnimStep.value < cnTatPath.value.length - 1
  },
})

function resetCN() {
  cnAnim.reset()
  cnAnimStep.value = 0
}

watch([cn_A, cn_c, cn_q10, cn_q20], resetCN)

onUnmounted(() => {
  cbAnim.reset()
  cnAnim.reset()
})

// ── Profitability at Nash vs Collusion ─────────────────────────
const cnProfitNash    = computed(() => {
  const q = cnQNash.value
  const p = cn_A.value - 2 * q
  return (p - cn_c.value) * q
})
const cnProfitCollude = computed(() => {
  const q = cnQCollude.value
  const p = cn_A.value - 2 * q
  return (p - cn_c.value) * q
})
</script>

<template>
  <div class="chapter-page">
    <header class="ch-header">
      <div class="ch-num mono">Chapter 7</div>
      <h1 class="ch-title">Recursive Competitive Equilibrium I</h1>
      <p class="ch-subtitle">Rational expectations equilibrium, Markov perfect equilibrium, cobweb theorem</p>
    </header>

    <ChapterIntro
      overview="Chapter 7 formalizes what it means for a dynamic competitive equilibrium to be 'recursive' — characterized by value functions and policy rules that depend on a minimal state variable. The key insight is that in a representative-agent economy, the aggregate state (capital stock) is also the state for individual decisions, making equilibrium recursive."
      :keyIdeas="[
        'A recursive competitive equilibrium (RCE) consists of: (1) a value function V(k,K) where k is individual capital and K is aggregate capital; (2) policy functions; (3) a law of motion H(K) for aggregate capital; (4) factor prices w(K), r(K) — all consistent with each other.',
        'In equilibrium, individual and aggregate behavior must be consistent: if everyone follows the same policy, then K\' = H(K). This fixed-point condition pins down H from individual optimization.',
        'The \'Big K, little k\' trick: households take aggregate capital K as given when optimizing over their own k. In equilibrium k=K, but the household doesn\'t internalize the effect of their saving on prices.',
        'Recursive equilibria are appealing because they can be computed: iterate on the law of motion H until it is consistent with individual optimization — the Krusell-Smith algorithm does exactly this.'
      ]"
    />

    <!-- ═══ SECTION 1: COBWEB / RE ═══════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">
        Cobweb Theorem &amp; Rational Expectations Convergence
        <span class="section-badge">FLAGSHIP VISUALIZATION</span>
      </h2>
      <p class="section-desc">
        Under naive expectations producers set supply based on last period's price, creating the cobweb
        spiral. Adaptive expectations (weight φ on last actual price) dampens oscillations.
        Rational expectations immediately coordinates on the unique fixed point p*.
      </p>

      <div class="eq-grid">
        <EquationCard
          latex="v(x, X, Z) = \max_u \{ R(x, X, Z, u) + \beta\, v(x', X', Z') \}"
          label="7.3.1 — RCE Bellman equation"
          tag="7.3.1"
          description="Representative agent's Bellman: x = individual state, X = aggregate state, Z = exogenous shocks"
          :highlight="true"
          :color="colors.accent"
          purpose="Defines the individual agent's value function in the recursive competitive equilibrium, taking aggregate dynamics as given."
          intuition="The agent takes X (aggregate capital) as exogenous when solving their own problem. Equilibrium requires that when every agent acts this way and x=X, the actual law of motion for X matches what agents expect. This 'big K, little k' discipline pins down equilibrium prices."
          notation="v — individual value function; x — individual state (e.g. capital); X — aggregate state; Z — exogenous shock; u — individual control; R — period return; β — discount factor"
        />
        <EquationCard
          latex="X' = G_A(X, Z)"
          label="7.3.6 — Actual aggregate law of motion"
          tag="7.3.6"
          description="Consistency: perceived law G must equal actual law G_A when x=X — the 'big K, little k' discipline"
          :color="colors.cyan"
          purpose="Defines the law of motion H(K) for aggregate capital that must be consistent with individual optimization in the RCE."
          intuition="In equilibrium, when all agents are identical (x=X), their optimal saving decisions must collectively generate the aggregate capital law of motion G_A. Finding G_A such that G = G_A is the equilibrium-consistency condition — the core of RCE computation."
          notation="X' — next-period aggregate state; G_A — actual aggregate law of motion; X — current aggregate state; Z — exogenous shock"
        />
      </div>

      <div class="eq-row">
        <EquationCard
          latex="p_t = a - q_t \qquad q_t = d_s \cdot \mathbb{E}_t[p_t]"
          label="Supply-demand"
          description="Unit demand slope; supply responds to expected price"
          purpose="Defines the factor price functions w(K) and r(K) that clear markets in the recursive competitive equilibrium."
          intuition="In the RCE, factor prices are determined by the aggregate capital stock K alone. Firms pay the marginal product of labor and capital, which are functions of K through the production technology. Individual agents take these prices as given."
          notation="p_t — market price; a — demand intercept; q_t — quantity supplied; d_s — supply elasticity; 𝔼_t — expectations operator"
        />
        <EquationCard
          latex="p^* = \dfrac{a}{1+d_s}"
          label="RE fixed point"
          :color="colors.cyan"
          :highlight="true"
          description="Stable cobweb iff d_s < 1"
          purpose="Defines the factor price functions w(K) and r(K) that clear markets in the recursive competitive equilibrium."
          intuition="Under rational expectations, agents immediately coordinate on the unique fixed point p*. No learning dynamics are needed — the equilibrium price is the only one consistent with both market clearing and correct beliefs about prices."
          notation="p* — rational expectations equilibrium price; a — demand intercept; d_s — supply slope"
        />
        <EquationCard
          latex="p_{t+1} = a - d_s \, p_t \quad \text{(naive)}"
          label="Cobweb recursion"
          :color="colors.yellow"
          description="Converges ↔ d_s < 1; oscillation amplitude ∝ |d_s − 1|"
          purpose="Defines the individual agent's value function in the recursive competitive equilibrium, taking aggregate dynamics as given."
          intuition="With naive expectations, producers use last period's price to forecast this period's price, generating the cobweb spiral. Convergence requires the supply curve to be steeper than the demand curve (|d_s| < 1). This is the classic example of expectational instability."
          notation="p_{t+1} — next-period price; a — demand intercept; d_s — supply slope; p_t — current price"
        />
      </div>

      <!-- Expectation type selector -->
      <div class="toggle-row">
        <span class="toggle-label">Expectations:</span>
        <button
          v-for="t in (['naive', 'adaptive', 're'] as const)"
          :key="t"
          class="toggle-btn"
          :class="{ active: cbType === t }"
          @click="cbType = t"
        >{{ t === 're' ? 'Rational' : t.charAt(0).toUpperCase() + t.slice(1) }}</button>
      </div>

      <div class="slider-grid">
        <SliderControl v-model="cb_a"   :min="2.0" :max="8.0" :step="0.1"  label="a \text{ (demand intercept)}" />
        <SliderControl v-model="cb_ds"  :min="0.3" :max="1.8" :step="0.05" label="d_s \text{ (supply slope)}" />
        <SliderControl v-model="cb_p0"  :min="0.5" :max="7.0" :step="0.1"  label="p_0 \text{ (initial price)}" />
        <SliderControl v-model="cb_phi" :min="0.05" :max="0.95" :step="0.05"
          label="\varphi \text{ (adaptive weight)}"
          :class="{ 'slider-dim': cbType !== 'adaptive' }"
        />
      </div>

      <StepAnimator
        :state="cbAnim.state.value"
        :iter="cbAnimStep"
        :convergence="null"
        @play="cbAnim.play()"
        @pause="cbAnim.pause()"
        @step="cbAnim.step()"
        @reset="resetCobweb()"
      />

      <div class="chart-row wrap">
        <!-- Cobweb Phase Diagram -->
        <div class="chart-panel">
          <div class="chart-title">Phase Diagram (q, p) — {{ cbType === 're' ? 'Rational' : cbType }} expectations</div>
          <svg viewBox="0 0 380 320" style="width:100%; height:auto">
            <g :transform="`translate(${cbMargin.left},${cbMargin.top})`">
              <!-- Grid -->
              <line v-for="t in cbXTicks" :key="`xg-${t}`"
                :x1="cbXSc(t)" :x2="cbXSc(t)" :y1="0" :y2="cbIH"
                stroke="var(--border)" stroke-width="1" />
              <line v-for="t in cbYTicks" :key="`yg-${t}`"
                :x1="0" :x2="cbIW" :y1="cbYSc(t)" :y2="cbYSc(t)"
                stroke="var(--border)" stroke-width="1" />

              <!-- Demand curve: p = a - q -->
              <path
                :d="svgPath(cbDemandPts, cbXSc, cbYSc)"
                fill="none" :stroke="colors.accent" stroke-width="2" opacity="0.9"
              />
              <!-- Supply curve: p = q/ds -->
              <path
                :d="svgPath(cbSupplyPts, cbXSc, cbYSc)"
                fill="none" :stroke="colors.cyan" stroke-width="2" opacity="0.9"
              />

              <!-- Cobweb path -->
              <path
                :d="svgPath(cobwebVisible, cbXSc, cbYSc)"
                fill="none" stroke="var(--yellow)" stroke-width="1.5"
                stroke-dasharray="4,2" opacity="0.85"
              />
              <!-- Animated head dot -->
              <circle
                v-if="cobwebVisible.length > 0"
                :cx="cbXSc(cobwebVisible[cobwebVisible.length - 1][0])"
                :cy="cbYSc(cobwebVisible[cobwebVisible.length - 1][1])"
                r="4" :fill="colors.yellow"
              />

              <!-- Equilibrium (p*, q*) -->
              <circle :cx="cbXSc(cbQStar)" :cy="cbYSc(cbPStar)" r="5"
                :fill="colors.cyan" stroke="var(--bg)" stroke-width="1.5" />
              <line :x1="cbXSc(cbQStar)" :x2="cbXSc(cbQStar)" :y1="0" :y2="cbIH"
                stroke="var(--dim)" stroke-width="1" stroke-dasharray="3,3" />
              <line :x1="0" :x2="cbIW" :y1="cbYSc(cbPStar)" :y2="cbYSc(cbPStar)"
                stroke="var(--dim)" stroke-width="1" stroke-dasharray="3,3" />
              <text :x="cbXSc(cbQStar) + 6" :y="cbYSc(cbPStar) - 6"
                font-size="10" fill="var(--cyan)">p*={{ cbPStar.toFixed(2) }}</text>

              <!-- Axes -->
              <g :transform="`translate(0,${cbIH})`">
                <line :x1="0" :x2="cbIW" stroke="var(--border)" />
                <text v-for="t in cbXTicks" :key="`xt-${t}`"
                  :x="cbXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
                <text :x="cbIW / 2" y="30" text-anchor="middle" font-size="10" fill="var(--muted)">quantity q</text>
              </g>
              <g>
                <line :x1="0" :x2="0" :y1="0" :y2="cbIH" stroke="var(--border)" />
                <text v-for="t in cbYTicks" :key="`yt-${t}`"
                  x="-6" :y="cbYSc(t) + 4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
              </g>
              <!-- Legend -->
              <g :transform="`translate(${cbIW - 90}, 4)`">
                <rect width="90" height="40" fill="var(--panel)" rx="3" opacity="0.9" />
                <line x1="6" y1="12" x2="20" y2="12" :stroke="colors.accent" stroke-width="2" />
                <text x="24" y="15" font-size="9" fill="var(--muted)">Demand</text>
                <line x1="6" y1="28" x2="20" y2="28" :stroke="colors.cyan" stroke-width="2" />
                <text x="24" y="31" font-size="9" fill="var(--muted)">Supply</text>
              </g>
            </g>
          </svg>
        </div>

        <!-- Time Series -->
        <div class="chart-panel">
          <div class="chart-title">Price dynamics p_t over time</div>
          <svg viewBox="0 0 380 180" style="width:100%; height:auto">
            <g :transform="`translate(${tsMargin.left},${tsMargin.top})`">
              <line v-for="t in tsXTicks" :key="`txg-${t}`"
                :x1="tsXSc(t)" :x2="tsXSc(t)" :y1="0" :y2="tsIH"
                stroke="var(--border)" stroke-width="1" />
              <line v-for="t in tsYTicks" :key="`tyg-${t}`"
                :x1="0" :x2="tsIW" :y1="tsYSc(t)" :y2="tsYSc(t)"
                stroke="var(--border)" stroke-width="1" />

              <!-- p* horizontal -->
              <line :x1="0" :x2="tsIW" :y1="tsYSc(cbPStar)" :y2="tsYSc(cbPStar)"
                stroke="var(--cyan)" stroke-width="1" stroke-dasharray="4,3" opacity="0.7" />
              <text :x="tsIW - 2" :y="tsYSc(cbPStar) - 4"
                text-anchor="end" font-size="9" fill="var(--cyan)">p*</text>

              <!-- Naive -->
              <path :d="tsPath(cbTimeSeries.naive)"
                fill="none" :stroke="colors.accent" stroke-width="1.5" opacity="0.8" />
              <!-- Adaptive -->
              <path :d="tsPath(cbTimeSeries.adapt)"
                fill="none" :stroke="colors.yellow" stroke-width="1.5" opacity="0.8" />
              <!-- RE -->
              <path :d="tsPath(cbTimeSeries.re)"
                fill="none" :stroke="colors.cyan" stroke-width="2" opacity="0.9" />

              <!-- Axes -->
              <g :transform="`translate(0,${tsIH})`">
                <line :x1="0" :x2="tsIW" stroke="var(--border)" />
                <text v-for="t in tsXTicks" :key="`txt-${t}`"
                  :x="tsXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t }}</text>
                <text :x="tsIW / 2" y="28" text-anchor="middle" font-size="10" fill="var(--muted)">period t</text>
              </g>
              <g>
                <line :x1="0" :x2="0" :y1="0" :y2="tsIH" stroke="var(--border)" />
                <text v-for="t in tsYTicks" :key="`tyt-${t}`"
                  x="-6" :y="tsYSc(t) + 4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
              </g>
            </g>
          </svg>
          <!-- Legend -->
          <div class="ts-legend">
            <span class="leg-item"><span class="leg-dot" :style="{ background: colors.accent }"></span>Naive</span>
            <span class="leg-item"><span class="leg-dot" :style="{ background: colors.yellow }"></span>Adaptive (φ={{ cb_phi.toFixed(2) }})</span>
            <span class="leg-item"><span class="leg-dot" :style="{ background: colors.cyan }"></span>Rational</span>
          </div>

          <!-- Stability indicator -->
          <div class="info-box" :class="cb_ds < 1 ? 'info-ok' : 'info-warn'">
            <span class="info-icon">{{ cb_ds < 1 ? '✓' : '⚠' }}</span>
            <span v-if="cb_ds < 1">
              Stable cobweb — naive expectations converge (d_s={{ cb_ds.toFixed(2) }} &lt; 1)
            </span>
            <span v-else>
              Explosive cobweb — naive expectations diverge (d_s={{ cb_ds.toFixed(2) }} &gt; 1).
              RE still coordinates on p* instantly.
            </span>
          </div>
        </div>
      </div>

      <!-- Key insight card -->
      <div class="insight-card">
        <div class="insight-title">The RE Fixed-Point Argument</div>
        <p class="insight-body">
          A Recursive Competitive Equilibrium requires that agents' perceived law of motion equals
          the actual law of motion. The RE price p* is the unique fixed point of T: p ↦ a − d_s p.
          Rational agents immediately select this fixed point, bypassing the cobweb dynamics
          entirely. This is the key discipline that RCE imposes over ad-hoc expectations.
        </p>
      </div>
    </section>

    <!-- ═══ SECTION 2: COURNOT TATONNEMENT ══════════════════════ -->
    <section class="section">
      <h2 class="section-title">Cournot Nash Tatonnement &amp; MPE</h2>
      <p class="section-desc">
        In a Markov Perfect Equilibrium each firm's strategy conditions only on payoff-relevant
        state. For the static duopoly this reduces to iterating best responses (tatonnement),
        converging to the Cournot-Nash equilibrium from any starting point.
      </p>

      <div class="eq-grid">
        <EquationCard
          latex="v_i(y_{it}, y_{-i,t}) = \max_{y_{it+1}} \{ R_{it} + \beta\, v_i(y_{it+1}, y_{-i,t+1}) \}"
          label="7.6.4 — MPE Bellman equation"
          tag="7.6.4"
          description="Markov perfect: each firm's value depends only on payoff-relevant state (y_i, y_{-i})"
          :highlight="true"
          :color="colors.yellow"
          purpose="Defines each firm's value function in the Markov Perfect Equilibrium, conditioning only on payoff-relevant state variables."
          intuition="In an MPE, strategies depend only on the current state (y_i, y_{-i}), not the full history. This Markovian restriction rules out complex punishment strategies but yields a tractable equilibrium concept where each firm's Bellman equation can be solved given the other firm's policy."
          notation="v_i — firm i's value function; y_{it} — firm i's state; y_{-i,t} — rival firm's state; R_{it} — period profit; β — discount factor"
        />
        <EquationCard
          latex="F_{1t} = (B_{1t}' P_{1t+1} B_{1t} + Q_1)^{-1} B_{1t}' P_{1t+1}(A_t - B_{2t} F_{2t})"
          label="7.7.4 — Linear MPE policy rule"
          tag="7.7.4"
          description="Stacked Riccati solution — nnash algorithm in QuantEcon"
          :color="colors.cyan"
          purpose="Gives the linear feedback policy for each firm in the LQ Markov Perfect Equilibrium, solved via coupled Riccati equations."
          intuition="When payoffs are quadratic and transitions are linear, each firm's MPE policy is linear in the state. But the two firms' Riccati equations are coupled — firm 1's gain depends on firm 2's gain and vice versa. The nnash algorithm solves this fixed-point system iteratively."
          notation="F_{1t} — firm 1's feedback gain matrix; B_{it} — firm i's control matrix; P_{it} — firm i's Riccati solution; Q_i — firm i's cost matrix; A_t — state transition matrix"
        />
      </div>

      <div class="eq-row">
        <EquationCard
          latex="p = A - q_1 - q_2 \qquad \pi_i = (p-c)\,q_i"
          label="Duopoly model"
          purpose="Defines the factor price functions w(K) and r(K) that clear markets in the recursive competitive equilibrium."
          intuition="In the RCE, factor prices are determined by the aggregate capital stock K alone. Firms pay the marginal product of labor and capital, which are functions of K through the production technology. Individual agents take these prices as given."
          notation="p — market price; A — demand intercept; q_1, q_2 — firm quantities; π_i — firm i's profit; c — marginal cost"
        />
        <EquationCard
          latex="\text{BR}_i(q_j) = \dfrac{A - c - q_j}{2}"
          label="Best response"
          :color="colors.cyan"
          purpose="Defines each firm's value function in the Markov Perfect Equilibrium, conditioning only on payoff-relevant state variables."
          intuition="In an MPE, strategies depend only on the current state (y_i, y_{-i}), not the full history. This Markovian restriction rules out complex punishment strategies but yields a tractable equilibrium concept where each firm's Bellman equation can be solved given the other firm's policy."
          notation="BR_i — best response of firm i; A — demand intercept; c — marginal cost; q_j — rival's quantity"
        />
        <EquationCard
          latex="q^* = \dfrac{A-c}{3} \quad \text{(Nash)}"
          label="Symmetric Nash"
          :color="colors.yellow"
          :highlight="true"
          description="Collusive: (A-c)/4 each.  Competitive: (A-c)/2 each."
          purpose="Defines the law of motion H(K) for aggregate capital that must be consistent with individual optimization in the RCE."
          intuition="In equilibrium, when all agents are identical (x=X), their optimal saving decisions must collectively generate the aggregate capital law of motion G_A. Finding G_A such that G = G_A is the equilibrium-consistency condition — the core of RCE computation."
          notation="q* — symmetric Nash equilibrium quantity; A — demand intercept; c — marginal cost"
        />
      </div>

      <div class="slider-grid">
        <SliderControl v-model="cn_A"   :min="2.0" :max="8.0" :step="0.1" label="A \text{ (demand intercept)}" />
        <SliderControl v-model="cn_c"   :min="0.5" :max="3.5" :step="0.1" label="c \text{ (marginal cost)}" />
        <SliderControl v-model="cn_q10" :min="0.0" :max="4.0" :step="0.1" label="q_1^0 \text{ (initial firm 1)}" />
        <SliderControl v-model="cn_q20" :min="0.0" :max="4.0" :step="0.1" label="q_2^0 \text{ (initial firm 2)}" />
      </div>

      <StepAnimator
        :state="cnAnim.state.value"
        :iter="cnAnimStep"
        :convergence="null"
        @play="cnAnim.play()"
        @pause="cnAnim.pause()"
        @step="cnAnim.step()"
        @reset="resetCN()"
      />

      <div class="chart-row wrap">
        <!-- Phase diagram (q1, q2) -->
        <div class="chart-panel">
          <div class="chart-title">Reaction Functions &amp; Tatonnement Path</div>
          <svg viewBox="0 0 360 320" style="width:100%; height:auto">
            <g :transform="`translate(${cnMargin.left},${cnMargin.top})`">
              <!-- Grid -->
              <line v-for="t in cnXTicks" :key="`cxg-${t}`"
                :x1="cnXSc(t)" :x2="cnXSc(t)" :y1="0" :y2="cnIH"
                stroke="var(--border)" stroke-width="1" />
              <line v-for="t in cnYTicks" :key="`cyg-${t}`"
                :x1="0" :x2="cnIW" :y1="cnYSc(t)" :y2="cnYSc(t)"
                stroke="var(--border)" stroke-width="1" />

              <!-- 45° diagonal (symmetric locus) -->
              <line :x1="cnXSc(0)" :x2="cnXSc(cnQMax)" :y1="cnYSc(0)" :y2="cnYSc(cnQMax)"
                stroke="var(--dim)" stroke-width="1" stroke-dasharray="4,3" />

              <!-- BR1: firm 1's reaction curve -->
              <path :d="svgPath(cnBR1Pts, cnXSc, cnYSc)"
                fill="none" :stroke="colors.accent" stroke-width="2" />
              <!-- BR2: firm 2's reaction curve -->
              <path :d="svgPath(cnBR2Pts, cnXSc, cnYSc)"
                fill="none" :stroke="colors.cyan" stroke-width="2" />

              <!-- Tatonnement path -->
              <path :d="svgPath(cnPathVisible, cnXSc, cnYSc)"
                fill="none" stroke="var(--yellow)" stroke-width="2"
                stroke-dasharray="5,2" opacity="0.9" />
              <circle
                v-if="cnPathVisible.length > 0"
                :cx="cnXSc(cnPathVisible[cnPathVisible.length - 1][0])"
                :cy="cnYSc(cnPathVisible[cnPathVisible.length - 1][1])"
                r="4" :fill="colors.yellow"
              />

              <!-- Nash equilibrium -->
              <circle :cx="cnXSc(cnQNash)" :cy="cnYSc(cnQNash)" r="6"
                :fill="colors.cyan" stroke="var(--bg)" stroke-width="2" />
              <text :x="cnXSc(cnQNash) + 8" :y="cnYSc(cnQNash) - 4"
                font-size="10" fill="var(--cyan)">Nash</text>

              <!-- Collusive point -->
              <circle :cx="cnXSc(cnQCollude)" :cy="cnYSc(cnQCollude)" r="4"
                :fill="colors.green" stroke="var(--bg)" stroke-width="1.5" />
              <text :x="cnXSc(cnQCollude) - 8" :y="cnYSc(cnQCollude) - 6"
                font-size="9" fill="var(--green)" text-anchor="end">Collusive</text>

              <!-- Axes -->
              <g :transform="`translate(0,${cnIH})`">
                <line :x1="0" :x2="cnIW" stroke="var(--border)" />
                <text v-for="t in cnXTicks" :key="`cxt-${t}`"
                  :x="cnXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
                <text :x="cnIW / 2" y="30" text-anchor="middle" font-size="10" fill="var(--muted)">q₁</text>
              </g>
              <g>
                <line :x1="0" :x2="0" :y1="0" :y2="cnIH" stroke="var(--border)" />
                <text v-for="t in cnYTicks" :key="`cyt-${t}`"
                  x="-6" :y="cnYSc(t) + 4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
                <text x="-30" :y="cnIH / 2" text-anchor="middle" font-size="10" fill="var(--muted)"
                  transform="rotate(-90, -30, 160)">q₂</text>
              </g>
              <!-- Legend -->
              <g :transform="`translate(4, 4)`">
                <rect width="100" height="44" fill="var(--panel)" rx="3" opacity="0.9" />
                <line x1="6" y1="12" x2="20" y2="12" :stroke="colors.accent" stroke-width="2" />
                <text x="24" y="15" font-size="9" fill="var(--muted)">BR₁ (firm 1)</text>
                <line x1="6" y1="28" x2="20" y2="28" :stroke="colors.cyan" stroke-width="2" />
                <text x="24" y="31" font-size="9" fill="var(--muted)">BR₂ (firm 2)</text>
              </g>
            </g>
          </svg>
        </div>

        <!-- Stats panel -->
        <div class="stats-col">
          <div class="stat-card">
            <div class="stat-label">Nash quantity (each)</div>
            <div class="stat-val" :style="{ color: colors.cyan }">{{ cnQNash.toFixed(3) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Collusive quantity (each)</div>
            <div class="stat-val" :style="{ color: colors.green }">{{ cnQCollude.toFixed(3) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Profit at Nash</div>
            <div class="stat-val">{{ cnProfitNash.toFixed(3) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Profit at Collusion</div>
            <div class="stat-val" :style="{ color: colors.green }">{{ cnProfitCollude.toFixed(3) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Prisoners' Dilemma gain</div>
            <div class="stat-val" :style="{ color: colors.yellow }">
              {{ (cnProfitCollude - cnProfitNash).toFixed(3) }} per firm
            </div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Tatonnement steps</div>
            <div class="stat-val mono">{{ cnAnimStep }}</div>
          </div>
        </div>
      </div>

      <!-- MPE cross-link card -->
      <div class="crosslink-card">
        <div class="crosslink-header">
          <span class="crosslink-icon">→</span>
          <span class="crosslink-label">MPE &amp; Folk Theorem</span>
        </div>
        <p class="crosslink-body">
          The static Cournot-Nash outcome is the Markov Perfect Equilibrium of the repeated game
          under δ = 0. For δ &gt; 0, firms can sustain collusion via trigger strategies — the
          folk theorem. The boundary of the self-generating (SPE) value set is computed in
          <strong>Chapter 24</strong> using the B(W) operator.
        </p>
        <div class="crosslink-badges">
          <span class="xlink-badge">Ch 24: APS + SPE</span>
          <span class="xlink-badge">Ch 25: Chang monetary MPE</span>
        </div>
      </div>
    </section>

  <EquationDrawer :chapter="7" />
  </div>
</template>

<style scoped>

.ch-header { border-bottom: 1px solid var(--border); padding-bottom: 20px; }
.ch-num { font-size: 11px; color: var(--accent); font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; margin-bottom: 4px; }
.ch-title { font-size: 26px; font-weight: 700; color: var(--text); margin-bottom: 6px; }
.ch-subtitle { font-size: 14px; color: var(--muted); }

.section { display: flex; flex-direction: column; gap: 18px; }
.section-title {
  font-size: 16px; font-weight: 700; color: var(--text);
  display: flex; align-items: center; gap: 10px; flex-wrap: wrap;
}
.section-badge {
  font-size: 10px; font-weight: 700; color: var(--accent);
  background: color-mix(in srgb, var(--accent) 12%, transparent);
  border: 1px solid var(--accent);
  border-radius: 4px; padding: 2px 7px; letter-spacing: 0.05em;
}
.section-desc { font-size: 13px; color: var(--muted); line-height: 1.6; max-width: 720px; }

.eq-row { display: flex; gap: 12px; flex-wrap: wrap; }
.eq-row > * { flex: 1; min-width: 220px; }
.eq-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(280px, 1fr)); gap: 12px; }

.slider-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; max-width: 600px; }
.slider-dim { opacity: 0.4; pointer-events: none; }

.toggle-row {
  display: flex; align-items: center; gap: 8px; flex-wrap: wrap;
}
.toggle-label { font-size: 12px; color: var(--muted); }
.toggle-btn {
  font-size: 12px; padding: 4px 14px;
  background: var(--panel); border: 1px solid var(--border);
  border-radius: 20px; color: var(--muted); cursor: pointer;
  transition: all 0.15s;
}
.toggle-btn.active {
  background: color-mix(in srgb, var(--accent) 15%, transparent);
  border-color: var(--accent); color: var(--accent);
}

.chart-row {
  display: flex; gap: 24px; align-items: flex-start;
}
.chart-row.wrap { flex-wrap: wrap; }
.chart-panel {
  background: var(--card); border: 1px solid var(--border);
  border-radius: var(--radius-lg); padding: 14px; display: flex; flex-direction: column; gap: 8px;
}
.chart-title { font-size: 11px; color: var(--muted); font-weight: 600; letter-spacing: 0.04em; }

.ts-legend {
  display: flex; gap: 14px; flex-wrap: wrap;
}
.leg-item {
  display: flex; align-items: center; gap: 5px;
  font-size: 11px; color: var(--muted);
}
.leg-dot { width: 10px; height: 10px; border-radius: 50%; flex-shrink: 0; }

.info-box {
  display: flex; align-items: center; gap: 8px;
  font-size: 12px; padding: 8px 12px;
  border-radius: var(--radius); border: 1px solid;
}
.info-ok { background: color-mix(in srgb, #4caf50 10%, transparent); border-color: #4caf50; color: #4caf50; }
.info-warn { background: color-mix(in srgb, #f3df31 10%, transparent); border-color: #f3df31; color: #f3df31; }
.info-icon { font-size: 14px; }

.stats-col { display: flex; flex-direction: column; gap: 10px; min-width: 200px; }
.stat-card {
  background: var(--card); border: 1px solid var(--border);
  border-radius: var(--radius); padding: 10px 14px;
}
.stat-label { font-size: 11px; color: var(--muted); margin-bottom: 3px; }
.stat-val { font-size: 18px; font-weight: 700; color: var(--text); font-family: var(--font-mono); }

.insight-card {
  background: var(--card); border: 1px solid var(--border);
  border-left: 3px solid var(--accent); border-radius: var(--radius);
  padding: 14px 18px;
}
.insight-title { font-size: 13px; font-weight: 700; color: var(--accent); margin-bottom: 6px; }
.insight-body { font-size: 13px; color: var(--muted); line-height: 1.6; margin: 0; }

.crosslink-card {
  background: var(--card); border: 1px solid var(--border);
  border-left: 3px solid var(--cyan); border-radius: var(--radius);
  padding: 14px 18px; display: flex; flex-direction: column; gap: 8px;
}
.crosslink-header { display: flex; align-items: center; gap: 8px; }
.crosslink-icon { font-size: 16px; color: var(--cyan); }
.crosslink-label { font-size: 13px; font-weight: 700; color: var(--cyan); }
.crosslink-body { font-size: 13px; color: var(--muted); line-height: 1.6; margin: 0; }
.crosslink-badges { display: flex; gap: 8px; flex-wrap: wrap; }
.xlink-badge {
  font-size: 11px; padding: 2px 9px;
  background: color-mix(in srgb, var(--cyan) 12%, transparent);
  border: 1px solid var(--cyan); border-radius: 20px; color: var(--cyan);
}

.mono { font-family: var(--font-mono); }
</style>