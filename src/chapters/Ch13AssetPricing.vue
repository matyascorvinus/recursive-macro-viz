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
import PlotXY, { type PlotSeries } from '@/components/PlotXY.vue'
import WorkedExample, { type ExampleStep } from '@/components/WorkedExample.vue'
import ExerciseCard from '@/components/ExerciseCard.vue'
import { fmt } from '@/composables/useMath'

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
// f(s) = P/D ratio satisfies (13.7.4): f = Mpd*(1+f) with Mpd[s][s'] = M[s][s'] * g(s')
//   →  (I-Mpd)*f = Mpd*1
// Solve 2×2 linear system analytically
const ltResult = computed(() => {
  const b = beta.value, s = sigma.value
  const G = [g_hi.value, g_lo.value]
  const Pv = P.value

  // SDF kernel M[i][j] = b * P[i][j] * G[j]^{-s}  (prices one unit of consumption next period)
  const M = Pv.map(row =>
    row.map((pij, j) => b * pij * Math.pow(G[j], -s))
  )
  // P/D kernel (13.7.4): f(i) = Σ_j b P[i][j] G[j]^{1-s} (1 + f(j)); the tree pays y' = G[j]·y,
  // so the SDF is multiplied by dividend growth.
  const Mpd = Pv.map(row =>
    row.map((pij, j) => b * pij * Math.pow(G[j], 1 - s))
  )

  // RHS: r[i] = sum_j Mpd[i][j]  (Mpd*ones)
  const rhs = Mpd.map(row => row[0] + row[1])

  // (I-Mpd)*f = rhs: solve 2×2
  // [1-M00, -M01] [f0]   [r0]
  // [-M10, 1-M11] [f1] = [r1]
  const a00 = 1 - Mpd[0][0], a01 = -Mpd[0][1]
  const a10 = -Mpd[1][0],    a11 = 1 - Mpd[1][1]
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
    const M = Pv.map(row => row.map((pij, j) => b * pij * Math.pow(G[j], 1 - sig)))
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

// ═══════════════════════════════════════════════════════════════
// SECTION 3: EQUIVALENT MARTINGALE MEASURE AND OPTION PRICING (§13.4)
// Uses the two-state growth economy above. y_0 = 1; after j periods y = g_hi^m g_lo^(j−m).
//   twisted probabilities (13.4.5a): π̃(s'|s) = R(s) β π(s'|s) g(s')^{−σ}
//   call on the ex-dividend tree price p_T = f(s_T) y_T, strike K (13.4.10):
//   V_j(s, m) = R(s)^{-1} Σ_s' π̃(s'|s) V_{j+1}(s', m + [s' = boom])
// ═══════════════════════════════════════════════════════════════

const rnN = ref(5)
const rnState = ref<0 | 1>(0)   // 0 = boom, 1 = recession

function rnTwisted(sig: number): number[][] {
  const G = [g_hi.value, g_lo.value]
  return P.value.map(row => {
    const w = row.map((pij, j) => pij * Math.pow(G[j], -sig))
    const tot = w[0] + w[1]
    return [w[0] / tot, w[1] / tot]
  })
}

const rnTwistSeries = computed((): PlotSeries[] => {
  const boom: [number, number][] = [], rec: [number, number][] = []
  for (let i = 0; i <= 100; i++) {
    const sg = 10 * i / 100
    const pt = rnTwisted(sg)
    boom.push([sg, pt[0][1]]); rec.push([sg, pt[1][1]])
  }
  return [
    { name: 'π̃(rec | boom)', points: boom, color: colors.cyan, width: 2.2 },
    { name: 'π̃(rec | rec)', points: rec, color: colors.accent, width: 2.2 },
  ]
})

// Backward recursion for a European call; `riskNeutral` false = naive pricing with true probabilities
function rnCall(K: number, n: number, s0: number, riskNeutral: boolean): number {
  const G = [g_hi.value, g_lo.value]
  const f = [fBoom.value, fRec.value]
  const Rf = [rfBoom.value, rfRec.value]
  const probs = riskNeutral ? rnTwisted(sigma.value) : P.value
  // V[s][m] at step j: m = number of boom-growth periods so far
  let V: number[][] = [0, 1].map(s => Array.from({ length: n + 1 }, (_, m) =>
    Math.max(f[s] * Math.pow(G[0], m) * Math.pow(G[1], n - m) - K, 0)))
  for (let j = n - 1; j >= 0; j--) {
    V = [0, 1].map(s => Array.from({ length: j + 1 }, (_, m) =>
      (probs[s][0] * V[0][m + 1] + probs[s][1] * V[1][m]) / Rf[s]))
  }
  return V[s0][0]
}

const rnP0 = computed(() => (rnState.value === 0 ? fBoom.value : fRec.value))
const rnCallSeries = computed((): PlotSeries[] => {
  const p0 = rnP0.value
  const rn: [number, number][] = [], nv: [number, number][] = []
  for (let i = 0; i <= 50; i++) {
    const kr = 0.6 + 0.8 * i / 50
    rn.push([kr, rnCall(kr * p0, rnN.value, rnState.value, true) / p0])
    nv.push([kr, rnCall(kr * p0, rnN.value, rnState.value, false) / p0])
  }
  return [
    { name: 'risk-neutral price (13.4.10)', points: rn, color: colors.yellow, width: 2.4 },
    { name: 'naive: true π, discounted at R_f', points: nv, color: colors.muted, dashed: true, width: 1.8 },
  ]
})
const rnAtm = computed(() => {
  const p0 = rnP0.value
  return {
    rn: rnCall(p0, rnN.value, rnState.value, true) / p0,
    naive: rnCall(p0, rnN.value, rnState.value, false) / p0,
  }
})
const rnTw = computed(() => rnTwisted(sigma.value))

// ═══════════════════════════════════════════════════════════════
// SECTION 4: WORKED EXAMPLES
// ═══════════════════════════════════════════════════════════════

const treeSteps = computed((): ExampleStep[] => {
  const b = beta.value, s = sigma.value, gh = g_hi.value, gl = g_lo.value, pg = p_gg.value, pb = p_bb.value
  const A = [[b * pg * Math.pow(gh, 1 - s), b * (1 - pg) * Math.pow(gl, 1 - s)], [b * (1 - pb) * Math.pow(gh, 1 - s), b * pb * Math.pow(gl, 1 - s)]]
  const f0 = fBoom.value, f1 = fRec.value
  if (!(f0 > 0 && f1 > 0) || !Number.isFinite(f0) || !Number.isFinite(f1)) {
    return [{ title: 'No finite price', text: 'For these parameters the matrix $A$ in (13.7.4) has spectral radius of at least 1: discounted growth $\\beta E[g^{1-\\sigma}]$ is too high, the sum in (13.6.2) diverges and the tree has no finite price. Lower $\\beta$ or raise $\\sigma$.' }]
  }
  return [
    { title: 'Euler equation in P/D form (13.7.4)', text: 'Divide the tree Euler equation $p_t u^{\\prime}(y_t) = \\beta E_t (p_{t+1} + y_{t+1}) u^{\\prime}(y_{t+1})$ by $y_t u^{\\prime}(y_t)$ and use $u^{\\prime}(y) = y^{-\\sigma}$, $y_{t+1} = g(s_{t+1}) y_t$:', latex: String.raw`f(s) = \beta \sum_{s^{\prime}} \pi(s^{\prime}|s)\, g(s^{\prime})^{1-\sigma}\,[1 + f(s^{\prime})]` },
    { title: 'Coefficients', text: 'Write the system as $f = A(\\mathbf{1} + f)$ with $A_{ss^{\\prime}} = \\beta\\pi(s^{\\prime}|s)g(s^{\\prime})^{1-\\sigma}$:', latex: String.raw`A = \begin{bmatrix} ${fmt(A[0][0], 4)} & ${fmt(A[0][1], 4)} \\ ${fmt(A[1][0], 4)} & ${fmt(A[1][1], 4)} \end{bmatrix}` },
    { title: 'Solve the linear system', latex: String.raw`f = (I - A)^{-1} A\,\mathbf{1}`, result: String.raw`f(\text{boom}) = ${fmt(f0, 3)}, \quad f(\text{rec}) = ${fmt(f1, 3)}` },
    { title: 'Expected return on the tree', text: 'The gross return is $R(s, s^{\\prime}) = g(s^{\\prime})[1 + f(s^{\\prime})]/f(s)$. Averaging with the true probabilities in the boom state:', latex: String.raw`E[R \mid \text{boom}] = \frac{${fmt(pg, 2)}\times ${fmt(gh, 3)}\times ${fmt(1 + f0, 3)} + ${fmt(1 - pg, 2)}\times ${fmt(gl, 3)}\times ${fmt(1 + f1, 3)}}{${fmt(f0, 3)}} = ${fmt(retBoom.value, 4)}` },
    { title: 'Risk-free rate and premium (13.8.5)', latex: String.raw`R_f(\text{boom}) = \Big[\beta\sum_{s^{\prime}}\pi(s^{\prime}|\text{boom})\,g(s^{\prime})^{-\sigma}\Big]^{-1} = ${fmt(rfBoom.value, 4)}`, result: String.raw`E[R] - R_f = ${fmt(100 * epBoom.value, 2)}\%\ \text{(boom)}, \quad ${fmt(100 * epRec.value, 2)}\%\ \text{(rec)}` },
  ]
})

const optK = ref(1.0)
const optSteps = computed((): ExampleStep[] => {
  const s0 = rnState.value
  const G = [g_hi.value, g_lo.value]
  const f = [fBoom.value, fRec.value]
  const Rf = s0 === 0 ? rfBoom.value : rfRec.value
  const pt = rnTw.value[s0]
  const pr = P.value[s0]
  const p0 = f[s0]
  const K = optK.value * p0
  const pay = [0, 1].map(j => Math.max(f[j] * G[j] - K, 0))
  const price = (pt[0] * pay[0] + pt[1] * pay[1]) / Rf
  const naive = (pr[0] * pay[0] + pr[1] * pay[1]) / Rf
  const stName = s0 === 0 ? String.raw`\text{boom}` : String.raw`\text{rec}`
  let verdict = 'Here the two methods agree.'
  if (price < naive - 1e-9) verdict = 'The option pays more in the boom, where marginal utility is low and $\\tilde\\pi$ is below $\\pi$, so its correct price is lower.'
  else if (price > naive + 1e-9) verdict = 'The option pays more in the recession, where marginal utility is high and $\\tilde\\pi$ is above $\\pi$, so its correct price is higher.'
  return [
    { title: 'Today', text: `Current state: ${s0 === 0 ? 'boom' : 'recession'}, dividend $y_0 = 1$, so the ex-dividend tree price is $p_0 = f(s_0) = ${fmt(p0, 3)}$. The option pays $(p_1 - K)^+$ next period, with strike $K = ${fmt(optK.value, 2)}\\,p_0 = ${fmt(K, 3)}$.` },
    { title: 'Payoffs next period', text: 'Tomorrow $p_1 = f(s_1)\\,g(s_1)$:', latex: String.raw`(p_1 - K)^+ = \begin{cases} (${fmt(f[0] * G[0], 3)} - ${fmt(K, 3)})^+ = ${fmt(pay[0], 4)} & \text{boom} \\ (${fmt(f[1] * G[1], 3)} - ${fmt(K, 3)})^+ = ${fmt(pay[1], 4)} & \text{recession} \end{cases}` },
    { title: 'Twisted probabilities (13.4.5a)', text: 'Reweight the true probabilities by $g(s^{\\prime})^{-\\sigma}$ and normalise:', latex: String.raw`\tilde\pi(\text{boom}|${stName}) = ${fmt(pt[0], 4)} \;(\text{true } ${fmt(pr[0], 2)}), \qquad \tilde\pi(\text{rec}|${stName}) = ${fmt(pt[1], 4)} \;(\text{true } ${fmt(pr[1], 2)})` },
    { title: 'Price (13.4.10 with T = t + 1)', latex: String.raw`Y_0 = R_f^{-1}\,\tilde E\,(p_1 - K)^+ = \frac{${fmt(pt[0], 4)}\times ${fmt(pay[0], 4)} + ${fmt(pt[1], 4)}\times ${fmt(pay[1], 4)}}{${fmt(Rf, 4)}}`, result: `Y_0 = ${fmt(price, 4)}` },
    { title: 'Comparison', text: `Using the true probabilities with the same discount rate would give $${fmt(naive, 4)}$. ${verdict}` },
  ]
})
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

    <!-- SECTION 3: EQUIVALENT MARTINGALE MEASURE AND OPTION PRICING -->
    <section class="section">
      <h2 class="section-title">Risk-Neutral Pricing: Twisted Probabilities and a Call Option <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        Section 13.4 rewrites every Euler equation so that assets are priced by discounting at the risk-free rate
        under a twisted transition density π̃. In the two-state growth economy above, π̃ shifts weight toward
        the recession state, where marginal utility is high, and the shift grows with σ (left). The right panel prices a European
        call on the ex-dividend tree price by backward recursion under π̃ (13.4.6), and compares it with the naive price that uses
        the true probabilities and the same risk-free discounting. The growth and persistence parameters are the ones set in the
        Lucas-tree section.
      </p>

      <div class="eq-row">
        <EquationCard :latex="'a_t(s_t) = R_t^{-1}\\tilde E_t\\, R_{t+1}^{-1} \\cdots R_{T-1}^{-1}\\, a_T(s_T)'" label="13.4.6c — Backward recursion under the twisted measure" tag="13.4.6c" :color="colors.cyan"
          purpose="The price of a claim to a_T at date T: discount one period at a time at the risk-free rate, taking expectations with the twisted density."
          intuition="Because the risk-free rate here depends on the state, the discount factors stay inside the expectation. The chart runs this recursion on a recombining grid: the state s and the number of boom periods so far determine the dividend."
          notation="a_t — asset value at t; R_t — one-period gross risk-free rate at t; \tilde{E}_t — expectation under the twisted density; T — maturity" />
        <EquationCard :latex="'Y_t = \\tilde E_t \\left[ \\frac{(a_T - K)^+}{R_t R_{t+1} \\cdots R_{T-1}} \\right]'" label="13.4.10 — European call option" tag="13.4.10" :color="colors.yellow"
          purpose="Prices an option to buy the asset at strike K on date T."
          intuition="The payoff is convex in the tree price. The correct price is below the naive one when the option pays off mainly in low-marginal-utility states (booms) and above it when it pays off in recessions. With persistent growth and σ &gt; 1 the price–dividend ratio is higher in the recession state, so the tree can be worth more after a bad draw and the ranking of the two curves can flip."
          notation="Y_t — option price; a_T — price of the underlying at T (here the ex-dividend tree price f(s_T) y_T); K — strike; (x)^+ — the larger of x and 0" />
        <EquationCard :latex="'R_{1t}^{-1} = \\beta E_t\\left[\\frac{u^{\\prime}(s_{t+1})}{u^{\\prime}(s_t)}\\right] \\equiv R_1(s_t)^{-1}'" label="13.8.5 — One-period risk-free rate" tag="13.8.5" :color="colors.accent"
          purpose="The price of a one-period riskless bond, which normalises the twisted density so that its probabilities sum to one."
          intuition="With CRRA utility and growth g(s′), u′(s_{t+1})/u′(s_t) = g(s′)^{−σ}. The rate differs between boom and recession because the expected growth of consumption differs."
          notation="R_1(s_t) — gross one-period risk-free rate in state s_t; u' — marginal utility; β — discount factor" />
      </div>

      <div class="case-row">
        <button class="case-btn" :class="{ active: rnState === 0 }" @click="rnState = 0">Start in boom</button>
        <button class="case-btn" :class="{ active: rnState === 1 }" @click="rnState = 1">Start in recession</button>
      </div>

      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="sigma" :min="0.5" :max="10.0" :step="0.1" label="\sigma" />
          <SliderControl v-model="rnN" :min="1" :max="20" :step="1" label="T - t \text{ (maturity)}" />
        </div>
        <div class="stats-col">
          <div class="stat-card">
            <div class="stat-label">π̃(rec | {{ rnState === 0 ? 'boom' : 'rec' }}) vs true</div>
            <div class="stat-val" :style="{ color: colors.cyan }">{{ fmt(rnTw[rnState][1], 4) }} vs {{ fmt(P[rnState][1], 2) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">At-the-money call / p₀: risk-neutral vs naive</div>
            <div class="stat-val" :style="{ color: colors.yellow }">{{ fmt(rnAtm.rn, 4) }} vs {{ fmt(rnAtm.naive, 4) }}</div>
          </div>
        </div>
      </div>

      <div class="two-charts">
        <PlotXY :series="rnTwistSeries" :vlines="[{ value: sigma, label: 'σ', color: colors.yellow, dashed: true }]"
          :hlines="[{ value: 1 - p_gg, label: 'π(rec|boom)', color: colors.cyan, dashed: true }, { value: p_bb, label: 'π(rec|rec)', color: colors.accent, dashed: true }]"
          :y-domain="[0, 1]" x-label="σ (risk aversion)" y-label="probability of recession next period"
          title="Twisted vs true transition probabilities" legend="bottom-right" />
        <PlotXY :series="rnCallSeries" :vlines="[{ value: 1, label: 'at the money', color: colors.dim, dashed: true }]"
          x-label="strike K / p₀" y-label="call price / p₀" title="European call on the tree" legend="top-right" />
      </div>
    </section>

    <!-- WORKED EXAMPLES -->
    <section class="section">
      <h2 class="section-title">Worked Examples</h2>
      <WorkedExample title="Pricing the Lucas tree with Markov growth" reference="§13.7.3, eq. 13.7.4"
        problem="Consumption equals the dividend, $u(c) = c^{1-\sigma}/(1-\sigma)$, and dividend growth follows the two-state Markov chain set in the Lucas-tree section. Find the price–dividend ratio in each state, the expected return on the tree and the equity premium."
        :steps="treeSteps"
        conclusion="Setting $\sigma = 1$ makes $A = \beta\Pi$ and gives $f = \beta/(1-\beta)$ in both states, the log-utility result (13.7.1). The premium is tiny for moderate $\sigma$, far below the roughly 6% in U.S. data: the equity premium puzzle. With persistent growth and $\sigma > 1$ it can even be negative, because the price–dividend ratio is then higher in the recession state and the tree earns its highest return when marginal utility is high.">
        <SliderControl v-model="sigma" :min="0.5" :max="10.0" :step="0.1" label="\sigma" />
        <SliderControl v-model="beta" :min="0.88" :max="0.99" :step="0.005" label="\beta" />
      </WorkedExample>
      <WorkedExample title="A one-period option by risk-neutral pricing" reference="§13.4"
        problem="Using the same economy and the starting state chosen above, price a claim that pays $(p_1 - K)^+$ next period, where $p_1$ is the ex-dividend tree price and $K$ is a multiple of today's price."
        :steps="optSteps"
        conclusion="Risk-neutral pricing and pricing with the stochastic discount factor are the same calculation: $\tilde\pi(s^{\prime}|s)/R_f(s) = \beta\pi(s^{\prime}|s)g(s^{\prime})^{-\sigma}$. The twisted density simply moves the risk adjustment from the discount factor into the probabilities.">
        <SliderControl v-model="optK" :min="0.8" :max="1.2" :step="0.01" label="K / p_0" />
      </WorkedExample>
    </section>

    <!-- EXERCISES -->
    <section class="section">
      <h2 class="section-title">Exercises</h2>
      <ExerciseCard number="13.A" title="Log utility price–dividend ratio" difficulty="easy" reference="eq. 13.7.1"
        prompt="With $u(c) = \ln c$ and $\beta = 0.96$, what is the price–dividend ratio $p_t/y_t$ of the Lucas tree?"
        :answer="0.96 / 0.04" answer-label="$p_t/y_t =$"
        :hints="['With log utility $u^{\\prime}(y_{t+j})\\,y_{t+j}/u^{\\prime}(y_t) = y_t$ in every term of (13.6.2).']"
        :solution="['(13.6.2) becomes $p_t = \\sum_{j\\ge1}\\beta^j y_t = y_t\\,\\beta/(1-\\beta)$.', '$p_t/y_t = 0.96/0.04 = 24$, whatever the dividend process.']" />
      <ExerciseCard number="13.B" title="Risk-free rate with i.i.d. growth" difficulty="easy" reference="eq. 13.8.5"
        prompt="Consumption growth is i.i.d., $g = 1.04$ or $0.98$ with probability ½ each, $u(c) = c^{1-\sigma}/(1-\sigma)$ with $\sigma = 2$, and $\beta = 0.96$. Compute the gross risk-free rate $R_1$."
        :answer="1 / (0.96 * 0.5 * (Math.pow(1.04, -2) + Math.pow(0.98, -2)))" answer-label="$R_1 =$"
        :hints="['$R_1^{-1} = \\beta E[g^{-\\sigma}]$.']"
        :solution="['$1.04^{-2} = 0.92456$ and $0.98^{-2} = 1.04123$, so $E[g^{-2}] = 0.98289$.', '$R_1^{-1} = 0.96 \\times 0.98289 = 0.94358$, so $R_1 \\approx 1.0598$, a net rate of about 6%.']" />
      <ExerciseCard number="13.C" title="A twisted probability" difficulty="medium" reference="eq. 13.4.5a"
        prompt="Same economy. What probability does the equivalent martingale measure assign to the low-growth outcome $g = 0.98$?"
        :answer="Math.pow(0.98, -2) / (Math.pow(1.04, -2) + Math.pow(0.98, -2))" answer-label="$\tilde\pi(0.98) =$"
        :hints="['$\\tilde\\pi(s^{\\prime}) = R_1\\,\\beta\\,\\pi(s^{\\prime})\\,g(s^{\\prime})^{-\\sigma}$.', 'Equivalently, normalise $\\pi(s^{\\prime})g(s^{\\prime})^{-\\sigma}$ so that the two weights sum to one.']"
        :solution="['Weights: $0.5 \\times 1.04123 = 0.52062$ (low) and $0.5 \\times 0.92456 = 0.46228$ (high).', '$\\tilde\\pi(0.98) = 0.52062/(0.52062 + 0.46228) \\approx 0.5297$, up from the true 0.5.']" />
      <ExerciseCard number="13.D" title="Price–dividend ratio with i.i.d. growth" difficulty="medium" reference="eq. 13.7.4"
        prompt="Same economy ($\sigma = 2$, $\beta = 0.96$, i.i.d. growth 1.04 or 0.98). Because growth is i.i.d., the price–dividend ratio $w$ is the same in both states. Compute it."
        :answer="(0.96 * 0.5 * (1 / 1.04 + 1 / 0.98)) / (1 - 0.96 * 0.5 * (1 / 1.04 + 1 / 0.98))" answer-label="$w =$" :answer-decimals="3"
        :hints="['(13.7.4) with $w_i = w$: $w = \\beta E[g^{1-\\sigma}](w + 1)$.', 'Let $a = \\beta E[g^{-1}]$; then $w = a/(1-a)$.']"
        :solution="['$E[g^{-1}] = 0.5(0.96154 + 1.02041) = 0.99097$, so $a = 0.96 \\times 0.99097 = 0.95133$.', '$w = 0.95133/(1 - 0.95133) \\approx 19.55$, below the log-utility value 24 because with $\\sigma > 1$ the tree is worth less when growth is expected to be positive.']" />
      <ExerciseCard number="13.E" title="Growth and the price of the tree under log utility" difficulty="easy" reference="eqs. 13.7.1, 13.7.4"
        prompt="With $u(c) = \ln c$ and two-state Markov growth, the boom growth rate $g_{hi}$ increases. What happens to the price–dividend ratio in the boom state?"
        :choices="['It rises, because future dividends are larger.', 'It falls, because the risk-free rate rises.', 'It does not change: it equals $\\beta/(1-\\beta)$ in every state.', 'It rises in the boom and falls in the recession.']"
        :correct-choice="2"
        :solution="['With $\\sigma = 1$, $g^{1-\\sigma} = 1$, so (13.7.4) reads $w_i = \\beta\\sum_j P_{ij}(w_j + 1)$, whose solution is $w_i = \\beta/(1-\\beta)$ for all $i$.', 'Higher expected dividends and a higher discount rate (lower marginal utility of future consumption) cancel exactly. Set $\\sigma = 1$ in the Lucas-tree section and move $g_{hi}$ to see the P/D ratios stay at $\\beta/(1-\\beta)$.']" />
      <ExerciseCard number="13.F" title="Pricing a one-period call" difficulty="hard" reference="eq. 13.4.10"
        prompt="In the i.i.d. economy of 13.B–13.D, the current dividend is 1 and the tree trades at $p_0 = w \approx 19.548$. Price a call that pays $(p_1 - p_0)^+$ next period, where $p_1 = w\, g_1$ is the ex-dividend price tomorrow."
        :answer="0.96 * 0.5 * Math.pow(1.04, -2) * 19.548387096774 * 0.04" answer-label="$Y_0 =$"
        :hints="['The option pays $w(1.04 - 1) = 0.04w$ in the high-growth state and nothing otherwise.', 'Price it with the SDF: $\\beta\\,\\pi\\,g^{-\\sigma}$ times the payoff, or with $\\tilde\\pi/R_1$.']"
        :solution="['Payoff in the high state: $19.548 \\times 0.04 = 0.78194$.', 'Price: $Y_0 = \\beta \\times 0.5 \\times 1.04^{-2} \\times 0.78194 = 0.96 \\times 0.5 \\times 0.92456 \\times 0.78194 \\approx 0.3470$.', 'Check with the twisted measure: $\\tilde\\pi(1.04) = 0.4703$ and $R_1 = 1.0598$, so $Y_0 = 0.4703 \\times 0.78194/1.0598 \\approx 0.3470$. The naive price $0.5 \\times 0.78194/1.0598 = 0.3689$ is too high.']" />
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
.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; margin-top: 12px; }
.controls-row { display: flex; gap: 32px; align-items: flex-start; flex-wrap: wrap; }
.stats-col { display: flex; flex-direction: column; gap: 10px; min-width: 220px; }
.case-row { display: flex; gap: 8px; flex-wrap: wrap; }
.case-btn { background: var(--panel); border: 1px solid var(--border); border-radius: 4px; padding: 4px 10px; font-size: 12px; color: var(--muted); cursor: pointer; }
.case-btn.active { background: var(--accent); border-color: var(--accent); color: #fff; }
</style>