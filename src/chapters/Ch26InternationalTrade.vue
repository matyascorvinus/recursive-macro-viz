<script setup lang="ts">
// Chapter 26: International Trade and Credibility
// Recursive tariff game (Bagwell-Staiger) + gradualism in trade liberalisation
import { ref, computed } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import { colors } from '@/theme/anthropic'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'

// ── Section 1 Parameters ─────────────────────────────────────────────────────
const beta1  = ref(0.80)   // β: discount factor
const kappa  = ref(1.0)    // κ: trade gains parameter (scales u(τ))
const nCtry  = ref(2)      // N: number of countries (symmetry)

// Trade benefit function: u(τ) = κ·τ·(1-τ)  (concave, peak at τ=0.5)
// u(0) = 0 (free trade, symmetric — both countries benefit from opponent's low tariff)
// u(τ_max) < 0 means trade war destroys value
// Payoff under free trade: V_free = u(0) / (1-β) = 0 normalised
// Actually: bilateral benefit at (τ_i=0, τ_j=0): both get κ·0 = 0 from own tariff
//   but gain from partner's zero tariff → model as net benefit κ·(1-τ_j) - τ_i·cost
// Simplified Bagwell-Staiger: per-period payoff π(τ_i, τ_j) = κ·(1-τ_j) - τ_i²
// Nash: each country sets τ_i = 0 (no tariff war in pure Bagwell-Staiger) actually
//   Let's use the simpler formulation:
//   u_free = cooperation payoff = κ (both set τ=0, gain from trade)
//   u_nash = Nash tariff payoff = κ·(1-τ_N) - τ_N² where τ_N = argmax κ·(1-τ_j)+κτ_i(1-τ_j)/?
//   Use standard formulation: u(τ) = τ(1-τ) per country as "net protection value"
//   At free trade (τ=0): payoff_i = 0 (no tariff revenue) but get gains from trade κ
//   At Nash tariff τ_N: payoff_i = τ_N(1-τ_N) - loss_from_retaliation
// Use the clean formulation from Ljungqvist-Sargent Ch.26 structure:

const TAU_MAX = ref(0.5)   // maximum Nash tariff

// Per-period payoffs (following Bagwell-Staiger reduced form)
// V_free: continuation value under free trade = κ/(1-β)
// V_war:  continuation value under Nash tariffs = τ_max(1-τ_max)·κ/(1-β)
// V_dev:  one-period deviation from free trade = best deviation + β·V_war

// ── Correct reduced-form payoff structure (Bagwell-Staiger) ──────────────────
// Each country has (N-1) trading partners. Per-period payoffs:
//   u_coop = κ·(N-1)                          both at τ=0, full trade gains
//   u_dev  = κ·(N-1) + τ·(1-τ)               cooperate PLUS one-period tariff rent
//   u_nash = κ·(N-1)·(1-τ)²                   trade war: both sides lose (1-τ)² of gains
// Ordering: u_dev > u_coop > u_nash  ✓ (prisoner's dilemma holds for κ > τ/(2-τ))
//
// One-shot deviation principle: cooperation sustained iff β ≥ β̲ where
//   β̲ = (u_coop - u_dev) / (u_nash - u_dev)
//      = (1-τ) / [κ(N-1)(2-τ) + (1-τ)]
// N enters: higher N → larger denominator → lower β̲ (more partners = bigger trade gains = easier to sustain)

const partners = computed(() => nCtry.value - 1)
const uFree     = computed(() => kappa.value * partners.value)
const uDeviation= computed(() => kappa.value * partners.value + TAU_MAX.value * (1 - TAU_MAX.value))
const uNash     = computed(() => kappa.value * partners.value * Math.pow(1 - TAU_MAX.value, 2))

// Present values (for stats display)
const vFree = computed(() => uFree.value / (1 - beta1.value))
const vNash = computed(() => uNash.value / (1 - beta1.value))
const vDev  = computed(() => uDeviation.value + beta1.value * vNash.value)

// Correct threshold: β̲ = (u_coop - u_dev) / (u_nash - u_dev)
const betaThresh = computed(() => {
  const denom = uNash.value - uDeviation.value
  if (Math.abs(denom) < 1e-9) return 0
  return Math.max(0, Math.min(1, (uFree.value - uDeviation.value) / denom))
})
const credible = computed(() => beta1.value >= betaThresh.value)

// ── Credibility frontier: β̲ as function of κ ─────────────────────────────────
const S1W = 360, S1H = 300
const mg1 = { top: 20, right: 20, bottom: 44, left: 56 }
const KAP_MAX = 3.0
const KAP_RANGE = d3.range(0.1, KAP_MAX + 0.01, 0.05)
const TAU_N = 0.5  // fixed for frontier plot

