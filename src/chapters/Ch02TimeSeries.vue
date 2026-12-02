<script setup lang="ts">
/**
 * Chapter 2: Time Series
 * Visualizations:
 *   1. Markov Chain Simulator — editable transition matrix, live simulation, ergodic distribution
 *   2. Kalman Filter — noisy signal, prior/posterior beliefs, Riccati convergence
 *   3. Impulse Response Function — linear state-space x_{t+1}=Ax_t+Cw, shock propagation
 */

import { ref, computed, watch, onUnmounted, reactive } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import StepAnimator from '@/components/StepAnimator.vue'
import ConvergenceMonitor from '@/components/ConvergenceMonitor.vue'
import MatrixDisplay from '@/components/MatrixDisplay.vue'
import { useAnimation } from '@/composables/useAnimation'
import { useSeededRNG } from '@/composables/useSeededRNG'
import { colors } from '@/theme/anthropic'
import { renderMath } from '@/composables/useMath'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import PlotXY, { type PlotSeries, type PlotMarker } from '@/components/PlotXY.vue'
import WorkedExample, { type ExampleStep } from '@/components/WorkedExample.vue'
import ExerciseCard from '@/components/ExerciseCard.vue'
import { fmt } from '@/composables/useMath'

// ═══════════════════════════════════════════════════════════════
// SECTION 1: MARKOV CHAIN SIMULATOR
// ═══════════════════════════════════════════════════════════════

const stateLabels = ['Expansion', 'Recession', 'Crisis']
const nStates = 3

// Editable transition matrix — business cycle example
const P = reactive([
  [0.90, 0.08, 0.02],
  [0.30, 0.55, 0.15],
  [0.10, 0.30, 0.60],
])

// Ensure rows sum to 1 after editing
function normalizeRow(row: number) {
  const sum = P[row].reduce((a, b) => a + b, 0)
  if (sum > 0) {
    for (let j = 0; j < nStates; j++) P[row][j] /= sum
  }
}

function setP(i: number, j: number, val: string) {
  const v = Math.max(0, Math.min(1, parseFloat(val) || 0))
  P[i][j] = v
  normalizeRow(i)
}

// Preset matrices
function setPreset(name: string) {
  const presets: Record<string, number[][]> = {
    'business-cycle': [[0.90, 0.08, 0.02], [0.30, 0.55, 0.15], [0.10, 0.30, 0.60]],
    'persistent':     [[0.95, 0.04, 0.01], [0.05, 0.90, 0.05], [0.01, 0.04, 0.95]],
    'fast-mixing':    [[0.40, 0.35, 0.25], [0.30, 0.40, 0.30], [0.25, 0.35, 0.40]],
    'absorbing':      [[0.50, 0.30, 0.20], [0.00, 0.60, 0.40], [0.00, 0.00, 1.00]],
  }
  const m = presets[name]
  if (!m) return
  for (let i = 0; i < nStates; i++)
    for (let j = 0; j < nStates; j++)
      P[i][j] = m[i][j]
}

// ── Simulation ──
const simSeed = ref(42)
const simLength = ref(200)
const simInitState = ref(0)
const simPath = computed(() => {
  const rng = useSeededRNG(simSeed.value)
  const states: number[] = [simInitState.value]
  let cur = simInitState.value
  for (let t = 0; t < simLength.value; t++) {
    const row = P[cur]
    cur = rng.categorical(row)
    states.push(cur)
  }
  return states
})

// Empirical frequencies
const empiricalFreqs = computed(() => {
  const counts = new Array(nStates).fill(0)
  for (const s of simPath.value) counts[s]++
  const total = simPath.value.length
  return counts.map((c: number) => c / total)
})

// ── Stationary Distribution (power iteration) ──
const stationaryDist = computed(() => {
  let pi = new Array(nStates).fill(1 / nStates)
  for (let iter = 0; iter < 1000; iter++) {
    const next = new Array(nStates).fill(0)
    for (let j = 0; j < nStates; j++)
      for (let i = 0; i < nStates; i++)
        next[j] += pi[i] * P[i][j]
    const sum = next.reduce((a: number, b: number) => a + b, 0)
    const piNext = next.map((x: number) => x / sum)
    const err = Math.max(...pi.map((x: number, i: number) => Math.abs(x - piNext[i])))
    pi = piNext
    if (err < 1e-12) break
  }
  return pi
})

// ── Power iteration animation (distribution convergence) ──
const piHistory = ref<number[][]>([[1, 0, 0]])  // start from state 0 certainty
const piErrors = ref<number[]>([])
const piCurrent = ref<number[]>([1, 0, 0])

function resetPowerIter() {
  piCurrent.value = [1, 0, 0]
  piHistory.value = [[1, 0, 0]]
  piErrors.value = []
}

const piAnim = useAnimation({
  maxIter: 80,
  frameMs: 200,
  onStep: () => {
    const pi = piCurrent.value
    const next = new Array(nStates).fill(0)
    for (let j = 0; j < nStates; j++)
      for (let i = 0; i < nStates; i++)
        next[j] += pi[i] * P[i][j]
    const sum = next.reduce((a: number, b: number) => a + b, 0)
    const piNext = next.map((x: number) => x / sum)
    const err = Math.max(...pi.map((x: number, i: number) => Math.abs(x - piNext[i])))
    piCurrent.value = piNext
    piHistory.value = [...piHistory.value, piNext.slice()]
    piErrors.value = [...piErrors.value, err]
    return err > 1e-10
  },
})

watch(() => P.map(r => [...r]).flat(), () => {
  piAnim.reset()
  resetPowerIter()
})

onUnmounted(() => piAnim.reset())

// ── Simulation chart scales ──
const simW = 820
const simH = 160
const simM = { t: 8, r: 16, b: 28, l: 48 }
const simIW = simW - simM.l - simM.r
const simIH = simH - simM.t - simM.b

const simXScale = computed(() =>
  d3.scaleLinear().domain([0, simPath.value.length - 1]).range([0, simIW])
)

const stateColors = [colors.green, colors.yellow, colors.red]

// ═══════════════════════════════════════════════════════════════
// SECTION 2: KALMAN FILTER
// ═══════════════════════════════════════════════════════════════

// Scalar Kalman filter: x_{t+1} = a*x_t + c*w_t,  y_t = g*x_t + v_t
const kf_a = ref(0.9)       // state persistence
const kf_c = ref(1.0)       // process noise scale
const kf_g = ref(1.0)       // observation coefficient
const kf_sigmaW = ref(0.5)  // process noise std
const kf_sigmaV = ref(1.0)  // observation noise std
const kf_T = ref(60)        // time steps
const kf_seed = ref(17)

// Generate true state + noisy observations
const kfData = computed(() => {
  const rng = useSeededRNG(kf_seed.value)
  const T = kf_T.value
  const a = kf_a.value
  const c = kf_c.value
  const g = kf_g.value
  const sW = kf_sigmaW.value
  const sV = kf_sigmaV.value

  const ws = rng.normal(T, 0, sW)
  const vs = rng.normal(T, 0, sV)

  const x: number[] = [0]  // true state
  const y: number[] = []   // observations

  for (let t = 0; t < T; t++) {
    y.push(g * x[t] + vs[t])
    x.push(a * x[t] + c * ws[t])
  }

  // Run Kalman filter
  const xHat: number[] = [0]       // filtered state estimate
  let Sigma = 1.0                   // prior variance
  const sigmas: number[] = [Sigma]  // variance sequence
  const gains: number[] = []        // Kalman gains
  const Q = (c * sW) ** 2           // process variance
  const R = sV ** 2                 // observation variance

  for (let t = 0; t < T; t++) {
    // Prediction
    const xPred = a * xHat[t]
    const SPred = a * a * Sigma + Q

    // Update
    const K = SPred * g / (g * g * SPred + R)
    const innovation = y[t] - g * xPred
    xHat.push(xPred + K * innovation)
    Sigma = (1 - K * g) * SPred
    sigmas.push(Sigma)
    gains.push(K)
  }

  // Steady-state Kalman gain (DARE solution)
  let Sss = 1.0
  for (let i = 0; i < 200; i++) {
    const Sp = a * a * Sss + Q
    Sss = (1 - Sp * g * g / (g * g * Sp + R)) * Sp
  }
  const Kss = a * Sss * g / (g * g * (a * a * Sss + Q) + R)

  return { x, y, xHat, sigmas, gains, Kss, SigmaSS: Sss }
})

// ── Kalman chart scales ──
const kfW = 820
const kfH = 260
const kfM = { t: 12, r: 16, b: 32, l: 50 }
const kfIW = kfW - kfM.l - kfM.r
const kfIH = kfH - kfM.t - kfM.b

const kfXScale = computed(() =>
  d3.scaleLinear().domain([0, kf_T.value]).range([0, kfIW])
)

const kfYScale = computed(() => {
  const allVals = [...kfData.value.x, ...kfData.value.y, ...kfData.value.xHat]
  const [lo, hi] = d3.extent(allVals) as [number, number]
  const pad = (hi - lo) * 0.1
  return d3.scaleLinear().domain([lo - pad, hi + pad]).range([kfIH, 0])
})

function makeLine(vals: number[], xScale: d3.ScaleLinear<number, number>, yScale: d3.ScaleLinear<number, number>): string {
  const line = d3.line<number>()
    .x((_, i) => xScale(i))
    .y((v) => yScale(v))
    .defined((v) => isFinite(v))
    .curve(d3.curveMonotoneX)
  return line(vals) ?? ''
}

const kfXTicks = computed(() => kfXScale.value.ticks(8))
const kfYTicks = computed(() => kfYScale.value.ticks(5))

// Variance convergence chart
const varW = 400
const varH = 160
const varM = { t: 8, r: 16, b: 28, l: 50 }
const varIW = varW - varM.l - varM.r
const varIH = varH - varM.t - varM.b

const varXScale = computed(() =>
  d3.scaleLinear().domain([0, kfData.value.sigmas.length - 1]).range([0, varIW])
)
const varYScale = computed(() => {
  const mx = d3.max(kfData.value.sigmas) ?? 1
  return d3.scaleLinear().domain([0, mx * 1.1]).range([varIH, 0])
})

// ═══════════════════════════════════════════════════════════════
// SECTION 3: LINEAR STATE SPACE IRF
// ═══════════════════════════════════════════════════════════════

