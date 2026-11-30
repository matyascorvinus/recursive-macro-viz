<script setup lang="ts">
/**
 * Chapter 18: Incomplete Markets (Aiyagari)
 * Visualizations:
 *   1. Aiyagari Equilibrium — VFI policy functions + stationary wealth distribution
 *   2. Wealth Inequality — Lorenz curve, Gini coefficient, precautionary savings wedge
 */

import { ref, computed, watch } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import { colors } from '@/theme/anthropic'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'

// ═══════════════════════════════════════════════════════════════
// MODEL PARAMETERS
// ═══════════════════════════════════════════════════════════════

const beta   = ref(0.96)
const r      = ref(0.04)
const sigma  = ref(2.0)
const yHi    = ref(1.5)
const pHH    = ref(0.90)   // P(hi|hi)
const aBorrow = ref(-0.5)  // borrowing limit (negative = allows borrowing)

// Derived low income: normalize so E[y] = 1
// y_lo = (2 - y_hi * π_hi) / π_lo  where π_hi = (1-p_LL)/(2-p_HH-p_LL)
// For simplicity: y_lo = 2 - y_hi (symmetric around 1)
const yLo = computed(() => Math.max(0.05, 2 - yHi.value))

// ═══════════════════════════════════════════════════════════════
// VFI SOLVER
// ═══════════════════════════════════════════════════════════════

const N_A  = 60
const A_MAX = 6.0

interface VFIResult {
  aGrid: number[]
  polLo: number[]   // a'(a, y_lo) — index into aGrid
  polHi: number[]   // a'(a, y_hi)
  cLo:   number[]   // c(a, y_lo)
  cHi:   number[]   // c(a, y_hi)
  distLo: number[]  // stationary distribution mass, low income
  distHi: number[]  // stationary distribution mass, high income
}

function crra(c: number, sig: number): number {
  if (c <= 1e-10) return -1e15
  return sig === 1 ? Math.log(c) : (Math.pow(c, 1 - sig) - 1) / (1 - sig)
}

function solveVFI(
  betaV: number, rV: number, sigV: number,
  yLoV: number, yHiV: number,
  pHHv: number, aMinV: number,
  maxIter = 300
): VFIResult {
  // Income Markov: 0=lo, 1=hi
  // P(lo|lo) = pLL, P(hi|hi) = pHH
  // Symmetric: pLL ≈ pHH for simplicity
  const pLL = pHHv  // symmetric persistence
  const P = [
    [pLL,      1 - pLL],   // from lo
    [1 - pHHv, pHHv   ],   // from hi
  ]
  const Y = [yLoV, yHiV]

  // Asset grid
  const aLo = Math.max(-2, aMinV)
  const aGrid: number[] = Array.from({ length: N_A }, (_, i) => aLo + (i / (N_A - 1)) * (A_MAX - aLo))

  // Borrowing constraint index: first a >= aMinV
  const bIdx = Math.max(0, aGrid.findIndex(a => a >= aMinV))

  // Value function: V[yi][ai]
  let V: number[][] = [new Array(N_A).fill(0), new Array(N_A).fill(0)]
  const polIdx: number[][] = [new Array(N_A).fill(bIdx), new Array(N_A).fill(bIdx)]

  const TOL = 1e-5

  for (let iter = 0; iter < maxIter; iter++) {
    let maxErr = 0
    const newV: number[][] = [new Array(N_A), new Array(N_A)]

    for (let yi = 0; yi < 2; yi++) {
      for (let ai = 0; ai < N_A; ai++) {
        const wealth = (1 + rV) * aGrid[ai] + Y[yi]
        let best = -Infinity
        let bestApi = bIdx

        // Monotone search: start from previous policy (Howard improvement hint)
        const startApi = Math.max(bIdx, polIdx[yi][ai] > 0 ? polIdx[yi][ai] - 1 : bIdx)

        for (let api = startApi; api < N_A; api++) {
          const c = wealth - aGrid[api]
          if (c <= 0) break  // c must be positive; further api only worse (grid is increasing)

          const EV = P[yi][0] * V[0][api] + P[yi][1] * V[1][api]
          const val = crra(c, sigV) + betaV * EV

          if (val > best) {
            best = val
            bestApi = api
          } else if (api > startApi + 2) {
            // Concavity: once value starts declining, stop
            break
          }
        }

        newV[yi][ai] = best
        polIdx[yi][ai] = bestApi
        maxErr = Math.max(maxErr, Math.abs(newV[yi][ai] - V[yi][ai]))
      }
    }

    V = newV
    if (maxErr < TOL) break
  }

  // Policy functions: a'(a, y) and c(a, y)
  const polLo = polIdx[0].map(api => aGrid[api])
  const polHi = polIdx[1].map(api => aGrid[api])
  const cLo   = aGrid.map((a, ai) => (1 + rV) * a + Y[0] - aGrid[polIdx[0][ai]])
  const cHi   = aGrid.map((a, ai) => (1 + rV) * a + Y[1] - aGrid[polIdx[1][ai]])

  // ── Stationary distribution via iteration ──────────────────
  // μ[yi][ai] = mass at (yi, ai)
  let mu: number[][] = [new Array(N_A).fill(0.5 / N_A), new Array(N_A).fill(0.5 / N_A)]

  for (let dIter = 0; dIter < 2000; dIter++) {
    const newMu: number[][] = [new Array(N_A).fill(0), new Array(N_A).fill(0)]

    for (let yi = 0; yi < 2; yi++) {
      for (let ai = 0; ai < N_A; ai++) {
        if (mu[yi][ai] < 1e-15) continue
        const api = polIdx[yi][ai]
        for (let yj = 0; yj < 2; yj++) {
          newMu[yj][api] += P[yi][yj] * mu[yi][ai]
        }
      }
    }

    // Check convergence
    let distErr = 0
    for (let yi = 0; yi < 2; yi++)
      for (let ai = 0; ai < N_A; ai++)
        distErr = Math.max(distErr, Math.abs(newMu[yi][ai] - mu[yi][ai]))

    mu = newMu
    if (distErr < 1e-7) break
  }

  // Normalize
  const total = mu[0].reduce((s, v) => s + v, 0) + mu[1].reduce((s, v) => s + v, 0)
  const distLo = mu[0].map(v => v / total)
  const distHi = mu[1].map(v => v / total)

  return { aGrid, polLo, polHi, cLo, cHi, distLo, distHi }
}

