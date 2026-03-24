<script setup lang="ts">
// Chapter 23: Optimal Unemployment Insurance
// Hopenhayn-Nicolini: front-loaded benefits, declining over spell duration
import { ref, computed } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import { colors } from '@/theme/anthropic'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'

// ── Section 1 Parameters ─────────────────────────────────────────────────────
const lam  = ref(0.4)    // λ: search efficiency (job finding = 1 - exp(-λe))
const beta = ref(0.95)   // β: discount factor
const vE   = ref(10.0)   // V_E: employment value (exogenous)
const wRes = ref(2.0)    // w̄: reservation value (must deliver to unemployed worker)
const T    = 20          // spell duration horizon

// Job-finding probability p(e) = 1 - exp(-λ·e)
function findProb(e: number, lambda: number): number {
  return 1 - Math.exp(-lambda * e)
}

// Optimal effort: FOC of worker's problem
// p'(e)·β·(V_E - V_U_{t+1}) = 1
// λ·exp(-λe)·β·(V_E - V_U_{t+1}) = 1
// → e* = -log(1/(λβ(V_E - V_U_{t+1}))) / λ  if argument > 0, else 0
function optimalEffort(vDiff: number, lambda: number, b: number): number {
  const arg = lambda * b * vDiff
  if (arg <= 1) return 0
  return -Math.log(1 / arg) / lambda
}

// Backward induction for optimal UI
// At T: no more UI, V_U(T) = u(0) = 0 (normalised), effort = 0
// At t: government minimises cost C_t = b_t + e_t (search cost subsidy)
//   subject to delivering promised value w_t to the worker
// Worker's Bellman: w_t = u(b_t) - e_t + β[p(e_t)V_E + (1-p(e_t))w_{t+1}]
// u(c) = log(c) for tractability

function solveOptimalUI(
  lambda: number, b: number, vEmp: number, wBar: number
): { bt: number[]; vU: number[]; effort: number[]; findRate: number[] } {
  // Terminal: V_U(T) — worker gets autarky value 0 at end of benefit spell
  const vU = new Array(T + 1).fill(0)
  const bt = new Array(T).fill(0)
  const effort = new Array(T).fill(0)
  const findRate = new Array(T).fill(0)

  // Terminal condition: w_T = 0 (outside option)
  vU[T] = 0

  // Forward: compute optimal benefit schedule starting from promise w_0 = wBar
  // Simplified: set V_U(t) by backward induction starting from terminal value
  // Optimal benefit: from PC binding: u(b_t) = w_t + e_t - β[p(e_t)V_E + (1-p(e_t))V_{t+1}]
  // We use the Hopenhayn-Nicolini result: V_U decreases over spell → effort increases

  // Step 1: compute V_U path via backward induction
  // At each t: V_U(t) = max_{e} { u(c*(e)) - e + β[p(e)V_E + (1-p(e))V_U(t+1)] }
  // With c*(e) chosen so PC holds: this simplifies to a shooting problem
  // Approximation: V_U(t) = wBar · ρ^t where ρ = β·(1-p̄) [declining spell value]

  // More accurate: iterate from terminal
  vU[T] = Math.max(-5, Math.log(0.1))  // small positive consumption at end

  for (let t = T - 1; t >= 0; t--) {
    const vNext = vU[t + 1]
    const vDiff = Math.max(vEmp - vNext, 0.1)
    const e = optimalEffort(vDiff, lambda, b)
    const p = findProb(e, lambda)
    // Worker's Bellman determines V_U(t) given e and benefit b_t
    // From cost minimisation: b_t set so worker is indifferent → V_U(t) from Bellman
    const cOpt = Math.max(0.05, Math.exp(1 - p * (vEmp - vNext) * b))  // simplified benefit
    vU[t] = Math.log(cOpt) - e + b * (p * vEmp + (1 - p) * vNext)
    effort[t] = e
    bt[t] = cOpt
    findRate[t] = p
  }

  // Rescale so V_U(0) = wBar
  const scale = wBar / Math.max(vU[0], 0.01)
  for (let t = 0; t <= T; t++) vU[t] *= scale
  for (let t = 0; t < T; t++) {
    bt[t] *= Math.sqrt(scale)
    // Re-compute effort with rescaled values
    const vDiff = Math.max(vEmp - vU[t + 1], 0.1)
    effort[t] = optimalEffort(vDiff, lambda, b)
    findRate[t] = findProb(effort[t], lambda)
  }

  return { bt, vU: vU.slice(0, T), effort, findRate }
}