const irf_a11 = ref(0.8)
const irf_a12 = ref(0.1)
const irf_a21 = ref(-0.2)
const irf_a22 = ref(0.7)
const irf_T = ref(30)
const irfShockVar = ref(0)  // which variable gets shocked

const irfData = computed(() => {
  const A = [[irf_a11.value, irf_a12.value], [irf_a21.value, irf_a22.value]]
  const T = irf_T.value
  const shock = irfShockVar.value === 0 ? [1, 0] : [0, 1]

  let x = shock.slice()
  const irf: number[][] = [x.slice()]
  for (let t = 0; t < T; t++) {
    const next = [
      A[0][0] * x[0] + A[0][1] * x[1],
      A[1][0] * x[0] + A[1][1] * x[1],
    ]
    x = next
    irf.push(x.slice())
  }
  return irf
})

// Eigenvalues of 2x2 matrix for stability info
const eigenvalues = computed(() => {
  const a = irf_a11.value
  const b = irf_a12.value
  const c = irf_a21.value
  const d = irf_a22.value
  const trace = a + d
  const det = a * d - b * c
  const disc = trace * trace - 4 * det
  if (disc >= 0) {
    return [
      { re: (trace + Math.sqrt(disc)) / 2, im: 0 },
      { re: (trace - Math.sqrt(disc)) / 2, im: 0 },
    ]
  } else {
    return [
      { re: trace / 2, im: Math.sqrt(-disc) / 2 },
      { re: trace / 2, im: -Math.sqrt(-disc) / 2 },
    ]
  }
})

const isStable = computed(() =>
  eigenvalues.value.every((ev) => Math.sqrt(ev.re * ev.re + ev.im * ev.im) < 1)
)

const spectralRadius = computed(() =>
  Math.max(...eigenvalues.value.map((ev) => Math.sqrt(ev.re * ev.re + ev.im * ev.im)))
)

const irfW = 520
const irfH = 240
const irfM = { t: 12, r: 16, b: 32, l: 50 }
const irfIW = irfW - irfM.l - irfM.r
const irfIH = irfH - irfM.t - irfM.b

const irfXScale = computed(() =>
  d3.scaleLinear().domain([0, irf_T.value]).range([0, irfIW])
)
const irfYScale = computed(() => {
  const allVals = ([] as number[]).concat(...irfData.value)
  const [lo, hi] = d3.extent(allVals) as [number, number]
  const pad = Math.max((hi - lo) * 0.15, 0.1)
  return d3.scaleLinear().domain([lo - pad, hi + pad]).range([irfIH, 0])
})

const irfXTicks = computed(() => irfXScale.value.ticks(6))
const irfYTicks = computed(() => irfYScale.value.ticks(5))

// Confidence band path for Kalman filter ±2σ
const kfBandPath = computed(() => {
  const pts = kfData.value.xHat.map((xh: number, i: number) => {
    const s = Math.sqrt(kfData.value.sigmas[i])
    return { t: i, lo: xh - 2 * s, hi: xh + 2 * s }
  })
  const upper = pts.map((p: { t: number; lo: number; hi: number }) => `${kfXScale.value(p.t)},${kfYScale.value(p.hi)}`).join(' L')
  const lower = pts.map((p: { t: number; lo: number; hi: number }) => `${kfXScale.value(p.t)},${kfYScale.value(p.lo)}`).reverse().join(' L')
  return `M${upper} L${lower} Z`
})

function makeIrfPath(varIdx: number): string {
  const data = irfData.value
  const line = d3.line<number[]>()
    .x((_, i) => irfXScale.value(i))
    .y((d) => irfYScale.value(d[varIdx]))
    .curve(d3.curveMonotoneX)
  return line(data) ?? ''
}

// ═══════════════════════════════════════════════════════════════
// SECTION 4: SECOND MOMENTS AND THE SPECTRUM OF AN AR(2) (§2.4.1, §2.11)
// z_{t+1} = ρ1 z_t + ρ2 z_{t−1} + σ w_{t+1}, companion form x_t = [z_t, z_{t−1}]'
// A = [[ρ1, ρ2], [1, 0]], C = [σ, 0]'.  Σ∞ = AΣ∞A' + CC' (2.4.10), autocov_j = A^j Σ∞ (2.4.11)
// S(ω) = σ² / |1 − ρ1 e^{−iω} − ρ2 e^{−2iω}|²  — the (1,1) element of (2.11.2)
// ═══════════════════════════════════════════════════════════════
const arRho1 = ref(1.3)
const arRho2 = ref(-0.6)
const arSigma = ref(1)
const AR_LAGS = 24

type M2 = [[number, number], [number, number]]
const mm2 = (X: M2, Y: M2): M2 => [
  [X[0][0] * Y[0][0] + X[0][1] * Y[1][0], X[0][0] * Y[0][1] + X[0][1] * Y[1][1]],
  [X[1][0] * Y[0][0] + X[1][1] * Y[1][0], X[1][0] * Y[0][1] + X[1][1] * Y[1][1]],
]
const tr2 = (X: M2): M2 => [[X[0][0], X[1][0]], [X[0][1], X[1][1]]]

const arRoots = computed(() => {
  // eigenvalues of A solve λ² − ρ1 λ − ρ2 = 0
  const r1 = arRho1.value, r2 = arRho2.value
  const disc = r1 * r1 + 4 * r2
  if (disc >= 0) {
    const l1 = (r1 + Math.sqrt(disc)) / 2, l2 = (r1 - Math.sqrt(disc)) / 2
    return { complex: false, modulus: Math.max(Math.abs(l1), Math.abs(l2)), angle: 0, l1, l2 }
  }
  const im = Math.sqrt(-disc) / 2
  return { complex: true, modulus: Math.hypot(r1 / 2, im), angle: Math.atan2(im, r1 / 2), l1: r1 / 2, l2: im }
})
const arStationary = computed(() => arRoots.value.modulus < 0.999)

// Σ∞ by the doubling algorithm: Σ = Σ_k A^k CC' A'^k
const arSigmaInf = computed((): M2 | null => {
  if (!arStationary.value) return null
  let Ak: M2 = [[arRho1.value, arRho2.value], [1, 0]]
  let S: M2 = [[arSigma.value ** 2, 0], [0, 0]]
  for (let i = 0; i < 40; i++) {
    const next = mm2(mm2(Ak, S), tr2(Ak))
    S = [[S[0][0] + next[0][0], S[0][1] + next[0][1]], [S[1][0] + next[1][0], S[1][1] + next[1][1]]]
    Ak = mm2(Ak, Ak)
    if (Math.abs(next[0][0]) < 1e-12 * Math.max(1, S[0][0])) break
  }
  return S
})

const arAcf = computed((): [number, number][] => {
  const S = arSigmaInf.value
  if (!S) return []
  const A: M2 = [[arRho1.value, arRho2.value], [1, 0]]
  const out: [number, number][] = []
  let AjS: M2 = S
  for (let j = 0; j <= AR_LAGS; j++) {
    out.push([j, AjS[0][0] / S[0][0]])
    AjS = mm2(A, AjS)
  }
  return out
})
const arAcfSeries = computed((): PlotSeries[] => [
  { name: 'autocorrelation', points: arAcf.value, color: colors.accent, kind: 'bar' },
])

const arSpec = (w: number) => {
  const r1 = arRho1.value, r2 = arRho2.value
  const re = 1 - r1 * Math.cos(w) - r2 * Math.cos(2 * w)
  const im = r1 * Math.sin(w) + r2 * Math.sin(2 * w)
  return arSigma.value ** 2 / (re * re + im * im)
}
const arSpecData = computed(() => {
  const pts: [number, number][] = []
  let peakW = 0, peakS = -Infinity
  const N = 240
  for (let i = 0; i <= N; i++) {
    const w = (Math.PI * i) / N
    const s = arSpec(w)
    pts.push([w, s])
    if (s > peakS) { peakS = s; peakW = w }
  }
  return { pts, peakW, peakS }
})
const arSpecSeries = computed((): PlotSeries[] => [
  { name: 'S(ω)', points: arSpecData.value.pts, color: colors.cyan },
])
const arSpecMarkers = computed((): PlotMarker[] => {
  const d = arSpecData.value
  if (d.peakW <= 1e-9) return []
  return [{ x: d.peakW, y: d.peakS, label: `peak: period ${fmt(2 * Math.PI / d.peakW, 1)}`, color: colors.yellow, r: 4.5 }]
})

// ═══════════════════════════════════════════════════════════════
// SECTION 5: MUTH — ADAPTIVE EXPECTATIONS AS AN OPTIMAL FILTER (§2.10.1–2.10.2)
// x_{t+1} = x_t + w_{t+1} (var Q),  y_t = x_t + v_t (var R)
// Σ_{t+1} = [Σ_t(R+Q) + QR]/(Σ_t + R) (2.10.4),  K_t = Σ_t/(Σ_t + R) (2.10.3a)
// x̂_{t+1} = (1 − K_t) x̂_t + K_t y_t (2.10.5)
// ═══════════════════════════════════════════════════════════════
const muthQ = ref(0.25)
const muthR = ref(1)
const muthS0 = ref(4)
const muthSeed = ref(5)
const MUTH_T = 60

const muthMap = (S: number) => (S * (muthR.value + muthQ.value) + muthQ.value * muthR.value) / (S + muthR.value)
const muthSigmaStar = computed(() => {
  const Q = muthQ.value, R = muthR.value
  return (Q + Math.sqrt(Q * Q + 4 * Q * R)) / 2
})
const muthK = computed(() => muthSigmaStar.value / (muthSigmaStar.value + muthR.value))
const muthDomain = computed(() => Math.max(muthS0.value, muthSigmaStar.value) * 1.15 + 0.05)

const muthMapSeries = computed((): PlotSeries[] => {
  const top = muthDomain.value
  const pts: [number, number][] = []
  for (let i = 0; i <= 120; i++) {
    const S = (top * i) / 120
    pts.push([S, muthMap(S)])
  }
  const cob: [number, number][] = []
  let S = muthS0.value
  for (let t = 0; t < 12; t++) {
    const n = muthMap(S)
    cob.push([S, S], [S, n])
    S = n
  }
  return [
    { name: 'Σ_{t+1} = φ(Σ_t)  (2.10.4)', points: pts, color: colors.accent },
    { name: 'iterates from Σ_0', points: cob, color: colors.cyan, width: 1.3 },
  ]
})

