<script setup lang="ts">
// Chapter 20: Recursive Optimal Taxation
// Tax smoothing, implementability constraint, x_t as martingale state variable
import { ref, computed } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import { useSeededRNG } from '@/composables/useSeededRNG'
import { colors } from '@/theme/anthropic'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'

// ── Parameters ────────────────────────────────────────────────────────────────
const betaP   = ref(0.95)   // discount factor
const sigmaP  = ref(1.5)    // CRRA coefficient
const gHi     = ref(0.30)   // government expenditure high state
const gLo     = ref(0.15)   // government expenditure low state
const pHH     = ref(0.80)   // P(high|high)
const pLL     = ref(0.75)   // P(low|low)

const SIM_T  = 80
const rng    = useSeededRNG(7)

// ── Transition probabilities ──────────────────────────────────────────────────
// Markov chain: states {Lo, Hi} with transition matrix [[pLL, 1-pLL],[1-pHH, pHH]]
// Stationary: πHi = (1-pLL)/(2-pHH-pLL)
const statHi = computed(() =>
  (1 - pLL.value) / (2 - pHH.value - pLL.value))
const gBar   = computed(() =>
  statHi.value * gHi.value + (1 - statHi.value) * gLo.value)

// ── Tax regimes ───────────────────────────────────────────────────────────────
// 1. Balanced budget: τ_t = g_t each period
// 2. Tax smoothing (Barro):  τ_t = ḡ (always; deficits smoothed via debt)
// 3. AMSS/Ramsey: martingale x_t with τ from implementability

// Simulate g path (seeded)
const gPath = computed(() => {
  const u   = rng.uniform(SIM_T, 0, 1)
  const path: number[] = []
  let state = 1  // 1=Hi, 0=Lo
  for (let t = 0; t < SIM_T; t++) {
    path.push(state === 1 ? gHi.value : gLo.value)
    if (state === 1) state = u[t] < pHH.value ? 1 : 0
    else             state = u[t] < pLL.value  ? 0 : 1
  }
  return path
})

// Inverse CRRA: marginal utility of consumption u'(c) = c^{-σ}
// τ from implementability (simplified): τ_t = 1 - u'(c_t)/λ
// Under CRRA and balanced resource constraint c_t = 1 - g_t (normalised output=1)
// Ramsey: choose τ to minimise Σβ^t[c_t - h(l_t)] s.t. implementability
// Simplified closed form: τ*  = ḡ + (x_t - x_{t-1}) / E[u_c]
// x_t martingale: E_t[x_{t+1}] = x_t;  under commitment
// We simulate x_t as a martingale with small state-dependent noise

function muC(c: number, sig: number) { return Math.pow(c, -sig) }  // u'(c)

// Compute τ_Ramsey from implementability condition (1-τ)u'(c) = u'(c)(1-τ) = E[u_c·M]
// Simplified Ramsey τ: equalise expected MU-weighted burden across states
const tauRamsey = computed(() => {
  const g   = gPath.value
  const sig = sigmaP.value
  // Labour supply τ: solve 1-τ = MRS so τ = 1 - (1-g_t)^{-σ} / E[(1-g)^{-σ}]
  // Using the implementability normalization
  const mucs = g.map(gt => muC(1 - gt, sig))
  const Emu  = mucs.reduce((s, v) => s + v, 0) / SIM_T
  return g.map((gt, t) => {
    // Use Barro smoothing + MU-deviation correction (implementability approximation)
    const tau0 = gBar.value                           // smooth base
    const muAdj = (Emu - mucs[t]) / (Emu + 1e-9) * 0.12
    return Math.min(Math.max(tau0 + muAdj, 0.05), 0.6)
  })
})

// Debt paths under each regime (normalised: b_t = Σ_{s≤t} (g_s - τ_s))
function buildDebt(tau: number[], g: number[]) {
  const debt: number[] = [0]
  for (let t = 1; t < SIM_T; t++)
    debt.push(debt[t - 1] + g[t - 1] - tau[t - 1])
  return debt
}

const tauBB   = computed(() => gPath.value.slice())                  // balanced budget
const tauSmth = computed(() => gPath.value.map(() => gBar.value))    // tax smoothing

const debtBB   = computed(() => buildDebt(tauBB.value,   gPath.value))
const debtSmth = computed(() => buildDebt(tauSmth.value, gPath.value))
const debtRam  = computed(() => buildDebt(tauRamsey.value, gPath.value))

