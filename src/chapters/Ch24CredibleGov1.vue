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

// Present-discounted values (normalised per-period)
const vCoop = computed(() => uC.value / (1 - beta.value))
const vNash = computed(() => uN.value / (1 - beta.value))
const vDev  = computed(() => uD.value / (1 - beta.value))

// Minimum continuation w that satisfies IC given worst punishment v_Nash
// IC: (1-β)u_C + β·w ≥ (1-β)u_D + β·v_Nash  → w ≥ w_min
const wMin = computed(() =>
  (1 - beta.value) * (uD.value - uC.value) / beta.value + vNash.value)

// Welfare stats
const perPeriodGain = computed(() => uC.value - uN.value)          // cooperation premium per period
const infBias       = computed(() => -uN.value + uC.value)         // welfare cost of Nash vs Ramsey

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
const APS_MAX = 60
const apsIter   = ref(0)
const apsRunning = ref(false)
let apsTimer: ReturnType<typeof setInterval> | null = null

// Iterate: v̄_{n+1} = (1-β)u_C + β·v̄_n if v̄_n ≥ w_min, else v̄_{n+1} = v_Nash
const apsPath = computed(() => {
  const b = beta.value, uc = uC.value, vN = vNash.value, wM = wMin.value
  let vHi = vDev.value   // start from largest feasible (one-shot best)
  const path = [vHi]
  for (let i = 0; i < APS_MAX; i++) {
    const next = vHi >= wM
      ? (1 - b) * uc + b * vHi
      : vN
    path.push(next)
    if (Math.abs(next - path[path.length - 2]) < 1e-7) break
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

function apsStep() {
  if (apsIter.value < apsPath.value.length - 1) apsIter.value++
  else stopAps()
}
function startAps() {
  if (apsRunning.value) return
  apsRunning.value = true
  apsTimer = setInterval(apsStep, 160)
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

// Convergence status
const convergedTo = computed(() => {
  const last = apsPath.value[apsPath.value.length - 1]
  return Math.abs(last - vCoop.value) < 0.01 ? 'V_coop' : 'V_Nash'
})

// Equations
const eqBThresh = '\\beta_* = \\dfrac{1}{\\lambda + 2}'
const eqBW      = 'B(W) = \\bigl\\{v : \\exists\\, a,\\, w\\in W\\text{ s.t. }v=(1-\\beta)u(a)+\\beta w,\\; \\mathrm{IC}\\bigr\\}'
const eqSPE     = '\\bar{v} = \\frac{u_C}{1-\\beta},\\quad \\underline{v} = \\frac{u_N}{1-\\beta}'
const eqIC      = 'w \\geq \\frac{(1-\\beta)(u_D - u_C)}{\\beta} + \\underline{v} \\equiv w_{\\min}'
// Additional Ch24 equations from catalog
const eqRecurVal  = 'V_g(\\vec{x},\\vec{y}) = (1-\\delta)r(x_1,y_1)+\\delta V_g(\\{x_t\\}_{t=2}^{\\infty},\\{y_t\\}_{t=2}^{\\infty})'
const eqAdmiss    = '(1-\\delta)r(x,y)+\\delta w_1 \\geq (1-\\delta)r(x,q)+\\delta w_2, \\quad \\forall\\,q\\in Y'
const eqSPEIC     = '(1-\\delta)r(x_t,y_t)+\\delta V_g(\\sigma|_{(x_t,y_t,\\ldots)}) \\geq (1-\\delta)r(x_t,q)+\\delta V_g(\\sigma|_{(x_t,q,\\ldots)})'
const eqTrigger   = '\\hat{v} = (1-\\delta)r(\\hat{x},\\hat{y})+\\delta\\hat{v} \\geq (1-\\delta)r(\\hat{x},q)+\\delta v^N, \\quad \\forall q\\in Y'
const eqBGWelfare = 'r(x,y) = -\\tfrac{1}{2}(U^2+y^2) = -\\tfrac{1}{2}[(U^*-\\theta(y-x))^2+y^2]'
const eqVWorst    = '\\underline{v} = \\min_{y\\in Y,v\\in V}\\{(1-\\delta)r[h(g),g]+\\delta v_1\\}'
const eqVBest     = '\\bar{v} = \\max_y r[h(y),y] \\quad\\text{(best SPE is self-rewarding)}'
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
        'Sustainable plans: a policy sequence is sustainable if the government never strictly prefers to deviate at any history, given that deviations trigger the worst possible continuation equilibrium (Nash reversion). The set of sustainable allocations may be much larger than the one-shot Nash outcome.',
        'Reputation equilibria: if the game repeats indefinitely, the folk theorem applies — patient governments can sustain good outcomes as subgame-perfect equilibria. Credibility comes from the value of a reputation for keeping promises.',
        'Markov perfect equilibrium as a lower bound: if reputation is not possible (finite horizon or limited memory), equilibrium degenerates to MPE — governments tax capital heavily, provide excessive inflation, or default on debt. MPE gives the worst-case policy outcome.'
      ]"
    />

    <!-- ══ Section 1: Credibility Landscape ════════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">The Credibility Landscape: When Can Governments Commit?</h2>
      <p class="section-desc">
        The APS (Abreu-Pearce-Stacchetti) apparatus characterises all self-enforcing equilibria.
        Cooperation is credible exactly when β ≥ β̲(λ) = 1/(λ+2): sufficient patience AND
        low temptation to inflate. The shaded region is the <em>credibility zone</em>.
        The right bar shows the SPE value set [V̲, V̄] for the current parameter values.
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
              <div class="regime-title">{{ credible ? 'Commitment credible' : 'Only Nash sustainable' }}</div>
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
            <text x="40" y="14" text-anchor="middle" fill="#aaa" font-size="11" font-weight="600">SPE Set</text>
            <!-- Background bar -->
            <rect x="28" :y="mg1.top + 4" width="24" :height="S1H - mg1.bottom - mg1.top - 4"
              fill="#1a1a1a" stroke="#333" stroke-width="1" rx="3" />
            <!-- Suspension range -->
            <rect x="28" :y="barTopY" width="24" :height="barBotY - barTopY"
              :fill="credible ? colors.green : colors.magenta" opacity="0.45" rx="2" />
            <!-- V_coop line -->
            <line x1="24" :y1="barCoopY" x2="56" :y2="barCoopY" :stroke="colors.cyan" stroke-width="1.5" />
            <text x="60" :y="barCoopY + 4" fill="#aaa" font-size="9">V_C</text>
            <!-- V_Nash line -->
            <line x1="24" :y1="barNashY" x2="56" :y2="barNashY" :stroke="colors.magenta" stroke-width="1.5" />
            <text x="60" :y="barNashY + 4" fill="#aaa" font-size="9">V_N</text>
            <!-- Current sustainable top -->
            <line x1="20" :y1="barTopY" x2="60" :y2="barTopY"
              :stroke="credible ? colors.green : colors.magenta" stroke-width="2" />
            <text x="40" :y="barTopY - 4" text-anchor="middle"
              :fill="credible ? colors.green : colors.magenta" font-size="9" font-weight="600">V̄</text>
          </svg>
        </div>
      </div>

      <div class="eq-row">
        <EquationCard label="Credibility threshold" :latex="eqBThresh" />
        <EquationCard label="IC constraint (w_min)" :latex="eqIC" />
        <EquationCard label="SPE value bounds" :latex="eqSPE" />
      </div>

      <div class="eq-grid">
        <EquationCard
          label="Recursive value (24.5.2)"
          :latex="eqRecurVal"
          tag="24.5.2"
          description="Decompose infinite-horizon payoff into current period plus continuation value"
          purpose="Decomposes the infinite-horizon government payoff into current-period gain plus discounted continuation value."
          intuition="This recursive decomposition is the key to analyzing sustainable equilibria. By writing payoffs recursively, we can characterize sustainability period by period: a policy is sustainable if (current payoff + continuation value) ≥ deviation payoff + worst punishment."
          notation="v — equilibrium payoff; r(·) — current-period return; w — continuation value; β — discount factor"
        />
        <EquationCard
          label="Trigger strategy condition"
          :latex="eqTrigger"
          tag="24.7.2"
          description="Cooperation is credible if one-period gain from deviation ≤ discounted loss from Nash reversion"
          color="yellow"
          purpose="The incentive constraint for cooperation: one-period gain from cheating must not exceed the discounted cost of being punished forever."
          intuition="This is the folk theorem condition for repeated games. Cooperation is sustainable if β is high enough (patient players care about the future) and punishment is severe enough (Nash reversion is bad enough). The critical β_c = (v^cheat - v^coop)/(v^cheat - v^Nash) is the minimum discount factor for cooperation."
          notation="β — discount factor; v^cheat — payoff from deviating; v^coop — cooperative payoff; v^Nash — Nash punishment payoff"
        />
        <EquationCard
          label="Barro-Gordon payoff"
          :latex="eqBGWelfare"
          tag="24.16"
          description="Quadratic welfare loss in the Kydland-Prescott inflation-targeting game"
          color="magenta"
          purpose="The quadratic welfare loss in the Kydland-Prescott inflation game between the central bank and wage-setters."
          intuition="The central bank wants to surprise-inflate to boost output, but rational workers anticipate this. In Nash equilibrium, inflation is positive but output is at potential — pure welfare loss. The welfare cost is the triangle under the loss function at the Nash equilibrium inflation rate."
          notation="W — welfare; π — inflation; π^e — expected inflation; y — output; ȳ — output target; α,λ — parameters of loss function"
        />
        <EquationCard label="Worst SPE value" :latex="eqVWorst" tag="24.13.1" description="The worst equilibrium is self-enforcing — minimise subject to IC with v² = underline-v" color="cyan" />
      </div>
    </section>

    <!-- ══ Section 2: B(W) Operator Iteration ══════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">B(W) Operator: Iterating to the SPE Value Set</h2>
      <p class="section-desc">
        Start from the largest feasible set W₀ = {V_Dev}. At each step B(W) prunes out values
        that violate the incentive constraint (IC). The upper bound v̄_n converges to V_Coop
        when β ≥ β̲, or collapses to V_Nash when the IC fails — the formal definition of the
        <em>self-generating set</em> ⊆ [V̲, V̄].
      </p>

      <div class="s2-layout">
        <StepAnimator
          :state="apsState"
          :iter="apsIter"
          :max-iter="apsPath.length - 1"
          @play="startAps"
          @pause="stopAps"
          @step="apsStep"
          @reset="resetAps"
        />
        <div class="converge-badge" :class="apsIter >= apsPath.length - 1 ? (convergedTo === 'V_coop' ? 'good' : 'bad') : 'pending'">
          {{ apsIter < apsPath.length - 1 ? 'Iterating…' : convergedTo === 'V_coop' ? 'Converged → V_Coop (credible)' : 'Collapsed → V_Nash (Nash only)' }}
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
        <text :x="S2W-mg2.right+4" :y="vCoopY2+4" :fill="colors.cyan" font-size="10">V_C</text>
        <line :x1="mg2.left" :y1="vNashY2" :x2="S2W-mg2.right" :y2="vNashY2"
          :stroke="colors.magenta" stroke-width="1.5" stroke-dasharray="6,4" />
        <text :x="S2W-mg2.right+4" :y="vNashY2+4" :fill="colors.magenta" font-size="10">V_N</text>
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
          notation="B(W) — image of set W under APS operator; W — set of continuation payoffs; v — equilibrium payoff; IC — incentive constraint"
        />
      </div>

      <div class="eq-grid">
        <EquationCard label="Admissibility condition (24.8.2)" :latex="eqAdmiss" tag="24.8.2" description="4-tuple (x,y,w₁,w₂) is admissible w.r.t. W if (x,y)∈C, (w₁,w₂)∈W×W, IC holds" color="accent" />
        <EquationCard label="SPE incentive constraint" :latex="eqSPEIC" tag="24.6.2" description="For each subgame: current payoff + continuation ≥ deviation payoff + worst continuation" color="cyan" />
        <EquationCard label="Best SPE value" :latex="eqVBest" tag="24.13" description="Best equilibrium is self-rewarding: v̄ uses itself as continuation value" color="green" />
      </div>

      <div class="insight-box">
        <strong>Key insight:</strong> The SPE value set [V̲, V̄] is the <em>largest</em> self-generating set.
        B(W) is monotone: W₀ ⊇ W₁ ⊇ … → W*. When β &lt; β̲, the iteration hits the IC constraint
        (v̄_n &lt; w_min) and cooperation collapses. This is exactly Diocletian's problem:
        military emergency (↑k) lowers β̲ requirements but fiscal pressure (↑λk) may have pushed
        the Roman economy past the credibility threshold in the 3rd century.
      </div>

      <div class="crosslink-card">
        <div class="crosslink-icon">→</div>
        <div>
          <strong>Ch. 25 Chang:</strong> Replace the abstract stage game with Chang's monetary model:
          action a = (m, π, h) (money, inflation, silver content), and the value set becomes
          Ω ⊆ ℝ — the set of sustainable continuation welfares θ.
          The D(Ω) operator is the monetary analogue of B(W).
        </div>
        <div class="crosslink-sep"></div>
        <div>
          <strong>Ch. 19 Stackelberg:</strong> The Nash equilibrium here (inflation bias π* = λk)
          is the lower bound of the APS set — the worst credible punishment plan.
          Commitment shifts outcomes to the upper bound V̄.
        </div>
      </div>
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