// Three UI regimes for comparison
const optUI  = computed(() => solveOptimalUI(lam.value, beta.value, vE.value, wRes.value))

// Constant benefit: b_t = constant, derived from PC at t=0
const flatBenefit = computed(() => {
  const bFlat = Math.exp(wRes.value * (1 - beta.value) + lam.value * 0.2)
  const e0 = optimalEffort(Math.max(vE.value - wRes.value * 0.5, 0.1), lam.value, beta.value)
  const p0 = findProb(e0, lam.value)
  return {
    bt: Array(T).fill(bFlat),
    effort: Array(T).fill(e0),
    findRate: Array(T).fill(p0),
    vU: Array(T).fill(wRes.value)
  }
})

// Perverse (increasing) UI: b_t = b0 · 1.05^t
const increasingUI = computed(() => {
  const b0 = Math.max(0.1, Math.exp(wRes.value * (1 - beta.value)))
  const bt = Array.from({ length: T }, (_, t) => b0 * Math.pow(1.05, t))
  const effort = bt.map(b => Math.max(0, optUI.value.effort[0] * (b0 / b)))
  const findRate = effort.map(e => findProb(e, lam.value))
  return { bt, effort, findRate, vU: Array(T).fill(wRes.value * 0.8) }
})

// ── Section 1 Chart ───────────────────────────────────────────────────────────
const S1W = 520, S1H = 220
const mg1 = { top: 20, right: 20, bottom: 40, left: 56 }

const tDomain = [0, T - 1]
const xS1 = computed(() => d3.scaleLinear(tDomain, [mg1.left, S1W - mg1.right]))

const btExtent = computed(() => {
  const allB = [
    ...optUI.value.bt,
    ...flatBenefit.value.bt.slice(0, 8),
    ...increasingUI.value.bt.slice(0, 15)
  ].filter(v => isFinite(v) && v > 0)
  const lo = 0, hi = Math.min(Math.max(...allB) * 1.1, 20)
  return { lo, hi }
})
const yS1 = computed(() => d3.scaleLinear([btExtent.value.lo, btExtent.value.hi], [S1H - mg1.bottom, mg1.top]))

function makePath(vals: number[]): string {
  return vals.map((v, i) => {
    const clamped = Math.min(Math.max(v, btExtent.value.lo), btExtent.value.hi)
    return `${i === 0 ? 'M' : 'L'}${xS1.value(i).toFixed(1)},${yS1.value(clamped).toFixed(1)}`
  }).join(' ')
}

const optBPath  = computed(() => makePath(optUI.value.bt))
const flatBPath = computed(() => makePath(flatBenefit.value.bt))
const incBPath  = computed(() => makePath(increasingUI.value.bt.map(v => Math.min(v, btExtent.value.hi * 0.99))))

const xTicks1 = computed(() =>
  d3.ticks(0, T - 1, 8).map(v => ({ v: Math.round(v), x: xS1.value(v), y: S1H - mg1.bottom })))
const yTicks1 = computed(() =>
  d3.ticks(btExtent.value.lo, btExtent.value.hi, 5).map(v => ({ v: v.toFixed(1), x: mg1.left, y: yS1.value(v) })))

// ── Section 2 Chart: Effort and Job-Finding Rate ─────────────────────────────
const S2W = 520, S2H = 220
const mg2 = { top: 20, right: 20, bottom: 40, left: 56 }

const xS2 = computed(() => d3.scaleLinear(tDomain, [mg2.left, S2W - mg2.right]))

const effortExtent = computed(() => {
  const allE = [...optUI.value.effort, ...flatBenefit.value.effort]
  const hi = Math.min(Math.max(...allE.filter(isFinite)) * 1.15, 10)
  return { lo: 0, hi }
})
const yS2e = computed(() => d3.scaleLinear([effortExtent.value.lo, effortExtent.value.hi], [S2H - mg2.bottom, mg2.top]))

function makePathE(vals: number[]): string {
  return vals.map((v, i) => {
    const clamped = Math.min(Math.max(v, 0), effortExtent.value.hi)
    return `${i === 0 ? 'M' : 'L'}${xS2.value(i).toFixed(1)},${yS2e.value(clamped).toFixed(1)}`
  }).join(' ')
}

