<script setup lang="ts">
/**
 * Chapter 16: Optimal Taxation (Commitment)
 * Visualizations:
 *   1. Chamley-Judd Zero Capital Tax — cumulative wedge, DWL vs τ_k
 *   2. Labour Tax Smoothing (Ramsey) — Markov G_t, balanced-budget vs smooth τ_l, debt path
 */

import { ref, computed } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import { colors } from '@/theme/anthropic'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'

// ═══════════════════════════════════════════════════════════════
// SECTION 1: CHAMLEY-JUDD ZERO CAPITAL TAX
// ═══════════════════════════════════════════════════════════════

const tauK      = ref(0.10)   // capital tax rate
const elastEps  = ref(1.0)    // supply elasticity ε
const horizonT  = ref(30)     // planning horizon

// Effective capital tax at horizon n: 1 - (1-τ_k)^n
// Interpretation: a τ_k tax on capital return each period compounds into a growing wedge
// on the present value of future consumption at horizon n
function cumulativeWedge(tk: number, n: number): number {
  return 1 - Math.pow(1 - tk, n)
}

// Deadweight loss (quadratic approx): DWL ∝ τ_k² · ε
function dwl(tk: number, eps: number): number {
  return 0.5 * tk * tk * eps
}

// Bar chart data: cumulative wedge for 3 tax rates over periods 1..T
const horizons = computed(() => Array.from({ length: horizonT.value }, (_, i) => i + 1))

const wedge5  = computed(() => horizons.value.map(n => cumulativeWedge(0.05, n) * 100))
const wedge10 = computed(() => horizons.value.map(n => cumulativeWedge(0.10, n) * 100))
const wedge20 = computed(() => horizons.value.map(n => cumulativeWedge(0.20, n) * 100))
const wedgeCur = computed(() => horizons.value.map(n => cumulativeWedge(tauK.value, n) * 100))

// DWL vs τ_k curve
const tauGrid = computed(() => Array.from({ length: 101 }, (_, i) => i / 100))
const dwlCurve = computed(() => tauGrid.value.map(tk => ({ tk: tk * 100, dwl: dwl(tk, elastEps.value) * 100 })))

// Current DWL
const curDWL = computed(() => (dwl(tauK.value, elastEps.value) * 100).toFixed(3))

// Wedge chart geometry
const wedW = 480, wedH = 260
const wedM = { top: 12, right: 16, bottom: 40, left: 56 }
const wedIW = wedW - wedM.left - wedM.right
const wedIH = wedH - wedM.top  - wedM.bottom

const wedXSc = computed(() => d3.scaleLinear().domain([1, horizonT.value]).range([0, wedIW]))
const wedYSc = computed(() => d3.scaleLinear().domain([0, 100]).range([wedIH, 0]))
const wedXTicks = computed(() => wedXSc.value.ticks(6))
const wedYTicks = computed(() => [0, 20, 40, 60, 80, 100])

type WedgePt = { n: number; w: number }
const wlineGen = d3.line<WedgePt>()

function makeWedgePath(arr: number[]): string {
  const pts: WedgePt[] = arr.map((w, i) => ({ n: i + 1, w }))
  return wlineGen.x(d => wedXSc.value(d.n)).y(d => wedYSc.value(d.w))(pts) ?? ''
}

const path5   = computed(() => makeWedgePath(wedge5.value))
const path10  = computed(() => makeWedgePath(wedge10.value))
const path20  = computed(() => makeWedgePath(wedge20.value))
const pathCur = computed(() => makeWedgePath(wedgeCur.value))

// DWL chart geometry
const dwlW = 340, dwlH = 220
const dwlM = { top: 12, right: 16, bottom: 40, left: 56 }
const dwlIW = dwlW - dwlM.left - dwlM.right
const dwlIH = dwlH - dwlM.top  - dwlM.bottom

const dwlXSc = computed(() => d3.scaleLinear().domain([0, 50]).range([0, dwlIW]))
const dwlYSc = computed(() => {
  const maxD = dwl(0.50, elastEps.value) * 100
  return d3.scaleLinear().domain([0, maxD * 1.05]).range([dwlIH, 0])
})
const dwlXTicks = computed(() => dwlXSc.value.ticks(5))
const dwlYTicks = computed(() => dwlYSc.value.ticks(4))

type DwlPt = { tk: number; dwl: number }
const dwlLineGen = d3.line<DwlPt>()
const dwlPath = computed(() =>
  dwlLineGen.x(d => dwlXSc.value(d.tk)).y(d => dwlYSc.value(d.dwl))(dwlCurve.value) ?? ''
)
const curTauX = computed(() => dwlXSc.value(tauK.value * 100))
const curDwlY = computed(() => dwlYSc.value(parseFloat(curDWL.value)))

// ═══════════════════════════════════════════════════════════════
// SECTION 2: LABOUR TAX SMOOTHING
// ═══════════════════════════════════════════════════════════════

const gH2    = ref(0.25)    // high government expenditure (share of output)
const gL2    = ref(0.15)    // low government expenditure
const pHH2   = ref(0.70)    // P(H|H) for fiscal shocks
const beta2  = ref(0.96)    // discount factor
const T2     = 50           // simulation periods

// Simple Markov simulation with fixed seed (deterministic for display)
// Use a simple PRNG to generate a repeatable G_t path
function lcg(seed: number): () => number {
  let s = seed
  return () => {
    s = (s * 1664525 + 1013904223) >>> 0
    return s / 4294967296
  }
}

// Persistence of the low-spending state (kept from the original display calibration)
const pLL2 = computed(() => Math.max(0.3, 1 - (1 - pHH2.value) * (gH2.value / gL2.value)))

// Simulated Markov states (0 = low, 1 = high), fixed seed so the path is repeatable
const sPath = computed(() => {
  const rng = lcg(42)
  const path: number[] = []
  let state = 0
  for (let t = 0; t < T2; t++) {
    path.push(state)
    const r = rng()
    state = state === 1 ? (r < pHH2.value ? 1 : 0) : (r < pLL2.value ? 0 : 1)
  }
  return path
})
const gPath = computed(() => sPath.value.map(st => (st === 1 ? gH2.value : gL2.value)))