// β̲(κ, τ, N) = (u_coop - u_dev) / (u_nash - u_dev)
//             = (1-τ) / [κ(N-1)(2-τ) + (1-τ)]
function betaThreshFn(k: number, tau: number, n: number): number {
  const p = n - 1
  const uCoop = k * p
  const uDev  = k * p + tau * (1 - tau)
  const uNash = k * p * Math.pow(1 - tau, 2)
  const denom = uNash - uDev
  if (Math.abs(denom) < 1e-9) return 0
  return Math.max(0, Math.min(1, (uCoop - uDev) / denom))
}

// For the credibility frontier we plot β̲(κ) for current τ_max and N
const frontierPts1 = computed(() =>
  KAP_RANGE.map(k => {
    const thresh = betaThreshFn(k, TAU_MAX.value, nCtry.value)
    return { k, thresh }
  }))

const xS1 = computed(() => d3.scaleLinear([0.1, KAP_MAX], [mg1.left, S1W - mg1.right]))
const yS1 = computed(() => d3.scaleLinear([0, 1], [S1H - mg1.bottom, mg1.top]))

const frontierPath1 = computed(() =>
  frontierPts1.value.map((d, i) =>
    `${i === 0 ? 'M' : 'L'}${xS1.value(d.k).toFixed(1)},${yS1.value(d.thresh).toFixed(1)}`).join(' '))

// Credible region (above frontier = credible)
const credibleShade = computed(() => {
  const top = yS1.value(1)
  return `M${xS1.value(0.1)},${top} ` +
    frontierPts1.value.map(d => `L${xS1.value(d.k).toFixed(1)},${yS1.value(d.thresh).toFixed(1)}`).join(' ') +
    ` L${xS1.value(KAP_MAX)},${top} Z`
})
const nashShade = computed(() => {
  const bot = yS1.value(0)
  return `M${xS1.value(0.1)},${bot} ` +
    frontierPts1.value.map(d => `L${xS1.value(d.k).toFixed(1)},${yS1.value(d.thresh).toFixed(1)}`).join(' ') +
    ` L${xS1.value(KAP_MAX)},${bot} Z`
})

const curX1 = computed(() => xS1.value(kappa.value))
const curY1 = computed(() => yS1.value(beta1.value))

const xTicks1 = computed(() =>
  d3.ticks(0.1, KAP_MAX, 6).map(v => ({ v: v.toFixed(1), x: xS1.value(v), y: S1H - mg1.bottom })))
const yTicks1 = computed(() =>
  d3.ticks(0, 1, 6).map(v => ({ v: v.toFixed(2), x: mg1.left, y: yS1.value(v) })))

// ── Section 2 Parameters ─────────────────────────────────────────────────────
const beta2   = ref(0.80)
const rho     = ref(0.85)  // ρ: gradualism speed τ_{t+1} = ρ·τ_t
const kappaG  = ref(1.0)
const tauInit = ref(0.5)   // initial tariff level

const SIM_G = 30  // periods to simulate

// Payoff function for a given tariff pair (τ_i, τ_j)
// u(τ_i, τ_j) = κ·(1-τ_j) - τ_i² (net gain from opponent's openness minus own protection cost)
function payoff(tau_i: number, tau_j: number, k: number): number {
  return k * (1 - tau_j) - tau_i * tau_i
}

// Three regimes:
// 1. Commitment (immediate): τ_t = 0 for all t ≥ 0
// 2. Gradual (limited commitment): τ_t = τ_0 · ρ^t
// 3. No reform (Nash): τ_t = τ_max forever

const tauPaths = computed(() => {
  const t0 = tauInit.value
  const rh = rho.value
  const commitment = Array(SIM_G).fill(0)
  const gradual    = Array.from({ length: SIM_G }, (_, t) => t0 * Math.pow(rh, t))
  const nash       = Array(SIM_G).fill(t0)
  return { commitment, gradual, nash }
})

// Welfare paths: per-period payoff (opponent mirrors symmetrically)
const welfarePaths = computed(() => {
  const k = kappaG.value
  const tp = tauPaths.value
  return {
    commitment: tp.commitment.map(t => payoff(t, t, k)),
    gradual:    tp.gradual.map(t    => payoff(t, t, k)),
    nash:       tp.nash.map(t       => payoff(t, t, k))
  }
})