const muthSim = computed(() => {
  const rng = useSeededRNG(muthSeed.value)
  const w = rng.normal(MUTH_T, 0, Math.sqrt(muthQ.value))
  const v = rng.normal(MUTH_T, 0, Math.sqrt(muthR.value))
  const x0 = rng.normal(1, 0, Math.sqrt(muthS0.value))[0]
  const xs: [number, number][] = [], ys: [number, number][] = [], xh: [number, number][] = []
  const gains: [number, number][] = []
  let x = x0, xhat = 0, S = muthS0.value
  for (let t = 0; t < MUTH_T; t++) {
    const y = x + v[t]
    xs.push([t, x]); ys.push([t, y]); xh.push([t, xhat])
    const K = S / (S + muthR.value)
    gains.push([t, K])
    xhat = (1 - K) * xhat + K * y
    S = muthMap(S)
    x = x + w[t]
  }
  return { xs, ys, xh, gains }
})
const muthSimSeries = computed((): PlotSeries[] => [
  { name: 'signal y_t', points: muthSim.value.ys, color: colors.dim, kind: 'scatter', r: 2.2 },
  { name: 'hidden x_t', points: muthSim.value.xs, color: colors.muted, width: 1.4 },
  { name: 'forecast x̂_t', points: muthSim.value.xh, color: colors.accent, width: 2.2 },
])

// ── Worked example 1: two-state Markov chain (employment) — 2.2.3–2.2.4, 2.2.10
const mcP = ref(0.02)  // job-loss probability  P(e → u)
const mcQ = ref(0.25)  // job-finding probability P(u → e)
const mcK = ref(4)
const mcSteps = computed((): ExampleStep[] => {
  const p = mcP.value, q = mcQ.value, k = mcK.value
  const piE = q / (p + q), piU = p / (p + q)
  const lam = 1 - p - q
  const fc = piE * (1 - Math.pow(lam, k))
  const half = Math.abs(lam) > 1e-9 && Math.abs(lam) < 1 ? Math.log(0.5) / Math.log(Math.abs(lam)) : NaN
  return [
    { title: 'Transition matrix (2.2.1)', text: 'State 1 = employed, state 2 = unemployed. Each row gives next-period probabilities and sums to one:', latex: `P = \\begin{bmatrix} 1-p & p \\\\ q & 1-q \\end{bmatrix} = \\begin{bmatrix} ${fmt(1 - p, 3)} & ${fmt(p, 3)} \\\\ ${fmt(q, 3)} & ${fmt(1 - q, 3)} \\end{bmatrix}` },
    { title: 'Stationary distribution (2.2.4)', text: 'Solve $(I - P\')\\pi = 0$. The first row reads $p\\,\\pi_1 = q\\,\\pi_2$: flows out of employment equal flows into it. Normalising $\\pi_1 + \\pi_2 = 1$:', latex: `\\pi_1 = \\frac{q}{p+q} = \\frac{${fmt(q, 3)}}{${fmt(p + q, 3)}}, \\qquad \\pi_2 = \\frac{p}{p+q}`, result: `\\pi = (${fmt(piE, 4)},\\; ${fmt(piU, 4)})` },
    { title: 'Expected durations', text: 'The time spent in a state before leaving is geometric, with mean one over the exit probability:', latex: `E[\\text{job spell}] = \\frac{1}{p} = ${fmt(1 / p, 1)}, \\qquad E[\\text{unemployment spell}] = \\frac1q = ${fmt(1 / q, 2)}` },
    { title: 'Speed of convergence', text: 'The eigenvalues of $P$ are $1$ and $\\lambda = 1 - p - q$. For a two-state chain $P^k = \\mathbf{1}\\pi\' + \\lambda^k (I - \\mathbf{1}\\pi\')$, so deviations from $\\pi$ shrink by the factor $\\lambda$ each period.', latex: `\\lambda = 1 - ${fmt(p, 3)} - ${fmt(q, 3)} = ${fmt(lam, 4)}`, result: Number.isFinite(half) ? `\\text{half-life} = \\frac{\\ln 0.5}{\\ln|\\lambda|} = ${fmt(half, 2)}\\ \\text{periods}` : undefined },
    { title: `Forecast k = ${k} periods ahead (2.2.10)`, text: 'Let $\\bar y = (1, 0)\'$ indicate employment. For a worker unemployed today, $E[y_{t+k} \\mid x_t = 2] = (P^k \\bar y)_2$:', latex: `\\Pr(\\text{employed at } t+${k} \\mid \\text{unemployed at } t) = \\pi_1\\left(1 - \\lambda^{${k}}\\right) = ${fmt(piE, 4)}\\left(1 - ${fmt(lam, 4)}^{${k}}\\right)`, result: `= ${fmt(fc, 4)}` },
  ]
})

// ── Worked example 2: permanent income with a random walk plus a transitory shock (2.12.18a, 2.12.21)
const piBeta = ref(0.95)
const piS1 = ref(0.1)
const piS2 = ref(0.5)
const pihSteps = computed((): ExampleStep[] => {
  const b = piBeta.value, s1 = piS1.value, s2 = piS2.value
  const vdc = s1 * s1 + (1 - b) ** 2 * s2 * s2
  const vdy = s1 * s1 + 2 * s2 * s2
  return [
    { title: 'Income process (2.12.3)', text: 'Income is the sum of a random walk and an i.i.d. shock: $y_t = z_{1t} + z_{2t}$ with $z_{1,t+1} = z_{1t} + \\sigma_1 w_{1,t+1}$ and $z_{2,t+1} = \\sigma_2 w_{2,t+1}$. In state-space form:', latex: `A_{22} = \\begin{bmatrix} 1 & 0 \\\\ 0 & 0 \\end{bmatrix}, \\quad C_2 = \\begin{bmatrix} ${fmt(s1, 2)} & 0 \\\\ 0 & ${fmt(s2, 2)} \\end{bmatrix}, \\quad U_y = \\begin{bmatrix} 1 & 1 \\end{bmatrix}` },
    { title: 'Present-value operator', text: 'Because $A_{22}$ is diagonal the inverse is immediate:', latex: `(I - \\beta A_{22})^{-1} = \\begin{bmatrix} 1/(1-\\beta) & 0 \\\\ 0 & 1 \\end{bmatrix} = \\begin{bmatrix} ${fmt(1 / (1 - b), 2)} & 0 \\\\ 0 & 1 \\end{bmatrix}` },
    { title: 'Consumption innovation (2.12.18a)', text: 'Multiply out $(1-\\beta)\\,U_y (I-\\beta A_{22})^{-1} C_2$:', latex: `c_{t+1} - c_t = (1-\\beta)\\begin{bmatrix} \\tfrac{\\sigma_1}{1-\\beta} & \\sigma_2 \\end{bmatrix} w_{t+1} = ${fmt(s1, 3)}\\,w_{1,t+1} + ${fmt((1 - b) * s2, 4)}\\,w_{2,t+1}`, result: 'c_{t+1}-c_t = \\sigma_1 w_{1,t+1} + (1-\\beta)\\sigma_2 w_{2,t+1}' },
    { title: 'Compare volatilities', text: 'Income changes are $\\Delta y_{t+1} = \\sigma_1 w_{1,t+1} + \\sigma_2 (w_{2,t+1} - w_{2,t})$, so', latex: `\\operatorname{var}(\\Delta c) = \\sigma_1^2 + (1-\\beta)^2\\sigma_2^2 = ${fmt(vdc, 4)}, \\qquad \\operatorname{var}(\\Delta y) = \\sigma_1^2 + 2\\sigma_2^2 = ${fmt(vdy, 4)}`, result: `\\operatorname{sd}(\\Delta c)/\\operatorname{sd}(\\Delta y) = ${fmt(Math.sqrt(vdc / vdy), 3)}` },
  ]
})
</script>