// Reactive VFI result (recomputed on parameter change)
const vfiResult = computed(() =>
  solveVFI(
    beta.value, r.value, sigma.value,
    yLo.value, yHi.value,
    pHH.value, aBorrow.value
  )
)

// Aggregate savings K = Σ a · μ(a)
const aggK = computed(() => {
  const { aGrid, distLo, distHi } = vfiResult.value
  return aGrid.reduce((s, a, i) => s + a * (distLo[i] + distHi[i]), 0)
})

// ═══════════════════════════════════════════════════════════════
// SECTION 1: POLICY FUNCTIONS + DISTRIBUTION
// ═══════════════════════════════════════════════════════════════

// Policy function chart
const pfW = 400, pfH = 280
const pfM = { top: 12, right: 14, bottom: 40, left: 52 }
const pfIW = pfW - pfM.left - pfM.right
const pfIH = pfH - pfM.top  - pfM.bottom

const pfXSc = computed(() => {
  const { aGrid } = vfiResult.value
  return d3.scaleLinear().domain([aGrid[0], aGrid[N_A - 1]]).range([0, pfIW])
})
const pfYSc = computed(() => {
  const { aGrid } = vfiResult.value
  return d3.scaleLinear().domain([aGrid[0], aGrid[N_A - 1]]).range([pfIH, 0])
})
const pfXTicks = computed(() => pfXSc.value.ticks(5))
const pfYTicks = computed(() => pfYSc.value.ticks(5))

type PfPt = { a: number; ap: number }
const pfLineGen = d3.line<PfPt>()

const polLoPath = computed(() => {
  const { aGrid, polLo } = vfiResult.value
  const pts: PfPt[] = aGrid.map((a, i) => ({ a, ap: polLo[i] }))
  return pfLineGen.x(d => pfXSc.value(d.a)).y(d => pfYSc.value(d.ap))(pts) ?? ''
})
const polHiPath = computed(() => {
  const { aGrid, polHi } = vfiResult.value
  const pts: PfPt[] = aGrid.map((a, i) => ({ a, ap: polHi[i] }))
  return pfLineGen.x(d => pfXSc.value(d.a)).y(d => pfYSc.value(d.ap))(pts) ?? ''
})

// 45-degree line
const fortyFivePath = computed(() => {
  const { aGrid } = vfiResult.value
  const lo = aGrid[0], hi = aGrid[N_A - 1]
  return `M${pfXSc.value(lo)},${pfYSc.value(lo)} L${pfXSc.value(hi)},${pfYSc.value(hi)}`
})

// Buffer-stock target: intersection of polLo with 45° (where a'=a for low income)
const bufferTarget = computed(() => {
  const { aGrid, polLo } = vfiResult.value
  for (let i = 0; i < N_A - 1; i++) {
    if (polLo[i] <= aGrid[i] && polLo[i + 1] >= aGrid[i + 1]) {
      // Linear interpolation
      return (aGrid[i] + aGrid[i + 1]) / 2
    }
    if (polLo[i] >= aGrid[i] && polLo[i + 1] <= aGrid[i + 1]) {
      return (aGrid[i] + aGrid[i + 1]) / 2
    }
  }
  return aGrid[Math.floor(N_A / 3)]
})

// Wealth distribution histogram chart
const dhW = 400, dhH = 220
const dhM = { top: 12, right: 14, bottom: 40, left: 52 }
const dhIW = dhW - dhM.left - dhM.right
const dhIH = dhH - dhM.top  - dhM.bottom

// Marginal distribution over a: sum over income states
const margDist = computed(() => {
  const { distLo, distHi } = vfiResult.value
  return distLo.map((v, i) => v + distHi[i])
})

const dhXSc = computed(() => {
  const { aGrid } = vfiResult.value
  return d3.scaleLinear().domain([aGrid[0], aGrid[N_A - 1]]).range([0, dhIW])
})
const dhYSc = computed(() => {
  const maxM = d3.max(margDist.value) ?? 0.1
  return d3.scaleLinear().domain([0, maxM * 1.1]).range([dhIH, 0])
})
const dhXTicks = computed(() => dhXSc.value.ticks(5))
const dhYTicks = computed(() => dhYSc.value.ticks(4))

// Bar width in SVG units
const barW = computed(() => {
  const { aGrid } = vfiResult.value
  return dhXSc.value(aGrid[1]) - dhXSc.value(aGrid[0])
})

// ═══════════════════════════════════════════════════════════════
// SECTION 2: INEQUALITY — LORENZ CURVE + GINI
// ═══════════════════════════════════════════════════════════════