// Cumulative discounted welfare
const cumulativeWelfare = computed(() => {
  const b = beta2.value
  const wp = welfarePaths.value
  function cumDisc(vals: number[]): number[] {
    const out: number[] = []
    let cumSum = 0
    vals.forEach((v, t) => {
      cumSum += Math.pow(b, t) * v
      out.push(cumSum)
    })
    return out
  }
  return {
    commitment: cumDisc(wp.commitment),
    gradual:    cumDisc(wp.gradual),
    nash:       cumDisc(wp.nash)
  }
})

// Section 2 charts
const S2W = 520, S2H = 200
const mg2 = { top: 20, right: 20, bottom: 40, left: 60 }
const xS2 = computed(() => d3.scaleLinear([0, SIM_G - 1], [mg2.left, S2W - mg2.right]))

// Tariff path chart
const tauExtent = computed(() => ({ lo: -0.02, hi: tauInit.value * 1.05 }))
const yS2tau = computed(() => d3.scaleLinear([tauExtent.value.lo, tauExtent.value.hi], [S2H - mg2.bottom, mg2.top]))

function tauPath(vals: number[]): string {
  return vals.map((v, i) =>
    `${i === 0 ? 'M' : 'L'}${xS2.value(i).toFixed(1)},${yS2tau.value(v).toFixed(1)}`).join(' ')
}
const commitTauPath = computed(() => tauPath(tauPaths.value.commitment))
const gradTauPath   = computed(() => tauPath(tauPaths.value.gradual))
const nashTauPath   = computed(() => tauPath(tauPaths.value.nash))

// Cumulative welfare chart
const S3W = 520, S3H = 200
const mg3 = { top: 20, right: 20, bottom: 40, left: 60 }
const xS3 = computed(() => d3.scaleLinear([0, SIM_G - 1], [mg3.left, S3W - mg3.right]))

const cwExtent = computed(() => {
  const allVals = [
    ...cumulativeWelfare.value.commitment,
    ...cumulativeWelfare.value.gradual,
    ...cumulativeWelfare.value.nash
  ].filter(isFinite)
  const lo = Math.min(...allVals), hi = Math.max(...allVals)
  const pad = (hi - lo) * 0.08
  return { lo: lo - pad, hi: hi + pad }
})
const yS3 = computed(() => d3.scaleLinear([cwExtent.value.lo, cwExtent.value.hi], [S3H - mg3.bottom, mg3.top]))

function cwPath(vals: number[]): string {
  return vals.map((v, i) =>
    `${i === 0 ? 'M' : 'L'}${xS3.value(i).toFixed(1)},${yS3.value(v).toFixed(1)}`).join(' ')
}
const commitCWPath = computed(() => cwPath(cumulativeWelfare.value.commitment))
const gradCWPath   = computed(() => cwPath(cumulativeWelfare.value.gradual))
const nashCWPath   = computed(() => cwPath(cumulativeWelfare.value.nash))

const xTicks2 = computed(() =>
  d3.ticks(0, SIM_G - 1, 8).map(v => ({ v: Math.round(v), x: xS2.value(v), y: S2H - mg2.bottom })))
const yTicks2tau = computed(() =>
  d3.ticks(0, tauExtent.value.hi, 5).map(v => ({ v: v.toFixed(2), x: mg2.left, y: yS2tau.value(v) })))
const xTicks3 = computed(() =>
  d3.ticks(0, SIM_G - 1, 8).map(v => ({ v: Math.round(v), x: xS3.value(v), y: S3H - mg3.bottom })))
const yTicks3 = computed(() =>
  d3.ticks(cwExtent.value.lo, cwExtent.value.hi, 5).map(v => ({ v: v.toFixed(2), x: mg3.left, y: yS3.value(v) })))

// Final cumulative welfare comparison
const welfareGainGradual    = computed(() => {
  const cw = cumulativeWelfare.value
  return cw.gradual[SIM_G - 1] - cw.nash[SIM_G - 1]
})
const welfareGainCommitment = computed(() => {
  const cw = cumulativeWelfare.value
  return cw.commitment[SIM_G - 1] - cw.nash[SIM_G - 1]
})