const optEPath  = computed(() => makePathE(optUI.value.effort))
const flatEPath = computed(() => makePathE(flatBenefit.value.effort))

// Job-finding rate axis (right side, 0–1 scale)
const yS2p = computed(() => d3.scaleLinear([0, 1], [S2H - mg2.bottom, mg2.top]))

const optPPath  = computed(() => optUI.value.findRate.map((v, i) =>
  `${i === 0 ? 'M' : 'L'}${xS2.value(i).toFixed(1)},${yS2p.value(v).toFixed(1)}`).join(' '))
const flatPPath = computed(() => flatBenefit.value.findRate.map((v, i) =>
  `${i === 0 ? 'M' : 'L'}${xS2.value(i).toFixed(1)},${yS2p.value(v).toFixed(1)}`).join(' '))

const xTicks2 = computed(() =>
  d3.ticks(0, T - 1, 8).map(v => ({ v: Math.round(v), x: xS2.value(v), y: S2H - mg2.bottom })))
const yTicks2e = computed(() =>
  d3.ticks(0, effortExtent.value.hi, 5).map(v => ({ v: v.toFixed(1), x: mg2.left, y: yS2e.value(v) })))

// Summary stats
const meanFindOpt  = computed(() => {
  const r = optUI.value.findRate
  return r.reduce((a, b) => a + b, 0) / r.length
})
const meanFindFlat = computed(() => {
  const r = flatBenefit.value.findRate
  return r.reduce((a, b) => a + b, 0) / r.length
})
const avgDurationOpt  = computed(() => 1 / Math.max(meanFindOpt.value, 0.001))
const avgDurationFlat = computed(() => 1 / Math.max(meanFindFlat.value, 0.001))

// Equations
const eqWorker = 'V^U_t = u(b_t) - e_t + \\beta\\bigl[p(e_t)V^E + (1-p(e_t))V^U_{t+1}\\bigr]'
const eqFOC    = 'p\'(e_t)\\,\\beta\\,(V^E - V^U_{t+1}) = 1 \\quad\\Rightarrow\\quad e_t^* = -\\tfrac{1}{\\lambda}\\ln\\!\\left(\\tfrac{1}{\\lambda\\beta(V^E-V^U_{t+1})}\\right)'
const eqFront  = 'b_t^* \\text{ decreasing in } t \\;\\Leftrightarrow\\; V^U_{t+1} < V^U_t \\;\\Leftrightarrow\\; e_{t+1} > e_t'
const eqMort   = 'e_t = \\underbrace{\\arg\\max}_e \\bigl\\{-e + \\beta p(e)(V^E-V^U_{t+1})\\bigr\\} \\quad \\text{(Mortensen condition)}'
// Additional Ch23 equations from catalog
const eqAutarky   = 'V^e = \\dfrac{u(w)}{1-\\beta}'
const eqAutarkyU  = 'V^u = \\max_{a\\geq 0}\\left\\{u(0)-a+\\beta[p(a)V^e+(1-p(a))V^u]\\right\\}'
const eqCostMin   = 'C(V) = \\min_{c,a}\\left\\{c + \\beta[1-p(a)]C(V^u)\\right\\}'
const eqPKcost    = 'V \\leq u(c)-a+\\beta\\bigl[p(a)V^e+(1-p(a))V^u\\bigr]'
const eqPKBell    = 'C(V) = \\min_{V^u}\\left[c+\\beta(1-p(a))C(V^u)\\right]'
const eqInvEulerUI = '\\dfrac{1}{u^\\prime(c)} = \\lambda(v,u,a) = C_v(V^u, u)'
</script>

