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
const kappa  = ref(1.0)    // κ: export gains per trading partner
const nCtry  = ref(2)      // N: number of countries (symmetry)

// ── Stylized symmetric N-country tariff game (this app's own illustration, ──
//    NOT the book's §26.3 two-country model with transfers e_S)
// Each country sets one non-discriminatory tariff τ_i. Stage payoff:
//   π_i(τ_i, τ_{-i}) = κ·Σ_{j≠i} (1 − τ_j)²  +  τ_i(2τ_N − τ_i)
//   first term:  export gains from each partner j, eroded by j's tariff
//   second term: terms-of-trade rent from own tariff, maximised at τ_i = τ_N
// Own tariff enters only the rent term → τ_N > 0 is a dominant strategy, so the
// static Nash equilibrium is the tariff war (τ_N, …, τ_N).
// Per-period payoffs (P = N − 1 partners):
//   u_free = κP                        everyone at τ = 0
//   u_dev  = κP + τ_N²                 i plays τ_N while the others stay at 0
//   u_war  = κP(1 − τ_N)² + τ_N²       everyone at τ_N (stage Nash)
// u_dev > u_free always; u_free > u_war ⇔ κP(2 − τ_N) > τ_N  (prisoner's dilemma).
// Grim trigger: V_free ≥ V_dev ⇔ β ≥ β̲ = (u_dev − u_free)/(u_dev − u_war)
//                                     = τ_N / [κ(N − 1)(2 − τ_N)]
// β̲ < 1 exactly when the PD condition holds; otherwise free trade is not
// Pareto-better than the war and β̲ is clamped to 1 (never sustained).
// N lowers β̲: each partner adds a stream of export gains the war destroys, while
// the one national tariff rent τ_N² does not grow with N.

const TAU_MAX = ref(0.5)   // τ_N: Nash (dominant-strategy) tariff, also the war tariff

const partners = computed(() => nCtry.value - 1)
const uFree     = computed(() => kappa.value * partners.value)
const uDeviation= computed(() => kappa.value * partners.value + TAU_MAX.value ** 2)
const uNash     = computed(() => kappa.value * partners.value * Math.pow(1 - TAU_MAX.value, 2) + TAU_MAX.value ** 2)

// Present values (for stats display)
const vFree = computed(() => uFree.value / (1 - beta1.value))
const vNash = computed(() => uNash.value / (1 - beta1.value))
const vDev  = computed(() => uDeviation.value + beta1.value * vNash.value)

const betaThresh = computed(() => betaThreshFn(kappa.value, TAU_MAX.value, nCtry.value))
const credible = computed(() => beta1.value >= betaThresh.value)

// ── Credibility frontier: β̲ as function of κ ─────────────────────────────────
const S1W = 360, S1H = 300
const mg1 = { top: 20, right: 20, bottom: 44, left: 56 }
const KAP_MAX = 3.0
const KAP_RANGE = d3.range(0.1, KAP_MAX + 0.01, 0.05)

// β̲(κ, τ_N, N) = (u_dev − u_free)/(u_dev − u_war) = τ_N / [κ(N−1)(2 − τ_N)], clamped to [0, 1]
function betaThreshFn(k: number, tau: number, n: number): number {
  const p = n - 1
  const uFr  = k * p
  const uDev = k * p + tau * tau
  const uWar = k * p * Math.pow(1 - tau, 2) + tau * tau
  const denom = uDev - uWar
  if (denom <= 1e-12) return 1
  return Math.max(0, Math.min(1, (uDev - uFr) / denom))
}

// For the credibility frontier we plot β̲(κ) for current τ_N and N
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
// Stylized illustration of the idea behind L&S §26.3.8, using the Section 1 stage
// game with two countries (N = 2). The inherited tariff τ_0 is the Nash tariff τ_N.
const beta2   = ref(0.80)
const rho     = ref(0.85)  // ρ: liberalisation speed of the gradual path τ_t = τ_N·ρ^t
const kappaG  = ref(1.0)
const tauInit = ref(0.5)   // τ_N: Nash (dominant-strategy) tariff = status-quo tariff

const SIM_G = 30      // periods plotted
const T_LONG = 2000   // horizon used to evaluate infinite-horizon continuation values