// Equations
const eqCredTrade  = '\\beta \\geq \\beta_*(\\kappa) \\equiv \\frac{V_{\\text{dev}} - V_{\\text{free}}}{V_{\\text{dev}} - V_{\\text{war}}}'
const eqVFree      = 'V_{\\text{free}} = \\frac{\\kappa}{1-\\beta},\\quad V_{\\text{war}} = \\frac{\\kappa\\tau_N(1-\\tau_N)}{1-\\beta},\\quad V_{\\text{dev}} = \\kappa\\tau_N + \\beta V_{\\text{war}}'
const eqGradualism = '\\tau_{t+1} = \\rho\\,\\tau_t,\\quad \\rho = f(\\beta, V_{\\text{war}}, V_{\\text{free}}) < 1 \\;\\Leftrightarrow\\; \\text{gradual liberalisation}'
const eqPayoff     = '\\pi(\\tau_i, \\tau_j) = \\kappa(1-\\tau_j) - \\tau_i^2 \\quad\\Rightarrow\\quad \\text{Nash: }\\tau_N = 0,\\; \\text{War: }\\tau_i=\\tau_{\\max}'
// Additional catalog equations — Ch26
// Nash tariff (26.3.11): t_L^N = min{argmax u_L, 1-γ_S}
const eqNashTariff = 't_L^N = \\min\\left\\{ \\arg\\max_{t_L} u_L(t_L),\\; 1 - \\gamma_S \\right\\}'
// β_c threshold for time-invariant transfer (26.3.23)
const eqBetaC      = '\\beta_c = \\sqrt{\\dfrac{u_L(t_L^N) - u_L(0)}{u_S(0) - u_S(t_L^N)}}'
// Gradualism Bellman — constrained planner (26.3.26)
const eqGradBell   = 'P(v_L) = \\sup_{t_L,\\, e_S,\\, y} \\left\\{ u_S(t_L) - e_S + \\beta P(y) \\right\\}'
// Utility possibility frontier (26.3.24)
const eqUPF        = 'v_S = \\dfrac{u_W(0)}{1-\\beta} - v_L'
</script>