<template>
  <div class="chapter-page">
    <!-- Header -->
    <header class="ch-header">
      <div class="ch-num mono">Chapter 2</div>
      <h1 class="ch-title">Time Series</h1>
      <p class="ch-subtitle">
        Markov chains, linear state-space models, Kalman filter, impulse response functions.
        <span class="text-accent">The toolkit underlying everything in L&S.</span>
      </p>
    </header>

    <ChapterIntro
      overview="Before building dynamic economic models, we need the statistical language to describe stochastic processes. Chapter 2 covers linear time series — AR, MA, and VAR models — plus spectral analysis, which decomposes fluctuations by frequency. These tools let us characterize business cycles and test model predictions against data."
      :keyIdeas="[
        'An AR(1) process x_{t+1} = ρx_t + ε_{t+1} is stationary when |ρ| < 1. Stationarity means the process has a well-defined long-run mean and variance — a prerequisite for most econometric work.',
        'The autocovariance function γ(j) = Cov(x_t, x_{t-j}) and its Fourier transform, the spectral density, tell us at which frequencies (business cycle, seasonal, etc.) variance is concentrated.',
        'The Wold decomposition theorem says any covariance-stationary process is an infinite moving average of white noise. This is why VARs can approximate any linear process with enough lags.',
        'Impulse response functions (IRFs) trace how a one-unit shock propagates through a VAR system over time — the main tool for structural macroeconomic analysis.'
      ]"
    />

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 1: MARKOV CHAIN SIMULATOR                        -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Markov Chain Simulator
        <span class="section-badge">FLAGSHIP VISUALIZATION</span>
      </h2>
      <p class="section-desc">
        Edit the transition matrix P below, then watch the chain evolve.
        The empirical frequencies converge to the stationary distribution π* as T → ∞.
      </p>

      <!-- Key equations -->
      <div class="eq-grid">
        <EquationCard
          latex="\Pr(X_{t+1}=j \mid X_t=i) = P_{ij}, \quad P \mathbf{1} = \mathbf{1}"
          label="Transition Probabilities"
          tag="2.2.1"
          description="Rows of P are probability distributions over next states."
          :highlight="true"
          purpose="Stacks a system of linear difference equations into a single first-order vector system."
          intuition="Any VAR(p) can be written as a VAR(1) by augmenting the state. The companion matrix A captures the full dynamics: impulse responses are powers A^k applied to the shock vector."
          notation="z_t — state vector; A — companion / transition matrix; C — constant term; ε_t — vector of innovations; Σ — covariance matrix of innovations"
        />
        <EquationCard
          latex="\pi^* = \pi^* P, \quad \pi^* \mathbf{1} = 1"
          label="Stationary Distribution"
          tag="2.2.8"
          description="The unique π* satisfying this is the long-run frequency if P is irreducible and aperiodic."
          color="var(--cyan)"
          purpose="Decomposes the variance of a stationary process by frequency, showing where fluctuations are concentrated."
          intuition="The area under the spectral density between frequencies ω₁ and ω₂ equals the variance attributable to that frequency band. Business-cycle researchers focus on cycles of 6–32 quarters."
          notation="S(ω) — spectral density at frequency ω; γ(j) — autocovariance at lag j; ω — angular frequency in [0,π]; i — imaginary unit"
        />
      </div>

      <!-- Transition matrix editor + presets -->
      <div class="matrix-editor">
        <div class="me-left">
          <div class="me-label">Transition Matrix P</div>
          <div class="me-presets">
            <button class="preset-btn" @click="setPreset('business-cycle')">Business Cycle</button>
            <button class="preset-btn" @click="setPreset('persistent')">Persistent</button>
            <button class="preset-btn" @click="setPreset('fast-mixing')">Fast Mixing</button>
            <button class="preset-btn" @click="setPreset('absorbing')">Absorbing</button>
          </div>
          <table class="p-table">
            <thead>
              <tr>
                <th></th>
                <th v-for="(lbl, j) in stateLabels" :key="j" class="mono">{{ lbl.slice(0, 3) }}</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="(row, i) in P" :key="i">
                <td class="row-label" :style="{ color: stateColors[i] }">{{ stateLabels[i] }}</td>
                <td v-for="(val, j) in row" :key="j">
                  <input
                    type="number"
                    class="p-input mono"
                    :value="val.toFixed(2)"
                    min="0" max="1" step="0.01"
                    @change="(e: Event) => setP(i, j, (e.target as HTMLInputElement).value)"
                  />
                </td>
              </tr>
            </tbody>
          </table>
        </div>

        <!-- Stationary distribution bar chart -->
        <div class="me-right">
          <div class="me-label">Stationary Distribution π*</div>
          <div class="dist-bars">
            <div v-for="(pi, i) in stationaryDist" :key="i" class="dist-bar-wrap">
              <div class="dist-bar-label" :style="{ color: stateColors[i] }">{{ stateLabels[i] }}</div>
              <div class="dist-bar-track">
                <div
                  class="dist-bar-fill"
                  :style="{ width: (pi * 100) + '%', background: stateColors[i] }"
                />
              </div>
              <div class="dist-bar-val mono">{{ pi.toFixed(3) }}</div>
            </div>
          </div>

          <div class="dist-bars" style="margin-top: 12px;">
            <div class="me-label" style="margin-bottom: 4px;">Empirical Frequencies (T={{ simPath.length }})</div>
            <div v-for="(freq, i) in empiricalFreqs" :key="'emp-'+i" class="dist-bar-wrap">
              <div class="dist-bar-label" :style="{ color: stateColors[i] }">{{ stateLabels[i] }}</div>
              <div class="dist-bar-track">
                <div
                  class="dist-bar-fill"
                  :style="{ width: (freq * 100) + '%', background: stateColors[i], opacity: 0.6 }"
                />
              </div>
              <div class="dist-bar-val mono">{{ freq.toFixed(3) }}</div>
            </div>
          </div>
        </div>
      </div>

      <!-- Simulation parameters -->
      <div class="params-grid">
        <SliderControl v-model="simLength" :min="50" :max="1000" :step="10" label="T \text{ (steps)}" :decimals="0" />
        <SliderControl v-model="simSeed" :min="1" :max="999" :step="1" label="\text{seed}" :decimals="0" />
        <div class="init-state-picker">
          <span class="init-label">Initial state:</span>
          <button v-for="(lbl, i) in stateLabels" :key="i"
            class="state-btn"
            :class="{ active: simInitState === i }"
            :style="simInitState === i ? { background: stateColors[i], borderColor: stateColors[i] } : {}"
            @click="simInitState = i"
          >{{ lbl }}</button>
        </div>
      </div>

      <!-- Simulation path chart -->
      <div class="chart-panel">
        <div class="chart-label">Simulated State Path</div>
        <svg class="sim-chart" viewBox="0 0 820 160" style="width:100%; height:auto">
          <g :transform="`translate(${simM.l},${simM.t})`">
            <!-- State bands -->
            <rect v-for="s in nStates" :key="'band-'+s"
              :x="0" :y="(s - 1) * (simIH / nStates)"
              :width="simIW" :height="simIH / nStates"
              :fill="stateColors[s-1]" :opacity="0.06"
            />
            <!-- State labels on y-axis -->
            <text v-for="(lbl, s) in stateLabels" :key="'slbl-'+s"
              x="-6"
              :y="s * (simIH / nStates) - simIH / nStates / 2 + 4"
              text-anchor="end" font-size="9" :fill="stateColors[s]"
            >{{ lbl.slice(0, 3) }}</text>

            <!-- Path segments (colored rectangles) -->
            <rect
              v-for="(state, t) in simPath"
              :key="'seg-'+t"
              :x="simXScale(t)"
              :y="state * (simIH / nStates) + 2"
              :width="Math.max(simIW / simPath.length, 1)"
              :height="simIH / nStates - 4"
              :fill="stateColors[state]"
              :opacity="0.7"
              rx="1"
            />

            <!-- X axis -->
            <g :transform="`translate(0,${simIH})`">
              <line :x2="simIW" stroke="var(--border)" />
              <text :x="simIW/2" y="20" text-anchor="middle" font-size="9" fill="var(--dim)">t (time)</text>
            </g>
          </g>
        </svg>
      </div>

      <!-- Power iteration convergence -->
      <div class="subsection">
        <h3 class="subsection-title">Distribution Convergence (Power Iteration)</h3>
        <p class="section-desc">
          Starting from π₀ = (1,0,0), watch πₜ = πₜ₋₁P converge to the unique stationary distribution.
        </p>
        <StepAnimator
          :state="piAnim.state.value"
          :iter="piAnim.iter.value"
          :convergence="piErrors.at(-1) ?? null"
          convergenceLabel="sup|Δπ|"
          :maxIter="80"
          @play="piAnim.play()"
          @pause="piAnim.pause()"
          @step="piAnim.step()"
          @reset="() => { piAnim.reset(); resetPowerIter() }"
        />

        <div class="convergence-row">
          <ConvergenceMonitor :errors="piErrors" :width="400" :height="130" label="sup|π_{n+1} − π_n|" />
          <div class="pi-current">
            <div class="me-label">Current π<sub>n</sub></div>
            <div v-for="(val, i) in piCurrent" :key="i" class="pi-val-row">
              <span :style="{ color: stateColors[i] }">{{ stateLabels[i] }}:</span>
              <span class="mono">{{ val.toFixed(6) }}</span>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 1.5: MARKOV CHAIN THEORY EQUATIONS              -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Markov Chain Theory</h2>
      <p class="section-desc">
        Core results underpinning the Markov Chain Simulator above and all stochastic models in L&amp;S.
      </p>
      <div class="eq-grid">
        <EquationCard
          latex="\pi_{t+1}' = \pi_t' P"
          label="Distribution Law of Motion"
          tag="2.2.2"
          description="Row-vector of probabilities evolves by right-multiplying by P. After k steps: π_k = π_0 P^k."
          :highlight="true"
          purpose="Stacks a system of linear difference equations into a single first-order vector system."
          intuition="Any VAR(p) can be written as a VAR(1) by augmenting the state. The companion matrix A captures the full dynamics: impulse responses are powers A^k applied to the shock vector."
          notation="z_t — state vector; A — companion / transition matrix; C — constant term; ε_t — vector of innovations; Σ — covariance matrix of innovations"
        />
        <EquationCard
          latex="\pi' = \pi' P, \quad \pi' \mathbf{1} = 1"
          label="Stationary Distribution"
          tag="2.2.3"
          description="Fixed point of the distribution law of motion. Unique for irreducible, aperiodic chains."
          color="var(--cyan)"
          purpose="Decomposes the variance of a stationary process by frequency, showing where fluctuations are concentrated."
          intuition="The area under the spectral density between frequencies ω₁ and ω₂ equals the variance attributable to that frequency band. Business-cycle researchers focus on cycles of 6–32 quarters."
          notation="S(ω) — spectral density at frequency ω; γ(j) — autocovariance at lag j; ω — angular frequency in [0,π]; i — imaginary unit"
        />
        <EquationCard
          latex="\frac{1}{T}\sum_{t=1}^{T} y_t \to E[y_t]"
          label="Ergodic Theorem"
          tag="2.2.14"
          description="Time averages equal ensemble averages for ergodic chains. Justifies using simulated moments to estimate model parameters."
          color="var(--yellow)"
          purpose="Defines a linear process where current values depend on past values plus noise."
          intuition="The coefficient ρ governs persistence. When |ρ| < 1, shocks die out geometrically; the process is stationary and reverts to its mean. The half-life of a shock is -ln(2)/ln(ρ)."
          notation="x_t — time series value; ρ — autocorrelation / persistence; ε_t — white noise innovation; σ — standard deviation of innovations"
        />
        <EquationCard
          latex="E[y_{t+k} \mid x_t] = P^k \bar{y}"
          label="k-Step Forecast"
          tag="2.2.10"
          description="The k-period ahead forecast of y is (P^k)i row applied to the payoff vector. Present value: (I-βP)^{-1}ȳ."
          color="var(--green)"
          purpose="Stacks a system of linear difference equations into a single first-order vector system."
          intuition="Any VAR(p) can be written as a VAR(1) by augmenting the state. The companion matrix A captures the full dynamics: impulse responses are powers A^k applied to the shock vector."
          notation="z_t — state vector; A — companion / transition matrix; C — constant term; ε_t — vector of innovations; Σ — covariance matrix of innovations"
        />
      </div>
    </section>

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 2: KALMAN FILTER                                 -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Kalman Filter</h2>
      <p class="section-desc">
        Optimal state estimation for a linear-Gaussian system.
        The filter tracks the hidden state x<sub>t</sub> from noisy observations y<sub>t</sub>.
        Watch how the posterior variance Σ<sub>t</sub> converges to the steady-state (DARE solution).
      </p>

      <div class="eq-grid">
        <EquationCard
          latex="x_{t+1} = a \, x_t + c \, w_t, \quad w_t \sim \mathcal{N}(0, \sigma_w^2)"
          label="State Transition"
          tag="2.7.1"
          description="Hidden state evolves as an AR(1) with Gaussian shocks."
          :highlight="true"
          purpose="Defines a linear process where current values depend on past values plus noise."
          intuition="The coefficient ρ governs persistence. When |ρ| < 1, shocks die out geometrically; the process is stationary and reverts to its mean. The half-life of a shock is -ln(2)/ln(ρ)."
          notation="x_t — time series value; ρ — autocorrelation / persistence; ε_t — white noise innovation; σ — standard deviation of innovations"
        />
        <EquationCard
          latex="y_t = g \, x_t + v_t, \quad v_t \sim \mathcal{N}(0, \sigma_v^2)"
          label="Observation Equation"
          tag="2.7.2"
          description="We observe a noisy linear function of the state."
          color="var(--cyan)"
          purpose="Stacks a system of linear difference equations into a single first-order vector system."
          intuition="Any VAR(p) can be written as a VAR(1) by augmenting the state. The companion matrix A captures the full dynamics: impulse responses are powers A^k applied to the shock vector."
          notation="z_t — state vector; A — companion / transition matrix; C — constant term; ε_t — vector of innovations; Σ — covariance matrix of innovations"
        />
        <EquationCard
          latex="K_t = \frac{a \, \Sigma_t^- \, g}{g^2 \Sigma_t^- + \sigma_v^2}"
          label="Kalman Gain"
          tag="2.7.5"
          description="Optimal weight on new observation vs. prior. Converges to K∞ as Σ→Σ∞."
          color="var(--yellow)"
          purpose="Decomposes the variance of a stationary process by frequency, showing where fluctuations are concentrated."
          intuition="The area under the spectral density between frequencies ω₁ and ω₂ equals the variance attributable to that frequency band. Business-cycle researchers focus on cycles of 6–32 quarters."
          notation="S(ω) — spectral density at frequency ω; γ(j) — autocovariance at lag j; ω — angular frequency in [0,π]; i — imaginary unit"
        />
      </div>

      <!-- Parameters -->
      <div class="params-grid">
        <SliderControl v-model="kf_a" :min="0.1" :max="0.99" :step="0.01" label="a \text{ (persistence)}" />
        <SliderControl v-model="kf_sigmaW" :min="0.1" :max="3.0" :step="0.05" label="\sigma_w \text{ (process noise)}" />
        <SliderControl v-model="kf_sigmaV" :min="0.1" :max="3.0" :step="0.05" label="\sigma_v \text{ (obs. noise)}" />
        <SliderControl v-model="kf_T" :min="20" :max="200" :step="5" label="T \text{ (steps)}" :decimals="0" />
        <SliderControl v-model="kf_seed" :min="1" :max="999" :step="1" label="\text{seed}" :decimals="0" />
      </div>

      <!-- State estimation chart -->
      <div class="chart-panel">
        <div class="chart-label">State Estimation: True x<sub>t</sub> vs Filtered x̂<sub>t</sub></div>
        <svg viewBox="0 0 820 260" style="width:100%; height:auto">
          <g :transform="`translate(${kfM.l},${kfM.t})`">
            <!-- Grid -->
            <line v-for="t in kfXTicks" :key="'kfxg-'+t"
              :x1="kfXScale(t)" :x2="kfXScale(t)" :y1="0" :y2="kfIH"
              stroke="var(--border)" stroke-width="1" />
            <line v-for="y in kfYTicks" :key="'kfyg-'+y"
              :x1="0" :x2="kfIW" :y1="kfYScale(y)" :y2="kfYScale(y)"
              stroke="var(--border)" stroke-width="1" />

            <!-- Zero line -->
            <line :x1="0" :x2="kfIW" :y1="kfYScale(0)" :y2="kfYScale(0)"
              stroke="var(--dim)" stroke-width="1" stroke-dasharray="3 3" />

            <!-- Observations (dots) -->
            <circle
              v-for="(yVal, t) in kfData.y" :key="'obs-'+t"
              :cx="kfXScale(t)" :cy="kfYScale(yVal)"
              r="2" fill="var(--dim)" opacity="0.5"
            />

            <!-- True state -->
            <path :d="makeLine(kfData.x, kfXScale, kfYScale)" fill="none"
              stroke="var(--cyan)" stroke-width="2" opacity="0.8" />

            <!-- Filtered estimate -->
            <path :d="makeLine(kfData.xHat, kfXScale, kfYScale)" fill="none"
              stroke="var(--accent)" stroke-width="2.5" />

            <!-- ±2σ band around filtered estimate -->
            <path
              :d="kfBandPath"
              fill="var(--accent)" opacity="0.08"
            />

            <!-- Legend -->
            <g transform="translate(4,4)">
              <rect x="0" y="0" width="130" height="52" rx="3" fill="var(--panel)" opacity="0.9" />
              <circle cx="9" cy="11" r="2" fill="var(--dim)" opacity="0.5" />
              <text x="16" y="14" font-size="9" fill="var(--muted)">Observations y_t</text>
              <line x1="5" x2="18" y1="25" y2="25" stroke="var(--cyan)" stroke-width="2" />
              <text x="22" y="28" font-size="9" fill="var(--muted)">True state x_t</text>
              <line x1="5" x2="18" y1="39" y2="39" stroke="var(--accent)" stroke-width="2.5" />
              <text x="22" y="42" font-size="9" fill="var(--muted)">Filtered x̂_t ±2σ</text>
            </g>

            <!-- Axes -->
            <g :transform="`translate(0,${kfIH})`">
              <line :x2="kfIW" stroke="var(--border)" />
              <text v-for="t in kfXTicks" :key="'kfxt-'+t"
                :x="kfXScale(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t }}</text>
              <text :x="kfIW/2" y="28" text-anchor="middle" font-size="9" fill="var(--muted)">t</text>
            </g>
            <g>
              <line :y2="kfIH" stroke="var(--border)" />
              <text v-for="y in kfYTicks" :key="'kfyt-'+y"
                x="-5" :y="kfYScale(y)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ y.toFixed(1) }}</text>
            </g>
          </g>
        </svg>
      </div>

      <!-- Variance convergence + Kalman gain -->
      <div class="charts-row">
        <div class="chart-panel">
          <div class="chart-label">Posterior Variance Σ<sub>t</sub> → Σ<sub>∞</sub></div>
          <svg viewBox="0 0 400 160" style="width:100%; height:auto">
            <g :transform="`translate(${varM.l},${varM.t})`">
              <line v-for="(_, i) in 4" :key="'vg-'+i"
                :x1="0" :x2="varIW"
                :y1="varIH * i / 3" :y2="varIH * i / 3"
                stroke="var(--border)" />

              <!-- Steady-state line -->
              <line :x1="0" :x2="varIW"
                :y1="varYScale(kfData.SigmaSS)" :y2="varYScale(kfData.SigmaSS)"
                stroke="var(--green)" stroke-dasharray="4 3" opacity="0.7" />
              <text :x="varIW + 2" :y="varYScale(kfData.SigmaSS) + 4"
                font-size="8" fill="var(--green)">Σ∞</text>

              <!-- Variance path -->
              <path :d="makeLine(kfData.sigmas, varXScale, varYScale)" fill="none"
                stroke="var(--yellow)" stroke-width="2" />

              <g :transform="`translate(0,${varIH})`">
                <line :x2="varIW" stroke="var(--border)" />
                <text :x="varIW/2" y="20" text-anchor="middle" font-size="9" fill="var(--dim)">t</text>
              </g>
              <g>
                <line :y2="varIH" stroke="var(--border)" />
              </g>
            </g>
          </svg>
        </div>

        <div class="kalman-insight">
          <div class="insight-label">Kalman Filter Insight</div>
          <p>
            Steady-state gain
            <span v-html="renderMath(`K_\\infty = ${kfData.Kss.toFixed(4)}`, false)" />.
            This means the filter places <strong>{{ (kfData.Kss * 100).toFixed(1) }}%</strong> weight
            on new observations and <strong>{{ ((1 - kfData.Kss) * 100).toFixed(1) }}%</strong> on the prior.
          </p>
          <p class="mt-8">
            <strong>High σ<sub>v</sub> / low σ<sub>w</sub></strong> → K small (trust the model).<br/>
            <strong>Low σ<sub>v</sub> / high σ<sub>w</sub></strong> → K large (trust the data).
          </p>
          <p class="mt-8">
            Steady-state variance
            <span v-html="renderMath(`\\Sigma_\\infty = ${kfData.SigmaSS.toFixed(4)}`, false)" />.
            This is the DARE solution — same Riccati equation as LQ control (Ch. 5).
          </p>
        </div>
      </div>
    </section>

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 3: IMPULSE RESPONSE FUNCTION                    -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Impulse Response Function</h2>
      <p class="section-desc">
        A unit shock to variable {{ irfShockVar === 0 ? 'x₁' : 'x₂' }} propagates through
        the system x<sub>t+1</sub> = Ax<sub>t</sub>.
        Eigenvalues determine stability: |λ| &lt; 1 ⟹ stationary.
      </p>

      <EquationCard
        latex="x_{t+1} = A x_t, \quad x_0 = e_k \quad \Rightarrow \quad x_t = A^t e_k"
        label="Linear State-Space IRF"
        tag="2.4.3"
        description="The IRF is the t-th column of A^t. Decay rate governed by eigenvalues of A."
        :highlight="true"
        purpose="Stacks a system of linear difference equations into a single first-order vector system."
        intuition="Any VAR(p) can be written as a VAR(1) by augmenting the state. The companion matrix A captures the full dynamics: impulse responses are powers A^k applied to the shock vector."
        notation="z_t — state vector; A — companion / transition matrix; C — constant term; ε_t — vector of innovations; Σ — covariance matrix of innovations"
      />

      <div class="params-grid">
        <SliderControl v-model="irf_a11" :min="-1" :max="1" :step="0.05" label="a_{11}" />
        <SliderControl v-model="irf_a12" :min="-1" :max="1" :step="0.05" label="a_{12}" />
        <SliderControl v-model="irf_a21" :min="-1" :max="1" :step="0.05" label="a_{21}" />
        <SliderControl v-model="irf_a22" :min="-1" :max="1" :step="0.05" label="a_{22}" />
        <div class="shock-picker">
          <span class="init-label">Shock variable:</span>
          <button class="state-btn" :class="{ active: irfShockVar === 0 }" @click="irfShockVar = 0">x₁</button>
          <button class="state-btn" :class="{ active: irfShockVar === 1 }" @click="irfShockVar = 1">x₂</button>
        </div>
      </div>

      <!-- Stability indicator -->
      <div class="stability-info" :class="{ stable: isStable, unstable: !isStable }">
        <span class="stability-dot" />
        <span>{{ isStable ? 'STABLE' : 'UNSTABLE' }}</span>
        <span class="mono stability-detail">
          ρ(A) = {{ spectralRadius.toFixed(3) }}
          <template v-if="eigenvalues[0].im === 0">
            | λ = {{ eigenvalues[0].re.toFixed(3) }}, {{ eigenvalues[1].re.toFixed(3) }}