// Balanced-budget tax: τ_l^BB(t) = G_t (no debt ever issued)
const tauBB = computed(() => gPath.value.map(g => g))

// Expected PV of spending by state: V = (I − βP)^{-1} G,  V(s) = G(s) + β E[V(s') | s]
const Vstate = computed<[number, number]>(() => {
  const b = beta2.value, pLL = pLL2.value, pHH = pHH2.value
  const a11 = 1 - b * pLL, a12 = -b * (1 - pLL)
  const a21 = -b * (1 - pHH), a22 = 1 - b * pHH
  const det = a11 * a22 - a12 * a21
  return [(a22 * gL2.value - a12 * gH2.value) / det, (-a21 * gL2.value + a11 * gH2.value) / det]
})

// Barro permanent-tax rule with one-period risk-free debt at gross rate 1/β:
//   τ_t = (1 − β)[B_t + V(s_t)]          (annuity value of debt + expected spending)
//   B_{t+1} = (B_t + G_t − τ_t) / β      (debt B_t owed at the start of t)
// ⇒ W_t ≡ B_t + V(s_t) satisfies W_{t+1} = W_t + V(s_{t+1}) − E_t V(s_{t+1}),
//   so W_t and τ_t are martingales: E_t τ_{t+1} = τ_t. Debt never explodes.
const fiscalSim = computed(() => {
  const V = Vstate.value
  const b2 = beta2.value
  const G = gPath.value
  const S = sPath.value
  const tau: number[] = []
  const debt: number[] = []
  let B = 0
  for (let t = 0; t < T2; t++) {
    debt.push(B)
    const tt = (1 - b2) * (B + V[S[t]])
    tau.push(tt)
    B = (B + G[t] - tt) / b2
  }
  return { tau, debt }
})
const tauSmooth = computed(() => fiscalSim.value.tau)
const debtPath = computed(() => fiscalSim.value.debt)
const smoothTau = computed(() => tauSmooth.value[0])   // τ_0 at B_0 = 0, s_0 = low

// Chart geometry: tax paths
const txW = 520, txH = 220
const txM = { top: 12, right: 16, bottom: 40, left: 54 }
const txIW = txW - txM.left - txM.right
const txIH = txH - txM.top  - txM.bottom

const txXSc = computed(() => d3.scaleLinear().domain([0, T2 - 1]).range([0, txIW]))
const txYSc = computed(() => {
  const allTau = [...tauBB.value, ...tauSmooth.value]
  const hi = (d3.max(allTau) ?? 0.3) * 1.15
  return d3.scaleLinear().domain([0, hi]).range([txIH, 0])
})
const txXTicks = computed(() => txXSc.value.ticks(6))
const txYTicks = computed(() => txYSc.value.ticks(4))

type TxPt = { t: number; v: number }
const txLineGen = d3.line<TxPt>()

const bbPath2 = computed(() => {
  const pts: TxPt[] = tauBB.value.map((v, t) => ({ t, v }))
  return txLineGen.x(d => txXSc.value(d.t)).y(d => txYSc.value(d.v))(pts) ?? ''
})
const smoothPathSvg = computed(() => {
  const pts: TxPt[] = tauSmooth.value.map((v, t) => ({ t, v }))
  return txLineGen.x(d => txXSc.value(d.t)).y(d => txYSc.value(d.v))(pts) ?? ''
})
const smoothEndY = computed(() => txYSc.value(tauSmooth.value[T2 - 1]))
const gPathSvg = computed(() => {
  const pts: TxPt[] = gPath.value.map((v, t) => ({ t, v }))
  return txLineGen.x(d => txXSc.value(d.t)).y(d => txYSc.value(d.v))(pts) ?? ''
})

// Debt chart
const dbW = 520, dbH = 180
const dbM = { top: 12, right: 16, bottom: 36, left: 54 }
const dbIW = dbW - dbM.left - dbM.right
const dbIH = dbH - dbM.top  - dbM.bottom

const dbXSc = computed(() => d3.scaleLinear().domain([0, T2 - 1]).range([0, dbIW]))
const dbYSc = computed(() => {
  const vals = debtPath.value
  const lo = d3.min(vals) ?? -1
  const hi = d3.max(vals) ?? 1
  const pad = Math.max(0.1, Math.abs(hi - lo) * 0.1)
  return d3.scaleLinear().domain([lo - pad, hi + pad]).range([dbIH, 0])
})
const dbXTicks = computed(() => dbXSc.value.ticks(6))
const dbYTicks = computed(() => dbYSc.value.ticks(4))
const dbZeroY  = computed(() => dbYSc.value(0))

const dbLineGen = d3.line<TxPt>()
const dbPath2 = computed(() => {
  const pts: TxPt[] = debtPath.value.map((v, t) => ({ t, v }))
  return dbLineGen.x(d => dbXSc.value(d.t)).y(d => dbYSc.value(d.v))(pts) ?? ''
})

// DWL comparison in expectation (not on the one simulated sample), starting from
// s_0 = low, B_0 = 0, reported as a per-period average (1 − β)Σβ^t E[DWL_t]:
//   BB:     E[τ_t²] = E[G_t²]
//   Barro:  E[τ_t²] = τ_0² + (1 − β)² Σ_{j<t} E[Var(V(s_{j+1}) | s_j)]   (martingale increments)
const dwlCompare = computed(() => {
  const b = beta2.value, eps = elastEps.value
  const pLL = pLL2.value, pHH = pHH2.value
  const [VL, VH] = Vstate.value
  const dV2 = (VH - VL) * (VH - VL)
  const varL = pLL * (1 - pLL) * dV2, varH = pHH * (1 - pHH) * dV2
  let piL = 1, piH = 0
  let eTau2 = smoothTau.value * smoothTau.value
  let disc = 1, sumBB = 0, sumS = 0
  const horizon = Math.ceil(Math.log(1e-8) / Math.log(b))
  for (let t = 0; t < horizon; t++) {
    sumBB += disc * 0.5 * eps * (piL * gL2.value * gL2.value + piH * gH2.value * gH2.value)
    sumS  += disc * 0.5 * eps * eTau2
    eTau2 += (1 - b) * (1 - b) * (piL * varL + piH * varH)
    const nL = piL * pLL + piH * (1 - pHH)
    piH = piL * (1 - pLL) + piH * pHH
    piL = nL
    disc *= b
  }
  return { bb: (1 - b) * sumBB, smooth: (1 - b) * sumS }
})
const dwlBB = computed(() => dwlCompare.value.bb)
const dwlSmooth = computed(() => dwlCompare.value.smooth)
const dwlGain = computed(() => ((dwlBB.value - dwlSmooth.value) / dwlBB.value * 100).toFixed(1))
</script>