// ── x_t martingale simulation ─────────────────────────────────────────────────
// Under Ramsey commitment: x_t = β·Σ_{s≥t} β^{s-t} E_t[u_c(s)(τ(s)-1)]
// In practice x_t is a martingale: x_{t+1} = x_t + innovation
// We show x_t vs discounted-sum benchmark
const xPath = computed(() => {
  const g   = gPath.value
  const sig = sigmaP.value
  const b   = betaP.value
  // Compute implementability x_t = E_t[Σ β^s u'(c_{t+s}) τ_{t+s}] approximately
  // via backward recursion: x_T=0, x_t = u'(c_t)τ_t + β·E[x_{t+1}]
  const tau = tauRamsey.value
  const x   = new Array<number>(SIM_T).fill(0)
  x[SIM_T - 1] = muC(1 - g[SIM_T - 1], sig) * tau[SIM_T - 1]
  for (let t = SIM_T - 2; t >= 0; t--)
    x[t] = muC(1 - g[t], sig) * tau[t] + b * x[t + 1]
  return x
})

// ── SVG layout ─────────────────────────────────────────────────────────────────
const SVG_W = 580, SVG_H = 200
const mg = { top: 16, right: 24, bottom: 34, left: 54 }

const xScaleT = computed(() =>
  d3.scaleLinear([0, SIM_T - 1], [mg.left, SVG_W - mg.right]))

// Chart 1: Tax rates
const tauMax = computed(() =>
  Math.max(d3.max(tauBB.value)!, d3.max(tauRamsey.value)!, gBar.value) * 1.12)
const yScaleTau = computed(() =>
  d3.scaleLinear([0, tauMax.value], [SVG_H - mg.bottom, mg.top]))

function makeLine(arr: number[], ys: d3.ScaleLinear<number, number>) {
  return arr.map((v, i) =>
    `${i === 0 ? 'M' : 'L'}${xScaleT.value(i).toFixed(1)},${ys(v).toFixed(1)}`).join(' ')
}

const tauPaths = computed(() => ({
  bb:   makeLine(tauBB.value,    yScaleTau.value),
  smth: makeLine(tauSmth.value,  yScaleTau.value),
  ram:  makeLine(tauRamsey.value, yScaleTau.value),
  g:    makeLine(gPath.value,    yScaleTau.value),
}))

// Chart 2: Debt levels
const debtExt = computed(() => {
  const all = [...debtBB.value, ...debtSmth.value, ...debtRam.value]
  return { lo: Math.min(...all) * 1.1, hi: Math.max(...all) * 1.1 }
})
const yScaleDebt = computed(() =>
  d3.scaleLinear([debtExt.value.lo, debtExt.value.hi], [SVG_H - mg.bottom, mg.top]))

const debtPaths = computed(() => ({
  bb:   makeLine(debtBB.value,   yScaleDebt.value),
  smth: makeLine(debtSmth.value, yScaleDebt.value),
  ram:  makeLine(debtRam.value,  yScaleDebt.value),
}))

// Chart 3: x_t martingale
const xMax = computed(() => Math.max(...xPath.value) * 1.1)
const xMin = computed(() => Math.min(...xPath.value, 0) * 1.1)
const yScaleX = computed(() =>
  d3.scaleLinear([xMin.value, xMax.value], [SVG_H - mg.bottom, mg.top]))
const xPathSvg = computed(() => makeLine(xPath.value, yScaleX.value))

// Ticks
const xTicks = computed(() =>
  d3.ticks(0, SIM_T - 1, 8).map(v => ({ v: Math.round(v), x: xScaleT.value(v), y: SVG_H - mg.bottom })))
const yTicksTau = computed(() =>
  d3.ticks(0, tauMax.value, 4).map(v => ({ v: v.toFixed(2), x: mg.left, y: yScaleTau.value(v) })))
const yTicksDebt = computed(() =>
  d3.ticks(debtExt.value.lo, debtExt.value.hi, 4).map(v => ({
    v: v.toFixed(2), x: mg.left, y: yScaleDebt.value(v) })))
const yTicksX = computed(() =>
  d3.ticks(xMin.value, xMax.value, 4).map(v => ({ v: v.toFixed(2), x: mg.left, y: yScaleX.value(v) })))