</template>
          <template v-else>
            | λ = {{ eigenvalues[0].re.toFixed(3) }} ± {{ Math.abs(eigenvalues[0].im).toFixed(3) }}i
          </template>
        </span>
      </div>

      <!-- IRF chart -->
      <div class="chart-panel">
        <div class="chart-label">Impulse Response: shock to {{ irfShockVar === 0 ? 'x₁' : 'x₂' }}</div>
        <svg viewBox="0 0 520 240" style="width:100%; height:auto">
          <g :transform="`translate(${irfM.l},${irfM.t})`">
            <!-- Grid -->
            <line v-for="t in irfXTicks" :key="'irfxg-'+t"
              :x1="irfXScale(t)" :x2="irfXScale(t)" :y1="0" :y2="irfIH"
              stroke="var(--border)" />
            <line v-for="y in irfYTicks" :key="'irfyg-'+y"
              :x1="0" :x2="irfIW" :y1="irfYScale(y)" :y2="irfYScale(y)"
              stroke="var(--border)" />

            <!-- Zero line -->
            <line :x1="0" :x2="irfIW" :y1="irfYScale(0)" :y2="irfYScale(0)"
              stroke="var(--dim)" stroke-width="1" stroke-dasharray="3 3" />

            <!-- IRF paths -->
            <path :d="makeIrfPath(0)" fill="none" stroke="var(--accent)" stroke-width="2.5" />
            <path :d="makeIrfPath(1)" fill="none" stroke="var(--cyan)" stroke-width="2" />

            <!-- Dots at integer horizons -->
            <circle v-for="(pt, t) in irfData" :key="'irf0-'+t"
              :cx="irfXScale(t)" :cy="irfYScale(pt[0])"
              r="2.5" :fill="colors.accent" opacity="0.7" />
            <circle v-for="(pt, t) in irfData" :key="'irf1-'+t"
              :cx="irfXScale(t)" :cy="irfYScale(pt[1])"
              r="2" :fill="colors.cyan" opacity="0.7" />

            <!-- Legend -->
            <g transform="translate(4,4)">
              <rect x="0" y="0" width="60" height="36" rx="3" fill="var(--panel)" opacity="0.9" />
              <line x1="5" x2="18" y1="11" y2="11" stroke="var(--accent)" stroke-width="2.5" />
              <text x="22" y="14" font-size="9" fill="var(--muted)">x₁</text>
              <line x1="5" x2="18" y1="25" y2="25" stroke="var(--cyan)" stroke-width="2" />
              <text x="22" y="28" font-size="9" fill="var(--muted)">x₂</text>
            </g>

            <!-- Axes -->
            <g :transform="`translate(0,${irfIH})`">
              <line :x2="irfIW" stroke="var(--border)" />
              <text v-for="t in irfXTicks" :key="'irfxt-'+t"
                :x="irfXScale(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t }}</text>
              <text :x="irfIW/2" y="28" text-anchor="middle" font-size="9" fill="var(--muted)">horizon t</text>
            </g>
            <g>
              <line :y2="irfIH" stroke="var(--border)" />
              <text v-for="y in irfYTicks" :key="'irfyt-'+y"
                x="-5" :y="irfYScale(y)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ y.toFixed(2) }}</text>
            </g>
          </g>
        </svg>
      </div>

      <!-- Matrix display -->
      <div class="charts-row">
        <MatrixDisplay
          :data="[[irf_a11, irf_a12], [irf_a21, irf_a22]]"
          :rowLabels="['x₁', 'x₂']"
          :colLabels="['x₁', 'x₂']"
          title="A matrix"
          colorScheme="diverging"
        />
        <div class="iteration-insight">
          <div class="insight-label">Eigenvalue Insight</div>
          <p>
            Complex eigenvalues (nonzero imaginary part) produce <strong>oscillatory</strong> IRFs —
            the response spirals toward zero. Real eigenvalues give monotone decay.
          </p>
          <p class="mt-8">
            The spectral radius ρ(A) = max|λᵢ| governs the rate:
            half-life ≈ ln(2)/ln(1/ρ) = <strong>{{ (Math.log(2) / Math.log(1 / Math.max(spectralRadius, 0.001))).toFixed(1) }}</strong> periods.
          </p>
        </div>
      </div>
    </section>

    <!-- SECTION 4: SECOND MOMENTS AND THE SPECTRUM -->
    <section class="section">
      <h2 class="section-title">Second Moments and the Spectrum of an AR(2) <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        Write the AR(2) z<sub>t+1</sub> = ρ<sub>1</sub>z<sub>t</sub> + ρ<sub>2</sub>z<sub>t−1</sub> + σw<sub>t+1</sub> in companion form
        x<sub>t</sub> = [z<sub>t</sub>, z<sub>t−1</sub>]′ with A = [[ρ<sub>1</sub>, ρ<sub>2</sub>], [1, 0]]. The stationary covariance solves the
        discrete Lyapunov equation (2.4.10), computed here by the doubling algorithm. Autocovariances follow from (2.4.11), and the spectrum (2.11.2)
        is their Fourier transform. When the eigenvalues of A are complex, the autocorrelations oscillate and the spectrum has a peak away from zero,
        which is how a linear model generates cycles. (The peak of the spectrum is near, but not exactly at, the eigenvalue angle θ.)
      </p>
      <div class="eq-row">
        <EquationCard :latex="'\\Sigma_{\\infty} = A\\Sigma_{\\infty}A\' + CC\''" label="Stationary covariance (Lyapunov equation)" tag="2.4.10"
          purpose="Gives the unconditional covariance matrix of a stable linear state-space system."
          intuition="Take variances of both sides of xₜ₊₁ = Axₜ + Cwₜ₊₁ and impose that the covariance is the same at t and t+1. It has a solution when all eigenvalues of A are inside the unit circle."
          notation="Σ_∞ — stationary covariance of xₜ; A — transition matrix; C — loading of the shocks" />
        <EquationCard :latex="'E(x_{t+j}-\\mu)(x_t-\\mu)\' = A^j\\Sigma_{\\infty}'" label="Autocovariances" tag="2.4.11" color="cyan"
          purpose="The j-th autocovariance is the stationary covariance pushed forward j periods by A."
          intuition="The shocks after t are uncorrelated with x_t, so only the predictable part Aʲxₜ of xₜ₊ⱼ co-moves with xₜ."
          notation="A^j — j-th power of A; μ — stationary mean (zero here)" />
        <EquationCard :latex="'S_x(\\omega) = [I - Ae^{-i\\omega}]^{-1}CC\'[I - A\'e^{+i\\omega}]^{-1}'" label="Spectral density" tag="2.11.2" color="yellow"
          purpose="Decomposes the variance of the process by frequency ω. For the AR(2) its (1,1) element is σ²/|1 − ρ₁e^{−iω} − ρ₂e^{−2iω}|²."
          intuition="A peak at frequency ω* means that cycles of length 2π/ω* periods account for an unusually large share of the variance."
          notation="ω — frequency in radians per period; S_x(ω) — spectral density matrix" />
      </div>
      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="arRho1" :min="-1.9" :max="1.9" :step="0.01" label="\rho_1" :decimals="2" />
          <SliderControl v-model="arRho2" :min="-0.95" :max="0.95" :step="0.01" label="\rho_2" :decimals="2" />
          <SliderControl v-model="arSigma" :min="0.2" :max="2" :step="0.05" label="\sigma" :decimals="2" />
        </div>
        <div class="stats-col">
          <div class="stat-card"><div class="stat-label">eigenvalues of A</div>
            <div class="stat-val mono" :style="{ color: arStationary ? colors.green : colors.red }">
              <template v-if="arRoots.complex">{{ fmt(arRoots.l1, 3) }} ± {{ fmt(arRoots.l2, 3) }}i</template>
              <template v-else>{{ fmt(arRoots.l1, 3) }}, {{ fmt(arRoots.l2, 3) }}</template>
            </div>
          </div>
          <div class="stat-card"><div class="stat-label">modulus | cycle length 2π/θ</div>
            <div class="stat-val mono" :style="{ color: colors.yellow }">{{ fmt(arRoots.modulus, 3) }} | {{ arRoots.complex ? fmt(2 * Math.PI / arRoots.angle, 2) : '—' }}</div>
          </div>
          <div class="stat-card"><div class="stat-label">var(z) = Σ∞[1,1]</div>
            <div class="stat-val mono" :style="{ color: colors.accent }">{{ arSigmaInf ? fmt(arSigmaInf[0][0], 3) : 'not stationary' }}</div>
          </div>
        </div>
      </div>
      <div v-if="arStationary" class="two-charts">
        <PlotXY :series="arAcfSeries" :x-domain="[-0.5, 24.5]" :y-domain="[-1, 1]" :x-decimals="0"
          x-label="lag j" y-label="corr(z_t, z_{t−j})" title="Autocorrelation function from A^j Σ∞" legend="none" />
        <PlotXY :series="arSpecSeries" :markers="arSpecMarkers" :x-domain="[0, Math.PI]" :y-domain="[0, arSpecData.peakS * 1.18]"
          x-label="frequency ω (radians)" y-label="S(ω)" title="Spectral density (2.11.2)" legend="none" />
      </div>
      <p v-else class="section-desc" :style="{ color: colors.red }">
        The largest eigenvalue has modulus {{ fmt(arRoots.modulus, 3) }} ≥ 1, so the process is not covariance stationary and (2.4.10) has no solution.
        Move (ρ₁, ρ₂) back inside the triangle ρ₂ &gt; −1, ρ₂ &lt; 1 − ρ₁, ρ₂ &lt; 1 + ρ₁.
      </p>
    </section>

    <!-- SECTION 5: MUTH'S ADAPTIVE EXPECTATIONS -->
    <section class="section">
      <h2 class="section-title">Muth: Adaptive Expectations as a Kalman Filter <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        Muth (1960) asked for which process adaptive expectations x̂<sub>t+1</sub> = (1 − K)x̂<sub>t</sub> + Ky<sub>t</sub> is the optimal forecast.
        The answer is a random walk observed with noise. The Kalman filter's variance recursion (2.10.4) converges to a fixed point Σ, and the gain
        K = Σ/(Σ + R) is then constant. The left chart iterates the Riccati map from Σ<sub>0</sub>; the right chart runs the filter on simulated data.
        With Q = 0 the hidden state is a constant, 1/Σ<sub>t+1</sub> = 1/Σ<sub>t</sub> + 1/R (2.10.9), and the gain falls to zero, as in Jovanovic's matching model.
      </p>
      <div class="eq-row">
        <EquationCard :latex="'\\Sigma_{t+1} = \\frac{\\Sigma_t(R+Q) + QR}{\\Sigma_t + R}'" label="Riccati equation, random walk plus noise" tag="2.10.4"
          purpose="Updates the variance of the one-step-ahead forecast error of the hidden state."
          intuition="Each observation shrinks uncertainty, and the random-walk innovation adds Q back. The two forces balance at Σ = [Q + √(Q² + 4QR)]/2."
          notation="Σ_t — prior variance of x_t given y^{t−1}; Q — variance of the state innovation w; R — variance of the measurement noise v" />
        <EquationCard :latex="'\\hat x_{t+1} = (1-K)\\hat x_t + K y_t'" label="Adaptive expectations" tag="2.10.5" color="cyan"
          purpose="With the stationary gain K, the optimal forecast is a geometric distributed lag of past observations, (2.10.1a)."
          intuition="The weight on yₜ₋ⱼ is K(1−K)ʲ. A high signal-to-noise ratio Q/R makes K large, so the forecast reacts strongly to the latest observation."
          notation="x̂_t — forecast of x_t from y^{t−1}; K — Kalman gain; y_t — noisy observation" />
      </div>
      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="muthQ" :min="0" :max="2" :step="0.01" label="Q" :decimals="2" />
          <SliderControl v-model="muthR" :min="0.1" :max="4" :step="0.05" label="R" :decimals="2" />
          <SliderControl v-model="muthS0" :min="0" :max="8" :step="0.1" label="\Sigma_0" :decimals="1" />
          <button class="preset-btn new-draw" @click="muthSeed++">New shock draw</button>
        </div>
        <div class="stats-col">
          <div class="stat-card"><div class="stat-label">fixed point Σ</div><div class="stat-val mono" :style="{ color: colors.accent }">{{ fmt(muthSigmaStar, 4) }}</div></div>
          <div class="stat-card"><div class="stat-label">stationary gain K</div><div class="stat-val mono" :style="{ color: colors.cyan }">{{ fmt(muthK, 4) }}</div></div>
          <div class="stat-card"><div class="stat-label">mean lag (1 − K)/K</div><div class="stat-val mono" :style="{ color: colors.yellow }">{{ muthK > 0 ? fmt((1 - muthK) / muthK, 2) : '∞' }}</div></div>
        </div>
      </div>
      <div class="two-charts">
        <PlotXY :series="muthMapSeries" diagonal :x-domain="[0, muthDomain]" :y-domain="[0, muthDomain]"
          :markers="[{ x: muthSigmaStar, y: muthSigmaStar, label: 'Σ', color: colors.yellow, r: 5 }]"
          x-label="Σ_t" y-label="Σ_{t+1}" title="Riccati map and its fixed point" legend="bottom-right" />
        <PlotXY :series="muthSimSeries" x-label="t" y-label="level" title="Filtering a random walk observed with noise" legend="top-left" />
      </div>
    </section>

    <!-- WORKED EXAMPLES -->
    <section class="section">
      <h2 class="section-title">Worked Examples</h2>
      <WorkedExample title="Employment as a two-state Markov chain" reference="§2.2"
        problem="A worker loses a job with probability $p$ and finds one with probability $q$ each period. Compute the stationary distribution, expected spell lengths, the rate at which the distribution converges, and the probability that a worker unemployed today is employed $k$ periods from now."
        :steps="mcSteps"
        conclusion="The stationary unemployment rate $p/(p+q)$ depends only on the ratio of the flows. How fast the chain forgets its starting point depends on the second eigenvalue $1 - p - q$, which is close to one when both flows are small.">
        <SliderControl v-model="mcP" :min="0.005" :max="0.2" :step="0.005" label="p \;(\text{job loss})" />
        <SliderControl v-model="mcQ" :min="0.05" :max="0.9" :step="0.01" label="q \;(\text{job finding})" :decimals="2" />
        <SliderControl v-model="mcK" :min="1" :max="24" :step="1" label="k" :decimals="0" />
      </WorkedExample>
      <WorkedExample title="Permanent income: random walk plus transitory income" reference="§2.12.3"
        problem="Income is the sum of a permanent (random walk) and a transitory (i.i.d.) component. Use the state-space formula (2.12.18a) to find how consumption responds to each shock and compare the volatility of consumption and income growth."
        :steps="pihSteps"
        conclusion="Permanent shocks pass through one for one. Transitory shocks are spread over the infinite future, so consumption moves only by their annuity value $(1-\beta)\sigma_2$. This is the second classic example of §2.12.3 and the reason consumption growth is much smoother than income growth.">
        <SliderControl v-model="piBeta" :min="0.8" :max="0.99" :step="0.01" label="\beta" :decimals="2" />
        <SliderControl v-model="piS1" :min="0" :max="0.5" :step="0.01" label="\sigma_1" :decimals="2" />
        <SliderControl v-model="piS2" :min="0" :max="1" :step="0.01" label="\sigma_2" :decimals="2" />
      </WorkedExample>
    </section>

    <!-- EXERCISES -->
    <section class="section">
      <h2 class="section-title">Exercises</h2>
      <ExerciseCard number="2.A" title="Stationary distribution of a two-state chain" difficulty="easy" reference="eq. 2.2.4"
        prompt="A Markov chain has transition matrix $P = \begin{bmatrix} 0.9 & 0.1 \\ 0.5 & 0.5 \end{bmatrix}$. Compute the stationary probability $\pi_1$ of state 1."
        :answer="0.5 / 0.6" answer-label="$\pi_1 =$"
        :hints="['Solve $\\pi\' = \\pi\' P$: the flow out of state 1, $0.1\\,\\pi_1$, equals the flow in, $0.5\\,\\pi_2$.', 'Use $\\pi_2 = 1 - \\pi_1$.']"
        :solution="['From $0.1\\,\\pi_1 = 0.5\\,(1 - \\pi_1)$ we get $0.6\\,\\pi_1 = 0.5$.', '$\\pi_1 = 5/6 \\approx 0.8333$ and $\\pi_2 = 1/6$. In general $\\pi_1 = P_{21}/(P_{12} + P_{21})$.']" />
      <ExerciseCard number="2.B" title="Stationary variance of an AR(1)" difficulty="easy" reference="eq. 2.4.10"
        prompt="For $x_{t+1} = 0.8\,x_t + 0.5\,w_{t+1}$ with $w_{t+1} \sim N(0, 1)$, solve the Lyapunov equation $\Sigma = A\Sigma A' + CC'$ for the stationary variance."
        :answer="0.25 / (1 - 0.64)" answer-label="$\Sigma =$"
        :hints="['In the scalar case the equation is $\\Sigma = a^2\\Sigma + c^2$.']"
        :solution="['$\\Sigma(1 - a^2) = c^2$, so $\\Sigma = c^2/(1 - a^2) = 0.25/(1 - 0.64) = 0.25/0.36$.', '$\\Sigma \\approx 0.6944$, and the standard deviation is $0.8333$.']" />
      <ExerciseCard number="2.C" title="Muth's stationary Kalman gain" difficulty="medium" reference="eqs. 2.10.3–2.10.4"
        prompt="A random walk $x_{t+1} = x_t + w_{t+1}$ with $\operatorname{var}(w) = Q = 1$ is observed as $y_t = x_t + v_t$ with $\operatorname{var}(v) = R = 4$. Find the stationary Kalman gain $K$ in the adaptive-expectations formula $\hat x_{t+1} = (1-K)\hat x_t + K y_t$."
        :answer="((1 + Math.sqrt(17)) / 2) / ((1 + Math.sqrt(17)) / 2 + 4)" answer-label="$K =$"
        :hints="['At the fixed point of (2.10.4), $\\Sigma^2 - Q\\Sigma - QR = 0$.', '$\\Sigma = [Q + \\sqrt{Q^2 + 4QR}]/2$, then $K = \\Sigma/(\\Sigma + R)$.']"
        :solution="['Setting $\\Sigma_{t+1} = \\Sigma_t = \\Sigma$ in (2.10.4) gives $\\Sigma(\\Sigma + R) = \\Sigma(R + Q) + QR$, i.e. $\\Sigma^2 - \\Sigma - 4 = 0$.', 'The positive root is $\\Sigma = (1 + \\sqrt{17})/2 = 2.5616$.', '$K = 2.5616/(2.5616 + 4) = 0.3904$. The forecast puts weight $0.39$ on the newest observation and $0.39 \\times 0.61^j$ on the observation $j$ periods back.']" />
      <ExerciseCard number="2.D" title="Expected discounted sum of an AR(1)" difficulty="medium" reference="eq. 2.4.18"
        prompt="Let $y_t = x_t$ with $x_{t+1} = 0.9\,x_t + w_{t+1}$. With $\beta = 0.95$ and $x_t = 2$, compute $E_t \sum_{j=0}^{\infty} \beta^j y_{t+j} = G(I - \beta A)^{-1}x_t$."
        :answer="2 / (1 - 0.95 * 0.9)" answer-label="$E_t \sum_j \beta^j y_{t+j} =$"
        :hints="['$E_t y_{t+j} = 0.9^j x_t$.', 'Sum the geometric series $\\sum_j (0.95 \\times 0.9)^j$.']"
        :solution="['By (2.4.17), $E_t x_{t+j} = A^j x_t = 0.9^j \\cdot 2$.', 'So the sum is $2\\sum_j 0.855^j = 2/(1 - 0.855) = 2/0.145 \\approx 13.79$, which is $G(I - \\beta A)^{-1}x_t$ with $G = 1$, $A = 0.9$.']" />
      <ExerciseCard number="2.E" title="Variance of an AR(2)" difficulty="hard" reference="eqs. 2.4.10–2.4.11"
        prompt="Let $z_{t+1} = z_t - 0.5\,z_{t-1} + w_{t+1}$ with $\operatorname{var}(w) = 1$. Compute the unconditional variance $\gamma_0 = \operatorname{var}(z_t)$. (You can check your answer with the AR(2) section above by setting $\rho_1 = 1$, $\rho_2 = -0.5$, $\sigma = 1$.)"
        :answer="2.4" answer-label="$\gamma_0 =$"
        :hints="['Use the Yule–Walker equations: $\\gamma_1 = \\rho_1\\gamma_0 + \\rho_2\\gamma_1$ and $\\gamma_0 = \\rho_1\\gamma_1 + \\rho_2\\gamma_2 + \\sigma^2$, with $\\gamma_2 = \\rho_1\\gamma_1 + \\rho_2\\gamma_0$.', 'The first equation gives $\\gamma_1 = \\rho_1\\gamma_0/(1-\\rho_2) = \\tfrac23\\gamma_0$.']"
        :solution="['From $\\gamma_1 = \\gamma_0 - 0.5\\gamma_1$: $\\gamma_1 = \\tfrac23\\gamma_0$. Then $\\gamma_2 = \\gamma_1 - 0.5\\gamma_0 = \\tfrac16\\gamma_0$.', 'Substitute into $\\gamma_0 = \\gamma_1 - 0.5\\gamma_2 + 1 = \\tfrac23\\gamma_0 - \\tfrac1{12}\\gamma_0 + 1 = \\tfrac{7}{12}\\gamma_0 + 1$.', 'So $\\tfrac{5}{12}\\gamma_0 = 1$ and $\\gamma_0 = 2.4$. The companion-form Lyapunov equation (2.4.10) gives $\\Sigma_\\infty = \\begin{bmatrix} 2.4 & 1.6 \\\\ 1.6 & 2.4 \\end{bmatrix}$, whose off-diagonal element is $\\gamma_1$.']" />
      <ExerciseCard number="2.F" title="Learning a constant" difficulty="medium" reference="eq. 2.10.9"
        prompt="In Jovanovic’s matching model the hidden state is constant ($Q = 0$), so $1/\Sigma_{t+1} = 1/\Sigma_t + 1/R$. What happens to the Kalman gain $K_t = \Sigma_t/(\Sigma_t + R)$ as $t \to \infty$?"
        :choices="['It converges to a positive constant, as in Muth’s model.', 'It converges to zero: after many observations each new one barely changes the estimate.', 'It converges to one: the estimate follows the latest observation.', 'It oscillates, because $\\Sigma_t$ alternates around $R$.']"
        :correct-choice="1"
        :hints="['Iterate the recursion: what is $1/\\Sigma_t$ after $t$ observations?']"
        :solution="['Iterating, $1/\\Sigma_t = 1/\\Sigma_0 + t/R$, so $\\Sigma_t = \\Sigma_0 R/(R + t\\Sigma_0) \\to 0$.', 'Then $K_t = \\Sigma_t/(\\Sigma_t + R) = \\Sigma_0/(R + (t+1)\\Sigma_0) \\to 0$, roughly like $1/t$. The estimate becomes the sample mean of the observations. With $Q > 0$ the state keeps moving, $\\Sigma$ stays bounded away from zero, and $K$ converges to a positive constant instead.']" />
    </section>

  <EquationDrawer :chapter="2" />
  </div>