// Build Lorenz curve from marginal distribution
// Sort (a, mass) by wealth level, compute cumulative population share and wealth share
const lorenzData = computed(() => {
  const { aGrid } = vfiResult.value
  const marg = margDist.value

  // Shift wealth to be positive for Lorenz (add |min| if negative)
  const aMin = aGrid[0]
  const shift = aMin < 0 ? -aMin + 0.01 : 0
  const totalWealth = aGrid.reduce((s, a, i) => s + (a + shift) * marg[i], 0)

  if (totalWealth <= 0) return [{ popShare: 0, wealthShare: 0 }, { popShare: 1, wealthShare: 1 }]

  let cumPop = 0, cumWealth = 0
  const pts: Array<{ popShare: number; wealthShare: number }> = [{ popShare: 0, wealthShare: 0 }]

  // Already sorted by aGrid (ascending)
  for (let i = 0; i < N_A; i++) {
    cumPop    += marg[i]
    cumWealth += (aGrid[i] + shift) * marg[i]
    pts.push({ popShare: cumPop, wealthShare: cumWealth / totalWealth })
  }

  return pts
})

// Gini coefficient: 1 - 2 · ∫Lorenz(p)dp ≈ 1 - 2 · Σ trapezoid areas
const gini = computed(() => {
  const pts = lorenzData.value
  let area = 0
  for (let i = 1; i < pts.length; i++) {
    const dx = pts[i].popShare - pts[i - 1].popShare
    area += dx * (pts[i].wealthShare + pts[i - 1].wealthShare) / 2
  }
  return Math.max(0, Math.min(1, 1 - 2 * area))
})

// Complete markets benchmark: all wealth at same level → Gini = 0
// Lorenz chart
const lcW = 380, lcH = 300
const lcM = { top: 12, right: 14, bottom: 42, left: 54 }
const lcIW = lcW - lcM.left - lcM.right
const lcIH = lcH - lcM.top  - lcM.bottom

const lcXSc = d3.scaleLinear().domain([0, 1]).range([0, lcIW])
const lcYSc = d3.scaleLinear().domain([0, 1]).range([lcIH, 0])
const lcXTicks = lcXSc.ticks(5)
const lcYTicks = lcYSc.ticks(5)

type LcPt = { popShare: number; wealthShare: number }
const lcLineGen = d3.line<LcPt>()
const lorenzPath = computed(() =>
  lcLineGen
    .x(d => lcXSc(d.popShare))
    .y(d => lcYSc(d.wealthShare))(lorenzData.value) ?? ''
)
// 45° line = perfect equality
const equalityPath = `M${lcXSc(0)},${lcYSc(0)} L${lcXSc(1)},${lcYSc(1)}`

// Precautionary savings wedge: r_Aiyagari - r_complete_markets
// In complete markets, r = 1/β - 1 (steady state with no risk)
const rCompMkt = computed(() => 1 / beta.value - 1)
const precautWedge = computed(() => rCompMkt.value - r.value)

// Bottom 50% wealth share from Lorenz curve
const bottom50Share = computed(() => {
  const pts = lorenzData.value
  const p50 = pts.find(p => p.popShare >= 0.5)
  return p50 ? (p50.wealthShare * 100).toFixed(1) + '%' : 'n/a'
})

// Suppress unused warning for watch — used to force recomputation signal
watch([beta, r, sigma, yHi, pHH, aBorrow], () => { /* recompute via computed */ })
</script>