// Axis helpers
const axisBottom = `M${mg.left},${SVG_H - mg.bottom} L${SVG_W - mg.right},${SVG_H - mg.bottom}`
const axisLeft   = `M${mg.left},${mg.top} L${mg.left},${SVG_H - mg.bottom}`
const zeroY = computed(() => yScaleDebt.value(0))

// Equations (raw LaTeX for EquationCard :latex prop)
const eqImpl = 'x_t = u_c(c_t)(\\tau_t - 1)\\cdot n_t + \\beta\\, E_t[x_{t+1}]'
const eqMart = 'E_t[x_{t+1}] = x_t \\quad \\text{(Ramsey martingale)}'
const eqSmth = '\\tau_t = \\bar{g} + \\tfrac{b_t - E[b]}{T}'
const eqBB   = '\\tau_t = g_t \\quad \\forall\\, t \\text{ (balanced budget)}'
// Additional Ch20 equations from catalog
const eqObjLS   = '\\sum_{t=0}^{\\infty}\\sum_{s^t}\\beta^t\\pi_t(s^t)\\,u(c_t(s^t),\\ell_t(s^t))'
const eqFeasLS  = 'c_t(s^t) + g_t(s_t) = n_t(s^t)'
const eqContBell = 'x = u_c[n-g(s)] - u_\\ell\\,n + \\beta\\sum_{s^\\prime\\in S}\\Pi(s^\\prime|s)\\,x^\\prime(s^\\prime)'
const eqRiccatiRam = 'P = R + \\beta A^\\prime PA - \\beta^2 A^\\prime PB(Q+\\beta B^\\prime PB)^{-1}B^\\prime PA'
const eqPolicyF = 'u_0 = -F\\,y_0, \\quad F = \\beta(Q+\\beta B^\\prime PB)^{-1}B^\\prime PA'
const eqVxMart  = 'V_x(x,s) = \\beta^{-1}\\mathbb{E}[V_x(x^\\prime,s^\\prime)\\cdot R^{-1}] \\quad \\text{(risk-adjusted martingale)}'
</script>