<template>
  <div class="chapter-page">
    <header class="ch-header">
      <div class="ch-num mono">Chapter 16</div>
      <h1 class="ch-title">Optimal Taxation with Commitment</h1>
      <p class="ch-subtitle">Chamley-Judd zero capital tax, Ramsey labour tax smoothing</p>
    </header>

    <ChapterIntro
      overview="Chapter 16 studies Ramsey optimal taxation: a government must raise a fixed revenue using distortionary taxes, and the problem is to choose tax rates to minimize efficiency loss. The main results are the inverse elasticity rule (tax inelastic goods more) and the Atkinson-Stiglitz theorem (no consumption tax when income is taxed optimally and preferences are separable)."
      :keyIdeas="[
        'The Ramsey problem: choose tax rates τ on goods to maximize consumer welfare subject to a government revenue constraint. The solution is the Ramsey inverse-elasticity rule: optimal tax rates are inversely proportional to own-price elasticities.',
        'The Diamond-Mirrlees production efficiency theorem: even with optimal redistribution, the government should not distort production — intermediate goods should be untaxed. Only final goods bear taxes.',
        'Dynamic Ramsey taxation: the zero capital tax result (Chamley-Judd) says the long-run optimal tax on capital income is zero — because capital income taxes compound over time into ever-larger distortions of intertemporal choices.',
        'Mirrlees optimal income taxation: when the government cannot observe productivity, the optimal income tax is characterized by a \'no distortion at the top\' result (zero marginal tax for the highest type) and typically low marginal rates in the middle.'
      ]"
    />

    <!-- ═══════════════════════════════════════════════════════════ -->
    <!-- SECTION 1: CHAMLEY-JUDD ZERO CAPITAL TAX -->
    <!-- ═══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">
        Chamley-Judd: Zero Capital Tax in Steady State
        <span class="section-badge">FLAGSHIP VISUALIZATION</span>
      </h2>
      <p class="section-desc">
        Chamley (1986) and Judd (1985) show that the optimal capital income tax converges to zero
        in steady state. The key intuition: a tax of τ_k on period-t capital returns is equivalent
        to a sequence of implicit taxes on period-t+n consumption that grows without bound.
        The effective wedge at horizon n is 1 − (1−τ_k)ⁿ → 1 as n → ∞ — any positive τ_k
        eventually destroys all incentive to save.
      </p>

      <div class="eq-row">
        <EquationCard
          :latex="'\\tau_k^{\\text{eff}}(n) = 1 - (1-\\tau_k)^n \\xrightarrow{n\\to\\infty} 1'"
          label="Compound capital tax wedge"
          :highlight="true"
          description="Even small τ_k → 100% effective tax on distant savings"
          purpose="Shows that a per-period capital tax τ_k compounds over n periods into an ever-larger effective tax on future consumption."
          intuition="Taxing capital income at rate τ_k each period is equivalent to taxing consumption n periods from now at rate 1-(1-τ_k)^n → 1 as n→∞. A constant capital income tax becomes an infinite effective tax on distant consumption — the key insight driving the Chamley-Judd zero capital tax result."
          notation="τ_k^eff(n) — effective tax on consumption n periods away; τ_k — per-period capital income tax rate; n — horizon (number of periods)"
        />
        <EquationCard
          :latex="'\\mathrm{DWL}(\\tau_k) \\approx \\tfrac{1}{2}\\,\\tau_k^2\\,\\varepsilon \\implies \\tau_k^* = 0'"
          label="Deadweight loss (Ramsey)"
          :color="colors.yellow"
          description="Quadratic DWL: optimal to set τ_k=0 and rely on labour tax"
          purpose="Approximates the welfare cost of a capital income tax and shows it is zero at the Ramsey optimum (τ_k* = 0)."
          intuition="Deadweight loss scales with τ_k² and the elasticity of capital supply ε. At τ_k = 0, first-order welfare gains from reducing τ_k are zero — but the second-order cost of a small τ_k is negligible. The Ramsey planner sets τ_k* = 0 to avoid the infinite long-run cost."
          notation="DWL — deadweight loss; τ_k — capital tax rate; ε — capital supply elasticity; τ_k* — optimal (Ramsey) capital tax"
        />
        <EquationCard
          :latex="'\\tau_k^* = 0 \\text{ (s.s.)},\\quad \\tau_l^* = \\bar{\\tau}_l \\text{ (smooth)}'"
          label="Ramsey optimum"
          :color="colors.cyan"
          purpose="States the long-run Ramsey tax result: zero capital income tax and constant (smooth) labor income tax."
          intuition="Zero capital tax avoids the compounding distortion; constant labor tax (tax smoothing) avoids distortions from volatile tax rates. Both results require commitment — a government that can reoptimize will always want to levy a capital tax on existing (sunk) capital."
          notation="τ_k* — optimal long-run capital tax (= 0); τ_l* = τ̄_l — constant optimal labor tax"
        />
      </div>

      <div class="eq-grid">
        <EquationCard
          latex="\sum_{t=0}^{\infty} \beta^t \left[ u_c(t)\, c_t - u_l(t)\, n_t \right] - A = 0"
          label="16.5.5 — Implementability constraint"
          tag="16.5.5"
          description="The single constraint on the Ramsey planner: household budget constraint in present-value form"
          :color="colors.yellow"
          :highlight="true"
          purpose="A necessary condition that any implementable allocation must satisfy: the household budget constraint evaluated at competitive equilibrium prices."
          intuition="This single equation, derived from the household's intertemporal budget, summarizes all the distortions that taxes can create. The Ramsey planner maximizes welfare subject to this constraint — it encodes the requirement that tax rates and allocations must be consistent with competitive equilibrium."
          notation="u_c(t) — marginal utility of consumption; u_l(t) — marginal utility of leisure; c_t — consumption; n_t — labor; A — initial wealth term; β — discount factor"
        />
        <EquationCard
          latex="V(c_t, n_t, \Phi) = u(c_t, 1-n_t) + \Phi\left[u_c(t)\,c_t - u_l(t)\,n_t\right]"
          label="16.5.7 — Ramsey objective"
          tag="16.5.7"
          description="Ramsey planner's modified utility: shadow price Φ on implementability constraint"
          :color="colors.magenta"
          purpose="Transforms the Ramsey problem using the Lagrangian: the 'Ramsey objective' V embeds the implementability constraint directly into the planner's objective."
          intuition="By adding the implementability constraint with multiplier Φ to the utility function, the Ramsey planner can maximize V(c,n,Φ) over allocations directly, without separately tracking tax rates. This 'primal approach' (Lucas-Stokey) is the standard method for solving Ramsey problems."
          notation="V(c_t,n_t,Φ) — augmented Ramsey objective; u(c,1-n) — household utility; Φ — Lagrange multiplier on implementability constraint; u_c,u_l — partial derivatives of utility"
        />
        <EquationCard
          latex="q_t^0 = \beta^t \frac{u_c(t)}{u_c(0)}"
          label="16.5.3a — Arrow-Debreu prices"
          tag="16.5.3a"
          description="Competitive equilibrium prices expressed in terms of marginal utilities"
          :color="colors.cyan"
          purpose="Step 1 of the primal approach: expresses the time-0 Arrow-Debreu price of date-t goods purely in terms of the allocation, so prices can be substituted out of the household budget."
          intuition="The price of date-t consumption equals the household's marginal rate of substitution between c_t and c_0. When consumption is high at t, u_c(t) is low and future goods are cheap. Once c_t converges to a constant, q_t^0/q_{t+1}^0 → 1/β — exactly the step that turns the no-arbitrage condition into the zero-capital-tax steady state (16.5.12)."
          notation="q_t^0 — time-0 price of one unit of date-t consumption; β — discount factor; u_c(t) — marginal utility of consumption at t; u_c(0) — marginal utility of consumption at date 0"
        />
        <EquationCard
          latex="u_c(t) = \beta\, u_c(t+1)\left[F_k(t+1) + 1 - \delta\right]"
          label="16.2.9 — Capital Euler"
          tag="16.2.9"
          description="Household's Euler equation for capital, shown in the zero-capital-tax case; the book's 16.2.9 multiplies the rental F_k(t+1) by (1 − τ^k_{t+1})"
          purpose="Intertemporal condition for capital: the household equates the utility cost of saving one more unit today with the discounted utility value of its gross return tomorrow."
          intuition="Giving up one unit of consumption costs u_c(t); investing it yields a gross return F_k(t+1) + 1 − δ next period, valued at β u_c(t+1). A capital tax would drive a wedge (1 − τ^k) in front of the rental rate, lowering the private return and hence saving — the distortion the Chamley-Judd chart shows compounding over the horizon. As displayed (no τ^k), this is the undistorted version, i.e. the condition that holds when τ^k = 0."
          notation="u_c(t) — marginal utility of consumption at t; β — discount factor; F_k(t+1) — marginal product of capital at t+1 (rental rate r_{t+1}); δ — depreciation rate"
        />
      </div>

      <div class="slider-grid">
        <SliderControl v-model="tauK"     :min="0.00" :max="0.50" :step="0.01" label="\tau_k \text{ (capital tax rate)}" />
        <SliderControl v-model="elastEps" :min="0.10" :max="5.0"  :step="0.1"  label="\varepsilon \text{ (supply elasticity)}" />
        <SliderControl v-model="horizonT" :min="5"    :max="40"   :step="1"    label="T \text{ (horizon shown)}" />
      </div>

      <div class="chart-row">
        <!-- Cumulative wedge chart -->
        <div class="chart-panel">
          <div class="chart-title">Effective capital tax wedge 1−(1−τ_k)ⁿ vs horizon n</div>
          <svg viewBox="0 0 480 260" style="width:100%; height:auto">
            <g :transform="`translate(${wedM.left},${wedM.top})`">
              <line v-for="t in wedXTicks" :key="`wxg${t}`"
                :x1="wedXSc(t)" :x2="wedXSc(t)" y1="0" :y2="wedIH"
                stroke="var(--border)" stroke-width="1" />
              <line v-for="t in wedYTicks" :key="`wyg${t}`"
                x1="0" :x2="wedIW" :y1="wedYSc(t)" :y2="wedYSc(t)"
                stroke="var(--border)" stroke-width="1" />

              <!-- Reference curves -->
              <path :d="path5"  fill="none" :stroke="colors.cyan"   stroke-width="1.5" opacity="0.7" stroke-dasharray="4,3" />
              <path :d="path10" fill="none" :stroke="colors.yellow"  stroke-width="1.5" opacity="0.7" stroke-dasharray="4,3" />
              <path :d="path20" fill="none" :stroke="colors.magenta" stroke-width="1.5" opacity="0.7" stroke-dasharray="4,3" />

              <!-- Current τ_k curve -->
              <path :d="pathCur" fill="none" :stroke="colors.accent" stroke-width="2.5" />

              <!-- 100% line -->
              <line x1="0" :x2="wedIW" :y1="wedYSc(100)" :y2="wedYSc(100)"
                stroke="var(--muted)" stroke-width="1" stroke-dasharray="2,3" opacity="0.5" />

              <g :transform="`translate(0,${wedIH})`">
                <line x1="0" :x2="wedIW" stroke="var(--border)" />
                <text v-for="t in wedXTicks" :key="`wxt${t}`"
                  :x="wedXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t }}</text>
                <text :x="wedIW/2" y="32" text-anchor="middle" font-size="10" fill="var(--muted)">horizon n (periods)</text>
              </g>
              <g>
                <line x1="0" x2="0" y1="0" :y2="wedIH" stroke="var(--border)" />
                <text v-for="t in wedYTicks" :key="`wyt${t}`"
                  x="-6" :y="wedYSc(t)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t }}%</text>
                <text x="-44" :y="wedIH/2" text-anchor="middle" font-size="10" fill="var(--muted)"
                  :transform="`rotate(-90,-44,${wedIH/2})`">effective wedge</text>
              </g>

              <!-- Labels for reference curves -->
              <text :x="wedIW - 2" :y="wedYSc(wedge5[wedge5.length-1]) - 4"
                text-anchor="end" font-size="8" :fill="colors.cyan" opacity="0.8">5%</text>
              <text :x="wedIW - 2" :y="wedYSc(wedge10[wedge10.length-1]) - 4"
                text-anchor="end" font-size="8" :fill="colors.yellow" opacity="0.8">10%</text>
              <text :x="wedIW - 2" :y="wedYSc(wedge20[wedge20.length-1]) - 4"
                text-anchor="end" font-size="8" :fill="colors.magenta" opacity="0.8">20%</text>
              <text :x="wedIW - 2" :y="wedYSc(wedgeCur[wedgeCur.length-1]) - 4"
                text-anchor="end" font-size="8" :fill="colors.accent">{{ (tauK*100).toFixed(0) }}% (cur.)</text>
            </g>
          </svg>
          <p class="chart-note">
            At τ_k = {{ (tauK*100).toFixed(0) }}%, the effective wedge after {{ horizonT }} periods is
            {{ cumulativeWedge(tauK, horizonT).toFixed(3) }} ({{ (cumulativeWedge(tauK, horizonT)*100).toFixed(1) }}%).
            Even 5% tax reaches {{ (cumulativeWedge(0.05, horizonT)*100).toFixed(1) }}% by period {{ horizonT }}.
          </p>
        </div>

        <!-- DWL chart + stats -->
        <div style="display:flex; flex-direction:column; gap:14px">
          <div class="chart-panel">
            <div class="chart-title">DWL ≈ ½τ_k²·ε vs τ_k</div>
            <svg viewBox="0 0 340 220" style="width:100%; height:auto">
              <g :transform="`translate(${dwlM.left},${dwlM.top})`">
                <line v-for="t in dwlXTicks" :key="`dxg${t}`"
                  :x1="dwlXSc(t)" :x2="dwlXSc(t)" y1="0" :y2="dwlIH"
                  stroke="var(--border)" stroke-width="1" />
                <line v-for="t in dwlYTicks" :key="`dyg${t}`"
                  x1="0" :x2="dwlIW" :y1="dwlYSc(t)" :y2="dwlYSc(t)"
                  stroke="var(--border)" stroke-width="1" />

                <path :d="dwlPath" fill="none" :stroke="colors.yellow" stroke-width="2.5" />

                <!-- Current τ_k marker -->
                <line :x1="curTauX" :x2="curTauX" y1="0" :y2="dwlIH"
                  :stroke="colors.accent" stroke-width="1.5" stroke-dasharray="4,3" />
                <circle :cx="curTauX" :cy="curDwlY" r="5" :fill="colors.accent" stroke="var(--bg)" stroke-width="1.5" />

                <g :transform="`translate(0,${dwlIH})`">
                  <line x1="0" :x2="dwlIW" stroke="var(--border)" />
                  <text v-for="t in dwlXTicks" :key="`dxt${t}`"
                    :x="dwlXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t }}%</text>
                  <text :x="dwlIW/2" y="30" text-anchor="middle" font-size="10" fill="var(--muted)">τ_k (%)</text>
                </g>
                <g>
                  <line x1="0" x2="0" y1="0" :y2="dwlIH" stroke="var(--border)" />
                  <text v-for="t in dwlYTicks" :key="`dyt${t}`"
                    x="-6" :y="dwlYSc(t)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t.toFixed(2) }}</text>
                  <text x="-44" :y="dwlIH/2" text-anchor="middle" font-size="10" fill="var(--muted)"
                    :transform="`rotate(-90,-44,${dwlIH/2})`">DWL (%)</text>
                </g>
              </g>
            </svg>
          </div>

          <div class="stats-col">
            <div class="stat-card">
              <div class="stat-label">Current τ_k</div>
              <div class="stat-val" :style="{ color: colors.accent }">{{ (tauK*100).toFixed(1) }}%</div>
            </div>
            <div class="stat-card">
              <div class="stat-label">DWL at τ_k</div>
              <div class="stat-val" :style="{ color: colors.yellow }">{{ curDWL }}%</div>
            </div>
            <div class="stat-card">
              <div class="stat-label">Wedge at n={{ horizonT }}</div>
              <div class="stat-val" :style="{ color: colors.magenta }">{{ (cumulativeWedge(tauK, horizonT)*100).toFixed(1) }}%</div>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- ═══════════════════════════════════════════════════════════ -->
    <!-- SECTION 2: LABOUR TAX SMOOTHING -->
    <!-- ═══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Labour Tax Smoothing (Barro-Ramsey)</h2>
      <p class="section-desc">
        When government expenditure G_t follows a Markov process, the Ramsey planner smooths the
        labour tax τ_l across time rather than balancing the budget each period. With only risk-free
        one-period debt, the Barro (1979) rule sets the tax at the annuity value of outstanding debt plus
        the expected present value of spending; it changes only when news about G arrives, so it is a
        martingale (a random walk), not a constant. Deficits and surpluses absorb the predictable part of
        the fiscal shocks, minimising expected DWL from distortionary taxation (the tax-smoothing analogue
        of the permanent-income consumption rule).
      </p>

      <div class="eq-row">
        <EquationCard
          :latex="'\\tau_t = (1-\\beta)\\Bigl[B_t + E_t\\sum_{j=0}^{\\infty}\\beta^j G_{t+j}\\Bigr], \\quad B_{t+1} = \\frac{B_t + G_t - \\tau_t}{\\beta} \\;\\Rightarrow\\; E_t\\tau_{t+1} = \\tau_t'"
          label="Barro tax smoothing + debt dynamics"
          :highlight="true"
          description="Permanent tax = annuity value of debt + expected spending; τ_t is a martingale"
          purpose="Implements the Barro (1979) tax-smoothing rule with one-period risk-free debt at gross rate 1/β: the tax is the constant rate that, if kept forever, would exactly pay off current debt and the expected present value of all future spending. Not a book equation — an illustrative incomplete-markets benchmark for the Ramsey smoothing result."
          intuition="With quadratic excess burden, the best a government with only risk-free debt can do is equate today's tax with tomorrow's expected tax, as a permanent-income consumer does. Substituting the rule into the budget constraint gives B_{t+1} + V(s_{t+1}) = B_t + V(s_t) + [V(s_{t+1}) − E_t V(s_{t+1})], where V(s) = E[Σβ^j G_{t+j} | s]: debt plus the value of future spending moves only on surprises, so the tax is a random walk and debt does not explode. Because the tax also pays interest (1 − β)B_t on outstanding debt, predictable spending swings are financed by debt and repaid, while surprises permanently shift the tax. Raising P(H|H) makes spending news more persistent, so each regime switch moves the tax more."
          notation="\tau_t — labour tax revenue (share of output) at t; β — discount factor (1/β is the gross interest rate); B_t — government debt owed at the start of t; E_t — expectation given the Markov state at t; G_t — government expenditure at t"
        />
        <EquationCard
          :latex="'\\tau_l^{\\text{BB}}(t) = G_t \\implies \\mathrm{DWL} = \\frac{1}{T}\\sum_t \\tfrac{1}{2}G_t^2\\varepsilon > \\tfrac{1}{2}\\bar{G}^2\\varepsilon'"
          label="Balanced budget (suboptimal)"
          :color="colors.accent"
          description="Jensen's inequality: E[τ²] > (Eτ)² — smoothing always wins"
          purpose="Benchmarks the smoothing rule against a balanced-budget policy that sets the tax equal to current spending every period, and shows why the latter is costlier."
          intuition="With a quadratic deadweight loss, the average loss under a volatile tax is ½ε·E[G_t²], while a constant tax at the mean costs only ½ε·(E G)². The gap is ½ε·Var(G_t): it grows with the spread between G_H and G_L and with the supply elasticity ε. Only if G_t never varied would the two policies coincide."
          notation="\tau_l^{\text{BB}}(t) — balanced-budget labour tax at t; G_t — government expenditure at t; \mathrm{DWL} — average deadweight loss; T — number of periods; ε — labour supply elasticity; \bar{G} — mean expenditure"
        />
      </div>

      <div class="eq-grid">
        <EquationCard
          latex="g_t = \tau_t^k r_t k_t + \tau_t^n w_t n_t + \frac{b_{t+1}}{R_t} - b_t"
          label="16.2.5 — Government budget"
          tag="16.2.5"
          description="Government finances expenditure via capital tax, labour tax, and bond issuance"
          :color="colors.cyan"
          purpose="The government's period-t budget constraint: spending must be covered by flat-rate capital and labour taxes plus net new borrowing."
          intuition="Each period g_t is financed by taxing capital income r_t k_t, labour income w_t n_t, or by selling one-period bonds b_{t+1} at price 1/R_t net of maturing debt b_t. Because bonds let the government shift revenue across dates, tax rates need not track g_t period by period — the opening that makes tax smoothing possible."
          notation="g_t — government purchases; \tau_t^k — capital income tax rate; r_t — rental rate on capital; k_t — capital stock; \tau_t^n — labour income tax rate; w_t — wage; n_t — labour; b_{t+1} — bonds issued at t, maturing at t+1; R_t — gross one-period interest rate; b_t — maturing government debt"
        />
        <EquationCard
          latex="\sum_{t=0}^{\infty} \!\left(\prod_{s=0}^{t-1} R_s^{-1}\right) c_t = \sum_{t=0}^{\infty}\!\left(\prod_{s=0}^{t-1} R_s^{-1}\right)(1-\tau_t^n)w_t n_t + \ldots"
          label="16.2.14 — Household PV budget"
          tag="16.2.14"
          description="Household's consolidated intertemporal budget constraint (Arrow-Debreu prices)"
          :color="colors.yellow"
          purpose="Collapses the sequence of period budget constraints into one present-value constraint by iterating forward and using no-arbitrage between capital and bonds."
          intuition="The present value of consumption must equal the present value of after-tax labour income plus initial wealth, [(1 − τ_0^k) r_0 + 1 − δ]k_0 + b_0 (the terms behind the ellipsis). Future capital and bonds drop out because no-arbitrage makes them earn the same R_t. Substituting the household's first-order conditions for prices and taxes turns this into the implementability constraint (16.5.5) — and since k_0 and b_0 are sunk, a high τ_0^k is a non-distorting levy the planner would like to use."
          notation="R_s — gross one-period interest rate from s to s+1; \prod_{s=0}^{t-1} R_s^{-1} — price of date-t goods in date-0 units; c_t — consumption; \tau_t^n — labour tax rate; w_t — wage; n_t — labour supply"
        />
        <EquationCard
          latex="1 = \beta\left[(1-\tau^k)\tilde{F}_k + 1 - \delta\right]"
          label="16.5.12 — Zero capital tax s.s."
          tag="16.5.12"
          description="Chamley-Judd: steady-state Euler with zero capital tax; after-tax return = 1/β"
          :color="colors.magenta"
          :highlight="true"
          purpose="The household's no-arbitrage condition for capital in a steady state; paired with the planner's condition 1 = β(F̃_k + 1 − δ) (16.5.11) it delivers τ^k = 0."
          intuition="With consumption constant, q_t^0/q_{t+1}^0 → 1/β, so the after-tax gross return on capital must equal 1/β. The Ramsey planner's own first-order condition requires the pre-tax return to equal 1/β too. Both can hold only if (1 − τ^k)F̃_k = F̃_k, i.e. τ^k = 0: in the long run the planner does not distort capital accumulation."
          notation="β — discount factor; \tau^k — steady-state capital income tax rate; \tilde{F}_k — steady-state marginal product of capital under the Ramsey allocation; δ — depreciation rate"
        />
      </div>

      <div class="slider-grid">
        <SliderControl v-model="gH2"   :min="0.21" :max="0.50" :step="0.01"  label="G_H \text{ (high expenditure)}" />
        <SliderControl v-model="gL2"   :min="0.05" :max="0.20" :step="0.01"  label="G_L \text{ (low expenditure)}" />
        <SliderControl v-model="pHH2"  :min="0.40" :max="0.95" :step="0.01"  label="P(H|H) \text{ (persistence)}" />
        <SliderControl v-model="beta2" :min="0.88" :max="0.99" :step="0.005" label="\beta \text{ (discount)}" />
      </div>

      <div class="chart-panel">
        <div class="chart-title">
          Labour tax paths: BB (red) vs Barro permanent tax τ_t (dashed cyan), with G_t (yellow)
        </div>
        <svg viewBox="0 0 520 220" style="width:100%; height:auto">
          <g :transform="`translate(${txM.left},${txM.top})`">
            <line v-for="t in txXTicks" :key="`txg${t}`"
              :x1="txXSc(t)" :x2="txXSc(t)" y1="0" :y2="txIH"
              stroke="var(--border)" stroke-width="1" />
            <line v-for="t in txYTicks" :key="`tyg${t}`"
              x1="0" :x2="txIW" :y1="txYSc(t)" :y2="txYSc(t)"
              stroke="var(--border)" stroke-width="1" />

            <!-- G_t path -->
            <path :d="gPathSvg" fill="none" :stroke="colors.yellow" stroke-width="1.5" opacity="0.6" />

            <!-- BB tax path -->
            <path :d="bbPath2" fill="none" :stroke="colors.accent" stroke-width="2" />

            <!-- Barro permanent tax (martingale path) -->
            <path :d="smoothPathSvg" fill="none" :stroke="colors.cyan" stroke-width="2" stroke-dasharray="6,4" />
            <text :x="txIW - 4" :y="smoothEndY - 5" text-anchor="end"
              font-size="9" :fill="colors.cyan">τ_t (Barro)</text>

            <g :transform="`translate(0,${txIH})`">
              <line x1="0" :x2="txIW" stroke="var(--border)" />
              <text v-for="t in txXTicks" :key="`txt${t}`"
                :x="txXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t }}</text>
              <text :x="txIW/2" y="32" text-anchor="middle" font-size="10" fill="var(--muted)">period t</text>
            </g>
            <g>
              <line x1="0" x2="0" y1="0" :y2="txIH" stroke="var(--border)" />
              <text v-for="t in txYTicks" :key="`tyt${t}`"
                x="-6" :y="txYSc(t)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ (t*100).toFixed(0) }}%</text>
              <text x="-42" :y="txIH/2" text-anchor="middle" font-size="10" fill="var(--muted)"
                :transform="`rotate(-90,-42,${txIH/2})`">τ_l</text>
            </g>

            <!-- Legend -->
            <g :transform="`translate(4, 4)`">
              <rect width="140" height="54" fill="var(--panel)" rx="3" opacity="0.92" />
              <line x1="6" y1="12" x2="22" y2="12" :stroke="colors.yellow" stroke-width="1.5" opacity="0.7" />
              <text x="26" y="15" font-size="9" fill="var(--muted)">G_t (expenditure)</text>
              <line x1="6" y1="28" x2="22" y2="28" :stroke="colors.accent" stroke-width="2" />
              <text x="26" y="31" font-size="9" fill="var(--muted)">τ_l^BB (bal. budget)</text>
              <line x1="6" y1="44" x2="22" y2="44" :stroke="colors.cyan" stroke-width="2" stroke-dasharray="5,3" />
              <text x="26" y="47" font-size="9" fill="var(--muted)">τ_t (Barro smoothing)</text>
            </g>
          </g>
        </svg>
        <p class="chart-note">
          Initial permanent tax τ_0 = {{ (smoothTau*100).toFixed(1) }}%. Expected DWL (discounted average from
          s_0 = low, B_0 = 0) is {{ dwlGain }}% lower under Barro smoothing than under a balanced budget.
          (Convex DWL: the martingale tax minimises E Σβ^t τ_t² given the budget, so it always beats τ_t = G_t.)
        </p>
      </div>

      <div class="chart-panel">
        <div class="chart-title">Government debt path under Barro tax smoothing</div>
        <svg viewBox="0 0 520 180" style="width:100%; height:auto">
          <g :transform="`translate(${dbM.left},${dbM.top})`">
            <line v-for="t in dbXTicks" :key="`dbxg${t}`"
              :x1="dbXSc(t)" :x2="dbXSc(t)" y1="0" :y2="dbIH"
              stroke="var(--border)" stroke-width="1" />
            <line v-for="t in dbYTicks" :key="`dbyg${t}`"
              x1="0" :x2="dbIW" :y1="dbYSc(t)" :y2="dbYSc(t)"
              stroke="var(--border)" stroke-width="1" />

            <!-- Zero debt line -->
            <line x1="0" :x2="dbIW" :y1="dbZeroY" :y2="dbZeroY"
              stroke="var(--muted)" stroke-width="1" stroke-dasharray="3,3" opacity="0.5" />

            <!-- Debt path -->
            <path :d="dbPath2" fill="none" :stroke="colors.magenta" stroke-width="2.5" />

            <g :transform="`translate(0,${dbIH})`">
              <line x1="0" :x2="dbIW" stroke="var(--border)" />
              <text v-for="t in dbXTicks" :key="`dbxt${t}`"
                :x="dbXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t }}</text>
              <text :x="dbIW/2" y="28" text-anchor="middle" font-size="10" fill="var(--muted)">period t</text>
            </g>
            <g>
              <line x1="0" x2="0" y1="0" :y2="dbIH" stroke="var(--border)" />
              <text v-for="t in dbYTicks" :key="`dbyt${t}`"
                x="-6" :y="dbYSc(t)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t.toFixed(2) }}</text>
              <text x="-42" :y="dbIH/2" text-anchor="middle" font-size="10" fill="var(--muted)"
                :transform="`rotate(-90,-42,${dbIH/2})`">debt B_t</text>
            </g>
          </g>
        </svg>
        <p class="chart-note">
          Debt rises during high-G periods and falls during low-G periods. Because the tax also covers
          interest (1 − β)B_t, debt plus the expected value of future spending is a martingale: debt does
          not explode, but a spending surprise shifts the tax permanently instead of being fully repaid.
        </p>
      </div>

      <div class="stats-grid-2">
        <div class="stat-card">
          <div class="stat-label">Initial permanent tax τ_0</div>
          <div class="stat-val" :style="{ color: colors.cyan }">{{ (smoothTau*100).toFixed(2) }}%</div>
        </div>
        <div class="stat-card">
          <div class="stat-label">Expected avg DWL (balanced budget)</div>
          <div class="stat-val" :style="{ color: colors.accent }">{{ (dwlBB*100).toFixed(3) }}%</div>
        </div>
        <div class="stat-card">
          <div class="stat-label">Expected avg DWL (Barro)</div>
          <div class="stat-val" :style="{ color: colors.cyan }">{{ (dwlSmooth*100).toFixed(3) }}%</div>
        </div>
        <div class="stat-card">
          <div class="stat-label">DWL reduction</div>
          <div class="stat-val" :style="{ color: colors.green }">{{ dwlGain }}%</div>
        </div>
      </div>
    </section>

    <!-- Cross-link -->
    <div class="crosslink-card">
      <div class="crosslink-header">
        <span class="crosslink-icon">→</span>
        <span class="crosslink-label">Time Inconsistency and the Roman Monetary Model</span>
      </div>
      <p class="crosslink-body">
        Chamley-Judd requires commitment: a government that cannot bind future selves will re-optimise
        and impose positive capital taxes (the time-inconsistency problem, Ch 19–20). In the Roman
        model, debasement is the emperor's capital tax on silver holdings — credible dynasties
        (Augustus) sustained low h_t; fiscally pressured ones (3rd-century) ratcheted it upward
        exactly as commitment failed. Ch 24–25 characterise the set of credible plans that avoid
        this outcome.
      </p>
      <div class="crosslink-badges">
        <span class="xlink-badge">Ch 19: Stackelberg</span>
        <span class="xlink-badge">Ch 20: Recursive Ramsey</span>
        <span class="xlink-badge">Ch 24–25: Credibility</span>
      </div>
    </div>

  <EquationDrawer :chapter="16" />
  </div>