// Bilateral stage payoff from Section 1 (N = 2): π_i = κ(1 − τ_j)² + τ_i(2τ_N − τ_i)
function stagePayoff(tau_i: number, tau_j: number, k: number, tauN: number): number {
  return k * (1 - tau_j) ** 2 + tau_i * (2 * tauN - tau_i)
}
// Symmetric per-period payoff when both countries set τ: w(τ) = π(τ, τ)
function payoff(tau: number, k: number, tauN: number): number {
  return stagePayoff(tau, tau, k, tauN)
}

// Three regimes:
// 1. Immediate free trade: τ_t = 0 for all t ≥ 0
// 2. Gradual: τ_t = τ_N · ρ^t
// 3. No reform (Nash): τ_t = τ_N forever — the stage-game equilibrium
function gradualTau(t: number): number { return tauInit.value * Math.pow(rho.value, t) }

const tauPaths = computed(() => {
  const commitment = Array(SIM_G).fill(0)
  const gradual    = Array.from({ length: SIM_G }, (_, t) => gradualTau(t))
  const nash       = Array(SIM_G).fill(tauInit.value)
  return { commitment, gradual, nash }
})

// Welfare paths: per-period payoff w(τ_t) (both countries follow the path)
const welfarePaths = computed(() => {
  const k = kappaG.value, tN = tauInit.value
  const tp = tauPaths.value
  return {
    commitment: tp.commitment.map(t => payoff(t, k, tN)),
    gradual:    tp.gradual.map(t    => payoff(t, k, tN)),
    nash:       tp.nash.map(t       => payoff(t, k, tN))
  }
})

// ── No-deviation (grim-trigger) constraint along a symmetric path ────────────
// The best one-period deviation from τ_t is τ_N, gaining π(τ_N, τ_t) − π(τ_t, τ_t) = (τ_N − τ_t)².
// IC_t:  (τ_N − τ_t)² ≤ β [V_{t+1} − V_war],  V_t = Σ_s β^s w(τ_{t+s}),  V_war = w(τ_N)/(1 − β)
// Returns the first period whose IC fails, or −1 if the whole path is self-enforcing.
function firstICViolation(path: number[], b: number, k: number, tN: number): number {
  const n = path.length
  const V = new Array<number>(n + 1)
  V[n] = payoff(path[n - 1], k, tN) / (1 - b)   // tail: path has converged by T_LONG
  for (let t = n - 1; t >= 0; t--) V[t] = payoff(path[t], k, tN) + b * V[t + 1]
  const vWar = payoff(tN, k, tN) / (1 - b)
  for (let t = 0; t < n; t++) {
    if ((tN - path[t]) ** 2 > b * (V[t + 1] - vWar) + 1e-12) return t
  }
  return -1
}

