<script setup lang="ts">
/**
 * Chapter 14: Asset Pricing Empirics
 * Visualizations:
 *   1. Equity Premium Puzzle (Mehra-Prescott) — EP and R_f vs σ
 *   2. Hansen-Jagannathan Bounds — σ(m)/E[m] vs E[m] with HJ cone
 */

import { ref, computed } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import { colors } from '@/theme/anthropic'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import PlotXY, { type PlotSeries, type PlotMarker } from '@/components/PlotXY.vue'
import WorkedExample, { type ExampleStep } from '@/components/WorkedExample.vue'
import ExerciseCard from '@/components/ExerciseCard.vue'
import { fmt } from '@/composables/useMath'

// ═══════════════════════════════════════════════════════════════
// SHARED PARAMETERS
// ═══════════════════════════════════════════════════════════════

const beta  = ref(0.96)
const gH    = ref(1.025)   // consumption growth high state
const gL    = ref(0.990)   // consumption growth low state
const pHH   = ref(0.85)    // P(high | high)

// Derived: P(low | low) symmetric for simplicity
const pLL   = ref(0.85)

// Transition matrix P[i][j]: i=0 high, i=1 low
const Pmat = computed(() => [
  [pHH.value,       1 - pHH.value],
  [1 - pLL.value,   pLL.value    ],
])

// ═══════════════════════════════════════════════════════════════
// SECTION 1: EQUITY PREMIUM PUZZLE
// ═══════════════════════════════════════════════════════════════

// For a given σ and starting state s, compute:
//   R_f(s) = 1 / Σ_j P(s,j) β g_j^{-σ}
//   E[R_e | s] = Σ_j P(s,j) g_j^{-σ} (d_{j}+p_{j})/p_s / Σ_j P(s,j) g_j^{-σ}
//             = Σ_j P(s,j) g_j^{1-σ} (1+f_j) / f_s / Σ_j P(s,j) g_j^{-σ}
// where f solves: f_s = Σ_j P(s,j) β g_j^{1-σ} (1+f_j)

function computeMehraPreskott(sigV: number, bV: number, gHV: number, gLV: number, phh: number, pll: number) {
  const G = [gHV, gLV]
  const P = [
    [phh,      1 - phh],
    [1 - pll,  pll    ],
  ]

  // SDF weights: M[i][j] = β P[i][j] g_j^{-σ}
  const M = P.map(row => row.map((pij, j) => bV * pij * Math.pow(G[j], -sigV)))

  // Risk-free rate: R_f(s) = 1 / Σ_j M[s][j]
  const Rf = M.map(row => 1 / (row[0] + row[1]))

  // P/D ratio f solves: (I - A) f = b
  // where A[i][j] = β P[i][j] g_j^{1-σ}, b[i] = Σ_j A[i][j]
  const A = P.map(row => row.map((pij, j) => bV * pij * Math.pow(G[j], 1 - sigV)))
  const rhs = A.map(row => row[0] + row[1])
  const a00 = 1 - A[0][0], a01 = -A[0][1]
  const a10 = -A[1][0],    a11 = 1 - A[1][1]
  const det = a00 * a11 - a01 * a10
  if (Math.abs(det) < 1e-12) return { Rf, Re: [0, 0], EP: [0, 0] }

  const f0 = Math.max(0.01, (rhs[0] * a11 - rhs[1] * a01) / det)
  const f1 = Math.max(0.01, (rhs[1] * a00 - rhs[0] * a10) / det)
  const f = [f0, f1]

  // E[R_e | s] = Σ_j P[s][j] g_j^{-σ} (1+f_j) / [f_s · Σ_j P[s][j] g_j^{-σ}]
  //            = Σ_j P[s][j] g_j^{-σ} (1+f_j) / (f_s / β)    (since M/β = sdf without β)
  // Actually: R_e(s) = [Σ_j M[s][j] (1+f_j)] / β / f_s
  const Re = [0, 1].map(s =>
    (M[s][0] * (1 + f[0]) + M[s][1] * (1 + f[1])) / (bV * f[s])
  )
  const EP = Re.map((re, s) => re - Rf[s])

  return { Rf, Re, EP }
}

// σ sweep for the puzzle chart
const SIGMA_MIN = 0.5
const SIGMA_MAX = 40
const N_SIG = 100

const puzzleData = computed(() => {
  const pts: Array<{ sig: number; ep: number; rf: number }> = []
  for (let i = 0; i <= N_SIG; i++) {
    const sig = SIGMA_MIN + (i / N_SIG) * (SIGMA_MAX - SIGMA_MIN)
    const res = computeMehraPreskott(sig, beta.value, gH.value, gL.value, pHH.value, pLL.value)
    // Average over states (roughly equal weight)
    const ep = (res.EP[0] + res.EP[1]) / 2
    const rf = (res.Rf[0] + res.Rf[1]) / 2 - 1
    pts.push({ sig, ep: ep * 100, rf: rf * 100 })
  }
  return pts
})

// Current σ for stat display
const sigma = ref(5.0)
const currentResult = computed(() =>
  computeMehraPreskott(sigma.value, beta.value, gH.value, gL.value, pHH.value, pLL.value)
)
const currentEP  = computed(() => ((currentResult.value.EP[0] + currentResult.value.EP[1]) / 2 * 100).toFixed(2))
const currentRf  = computed(() => ((currentResult.value.Rf[0] + currentResult.value.Rf[1]) / 2 - 1) * 100)

// Chart layout
const ppW = 520, ppH = 280
const ppM = { top: 12, right: 16, bottom: 40, left: 56 }
const ppIW = ppW - ppM.left - ppM.right
const ppIH = ppH - ppM.top  - ppM.bottom

const ppXSc = computed(() => d3.scaleLinear().domain([SIGMA_MIN, SIGMA_MAX]).range([0, ppIW]))
const ppYSc = computed(() => {
  const epVals = puzzleData.value.map(d => d.ep)
  const rfVals = puzzleData.value.map(d => d.rf)
  const lo = Math.min(d3.min(rfVals) ?? -5, -2)
  const hi = Math.min(d3.max(epVals) ?? 10, 20)
  return d3.scaleLinear().domain([lo, hi]).range([ppIH, 0])
})
const ppXTicks = computed(() => ppXSc.value.ticks(8))
const ppYTicks = computed(() => ppYSc.value.ticks(6))

const lineGen = d3.line<{ sig: number; ep: number; rf: number }>()
const epPath = computed(() =>
  lineGen.x(d => ppXSc.value(d.sig)).y(d => ppYSc.value(d.ep))(puzzleData.value) ?? ''
)
const rfPath = computed(() =>
  lineGen.x(d => ppXSc.value(d.sig)).y(d => ppYSc.value(d.rf))(puzzleData.value) ?? ''
)

// Y=0 line position
const zeroY = computed(() => ppYSc.value(0))
// Historical reference lines
const ep6Y  = computed(() => ppYSc.value(6))
const rf1Y  = computed(() => ppYSc.value(1))

// Current σ marker
const sigX  = computed(() => ppXSc.value(sigma.value))

// ═══════════════════════════════════════════════════════════════
// SECTION 2: HANSEN-JAGANNATHAN BOUNDS
// ═══════════════════════════════════════════════════════════════

// CRRA SDF: m = β (c'/c)^{-σ}, c'/c ∈ {gH, gL} with Markov weights
// Stationary distribution of Markov chain: π = [(1-pLL)/(2-pHH-pLL), ...]
const piStat = computed(() => {
  const phh = pHH.value, pll = pLL.value
  const piH = (1 - pll) / (2 - phh - pll)
  const piL = 1 - piH
  return [piH, piL]
})

// For given σ: compute E[m] and std(m) under stationary distribution
// m(s) = β * g_s^{-σ}
function computeSDF(sigV: number, bV: number, gHV: number, gLV: number, pi: number[]) {
  const G = [gHV, gLV]
  const mVals = G.map(g => bV * Math.pow(g, -sigV))
  const Em = pi[0] * mVals[0] + pi[1] * mVals[1]
  const Em2 = pi[0] * mVals[0] ** 2 + pi[1] * mVals[1] ** 2
  const Vm = Em2 - Em * Em
  const stdM = Math.sqrt(Math.max(0, Vm))
  return { Em, stdM, sharpeRatio: stdM / Em }
}

// HJ bound: std(m)/E[m] ≥ |E[Re] - Rf| / std(Re)
// Historical Sharpe ratio for US: ~0.5 (EP~6%, std~12%)
const HIST_SHARPE = 0.50

// Trace curve of (E[m], std(m)/E[m]) for σ ∈ [0.5, 50]
const hjData = computed(() => {
  const pi = piStat.value
  const pts: Array<{ Em: number; cv: number; sig: number }> = []
  for (let i = 0; i <= 120; i++) {
    const sig = 0.5 + i * (49.5 / 120)
    const { Em, sharpeRatio } = computeSDF(sig, beta.value, gH.value, gL.value, pi)
    if (Em > 0.01 && Em < 2) pts.push({ Em, cv: sharpeRatio, sig })
  }
  return pts
})

// HJ cone: bound region std(m)/E[m] ≥ HIST_SHARPE
// Draw as horizontal line at y = HIST_SHARPE across full E[m] range
const hjW = 440, hjH = 280
const hjM = { top: 12, right: 16, bottom: 40, left: 56 }
const hjIW = hjW - hjM.left - hjM.right
const hjIH = hjH - hjM.top  - hjM.bottom