</template>

<style scoped>
.ch-header { border-bottom: 1px solid var(--border); padding-bottom: 20px; }
.ch-num { font-size: 11px; color: var(--accent); font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; margin-bottom: 4px; }
.ch-title { font-size: 26px; font-weight: 700; color: var(--text); margin-bottom: 6px; }
.ch-subtitle { font-size: 14px; color: var(--muted); }
.section { display: flex; flex-direction: column; gap: 18px; }
.section-title { font-size: 16px; font-weight: 700; color: var(--text); display: flex; align-items: center; gap: 10px; flex-wrap: wrap; }
.section-badge { font-size: 10px; font-weight: 700; color: var(--accent); background: color-mix(in srgb, var(--accent) 12%, transparent); border: 1px solid var(--accent); border-radius: 4px; padding: 2px 7px; }
.section-desc { font-size: 13px; color: var(--muted); line-height: 1.6; max-width: 740px; }
.eq-row { display: flex; gap: 12px; flex-wrap: wrap; }
.eq-row > * { flex: 1; min-width: 220px; }
.eq-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(240px, 1fr)); gap: 12px; }
.slider-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; max-width: 560px; }
.chart-row { display: flex; gap: 24px; flex-wrap: wrap; align-items: flex-start; }
.stats-col { display: flex; flex-direction: column; gap: 10px; }
.stats-grid-2 { display: grid; grid-template-columns: repeat(4, 1fr); gap: 10px; }
@media (max-width: 700px) { .stats-grid-2 { grid-template-columns: 1fr 1fr; } }
.stat-card { background: var(--card); border: 1px solid var(--border); border-radius: var(--radius); padding: 10px 14px; display: flex; flex-direction: column; gap: 4px; }
.stat-label { font-size: 11px; color: var(--muted); }
.stat-val { font-size: 18px; font-weight: 700; color: var(--text); font-family: var(--font-mono); }
.chart-panel { background: var(--card); border: 1px solid var(--border); border-radius: var(--radius-lg); padding: 14px; display: flex; flex-direction: column; gap: 8px; }
.chart-title { font-size: 11px; color: var(--muted); font-weight: 600; letter-spacing: 0.04em; }
.chart-note { font-size: 12px; color: var(--dim); line-height: 1.5; margin: 0; max-width: 520px; }
.crosslink-card { background: var(--card); border: 1px solid var(--border); border-left: 3px solid var(--cyan); border-radius: var(--radius); padding: 14px 18px; display: flex; flex-direction: column; gap: 8px; }
.crosslink-header { display: flex; align-items: center; gap: 8px; }
.crosslink-icon { font-size: 16px; color: var(--cyan); }
.crosslink-label { font-size: 13px; font-weight: 700; color: var(--cyan); }
.crosslink-body { font-size: 13px; color: var(--muted); line-height: 1.6; margin: 0; }
.crosslink-badges { display: flex; gap: 8px; flex-wrap: wrap; }
.xlink-badge { font-size: 11px; padding: 2px 9px; background: color-mix(in srgb, var(--cyan) 12%, transparent); border: 1px solid var(--cyan); border-radius: 20px; color: var(--cyan); }
.mono { font-family: var(--font-mono); }
</style>