</template>

<style scoped>

.ch-header { border-bottom: 1px solid var(--border); padding-bottom: 20px; }
.ch-num { font-size: 11px; color: var(--accent); font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; margin-bottom: 4px; }
.ch-title { font-size: 26px; font-weight: 700; color: var(--text); margin-bottom: 6px; }
.ch-subtitle { font-size: 14px; color: var(--muted); }

.section { display: flex; flex-direction: column; gap: 16px; }
.section-title {
  font-size: 17px; font-weight: 600; color: var(--text);
  display: flex; align-items: center; gap: 10px;
}
.section-badge {
  font-size: 9px; font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase;
  color: var(--accent);
  background: color-mix(in srgb, var(--accent) 12%, transparent);
  border: 1px solid color-mix(in srgb, var(--accent) 30%, transparent);
  border-radius: 3px; padding: 2px 6px;
}
.section-desc { font-size: 13px; color: var(--muted); line-height: 1.6; }

.subsection { display: flex; flex-direction: column; gap: 12px; margin-top: 16px; }
.subsection-title { font-size: 14px; font-weight: 600; color: var(--text); }

.eq-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
  gap: 12px;
}

.params-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
  gap: 16px;
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 16px;
}

/* ── Matrix Editor ── */
.matrix-editor {
  display: flex;
  gap: 24px;
  flex-wrap: wrap;
}
.me-left { flex: 1; min-width: 280px; }
.me-right { flex: 1; min-width: 260px; }
.me-label {
  font-size: 11px; font-weight: 700; text-transform: uppercase;
  letter-spacing: 0.06em; color: var(--muted); margin-bottom: 8px;
}
.me-presets {
  display: flex; gap: 6px; margin-bottom: 10px; flex-wrap: wrap;
}
.preset-btn {
  background: var(--panel); border: 1px solid var(--border); border-radius: 4px;
  padding: 3px 8px; font-size: 11px; color: var(--muted); cursor: pointer;
  transition: all 0.15s;
}
.preset-btn:hover { background: var(--highlight); border-color: var(--accent); color: var(--text); }