const hjXSc = computed(() => {
  const vals = hjData.value.map(d => d.Em)
  const lo = d3.min(vals) ?? 0.8
  const hi = d3.max(vals) ?? 1.0
  return d3.scaleLinear().domain([lo * 0.98, hi * 1.02]).range([0, hjIW])
})
const hjYSc = computed(() => {
  const cvVals = hjData.value.map(d => d.cv)
  const hi = Math.min(d3.max(cvVals) ?? 1, 3)
  return d3.scaleLinear().domain([0, hi * 1.1]).range([hjIH, 0])
})
const hjXTicks = computed(() => hjXSc.value.ticks(5))
const hjYTicks = computed(() => hjYSc.value.ticks(5))

const lineGen2 = d3.line<{ Em: number; cv: number }>()
const hjPath = computed(() =>
  lineGen2.x(d => hjXSc.value(d.Em)).y(d => hjYSc.value(d.cv))(hjData.value) ?? ''
)

// HJ bound horizontal line
const hjBoundY = computed(() => hjYSc.value(HIST_SHARPE))

// Current σ point on HJ curve
const hjCurrentPt = computed(() => {
  const pi = piStat.value
  const { Em, sharpeRatio } = computeSDF(sigma.value, beta.value, gH.value, gL.value, pi)
  return { Em, cv: sharpeRatio }
})

// Sigma annotation: find σ where HJ bound is just met
const sigmaStar = computed(() => {
  for (let i = hjData.value.length - 1; i >= 0; i--) {
    if (hjData.value[i].cv >= HIST_SHARPE) return hjData.value[i].sig
  }
  return 50
})

// ═══════════════════════════════════════════════════════════════
// SECTION 3: LOGNORMAL CONSUMPTION — CRRA vs RISK-SENSITIVE (§14.6–14.9)
// c_{t+1} − c_t = μ + σ_c ε (14.6.3). CRRA: (14.6.6)–(14.6.7).
// Tallarini: E m = β exp[−μ + σ_c²(2γ−1)/2] (14.7.19), same σ(m)/E m.
// Cost of fluctuations (14.9.3): c_0 − c_0^d = β/(1−β) · γσ_c²/2.
// ═══════════════════════════════════════════════════════════════

const lnMu = ref(0.00495)     // quarterly mean log consumption growth
const lnSig = ref(0.0050)     // quarterly std of log consumption growth
const lnBeta = ref(0.995)
const lnGamma = ref(50)
const lnSharpe = ref(0.25)    // quarterly Sharpe ratio for the HJ cone
const LN_GMAX = 250

function crraMoments(g: number) {
  const Em = lnBeta.value * Math.exp(-g * lnMu.value + (lnSig.value * g) ** 2 / 2)
  const cv = Math.sqrt(Math.expm1((lnSig.value * g) ** 2))
  return { Em, sd: Em * cv, cv }
}
function tallariniMoments(g: number) {
  const Em = lnBeta.value * Math.exp(-lnMu.value + (lnSig.value ** 2) * (2 * g - 1) / 2)
  const cv = Math.sqrt(Math.expm1((lnSig.value * g) ** 2))
  return { Em, sd: Em * cv, cv }
}
const lnCrraNow = computed(() => crraMoments(lnGamma.value))
const lnTalNow = computed(() => tallariniMoments(lnGamma.value))
// smallest γ with σ(m)/E m ≥ Sharpe ratio (same for both preference specifications)
const lnGammaHJ = computed(() => Math.sqrt(Math.log(1 + lnSharpe.value ** 2)) / lnSig.value)

const lnHJSeries = computed((): PlotSeries[] => {
  const crra: [number, number][] = []
  const tal: [number, number][] = []
  for (let i = 0; i <= 200; i++) {
    const g = 1 + (LN_GMAX - 1) * (i / 200)
    const a = crraMoments(g), b = tallariniMoments(g)
    crra.push([a.Em, a.sd])
    tal.push([b.Em, b.sd])
  }
  const cone: [number, number][] = [[0.4, 3], [1.1, 3]]
  return [
    { name: 'HJ region: σ(m) ≥ SR·E(m)', points: cone, kind: 'area', base: [0.4 * lnSharpe.value, 1.1 * lnSharpe.value], color: colors.green, opacity: 0.1 },
    { name: 'CRRA (14.6.6–7)', points: crra, color: colors.cyan },
    { name: 'Tallarini (14.7.19)', points: tal, color: colors.yellow },
    { points: [[0.4, 0.4 * lnSharpe.value], [1.1, 1.1 * lnSharpe.value]], color: colors.green, dashed: true, width: 1.5 },
  ]
})
const lnHJMarkers = computed((): PlotMarker[] => [
  { x: lnCrraNow.value.Em, y: lnCrraNow.value.sd, label: `CRRA γ=${lnGamma.value}`, color: colors.cyan, r: 5 },
  { x: lnTalNow.value.Em, y: lnTalNow.value.sd, label: `EZ γ=${lnGamma.value}`, color: colors.yellow, r: 5 },
])
const lnHJDomain = computed((): [number, number] => {
  const lo = Math.min(...lnHJSeries.value[1].points.map(p => p[0]))
  return [Math.max(0.4, Math.floor(lo * 20) / 20 - 0.02), 1.06]
})
const lnHJYMax = computed(() => Math.max(lnCrraNow.value.sd, lnTalNow.value.sd, 0.6) * 1.15)

// Cost of aggregate fluctuations (14.9.3), in percent (log points × 100)
const lnCost = (g: number) => (lnBeta.value / (1 - lnBeta.value)) * g * lnSig.value ** 2 / 2
const lnCostSeries = computed((): PlotSeries[] => {
  const pts: [number, number][] = []
  for (let i = 0; i <= 100; i++) {
    const g = 1 + (LN_GMAX - 1) * (i / 100)
    pts.push([g, 100 * lnCost(g)])
  }
  return [{ name: '100·(c₀ − c₀ᵈ)', points: pts, color: colors.magenta, kind: 'area', opacity: 0.18 },
          { points: pts, color: colors.magenta }]
})
const lnCostNow = computed(() => lnCost(lnGamma.value))

// ═══════════════════════════════════════════════════════════════
// SECTION 4: AFFINE TERM STRUCTURE (§14.11)
// Scalar state z (deviation of the short rate, μ = 0): z' = φ z + C ε,
// r = δ0 + δ1 z, λ_t = λ0 + λz z. Recursions (14.11.14)–(14.11.15).
// Units: one period = one quarter; yields shown annualized in percent.
// ═══════════════════════════════════════════════════════════════

const tsDelta0 = ref(0.0125)
const tsPhi = ref(0.95)
const tsC = ref(0.0025)
const tsLam0 = ref(-0.15)
const tsLamZ = ref(4)
const TS_DELTA1 = 1
const TS_NMAX = 40

function affineCoefs(lam0: number, lamZ: number) {
  // returns Abar_n, Bbar_n for n = 0..TS_NMAX
  const A = [0], B = [0]
  for (let n = 0; n < TS_NMAX; n++) {
    A.push(A[n] + B[n] * (0 - tsC.value * lam0) + 0.5 * B[n] ** 2 * tsC.value ** 2 - tsDelta0.value)
    B.push(B[n] * (tsPhi.value - tsC.value * lamZ) - TS_DELTA1)
  }
  return { A, B }
}
const tsCoefs = computed(() => affineCoefs(tsLam0.value, tsLamZ.value))
const tsCoefsRN = computed(() => affineCoefs(0, 0))  // λ = 0: no risk prices
const tsZsd = computed(() => tsC.value / Math.sqrt(1 - tsPhi.value ** 2))
const tsYield = (c: { A: number[]; B: number[] }, n: number, z: number) => -(c.A[n] + c.B[n] * z) / n

const tsYieldSeries = computed((): PlotSeries[] => {
  const sd = tsZsd.value
  const mk = (z: number, c: { A: number[]; B: number[] }) => {
    const pts: [number, number][] = []
    for (let n = 1; n <= TS_NMAX; n++) pts.push([n / 4, 400 * tsYield(c, n, z)])
    return pts
  }
  return [
    { name: 'z = −1 sd', points: mk(-sd, tsCoefs.value), color: colors.cyan },
    { name: 'z = 0', points: mk(0, tsCoefs.value), color: colors.accent, width: 2.5 },
    { name: 'z = +1 sd', points: mk(sd, tsCoefs.value), color: colors.magenta },
    { name: 'z = 0, λ = 0', points: mk(0, tsCoefsRN.value), color: colors.muted, dashed: true },
  ]
})
const tsLoadSeries = computed((): PlotSeries[] => {
  const mk = (c: { A: number[]; B: number[] }) => {
    const pts: [number, number][] = []
    for (let n = 1; n <= TS_NMAX; n++) pts.push([n / 4, -c.B[n] / n])
    return pts
  }
  return [
    { name: 'B_n with λ_z', points: mk(tsCoefs.value), color: colors.accent },
    { name: 'B_n with λ_z = 0', points: mk(tsCoefsRN.value), color: colors.muted, dashed: true },
  ]
})
const tsLoadMax = computed(() => Math.max(1.05, ...tsLoadSeries.value.flatMap(se => se.points.map(p => p[1]))) * 1.02)
const tsY40 = computed(() => 400 * tsYield(tsCoefs.value, TS_NMAX, 0))
const tsTermPrem = computed(() => tsY40.value - 400 * tsYield(tsCoefsRN.value, TS_NMAX, 0))