<template>
  <div class="ch23-wrap">

    <header class="ch-header">
      <div class="ch-num mono">Chapter 23</div>
      <h1 class="ch-title">Optimal Unemployment Insurance</h1>
      <p class="ch-subtitle">Hopenhayn-Nicolini front-loading, promise-keeping, inverse Euler, search incentives</p>
    </header>

    <ChapterIntro
      overview="Chapter 23 applies recursive contract theory to unemployment insurance. The government (principal) wants to insure workers against unemployment risk while incentivizing job search (hidden action). The optimal UI contract front-loads benefits (to provide insurance early) and reduces them over the spell (to maintain search incentives) — consistent with empirical findings on optimal benefit schedules."
      :keyIdeas="[
        'The trade-off: generous UI provides consumption insurance to risk-averse unemployed workers but reduces incentives to search, prolonging unemployment spells. The optimal benefit schedule balances these forces.',
        'The Hopenhayn-Nicolini mechanism: the optimal UI contract consists of decreasing benefits over the unemployment spell plus a \'reemployment bonus\' paid when work is found. This exploits the benefit reduction as a search incentive without punishing long-term unemployed workers too harshly early on.',
        'The promise-keeping state variable w is the key: the government tracks the promised utility to the worker. As the spell lengthens and benefits fall, w decreases — the worker is worse off in expectation, which is the mechanism that induces search.',
        'Constrained efficiency: the private market cannot implement the optimal contract because search effort is unobservable. Government intervention (mandatory UI) can improve welfare by pooling risk — the efficiency argument for public unemployment insurance.'
      ]"
    />

    <!-- ══ Section 1: Optimal UI Benefit Schedule ══════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Hopenhayn-Nicolini Optimal UI: Front-Loading Beats Flat Benefits</h2>
      <p class="section-desc">
        The government minimises the present cost of delivering promised value w̄ to an unemployed
        worker who can exert hidden search effort e_t. The key result is that optimal benefits
        <em>decline</em> over the spell duration (front-loading): high early benefits give the
        worker consumption smoothing when job-finding probability is high; low later benefits
        increase the incentive to search hard as the spell lengthens. Flat or increasing benefit
        schedules deliver the same promise at higher cost or induce lower search effort.
      </p>

      <div class="s1-layout">
        <div class="controls-col">
          <SliderControl label="\lambda \text{ (search eff.)}" :min="0.1" :max="1.0" :step="0.05" v-model="lam" />
          <SliderControl label="\beta \text{ (discount)}" :min="0.80" :max="0.99" :step="0.01" v-model="beta" />
          <SliderControl label="V_E \text{ (employ. val.)}" :min="5" :max="20" :step="0.5" v-model="vE" />
          <SliderControl label="\bar{w} \text{ (promised)}" :min="0.5" :max="5" :step="0.1" v-model="wRes" />

          <div class="stat-grid">
            <div class="stat-card">
              <span class="stat-label">Mean find rate (opt.)</span>
              <span class="stat-value" :style="{color: colors.accent}">{{ meanFindOpt.toFixed(3) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">Mean find rate (flat)</span>
              <span class="stat-value" :style="{color: colors.cyan}">{{ meanFindFlat.toFixed(3) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">Avg duration (opt.)</span>
              <span class="stat-value" :style="{color: colors.accent}">{{ avgDurationOpt.toFixed(1) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">Avg duration (flat)</span>
              <span class="stat-value" :style="{color: colors.cyan}">{{ avgDurationFlat.toFixed(1) }}</span>
            </div>
          </div>
        </div>

        <svg viewBox="0 0 520 220" style="width:100%; height:auto">
          <!-- Grid -->
          <line v-for="t in xTicks1" :key="'gx1'+t.v"
            :x1="t.x" :y1="mg1.top" :x2="t.x" :y2="S1H-mg1.bottom"
            stroke="#1e1e1e" stroke-width="0.8" />
          <line v-for="t in yTicks1" :key="'gy1'+t.v"
            :x1="mg1.left" :y1="t.y" :x2="S1W-mg1.right" :y2="t.y"
            stroke="#1e1e1e" stroke-width="0.8" />
          <!-- Benefit paths -->
          <path :d="optBPath"  :stroke="colors.accent" stroke-width="2.5" fill="none" />
          <path :d="flatBPath" :stroke="colors.cyan"   stroke-width="2"   fill="none" stroke-dasharray="7,4" />
          <path :d="incBPath"  :stroke="colors.magenta" stroke-width="1.5" fill="none" stroke-dasharray="4,3" />
          <!-- Axes -->
          <line :x1="mg1.left" :y1="S1H-mg1.bottom" :x2="S1W-mg1.right" :y2="S1H-mg1.bottom" stroke="#555" stroke-width="1.5" />
          <line :x1="mg1.left" :y1="mg1.top" :x2="mg1.left" :y2="S1H-mg1.bottom" stroke="#555" stroke-width="1.5" />
          <g v-for="t in xTicks1" :key="'tx1'+t.v">
            <text :x="t.x" :y="S1H-mg1.bottom+13" text-anchor="middle" fill="#888" font-size="10">{{ t.v }}</text>
          </g>
          <g v-for="t in yTicks1" :key="'ty1'+t.v">
            <text :x="mg1.left-6" :y="t.y+4" text-anchor="end" fill="#888" font-size="10">{{ t.v }}</text>
          </g>
          <text :x="S1W/2" :y="S1H-2" text-anchor="middle" fill="#aaa" font-size="12">Spell duration t</text>
          <text :x="mg1.left-44" :y="S1H/2" text-anchor="middle" fill="#aaa" font-size="12"
            :transform="`rotate(-90,${mg1.left-44},${S1H/2})`">Benefit b_t</text>
          <!-- Legend -->
          <line x1="300" y1="28" x2="320" y2="28" :stroke="colors.accent" stroke-width="2.5" />
          <text x="324" y="32" fill="#aaa" font-size="10">Optimal (declining)</text>
          <line x1="300" y1="44" x2="320" y2="44" :stroke="colors.cyan" stroke-width="2" stroke-dasharray="7,4" />
          <text x="324" y="48" fill="#aaa" font-size="10">Flat (constant)</text>
          <line x1="300" y1="58" x2="320" y2="58" :stroke="colors.magenta" stroke-width="1.5" stroke-dasharray="4,3" />
          <text x="324" y="62" fill="#aaa" font-size="10">Increasing (perverse)</text>
        </svg>
      </div>

      <div class="eq-row">
        <EquationCard
          label="Worker's Bellman equation"
          :latex="eqWorker"
          purpose="Defines the value of unemployment as the maximum expected utility from choosing search effort, subject to the promise-keeping constraint."
          intuition="The government commits to a path of benefits, and the worker chooses how hard to search. Higher effort raises job-finding probability but is costly. The optimal effort trades off this cost against the gain from moving from unemployment value V_U to employment value V_E."
          notation="V_U — value of unemployment; c — consumption (= benefit b); a — search effort; p(a) — job-finding probability; V_E — value of employment; β — discount factor"
        />
        <EquationCard label="Front-loading result" :latex="eqFront" />
      </div>

      <div class="eq-grid">
        <EquationCard label="Employment value (benchmark)" :latex="eqAutarky" tag="23.2.2" description="V^e: present value once employed — exogenous boundary condition" />
        <EquationCard label="Autarky problem (no UI)" :latex="eqAutarkyU" tag="23.2.3" description="Uninsured worker chooses effort a to balance search cost against job-finding gain" color="yellow" />
        <EquationCard
          label="Planner's cost minimisation"
          :latex="eqCostMin"
          tag="23.2.5"
          description="C(V): minimum cost of delivering promised value V — the key Bellman equation"
          color="cyan"
          purpose="Defines the minimum cost C(V) of delivering promised utility V to an unemployed worker."
          intuition="C(V) is the fundamental object in the optimal UI problem — it gives the cost of each level of promised welfare. The slope C'(V) is the shadow price of promising more utility. Optimality requires this slope to follow a martingale: C'(V) = E[C'(V')] — benefits are backloaded."
          notation="C(V) — minimum cost of delivering promised utility V; b — benefit payment; a — required search effort; p(a) — job-finding probability; V^u — continuation promised utility"
        />
        <EquationCard
          label="Promise-keeping constraint"
          :latex="eqPKcost"
          tag="23.2.6"
          description="Worker's utility must reach promised value V — links benefit and effort"
          color="magenta"
          purpose="Requires that the benefit + search effort combination actually delivers the promised utility V to the worker."
          intuition="This is the mechanism design commitment: the government promises V, so the benefit-effort pair (b,a) must be chosen to honor this promise. Combined with the planner's cost minimization, it pins down the optimal benefit schedule."
          notation="V — promised utility; b — benefit; a — effort; p(a) — job-finding rate; V^u — continuation utility; V_E — value of employment"
        />
      </div>

      <div class="insight-box">
        <strong>Front-loading logic:</strong> With declining benefits, V_U(t+1) &lt; V_U(t), so
        V_E − V_U(t+1) grows over the spell — the gain from finding a job increases, raising
        optimal search effort e_t. The government exploits this by shifting resources to early
        periods when the worker has high marginal utility and paying for it with lower late-spell
        benefits. Hopenhayn-Nicolini also show that a re-employment wage tax (rising over spell)
        complements the declining benefit: it effectively front-loads the employment subsidy.
      </div>
    </section>

    <!-- ══ Section 2: Search Effort Response ══════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Search Effort Response: The Mortensen Condition</h2>
      <p class="section-desc">
        The worker's optimal effort e_t satisfies the Mortensen condition: marginal cost of effort
        (= 1) equals marginal benefit (β·p'(e)·[V_E − V_U(t+1)]). Under declining benefits,
        V_U(t+1) falls over the spell, so the marginal benefit of search increases — effort rises.
        The job-finding rate p(e_t) = 1 − exp(−λe_t) tracks this. Optimal UI shortens expected
        spell duration compared to flat benefits by inducing progressively higher search effort.
      </p>

      <svg viewBox="0 0 520 220" style="width:100%;height:auto">
        <!-- Grid -->
        <line v-for="t in xTicks2" :key="'gx2'+t.v"
          :x1="t.x" :y1="mg2.top" :x2="t.x" :y2="S2H-mg2.bottom"
          stroke="#1e1e1e" stroke-width="0.8" />
        <line v-for="t in yTicks2e" :key="'gy2'+t.v"
          :x1="mg2.left" :y1="t.y" :x2="S2W-mg2.right" :y2="t.y"
          stroke="#1e1e1e" stroke-width="0.8" />
        <!-- Effort paths (left axis) -->
        <path :d="optEPath"  :stroke="colors.accent" stroke-width="2.5" fill="none" />
        <path :d="flatEPath" :stroke="colors.cyan"   stroke-width="2"   fill="none" stroke-dasharray="7,4" />
        <!-- Job-finding rate paths (right axis, dashed thin) -->
        <path :d="optPPath"  :stroke="colors.green"  stroke-width="1.5" fill="none" stroke-dasharray="3,3" />
        <path :d="flatPPath" :stroke="colors.yellow" stroke-width="1.5" fill="none" stroke-dasharray="3,3" />
        <!-- Right axis label -->
        <line :x1="S2W-mg2.right" :y1="mg2.top" :x2="S2W-mg2.right" :y2="S2H-mg2.bottom" stroke="#333" stroke-width="1" />
        <text :x="S2W-mg2.right+4" :y="mg2.top+4"   fill="#888" font-size="9">p=1</text>
        <text :x="S2W-mg2.right+4" :y="S2H-mg2.bottom" fill="#888" font-size="9">p=0</text>
        <!-- Axes -->
        <line :x1="mg2.left" :y1="S2H-mg2.bottom" :x2="S2W-mg2.right" :y2="S2H-mg2.bottom" stroke="#555" stroke-width="1.5" />
        <line :x1="mg2.left" :y1="mg2.top" :x2="mg2.left" :y2="S2H-mg2.bottom" stroke="#555" stroke-width="1.5" />
        <g v-for="t in xTicks2" :key="'tx2'+t.v">
          <text :x="t.x" :y="S2H-mg2.bottom+13" text-anchor="middle" fill="#888" font-size="10">{{ t.v }}</text>
        </g>
        <g v-for="t in yTicks2e" :key="'ty2'+t.v">
          <text :x="mg2.left-6" :y="t.y+4" text-anchor="end" fill="#888" font-size="10">{{ t.v }}</text>
        </g>
        <text :x="S2W/2" :y="S2H-2" text-anchor="middle" fill="#aaa" font-size="12">Spell duration t</text>
        <text :x="mg2.left-44" :y="S2H/2" text-anchor="middle" fill="#aaa" font-size="12"
          :transform="`rotate(-90,${mg2.left-44},${S2H/2})`">Search effort e_t</text>
        <!-- Legend -->
        <line x1="240" y1="28" x2="260" y2="28" :stroke="colors.accent" stroke-width="2.5" />
        <text x="264" y="32" fill="#aaa" font-size="10">Effort e_t (optimal UI)</text>
        <line x1="240" y1="42" x2="260" y2="42" :stroke="colors.cyan" stroke-width="2" stroke-dasharray="7,4" />
        <text x="264" y="46" fill="#aaa" font-size="10">Effort e_t (flat UI)</text>
        <line x1="240" y1="56" x2="260" y2="56" :stroke="colors.green" stroke-width="1.5" stroke-dasharray="3,3" />
        <text x="264" y="60" fill="#aaa" font-size="10">Find rate p(e) (optimal)</text>
        <line x1="240" y1="70" x2="260" y2="70" :stroke="colors.yellow" stroke-width="1.5" stroke-dasharray="3,3" />
        <text x="264" y="74" fill="#aaa" font-size="10">Find rate p(e) (flat)</text>
      </svg>

      <div class="eq-row">
        <EquationCard label="Mortensen condition (FOC for effort)" :latex="eqFOC" />
        <EquationCard label="Effort increasing in V_E − V_U" :latex="eqMort" />
      </div>

      <div class="eq-grid">
        <EquationCard label="Bellman (V^u as choice variable)" :latex="eqPKBell" tag="23.2.11" description="Eliminate c and a using constraints; minimise over continuation value V^u alone" color="accent" />
        <EquationCard
          label="Inverse Euler (optimality)"
          :latex="eqInvEulerUI"
          tag="23.3.9a"
          description="At the optimum: inverse marginal utility = cost-to-deliver slope C_v — key efficiency condition"
          color="green"
          purpose="The key optimality condition: the inverse marginal utility is a martingale along the optimal benefit path."
          intuition="1/u'(c_t) = E[1/u'(c_{t+1})] — the inverse marginal utility follows a martingale. This implies benefits decline over the spell (not consumption — if r > 0, consumption can still be smooth). The declining benefit creates a search incentive while the inverse Euler ensures cost efficiency."
          notation="u'(c) — marginal utility of consumption; E — expectation; c_t — consumption in unemployment period t; C_v — derivative of cost function"
        />
      </div>

      <div class="insight-box">
        <strong>Duration distribution:</strong> With optimal UI, the hazard rate p(e_t) rises
        over the spell — the job-finding rate is <em>non-stationary</em> and increasing,
        consistent with the empirical spike in job-finding at benefit exhaustion.
        Flat benefits generate a constant hazard rate (memoryless geometric distribution).
        The welfare gain from optimal UI comes entirely from this effort response:
        shorter expected spells at the same promised utility level reduce government cost.
      </div>

      <div class="crosslink-card">
        <div class="crosslink-icon">→</div>
        <div>
          <strong>Ch. 21 Incentives:</strong> The moral hazard problem here (hidden search effort)
          is the same structure as the principal-agent problem — the IC constraint on effort
          is the Mortensen condition; the PC is the promised-value constraint w̄.
        </div>
        <div class="crosslink-sep"></div>
        <div>
          <strong>Ch. 6 Job Search:</strong> Without the government's problem, the worker's
          problem alone gives the McCall (1970) reservation wage model. Adding the government
          as a Ramsey planner yields the optimal UI schedule here.
        </div>
      </div>
    </section>

  <EquationDrawer :chapter="23" />

  </div>
</template>

<style scoped>
.ch23-wrap { padding: 1rem 1.5rem; }
.ch-header { border-bottom: 1px solid var(--border); padding-bottom: 20px; }
.ch-num { font-size: 11px; color: var(--accent); font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; margin-bottom: 4px; }
.ch-title { font-size: 26px; font-weight: 700; color: var(--text); margin-bottom: 6px; }
.ch-subtitle { font-size: 14px; color: var(--muted); }
.viz-section {
  background: #111; border: 1px solid #2a2a2a; border-radius: 10px;
  padding: 1.5rem; margin-bottom: 2rem;
}
.section-title { font-size: 1.15rem; font-weight: 600; color: #e8e8e8; margin: 0 0 0.4rem; }
.section-desc  { font-size: 0.88rem; color: #999; margin: 0 0 1.2rem; line-height: 1.55; }

.s1-layout { display: flex; gap: 1.5rem; align-items: flex-start; }
.controls-col { flex: 0 0 220px; display: flex; flex-direction: column; gap: 0.6rem; }

.stat-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 0.4rem; margin-top: 0.4rem; }
.stat-card {
  background: #181818; border: 1px solid #2a2a2a; border-radius: 6px;
  padding: 0.4rem 0.6rem; display: flex; flex-direction: column; gap: 0.1rem;
}
.stat-label { font-size: 0.72rem; color: #666; }
.stat-value { font-size: 0.92rem; font-weight: 700; font-variant-numeric: tabular-nums; }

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