.p-table {
  border-collapse: collapse;
  width: 100%;
}
.p-table th {
  font-size: 10px; color: var(--dim); font-weight: 600;
  text-transform: uppercase; padding: 4px 6px; text-align: center;
}
.p-table td { padding: 3px; }
.row-label { font-size: 11px; font-weight: 600; padding-right: 8px; white-space: nowrap; }
.p-input {
  width: 56px;
  background: var(--panel); border: 1px solid var(--border);
  border-radius: 3px; padding: 4px 6px; font-size: 12px;
  color: var(--text); text-align: center;
  transition: border-color 0.15s;
}
.p-input:focus { outline: none; border-color: var(--accent); }

/* ── Distribution bars ── */
.dist-bars { display: flex; flex-direction: column; gap: 6px; }
.dist-bar-wrap { display: flex; align-items: center; gap: 8px; }
.dist-bar-label { font-size: 11px; font-weight: 600; min-width: 64px; text-align: right; }
.dist-bar-track {
  flex: 1; height: 16px; background: var(--panel);
  border: 1px solid var(--border); border-radius: 3px; overflow: hidden;
}
.dist-bar-fill { height: 100%; border-radius: 2px; transition: width 0.3s ease; }
.dist-bar-val { font-size: 11px; color: var(--muted); min-width: 44px; }