// ── Worked example 1: lognormal SDF moments (uses Section 3 sliders)
const lnSteps = computed((): ExampleStep[] => {
  const b = lnBeta.value, mu = lnMu.value, s = lnSig.value, g = lnGamma.value
  const a = lnCrraNow.value, t = lnTalNow.value
  const passes = a.cv >= lnSharpe.value
  return [
    { title: 'Log SDF is normal', text: 'Substituting (14.6.3) into the CRRA SDF gives (14.6.4), so $\\log m$ is normal with mean $\\log\\beta - \\gamma\\mu$ and variance $\\gamma^2\\sigma_c^2$:',
      latex: `\\gamma\\mu = ${fmt(g, 0)}\\times ${fmt(mu, 5)} = ${fmt(g * mu, 4)}, \\qquad \\gamma^2\\sigma_c^2 = (${fmt(g, 0)}\\times ${fmt(s, 4)})^2 = ${fmt((g * s) ** 2, 5)}` },
    { title: 'Mean of m (14.6.6)', text: 'Use $E e^{X} = e^{EX + \\mathrm{var}X/2}$:',
      latex: `E m = ${fmt(b, 3)}\\exp\\!\\left[-${fmt(g * mu, 4)} + \\tfrac12(${fmt((g * s) ** 2, 5)})\\right]`, result: `E m = ${fmt(a.Em, 4)} \\;\\Rightarrow\\; R_f = 1/Em = ${fmt(1 / a.Em, 4)}` },
    { title: 'Market price of risk (14.6.7)', latex: `\\frac{\\sigma(m)}{Em} = \\sqrt{e^{${fmt((g * s) ** 2, 5)}} - 1}`, result: `\\sigma(m)/Em = ${fmt(a.cv, 4)} \\;(\\approx \\gamma\\sigma_c = ${fmt(g * s, 4)})` },
    { title: 'Compare with the HJ bound', text: `The quarterly Sharpe ratio set by the slider is ${fmt(lnSharpe.value, 2)}. ${passes ? 'The CRRA SDF is volatile enough.' : 'The CRRA SDF is **not** volatile enough.'} Clearing the bound needs $\\gamma \\ge \\sqrt{\\ln(1+SR^2)}/\\sigma_c = ${fmt(lnGammaHJ.value, 1)}$.` },
    { title: 'Tallarini mean (14.7.19)', text: 'Risk-sensitive preferences keep the same $\\sigma(m)/Em$ but change the mean, since $\\gamma$ only enters through $\\sigma_c^2(2\\gamma-1)/2$:',
      latex: `E m = ${fmt(b, 3)}\\exp\\!\\left[-${fmt(mu, 5)} + \\tfrac{${fmt(s * s, 7)}}{2}(${fmt(2 * g - 1, 0)})\\right]`, result: `E m = ${fmt(t.Em, 4)} \\;\\Rightarrow\\; R_f = ${fmt(1 / t.Em, 4)}` },
  ]
})

// ── Worked example 2: two-period yield by hand (uses Section 4 sliders)
const tsSteps = computed((): ExampleStep[] => {
  const d0 = tsDelta0.value, phi = tsPhi.value, C = tsC.value, l0 = tsLam0.value, lz = tsLamZ.value
  const A1 = -d0, B1 = -TS_DELTA1
  const A2 = A1 + B1 * (-C * l0) + 0.5 * B1 * B1 * C * C - d0
  const B2 = B1 * (phi - C * lz) - TS_DELTA1
  const z = tsZsd.value
  const y2 = -(A2 + B2 * z) / 2
  return [
    { title: 'Start the recursion', text: 'A zero-maturity bond pays 1, so $\\bar A_0 = \\bar B_0 = 0$. One step of (14.11.14)–(14.11.15), or directly (14.11.12):',
      latex: `\\bar A_1 = -\\delta_0 = ${fmt(A1, 4)}, \\qquad \\bar B_1 = -\\delta_1 = ${fmt(B1, 0)}` },
    { title: 'Second step for the intercept', text: 'With $\\mu = 0$ the risk-adjusted drift is $-C\\lambda_0$:',
      latex: `\\bar A_2 = \\bar A_1 + \\bar B_1(-C\\lambda_0) + \\tfrac12 \\bar B_1^2 C^2 - \\delta_0 = ${fmt(A1, 4)} ${B1 * (-C * l0) >= 0 ? '+' : '-'} ${fmt(Math.abs(B1 * C * l0), 6)} + ${fmt(0.5 * C * C, 8)} - ${fmt(d0, 4)}`,
      result: `\\bar A_2 = ${fmt(A2, 6)}` },
    { title: 'Second step for the loading', latex: `\\bar B_2 = \\bar B_1(\\phi - C\\lambda_z) - \\delta_1 = -(${fmt(phi, 3)} - ${fmt(C * lz, 4)}) - 1`, result: `\\bar B_2 = ${fmt(B2, 4)}` },
    { title: 'Yield at z = +1 sd', text: `Take $z_t = ${fmt(z, 5)}$ (one unconditional standard deviation $C/\\sqrt{1-\\phi^2}$). By (14.11.16),`,
      latex: `y_t(2) = -\\frac{\\bar A_2 + \\bar B_2 z_t}{2} = -\\frac{${fmt(A2, 6)} ${B2 * z >= 0 ? '+' : '-'} ${fmt(Math.abs(B2 * z), 6)}}{2}`, result: `y_t(2) = ${fmt(y2, 6)}\\;\\text{per quarter} = ${fmt(400 * y2, 3)}\\%\\;\\text{a year}` },
    { title: 'Term premium', text: `The one-period yield is $r_t = \\delta_0 + z_t = ${fmt(d0 + z, 5)}$ (${fmt(400 * (d0 + z), 3)}% a year). Setting $\\lambda_0 = \\lambda_z = 0$ in the two steps above shows that risk prices shift the two-period yield by exactly $-C\\lambda_t/2$, where $\\lambda_t = \\lambda_0 + \\lambda_z z_t$:`,
      latex: `-\\tfrac12 C\\lambda_t = -\\tfrac12 (${fmt(C, 4)})(${fmt(l0 + lz * z, 4)})`, result: `${fmt(-0.5 * C * (l0 + lz * z), 6)}\\;\\text{per quarter} = ${fmt(-200 * C * (l0 + lz * z), 3)}\\%\\;\\text{a year}` },
  ]
})
</script>

