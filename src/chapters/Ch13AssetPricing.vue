<script setup lang="ts">
/**
 * Chapter 13: Asset Pricing Theory
 * Visualizations:
 *   1. Lucas Tree — price-dividend ratio f(s) solved via linear system on 2-state Markov growth (flagship)
 *   2. Yield Curve Builder — term structure from SDF, normal/inverted shapes
 */

import { ref, computed } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import { colors } from '@/theme/anthropic'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'

// ═══════════════════════════════════════════════════════════════
// SHARED: 2-STATE MARKOV DIVIDEND GROWTH
// ═══════════════════════════════════════════════════════════════

const beta   = ref(0.96)
const sigma  = ref(2.0)
const g_hi   = ref(1.04)   // gross growth rate in boom
const g_lo   = ref(0.98)   // gross growth rate in recession
const p_gg   = ref(0.85)   // prob(boom | boom)
const p_bb   = ref(0.80)   // prob(rec  | rec)

// Transition matrix P[s][s'] where s: 0=boom, 1=rec
const P = computed(() => [
  [p_gg.value,       1 - p_gg.value],
  [1 - p_bb.value,   p_bb.value    ],
])

// Stochastic discount factor element: M[s][s'] = β * P[s][s'] * g(s')^{-σ}
// f(s) = P/D ratio satisfies: f = M*(1+f)  →  (I-M)*f = M*1
// Solve 2×2 linear system analytically
const ltResult = computed(() => {
  const b = beta.value, s = sigma.value
  const G = [g_hi.value, g_lo.value]
  const Pv = P.value

  // M[i][j] = b * P[i][j] * G[j]^{-s}
  const M = Pv.map(row =>
    row.map((pij, j) => b * pij * Math.pow(G[j], -s))
  )

  // RHS: r[i] = sum_j M[i][j]  (M*ones)
  const rhs = M.map(row => row[0] + row[1])

  // (I-M)*f = rhs: solve 2×2
  // [1-M00, -M01] [f0]   [r0]
  // [-M10, 1-M11] [f1] = [r1]
  const a00 = 1 - M[0][0], a01 = -M[0][1]
  const a10 = -M[1][0],    a11 = 1 - M[1][1]
  const det = a00 * a11 - a01 * a10

  if (Math.abs(det) < 1e-12) return { f: [20, 20], M, G }

  const f0 = (rhs[0] * a11 - rhs[1] * a01) / det
  const f1 = (rhs[1] * a00 - rhs[0] * a10) / det

  return { f: [f0, f1], M, G }
})

const fBoom = computed(() => Math.max(0, ltResult.value.f[0]))
const fRec  = computed(() => Math.max(0, ltResult.value.f[1]))

// Expected return R(s) = (1 + f(s')) * g(s') / f(s), averaged over s'
const retBoom = computed(() => {
  const f = ltResult.value.f
  const G = ltResult.value.G
  const Pv = P.value
  return Pv[0][0] * G[0] * (1 + f[0]) / fBoom.value
       + Pv[0][1] * G[1] * (1 + f[1]) / fBoom.value
})
const retRec = computed(() => {
  const f = ltResult.value.f
  const G = ltResult.value.G
  const Pv = P.value
  return Pv[1][0] * G[0] * (1 + f[0]) / fRec.value
       + Pv[1][1] * G[1] * (1 + f[1]) / fRec.value
})

// Risk-free rate in each state: R_f(s) = 1 / Σ_{s'} M[s][s']
const rfBoom = computed(() => 1 / (ltResult.value.M[0][0] + ltResult.value.M[0][1]))
const rfRec  = computed(() => 1 / (ltResult.value.M[1][0] + ltResult.value.M[1][1]))

// Equity premium
const epBoom = computed(() => retBoom.value - rfBoom.value)
const epRec  = computed(() => retRec.value  - rfRec.value)