<template>
  <div class="ch20-wrap">

    <header class="ch-header">
      <div class="ch-num mono">Chapter 20</div>
      <h1 class="ch-title">Optimal Taxation (Recursive)</h1>
      <p class="ch-subtitle">Tax smoothing, Ramsey planner, Lucas-Stokey primal approach, AMSS incomplete markets</p>
    </header>

    <ChapterIntro
      overview="Chapter 20 returns to optimal fiscal policy with a focus on the dynamic consistency problem. The government wants to commit to low capital taxes but will always be tempted to renege ex post. The chapter derives how the promise-keeping constraints from past announcements shape current tax policy, introducing the 'Ramsey multiplier' as a state variable."
      :keyIdeas="[
        'The Ramsey program with commitment: the government maximizes welfare subject to the representative agent\'s Euler equations as constraints (the primal approach). Optimal taxes are described by a shadow price λ on the budget constraint that is constant across time.',
        'The Lucas-Stokey recursive structure: by including the value of government promises (the marginal utility of wealth μ_t) as a state variable, the Ramsey problem becomes recursive. Policy today depends on inherited promises, not just current fundamentals.',
        'Taxation of assets: with commitment, initial wealth can be taxed as a lump sum (no distortion) but future capital income should be taxed at zero in the long run. The initial capital levy pins down the long-run tax structure.',
        'Without commitment (Markov perfect): capital tax rates vary with the capital stock and never fully converge to zero. The government repeatedly faces the temptation to levy capital taxes, creating a hold-up problem that depresses investment.'
      ]"
    />

    <!-- ══ Section 1: Three Tax Regimes ════════════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Tax Smoothing vs Balanced Budget vs Ramsey</h2>
      <p class="section-desc">
        Government expenditure g<sub>t</sub> follows a 2-state Markov chain.
        Three fiscal rules are compared: <em>balanced budget</em> (τ<sub>t</sub> = g<sub>t</sub>),
        <em>Barro smoothing</em> (τ = ḡ, permanent deficits smoothed via debt),
        and the <em>Ramsey optimal</em> rule — which equates the MU-weighted tax burden across states.
      </p>

      <div class="controls-row">
        <SliderControl label="\beta \text{ (discount)}" :min="0.8" :max="0.99" :step="0.01" v-model="betaP" />
        <SliderControl label="\sigma \text{ (CRRA)}" :min="0.5" :max="4" :step="0.1" v-model="sigmaP" />
        <SliderControl label="g_H \text{ (high)}" :min="0.15" :max="0.5" :step="0.01" v-model="gHi" />
        <SliderControl label="g_L \text{ (low)}" :min="0.05" :max="0.25" :step="0.01" v-model="gLo" />
        <SliderControl label="P(H|H)" :min="0.5" :max="0.99" :step="0.01" v-model="pHH" />
        <SliderControl label="P(L|L)" :min="0.5" :max="0.99" :step="0.01" v-model="pLL" />
      </div>

      <!-- Stat cards -->
      <div class="stat-row">
        <div class="stat-card">
          <span class="stat-label">Stationary π(Hi)</span>
          <span class="stat-value" :style="{color: colors.magenta}">{{ statHi.toFixed(3) }}</span>
        </div>
        <div class="stat-card">
          <span class="stat-label">ḡ (average g)</span>
          <span class="stat-value" :style="{color: colors.yellow}">{{ gBar.toFixed(3) }}</span>
        </div>
        <div class="stat-card">
          <span class="stat-label">Smooth τ</span>
          <span class="stat-value" :style="{color: colors.cyan}">{{ gBar.toFixed(3) }}</span>
        </div>
        <div class="stat-card">
          <span class="stat-label">Debt (BB end)</span>
          <span class="stat-value" :style="{color: colors.accent}">{{ debtBB[SIM_T-1].toFixed(3) }}</span>
        </div>
      </div>

      <!-- Chart 1: Tax rates -->
      <div class="chart-label">Tax rate τ<sub>t</sub> under three regimes</div>
      <svg viewBox="0 0 580 200" style="width:100%;height:auto">
        <!-- Grid -->
        <line v-for="t in xTicks" :key="'gx1'+t.v"
          :x1="t.x" :y1="mg.top" :x2="t.x" :y2="SVG_H-mg.bottom"
          stroke="#222" stroke-width="0.5" />
        <line v-for="t in yTicksTau" :key="'gy1'+t.v"
          :x1="mg.left" :y1="t.y" :x2="SVG_W-mg.right" :y2="t.y"
          stroke="#222" stroke-width="0.5" />
        <!-- g_t fill -->
        <path :d="tauPaths.g" :stroke="colors.dim" stroke-width="1" fill="none" stroke-dasharray="3,3" opacity="0.6" />
        <!-- τ lines -->
        <path :d="tauPaths.bb"   :stroke="colors.magenta" stroke-width="1.6" fill="none" />
        <path :d="tauPaths.smth" :stroke="colors.cyan"    stroke-width="2"   fill="none" stroke-dasharray="6,3" />
        <path :d="tauPaths.ram"  :stroke="colors.accent"  stroke-width="1.8" fill="none" stroke-dasharray="3,2" />
        <!-- Axes -->
        <path :d="axisBottom" stroke="#555" stroke-width="1.5" fill="none" />
        <path :d="axisLeft"   stroke="#555" stroke-width="1.5" fill="none" />
        <g v-for="t in xTicks" :key="'tx1'+t.v">
          <text :x="t.x" :y="SVG_H-mg.bottom+13" text-anchor="middle" fill="#999" font-size="10">{{ t.v }}</text>
        </g>
        <g v-for="t in yTicksTau" :key="'ty1'+t.v">
          <text :x="mg.left-6" :y="t.y+4" text-anchor="end" fill="#999" font-size="10">{{ t.v }}</text>
        </g>
        <text :x="mg.left-40" :y="SVG_H/2+4" text-anchor="middle" fill="#aaa" font-size="11"
          :transform="`rotate(-90,${mg.left-40},${SVG_H/2})`">τ_t</text>
        <!-- Legend -->
        <line x1="400" y1="22" x2="418" y2="22" :stroke="colors.magenta" stroke-width="1.6" />
        <text x="422" y="26" fill="#ccc" font-size="10">Balanced Budget</text>
        <line x1="400" y1="36" x2="418" y2="36" :stroke="colors.cyan" stroke-width="2" stroke-dasharray="5,3" />
        <text x="422" y="40" fill="#ccc" font-size="10">Smoothing (τ=ḡ)</text>
        <line x1="400" y1="50" x2="418" y2="50" :stroke="colors.accent" stroke-width="1.8" stroke-dasharray="3,2" />
        <text x="422" y="54" fill="#ccc" font-size="10">Ramsey</text>
        <line x1="400" y1="64" x2="418" y2="64" :stroke="colors.dim" stroke-width="1" stroke-dasharray="3,3" />
        <text x="422" y="68" fill="#ccc" font-size="10">g_t</text>
      </svg>

      <!-- Chart 2: Debt levels -->
      <div class="chart-label">Cumulative debt b<sub>t</sub> = Σ<sub>s&lt;t</sub>(g<sub>s</sub> − τ<sub>s</sub>)</div>
      <svg viewBox="0 0 580 200" style="width:100%;height:auto">
        <line v-for="t in xTicks" :key="'gx2'+t.v"
          :x1="t.x" :y1="mg.top" :x2="t.x" :y2="SVG_H-mg.bottom"
          stroke="#222" stroke-width="0.5" />
        <line v-for="t in yTicksDebt" :key="'gy2'+t.v"
          :x1="mg.left" :y1="t.y" :x2="SVG_W-mg.right" :y2="t.y"
          stroke="#222" stroke-width="0.5" />
        <!-- Zero line -->
        <line :x1="mg.left" :y1="zeroY" :x2="SVG_W-mg.right" :y2="zeroY"
          stroke="#444" stroke-width="1.2" stroke-dasharray="4,3" />
        <path :d="debtPaths.bb"   :stroke="colors.magenta" stroke-width="1.6" fill="none" />
        <path :d="debtPaths.smth" :stroke="colors.cyan"    stroke-width="2"   fill="none" stroke-dasharray="6,3" />
        <path :d="debtPaths.ram"  :stroke="colors.accent"  stroke-width="1.8" fill="none" stroke-dasharray="3,2" />
        <path :d="axisBottom" stroke="#555" stroke-width="1.5" fill="none" />
        <path :d="axisLeft"   stroke="#555" stroke-width="1.5" fill="none" />
        <g v-for="t in xTicks" :key="'tx2'+t.v">
          <text :x="t.x" :y="SVG_H-mg.bottom+13" text-anchor="middle" fill="#999" font-size="10">{{ t.v }}</text>
        </g>
        <g v-for="t in yTicksDebt" :key="'ty2'+t.v">
          <text :x="mg.left-6" :y="t.y+4" text-anchor="end" fill="#999" font-size="10">{{ t.v }}</text>
        </g>
        <text :x="mg.left-40" :y="SVG_H/2+4" text-anchor="middle" fill="#aaa" font-size="11"
          :transform="`rotate(-90,${mg.left-40},${SVG_H/2})`">debt b_t</text>
        <text :x="SVG_W/2" :y="SVG_H-1" text-anchor="middle" fill="#aaa" font-size="11">Period t</text>
      </svg>

      <div class="eq-row">
        <EquationCard label="Balanced Budget" :latex="eqBB" />
        <EquationCard label="Tax Smoothing" :latex="eqSmth" />
      </div>

      <div class="eq-grid">
        <EquationCard
          label="Household objective (Lucas-Stokey)"
          :latex="eqObjLS"
          tag="20.2.1"
          description="Ramsey planner maximises household welfare over histories sᵗ"
          purpose="The Ramsey planner maximizes the representative household's welfare over all possible histories of aggregate shocks."
          intuition="The Ramsey planner internalizes that tax rates affect equilibrium prices and quantities. The 'primal approach' (Lucas-Stokey) solves for allocations directly, then backs out the tax rates — avoiding the need to optimize over tax rates explicitly."
          notation="β — discount factor; u(c,1-n) — period utility; s^t — shock history; π_t(s^t) — probability of history; c_t, n_t — consumption and labor at history s^t"
        />
        <EquationCard
          label="Feasibility (resource constraint)"
          :latex="eqFeasLS"
          tag="20.2.2"
          description="Private + government consumption equals labour n_t"
          color="cyan"
          purpose="The aggregate resource constraint: total output (labor n_t) must equal private consumption plus government spending."
          intuition="In this simplified model with only labor, resource feasibility requires c_t + g_t = n_t. Combined with the implementability constraint, this pins down the set of allocations a Ramsey planner can implement — the primal approach reduces the problem to choosing (c,n) sequences directly."
          notation="c_t — consumption; g_t — government spending; n_t — labor supply; g_t — exogenous government spending"
        />
        <EquationCard label="Riccati (continuation planner)" :latex="eqRiccatiRam" description="LQ Riccati equation from the continuation Ramsey problem" color="yellow" />
        <EquationCard label="Optimal feedback rule" :latex="eqPolicyF" description="State-contingent policy in LQ Ramsey representation" color="accent" />
      </div>
    </section>

    <!-- ══ Section 2: x_t Martingale and Implementability ═════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Implementability &amp; the Martingale State Variable</h2>
      <p class="section-desc">
        The key insight of L&amp;S Ch. 20 (following Aiyagari, Marcet, Sargent, Seppälä 2002):
        under Ramsey commitment, the <em>continuation planner's state</em>
        x<sub>t</sub> = E<sub>t</sub>[Σ<sub>s≥t</sub> β<sup>s−t</sup> u<sub>c</sub>(c<sub>s</sub>)τ<sub>s</sub>n<sub>s</sub>]
        follows a <strong>martingale</strong> — E<sub>t</sub>[x<sub>t+1</sub>] = x<sub>t</sub>.
        This means taxes inherit a unit root under incomplete markets (AMSS).
      </p>

      <!-- x_t path -->
      <div class="chart-label">x<sub>t</sub> — implementability state variable path</div>
      <svg viewBox="0 0 580 200" style="width:100%;height:auto">
        <line v-for="t in xTicks" :key="'gx3'+t.v"
          :x1="t.x" :y1="mg.top" :x2="t.x" :y2="SVG_H-mg.bottom"
          stroke="#222" stroke-width="0.5" />
        <line v-for="t in yTicksX" :key="'gy3'+t.v"
          :x1="mg.left" :y1="t.y" :x2="SVG_W-mg.right" :y2="t.y"
          stroke="#222" stroke-width="0.5" />
        <!-- x path -->
        <path :d="xPathSvg" :stroke="colors.green" stroke-width="2" fill="none" />
        <path :d="axisBottom" stroke="#555" stroke-width="1.5" fill="none" />
        <path :d="axisLeft"   stroke="#555" stroke-width="1.5" fill="none" />
        <g v-for="t in xTicks" :key="'tx3'+t.v">
          <text :x="t.x" :y="SVG_H-mg.bottom+13" text-anchor="middle" fill="#999" font-size="10">{{ t.v }}</text>
        </g>
        <g v-for="t in yTicksX" :key="'ty3'+t.v">
          <text :x="mg.left-6" :y="t.y+4" text-anchor="end" fill="#999" font-size="10">{{ t.v }}</text>
        </g>
        <text :x="mg.left-40" :y="SVG_H/2+4" text-anchor="middle" fill="#aaa" font-size="11"
          :transform="`rotate(-90,${mg.left-40},${SVG_H/2})`">x_t</text>
        <text :x="SVG_W/2" :y="SVG_H-1" text-anchor="middle" fill="#aaa" font-size="11">Period t</text>
      </svg>

      <div class="eq-row">
        <EquationCard
          label="Implementability"
          :latex="eqImpl"
          purpose="The constraint that any tax-implementing allocation must satisfy: derived from the household's lifetime budget evaluated at equilibrium."
          intuition="This equation encodes all the equilibrium conditions a Ramsey allocation must satisfy. It is one equation in {c_t, n_t}, replacing the infinitely many conditions on prices and tax rates. The Lagrange multiplier Φ on this constraint is constant across time — tax smoothing."
          notation="u_c — marginal utility of consumption; u_l — marginal utility of leisure; c_t — consumption; n_t — labor; β — discount factor; Φ — Lagrange multiplier"
        />
        <EquationCard
          label="Martingale (Ramsey)"
          :latex="eqMart"
          purpose="States that the Lagrange multiplier on government debt follows a martingale under the optimal Ramsey plan."
          intuition="The martingale property of the debt multiplier implies that government debt follows a random walk — news about spending shocks is immediately and permanently incorporated into the debt level. This is the Barro (1979) tax-smoothing result."
          notation="μ_t — multiplier on government budget constraint; E_t — conditional expectation; μ_{t+1} — next-period multiplier"
        />
      </div>

      <div class="eq-grid">
        <EquationCard label="Continuation Ramsey Bellman" :latex="eqContBell" tag="20.2.10" description="Bellman for continuation planner: x is MU-weighted government debt as state variable" color="green" />
        <EquationCard label="Risk-adjusted martingale (AMSS)" :latex="eqVxMart" description="V_x is a non-positive martingale under incomplete markets — taxes inherit unit root" color="magenta" />
      </div>

      <div class="insight-box">
        <strong>Unit root taxes:</strong> Because x<sub>t</sub> is a martingale, optimal taxes also
        have a unit root under incomplete markets (AMSS, 2002). Fiscal shocks are <em>permanent</em> —
        the Ramsey planner uses state-contingent debt to absorb transitory shocks, but the average
        tax rate drifts. This contrasts with complete markets (Ch. 8) where Arrow-Debreu securities
        fully smooth taxes across all states and dates.
      </div>

      <!-- Cross-link -->
      <div class="crosslink-card">
        <div class="crosslink-icon">→</div>
        <div>
          <strong>Ch. 19 Stackelberg:</strong> The <em>augmented-state LQ</em> representation
          appends the forward-looking costate μ<sub>t</sub> (Lagrange multiplier on implementability)
          to the state vector. This converts the Ramsey problem into a standard dynamic programme — the
          core trick of recursive optimal taxation.
        </div>
        <div class="crosslink-sep"></div>
        <div>
          <strong>Ch. 25 Chang:</strong> In the Roman monetary model, x<sub>t</sub> maps to the
          emperor's reputation w<sub>t</sub>. Debasement episodes (fiscal shocks) create permanent
          shifts in the sustainable-policy set Ω — the monetary analogue of AMSS tax-rate drift.
        </div>
      </div>
    </section>

  <EquationDrawer :chapter="20" />

  </div>