<template>
  <div class="chapter-page">
    <header class="ch-header">
      <div class="ch-num mono">Chapter 18</div>
      <h1 class="ch-title">Incomplete Markets (Aiyagari)</h1>
      <p class="ch-subtitle">Buffer-stock saving, stationary wealth distribution, Lorenz curve, Gini</p>
    </header>

    <ChapterIntro
      overview="Chapter 18 studies general equilibrium with incomplete asset markets. When agents cannot fully insure against idiosyncratic risk, prices and allocations differ systematically from the Arrow-Debreu benchmark. The chapter covers the Bewley-Aiyagari model (incomplete markets with capital), constrained efficiency, and the welfare costs of market incompleteness."
      :keyIdeas="[
        'Aiyagari (1994) equilibrium: the interest rate r is endogenously lower than the discount rate ρ in the incomplete markets steady state. Precautionary saving creates excess capital demand, pushing r down — sometimes dramatically below the complete-markets rate.',
        'Constrained inefficiency: with incomplete markets, the competitive equilibrium is generally not constrained Pareto efficient. The government can, in principle, improve welfare with asset market interventions even when it faces the same information and market frictions.',
        'Huggett (1993) pure exchange version: agents trade a single bond in zero net supply. The equilibrium interest rate adjusts to clear the bond market. Lower r forces agents to self-insure more with precautionary saving — the model endogenizes the precautionary premium.',
        'Welfare costs of incompleteness: the consumption equivalent welfare loss from missing insurance markets is typically small (Lucas 1987 estimates 0.1% of consumption) for aggregate risk, but much larger for idiosyncratic risk where consumption volatility is high.'
      ]"
    />

    <!-- ═══════════════════════════════════════════════════════════ -->
    <!-- SECTION 1: AIYAGARI EQUILIBRIUM -->
    <!-- ═══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">
        Aiyagari Equilibrium: Policy Functions &amp; Distribution
        <span class="section-badge">FLAGSHIP VISUALIZATION</span>
      </h2>
      <p class="section-desc">
        Households face idiosyncratic income risk y_t ∈ {y_lo, y_hi} and cannot insure against it.
        They self-insure by accumulating precautionary savings. Value function iteration yields policy
        a'(a, y); the stationary distribution μ(a, y) aggregates to capital K = ∫ a dμ.
        Buffer-stock target: where policy crosses the 45° line under low income.
      </p>

      <div class="eq-row">
        <EquationCard
          :latex="'V(a,y) = \\max_{a\'\\geq\\underline{a}}\\left\\{u(c) + \\beta\\sum_{y\'}\\Pi(y,y\')\\,V(a\',y\')\\right\\}'"
          label="Bellman equation"
          description="c = (1+r)a + y − a' ≥ 0; borrowing limit a' ≥ ā"
          purpose="The individual optimization problem in the Aiyagari model: choose saving a' to maximize utility plus continuation value."
          intuition="This is essentially Ch17's Bellman but in general equilibrium: r and w are now endogenous prices determined by aggregate capital K = ∫a dμ. The key difference from complete markets is that there is no insurance against idiosyncratic income shocks s_t."
          notation="V(a,y) — value function; a' — next-period assets; ā — borrowing floor; u(c) — period utility; β — discount factor; Π(y,y') — income transition; r,w — equilibrium interest rate and wage"
        />
        <EquationCard
          :latex="'K = \\int a\\,d\\mu(a,y), \\quad r = f\'(K) - \\delta'"
          label="Aiyagari equilibrium"
          :color="colors.yellow"
          :highlight="true"
          description="Aggregate K clears capital market; partial equilibrium here: r exogenous"
          purpose="Defines the general equilibrium: aggregate capital equals the mean of the stationary wealth distribution, and prices clear markets."
          intuition="In complete markets, r = 1/β - 1. With incomplete markets and precautionary saving, households want to save more — excess demand for assets drives r down below 1/β - 1. The equilibrium r* is determined by the fixed-point condition K = ∫a dμ."
          notation="K — aggregate capital; μ(a,y) — stationary wealth distribution; r = f'(K) - δ — equilibrium interest rate; f'(K) — marginal product of capital; δ — depreciation"
        />
        <EquationCard
          :latex="'r^{\\text{CM}} = \\frac{1}{\\beta}-1 > r^{\\text{Aiyagari}}'"
          label="Precautionary savings wedge"
          :color="colors.cyan"
          description="Uninsured risk → over-saving → lower equilibrium r"
          purpose="Shows that the incomplete-markets interest rate lies strictly below the complete-markets rate — the 'precautionary wedge.'"
          intuition="At r^CM = 1/β - 1, agents have zero net saving in the complete-markets model. But with uninsurable risk, they want positive precautionary savings even at that rate. The market must lower r to clear — the lower r^ is the hallmark of Aiyagari equilibrium."
          notation="r^CM — complete markets interest rate; r^Aiyagari — incomplete markets equilibrium rate; β — discount factor"
        />
      </div>

      <div class="eq-grid">
        <EquationCard
          latex="c_t + a_{t+1} = (1+r)\,a_t + w\,s_t"
          label="18.2.2 — Budget constraint"
          tag="18.2.2"
          description="Household budget: consumption plus next-period assets equals wealth plus labor income"
          :color="colors.cyan"
          purpose="The household's flow budget constraint in the Aiyagari model with labor income."
          intuition="Labor income w·s_t varies with idiosyncratic productivity s_t while the interest rate r is aggregate. Because s_t is not insurable, this equation directly links consumption to individual luck — the fundamental source of wealth inequality in the model."
          notation="c_t — consumption; a_{t+1} — next-period assets; r — interest rate; a_t — current assets; w — wage rate; s_t — idiosyncratic productivity"
        />
        <EquationCard
          latex="\lambda_{t+1}(a',s') = \sum_s \sum_{\{a:\,a'=g(a,s)\}} \lambda_t(a,s)\,\mathcal{P}(s,s')"
          label="18.2.4 — Distribution dynamics"
          tag="18.2.4"
          description="Law of motion for the joint wealth-employment distribution; fixed point = stationary distribution"
          :color="colors.yellow"
          :highlight="true"
          purpose="Describes how the cross-sectional distribution of assets and income evolves over time."
          intuition="The distribution λ_{t+1} is a linear mapping of λ_t via the optimal policy g(a,s) and the Markov transition 𝒫(s,s'). In steady state, λ_t = λ_{t+1} — the distribution is invariant. This fixed-point equation characterizes the stationary wealth distribution."
          notation="λ_t(a,s) — cross-sectional density; g(a,s) — optimal saving policy; 𝒫(s,s') — income transition; a' — next-period assets; s' — next income state"
        />
        <EquationCard
          latex="u'(c_t) \geq \beta(1+r)\,E_t u'(c_{t+1}), \quad = \text{ if } a_{t+1} > \underline{a}"
          label="18.4.2 — Euler with constraint"
          tag="18.4.2"
          description="Nonstochastic-income Euler inequality: holds with equality unless the borrowing limit a_{t+1} = −φ binds"
          :color="colors.magenta"
          purpose="First-order condition for saving under a borrowing limit: an equality when the household holds assets above the limit, an inequality when it is pinned at the limit."
          intuition="With β(1+r) < 1 the household is impatient relative to the market return, so absent risk consumption declines over time until it hits the borrowing limit and stays there. Income risk adds a precautionary motive that keeps assets off the limit most of the time. In the policy-function chart, the region where a' sits flat at the floor is where this condition holds with strict inequality — tightening \underline{a} enlarges that region and increases bunching at the constraint."
          notation="u'(c_t) — marginal utility of consumption; β — discount factor; r — net interest rate; E_t — conditional expectation; c_{t+1} — next-period consumption; a_{t+1} — assets carried into t+1; \underline{a} — borrowing limit (−φ in the book)"
        />
        <EquationCard
          latex="w = \frac{\partial F(K,N)}{\partial N}, \quad r = \frac{\partial F(K,N)}{\partial K} - \delta"
          label="18.2.5 — Factor prices"
          tag="18.2.5"
          description="Aiyagari equilibrium: factor prices from aggregate production function F(K,N)"
          purpose="Condition (a) of a stationary Aiyagari equilibrium: competitive firms pay labour and capital their marginal products, linking household prices to aggregate capital."
          intuition="Households take w and r as given when solving their savings problem; the firm side closes the model by pricing factors off the aggregate stock K = ∫a dλ. More precautionary saving raises K, which lowers the marginal product of capital and hence r and raises w. Equilibrium is the r at which the capital households want to hold equals the capital firms demand at that r."
          notation="w — wage rate; r — net interest (rental rate less depreciation); F(K,N) — aggregate production function; K — aggregate capital; N — aggregate effective labour; δ — depreciation rate"
        />
      </div>

      <div class="slider-grid">
        <SliderControl v-model="beta"    :min="0.88" :max="0.99" :step="0.005" label="\beta" />
        <SliderControl v-model="r"       :min="0.01" :max="0.08" :step="0.005" label="r \text{ (interest rate)}" />
        <SliderControl v-model="sigma"   :min="0.5"  :max="5.0"  :step="0.1"   label="\sigma \text{ (CRRA)}" />
        <SliderControl v-model="yHi"     :min="1.1"  :max="2.5"  :step="0.05"  label="y_H \text{ (income variance)}" />
        <SliderControl v-model="pHH"     :min="0.50" :max="0.98" :step="0.01"  label="P(H|H) \text{ (persistence)}" />
        <SliderControl v-model="aBorrow" :min="-1.5" :max="0.0"  :step="0.05"  label="\underline{a} \text{ (borrow limit)}" />
      </div>

      <div class="chart-row">
        <!-- Policy function chart -->
        <div class="chart-panel">
          <div class="chart-title">Savings policy a'(a,y) vs 45° line</div>
          <svg viewBox="0 0 400 280" style="width:100%; height:auto">
            <g :transform="`translate(${pfM.left},${pfM.top})`">
              <line v-for="t in pfXTicks" :key="`pfxg${t}`"
                :x1="pfXSc(t)" :x2="pfXSc(t)" y1="0" :y2="pfIH"
                stroke="var(--border)" stroke-width="1" />
              <line v-for="t in pfYTicks" :key="`pfyg${t}`"
                x1="0" :x2="pfIW" :y1="pfYSc(t)" :y2="pfYSc(t)"
                stroke="var(--border)" stroke-width="1" />

              <!-- 45° line -->
              <path :d="fortyFivePath" fill="none" stroke="var(--muted)"
                stroke-width="1.5" stroke-dasharray="5,4" opacity="0.6" />

              <!-- Policy functions -->
              <path :d="polLoPath" fill="none" :stroke="colors.accent" stroke-width="2.5" />
              <path :d="polHiPath" fill="none" :stroke="colors.cyan"   stroke-width="2.5" />

              <!-- Buffer-stock target marker -->
              <line :x1="pfXSc(bufferTarget)" :x2="pfXSc(bufferTarget)" y1="0" :y2="pfIH"
                :stroke="colors.yellow" stroke-width="1.5" stroke-dasharray="4,3" opacity="0.8" />
              <text :x="pfXSc(bufferTarget)+3" y="12" font-size="9" :fill="colors.yellow">
                a*={{ bufferTarget.toFixed(2) }}
              </text>

              <g :transform="`translate(0,${pfIH})`">
                <line x1="0" :x2="pfIW" stroke="var(--border)" />
                <text v-for="t in pfXTicks" :key="`pfxt${t}`"
                  :x="pfXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
                <text :x="pfIW/2" y="32" text-anchor="middle" font-size="10" fill="var(--muted)">current assets a</text>
              </g>
              <g>
                <line x1="0" x2="0" y1="0" :y2="pfIH" stroke="var(--border)" />
                <text v-for="t in pfYTicks" :key="`pfyt${t}`"
                  x="-6" :y="pfYSc(t)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
                <text x="-40" :y="pfIH/2" text-anchor="middle" font-size="10" fill="var(--muted)"
                  :transform="`rotate(-90,-40,${pfIH/2})`">next period a'</text>
              </g>

              <!-- Legend -->
              <g :transform="`translate(${pfIW - 104}, 4)`">
                <rect width="104" height="42" fill="var(--panel)" rx="3" opacity="0.92" />
                <line x1="6" y1="12" x2="22" y2="12" :stroke="colors.accent" stroke-width="2" />
                <text x="26" y="15" font-size="9" fill="var(--muted)">y = y_lo={{ yLo.toFixed(2) }}</text>
                <line x1="6" y1="28" x2="22" y2="28" :stroke="colors.cyan" stroke-width="2" />
                <text x="26" y="31" font-size="9" fill="var(--muted)">y = y_hi={{ yHi.toFixed(2) }}</text>
              </g>
            </g>
          </svg>
          <p class="chart-note">
            Red line (low income) crosses 45° at buffer-stock target a* ≈ {{ bufferTarget.toFixed(2) }}.
            High-income agents (cyan) dissave more aggressively below a*.
            Tighten borrowing limit ā to see kink and bunching at constraint.
          </p>
        </div>

        <!-- Wealth distribution -->
        <div class="chart-panel">
          <div class="chart-title">Stationary wealth distribution μ(a) — marginal over income states</div>
          <svg viewBox="0 0 400 220" style="width:100%; height:auto">
            <g :transform="`translate(${dhM.left},${dhM.top})`">
              <line v-for="t in dhXTicks" :key="`dhxg${t}`"
                :x1="dhXSc(t)" :x2="dhXSc(t)" y1="0" :y2="dhIH"
                stroke="var(--border)" stroke-width="1" />
              <line v-for="t in dhYTicks" :key="`dhyg${t}`"
                x1="0" :x2="dhIW" :y1="dhYSc(t)" :y2="dhYSc(t)"
                stroke="var(--border)" stroke-width="1" />

              <!-- Bars -->
              <rect
                v-for="(mass, i) in margDist"
                :key="`bar${i}`"
                :x="dhXSc(vfiResult.aGrid[i]) - barW/2"
                :y="dhYSc(mass)"
                :width="Math.max(1, barW - 1)"
                :height="dhIH - dhYSc(mass)"
                :fill="colors.cyan"
                opacity="0.7"
              />

              <!-- Buffer-stock marker -->
              <line :x1="dhXSc(bufferTarget)" :x2="dhXSc(bufferTarget)" y1="0" :y2="dhIH"
                :stroke="colors.yellow" stroke-width="1.5" stroke-dasharray="4,3" opacity="0.8" />

              <g :transform="`translate(0,${dhIH})`">
                <line x1="0" :x2="dhIW" stroke="var(--border)" />
                <text v-for="t in dhXTicks" :key="`dhxt${t}`"
                  :x="dhXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
                <text :x="dhIW/2" y="32" text-anchor="middle" font-size="10" fill="var(--muted)">wealth a</text>
              </g>
              <g>
                <line x1="0" x2="0" y1="0" :y2="dhIH" stroke="var(--border)" />
                <text v-for="t in dhYTicks" :key="`dhyt${t}`"
                  x="-6" :y="dhYSc(t)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t.toFixed(3) }}</text>
                <text x="-40" :y="dhIH/2" text-anchor="middle" font-size="10" fill="var(--muted)"
                  :transform="`rotate(-90,-40,${dhIH/2})`">mass μ(a)</text>
              </g>
            </g>
          </svg>
          <p class="chart-note">
            Mass concentrates near the buffer-stock target. Fat right tail emerges with
            high income persistence (high pHH). Yellow line = target a*.
          </p>
        </div>
      </div>

      <!-- Aggregate stats -->
      <div class="stats-grid-4">
        <div class="stat-card">
          <div class="stat-label">Aggregate K = ∫a dμ</div>
          <div class="stat-val" :style="{ color: colors.cyan }">{{ aggK.toFixed(3) }}</div>
        </div>
        <div class="stat-card">
          <div class="stat-label">Buffer-stock target a*</div>
          <div class="stat-val" :style="{ color: colors.yellow }">{{ bufferTarget.toFixed(3) }}</div>
        </div>
        <div class="stat-card">
          <div class="stat-label">y_lo (low income)</div>
          <div class="stat-val" :style="{ color: colors.accent }">{{ yLo.toFixed(2) }}</div>
        </div>
        <div class="stat-card">
          <div class="stat-label">y_hi (high income)</div>
          <div class="stat-val" :style="{ color: colors.magenta }">{{ yHi.toFixed(2) }}</div>
        </div>
      </div>
    </section>

    <!-- ═══════════════════════════════════════════════════════════ -->
    <!-- SECTION 2: WEALTH INEQUALITY -->
    <!-- ═══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Wealth Inequality: Lorenz Curve &amp; Gini</h2>
      <p class="section-desc">
        The stationary distribution induces wealth inequality even though agents are ex-ante identical.
        The Lorenz curve lies below the 45° equality line; the Gini coefficient measures the area
        between them. Incomplete markets generate endogenous inequality via luck in the income process.
        The precautionary savings wedge r_CM − r_Aiyagari measures aggregate over-saving relative to
        the complete-markets benchmark.
      </p>

      <div class="eq-row">
        <EquationCard
          :latex="'G = 1 - 2\\int_0^1 L(p)\\,dp \\approx 1 - 2\\sum_i \\Delta p_i \\cdot \\frac{L_i + L_{i-1}}{2}'"
          label="Gini coefficient"
          description="0 = perfect equality, 1 = one agent owns everything"
          purpose="Summarises the inequality of the stationary wealth distribution in one number, computed from the Lorenz curve by the trapezoid rule."
          intuition="The Lorenz curve L(p) gives the wealth share of the poorest fraction p of households; under perfect equality L(p) = p and its integral is ½, so G = 0. The further the curve sags below the 45° line, the smaller the area under it and the larger G. In the Aiyagari model inequality comes purely from luck: larger income dispersion (y_hi) or more persistent shocks (pHH) spread out wealth and raise the Gini."
          notation="G — Gini coefficient; L(p) — Lorenz curve: share of wealth held by the poorest fraction p; p — cumulative population share; \Delta p_i — population share of bin i; L_i — cumulative wealth share up to bin i"
        />
        <EquationCard
          :latex="'r^{\\text{CM}} - r^{\\text{Ai}} = \\underbrace{\\tfrac{1}{\\beta}-1}_{\\text{no risk}} - r > 0'"
          label="Precautionary savings wedge"
          :color="colors.magenta"
          :highlight="true"
          description="Uninsured risk lowers equilibrium r below complete-markets benchmark"
          purpose="Measures the gap between the complete-markets interest rate (the rate of time preference) and the incomplete-markets rate — the size of aggregate precautionary over-saving."
          intuition="Without risk, steady-state asset demand is determinate only at r = ρ = 1/β − 1; with uninsurable income risk, asset demand explodes as r approaches ρ, so markets must clear at r < ρ. The wedge therefore grows with the amount of uninsurable risk and with risk aversion σ, and falls as borrowing limits loosen. In the panel, r is a slider, so the stat shown is simply 1/β − 1 − r for the chosen values."
          notation="r^{\text{CM}} — complete-markets interest rate; r^{\text{Ai}} — Aiyagari (incomplete-markets) interest rate; β — discount factor; r — interest rate in the simulation"
        />
      </div>

      <div class="eq-grid">
        <EquationCard
          latex="a_t \geq -\frac{\underline{s}\,w}{r}"
          label="18.5.2 — Natural debt limit"
          tag="18.5.2"
          description="Natural borrowing limit: cannot borrow more than PV of minimum future income"
          :color="colors.cyan"
          purpose="Derives the loosest borrowing limit consistent with repaying debt for sure, by requiring the present-value budget to hold almost surely with c_t ≥ 0."
          intuition="If the household must be able to repay along every income path, the worst path — the lowest employment state forever — sets the limit: the perpetuity value s̲w/r of minimum labour income. Because the bound is computed for the worst case rather than in expectation, debt is risk-free. A higher r shrinks the PV of future income and tightens the natural limit; if s̲ = 0 the household cannot borrow at all."
          notation="a_t — assets held at t (negative = debt); \underline{s} — lowest labour endowment (employment) state; w — wage rate; r — net interest rate"
        />
        <EquationCard
          latex="v(z_t, s_t) = \max_{\hat{a}_{t+1}\geq 0}\left\{u(z_t - \hat{a}_{t+1}) + \beta\,E\,v(z_{t+1}, s_{t+1})\right\}"
          label="18.5.6 — Aiyagari Bellman"
          tag="18.5.6"
          description="Single-state-variable formulation: z_t = ws_t + (1+r)a_t + φ (disposable resources incl. borrowing capacity) captures all relevant info when s is i.i.d."
          :color="colors.yellow"
          purpose="Recasts the household problem in terms of disposable resources z_t and shifted assets â_{t+1} = a_{t+1} + φ ≥ 0, so the borrowing constraint becomes a simple nonnegativity constraint."
          intuition="Cash-on-hand z_t bundles current labour income, gross asset income and borrowing capacity, so it is all the household needs to know about its budget. With i.i.d. shocks s_t has no predictive value and drops out — the value and policy functions depend on z_t alone. Shifting by φ means any debt limit, natural or ad hoc, is handled the same way, and the kink in the policy function occurs where â_{t+1} = 0."
          notation="v(z_t,s_t) — value function; z_t — disposable resources (cash-on-hand); s_t — employment/endowment state; \hat{a}_{t+1} — assets plus borrowing capacity, a_{t+1} + φ; u — period utility; β — discount factor; E — expectation over s_{t+1}"
        />
        <EquationCard
          latex="\phi = \min\!\left\{b,\,\frac{\underline{s}\,w}{r}\right\}"
          label="18.5.4 — Ad hoc debt limit"
          tag="18.5.4"
          description="Aiyagari: tighter of exogenous limit b and natural borrowing constraint"
          :color="colors.magenta"
          purpose="Specifies the borrowing limit a_t ≥ −φ that Aiyagari imposes: the tighter of an arbitrary ad hoc limit b and the natural debt limit."
          intuition="The natural limit only guarantees repayment; actual credit markets may lend much less, which b captures. A smaller φ forces households to hold more of their buffer as positive assets, which raises precautionary saving, raises aggregate K and lowers r. With b below s̲w/r the ad hoc limit binds and the natural limit is irrelevant — the case the borrow-limit slider explores."
          notation="φ — maximum debt allowed (borrowing limit a_t ≥ −φ); b — ad hoc debt limit parameter; \underline{s} — lowest employment state; w — wage rate; r — net interest rate"
        />
      </div>

      <div class="chart-row">
        <!-- Lorenz curve -->
        <div class="chart-panel">
          <div class="chart-title">Lorenz curve — incomplete markets (cyan) vs perfect equality (dashed)</div>
          <svg viewBox="0 0 380 300" style="width:100%; height:auto">
            <g :transform="`translate(${lcM.left},${lcM.top})`">
              <line v-for="t in lcXTicks" :key="`lcxg${t}`"
                :x1="lcXSc(t)" :x2="lcXSc(t)" y1="0" :y2="lcIH"
                stroke="var(--border)" stroke-width="1" />
              <line v-for="t in lcYTicks" :key="`lcyg${t}`"
                x1="0" :x2="lcIW" :y1="lcYSc(t)" :y2="lcYSc(t)"
                stroke="var(--border)" stroke-width="1" />

              <!-- Shaded Gini area -->
              <path
                :d="lorenzPath + ` L${lcXSc(1)},${lcYSc(0)} L${lcXSc(0)},${lcYSc(0)} Z`"
                :fill="colors.cyan" opacity="0.08"
              />
              <path
                :d="`M${lcXSc(0)},${lcYSc(0)} L${lcXSc(1)},${lcYSc(1)} L${lcXSc(1)},${lcYSc(0)} Z`"
                fill="var(--text)" opacity="0.04"
              />

              <!-- Perfect equality line -->
              <path :d="equalityPath" fill="none" stroke="var(--muted)"
                stroke-width="1.5" stroke-dasharray="5,4" opacity="0.6" />

              <!-- Lorenz curve -->
              <path :d="lorenzPath" fill="none" :stroke="colors.cyan" stroke-width="2.5" />

              <!-- Gini annotation -->
              <text :x="lcIW * 0.35" :y="lcIH * 0.55" text-anchor="middle"
                font-size="11" :fill="colors.yellow" font-weight="700">
                Gini = {{ gini.toFixed(3) }}
              </text>

              <g :transform="`translate(0,${lcIH})`">
                <line x1="0" :x2="lcIW" stroke="var(--border)" />
                <text v-for="t in lcXTicks" :key="`lcxt${t}`"
                  :x="lcXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
                <text :x="lcIW/2" y="32" text-anchor="middle" font-size="10" fill="var(--muted)">population share</text>
              </g>
              <g>
                <line x1="0" x2="0" y1="0" :y2="lcIH" stroke="var(--border)" />
                <text v-for="t in lcYTicks" :key="`lcyt${t}`"
                  x="-6" :y="lcYSc(t)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
                <text x="-42" :y="lcIH/2" text-anchor="middle" font-size="10" fill="var(--muted)"
                  :transform="`rotate(-90,-42,${lcIH/2})`">wealth share</text>
              </g>
            </g>
          </svg>
          <p class="chart-note">
            Cyan curve = Lorenz under incomplete markets. Shaded region between Lorenz and 45° line
            equals Gini/2. Higher income variance (y_hi) or persistence (pHH) → wider gap → higher Gini.
          </p>
        </div>

        <!-- Inequality stats -->
        <div class="stats-col" style="min-width:210px">
          <div class="stat-card highlight-card">
            <div class="stat-label">Gini coefficient</div>
            <div class="stat-val" :style="{ color: colors.yellow }">{{ gini.toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Complete markets r_CM = 1/β−1</div>
            <div class="stat-val" :style="{ color: colors.muted }">{{ (rCompMkt*100).toFixed(2) }}%</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Aiyagari r (set exogenously)</div>
            <div class="stat-val" :style="{ color: colors.cyan }">{{ (r*100).toFixed(2) }}%</div>
          </div>
          <div class="stat-card highlight-card">
            <div class="stat-label">Precautionary wedge r_CM − r</div>
            <div class="stat-val" :style="{ color: colors.magenta }">
              {{ (precautWedge * 100).toFixed(2) }}pp
            </div>
          </div>
          <div class="stat-card">
            <div class="stat-label">y_hi / y_lo ratio</div>
            <div class="stat-val" :style="{ color: colors.accent }">
              {{ (yHi / yLo).toFixed(2) }}×
            </div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Bottom 50% wealth share</div>
            <div class="stat-val">{{ bottom50Share }}</div>
          </div>
        </div>
      </div>
    </section>

    <!-- Cross-link -->
    <div class="crosslink-card">
      <div class="crosslink-header">
        <span class="crosslink-icon">→</span>
        <span class="crosslink-label">Incomplete Markets in the Roman Monetary Model</span>
      </div>
      <p class="crosslink-body">
        The Aiyagari model illustrates that even without aggregate shocks, idiosyncratic risk
        generates precautionary saving that depresses equilibrium returns. In the Roman model
        (Ch 25), debasement acted as an idiosyncratic shock to silver holders — those unlucky
        enough to hold coins before a debasement episode suffered capital losses. The resulting
        distrust (lower θ_t) compresses the sustainable policy set Ω, mirroring how higher
        income variance shifts the Lorenz curve outward.
      </p>
      <div class="crosslink-badges">
        <span class="xlink-badge">Ch 17: Self-insurance</span>
        <span class="xlink-badge">Ch 21: Incentives</span>
        <span class="xlink-badge">Ch 25: Chang model</span>
      </div>
    </div>

  <EquationDrawer :chapter="18" />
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
.stats-grid-4 { display: grid; grid-template-columns: repeat(4, 1fr); gap: 10px; }
@media (max-width: 700px) { .stats-grid-4 { grid-template-columns: 1fr 1fr; } }
.stat-card { background: var(--card); border: 1px solid var(--border); border-radius: var(--radius); padding: 10px 14px; display: flex; flex-direction: column; gap: 4px; }
.stat-card.highlight-card { border-left: 3px solid var(--yellow); }
.stat-label { font-size: 11px; color: var(--muted); }
.stat-val { font-size: 18px; font-weight: 700; color: var(--text); font-family: var(--font-mono); }
.chart-panel { background: var(--card); border: 1px solid var(--border); border-radius: var(--radius-lg); padding: 14px; display: flex; flex-direction: column; gap: 8px; }
.chart-title { font-size: 11px; color: var(--muted); font-weight: 600; letter-spacing: 0.04em; }
.chart-note { font-size: 12px; color: var(--dim); line-height: 1.5; margin: 0; max-width: 400px; }
.crosslink-card { background: var(--card); border: 1px solid var(--border); border-left: 3px solid var(--cyan); border-radius: var(--radius); padding: 14px 18px; display: flex; flex-direction: column; gap: 8px; }
.crosslink-header { display: flex; align-items: center; gap: 8px; }
.crosslink-icon { font-size: 16px; color: var(--cyan); }
.crosslink-label { font-size: 13px; font-weight: 700; color: var(--cyan); }
.crosslink-body { font-size: 13px; color: var(--muted); line-height: 1.6; margin: 0; }
.crosslink-badges { display: flex; gap: 8px; flex-wrap: wrap; }
.xlink-badge { font-size: 11px; padding: 2px 9px; background: color-mix(in srgb, var(--cyan) 12%, transparent); border: 1px solid var(--cyan); border-radius: 20px; color: var(--cyan); }
.mono { font-family: var(--font-mono); }
</style>