// ─── Sensitivity: P/D ratio vs σ ───────────────────────────────
const sigmaRange = computed(() => {
  const pts: Array<[number, number]> = []
  for (let i = 0; i <= 60; i++) {
    const sig = 0.2 + i * (5.0 / 60)
    const G = [g_hi.value, g_lo.value]
    const Pv = P.value
    const b = beta.value
    const M = Pv.map(row => row.map((pij, j) => b * pij * Math.pow(G[j], -sig)))
    const rhs = M.map(row => row[0] + row[1])
    const a00 = 1-M[0][0], a01 = -M[0][1], a10 = -M[1][0], a11 = 1-M[1][1]
    const det = a00*a11 - a01*a10
    if (Math.abs(det) < 1e-10) continue
    const f0 = (rhs[0]*a11 - rhs[1]*a01) / det
    pts.push([sig, Math.max(0, f0)])
  }
  return pts
})

// SVG for P/D vs σ chart
const pd1W = 360, pd1H = 240
const pd1Margin = { top: 8, right: 12, bottom: 36, left: 50 }
const pd1IW = pd1W - pd1Margin.left - pd1Margin.right
const pd1IH = pd1H - pd1Margin.top  - pd1Margin.bottom

const pd1XSc = computed(() => d3.scaleLinear().domain([0.2, 5.0]).range([0, pd1IW]))
const pd1YSc = computed(() => {
  const vals = sigmaRange.value.map(p => p[1])
  const hi = Math.min(d3.max(vals) ?? 50, 200)
  return d3.scaleLinear().domain([0, hi * 1.05]).range([pd1IH, 0])
})
const lineGen = d3.line<[number, number]>()
const pdPath = computed(() =>
  lineGen.x(p => pd1XSc.value(p[0])).y(p => pd1YSc.value(p[1]))(sigmaRange.value) ?? ''
)
const pd1XTicks = computed(() => pd1XSc.value.ticks(5))
const pd1YTicks = computed(() => pd1YSc.value.ticks(4))

// ═══════════════════════════════════════════════════════════════
// SECTION 2: YIELD CURVE
// ═══════════════════════════════════════════════════════════════

const MAX_MATURITY = 30

// q_n(s) = β^n * [M^n * 1](s)   where M[i][j] = P[i][j] * g(j)^{-σ}
// yield y_n(s) = -log(q_n(s)) / n

function mat2Mult(A: number[][], B: number[][]): number[][] {
  return [
    [A[0][0]*B[0][0] + A[0][1]*B[1][0], A[0][0]*B[0][1] + A[0][1]*B[1][1]],
    [A[1][0]*B[0][0] + A[1][1]*B[1][0], A[1][0]*B[0][1] + A[1][1]*B[1][1]],
  ]
}

const yieldCurves = computed(() => {
  const b = beta.value, s = sigma.value
  const G = [g_hi.value, g_lo.value]
  const Pv = P.value

  // M_base[i][j] = P[i][j] * G[j]^{-s}  (without β, applied separately)
  const M0: number[][] = Pv.map(row => row.map((pij, j) => pij * Math.pow(G[j], -s)))

  let Mn = [[1, 0], [0, 1]] as number[][]  // M^0 = I
  const boomYields: number[] = []
  const recYields:  number[] = []

  for (let n = 1; n <= MAX_MATURITY; n++) {
    Mn = mat2Mult(Mn, M0)
    const qBoom = Math.pow(b, n) * (Mn[0][0] + Mn[0][1])  // M^n * ones, boom row
    const qRec  = Math.pow(b, n) * (Mn[1][0] + Mn[1][1])  // rec row
    boomYields.push(qBoom > 1e-12 ? -Math.log(qBoom) / n : NaN)
    recYields.push(qRec  > 1e-12 ? -Math.log(qRec)  / n : NaN)
  }

  return { boom: boomYields, rec: recYields }
})

const ycW = 440, ycH = 260
const ycMargin = { top: 8, right: 12, bottom: 36, left: 54 }
const ycIW = ycW - ycMargin.left - ycMargin.right
const ycIH = ycH - ycMargin.top  - ycMargin.bottom

const ycXSc = computed(() => d3.scaleLinear().domain([1, MAX_MATURITY]).range([0, ycIW]))
const ycYSc = computed(() => {
  const allY = [...yieldCurves.value.boom, ...yieldCurves.value.rec].filter(isFinite)
  const lo = d3.min(allY) ?? 0
  const hi = d3.max(allY) ?? 0.1
  return d3.scaleLinear()
    .domain([Math.min(lo, 0) - 0.003, hi + 0.005])
    .range([ycIH, 0])
})