</template>

<style scoped>
.ch20-wrap { padding: 1rem 1.5rem; }
.ch-header { border-bottom: 1px solid var(--border); padding-bottom: 20px; }
.ch-num { font-size: 11px; color: var(--accent); font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; margin-bottom: 4px; }
.ch-title { font-size: 26px; font-weight: 700; color: var(--text); margin-bottom: 6px; }
.ch-subtitle { font-size: 14px; color: var(--muted); }

.viz-section {
  background: #111;
  border: 1px solid #2a2a2a;
  border-radius: 10px;
  padding: 1.5rem;
  margin-bottom: 2rem;
}
.section-title {
  font-size: 1.15rem;
  font-weight: 600;
  color: #e8e8e8;
  margin: 0 0 0.4rem;
}
.section-desc {
  font-size: 0.88rem;
  color: #999;
  margin: 0 0 1rem;
  line-height: 1.55;
}

.controls-row {
  display: flex;
  gap: 1rem;
  flex-wrap: wrap;
  margin-bottom: 0.9rem;
}

.stat-row {
  display: flex;
  gap: 0.75rem;
  flex-wrap: wrap;
  margin-bottom: 1rem;
}
.stat-card {
  background: #181818;
  border: 1px solid #2a2a2a;
  border-radius: 6px;
  padding: 0.45rem 0.75rem;
  display: flex;
  flex-direction: column;
  gap: 0.1rem;
  min-width: 110px;
}
.stat-label { font-size: 0.74rem; color: #777; }
.stat-value { font-size: 1.05rem; font-weight: 700; font-variant-numeric: tabular-nums; }

.chart-label {
  font-size: 0.82rem;
  color: #888;
  text-align: center;
  margin-bottom: 4px;
}

.eq-row {
  display: flex;
  flex-wrap: wrap;
  gap: 0.6rem;
  margin: 0.8rem 0;
}

.eq-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
  gap: 0.6rem;
  margin: 0.8rem 0;
}

.insight-box {
  background: #0f1a14;
  border-left: 3px solid v-bind('colors.green');
  padding: 0.75rem 1rem;
  font-size: 0.87rem;
  color: #bbb;
  border-radius: 0 6px 6px 0;
  line-height: 1.55;
  margin-bottom: 1rem;
}

.crosslink-card {
  display: flex;
  gap: 1rem;
  background: #161620;
  border: 1px solid #2a2a40;
  border-radius: 8px;
  padding: 0.9rem 1rem;
  font-size: 0.85rem;
  color: #bbb;
  line-height: 1.5;
  align-items: flex-start;
}
.crosslink-icon { font-size: 1.4rem; color: v-bind('colors.accent'); flex-shrink: 0; }
.crosslink-sep { width: 1px; background: #333; align-self: stretch; flex-shrink: 0; }
</style>