/* ── State buttons ── */
.init-state-picker, .shock-picker { display: flex; align-items: center; gap: 8px; flex-wrap: wrap; }
.init-label { font-size: 12px; color: var(--muted); }
.state-btn {
  background: var(--panel); border: 1px solid var(--border); border-radius: 4px;
  padding: 4px 10px; font-size: 11px; color: var(--muted); cursor: pointer;
  transition: all 0.15s;
}
.state-btn.active { color: #fff; }
.state-btn:hover:not(.active) { background: var(--highlight); border-color: var(--dim); }

/* ── Charts ── */
.charts-row { display: flex; gap: 16px; flex-wrap: wrap; align-items: flex-start; }
.chart-panel {
  background: var(--card); border: 1px solid var(--border);
  border-radius: var(--radius); overflow: hidden; flex: 1; min-width: 300px;
}
.chart-label {
  padding: 8px 14px; font-size: 11px; font-weight: 600; color: var(--muted);
  border-bottom: 1px solid var(--border);
  text-transform: uppercase; letter-spacing: 0.06em;
}

.convergence-row { display: flex; gap: 16px; align-items: flex-start; flex-wrap: wrap; }

.pi-current {
  background: var(--panel); border: 1px solid var(--border); border-radius: var(--radius);
  padding: 12px 16px; min-width: 180px;
}
.pi-val-row {
  display: flex; justify-content: space-between; gap: 12px;
  font-size: 12px; padding: 2px 0;
}

.kalman-insight, .iteration-insight {
  flex: 1; min-width: 200px;
  background: var(--panel); border: 1px solid var(--border); border-radius: var(--radius);
  padding: 14px 16px; font-size: 12.5px; color: var(--muted); line-height: 1.7;
  display: flex; flex-direction: column; gap: 8px;
}
.insight-label {
  font-size: 10px; font-weight: 700; text-transform: uppercase;
  letter-spacing: 0.07em; color: var(--dim);
}

/* ── Stability indicator ── */
.stability-info {
  display: flex; align-items: center; gap: 8px;
  background: var(--panel); border: 1px solid var(--border); border-radius: var(--radius);
  padding: 8px 14px; font-size: 12px; font-weight: 600;
}
.stability-info.stable { color: var(--green); border-color: color-mix(in srgb, var(--green) 40%, var(--border)); }
.stability-info.unstable { color: var(--red); border-color: color-mix(in srgb, var(--red) 40%, var(--border)); }
.stability-dot {
  width: 8px; height: 8px; border-radius: 50%;
  background: currentColor;
}
.stability-detail { font-weight: 400; font-size: 11px; color: var(--muted); margin-left: 8px; }

.sim-chart { display: block; }
.mt-8 { margin-top: 8px; }
.text-accent { color: var(--accent); }
/* New sections (visualizations, examples, exercises) */
.eq-row { display: flex; gap: 12px; flex-wrap: wrap; }
.eq-row > * { flex: 1 1 300px; }
.controls-row { display: flex; gap: 32px; align-items: flex-start; flex-wrap: wrap; }
.slider-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 8px 20px; min-width: 300px; flex: 1 1 380px; }
.stats-col { display: flex; flex-direction: column; gap: 10px; min-width: 220px; }
.stat-card { background: var(--card); border: 1px solid var(--border); border-radius: var(--radius); padding: 10px 14px; }
.stat-label { font-size: 11px; color: var(--muted); margin-bottom: 4px; }
.stat-val { font-size: 17px; font-weight: 600; }
.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; }
.new-draw { align-self: center; justify-self: start; }
</style>