function ycPath(arr: number[]): string {
  const pts = arr.map((y, i) => [i + 1, y] as [number, number]).filter(p => isFinite(p[1]))
  return lineGen.x(p => ycXSc.value(p[0])).y(p => ycYSc.value(p[1]))(pts) ?? ''
}

const ycXTicks = computed(() => ycXSc.value.ticks(6))
const ycYTicks = computed(() => ycYSc.value.ticks(5))
</script>

<template>
  <div class="chapter-page">
    <header class="ch-header">
      <div class="ch-num mono">Chapter 13</div>
      <h1 class="ch-title">Asset Pricing Theory</h1>
      <p class="ch-subtitle">Lucas tree, stochastic discount factor, CCAPM, term structure</p>
    </header>

    <ChapterIntro
      overview="Chapter 13 develops the theory of asset prices in dynamic equilibrium. The core insight is that asset prices are determined by the stochastic discount factor (SDF), which equals the representative agent's intertemporal marginal rate of substitution. The equity premium puzzle and risk-free rate puzzle show that standard preferences cannot match observed excess returns."
      :keyIdeas="[
        'The fundamental pricing equation: p_t = E_t[m_{t+1} R_{t+1}] where m_{t+1} = β u\'(c_{t+1})/u\'(c_t) is the SDF. Every asset must satisfy this equation — it is the cornerstone of modern asset pricing.',
        'The equity premium puzzle (Mehra-Prescott 1985): US stocks have historically returned ~6% more than T-bills. Matching this in a consumption-based model requires risk aversion γ ≈ 50 — implausibly large. The puzzle is that consumption growth is too smooth relative to equity returns.',
        'The risk-free rate puzzle: high γ implies a high precautionary saving motive, driving the risk-free rate down — sometimes to negative values. Models that solve the equity premium puzzle often create an implausibly low risk-free rate.',
        'Proposed solutions: habit formation (Campell-Cochrane), Epstein-Zin preferences (separate risk aversion from EIS), rare disasters (Barro), long-run risk (Bansal-Yaron). Each adds a mechanism to make the SDF more volatile.'
      ]"
    />

    <!-- SECTION 1: LUCAS TREE -->
    <section class="section">
      <h2 class="section-title">
        Lucas Tree: Price-Dividend Ratio
        <span class="section-badge">FLAGSHIP VISUALIZATION</span>
      </h2>
      <p class="section-desc">
        The Lucas (1978) tree model prices a claim to the aggregate dividend stream.
        With 2-state Markov dividend growth, the price-dividend ratio f(s) satisfies a
        linear fixed-point equation solved analytically. The equity premium arises because
        stocks pay high dividends precisely when the SDF (marginal utility) is low.
      </p>

      <div class="eq-row">
        <EquationCard
          latex="f(s) = \beta \sum_{s'} \Pi(s,s')\, g(s')^{1-\sigma}\, [1 + f(s')]"
          label="P/D fixed point"
          description="f(s) = P(s)/D — closed-form solution via 2×2 linear system"
          purpose="Defines the price-dividend ratio f(s) as the solution to a recursive equation across aggregate states."
          intuition="The P/D ratio is a fixed point: it depends on tomorrow's P/D ratio (via [1+f(s')]) but tomorrow's P/D depends on the day after, and so on. The only non-explosive solution is the fixed point f(s) = (I - βΠG)^{-1}βΠG·1 where G is the dividend growth matrix."
          notation="f(s) — price-dividend ratio in state s; β — discount factor; Π(s,s') — transition probability; g(s') — gross dividend growth in state s'; σ — risk aversion"
        />
        <EquationCard
          latex="m_{t+1}(s,s') = \beta \left(\frac{D_{t+1}}{D_t}\right)^{-\sigma} = \beta\, g(s')^{-\sigma}"
          label="Stochastic discount factor"
          :color="colors.cyan"
          :highlight="true"
          purpose="Defines the SDF for a CRRA agent as discounted relative consumption growth raised to -σ."
          intuition="The SDF is high when consumption growth is low (bad times) — exactly when you most want insurance. A large σ makes the SDF very volatile, which is needed to explain the large observed equity premium but creates the risk-free rate puzzle."
          notation="m_{t+1} — stochastic discount factor; β — discount factor; g(s') = D_{t+1}/D_t — gross dividend/consumption growth; σ — risk aversion (CRRA)"
        />
        <EquationCard
          latex="E_s[m \cdot R] = 1 \quad \Rightarrow \quad R_f(s) = 1\big/\!\sum_{s'} m(s,s')"
          label="Euler equation"
          :color="colors.yellow"
          purpose="The no-arbitrage condition: for any asset, expected discounted returns equal 1; the risk-free rate inverts the expected SDF."
          intuition="This holds for every asset in equilibrium. For the risk-free asset, there is no risk so E[m] pins down R_f directly: R_f = 1/E[m]. Higher risk aversion (larger σ, more volatile m) lowers R_f — the risk-free rate puzzle."
          notation="m — stochastic discount factor; R — gross return; R_f(s) — risk-free rate in state s; s' — next period's state"
        />
      </div>

      <div class="slider-grid">
        <SliderControl v-model="beta"  :min="0.88" :max="0.99" :step="0.005" label="\beta" />
        <SliderControl v-model="sigma" :min="0.5"  :max="10.0" :step="0.1"   label="\sigma" />
        <SliderControl v-model="g_hi"  :min="1.00" :max="1.08" :step="0.002" label="g_{\text{hi}} \text{ (boom growth)}" />
        <SliderControl v-model="g_lo"  :min="0.92" :max="1.00" :step="0.002" label="g_{\text{lo}} \text{ (rec. growth)}" />
        <SliderControl v-model="p_gg"  :min="0.50" :max="0.99" :step="0.01"  label="p_{gg} \text{ (boom persist.)}" />
        <SliderControl v-model="p_bb"  :min="0.50" :max="0.99" :step="0.01"  label="p_{bb} \text{ (rec. persist.)}" />
      </div>

      <!-- Stat cards + P/D vs σ chart side by side -->
      <div class="chart-row">
        <div class="stats-grid">
          <div class="stat-card">
            <div class="stat-label">P/D (boom)</div>
            <div class="stat-val" :style="{ color: colors.cyan }">{{ fBoom.toFixed(2) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">P/D (recession)</div>
            <div class="stat-val" :style="{ color: colors.accent }">{{ fRec.toFixed(2) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">E[R_equity | boom]</div>
            <div class="stat-val" :style="{ color: colors.cyan }">{{ ((retBoom-1)*100).toFixed(2) }}%</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">E[R_equity | rec]</div>
            <div class="stat-val" :style="{ color: colors.accent }">{{ ((retRec-1)*100).toFixed(2) }}%</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">R_f (boom)</div>
            <div class="stat-val">{{ ((rfBoom-1)*100).toFixed(2) }}%</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">R_f (recession)</div>
            <div class="stat-val">{{ ((rfRec-1)*100).toFixed(2) }}%</div>
          </div>
          <div class="stat-card highlight-card">
            <div class="stat-label">Equity premium | boom</div>
            <div class="stat-val" :style="{ color: colors.yellow }">{{ (epBoom*100).toFixed(2) }}%</div>
          </div>
          <div class="stat-card highlight-card">
            <div class="stat-label">Equity premium | rec</div>
            <div class="stat-val" :style="{ color: colors.yellow }">{{ (epRec*100).toFixed(2) }}%</div>
          </div>
        </div>

        <!-- P/D ratio vs σ sensitivity chart -->
        <div class="chart-panel">
          <div class="chart-title">P/D (boom) vs σ — sensitivity to risk aversion</div>
          <svg viewBox="0 0 360 240" style="width:100%; height:auto">
            <g :transform="`translate(${pd1Margin.left},${pd1Margin.top})`">
              <line v-for="t in pd1XTicks" :key="`pxg-${t}`"
                :x1="pd1XSc(t)" :x2="pd1XSc(t)" :y1="0" :y2="pd1IH"
                stroke="var(--border)" stroke-width="1" />
              <line v-for="t in pd1YTicks" :key="`pyg-${t}`"
                :x1="0" :x2="pd1IW" :y1="pd1YSc(t)" :y2="pd1YSc(t)"
                stroke="var(--border)" stroke-width="1" />

              <path :d="pdPath" fill="none" :stroke="colors.cyan" stroke-width="2.5" />

              <!-- Current σ marker -->
              <line :x1="pd1XSc(sigma)" :x2="pd1XSc(sigma)" :y1="0" :y2="pd1IH"
                :stroke="colors.accent" stroke-width="1.5" stroke-dasharray="4,3" />
              <circle
                :cx="pd1XSc(sigma)"
                :cy="pd1YSc(fBoom)"
                r="5" :fill="colors.accent" stroke="var(--bg)" stroke-width="1.5" />

              <g :transform="`translate(0,${pd1IH})`">
                <line :x1="0" :x2="pd1IW" stroke="var(--border)" />
                <text v-for="t in pd1XTicks" :key="`pxt-${t}`"
                  :x="pd1XSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
                <text :x="pd1IW/2" y="30" text-anchor="middle" font-size="10" fill="var(--muted)">σ (risk aversion)</text>
              </g>
              <g>
                <line :x1="0" :x2="0" :y1="0" :y2="pd1IH" stroke="var(--border)" />
                <text v-for="t in pd1YTicks" :key="`pyt-${t}`"
                  x="-6" :y="pd1YSc(t)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t.toFixed(0) }}</text>
                <text x="-40" :y="pd1IH/2" text-anchor="middle" font-size="10" fill="var(--muted)"
                  :transform="`rotate(-90,-40,${pd1IH/2})`">P/D ratio</text>
              </g>
            </g>
          </svg>
          <p class="chart-note">
            Higher σ → lower P/D: agents demand higher returns as compensation for consumption
            risk, driving down prices. The dot marks current σ.
          </p>
        </div>
      </div>
    </section>

    <!-- SECTION 2: YIELD CURVE -->
    <section class="section">
      <h2 class="section-title">Term Structure of Interest Rates</h2>
      <p class="section-desc">
        Zero-coupon bond prices q_n(s) = β^n · [M^n · 1](s) where M[i,j] = Π(i,j)·g(j)^{−σ}.
        The shape of the yield curve depends on the sign of consumption growth autocorrelation
        versus risk aversion. Adjust σ and persistence to generate normal, flat, or inverted curves.
      </p>

      <EquationCard
        latex="y_n(s) = -\frac{1}{n}\log q_n(s) = -\frac{1}{n}\log\!\left(\beta^n \cdot [M^n\mathbf{1}]_s\right)"
        label="Zero-coupon yield"
        :highlight="true"
        description="Normal curve: long yields > short yields. Inverted: high σ + persistent bad state."
        purpose="The annualized yield on a bond paying 1 unit in n periods: computed from the n-period SDF product."
        intuition="Long yields are geometric averages of expected future short rates plus a term premium. In the Lucas model, the term structure is driven entirely by consumption dynamics — recession fears (high m) raise long yields as investors demand compensation for duration risk."
        notation="y_n(s) — n-period zero-coupon yield in state s; q_n(s) — n-period bond price; β — discount factor; M^n — n-th power of SDF transition matrix"
      />

      <div class="eq-grid">
        <EquationCard
          latex="Q_j(s_j \mid s) = \beta^j \frac{u'(s_j)}{u'(s)} f^j(s_j, s)"
          label="13.9.1 — State-contingent price"
          tag="13.9.1"
          description="j-step Arrow-Debreu price: β^j times MRS times j-step transition density"
          :color="colors.cyan"
          purpose="Prices Arrow-Debreu securities as the product of discounting, probability, and the ratio of marginal utilities."
          intuition="Q_j(s_j|s) is the price today of one unit of consumption in state s_j at time j. It equals the SDF accumulated over j periods times the probability of reaching s_j — reflecting both time preference and state-contingent risk."
          notation="Q_j — Arrow-Debreu price for date j, state s_j; β — discount factor; u' — marginal utility; f^j — j-period transition probability"
        />
        <EquationCard
          latex="R_{jt}^{-1} = \beta^j E_t \left[ \frac{u'(s_{t+j})}{u'(s_t)} \right]"
          label="13.8.7 — j-period bond price"
          tag="13.8.7"
          description="Recursive Euler equation for zero-coupon bond of maturity j"
          :color="colors.yellow"
          purpose="Prices a sure claim to one unit of consumption j periods ahead, generalizing the one- and two-period bond Euler equations (13.8.5)–(13.8.6) by the law of iterated expectations."
          intuition="A j-period bond is just the j-step stochastic discount factor averaged over future states. If marginal utility is expected to be high at t+j (bad times, low endowment), the bond is valuable and its yield is low. Because the state is Markov, the price depends only on s_t, so the yield curve shifts between boom and recession — exactly what the chart plots for each maturity."
          notation="R_{jt}^{-1} — time-t price of a zero-coupon bond paying 1 at t+j; R_{jt} — gross j-period risk-free return; \beta^j — j-period discount factor; u'(s_{t+j}) — marginal utility of consumption (= dividend) at t+j; E_t — expectation conditional on time-t information; j — maturity"
        />
        <EquationCard
          latex="p_t = E_t \sum_{j=1}^{\infty} \beta^j \frac{u'(y_{t+j})}{u'(y_t)} y_{t+j}"
          label="13.6.2 — Fundamental value"
          tag="13.6.2"
          description="Stock price equals present value of discounted marginal-utility-weighted dividends (no bubble)"
          :color="colors.magenta"
          purpose="Solves the Lucas tree Euler equation forward, imposing c_t = y_t and ruling out bubbles, to express the equilibrium tree price as the present value of future dividends."
          intuition="Each future dividend is discounted by the stochastic discount factor β^j u'(y_{t+j})/u'(y_t), not a constant interest rate. Dividends that arrive in states of scarcity (high marginal utility) are worth more, so assets that pay off in bad times command higher prices. Raising risk aversion σ makes marginal utility move more with y, which is why the P/D ratio in the chart is sensitive to σ."
          notation="p_t — ex-dividend price of the tree at t; y_{t+j} — dividend (= endowment = consumption) at t+j; \beta^j — j-period discount factor; u'(y) — marginal utility; E_t — conditional expectation at t"
        />
        <EquationCard
          latex="p_t = \frac{\beta}{1-\beta} y_t"
          label="13.7.1 — Log utility P/D"
          tag="13.7.1"
          description="With log utility, P/D ratio is constant: p_t/y_t = β/(1−β)"
          purpose="Closed-form special case of (13.6.2) under u(c) = ln c, giving the Lucas tree price as a simple function of the current dividend."
          intuition="With log utility u'(y) = 1/y, so each term u'(y_{t+j}) y_{t+j}/u'(y_t) collapses to y_t: the higher future dividend is exactly offset by its lower marginal utility. Income and substitution effects cancel, so neither the dividend process nor uncertainty matters and P/D = β/(1−β). Setting σ = 1 in the chart recovers this flat benchmark; σ ≠ 1 breaks the cancellation."
          notation="p_t — tree price at t; y_t — current dividend; \beta — discount factor"
        />
        <EquationCard
          latex="\tilde{\pi}(s_{t+1} \mid s_t) = R_t \beta \frac{u'[c_{t+1}]}{u'[c_t]} \pi(s_{t+1} \mid s_t)"
          label="13.4.5a — Risk-neutral (twisted) probability"
          tag="13.4.5a"
          description="Equivalent martingale measure: risk-adjusted transition density under which discounted prices are martingales"
          :color="colors.cyan"
          purpose="Constructs a 'risk-neutral' transition density by multiplying true probabilities by a likelihood ratio built from the stochastic discount factor, so that assets can be priced by discounting at the risk-free rate."
          intuition="Because R_t^{-1} = β E_t[u'(c_{t+1})/u'(c_t)], the factor R_t β u'(c_{t+1})/u'(c_t) has conditional mean one and is a likelihood ratio, so the twisted density still sums to one. It shifts probability toward states with high marginal utility (bad states), absorbing risk aversion into the probabilities. Since u' > 0, π and π̃ agree on which events are possible — hence 'equivalent'."
          notation="\tilde{\pi}(s_{t+1} \mid s_t) — twisted (risk-neutral) transition density; \pi(s_{t+1} \mid s_t) — true transition density; R_t — one-period gross risk-free return; \beta — discount factor; u'[c_t] — marginal utility of consumption at t; s_t — Markov state"
        />
        <EquationCard
          latex="v = (I - \beta P)^{-1} \alpha"
          label="13.7.3 — Finite-state pricing"
          tag="13.7.3"
          description="Solve for MU-weighted prices in n-state Markov endowment economy via matrix inversion"
          :color="colors.yellow"
          purpose="Solves the Mehra-Prescott finite-state Euler equation v = α + βPv in one linear step, giving marginal-utility-weighted tree prices in every Markov state."
          intuition="Writing v_k = p(σ_k)u'(σ_k) turns the nonlinear Euler equation (13.7.2) into a linear system. Since β < 1 and P is stochastic, I − βP is invertible and v = (I + βP + β²P² + …)α: today's value sums the expected discounted payoffs over every future horizon. Prices are recovered as p_k = v_k/u'(σ_k); this is the computation behind the boom/recession P/D ratios in the chart."
          notation="v — n×1 vector with v_k = p(σ_k) u'(σ_k); \alpha — n×1 vector with α_k = β Σ_l σ_l u'(σ_l) P_{kl}; P — n×n Markov transition matrix of dividends; I — identity matrix; \beta — discount factor"
        />
      </div>

      <div class="chart-panel" style="align-self:flex-start">
        <div class="chart-title">Yield curve y_n(s) — maturity 1 to {{ MAX_MATURITY }} periods</div>
        <svg viewBox="0 0 440 260" style="width:100%; height:auto">
          <g :transform="`translate(${ycMargin.left},${ycMargin.top})`">
            <line v-for="t in ycXTicks" :key="`ycxg-${t}`"
              :x1="ycXSc(t)" :x2="ycXSc(t)" :y1="0" :y2="ycIH"
              stroke="var(--border)" stroke-width="1" />
            <line v-for="t in ycYTicks" :key="`ycyg-${t}`"
              :x1="0" :x2="ycIW" :y1="ycYSc(t)" :y2="ycYSc(t)"
              stroke="var(--border)" stroke-width="1" />

            <!-- Boom yield curve -->
            <path :d="ycPath(yieldCurves.boom)"
              fill="none" :stroke="colors.cyan" stroke-width="2.5" />
            <!-- Recession yield curve -->
            <path :d="ycPath(yieldCurves.rec)"
              fill="none" :stroke="colors.accent" stroke-width="2.5" />

            <!-- Current short rate dots -->
            <circle v-if="isFinite(yieldCurves.boom[0])"
              :cx="ycXSc(1)" :cy="ycYSc(yieldCurves.boom[0])"
              r="4" :fill="colors.cyan" stroke="var(--bg)" stroke-width="1.5" />
            <circle v-if="isFinite(yieldCurves.rec[0])"
              :cx="ycXSc(1)" :cy="ycYSc(yieldCurves.rec[0])"
              r="4" :fill="colors.accent" stroke="var(--bg)" stroke-width="1.5" />

            <g :transform="`translate(0,${ycIH})`">
              <line :x1="0" :x2="ycIW" stroke="var(--border)" />
              <text v-for="t in ycXTicks" :key="`ycxt-${t}`"
                :x="ycXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t }}</text>
              <text :x="ycIW/2" y="30" text-anchor="middle" font-size="10" fill="var(--muted)">maturity n (periods)</text>
            </g>
            <g>
              <line :x1="0" :x2="0" :y1="0" :y2="ycIH" stroke="var(--border)" />
              <text v-for="t in ycYTicks" :key="`ycyt-${t}`"
                x="-6" :y="ycYSc(t)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t.toFixed(3) }}</text>
              <text x="-42" :y="ycIH/2" text-anchor="middle" font-size="10" fill="var(--muted)"
                :transform="`rotate(-90,-42,${ycIH/2})`">yield y_n</text>
            </g>

            <!-- Legend -->
            <g :transform="`translate(${ycIW-96},4)`">
              <rect width="96" height="40" fill="var(--panel)" rx="3" opacity="0.92" />
              <line x1="6" y1="12" x2="22" y2="12" :stroke="colors.cyan" stroke-width="2" />
              <text x="26" y="15" font-size="9" fill="var(--muted)">Boom state</text>
              <line x1="6" y1="28" x2="22" y2="28" :stroke="colors.accent" stroke-width="2" />
              <text x="26" y="31" font-size="9" fill="var(--muted)">Recession</text>
            </g>
          </g>
        </svg>
        <p class="chart-note">
          Try: σ = 8, g_lo = 0.94, p_bb = 0.95 → inverted recession curve (flight to safety).
          With σ = 1 and symmetric growth, both curves are nearly flat (log utility + i.i.d. → flat term structure).
        </p>
      </div>

      <!-- Cross-link -->
      <div class="crosslink-card">
        <div class="crosslink-header">
          <span class="crosslink-icon">→</span>
          <span class="crosslink-label">SDF as Foundation for Ch 24–25 Research Agenda</span>
        </div>
        <p class="crosslink-body">
          The SDF m_{t+1} = β·g^{−σ} here is exogenous. In the Roman monetary model (Ch 25),
          the government's "discount factor" β_t is endogenous — a dynasty facing fiscal crisis
          effectively has a lower β (higher impatience), compressing the set Ω of sustainable
          policies. High-σ asset pricing directly maps to the credibility wedge between
          inflationary and non-inflationary regimes.
        </p>
        <div class="crosslink-badges">
          <span class="xlink-badge">Ch 8: AD prices</span>
          <span class="xlink-badge">Ch 14: Empirical AP</span>
          <span class="xlink-badge">Ch 25: Chang model</span>
        </div>
      </div>
    </section>

  <EquationDrawer :chapter="13" />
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
.section-desc { font-size: 13px; color: var(--muted); line-height: 1.6; max-width: 720px; }
.eq-row { display: flex; gap: 12px; flex-wrap: wrap; }
.eq-row > * { flex: 1; min-width: 220px; }
.eq-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(240px, 1fr)); gap: 12px; }
.slider-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; max-width: 560px; }
.chart-row { display: flex; gap: 24px; flex-wrap: wrap; align-items: flex-start; }
.stats-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; min-width: 260px; }
.stat-card { background: var(--card); border: 1px solid var(--border); border-radius: var(--radius); padding: 10px 14px; }
.stat-card.highlight-card { border-left: 3px solid var(--yellow); }
.stat-label { font-size: 11px; color: var(--muted); margin-bottom: 3px; }
.stat-val { font-size: 17px; font-weight: 700; color: var(--text); font-family: var(--font-mono); }
.chart-panel { background: var(--card); border: 1px solid var(--border); border-radius: var(--radius-lg); padding: 14px; display: flex; flex-direction: column; gap: 8px; }
.chart-title { font-size: 11px; color: var(--muted); font-weight: 600; letter-spacing: 0.04em; }
.chart-note { font-size: 12px; color: var(--dim); line-height: 1.5; margin: 0; max-width: 440px; }
.crosslink-card { background: var(--card); border: 1px solid var(--border); border-left: 3px solid var(--cyan); border-radius: var(--radius); padding: 14px 18px; display: flex; flex-direction: column; gap: 8px; }
.crosslink-header { display: flex; align-items: center; gap: 8px; }
.crosslink-icon { font-size: 16px; color: var(--cyan); }
.crosslink-label { font-size: 13px; font-weight: 700; color: var(--cyan); }
.crosslink-body { font-size: 13px; color: var(--muted); line-height: 1.6; margin: 0; }
.crosslink-badges { display: flex; gap: 8px; flex-wrap: wrap; }
.xlink-badge { font-size: 11px; padding: 2px 9px; background: color-mix(in srgb, var(--cyan) 12%, transparent); border: 1px solid var(--cyan); border-radius: 20px; color: var(--cyan); }
.mono { font-family: var(--font-mono); }
</style>