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
const eqMort   = 'e_t = \\arg\\max_{e\\geq 0} \\bigl\\{-e + \\beta p(e)(V^E-V^U_{t+1})\\bigr\\}'
// Additional Ch23 equations from catalog
const eqAutarky   = 'V^e = \\dfrac{u(w)}{1-\\beta}'
const eqAutarkyU  = 'V^u = \\max_{a\\geq 0}\\left\\{u(0)-a+\\beta[p(a)V^e+(1-p(a))V^u]\\right\\}'
const eqCostMin   = 'C(V) = \\min_{c,a}\\left\\{c + \\beta[1-p(a)]C(V^u)\\right\\}'
const eqPKcost    = 'V \\leq u(c)-a+\\beta\\bigl[p(a)V^e+(1-p(a))V^u\\bigr]'
const eqPKBell    = 'C(V) = \\min_{V^u}\\left[c+\\beta(1-p(a))C(V^u)\\right]'
const eqInvEulerUI = '\\dfrac{1}{u^\\prime(c)} = \\lambda(v,u,a)'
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
          description="Value of an unemployed worker at duration t who consumes the benefit b_t and chooses search effort e_t (the book's (23.2.3) with c = b_t, a = e_t, and a duration-dependent benefit)."
          purpose="Defines the value of unemployment at each spell duration, given the benefit path the agency has committed to and the worker's own choice of search effort."
          intuition="The agency commits to a path of benefits b_t, and the worker chooses how hard to search. Higher effort e_t costs one util per unit but raises the job-finding probability p(e_t). The optimal effort trades off this cost against the gain from moving from continued unemployment, V^U_{t+1}, to employment, V^E."
          notation="V^U_t — value of being unemployed at duration t; b_t — benefit, which is the worker's consumption while unemployed; e_t — search effort (also its utility cost); p(e_t) — job-finding probability; V^E — value of employment; V^U_{t+1} — value if still unemployed next period; β — discount factor"
        />
        <EquationCard
          label="Front-loading result"
          :latex="eqFront"
          description="Optimal benefits decline with unemployment duration, while search effort rises."
          purpose="States the central Shavell-Weiss / Hopenhayn-Nicolini result: when search effort is unobservable, the optimal UI scheme makes the worker's continuation value, and hence consumption, fall the longer the spell lasts."
          intuition="The insurance agency cannot see effort, so it rewards search indirectly by threatening a worse future if the worker stays unemployed: C′(V^u) < C′(V) and convexity of C imply V^u_{t+1} < V^u_t. A lower continuation value widens the gain from finding a job, V^E − V^U, so the worker's FOC pushes effort up with duration. If p′(e) were zero, effort could not respond and the optimal schedule would be flat — the dashed cyan benchmark in the chart."
          notation="b_t^* — optimal benefit (consumption) in week t of the spell; V^U_t — value of being unemployed at duration t; V^U_{t+1} — continuation value if still unemployed next period; e_t — search effort at duration t"
        />
      </div>

      <div class="eq-grid">
        <EquationCard
          label="Employment value (benchmark)"
          :latex="eqAutarky"
          tag="23.2.2"
          description="V^e: present value once employed — exogenous boundary condition"
          purpose="Gives the value of the absorbing employment state, the prize that every unemployment problem in the chapter is anchored to."
          intuition="Once employed, the worker earns w forever and exerts no search effort, so lifetime utility is a simple perpetuity u(w)/(1−β). Because employment is absorbing, the problem can be solved backward from this boundary value. A higher wage or a more patient worker raises V^e, which raises the payoff to search and, through the effort FOC, the effort level."
          notation="V^e — expected discounted utility of an employed worker; u(w) — period utility of earning wage w; w — wage; \beta — discount factor"
        />
        <EquationCard
          label="Autarky problem (no UI)"
          :latex="eqAutarkyU"
          tag="23.2.3"
          description="Uninsured worker chooses effort a to balance search cost against job-finding gain"
          color="yellow"
          purpose="Defines V^aut, the value of an unemployed worker with zero income and no insurance, which is the lower bound on any value an insurance contract must deliver."
          intuition="Without insurance the worker consumes nothing, pays effort cost a, and moves to V^e with probability p(a). With no state variable the problem is stationary, so effort is constant and solves βp′(a)(V^e − V^u) = 1 (23.2.4). V^aut can be computed by iterating between this FOC and the Bellman equation; any UI contract worth having must offer V > V^aut."
          notation="V^u — value of an unemployed worker without insurance; u(0) — utility of zero consumption; a — search effort (also its utility cost); p(a) — job-finding probability; V^e — value of employment; \beta — discount factor"
        />
        <EquationCard
          label="Planner's cost minimisation"
          :latex="eqCostMin"
          tag="23.2.5"
          description="C(V): minimum cost of delivering promised value V — the key Bellman equation"
          color="cyan"
          purpose="Defines the minimum expected discounted cost C(V) to the insurance agency of delivering promised utility V to an unemployed worker."
          intuition="The agency pays c today and, if the worker is still unemployed tomorrow (probability 1 − p(a)), the cost of the continuation promise V^u; once employed the worker is off its books. With full information the agency dictates a, and the first-order conditions give C′(V^u) = θ = 1/u′(c) (23.2.7): consumption is constant over the spell. When effort is hidden, the incentive constraint (23.2.4) is added, its multiplier η drives C′(V^u) below θ (23.2.8c), and V^u — hence consumption — declines with duration."
          notation="C(V) — minimum expected discounted cost of delivering promised utility V; c — consumption (benefit) paid today; a — search effort; p(a) — job-finding probability; V^u — continuation value promised if still unemployed; β — discount factor"
        />
        <EquationCard
          label="Promise-keeping constraint"
          :latex="eqPKcost"
          tag="23.2.6"
          description="Worker's utility must reach promised value V — links benefit and effort"
          color="magenta"
          purpose="Requires that the consumption and search-effort combination actually delivers the promised utility V to the worker."
          intuition="This is the agency's commitment: having promised V, it must choose the consumption-effort pair (c, a) and the continuation value V^u so that the worker gets at least V. The constraint binds at the optimum, and its multiplier θ = 1/u′(c) is the marginal cost of a promised util. Combined with cost minimization (23.2.5), it pins down the optimal benefit schedule."
          notation="V — promised utility; u(c) — utility of consumption (the benefit); a — search effort (also its utility cost); p(a) — job-finding probability; V^e — value of employment; V^u — continuation value if still unemployed; β — discount factor"
        />
      </div>

      <div class="insight-box">
        <strong>Front-loading logic:</strong> With declining benefits, V^U(t+1) &lt; V^U(t), so
        V^E − V^U(t+1) grows over the spell — the gain from finding a job increases, raising
        optimal search effort e_t. The government exploits this by shifting resources to early
        periods when the worker has high marginal utility and paying for it with lower late-spell
        benefits. Hopenhayn-Nicolini also show that a re-employment wage tax (rising over spell)
        complements the declining benefit: it effectively front-loads the employment subsidy.
      </div>
    </section>

    <!-- ══ Section 2: Search Effort Response ══════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Search Effort Response: The Effort First-Order Condition</h2>
      <p class="section-desc">
        The worker's optimal effort e_t satisfies the first-order condition (23.2.4) with equality: marginal cost of effort
        (= 1) equals marginal benefit (β·p'(e)·[V^E − V^U(t+1)]). Under declining benefits,
        V^U(t+1) falls over the spell, so the marginal benefit of search increases — effort rises.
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
        <EquationCard
          label="Effort FOC (incentive constraint)"
          :latex="eqFOC"
          tag="cf. 23.2.4"
          description="Worker's first-order condition for search effort — the book's (23.2.4), βp′(a)[V^e − V^u] ≤ 1, holding with equality at an interior effort — solved in closed form for the exponential hazard."
          purpose="This is the incentive constraint (23.2.4) the insurance agency must respect: effort is chosen by the worker, not the agency, so the contract can only influence it through V^E − V^U."
          intuition="The marginal utility cost of effort (one) equals its marginal benefit: the extra job-finding probability p′(e_t) times the discounted gain β(V^E − V^U_{t+1}). With p(e) = 1 − e^{−λe} this gives e* = (1/λ)ln(λβ(V^E − V^U_{t+1})), which is zero whenever λβ(V^E − V^U_{t+1}) ≤ 1. Effort therefore rises with search efficiency λ, patience β and the employment value V^E slider, and falls with generous continuation benefits."
          notation="p'(e_t) — marginal effect of effort on the job-finding probability; \beta — discount factor; V^E — value of employment; V^U_{t+1} — continuation value if still unemployed; e_t^* — optimal search effort; \lambda — search efficiency in p(e) = 1 − exp(−λe)"
        />
        <EquationCard
          label="Effort as best response (argmax)"
          :latex="eqMort"
          description="Effort is the worker's best response to the gap between employment and continued unemployment."
          purpose="Writes the worker's effort choice as an argmax, making explicit that the agency controls effort only indirectly through the continuation value V^U_{t+1}."
          intuition="The worker trades a linear utility cost e against the expected discounted gain βp(e)(V^E − V^U_{t+1}). Because p is concave, the argmax is increasing in the gap V^E − V^U_{t+1}. Lowering the continuation value of unemployment is the agency's only lever for raising effort, which is exactly why optimal benefits decline over the spell."
          notation="e_t — search effort at duration t; e — candidate effort level; \beta — discount factor; p(e) — job-finding probability; V^E — value of employment; V^U_{t+1} — continuation value of unemployment"
        />
      </div>

      <div class="eq-grid">
        <EquationCard
          label="Bellman (V^u as choice variable)"
          :latex="eqPKBell"
          tag="23.2.11"
          description="Eliminate c and a using constraints; minimise over continuation value V^u alone"
          color="accent"
          purpose="Reduces the agency's cost-minimization problem to a one-dimensional choice of the continuation value V^u, which makes it straightforward to compute numerically."
          intuition="The incentive constraint fixes effort as a function of V^u alone (23.2.10), and the promise-keeping constraint then fixes consumption c given V and V^u (23.2.9). The agency pays c today and, if the worker stays unemployed with probability 1 − p(a), the discounted cost of delivering V^u tomorrow. Iterating the resulting policy V^u_{j+1} = f(V^u_j) from V^u_0 > V^aut traces out the declining replacement-ratio schedule of Figure 23.2.1."
          notation="C(V) — minimum expected discounted cost of delivering promised value V; V^u — continuation value promised if still unemployed; c — consumption (benefit) implied by V and V^u; a — search effort implied by V^u; p(a) — job-finding probability; \beta — discount factor"
        />
        <EquationCard
          label="Inverse Euler (optimality)"
          :latex="eqInvEulerUI"
          tag="23.3.9a"
          description="Zhao's model, unemployed state: the inverse marginal utility of current consumption equals the multiplier on promise keeping"
          color="green"
          purpose="First-order condition for consumption in Zhao's repeated-spell model (§23.3.3): the cost of delivering a util through consumption, 1/u′(c), equals λ, the shadow cost of the promised value v."
          intuition="The companion conditions (23.3.9b–c) set the slope of the cost function at the two continuation values equal to λ plus an incentive term ν[·]. When high search effort must be induced (ν > 0), the continuation value after staying unemployed has a lower marginal cost than λ, so benefits fall over the spell (Zhao's proposition). Averaging (23.3.9b–c) with the job-finding probabilities makes the incentive terms cancel, giving Rogerson's inverse Euler: 1/u′(c) today equals the expected value of 1/u′(c) tomorrow."
          notation="u'(c) — marginal utility of current consumption; \lambda(v,u,a) — multiplier on the promise-keeping constraint in unemployed state u at effort a; v — promised value; u — the unemployed state; a — recommended search effort"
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
          is the worker's effort first-order condition (23.2.4); the PC is the promise-keeping constraint (23.2.6).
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