<template>
  <div class="chapter-page">
    <header class="ch-header">
      <div class="ch-num mono">Chapter 14</div>
      <h1 class="ch-title">Asset Pricing Empirics</h1>
      <p class="ch-subtitle">Equity premium puzzle, Hansen-Jagannathan bounds, CRRA limits</p>
    </header>

    <ChapterIntro
      overview="Chapter 14 tests asset pricing models against data. It covers the predictability of excess returns (the dividend-price ratio forecasts returns), term structure models, and the empirical properties of the stochastic discount factor. The main lesson: equilibrium models are heavily constrained by observable asset prices — a useful discipline."
      :keyIdeas="[
        'Return predictability: the dividend-price ratio D/P predicts future excess returns at long horizons. High D/P (cheap stocks) predicts high future returns — consistent with rational variation in risk premia, but hard to reconcile with the random walk hypothesis.',
        'The Hansen-Jagannathan bound: σ(m)/E(m) ≥ |E(R^e)|/σ(R^e) — the coefficient of variation of the SDF must be at least as large as the Sharpe ratio of any traded asset. Observed Sharpe ratios are large, constraining the SDF severely.',
        'The term structure of interest rates is governed by expectations of future short rates plus term premia. The expectations hypothesis (term premia are zero) is empirically rejected — long bonds consistently earn excess returns.',
        'GMM (Generalized Method of Moments) is the standard estimator for Euler equation models. It does not require full distributional assumptions — just the moment conditions E[m_{t+1}R_{t+1} - 1] = 0 for each asset.'
      ]"
    />

    <!-- ═══════════════════════════════════════════════════════════ -->
    <!-- SECTION 1: EQUITY PREMIUM PUZZLE -->
    <!-- ═══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">
        Equity Premium Puzzle (Mehra-Prescott 1985)
        <span class="section-badge">FLAGSHIP VISUALIZATION</span>
      </h2>
      <p class="section-desc">
        In a 2-state Markov endowment economy with CRRA utility, the equity premium EP = E[R_e] − R_f
        is tiny for plausible risk aversion (σ ≤ 10). Matching the historical US premium of ~6% requires
        σ ≈ 30–50 — far outside the range consistent with consumption behavior. Meanwhile, the risk-free rate
        at high σ collapses to implausible levels (the "risk-free rate puzzle").
      </p>

      <div class="eq-row">
        <EquationCard
          :latex="'R_f(s) = \\dfrac{1}{\\sum_{s\'} \\Pi(s,s\')\\,\\beta\\, g(s\')^{-\\sigma}}'"
          label="Risk-free rate"
          description="Euler eq. for riskless bond; falls sharply with σ"
          purpose="Gives the equilibrium risk-free rate as a function of the expected inverse SDF."
          intuition="R_f is the reciprocal of the expected SDF. Higher risk aversion σ or lower expected consumption growth both raise E[m] and lower R_f. The risk-free rate puzzle: matching the equity premium with high σ drives R_f to implausibly low levels."
          notation="R_f(s) — risk-free gross return in state s; Π(s,s') — transition probability; β — discount factor; g(s') — consumption growth; σ — CRRA"
        />
        <EquationCard
          :latex="'\\mathrm{EP}(s) = E_s[R_e] - R_f(s) = \\dfrac{\\mathrm{Cov}_s(m, R_e)}{E_s[m]}'"
          label="Equity premium"
          :color="colors.yellow"
          :highlight="true"
          description="Puzzle: historical EP ≈ 6% requires σ ≈ 30–50"
          purpose="Decomposes the equity premium into the covariance between the SDF and equity returns — the price of risk times the quantity of risk."
          intuition="The equity premium equals -Cov(m, R_e)/E[m]. Stocks pay off in booms (low m), so they co-vary negatively with m — investors demand compensation. With smooth consumption (low Cov), the model-implied premium is tiny, creating the equity premium puzzle."
          notation="EP(s) — equity premium in state s; E_s[R_e] — expected equity return; R_f — risk-free rate; Cov_s(m, R_e) — covariance of SDF with equity return; E_s[m] — expected SDF"
        />
        <EquationCard
          :latex="'m_{t+1} = \\beta\\left(\\frac{c_{t+1}}{c_t}\\right)^{-\\sigma} = \\beta\\, g_{t+1}^{-\\sigma}'"
          label="CRRA stochastic discount factor"
          :color="colors.cyan"
          purpose="The specific form of the SDF under constant relative risk aversion (CRRA) preferences."
          intuition="With CRRA, the SDF is a power function of consumption growth. This means the volatility of m scales with σ. To match observed Sharpe ratios, we need σ(m)/E[m] ≥ 0.5, but observed consumption growth is too smooth — the heart of the equity premium puzzle."
          notation="m_{t+1} — SDF; β — discount factor; c_{t+1}/c_t = g_{t+1} — consumption growth; σ — coefficient of relative risk aversion"
        />
      </div>

      <div class="eq-grid">
        <EquationCard
          latex="1 = \beta E_t \left[ (1 + r_{t+1}^i) \frac{u'(C_{t+1})}{u'(C_t)} \right], \quad i = s, b"
          label="14.3.1 — Euler equation"
          tag="14.3.1"
          description="Fundamental asset pricing restriction: expected return times SDF equals 1"
          purpose="The optimality condition that must hold for both stocks (i=s) and bonds (i=b) simultaneously in equilibrium."
          intuition="This single equation must hold for every asset class. The equity premium puzzle arises because stocks and bonds both satisfy this equation, but doing so simultaneously requires either implausibly high risk aversion or a highly volatile SDF."
          notation="β — discount factor; r^s — equity return; r^b — bond return; u'(C) — marginal utility; E_t — conditional expectation"
        />
        <EquationCard
          latex="\log(1+r^s) - \log(1+r^b) = \gamma\operatorname{cov}(\varepsilon_s, \varepsilon_c) - \operatorname{cov}(\varepsilon_b, \varepsilon_c)"
          label="14.3.6 — Equity premium formula"
          tag="14.3.6"
          description="Under lognormality: equity premium proportional to γ × cov(stock return, consumption growth)"
          :color="colors.yellow"
          purpose="Decomposes the log equity premium into the covariance of equity returns and bond returns with consumption growth."
          intuition="The equity premium equals γ·Cov(ε_s, ε_c) - Cov(ε_b, ε_c). If equity returns are uncorrelated with consumption (ε_s ⊥ ε_c), the premium is zero regardless of risk aversion — the puzzle is that empirically equity and consumption co-move little but the premium is large."
          notation="γ — coefficient of relative risk aversion; ε_s — equity return innovation; ε_b — bond return innovation; ε_c — consumption growth innovation; Cov — covariance"
        />
        <EquationCard
          latex="E_t R_{t+1} \leq R_{f,t+1} + \left( \frac{\sigma_t(m_{t+1})}{E_t m_{t+1}} \right) \sigma_t(R_{t+1})"
          label="14.4.3 — Hansen-Jagannathan inequality"
          tag="14.4.3"
          description="Cauchy-Schwarz bound: Sharpe ratio ≤ coefficient of variation of SDF"
          :color="colors.magenta"
          :highlight="true"
          purpose="Bounds the expected return on any asset by the risk-free rate plus the market price of risk times the return's volatility, using only q_t = E_t(m_{t+1}p_{t+1}) and the Cauchy-Schwarz inequality."
          intuition="Write the pricing condition for a return as 1 = E_t m E_t R + cov_t(m, R); since the correlation cannot be below −1, the excess expected return per unit of standard deviation cannot exceed σ_t(m)/E_t m. That ratio is the market price of risk. Observed Sharpe ratios near 0.5 therefore require a very volatile SDF — far more volatile than smooth aggregate consumption delivers with moderate risk aversion."
          notation="E_t R_{t+1} — conditional expected gross return on the asset; R_{f,t+1} — gross risk-free return, with R_{f,t+1}^{-1} = E_t m_{t+1}; m_{t+1} — stochastic discount factor; \sigma_t(\cdot) — conditional standard deviation; \sigma_t(m_{t+1})/E_t m_{t+1} — market price of risk"
        />
        <EquationCard
          latex="y = m_{t+1} \equiv \frac{\beta u'(C_{t+1})}{u'(C_t)}"
          label="14.5.4 — Admissible SDF"
          tag="14.5.4"
          description="Structural SDF from CRRA model; any valid pricing kernel must satisfy HJ bound"
          :color="colors.cyan"
          purpose="Identifies the consumption-based candidate for the stochastic discount factor y: the representative agent's intertemporal marginal rate of substitution."
          intuition="Structural models say the SDF is β u'(C_{t+1})/u'(C_t); Hansen and Jagannathan instead treat y as unknown and ask which (mean, volatility) pairs are consistent with observed prices. Plugging this structural m_{t+1} into the bound is a test of the model: it must price assets and be volatile enough. With CRRA utility it becomes β(C_{t+1}/C_t)^{-γ}, whose volatility is roughly γ times consumption-growth volatility."
          notation="y — a stochastic discount factor (scalar random variable pricing all payoffs); m_{t+1} — intertemporal marginal rate of substitution; \beta — discount factor; u'(C_t) — marginal utility of consumption at t; C_t — aggregate consumption"
        />
      </div>

      <div class="slider-grid">
        <SliderControl v-model="sigma" :min="0.5" :max="40" :step="0.5"  label="\sigma \text{ (risk aversion)}" />
        <SliderControl v-model="beta"  :min="0.90" :max="0.99" :step="0.005" label="\beta" />
        <SliderControl v-model="gH"    :min="1.00" :max="1.06" :step="0.002" label="g_H \text{ (high growth)}" />
        <SliderControl v-model="gL"    :min="0.94" :max="1.00" :step="0.002" label="g_L \text{ (low growth)}" />
        <SliderControl v-model="pHH"   :min="0.50" :max="0.99" :step="0.01"  label="P(H|H)" />
        <SliderControl v-model="pLL"   :min="0.50" :max="0.99" :step="0.01"  label="P(L|L)" />
      </div>

      <div class="chart-row">
        <!-- Stat cards -->
        <div class="stats-col">
          <div class="stat-card">
            <div class="stat-label">Equity premium (avg)</div>
            <div class="stat-val" :style="{ color: colors.yellow }">{{ currentEP }}%</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">R_f net return (avg)</div>
            <div class="stat-val" :style="{ color: currentRf < 0 ? colors.accent : colors.cyan }">
              {{ currentRf.toFixed(2) }}%
            </div>
          </div>
          <div class="stat-card hint-card">
            <div class="stat-label">Historical EP target</div>
            <div class="stat-val" style="color: var(--muted)">~ 6 %</div>
          </div>
          <div class="stat-card hint-card">
            <div class="stat-label">Historical R_f target</div>
            <div class="stat-val" style="color: var(--muted)">~ 1 %</div>
          </div>
          <div class="stat-card" style="grid-column: span 2">
            <div class="stat-label">To match EP = 6%, σ must be ≈</div>
            <div class="stat-val" :style="{ color: colors.magenta }">{{ sigmaStar.toFixed(0) }}</div>
          </div>
        </div>

        <!-- Main chart: EP and R_f vs σ -->
        <div class="chart-panel">
          <div class="chart-title">Equity premium &amp; risk-free rate vs. σ (risk aversion)</div>
          <svg viewBox="0 0 520 280" style="width:100%; height:auto">
            <g :transform="`translate(${ppM.left},${ppM.top})`">
              <!-- Grid -->
              <line v-for="t in ppXTicks" :key="`xg${t}`"
                :x1="ppXSc(t)" :x2="ppXSc(t)" y1="0" :y2="ppIH"
                stroke="var(--border)" stroke-width="1" />
              <line v-for="t in ppYTicks" :key="`yg${t}`"
                x1="0" :x2="ppIW" :y1="ppYSc(t)" :y2="ppYSc(t)"
                stroke="var(--border)" stroke-width="1" />

              <!-- Zero line -->
              <line x1="0" :x2="ppIW" :y1="zeroY" :y2="zeroY"
                stroke="var(--muted)" stroke-width="1" stroke-dasharray="3,3" opacity="0.6" />

              <!-- Historical EP = 6% reference -->
              <line x1="0" :x2="ppIW" :y1="ep6Y" :y2="ep6Y"
                :stroke="colors.yellow" stroke-width="1" stroke-dasharray="5,4" opacity="0.7" />
              <text :x="ppIW - 4" :y="ep6Y - 4" text-anchor="end" font-size="9" :fill="colors.yellow" opacity="0.9">
                EP=6% (hist.)
              </text>

              <!-- Historical R_f = 1% reference -->
              <line x1="0" :x2="ppIW" :y1="rf1Y" :y2="rf1Y"
                :stroke="colors.cyan" stroke-width="1" stroke-dasharray="5,4" opacity="0.7" />
              <text :x="ppIW - 4" :y="rf1Y + 11" text-anchor="end" font-size="9" :fill="colors.cyan" opacity="0.9">
                R_f=1% (hist.)
              </text>

              <!-- Equity premium curve -->
              <path :d="epPath" fill="none" :stroke="colors.yellow" stroke-width="2.5" />
              <!-- R_f curve -->
              <path :d="rfPath" fill="none" :stroke="colors.cyan" stroke-width="2.5" />

              <!-- Current σ marker -->
              <line :x1="sigX" :x2="sigX" y1="0" :y2="ppIH"
                :stroke="colors.accent" stroke-width="1.5" stroke-dasharray="4,3" />

              <!-- Axes -->
              <g :transform="`translate(0,${ppIH})`">
                <line :x1="0" :x2="ppIW" stroke="var(--border)" />
                <text v-for="t in ppXTicks" :key="`xt${t}`"
                  :x="ppXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t }}</text>
                <text :x="ppIW/2" y="32" text-anchor="middle" font-size="10" fill="var(--muted)">σ (CRRA risk aversion)</text>
              </g>
              <g>
                <line x1="0" x2="0" y1="0" :y2="ppIH" stroke="var(--border)" />
                <text v-for="t in ppYTicks" :key="`yt${t}`"
                  x="-6" :y="ppYSc(t)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
                <text x="-44" :y="ppIH/2" text-anchor="middle" font-size="10" fill="var(--muted)"
                  :transform="`rotate(-90,-44,${ppIH/2})`">return (%)</text>
              </g>

              <!-- Legend -->
              <g :transform="`translate(${ppIW - 112}, 4)`">
                <rect width="112" height="42" fill="var(--panel)" rx="3" opacity="0.92" />
                <line x1="6" y1="12" x2="22" y2="12" :stroke="colors.yellow" stroke-width="2" />
                <text x="26" y="15" font-size="9" fill="var(--muted)">Equity premium</text>
                <line x1="6" y1="28" x2="22" y2="28" :stroke="colors.cyan" stroke-width="2" />
                <text x="26" y="31" font-size="9" fill="var(--muted)">R_f net return</text>
              </g>
            </g>
          </svg>
          <p class="chart-note">
            The yellow curve (EP) barely rises above zero for σ ≤ 10. Matching the 6% historical premium
            requires σ ≈ {{ sigmaStar.toFixed(0) }}. At that σ, R_f turns negative — the risk-free rate
            puzzle. Adjust β and growth parameters to see how the puzzle shifts.
          </p>
        </div>
      </div>
    </section>

    <!-- ═══════════════════════════════════════════════════════════ -->
    <!-- SECTION 2: HANSEN-JAGANNATHAN BOUNDS -->
    <!-- ═══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Hansen-Jagannathan Bounds</h2>
      <p class="section-desc">
        Hansen &amp; Jagannathan (1991) derive a lower bound on SDF volatility that any valid pricing
        kernel must satisfy. The CRRA model traces a curve in (E[m], σ(m)/E[m]) space; the historical
        Sharpe ratio of ~0.5 sets the minimum height. The curve must lie above the dashed bound line —
        but for plausible σ it falls far below.
      </p>

      <div class="eq-row">
        <EquationCard
          :latex="'\\frac{\\sigma(m)}{E[m]} \\geq \\frac{|E[R_e] - R_f|}{\\sigma(R_e)} = \\text{Sharpe ratio}'"
          label="Hansen-Jagannathan bound"
          :highlight="true"
          description="Any valid SDF must have at least this coefficient of variation"
          purpose="States the Hansen-Jagannathan volatility bound in unconditional form: the coefficient of variation of any admissible SDF must be at least the Sharpe ratio of any traded excess return."
          intuition="It is the unconditional counterpart of (14.4.3), rearranged so asset-market data alone (here a historical Sharpe ratio of about 0.5, the dashed line in the chart) put a floor under σ(m)/E[m]. A candidate SDF passes only if its point lies above that line. The CRRA curve rises with risk aversion σ, but clears the bound only for implausibly large σ — the equity premium puzzle in Hansen-Jagannathan form."
          notation="m — stochastic discount factor; \sigma(m) — standard deviation of m; E[m] — mean of m (price of a sure unit payoff); E[R_e] — expected gross equity return; R_f — gross risk-free return; \sigma(R_e) — standard deviation of the equity return"
        />
        <EquationCard
          :latex="'E[m] = \\beta\\sum_s \\pi_s\\, g_s^{-\\sigma},\\quad \\sigma(m)^2 = \\beta^2 \\sum_s \\pi_s g_s^{-2\\sigma} - E[m]^2'"
          label="CRRA SDF moments"
          :color="colors.magenta"
          description="Mean and variance of the CRRA stochastic discount factor when gross consumption growth follows the two-state Markov chain, using its stationary distribution."
          purpose="Computes the (E[m], σ(m)) pair that the CRRA model implies for each risk aversion σ, which the chart plots against the Hansen-Jagannathan bound."
          intuition="In state s the SDF is m_s = β g_s^{-σ}, so its spread across states depends on how different g_H and g_L are and on σ. Raising σ widens the gap between low-growth and high-growth SDF values (more volatility) but also moves E[m], so the curve sweeps sideways as well as up — this is Weil's risk-free rate puzzle showing up next to the equity premium puzzle. Widening the gap between g_H and g_L raises σ(m) for any given σ."
          notation="m — stochastic discount factor; E[m] — unconditional mean of m; \sigma(m) — standard deviation of m; \beta — discount factor; \pi_s — stationary probability of growth state s; g_s — gross consumption growth C_{t+1}/C_t in state s; \sigma — coefficient of relative risk aversion"
        />
      </div>

      <div class="eq-grid">
        <EquationCard
          latex="m_{t+1} = \beta \left( \frac{C_{t+1}}{C_t} \right)^{-\gamma}"
          label="14.6.1 — CRRA SDF (levels)"
          tag="14.6.1"
          description="Time-separable CRRA: the pricing kernel is power function of consumption ratio"
          :color="colors.cyan"
          purpose="Specializes the structural SDF (14.5.4) to CRRA utility, giving the benchmark kernel that the chapter confronts with the Hansen-Jagannathan bound."
          intuition="The SDF falls when consumption grows and rises when it shrinks, so assets that pay off in recessions are valuable. One parameter γ governs both how much the SDF responds to consumption risk and how much consumers dislike unsmooth consumption over time. With smooth aggregate consumption growth, only very large γ makes m volatile enough — and large γ also distorts E[m], hence the risk-free rate."
          notation="m_{t+1} — stochastic discount factor; \beta — discount factor; C_{t+1}/C_t — gross aggregate consumption growth; \gamma — coefficient of relative risk aversion"
        />
        <EquationCard
          latex="Em_{t+1} = \beta \exp\!\left[-\gamma \mu + \frac{\sigma_c^2 \gamma^2}{2}\right]"
          label="14.6.6 — Mean SDF (lognormal)"
          tag="14.6.6"
          description="Under lognormal consumption growth; Jensen's inequality term raises E[m]"
          purpose="Gives the mean of the CRRA SDF when log consumption is a random walk with drift, i.e. the reciprocal of the gross risk-free rate."
          intuition="Since log m_{t+1} = log β − γμ − γσ_c ε_{t+1} is normal, E[m] = exp(mean + variance/2). The −γμ term says faster expected growth lowers E[m] and raises the risk-free rate (consumers want to borrow against a richer future); the +γ²σ_c²/2 term is precautionary saving, which pushes E[m] up. Because γ enters both, raising γ to fit the equity premium sends E[m] far from the data — Weil's risk-free rate puzzle."
          notation="Em_{t+1} — mean stochastic discount factor (= 1/R_f); \beta — discount factor; \gamma — coefficient of relative risk aversion; \mu — mean log consumption growth; \sigma_c — standard deviation of log consumption growth"
        />
        <EquationCard
          latex="V_t = W(C_t,\, \zeta(V_{t+1}))"
          label="14.7.1 — Epstein-Zin recursion"
          tag="14.7.1"
          description="Non-expected utility: separates risk aversion γ from the intertemporal elasticity of substitution 1/η"
          :color="colors.yellow"
          purpose="Defines Kreps-Porteus / Epstein-Zin recursive preferences, in which today's value aggregates current consumption with a certainty equivalent of tomorrow's value."
          intuition="Risk attitudes live in the certainty equivalent ζ(V_{t+1}) = f^{-1}(E_t f(V_{t+1})), governed by γ, while intertemporal substitution lives in the aggregator W, with elasticity 1/η. Separating the two lets γ be raised to fit the equity premium without dragging the risk-free rate along. Tallarini (2000) used η = 1 to push the (E[m], σ(m)) pair toward the HJ bound; setting γ = η recovers time-separable power utility."
          notation="V_t — continuation value (lifetime utility) at t; W — aggregator function, CES with parameter η so 1/η is the intertemporal elasticity of substitution; C_t — consumption at t; \zeta(V_{t+1}) — certainty equivalent of next period's random value, with risk aversion γ"
        />
        <EquationCard
          latex="\phi(p) = E(yp) \quad \forall p \in P"
          label="14.5.2 — Inner product pricing"
          tag="14.5.2"
          description="Law of one price: price functional is inner product with any valid stochastic discount factor y"
          :color="colors.magenta"
          purpose="Represents the linear pricing functional implied by the law of one price as an expectation of the payoff times a stochastic discount factor (Riesz representation)."
          intuition="If portfolios with the same payoff cost the same, prices are linear in payoffs, and any linear functional can be written as E(yp) for some random variable y. Then φ(p) = E(y)E(p) + cov(y, p): a payoff is worth more when it pays off in high-y states. With incomplete markets many y work, which is why Hansen and Jagannathan characterize the whole admissible set by bounds on its mean and variance."
          notation="\phi(p) — price of payoff p; p — random payoff; P — space of traded payoffs (portfolios of primitive securities); y — stochastic discount factor; E(\cdot) — expectation"
        />
      </div>

      <div class="chart-row">
        <div class="chart-panel">
          <div class="chart-title">
            HJ bound: σ(m)/E[m] vs E[m] — CRRA curve must clear the dashed line
          </div>
          <svg viewBox="0 0 440 280" style="width:100%; height:auto">
            <g :transform="`translate(${hjM.left},${hjM.top})`">
              <!-- Grid -->
              <line v-for="t in hjXTicks" :key="`hxg${t}`"
                :x1="hjXSc(t)" :x2="hjXSc(t)" y1="0" :y2="hjIH"
                stroke="var(--border)" stroke-width="1" />
              <line v-for="t in hjYTicks" :key="`hyg${t}`"
                x1="0" :x2="hjIW" :y1="hjYSc(t)" :y2="hjYSc(t)"
                stroke="var(--border)" stroke-width="1" />

              <!-- HJ bound: minimum σ(m)/E[m] = 0.5 -->
              <line x1="0" :x2="hjIW" :y1="hjBoundY" :y2="hjBoundY"
                :stroke="colors.accent" stroke-width="2" stroke-dasharray="6,4" />
              <text :x="hjIW - 4" :y="hjBoundY - 5" text-anchor="end"
                font-size="9" :fill="colors.accent">HJ bound (SR=0.5)</text>

              <!-- Shaded "feasible" region above bound -->
              <rect x="0" :y="0" :width="hjIW" :height="hjBoundY"
                :fill="colors.cyan" opacity="0.06" />

              <!-- CRRA curve -->
              <path :d="hjPath" fill="none" :stroke="colors.cyan" stroke-width="2.5" />

              <!-- Current σ dot -->
              <circle
                :cx="hjXSc(hjCurrentPt.Em)"
                :cy="hjYSc(hjCurrentPt.cv)"
                r="6" :fill="colors.accent" stroke="var(--bg)" stroke-width="2" />

              <!-- Axes -->
              <g :transform="`translate(0,${hjIH})`">
                <line x1="0" :x2="hjIW" stroke="var(--border)" />
                <text v-for="t in hjXTicks" :key="`hxt${t}`"
                  :x="hjXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t.toFixed(3) }}</text>
                <text :x="hjIW/2" y="32" text-anchor="middle" font-size="10" fill="var(--muted)">E[m] (mean SDF)</text>
              </g>
              <g>
                <line x1="0" x2="0" y1="0" :y2="hjIH" stroke="var(--border)" />
                <text v-for="t in hjYTicks" :key="`hyt${t}`"
                  x="-6" :y="hjYSc(t)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t.toFixed(2) }}</text>
                <text x="-44" :y="hjIH/2" text-anchor="middle" font-size="10" fill="var(--muted)"
                  :transform="`rotate(-90,-44,${hjIH/2})`">σ(m)/E[m]</text>
              </g>
            </g>
          </svg>
          <p class="chart-note">
            The cyan curve traces σ(m)/E[m] as σ increases (low σ at right, high σ at left).
            For plausible σ (≤ 10), the CRRA model sits far below the HJ bound (dashed).
            The blue dot marks current σ = {{ sigma }}. Shaded area = feasible region (above bound).
          </p>
        </div>

        <!-- HJ stats -->
        <div class="stats-col" style="min-width:200px">
          <div class="stat-card">
            <div class="stat-label">E[m] at current σ</div>
            <div class="stat-val" :style="{ color: colors.cyan }">{{ hjCurrentPt.Em.toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">σ(m)/E[m]</div>
            <div class="stat-val" :style="{ color: hjCurrentPt.cv >= HIST_SHARPE ? colors.green : colors.accent }">
              {{ hjCurrentPt.cv.toFixed(4) }}
            </div>
          </div>
          <div class="stat-card hint-card">
            <div class="stat-label">HJ bound (hist. SR)</div>
            <div class="stat-val" style="color: var(--muted)">0.500</div>
          </div>
          <div class="stat-card" :style="{ borderLeft: `3px solid ${hjCurrentPt.cv >= HIST_SHARPE ? colors.green : colors.accent}` }">
            <div class="stat-label">Bound satisfied?</div>
            <div class="stat-val" :style="{ color: hjCurrentPt.cv >= HIST_SHARPE ? colors.green : colors.accent }">
              {{ hjCurrentPt.cv >= HIST_SHARPE ? 'YES' : 'NO' }}
            </div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Min σ to satisfy bound</div>
            <div class="stat-val" :style="{ color: colors.magenta }">{{ sigmaStar.toFixed(1) }}</div>
          </div>
        </div>
      </div>
    </section>

    <!-- Cross-link -->
    <div class="crosslink-card">
      <div class="crosslink-header">
        <span class="crosslink-icon">→</span>
        <span class="crosslink-label">Robustness Channel (Ch 5 RBLQ) and Credibility (Ch 25)</span>
      </div>
      <p class="crosslink-body">
        Hansen-Sargent robust control (Ch 5) resolves the HJ puzzle endogenously: the agent's
        uncertainty aversion generates a large effective SDF dispersion without requiring extreme σ.
        In the Roman monetary model, the same mechanism operates in reverse — a government that
        cannot commit faces a wider set of "worst-case" equilibria, compressing the sustainable
        policy set Ω from Ch 25.
      </p>
      <div class="crosslink-badges">
        <span class="xlink-badge">Ch 5: Robust LQ</span>
        <span class="xlink-badge">Ch 13: Lucas tree</span>
        <span class="xlink-badge">Ch 25: Chang model</span>
      </div>
    </div>

    <!-- SECTION 3: LOGNORMAL SDF — CRRA vs TALLARINI, COST OF FLUCTUATIONS -->
    <section class="section">
      <h2 class="section-title">Random-Walk Consumption: CRRA vs. Risk-Sensitive Preferences <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        Let log consumption be a random walk with drift, c<sub>t+1</sub> − c<sub>t</sub> = μ + σ<sub>c</sub>ε<sub>t+1</sub> (14.6.3), with
        quarterly μ ≈ 0.005 and σ<sub>c</sub> ≈ 0.005. Raising γ makes the SDF more volatile under either preference specification,
        but with time-separable CRRA utility it also drags E(m) down, so the implied risk-free rate explodes. Under Tallarini’s
        risk-sensitive preferences E(m) hardly moves. In the left panel an admissible SDF must lie in the shaded cone
        σ(m) ≥ SR·E(m) and, to match a 1% annual risk-free rate, near the dashed vertical line E(m) = 1/R<sub>f</sub>.
        The right panel shows the welfare cost of the same consumption risk (14.9.3).
      </p>
      <div class="eq-grid">
        <EquationCard :latex="'\\sigma(m) = E(m)\\left\\{\\exp\\left[\\sigma_c^2\\gamma^2\\right]-1\\right\\}^{1/2}'" label="14.6.7 — Volatility of the CRRA SDF" tag="14.6.7"
          purpose="Gives the standard deviation of the lognormal CRRA SDF, so σ(m)/E(m) can be compared directly with the Hansen-Jagannathan bound."
          intuition="The ratio σ(m)/E(m) depends only on γσ_c and is roughly equal to it. With σ_c = 0.005 a quarter, a quarterly Sharpe ratio of 0.25 needs γ near 50."
          notation="σ(m) — standard deviation of the SDF; E(m) — its mean; σ_c — std of log consumption growth; γ — risk aversion" />
        <EquationCard :latex="'Em = \\beta\\exp\\left[-\\gamma\\mu + \\frac{\\sigma_c^2\\gamma^2}{2}\\right]'" label="14.6.6 — Mean of the CRRA SDF" tag="14.6.6" :color="colors.cyan"
          purpose="Mean of the SDF, equal to the price of a one-period riskless bond, 1/R_f."
          intuition="The −γμ term dominates for moderate γ: consumers who dislike unsmooth consumption want to borrow against growth, which needs a high interest rate. Large γ therefore pushes E(m) far below 1 (the risk-free rate puzzle) before the convexity term eventually turns it back."
          notation="β — discount factor; μ — mean log consumption growth; σ_c — its std; γ — CRRA coefficient" />
        <EquationCard :latex="'Em = \\beta\\exp\\left[-\\mu + \\frac{\\sigma_c^2}{2}(2\\gamma - 1)\\right]'" label="14.7.19 — Mean of Tallarini’s SDF" tag="14.7.19" :color="colors.yellow"
          purpose="Mean SDF when the intertemporal elasticity of substitution is fixed at 1 and γ only governs attitudes to risk."
          intuition="γ now enters only through the small term σ_c²γ, so the riskless rate stays plausible while σ(m)/E(m) ≈ γσ_c rises with γ. The curve in the left panel goes nearly straight up."
          notation="β — discount factor; μ — mean log consumption growth; σ_c — its std; γ — risk-sensitivity parameter, related to θ by (14.7.5)" />
        <EquationCard :latex="'c_0 - c_0^d = \\left(\\frac{\\beta}{1-\\beta}\\right)\\frac{\\gamma\\sigma_c^2}{2}'" label="14.9.3 — Cost of aggregate fluctuations" tag="14.9.3" :color="colors.magenta"
          purpose="How much higher initial log consumption must be on the risky path to make the consumer indifferent to a deterministic path with the same mean growth (14.9.1)."
          intuition="The per-period penalty γσ_c²/2 is tiny, but under risk-sensitive preferences it is capitalized by β/(1−β) ≈ 200 for quarterly β = 0.995. The γ that Tallarini needs to fit the market price of risk therefore implies large welfare costs."
          notation="c_0 — log initial consumption on the risky path; c_0^d — on the deterministic path; β — discount factor; γ — risk sensitivity; σ_c — std of log consumption growth" />
      </div>
      <div class="chart-row">
        <div class="slider-grid">
          <SliderControl v-model="lnGamma" :min="1" :max="250" :step="1" label="\gamma" />
          <SliderControl v-model="lnBeta" :min="0.98" :max="0.999" :step="0.001" label="\beta" />
          <SliderControl v-model="lnMu" :min="0" :max="0.01" :step="0.0005" label="\mu" />
          <SliderControl v-model="lnSig" :min="0.002" :max="0.01" :step="0.0005" label="\sigma_c" />
          <SliderControl v-model="lnSharpe" :min="0.1" :max="0.5" :step="0.01" label="\text{Sharpe ratio (HJ)}" />
        </div>
        <div class="stats-col">
          <div class="stat-card"><div class="stat-label">σ(m)/E(m) (both)</div><div class="stat-val" :style="{ color: lnCrraNow.cv >= lnSharpe ? colors.green : colors.accent }">{{ fmt(lnCrraNow.cv, 4) }}</div></div>
          <div class="stat-card"><div class="stat-label">γ needed for HJ bound</div><div class="stat-val" :style="{ color: colors.green }">{{ fmt(lnGammaHJ, 1) }}</div></div>
          <div class="stat-card"><div class="stat-label">R_f − 1, CRRA (per quarter)</div><div class="stat-val" :style="{ color: colors.cyan }">{{ fmt(100 * (1 / lnCrraNow.Em - 1), 2) }}%</div></div>
          <div class="stat-card"><div class="stat-label">R_f − 1, Tallarini (per quarter)</div><div class="stat-val" :style="{ color: colors.yellow }">{{ fmt(100 * (1 / lnTalNow.Em - 1), 2) }}%</div></div>
          <div class="stat-card"><div class="stat-label">cost c₀ − c₀ᵈ (14.9.3)</div><div class="stat-val" :style="{ color: colors.magenta }">{{ fmt(100 * lnCostNow, 2) }}%</div></div>
        </div>
      </div>
      <div class="two-charts">
        <PlotXY :series="lnHJSeries" :markers="lnHJMarkers" :x-domain="lnHJDomain" :y-domain="[0, lnHJYMax]"
          :vlines="[{ value: 1 / 1.0025, label: '1/R_f', color: colors.muted, dashed: true }]"
          x-label="E(m)" y-label="σ(m)" title="SDF mean and volatility as γ runs from 1 to 250" legend="bottom-left" />
        <PlotXY :series="lnCostSeries" :vlines="[{ value: lnGamma, label: 'γ', color: colors.accent }]"
          :markers="[{ x: lnGamma, y: 100 * lnCostNow, label: fmt(100 * lnCostNow, 1) + '%', color: colors.magenta }]"
          x-label="γ" y-label="100·(c₀ − c₀ᵈ), percent" title="Cost of consumption fluctuations (14.9.3)" legend="none" :x-domain="[1, 250]" />
      </div>
    </section>

    <!-- SECTION 4: AFFINE TERM STRUCTURE -->
    <section class="section">
      <h2 class="section-title">Affine Term Structure of Yields <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        Section 14.11 prices zero-coupon bonds with an exponential-affine SDF. With one state variable z<sub>t</sub> (the short rate’s
        deviation from δ<sub>0</sub>, so δ<sub>1</sub> = 1 and μ = 0) and risk prices λ<sub>t</sub> = λ<sub>0</sub> + λ<sub>z</sub>z<sub>t</sub>, the
        recursions (14.11.14)–(14.11.15) deliver log bond prices for every maturity. A period is a quarter; yields are annualized.
        The dashed curve sets λ = 0, so the gap between it and the solid z = 0 curve is the term premium.
      </p>
      <div class="eq-grid">
        <EquationCard :latex="'\\log m_{t+1} = -r_t - \\tfrac12\\lambda_t^{\\prime}\\lambda_t - \\lambda_t^{\\prime}\\varepsilon_{t+1}'" label="14.11.4 — Exponential-affine SDF" tag="14.11.4"
          purpose="Specifies an SDF whose conditional mean is exp(−r_t) and whose loadings on the shocks are the risk prices λ_t."
          intuition="An asset whose return loads α on ε earns an expected excess log return α′λ_t (14.11.10). Bonds load negatively on shocks that raise the short rate, so λ_0 < 0 here makes long bonds earn a premium."
          notation="m_{t+1} — SDF; r_t — short rate δ_0 + δ_1′z_t; λ_t — vector of risk prices; ε_{t+1} — standard normal shocks" />
        <EquationCard :latex="'\\bar A_{n+1} = \\bar A_n + \\bar B_n^{\\prime}(\\mu - C\\lambda_0) + \\tfrac12 \\bar B_n^{\\prime}CC^{\\prime}\\bar B_n - \\delta_0'" label="14.11.14 — Intercept recursion" tag="14.11.14" :color="colors.yellow"
          purpose="Builds the constant in log p_t(n+1) from the n-period bond, the risk-adjusted drift, a convexity term and the short-rate constant."
          intuition="Pricing under the SDF is the same as discounting at r_t under a risk-neutral law in which z drifts by μ − Cλ_0 rather than μ (14.12.2)."
          notation="Ā_n — intercept of log p_t(n); B̄_n — slope; μ, C — drift and shock loading of z; λ_0 — constant risk price; δ_0 — short-rate constant" />
        <EquationCard :latex="'\\bar B_{n+1}^{\\prime} = \\bar B_n^{\\prime}(\\phi - C\\lambda_z) - \\delta_1^{\\prime}'" label="14.11.15 — Slope recursion" tag="14.11.15" :color="colors.cyan"
          purpose="Gives the loading of log bond prices on the state; B_n = −B̄_n/n is then the loading of the n-period yield."
          intuition="With λ_z = 0, B_n = (1 − φⁿ)/(n(1 − φ)): long yields respond less than one-for-one to the short rate because z mean-reverts. λ_z changes the persistence that bond prices use, φ − Cλ_z."
          notation="φ — autoregressive coefficient of z; λ_z — state-dependent part of the risk price; δ_1 — loading of r_t on z" />
        <EquationCard :latex="'y_t(n) = -\\frac{\\log p_t(n)}{n} = A_n + B_n^{\\prime}z_t'" label="14.11.16–17 — Yields are affine" tag="14.11.17" :color="colors.magenta"
          purpose="Turns log bond prices into yields to maturity, linear in the state."
          intuition="A_n = −Ā_n/n and B_n = −B̄_n/n. Shifting z moves the whole curve, more at the short end than at the long end."
          notation="y_t(n) — yield on an n-period zero-coupon bond; p_t(n) — its price; A_n, B_n — yield intercept and loading" />
      </div>
      <div class="chart-row">
        <div class="slider-grid">
          <SliderControl v-model="tsDelta0" :min="0.0025" :max="0.02" :step="0.00025" label="\delta_0" />
          <SliderControl v-model="tsPhi" :min="0.5" :max="0.98" :step="0.01" label="\phi" />
          <SliderControl v-model="tsC" :min="0.0005" :max="0.005" :step="0.0001" label="C" />
          <SliderControl v-model="tsLam0" :min="-0.5" :max="0.3" :step="0.01" label="\lambda_0" />
          <SliderControl v-model="tsLamZ" :min="-15" :max="15" :step="0.5" label="\lambda_z" />
        </div>
        <div class="stats-col">
          <div class="stat-card"><div class="stat-label">short rate at z = 0 (annual)</div><div class="stat-val" :style="{ color: colors.accent }">{{ fmt(400 * tsDelta0, 2) }}%</div></div>
          <div class="stat-card"><div class="stat-label">10-year yield at z = 0</div><div class="stat-val" :style="{ color: colors.accent }">{{ fmt(tsY40, 2) }}%</div></div>
          <div class="stat-card"><div class="stat-label">10-year term premium</div><div class="stat-val" :style="{ color: tsTermPrem >= 0 ? colors.green : colors.magenta }">{{ fmt(tsTermPrem, 2) }}%</div></div>
          <div class="stat-card"><div class="stat-label">sd of z (annual)</div><div class="stat-val" :style="{ color: colors.cyan }">{{ fmt(400 * tsZsd, 2) }}%</div></div>
        </div>
      </div>
      <div class="two-charts">
        <PlotXY :series="tsYieldSeries" x-label="maturity (years)" y-label="yield (% a year)" title="Yield curves y_t(n) = A_n + B_n z_t" legend="bottom-right" :x-domain="[0.25, 10]" />
        <PlotXY :series="tsLoadSeries" x-label="maturity (years)" y-label="B_n" title="Yield loading on the short-rate factor" :y-domain="[0, tsLoadMax]" :x-domain="[0.25, 10]" legend="top-right" />
      </div>
    </section>

    <!-- WORKED EXAMPLES -->
    <section class="section">
      <h2 class="section-title">Worked Examples</h2>
      <WorkedExample title="Lognormal SDF: risk-free rate and market price of risk" reference="§14.6–14.7"
        problem="Log consumption is a random walk with drift $\mu$ and innovation std $\sigma_c$ (14.6.3). For a given $\gamma$, compute $E m$, the implied risk-free rate and $\sigma(m)/E m$ under CRRA utility, check the Hansen-Jagannathan bound, then recompute $E m$ under Tallarini’s preferences. The sliders are shared with the section above."
        :steps="lnSteps"
        conclusion="Both specifications give the same market price of risk, about $\gamma\sigma_c$. They differ in the mean of the SDF: with CRRA the $\gamma$ that clears the bound implies an implausibly high risk-free rate, with Tallarini’s preferences it does not.">
        <SliderControl v-model="lnGamma" :min="1" :max="250" :step="1" label="\gamma" />
        <SliderControl v-model="lnSig" :min="0.002" :max="0.01" :step="0.0005" label="\sigma_c" />
      </WorkedExample>
      <WorkedExample title="Pricing a two-period bond in the affine model" reference="§14.11.2"
        problem="Use the one-factor model of the term-structure section (one period = one quarter, $\delta_1 = 1$, $\mu = 0$). Run the recursions (14.11.14)–(14.11.15) twice and compute the two-period yield when the state is one standard deviation above its mean."
        :steps="tsSteps"
        conclusion="Each pass of the recursion adds one maturity. The only place risk prices enter is the risk-adjusted drift $-C\lambda_0$ and persistence $\phi - C\lambda_z$, which is why the model can be read as risk-neutral pricing under a distorted law of motion (14.12.2).">
        <SliderControl v-model="tsLam0" :min="-0.5" :max="0.3" :step="0.01" label="\lambda_0" />
        <SliderControl v-model="tsLamZ" :min="-15" :max="15" :step="0.5" label="\lambda_z" />
      </WorkedExample>
    </section>

    <!-- EXERCISES -->
    <section class="section">
      <h2 class="section-title">Exercises</h2>
      <ExerciseCard number="14.A" title="Paying to avoid a coin flip" difficulty="easy" reference="§14.2"
        prompt="A consumer with $u(C) = -C^{-1}$ (CRRA, $\gamma = 2$) has $C = 100$ and faces a fair gamble of $\pm 10$. Find the exact premium $\Delta_c$ solving (14.2.1), $u(C - \Delta_c) = .5u(C + y) + .5u(C - y)$, and compare with the approximation (14.2.5)."
        :answer="1" answer-label="$\Delta_c =$"
        :hints="['Write the condition as $1/(C - \\Delta_c) = \\tfrac12(1/110 + 1/90)$.', 'The approximation is $\\Delta_c \\approx \\tfrac12\\gamma y^2/C$.']"
        :solution="['$\\tfrac12(1/110 + 1/90) = \\tfrac12 \\cdot 200/9900 = 1/99$, so $C - \\Delta_c = 99$ and $\\Delta_c = 1$.', 'The approximation (14.2.5) gives $\\Delta_c \\approx \\tfrac12 \\cdot 2 \\cdot 10^2/100 = 1$ as well. With $\\gamma = 2$ the consumer pays 10% of the bet to avoid it; solving (14.2.1) exactly with $\\gamma = 50$ gives $\\Delta_c \\approx 8.7$, i.e. 87% of the bet, which is why such values of $\\gamma$ look implausible.']" />
      <ExerciseCard number="14.B" title="The risk-free rate puzzle" difficulty="medium" reference="eq. 14.6.6"
        prompt="Annual data: $\mu = 0.018$, $\sigma_c = 0.036$, $\beta = 0.99$. With CRRA utility and $\gamma = 10$, compute the net risk-free rate $R_f - 1 = 1/Em - 1$ in percent."
        :answer="(1 / (0.99 * Math.exp(-10 * 0.018 + 0.036 * 0.036 * 100 / 2)) - 1) * 100" answer-label="$R_f - 1$ (%) $=$"
        :hints="['$\\gamma\\mu = 0.18$ and $\\gamma^2\\sigma_c^2/2 = 0.0648$.', '$Em = 0.99\\,e^{-0.1152}$.']"
        :solution="['$Em = 0.99\\exp(-0.18 + 0.0648) = 0.99 \\times 0.8912 = 0.8823$.', '$R_f = 1/0.8823 = 1.1334$, a net rate of about $13.3\\%$ a year, against roughly 1% in the data. Raising $\\gamma$ to fit the equity premium makes this worse.']" />
      <ExerciseCard number="14.C" title="Risk aversion needed to reach the HJ bound" difficulty="medium" reference="eqs. 14.6.7, 14.7.20"
        prompt="With annual $\sigma_c = 0.036$, find the smallest $\gamma$ for which the CRRA SDF satisfies $\sigma(m)/E(m) \ge 0.5$, using the exact formula (14.6.7)."
        :answer="Math.sqrt(Math.log(1.25)) / 0.036" answer-label="$\gamma =$"
        :hints="['Set $\\exp(\\sigma_c^2\\gamma^2) - 1 = 0.5^2$.', '$\\gamma = \\sqrt{\\ln 1.25}/\\sigma_c$.']"
        :solution="['$\\exp(\\sigma_c^2\\gamma^2) = 1.25$ gives $\\sigma_c\\gamma = \\sqrt{\\ln 1.25} = \\sqrt{0.22314} = 0.47238$.', '$\\gamma = 0.47238/0.036 \\approx 13.12$. The linear approximation $\\gamma\\sigma_c = 0.5$ gives 13.9. Either way this is far above the values of $\\gamma$ that the coin-flip calculation of exercise 14.A makes plausible.']" />
      <ExerciseCard number="14.D" title="Tallarini’s cost of business cycles" difficulty="hard" reference="eq. 14.9.3"
        prompt="Quarterly data: $\beta = 0.995$, $\sigma_c = 0.005$. With risk-sensitive preferences and $\gamma = 50$, compute $c_0 - c_0^d$ from (14.9.3). Then give the fraction of consumption $1 - e^{-(c_0 - c_0^d)}$ the consumer would give up, every period, to remove all consumption risk."
        :answer="1 - Math.exp(-(0.995 / 0.005) * 50 * 0.005 * 0.005 / 2)" answer-label="fraction given up $=$"
        :hints="['$\\beta/(1-\\beta) = 199$.', '$\\gamma\\sigma_c^2/2 = 50 \\times 0.000025/2 = 0.000625$.']"
        :solution="['$c_0 - c_0^d = 199 \\times 0.000625 = 0.124375$.', 'The deterministic path starting at $C_0^d = C_0 e^{-0.1244}$ is as good as the risky one, so the consumer would accept consumption lower by $1 - e^{-0.1244} \\approx 0.117$, about 11.7% in every period. The per-period penalty $\\gamma\\sigma_c^2/2 = 0.000625$ is small; the factor $\\beta/(1-\\beta) = 199$ capitalizes it, because shocks to a random walk are permanent.']" />
      <ExerciseCard number="14.E" title="Why risk-sensitive preferences avoid the risk-free rate puzzle" difficulty="easy" reference="§14.7.2"
        prompt="Comparing (14.6.6) with (14.7.19), why does Tallarini’s model fit a low risk-free rate even with $\gamma$ around 50–200?"
        :choices="['Because his SDF is less volatile than the CRRA SDF.', 'Because with the intertemporal elasticity fixed at 1, $\\gamma$ only enters $E(m)$ through the small term $\\sigma_c^2\\gamma$, not through $-\\gamma\\mu$.', 'Because he assumes consumption growth is deterministic.', 'Because β is set above 1.']"
        :correct-choice="1"
        :solution="['Both SDFs have $\\sigma(m)/E(m) = \\{\\exp(\\sigma_c^2\\gamma^2) - 1\\}^{1/2}$, so option A is wrong.', 'In (14.6.6) the term $-\\gamma\\mu$ makes E(m) fall quickly as $\\gamma$ rises, because $\\gamma$ also sets the aversion to intertemporal substitution. In (14.7.19) that role is played by the unit elasticity, giving $-\\mu$, and $\\gamma$ only appears in $\\sigma_c^2(2\\gamma - 1)/2$, which is small when $\\sigma_c^2 = 0.000025$.']" />
      <ExerciseCard number="14.F" title="A two-period yield" difficulty="hard" reference="eqs. 14.11.14–16"
        prompt="One-factor affine model with $\mu = 0$, $\delta_0 = 0.01$, $\delta_1 = 1$, $\phi = 0.9$, $C = 0.005$, $\lambda_0 = -0.2$, $\lambda_z = 0$. Compute the two-period yield $y_t(2)$ at $z_t = 0$ (per period, as a decimal)."
        :answer="-(-0.02 - 0.005 * 0.2 + 0.5 * 0.005 * 0.005) / 2" answer-label="$y_t(2) =$" :answer-decimals="6" :rel-tol="0.002" :abs-tol="0.000005"
        :hints="['$\\bar A_1 = -\\delta_0$, $\\bar B_1 = -1$.', '$\\bar A_2 = \\bar A_1 + \\bar B_1(-C\\lambda_0) + \\tfrac12\\bar B_1^2C^2 - \\delta_0$.']"
        :solution="['$\\bar A_2 = -0.01 + (-1)(0.001) + \\tfrac12(0.000025) - 0.01 = -0.0209875$.', 'At $z_t = 0$ the slope does not matter, so $y_t(2) = -\\bar A_2/2 = 0.01049375$: the 0.0005 term premium $-C\\lambda_0/2$ outweighs the convexity term $-C^2/4 = -0.00000625$.']" />
    </section>

  <EquationDrawer :chapter="14" />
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
.stats-col { display: flex; flex-direction: column; gap: 10px; min-width: 180px; }
.stat-card { background: var(--card); border: 1px solid var(--border); border-radius: var(--radius); padding: 10px 14px; display: grid; grid-template-columns: 1fr 1fr; gap: 4px 8px; }
.stats-col .stat-card { display: flex; flex-direction: column; gap: 4px; }
.hint-card { opacity: 0.7; }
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
.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; margin-top: 12px; }
</style>