<template>
  <div class="ch26-wrap">

    <header class="ch-header">
      <div class="ch-num mono">Chapter 26</div>
      <h1 class="ch-title">International Trade</h1>
      <p class="ch-subtitle">Bagwell-Staiger tariff game, free trade credibility, gradualism, utility possibility frontier</p>
    </header>

    <ChapterIntro
      overview="Chapter 26 applies the recursive equilibrium framework to open economies. Countries trade goods and assets internationally; the current account reflects the gap between saving and investment. The chapter studies how small open economies respond to productivity shocks, and how sovereign default risk creates spreads on borrowing rates."
      :keyIdeas="[
        'The small open economy takes world interest rate r* as given. The Euler equation pins down consumption growth; the current account CA = Y - C - I adjusts to satisfy the intertemporal budget constraint. Positive shocks improve the current account if they are temporary, worsen it if permanent.',
        'Sovereign debt and default: governments borrow at risk-free rate when credible, but must pay spreads when default risk is positive. The Eaton-Gersovitz model: governments default when debt exceeds the value of market access — leading to endogenous debt limits and interest rate spreads.',
        'The persistence of current account imbalances: persistent productivity gaps generate persistent capital flows. A country with high productivity growth runs current account deficits (importing capital) and repays later — this is the standard Heckscher-Ohlin prediction.',
        'Risk sharing in open economies: with perfect capital markets, country-specific shocks should be fully insured across countries. Empirically, consumption is far more correlated within than across countries — the \'consumption correlation puzzle\' indicates incomplete international risk sharing.',
      ]"
    />

    <!-- ══ Section 1: Recursive Tariff Game Credibility ════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Recursive Tariff Game: When Is Free Trade Credible?</h2>
      <p class="section-desc">
        Bagwell-Staiger (1990): two countries play an infinitely-repeated tariff game.
        Free trade (τ = 0) is sustained by the grim-trigger threat of permanent trade war (τ = τ_max).
        Free trade is credible exactly when β ≥ β̲(κ) — the discount factor exceeds the threshold
        determined by trade gains κ and the temptation to deviate. The structure is identical to
        Ch. 24 (APS): the "credibility zone" above the frontier sustains cooperation; below it,
        only the Nash equilibrium (trade war) is credible. Unlike goods-market models, the
        "punishment" here is mutual protectionism, not coinage collapse.
      </p>

      <div class="s1-layout">
        <div class="controls-col">
          <SliderControl label="\beta \text{ (discount)}" :min="0.50" :max="0.99" :step="0.01" v-model="beta1" />
          <SliderControl label="\kappa \text{ (trade gains)}" :min="0.1" :max="3.0" :step="0.1" v-model="kappa" />
          <SliderControl label="\tau_{max} \text{ (Nash tariff)}" :min="0.1" :max="0.8" :step="0.05" v-model="TAU_MAX" />
          <SliderControl label="N \text{ (countries)}" :min="2" :max="10" :step="1" v-model="nCtry" />

          <div class="regime-card" :class="credible ? 'regime-ok' : 'regime-fail'">
            <div class="regime-icon">{{ credible ? '✓' : '✗' }}</div>
            <div>
              <div class="regime-title">{{ credible ? 'Free trade credible' : 'Trade war only' }}</div>
              <div class="regime-sub">β̲ = {{ betaThresh.toFixed(3) }}, β = {{ beta1.toFixed(2) }}</div>
            </div>
          </div>

          <div class="stat-grid">
            <div class="stat-card">
              <span class="stat-label">V_free</span>
              <span class="stat-value" :style="{color: colors.green}">{{ vFree.toFixed(3) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">V_war</span>
              <span class="stat-value" :style="{color: colors.magenta}">{{ vNash.toFixed(3) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">V_dev</span>
              <span class="stat-value" :style="{color: colors.yellow}">{{ vDev.toFixed(3) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">Coop. gain V_free − V_war</span>
              <span class="stat-value" :style="{color: colors.cyan}">{{ (vFree - vNash).toFixed(3) }}</span>
            </div>
          </div>
        </div>

        <svg viewBox="0 0 360 300" style="width:100%; height:auto">
          <!-- Credible region shading -->
          <path :d="credibleShade" :fill="colors.green" opacity="0.10" />
          <path :d="nashShade"     :fill="colors.magenta" opacity="0.07" />
          <!-- Grid -->
          <line v-for="t in xTicks1" :key="'gx1'+t.v"
            :x1="t.x" :y1="mg1.top" :x2="t.x" :y2="S1H-mg1.bottom"
            stroke="#1e1e1e" stroke-width="0.8" />
          <line v-for="t in yTicks1" :key="'gy1'+t.v"
            :x1="mg1.left" :y1="t.y" :x2="S1W-mg1.right" :y2="t.y"
            stroke="#1e1e1e" stroke-width="0.8" />
          <!-- Credibility frontier -->
          <path :d="frontierPath1" :stroke="colors.accent" stroke-width="2.5" fill="none" />
          <!-- Current point -->
          <circle :cx="curX1" :cy="curY1" r="7" :fill="credible ? colors.green : colors.magenta" />
          <circle :cx="curX1" :cy="curY1" r="4" fill="#111" />
          <!-- Axes -->
          <line :x1="mg1.left" :y1="S1H-mg1.bottom" :x2="S1W-mg1.right" :y2="S1H-mg1.bottom" stroke="#555" stroke-width="1.5" />
          <line :x1="mg1.left" :y1="mg1.top" :x2="mg1.left" :y2="S1H-mg1.bottom" stroke="#555" stroke-width="1.5" />
          <g v-for="t in xTicks1" :key="'tx1'+t.v">
            <text :x="t.x" :y="S1H-mg1.bottom+14" text-anchor="middle" fill="#888" font-size="10">{{ t.v }}</text>
          </g>
          <g v-for="t in yTicks1" :key="'ty1'+t.v">
            <text :x="mg1.left-6" :y="t.y+4" text-anchor="end" fill="#888" font-size="10">{{ t.v }}</text>
          </g>
          <text :x="S1W/2" :y="S1H-4" text-anchor="middle" fill="#aaa" font-size="12">κ (trade gains parameter)</text>
          <text :x="14" :y="S1H/2" text-anchor="middle" fill="#aaa" font-size="12"
            :transform="`rotate(-90,14,${S1H/2})`">β (discount factor)</text>
          <text :x="S1W-mg1.right-4" :y="mg1.top+14" text-anchor="end" :fill="colors.green" font-size="10" font-weight="600">FREE TRADE</text>
          <text :x="S1W-mg1.right-4" :y="S1H-mg1.bottom-8" text-anchor="end" :fill="colors.magenta" font-size="10">Trade war</text>
        </svg>
      </div>

      <div class="eq-grid">
        <EquationCard label="Credibility threshold β̲" :latex="eqCredTrade" tag="Cred. condition" />
        <EquationCard label="Present values" :latex="eqVFree" />
        <EquationCard label="Per-period payoff" :latex="eqPayoff" />
        <EquationCard label="Nash tariff (26.3.11)" :latex="eqNashTariff" tag="26.3.11" color="cyan" description="Country L's Nash tariff: maximise own welfare, capped by comparative advantage bound 1−γ_S."
          purpose="The optimal tariff a large country imposes when acting non-cooperatively — ignoring the effect on its trading partner."
          intuition="The Nash tariff is positive because a large country can improve its terms of trade by restricting imports. But when both countries impose Nash tariffs, both are worse off — a prisoner's dilemma. Free trade is better for everyone but requires cooperation."
          notation="τ^N — Nash tariff rate; γ_S, γ_L — comparative advantage parameters for small (S) and large (L) countries"
        />
        <EquationCard label="β_c threshold (26.3.23)" :latex="eqBetaC" tag="26.3.23" color="yellow" description="Critical discount factor below which no time-invariant transfer e_S can sustain free trade."
          purpose="The minimum discount factor below which cooperation on free trade cannot be sustained even with optimal transfers."
          intuition="If β < β_c, even the most patient strategy (Nash reversion punishment) cannot make free trade incentive-compatible. This critical threshold rises when trade gains are large or punishment is mild — more patient countries can sustain cooperation more easily."
          notation="β_c — critical discount factor for sustaining free trade; β — actual discount factor; V^FT — value under free trade; V^N — Nash value"
        />
        <EquationCard label="Utility possibility frontier (26.3.24)" :latex="eqUPF" tag="26.3.24" description="Trade-off between country L and S welfare on the Pareto frontier."
          purpose="Defines the Pareto frontier of welfare allocations achievable under free trade — the set of jointly feasible outcomes."
          intuition="The UPF shows the trade-off between the two countries' welfare. Points on the frontier are efficient; points inside are wasteful. Side payments (transfers) allow the two countries to move along the frontier — crucial for sustaining free trade when one country has relatively little to gain."
          notation="U_L, U_S — welfare of large and small country; UPF — utility possibility frontier; e — transfer from L to S"
        />
      </div>

      <div class="insight-box">
        <strong>Structural parallel with Ch. 24:</strong> The credibility frontier β̲(κ) here is
        the trade-policy analogue of β̲(λ) in the Barro-Gordon model. Both are derived from the
        same APS logic: cooperation is credible iff the present gain from cooperation exceeds the
        gain from deviating plus the continuation cost of punishment. Higher trade gains κ expand
        the credibility zone (more to lose from war); more countries N raises the temptation to
        free-ride (β̲ rises). With N countries: β̲(N) → 1 as N → ∞ — large trade blocs struggle
        to enforce free trade without external commitment devices (GATT/WTO).
      </div>
    </section>

    <!-- ══ Section 2: Gradualism in Trade Liberalisation ══════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Gradualism in Trade Liberalisation: Limited Commitment Path</h2>
      <p class="section-desc">
        Under full commitment, the optimal policy is immediate liberalisation (jump to τ = 0).
        Under limited commitment — when β &lt; β̲ for the full jump — the government cannot credibly
        promise a sudden permanent tariff reduction. The constrained-optimal policy is gradual
        reduction: τ_t = τ_0 · ρ^t where ρ &lt; 1 is set so the no-deviation constraint holds each
        period. Gradualism trades welfare (slower convergence) for credibility (no incentive to
        renege). The cumulative discounted welfare comparison shows the cost of limited commitment.
      </p>

      <div class="s2-controls">
        <SliderControl label="\beta \text{ (discount)}" :min="0.50" :max="0.99" :step="0.01" v-model="beta2" />
        <SliderControl label="\rho \text{ (liberal. speed)}" :min="0.5" :max="0.99" :step="0.01" v-model="rho" />
        <SliderControl label="\kappa \text{ (trade gains)}" :min="0.1" :max="3.0" :step="0.1" v-model="kappaG" />
        <SliderControl label="\tau_0 \text{ (init. tariff)}" :min="0.1" :max="0.8" :step="0.05" v-model="tauInit" />
      </div>

      <!-- Tariff path chart -->
      <p class="chart-label">Tariff path τ_t under three regimes</p>
      <svg viewBox="0 0 520 200" style="width:100%;height:auto">
        <line v-for="t in xTicks2" :key="'gx2'+t.v"
          :x1="t.x" :y1="mg2.top" :x2="t.x" :y2="S2H-mg2.bottom"
          stroke="#1e1e1e" stroke-width="0.8" />
        <line v-for="t in yTicks2tau" :key="'gy2'+t.v"
          :x1="mg2.left" :y1="t.y" :x2="S2W-mg2.right" :y2="t.y"
          stroke="#1e1e1e" stroke-width="0.8" />
        <!-- Zero line -->
        <line :x1="mg2.left" :y1="yS2tau(0)" :x2="S2W-mg2.right" :y2="yS2tau(0)"
          stroke="#333" stroke-width="1" stroke-dasharray="3,3" />
        <!-- Paths -->
        <path :d="commitTauPath" :stroke="colors.green"  stroke-width="2.5" fill="none" />
        <path :d="gradTauPath"   :stroke="colors.accent" stroke-width="2.5" fill="none" />
        <path :d="nashTauPath"   :stroke="colors.magenta" stroke-width="1.5" fill="none" stroke-dasharray="5,4" />
        <!-- Axes -->
        <line :x1="mg2.left" :y1="S2H-mg2.bottom" :x2="S2W-mg2.right" :y2="S2H-mg2.bottom" stroke="#555" stroke-width="1.5" />
        <line :x1="mg2.left" :y1="mg2.top" :x2="mg2.left" :y2="S2H-mg2.bottom" stroke="#555" stroke-width="1.5" />
        <g v-for="t in xTicks2" :key="'tx2'+t.v">
          <text :x="t.x" :y="S2H-mg2.bottom+13" text-anchor="middle" fill="#888" font-size="10">{{ t.v }}</text>
        </g>
        <g v-for="t in yTicks2tau" :key="'ty2'+t.v">
          <text :x="mg2.left-6" :y="t.y+4" text-anchor="end" fill="#888" font-size="10">{{ t.v }}</text>
        </g>
        <text :x="S2W/2" :y="S2H-2" text-anchor="middle" fill="#aaa" font-size="11">Period t</text>
        <text :x="mg2.left-48" :y="S2H/2" text-anchor="middle" fill="#aaa" font-size="11"
          :transform="`rotate(-90,${mg2.left-48},${S2H/2})`">Tariff τ_t</text>
        <!-- Legend -->
        <line x1="340" y1="30" x2="360" y2="30" :stroke="colors.green" stroke-width="2.5" />
        <text x="364" y="34" fill="#aaa" font-size="10">Immediate (commitment)</text>
        <line x1="340" y1="44" x2="360" y2="44" :stroke="colors.accent" stroke-width="2.5" />
        <text x="364" y="48" fill="#aaa" font-size="10">Gradual (limited commit.)</text>
        <line x1="340" y1="58" x2="360" y2="58" :stroke="colors.magenta" stroke-width="1.5" stroke-dasharray="5,4" />
        <text x="364" y="62" fill="#aaa" font-size="10">No reform (Nash)</text>
      </svg>

      <!-- Cumulative welfare chart -->
      <p class="chart-label">Cumulative discounted welfare Σβ^t π_t</p>
      <svg viewBox="0 0 520 200" style="width:100%;height:auto">
        <line v-for="t in xTicks3" :key="'gx3'+t.v"
          :x1="t.x" :y1="mg3.top" :x2="t.x" :y2="S3H-mg3.bottom"
          stroke="#1e1e1e" stroke-width="0.8" />
        <line v-for="t in yTicks3" :key="'gy3'+t.v"
          :x1="mg3.left" :y1="t.y" :x2="S3W-mg3.right" :y2="t.y"
          stroke="#1e1e1e" stroke-width="0.8" />
        <path :d="commitCWPath" :stroke="colors.green"  stroke-width="2.5" fill="none" />
        <path :d="gradCWPath"   :stroke="colors.accent" stroke-width="2.5" fill="none" />
        <path :d="nashCWPath"   :stroke="colors.magenta" stroke-width="1.5" fill="none" stroke-dasharray="5,4" />
        <line :x1="mg3.left" :y1="S3H-mg3.bottom" :x2="S3W-mg3.right" :y2="S3H-mg3.bottom" stroke="#555" stroke-width="1.5" />
        <line :x1="mg3.left" :y1="mg3.top" :x2="mg3.left" :y2="S3H-mg3.bottom" stroke="#555" stroke-width="1.5" />
        <g v-for="t in xTicks3" :key="'tx3'+t.v">
          <text :x="t.x" :y="S3H-mg3.bottom+13" text-anchor="middle" fill="#888" font-size="10">{{ t.v }}</text>
        </g>
        <g v-for="t in yTicks3" :key="'ty3'+t.v">
          <text :x="mg3.left-6" :y="t.y+4" text-anchor="end" fill="#888" font-size="10">{{ t.v }}</text>
        </g>
        <text :x="S3W/2" :y="S3H-2" text-anchor="middle" fill="#aaa" font-size="11">Period t</text>
        <text :x="mg3.left-48" :y="S3H/2" text-anchor="middle" fill="#aaa" font-size="11"
          :transform="`rotate(-90,${mg3.left-48},${S3H/2})`">Cum. welfare</text>
      </svg>

      <div class="welfare-compare">
        <div class="welfare-card">
          <span class="wc-label">Welfare gain: Gradual vs Nash</span>
          <span class="wc-value" :style="{color: colors.accent}">+{{ welfareGainGradual.toFixed(3) }}</span>
        </div>
        <div class="welfare-card">
          <span class="wc-label">Welfare gain: Commitment vs Nash</span>
          <span class="wc-value" :style="{color: colors.green}">+{{ welfareGainCommitment.toFixed(3) }}</span>
        </div>
        <div class="welfare-card">
          <span class="wc-label">Cost of limited commitment</span>
          <span class="wc-value" :style="{color: colors.yellow}">{{ (welfareGainCommitment - welfareGainGradual).toFixed(3) }}</span>
        </div>
      </div>

      <div class="eq-grid">
        <EquationCard label="Gradualism path" :latex="eqGradualism" tag="Gradualism" description="Tariff declines geometrically; ρ is calibrated so the participation constraint binds each period."
          purpose="Describes the optimal path of trade liberalization when commitment is limited — tariffs decline gradually rather than jumping to zero."
          intuition="With limited commitment, free trade cannot be achieved immediately. Instead, tariffs decline gradually, each period satisfying the participation constraint with equality. This 'gradualism' is the constrained-optimal path — faster liberalization would violate credibility constraints."
          notation="τ_t — tariff at time t; ρ — geometric decline rate; τ_0 — initial tariff; participation constraint — each period's commitment condition"
        />
        <EquationCard label="Constrained planner (26.3.26)" :latex="eqGradBell" tag="26.3.26" color="cyan" description="Bellman equation for the constrained-optimal trade reform path under limited commitment."
          purpose="The Bellman equation for the constrained-optimal trade reform path — the planner maximizes welfare subject to period-by-period credibility constraints."
          intuition="This is the recursive formulation of the international cooperation problem. The planner maximizes the sum of both countries' welfare, subject to neither country wanting to deviate. The solution is the gradualism path — a sequence of tariff reductions that maintains credibility at each step."
          notation="W — joint welfare; τ_t — tariff; V^dev — value of deviating; β — discount factor; IC — incentive compatibility constraint"
        />
      </div>

      <div class="insight-box">
        <strong>Gradualism as credibility building:</strong> Just as Ch. 24's trigger strategies
        sustain cooperation by threatening punishment, gradualism in trade liberalisation manages
        credibility by never asking for a reform large enough to be worth reneging on.
        Each period's tariff cut τ_t → τ_{t+1} = ρ·τ_t is designed so V_free(τ_{t+1}) ≥ V_dev,
        with ρ calibrated to the tightest binding period. As the tariff falls, the no-deviation
        constraint relaxes — later cuts can be faster. This explains why WTO rounds proceed
        gradually rather than in one jump, even when immediate liberalisation would be optimal.
      </div>

      <div class="crosslink-card">
        <div class="crosslink-icon">→</div>
        <div>
          <strong>Ch. 24 APS:</strong> The credibility frontier β̲(κ) here maps to β̲(λ) in the
          Barro-Gordon model. Both use the B(W) operator logic: the set of sustainable tariff
          paths is the largest self-generating set under the no-deviation constraint.
        </div>
        <div class="crosslink-sep"></div>
        <div>
          <strong>Ch. 25 Chang:</strong> Gradual disinflation in Chang's monetary model has the
          same structure — the government cannot jump immediately to zero inflation (like commitment)
          but gradually reduces debasement h_t, with each step constrained by the credibility set Ω.
        </div>
      </div>
    </section>

  <EquationDrawer :chapter="26" />

  </div>
</template>

<style scoped>
.ch26-wrap { padding: 1rem 1.5rem; }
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

.stat-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 0.4rem; margin-top: 0.4rem; }
.stat-card {
  background: #181818; border: 1px solid #2a2a2a; border-radius: 6px;
  padding: 0.4rem 0.6rem; display: flex; flex-direction: column; gap: 0.1rem;
}
.stat-label { font-size: 0.72rem; color: #666; }
.stat-value { font-size: 0.88rem; font-weight: 700; font-variant-numeric: tabular-nums; }

.s2-controls {
  display: flex; flex-wrap: wrap; gap: 1rem; margin-bottom: 1rem;
}
.s2-controls > * { flex: 1 1 200px; }

.chart-label { font-size: 0.82rem; color: #888; margin: 0.6rem 0 0.2rem; text-align: center; }

.welfare-compare {
  display: flex; gap: 0.8rem; flex-wrap: wrap; margin: 0.8rem 0;
}
.welfare-card {
  flex: 1 1 180px; background: #181818; border: 1px solid #2a2a2a;
  border-radius: 8px; padding: 0.6rem 0.8rem; display: flex; flex-direction: column; gap: 0.2rem;
}
.wc-label { font-size: 0.76rem; color: #666; }
.wc-value { font-size: 1.1rem; font-weight: 700; font-variant-numeric: tabular-nums; }

.eq-row { display: flex; flex-wrap: wrap; gap: 0.6rem; margin: 0.8rem 0; }
.eq-grid { display: flex; flex-wrap: wrap; gap: 0.6rem; margin: 0.8rem 0; }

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