// Immediate free trade is self-enforcing iff β ≥ β̲ = τ_N / [κ(2 − τ_N)] (Section 1 with N = 2)
const betaBarG = computed(() => betaThreshFn(kappaG.value, tauInit.value, 2))
const immediateSE = computed(() => beta2.value >= betaBarG.value)
const gradualViolation = computed(() => {
  const path = Array.from({ length: T_LONG }, (_, t) => gradualTau(t))
  return firstICViolation(path, beta2.value, kappaG.value, tauInit.value)
})
// Lowest self-enforcing stationary tariff: the IC at constant τ reduces to
//   (τ_N − τ)(1 − βκ) ≤ 2βκ(1 − τ_N)  ⇒  τ̂ = max{0, τ_N − 2βκ(1 − τ_N)/(1 − βκ)}  (τ̂ = 0 if βκ ≥ 1)
const tauHat = computed(() => {
  const b = beta2.value, k = kappaG.value, tN = tauInit.value
  if (b * k >= 1) return 0
  return Math.max(0, tN - 2 * b * k * (1 - tN) / (1 - b * k))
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
function fmtSigned(x: number): string { return (x >= 0 ? '+' : '') + x.toFixed(3) }

// Equations
const eqCredTrade  = 'V_{\\text{free}} \\ge V_{\\text{dev}} \\iff \\beta \\ge \\underline{\\beta} \\equiv \\frac{u_{\\text{dev}} - u_{\\text{free}}}{u_{\\text{dev}} - u_{\\text{war}}} = \\frac{\\tau_N}{\\kappa(N-1)(2-\\tau_N)}'
const eqVFree      = 'V_{\\text{free}} = \\frac{\\kappa(N-1)}{1-\\beta},\\quad V_{\\text{war}} = \\frac{\\kappa(N-1)(1-\\tau_N)^2 + \\tau_N^2}{1-\\beta},\\quad V_{\\text{dev}} = \\kappa(N-1) + \\tau_N^2 + \\beta V_{\\text{war}}'
const eqGradualism = '(\\tau_N - \\tau_t)^2 \\le \\beta\\,\\big[V_{t+1} - V_{\\text{war}}\\big],\\quad V_t = \\sum_{s \\ge 0} \\beta^s w(\\tau_{t+s}),\\quad w(\\tau) = \\kappa(1-\\tau)^2 + \\tau(2\\tau_N - \\tau)'
const eqPayoff     = '\\pi_i(\\tau_i, \\tau_{-i}) = \\kappa\\sum_{j\\neq i}(1-\\tau_j)^2 + \\tau_i(2\\tau_N - \\tau_i) \\quad\\Rightarrow\\quad \\arg\\max_{\\tau_i}\\pi_i = \\tau_N \\text{ (dominant)}'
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
      overview="Chapter 26 (Two Topics in International Trade) uses recursive contracts to handle incentive problems between countries. Section 26.2 studies Atkeson's model of international lending under both moral hazard (the lender cannot see the borrower's investment) and limited enforcement (the borrower can walk away to autarky). Section 26.3 studies Bond and Park's model of gradualism in trade policy: a large and a small country use tariffs and voluntary transfers, and promised values are managed so that both countries' participation constraints hold while tariffs are relaxed over time. As in chapters 19, 21 and 24, binding participation constraints are handled by adjusting continuation values."
      :keyIdeas="[
        'Atkeson (§26.2): a borrower invests in a risky technology and borrows from risk-neutral lenders who observe output but not investment or consumption, and who cannot force repayment. Complete markets would send resources to the borrower after bad output; the optimal contract with moral hazard and one-sided limited commitment can instead call for net repayments after the lowest output realizations, matching the capital outflows from distressed countries in the 1980s (§26.2.4).',
        'In Atkeson’s contract, continuation values move only through the repayment schedule d(Y) and a single state variable, the borrower’s resources. Both frictions are needed to get repayments in bad states.',
        'Bond and Park (§26.3): in a Ricardian two-country model, the large country L gains nothing from free trade and can improve its welfare with a positive Nash tariff t_L^N (26.3.11). The small country S gains from free trade, so it must compensate L with transfers e_S. In the repeated game, free trade with a time-invariant transfer is sustainable only if β exceeds β_c in (26.3.23).',
        'Gradualism (§26.3.8–26.3.10): when L’s initial promised value is below v_L* in (26.3.25), no time-invariant transfer works. The constrained-efficient contract (26.3.26) starts with a positive tariff and lowers it as L’s continuation value is raised. Because utility is transferable, the Pareto frontier has a flat stretch, and many tariff-and-transfer paths deliver the same values.',
      ]"
    />

    <!-- ══ Section 1: Recursive Tariff Game Credibility ════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Recursive Tariff Game: When Is Free Trade Credible?</h2>
      <p class="section-desc">
        <em>Stylized illustration, not the book's model.</em> L&amp;S §26.3 studies a large and a
        small country with asymmetric gains from trade, where transfers e<sub>S</sub> from the small
        to the large country are needed to sustain free trade (cards 26.3.11 and 26.3.23 below).
        This section instead uses a symmetric N-country prisoner's dilemma in the spirit of
        Bagwell-Staiger: each country's one-shot dominant tariff is τ<sub>N</sub> &gt; 0, yet mutual
        free trade beats the mutual tariff war. In the infinitely repeated game, free trade (τ = 0)
        is sustained by the grim-trigger threat of permanent war at τ<sub>N</sub>, and is credible
        exactly when β ≥ β̲ — the discount factor exceeds the threshold set by the trade gains κ,
        the number of partners N − 1 and the tariff rent. The structure is identical to
        Ch. 24 (APS): the "credibility zone" above the frontier sustains cooperation; below it,
        only the Nash equilibrium (trade war) is credible. Unlike goods-market models, the
        "punishment" here is mutual protectionism, not coinage collapse.
      </p>

      <div class="s1-layout">
        <div class="controls-col">
          <SliderControl label="\beta \text{ (discount)}" :min="0.50" :max="0.99" :step="0.01" v-model="beta1" />
          <SliderControl label="\kappa \text{ (trade gains)}" :min="0.1" :max="3.0" :step="0.1" v-model="kappa" />
          <SliderControl label="\tau_N \text{ (Nash tariff)}" :min="0.1" :max="0.8" :step="0.05" v-model="TAU_MAX" />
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
        <EquationCard
          label="Credibility threshold β̲"
          :latex="eqCredTrade"
          tag="Cred. condition"
          description="Minimum patience at which grim-trigger reversion to the tariff war sustains free trade in the app’s symmetric N-country tariff game."
          purpose="Gives the critical discount factor plotted as the frontier: above it, the threat of a permanent tariff war makes free trade self-enforcing."
          intuition="Comparing the present values on the next card, V_free ≥ V_dev rearranges to β(u_dev − u_war) ≥ u_dev − u_free: the one-period temptation τ_N² must be outweighed by the discounted per-period loss from the war. The ratio of per-period payoffs is therefore exactly the condition on present values, and it simplifies to τ_N/[κ(N − 1)(2 − τ_N)]. Larger trade gains κ or more partners N − 1 put more at stake in a war and lower β̲; a higher Nash tariff raises the temptation faster than the war loss, so β̲ rises. β̲ < 1 exactly when κ(N − 1)(2 − τ_N) > τ_N, the condition for the game to be a prisoner’s dilemma; otherwise the chart clamps β̲ at 1. The book’s counterpart for its asymmetric two-country model is β_c in (26.3.23)."
          notation="\beta — common discount factor; \underline{\beta} — critical discount factor (frontier in the chart); u_{\text{free}}, u_{\text{dev}}, u_{\text{war}} — per-period payoffs under free trade, a one-period deviation, and the tariff war; V_{\text{free}}, V_{\text{dev}} — present values of perpetual free trade and of deviating once then facing war; \kappa — export gains per trading partner; N — number of countries; \tau_N — Nash (war) tariff"
        />
        <EquationCard
          label="Present values"
          :latex="eqVFree"
          description="Discounted payoffs of perpetual free trade, the perpetual tariff war, and a one-time deviation followed by war — exactly the V_free, V_war and V_dev shown in the stat panel."
          purpose="Lists the three present values compared by the trigger-strategy argument."
          intuition="Free trade earns κ from each of the N − 1 partners forever. In the war every partner’s tariff τ_N cuts each export stream to κ(1 − τ_N)², while the country collects its own tariff rent τ_N². A deviator keeps the free-trade export gains for one period, adds the rent τ_N², and then lives with the war forever. Free trade is self-enforcing when V_free ≥ V_dev; a higher β weights the perpetual streams more heavily relative to the one-shot rent, which is why patience sustains cooperation."
          notation="V_{\text{free}} — value of perpetual free trade; V_{\text{war}} — value of a perpetual Nash tariff war; V_{\text{dev}} — value of deviating once and then facing war; \kappa — export gains per trading partner; N — number of countries; \tau_N — Nash (war) tariff; \beta — discount factor"
        />
        <EquationCard
          label="Per-period payoff"
          :latex="eqPayoff"
          description="Stage-game payoff of country i in the app’s symmetric N-country tariff game, from which u_free, u_dev and u_war are built."
          purpose="Specifies the one-shot game: a positive dominant tariff τ_N, yet a mutual tariff war that leaves everyone worse off than free trade — a prisoner’s dilemma."
          intuition="Partners’ tariffs erode i’s export gains κ(1 − τ_j)² on each of its N − 1 trading links; i’s own tariff only buys a terms-of-trade rent τ_i(2τ_N − τ_i), which peaks at τ_N. Because the own tariff never touches the first term, τ_N is a dominant strategy and the static Nash equilibrium is the war. Plugging in: u_free = κ(N − 1), u_dev = κ(N − 1) + τ_N², u_war = κ(N − 1)(1 − τ_N)² + τ_N². Mutual free trade beats the war when κ(N − 1)(2 − τ_N) > τ_N — the same role played by the book’s positive Nash tariff t_L^N in (26.3.11)."
          notation="\pi_i — per-period payoff to country i; \tau_i — own tariff; \tau_j — tariff of partner j; \tau_{-i} — partners’ tariffs; \kappa — export gains per trading partner; \tau_N — Nash (dominant-strategy) tariff"
        />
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
        the credibility zone (more to lose from war). More countries N expand it too:
        β̲ = τ<sub>N</sub>/[κ(N − 1)(2 − τ<sub>N</sub>)] falls toward 0 as N → ∞, because each extra
        partner adds another stream of export gains that a war would destroy, while the deviation
        rent from a single national tariff does not grow with N. (If the rent were earned
        partner by partner, N would cancel and β̲ would not depend on it; a free-rider problem
        that makes large blocs harder to hold together needs punishments that do not scale with
        N, which this game does not have.)
      </div>
    </section>

    <!-- ══ Section 2: Gradualism in Trade Liberalisation ══════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Gradualism in Trade Liberalisation: A Stylized Test</h2>
      <p class="section-desc">
        <em>Stylized illustration of the idea in L&amp;S §26.3.8, not the book's model.</em> Two
        symmetric countries play the Section 1 stage game (N = 2) and start from the Nash tariff
        τ<sub>N</sub>. Three symmetric paths are compared: immediate free trade, a gradual path
        τ<sub>t</sub> = τ<sub>N</sub>ρ<sup>t</sup> with a chosen speed ρ, and no reform (the
        stage Nash equilibrium τ<sub>N</sub> forever). Each period, either country can defect to
        its dominant tariff τ<sub>N</sub>, gaining (τ<sub>N</sub> − τ<sub>t</sub>)², and is then
        punished by a permanent war; a path is self-enforcing only if that gain never exceeds the
        discounted loss. The panel checks this for every period. In this symmetric game without
        transfers, gradualism buys no credibility: the gradual path is self-enforcing exactly
        when the immediate jump is (β ≥ β̲), because the last stretch near τ = 0 faces the same
        test as the jump. When β &lt; β̲ the best self-enforcing outcome is a permanent partial
        cut to τ̂. In the book, gradualism comes from asymmetry: when the large country's initial
        promised value is below v<sub>L</sub>* (26.3.25), its participation constraint binds and
        the optimal contract lowers t<sub>L</sub> step by step as its continuation value is raised.
      </p>

      <div class="s2-controls">
        <SliderControl label="\beta \text{ (discount)}" :min="0.50" :max="0.99" :step="0.01" v-model="beta2" />
        <SliderControl label="\rho \text{ (liberal. speed)}" :min="0.5" :max="0.99" :step="0.01" v-model="rho" />
        <SliderControl label="\kappa \text{ (trade gains)}" :min="0.1" :max="3.0" :step="0.1" v-model="kappaG" />
        <SliderControl label="\tau_N \text{ (Nash = initial tariff)}" :min="0.1" :max="0.8" :step="0.05" v-model="tauInit" />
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
        <text x="364" y="34" fill="#aaa" font-size="10">Immediate free trade</text>
        <line x1="340" y1="44" x2="360" y2="44" :stroke="colors.accent" stroke-width="2.5" />
        <text x="364" y="48" fill="#aaa" font-size="10">Gradual τ_N·ρ^t</text>
        <line x1="340" y1="58" x2="360" y2="58" :stroke="colors.magenta" stroke-width="1.5" stroke-dasharray="5,4" />
        <text x="364" y="62" fill="#aaa" font-size="10">No reform (Nash τ_N)</text>
      </svg>

      <!-- Cumulative welfare chart -->
      <p class="chart-label">Cumulative discounted welfare Σβ^t w(τ_t), per country</p>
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
          <span class="wc-value" :style="{color: colors.accent}">{{ fmtSigned(welfareGainGradual) }}</span>
        </div>
        <div class="welfare-card">
          <span class="wc-label">Welfare gain: Immediate vs Nash</span>
          <span class="wc-value" :style="{color: colors.green}">{{ fmtSigned(welfareGainCommitment) }}</span>
        </div>
        <div class="welfare-card">
          <span class="wc-label">Cost of going gradually</span>
          <span class="wc-value" :style="{color: colors.yellow}">{{ fmtSigned(welfareGainCommitment - welfareGainGradual) }}</span>
        </div>
        <div class="welfare-card">
          <span class="wc-label">Immediate free trade self-enforcing? (β̲ = {{ betaBarG.toFixed(3) }})</span>
          <span class="wc-value" :style="{color: immediateSE ? colors.green : colors.magenta}">{{ immediateSE ? 'Yes' : 'No' }}</span>
        </div>
        <div class="welfare-card">
          <span class="wc-label">Gradual path self-enforcing?</span>
          <span class="wc-value" :style="{color: gradualViolation < 0 ? colors.green : colors.magenta}">
            {{ gradualViolation < 0 ? 'Yes' : `No — fails at t = ${gradualViolation}` }}
          </span>
        </div>
        <div class="welfare-card">
          <span class="wc-label">Lowest self-enforcing constant tariff τ̂</span>
          <span class="wc-value" :style="{color: colors.cyan}">{{ tauHat.toFixed(3) }}</span>
        </div>
      </div>

      <div class="eq-grid">
        <EquationCard label="No-deviation constraint (app's game)" :latex="eqGradualism" tag="Gradualism"
          description="Period-t incentive constraint for a symmetric tariff path τ_t in the two-country version of the Section 1 game, checked for every period in the panel above."
          purpose="Decides whether a liberalisation path is self-enforcing under grim-trigger reversion to the Nash tariff war."
          intuition="Against a partner who sticks to τ_t, the best one-period deviation is the dominant tariff τ_N, which gains π(τ_N, τ_t) − π(τ_t, τ_t) = (τ_N − τ_t)²; the cost is losing the path’s continuation value V_{t+1} for the war value V_war. The temptation grows as the tariff falls, so the binding test is near free trade, where it reduces to β ≥ β̲ = τ_N/[κ(2 − τ_N)]. That is why a geometric path τ_N ρ^t passes exactly when the immediate jump does. For a constant tariff the constraint becomes (τ_N − τ)(1 − βκ) ≤ 2βκ(1 − τ_N), giving the lowest self-enforcing tariff τ̂ = max{0, τ_N − 2βκ(1 − τ_N)/(1 − βκ)} shown in the panel."
          notation="\tau_t — tariff in period t (both countries); \tau_N — Nash (dominant-strategy) tariff and starting tariff; w(\tau) — per-period payoff when both countries set \tau; V_t — present value of the path from t on; V_{\text{war}} — value of the permanent tariff war, w(\tau_N)/(1 − \beta); \kappa — export gains from the partner; \beta — discount factor"
        />
        <EquationCard label="Constrained planner (26.3.26)" :latex="eqGradBell" tag="26.3.26" color="cyan" description="The book’s Bellman equation for the constrained-efficient trade policy between a large country L and a small country S."
          purpose="Finds the highest value for the small country S consistent with a promised value v_L to the large country L and both countries’ participation constraints (26.3.27a–c)."
          intuition="The planner chooses L’s tariff t_L, a transfer e_S from S to L, and L’s promised continuation value y, subject to promise keeping (26.3.27a) and to neither country preferring a one-shot Nash deviation followed by Nash reversion (26.3.27b–c). For initial promised values v_L below v_L* in (26.3.25), no time-invariant transfer works: L’s participation constraint binds, and the optimal contract raises L’s continuation value over time while lowering t_L, in the manner of Thomas and Worrall (1988) and Kocherlakota (1996a). That backloading is the source of gradualism in Bond and Park’s analysis."
          notation="P(v_L) — maximal value for country S given promised value v_L to country L; t_L — tariff of the large country; e_S — transfer from S to L; y — L’s promised continuation value next period; u_S, u_L — one-period payoffs of S and L; \beta — discount factor"
        />
      </div>

      <div class="insight-box">
        <strong>Why gradualism needs asymmetry:</strong> In the symmetric game above, the hardest
        period to hold together is the one closest to free trade, so slowing the approach does not
        relax any constraint. It only delays the gains, which is the yellow "cost of going
        gradually". In L&amp;S §26.3 the countries differ: the large country gives up a positive
        Nash-tariff payoff under free trade, so it must be compensated with transfers. When its
        promised value starts low, the constrained-efficient contract keeps its tariff positive at
        first and lowers it as that promised value rises, so liberalisation is gradual.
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