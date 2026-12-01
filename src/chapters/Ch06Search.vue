<script setup lang="ts">
/**
 * Chapter 6: Search and Unemployment
 * Visualizations:
 *   1. McCall Reservation Wage — VFI on accept/reject, live w* threshold
 *   2. Distribution Shift + w*(β,c) Heatmap
 *   3. Duration Distribution — geometric(p) + cross-link to Ch29
 *   4. Jovanovic Belief Updating — Kalman-style optimal stopping
 */

import { ref, computed, watch, onUnmounted } from 'vue'
import { useRouter } from 'vue-router'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import StepAnimator from '@/components/StepAnimator.vue'
import ConvergenceMonitor from '@/components/ConvergenceMonitor.vue'
import { useAnimation } from '@/composables/useAnimation'
import { useSeededRNG } from '@/composables/useSeededRNG'
import { colors } from '@/theme/anthropic'
import { renderMath, fmt } from '@/composables/useMath'
import PlotXY, { type PlotSeries, type PlotMarker } from '@/components/PlotXY.vue'
import WorkedExample, { type ExampleStep } from '@/components/WorkedExample.vue'
import ExerciseCard from '@/components/ExerciseCard.vue'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'

const router = useRouter()

// ═══════════════════════════════════════════════════════════════
// SECTION 1: McCALL RESERVATION WAGE
// ═══════════════════════════════════════════════════════════════

const mc_beta = ref(0.95)    // discount factor
const mc_c    = ref(0.4)     // unemployment benefit
const mc_muW  = ref(1.0)     // log-normal mean of log-wage
const mc_sigW = ref(0.4)     // log-normal std of log-wage
const mc_N    = ref(80)      // discrete wage grid points

// Build discrete log-normal wage distribution
const wageGrid = computed(() => {
  const N = mc_N.value
  const mu = mc_muW.value
  const sig = mc_sigW.value
  // Grid from 5th to 95th percentile of log-normal
  const lo = Math.exp(mu - 2.5 * sig)
  const hi = Math.exp(mu + 2.5 * sig)
  return Array.from({ length: N }, (_, i) => lo + (i / (N - 1)) * (hi - lo))
})

// Probability masses f(w_i) — log-normal PDF discretized
const wagePDF = computed(() => {
  const grid = wageGrid.value
  const mu = mc_muW.value
  const sig = mc_sigW.value
  const dw = grid.length > 1 ? grid[1] - grid[0] : 1
  const raw = grid.map((w) => {
    if (w <= 0) return 0
    const lnw = Math.log(w)
    return Math.exp(-0.5 * ((lnw - mu) / sig) ** 2) / (w * sig * Math.sqrt(2 * Math.PI)) * dw
  })
  const total = raw.reduce((a, b) => a + b, 0)
  return total > 0 ? raw.map((v) => v / total) : raw
})

// VFI state
const mcV = ref<number[]>([])
const mcErrors = ref<number[]>([])

function resetMcCall() {
  // Initial guess: V₀(w) = w / (1 - β) (always accept)
  mcV.value = wageGrid.value.map((w) => w / (1 - mc_beta.value))
  mcErrors.value = []
}

// Expected continuation value = c + β Σ_j V(w_j) f(w_j)
function continuationValue(V: number[]): number {
  const pdf = wagePDF.value
  return mc_c.value + mc_beta.value * V.reduce((sum, v, j) => sum + v * pdf[j], 0)
}

const mcAnim = useAnimation({
  maxIter: 300,
  frameMs: 100,
  onStep: () => {
    const grid = wageGrid.value
    const b = mc_beta.value
    const V = mcV.value
    const cv = continuationValue(V)

    const newV = grid.map((w) => Math.max(w / (1 - b), cv))
    let err = 0
    for (let i = 0; i < newV.length; i++) err = Math.max(err, Math.abs(newV[i] - V[i]))
    mcV.value = newV
    mcErrors.value = [...mcErrors.value, err]
    return err > 1e-8
  },
})

watch([mc_beta, mc_c, mc_muW, mc_sigW, mc_N], () => {
  mcAnim.reset()
  resetMcCall()
})

onUnmounted(() => mcAnim.reset())

// Reservation wage w*: smallest w where accepting ≥ rejecting
const reservationWage = computed(() => {
  const grid = wageGrid.value
  const V = mcV.value
  const b = mc_beta.value
  if (V.length === 0) return grid[0]
  const cv = continuationValue(V)
  for (let i = 0; i < grid.length; i++) {
    if (grid[i] / (1 - b) >= cv) return grid[i]
  }
  return grid[grid.length - 1]
})

// Accept probability p = P(w ≥ w*)
const acceptProb = computed(() => {
  const wStar = reservationWage.value
  const grid = wageGrid.value
  const pdf = wagePDF.value
  return pdf.reduce((sum, f, i) => (grid[i] >= wStar ? sum + f : sum), 0)
})

// Value function chart
const mcW = 560
const mcH = 280
const mcM = { t: 12, r: 20, b: 36, l: 60 }
const mcIW = mcW - mcM.l - mcM.r
const mcIH = mcH - mcM.t - mcM.b

const mcXSc = computed(() => {
  const g = wageGrid.value
  return d3.scaleLinear().domain([g[0], g[g.length - 1]]).range([0, mcIW])
})
const mcYSc = computed(() => {
  const V = mcV.value
  if (V.length === 0) return d3.scaleLinear().domain([0, 10]).range([mcIH, 0])
  const [lo, hi] = d3.extent(V) as [number, number]
  return d3.scaleLinear().domain([lo * 0.98, hi * 1.02]).range([mcIH, 0]).nice()
})
const mcXTicks = computed(() => mcXSc.value.ticks(6))
const mcYTicks = computed(() => mcYSc.value.ticks(5))

const vAcceptPath = computed(() => {
  const g = wageGrid.value
  const b = mc_beta.value
  const line = d3.line<number>()
    .x((_, i) => mcXSc.value(g[i]))
    .y((w) => mcYSc.value(w / (1 - b)))
    .curve(d3.curveLinear)
  return line(g) ?? ''
})

const vFunctionPath = computed(() => {
  const g = wageGrid.value
  const V = mcV.value
  if (V.length === 0) return ''
  const line = d3.line<number>()
    .x((_, i) => mcXSc.value(g[i]))
    .y((v) => mcYSc.value(v))
    .curve(d3.curveBasis)
  return line(V) ?? ''
})

// PDF overlay (scaled to value function range)
const pdfPath = computed(() => {
  const g = wageGrid.value
  const pdf = wagePDF.value
  if (mcV.value.length === 0) return ''
  const maxPdf = Math.max(...pdf)
  const [lo, hi] = d3.extent(mcV.value.filter(isFinite)) as [number, number]
  const pdfScale = (hi - lo) * 0.3 / maxPdf  // scale PDF to 30% of V range
  const line = d3.line<number>()
    .x((_, i) => mcXSc.value(g[i]))
    .y((f) => mcYSc.value(lo + f * pdfScale))
    .curve(d3.curveBasis)
  return line(pdf) ?? ''
})

// ═══════════════════════════════════════════════════════════════
// SECTION 2: w*(β, c) HEATMAP
// ═══════════════════════════════════════════════════════════════

// Precompute heatmap over a grid of (β, c) values
const hmNBeta = 20
const hmNC = 18
const hmBetas = Array.from({ length: hmNBeta }, (_, i) => 0.80 + i * (0.98 - 0.80) / (hmNBeta - 1))
const hmCs    = Array.from({ length: hmNC    }, (_, i) => 0.1  + i * (1.2  - 0.1)  / (hmNC - 1))

function computeReservationWage(beta: number, c: number, muW: number, sigW: number, N: number): number {
  const lo = Math.exp(muW - 2.5 * sigW)
  const hi = Math.exp(muW + 2.5 * sigW)
  const grid = Array.from({ length: N }, (_, i) => lo + (i / (N - 1)) * (hi - lo))
  const dw = (hi - lo) / (N - 1)
  const raw = grid.map((w) => {
    if (w <= 0) return 0
    const lnw = Math.log(w)
    return Math.exp(-0.5 * ((lnw - muW) / sigW) ** 2) / (w * sigW * Math.sqrt(2 * Math.PI)) * dw
  })
  const total = raw.reduce((a, b) => a + b, 0)
  const pdf = total > 0 ? raw.map((v) => v / total) : raw

  let V = grid.map((w) => w / (1 - beta))
  for (let iter = 0; iter < 200; iter++) {
    const ev = c + beta * V.reduce((sum, v, j) => sum + v * pdf[j], 0)
    const newV = grid.map((w) => Math.max(w / (1 - beta), ev))
    let err = 0
    for (let i = 0; i < newV.length; i++) err = Math.max(err, Math.abs(newV[i] - V[i]))
    V = newV
    if (err < 1e-7) break
  }

  const ev = c + beta * V.reduce((sum, v, j) => sum + v * pdf[j], 0)
  for (let i = 0; i < grid.length; i++) {
    if (grid[i] / (1 - beta) >= ev) return grid[i]
  }
  return grid[grid.length - 1]
}

const heatmapData = computed(() => {
  const mu = mc_muW.value
  const sig = mc_sigW.value
  const N = 30  // coarser grid for heatmap speed
  return hmBetas.map((b) =>
    hmCs.map((c) => computeReservationWage(b, c, mu, sig, N))
  )
})

// Heatmap chart
const hmCellW = 24
const hmCellH = 20
const hmMarginL = 48
const hmMarginB = 48
const hmMarginT = 16
const hmMarginR = 48
const hmSvgW = computed(() => hmNBeta * hmCellW + hmMarginL + hmMarginR)
const hmSvgH = computed(() => hmNC    * hmCellH + hmMarginT + hmMarginB)

const hmColorScale = computed(() => {
  const vals = ([] as number[]).concat(...heatmapData.value)
  const [lo, hi] = d3.extent(vals) as [number, number]
  return d3.scaleSequential(d3.interpolateInferno).domain([lo, hi])
})

// Color stops for SVG gradient (extracted from template to avoid TS casts in template)
const hmGradLo = computed(() => {
  const vals = ([] as number[]).concat(...heatmapData.value)
  const lo = d3.min(vals) ?? 0
  return hmColorScale.value(lo)
})
const hmGradHi = computed(() => {
  const vals = ([] as number[]).concat(...heatmapData.value)
  const hi = d3.max(vals) ?? 1
  return hmColorScale.value(hi)
})

function hmCell(bi: number, ci: number) {
  const wStar = heatmapData.value[bi][hmNC - 1 - ci]  // flip ci: high c at top
  return {
    x: hmMarginL + bi * hmCellW,
    y: hmMarginT + ci * hmCellH,
    fill: hmColorScale.value(wStar),
    wStar,
  }
}

// ═══════════════════════════════════════════════════════════════
// SECTION 3: DURATION DISTRIBUTION
// ═══════════════════════════════════════════════════════════════

const dur_seed = ref(42)
const dur_N    = ref(2000)   // simulation draws

const durationSim = computed(() => {
  const p = acceptProb.value
  if (p <= 0 || p > 1) return { durations: [], expectedDur: Infinity }
  const rng = useSeededRNG(dur_seed.value)
  const durations: number[] = []
  for (let i = 0; i < dur_N.value; i++) {
    let t = 1
    while (rng.uniform(1)[0] > p) t++
    durations.push(t)
  }
  return { durations, expectedDur: 1 / p }
})

// Duration histogram
const durHistogram = computed(() => {
  const { durations } = durationSim.value
  if (durations.length === 0) return []
  const maxDur = Math.min(d3.max(durations) ?? 1, 40)
  const counts = new Array(maxDur).fill(0)
  for (const d of durations) if (d <= maxDur) counts[d - 1]++
  const total = durations.length
  return counts.map((c, i) => ({ t: i + 1, freq: c / total }))
})

// Theoretical geometric PMF
const geomPMF = computed(() => {
  const p = acceptProb.value
  if (p <= 0) return []
  return Array.from({ length: 40 }, (_, i) => ({
    t: i + 1,
    pmf: Math.pow(1 - p, i) * p,
  }))
})

// Duration chart
const durW = 480
const durH = 240
const durM = { t: 12, r: 20, b: 36, l: 50 }
const durIW = durW - durM.l - durM.r
const durIH = durH - durM.t - durM.b

const durXSc = computed(() => d3.scaleLinear().domain([0, 40]).range([0, durIW]))
const durYSc = computed(() => {
  const maxFreq = Math.max(d3.max(durHistogram.value.map((d) => d.freq)) ?? 0.1, 0.01)
  const maxPMF  = Math.max(d3.max(geomPMF.value.map((d) => d.pmf)) ?? 0.1, 0.01)
  return d3.scaleLinear().domain([0, Math.max(maxFreq, maxPMF) * 1.1]).range([durIH, 0])
})

const geomCDFPath = computed(() => {
  const line = d3.line<{ t: number; pmf: number }>()
    .x((d) => durXSc.value(d.t))
    .y((d) => durYSc.value(d.pmf))
    .curve(d3.curveStepAfter)
  return line(geomPMF.value) ?? ''
})

// ═══════════════════════════════════════════════════════════════
// SECTION 4: JOVANOVIC BELIEF UPDATING
// ═══════════════════════════════════════════════════════════════

const jov_mu0  = ref(1.0)    // prior mean of match quality
const jov_sig0 = ref(0.8)    // prior std
const jov_sigE = ref(0.5)    // signal noise std
const jov_thr  = ref(0.3)    // quit threshold on posterior mean
const jov_T    = ref(30)     // max periods
const jov_seed = ref(77)

const jovData = computed(() => {
  const rng = useSeededRNG(jov_seed.value)
  const mu0  = jov_mu0.value
  const sig0 = jov_sig0.value
  const sigE = jov_sigE.value
  const thr  = jov_thr.value
  const T    = jov_T.value

  // True match quality (fixed, unknown to worker)
  const trueQuality = rng.normal(1, mu0, sig0)[0]

  // Signals
  const signals = rng.normal(T, trueQuality, sigE)

  // Kalman (Bayesian) update
  let muHat = mu0
  let Sigma  = sig0 * sig0
  const muHats: number[] = [muHat]
  const sigmas: number[] = [Sigma]
  const sigs: number[]   = []
  let quitPeriod: number | null = null

  for (let t = 0; t < T; t++) {
    const y = signals[t]
    sigs.push(y)
    // Bayesian update: posterior mean and variance
    const K       = Sigma / (Sigma + sigE * sigE)   // Kalman gain
    muHat         = muHat + K * (y - muHat)
    Sigma         = (1 - K) * Sigma
    muHats.push(muHat)
    sigmas.push(Sigma)
    // Optimal stopping: quit if posterior mean < threshold
    if (quitPeriod === null && muHat < thr) {
      quitPeriod = t + 1
    }
  }

  return { trueQuality, signals: sigs, muHats, sigmas, quitPeriod }
})

// Jovanovic chart
const jovW = 580
const jovH = 240
const jovM = { t: 12, r: 20, b: 36, l: 50 }
const jovIW = jovW - jovM.l - jovM.r
const jovIH = jovH - jovM.t - jovM.b

const jovXSc = computed(() =>
  d3.scaleLinear().domain([0, jov_T.value]).range([0, jovIW])
)
const jovYSc = computed(() => {
  const allVals = [...jovData.value.muHats, jovData.value.trueQuality, jov_thr.value]
  const [lo, hi] = d3.extent(allVals) as [number, number]
  const pad = Math.max((hi - lo) * 0.15, 0.2)
  return d3.scaleLinear().domain([lo - pad, hi + pad]).range([jovIH, 0])
})
const jovXTicks = computed(() => jovXSc.value.ticks(6))
const jovYTicks = computed(() => jovYSc.value.ticks(5))

const muHatPath = computed(() => {
  const pts = jovData.value.muHats
  const line = d3.line<number>()
    .x((_, i) => jovXSc.value(i))
    .y((v) => jovYSc.value(v))
    .curve(d3.curveStepAfter)
  return line(pts) ?? ''
})

// ±1σ band
const jovBandPath = computed(() => {
  const { muHats, sigmas } = jovData.value
  const upper = muHats.map((m, i) => `${jovXSc.value(i)},${jovYSc.value(m + Math.sqrt(sigmas[i]))}`)
  const lower = muHats.map((m, i) => `${jovXSc.value(i)},${jovYSc.value(m - Math.sqrt(sigmas[i]))}`)
  return `M${upper.join(' L')} L${lower.reverse().join(' L')} Z`
})

// ═══════════════════════════════════════════════════════════════
// SECTION 6: RISK, FIRING AND THE LAKE MODEL (§6.3.1, §6.3.5, §6.4)
// Offers w ~ Uniform[1 − s, 1 + s] (mean 1, so s is a mean-preserving spread).
// With layoff probability α the reservation wage solves
//   w̄ − c = β/(1 − β + βα) · ∫_{w̄}^{B} (w' − w̄) dF(w')   (α = 0 gives 6.3.3)
// ═══════════════════════════════════════════════════════════════

const lk_beta = ref(0.95)
const lk_c = ref(0.5)
const lk_s = ref(0.5)
const lk_alpha = ref(0.05)

/** ∫_w^{hi} (w' − w) dF(w') for F uniform on [lo, hi] */
function lkOption(w: number, lo: number, hi: number): number {
  if (w <= lo) return (lo + hi) / 2 - w
  if (w >= hi) return 0
  return (hi - w) ** 2 / (2 * (hi - lo))
}
/** Reservation wage with layoffs, uniform offers on [1 − s, 1 + s] (bisection; LHS rises, RHS falls in w̄) */
function lkWbar(beta: number, c: number, s: number, alpha: number): number {
  const lo = 1 - s, hi = 1 + s
  const k = beta / (1 - beta + beta * alpha)
  let a = Math.min(c, lo) - 1, b = Math.max(c, hi)
  for (let i = 0; i < 60; i++) {
    const mid = (a + b) / 2
    if (mid - c - k * lkOption(mid, lo, hi) > 0) b = mid
    else a = mid
  }
  return (a + b) / 2
}
const lkCdf = (w: number, s: number) => Math.min(1, Math.max(0, (w - (1 - s)) / (2 * s)))
/** Steady-state unemployment (6.4.1): U = α / (α + 1 − F(w̄)) */
const lkU = (alpha: number, Fw: number) => alpha / (alpha + 1 - Fw)

const lkW = computed(() => lkWbar(lk_beta.value, lk_c.value, lk_s.value, lk_alpha.value))
const lkW0 = computed(() => lkWbar(lk_beta.value, lk_c.value, lk_s.value, 0))
const lkF = computed(() => lkCdf(lkW.value, lk_s.value))
const lkUstar = computed(() => lkU(lk_alpha.value, lkF.value))
const lkDur = computed(() => 1 / (1 - lkF.value))

const lkSpreadSeries = computed((): PlotSeries[] => {
  const withA: [number, number][] = []
  const noA: [number, number][] = []
  for (let i = 0; i <= 80; i++) {
    const s = 0.02 + (0.98 * i) / 80
    withA.push([s, lkWbar(lk_beta.value, lk_c.value, s, lk_alpha.value)])
    noA.push([s, lkWbar(lk_beta.value, lk_c.value, s, 0)])
  }
  return [
    { name: `w̄ with layoffs (α = ${fmt(lk_alpha.value, 3)})`, points: withA, color: colors.accent },
    { name: 'w̄ without layoffs (α = 0)', points: noA, color: colors.cyan, dashed: true },
  ]
})
const lkSpreadMarkers = computed((): PlotMarker[] => [
  { x: lk_s.value, y: lkW.value, label: 'w̄', color: colors.accent, r: 5 },
  { x: lk_s.value, y: lkW0.value, color: colors.cyan, r: 4 },
])

const lkUSeries = computed((): PlotSeries[] => {
  const pts: [number, number][] = []
  const fin: [number, number][] = []
  for (let i = 0; i <= 80; i++) {
    const a = 0.005 + (0.295 * i) / 80
    const w = lkWbar(lk_beta.value, lk_c.value, lk_s.value, a)
    const F = lkCdf(w, lk_s.value)
    pts.push([a, lkU(a, F)])
    fin.push([a, 1 - F])
  }
  return [
    { name: 'steady-state U (6.4.1)', points: pts, color: colors.yellow },
    { name: 'job-finding rate 1 − F(w̄)', points: fin, color: colors.green, dashed: true },
  ]
})

// ── Worked example 1: McCall with uniform offers on [0, B], no layoffs
const ex6_beta = ref(0.9)
const ex6_c = ref(0.2)
const ex6_B = ref(1.0)

const ex6McCallSteps = computed((): ExampleStep[] => {
  const be = ex6_beta.value, B = ex6_B.value, c = Math.min(ex6_c.value, 0.99 * B)
  const k = be / (1 - be)
  const x = (B * (-1 + Math.sqrt(1 + (2 * k * (B - c)) / B))) / k
  const w = B - x
  const p = 1 - w / B
  return [
    { title: 'Reservation-wage equation (6.3.3)', text: 'The worker is indifferent at $\\bar w$ between accepting and searching once more:', latex: `\\bar w - c = \\frac{\\beta}{1-\\beta}\\int_{\\bar w}^{B} (w' - \\bar w)\\, dF(w')` },
    { title: 'Evaluate the integral', text: 'With $F$ uniform on $[0, B]$, $dF(w\') = dw\'/B$, so the expected gain from a better offer is a triangle:', latex: `\\int_{\\bar w}^{B} (w' - \\bar w)\\,\\frac{dw'}{B} = \\frac{(B - \\bar w)^2}{2B}, \\qquad \\frac{\\beta}{1-\\beta} = ${fmt(k, 4)}` },
    { title: 'Solve the quadratic', text: `Let $x = B - \\bar w$. Then $B - x - c = \\frac{\\beta}{1-\\beta}\\frac{x^2}{2B}$, i.e. $${fmt(k / (2 * B), 4)}\\,x^2 + x - ${fmt(B - c, 3)} = 0$. Take the positive root:`, latex: `x = \\frac{-1 + \\sqrt{1 + 2(${fmt(k, 4)})(${fmt(B - c, 3)})/${fmt(B, 2)}}}{${fmt(k / B, 4)}} = ${fmt(x, 4)}`, result: `\\bar w = B - x = ${fmt(w, 4)}` },
    { title: 'Acceptance probability and duration (§6.3.4)', text: 'Each period the offer is accepted with probability $1 - F(\\bar w)$, so the spell length is geometric:', latex: `1 - F(\\bar w) = 1 - \\frac{${fmt(w, 4)}}{${fmt(B, 2)}} = ${fmt(p, 4)}, \\qquad \\bar N = \\frac{1}{1 - F(\\bar w)} = ${fmt(1 / p, 3)}`, result: `\\bar N = ${fmt(1 / p, 3)} \\text{ periods}` },
  ]
})

// ── Worked example 2: lake model with layoffs (uses the section-6 sliders)
const ex6_U0 = ref(0.3)
const ex6LakeSteps = computed((): ExampleStep[] => {
  const be = lk_beta.value, s = lk_s.value, al = lk_alpha.value
  const k = be / (1 - be + be * al)
  const w = lkW.value, F = lkF.value, U = lkUstar.value
  const path = [ex6_U0.value]
  for (let t = 0; t < 3; t++) path.push(al * (1 - path[t]) + F * path[t])
  return [
    { title: 'Reservation wage with layoffs (§6.3.5)', text: 'A job ends each period with probability $\\alpha$. Combining $\\hat v(\\bar w) = c + \\beta E\\hat v$ with (6.3.8) gives the same form as (6.3.3) with a smaller weight on the option value:', latex: `\\bar w - c = \\frac{\\beta}{1-\\beta+\\beta\\alpha}\\int_{\\bar w}^{B}(w'-\\bar w)\\,dF(w'), \\qquad \\frac{\\beta}{1-\\beta+\\beta\\alpha} = ${fmt(k, 4)}` },
    { title: 'Solve for the reservation wage', text: `Offers are uniform on $[${fmt(1 - s, 2)}, ${fmt(1 + s, 2)}]$. Solving numerically:`, latex: `\\bar w = ${fmt(w, 4)} \\quad (\\text{vs. } ${fmt(lkW0.value, 4)} \\text{ with } \\alpha = 0), \\qquad F(\\bar w) = ${fmt(F, 4)}`, result: `\\bar w = ${fmt(w, 4)}` },
    { title: 'Law of motion for unemployment', text: 'Employed workers lose their job with probability $\\alpha$; unemployed workers stay unemployed with probability $F(\\bar w)$:', latex: `U_{t+1} = ${fmt(al, 3)}(1 - U_t) + ${fmt(F, 4)}\\,U_t:\\quad U_0 = ${fmt(path[0], 3)} \\to ${fmt(path[1], 4)} \\to ${fmt(path[2], 4)} \\to ${fmt(path[3], 4)}` },
    { title: 'Steady state (6.4.1)', text: `Set $U_{t+1} = U_t$. The gap to the steady state shrinks by the factor $F(\\bar w) - \\alpha = ${fmt(F - al, 4)}$ each period.`, latex: `U = \\frac{\\alpha}{\\alpha + 1 - F(\\bar w)} = \\frac{${fmt(al, 3)}}{${fmt(al, 3)} + ${fmt(1 - F, 4)}}`, result: `U = ${fmt(U, 4)}` },
  ]
})
</script>

<template>
  <div class="chapter-page">
    <!-- Header -->
    <header class="ch-header">
      <div class="ch-num mono">Chapter 6</div>
      <h1 class="ch-title">Search and Unemployment</h1>
      <p class="ch-subtitle">
        McCall reservation wage, wage offer distributions, Jovanovic belief updating.
        <span class="text-accent">The canonical model of labor market dynamics.</span>
      </p>
    </header>

    <ChapterIntro
      overview="Chapter 6 develops the theory of search and matching in labor markets. Workers and firms are heterogeneous, and meetings are frictionless in neoclassical models but take time in search models. The McCall model derives the optimal reservation wage: accept any job offer above a threshold, reject otherwise. This framework is the foundation for all modern unemployment theory."
      :keyIdeas="[
        'The optimal stopping problem: unemployed workers receive wage offers w drawn from F(w) each period. The value of unemployment satisfies V_u = b + β[∫ max(V(w), V_u) dF(w)], where b is unemployment benefit.',
        'The reservation wage w* satisfies V(w*) = V_u — you are indifferent between accepting and continuing to search. Any wage above w* is accepted; any below is rejected.',
        'Higher unemployment benefits, lower discount rates (more patient workers), or better offer distributions all raise w* — workers become more selective. This illustrates the trade-off between insurance and incentives.',
        'The Bellman equation for a matched worker: V(w) = w/(1-β) (permanent employment) or more generally includes separation risk and on-the-job search.'
      ]"
    />

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 1: McCALL RESERVATION WAGE                       -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">McCall Reservation Wage
        <span class="section-badge">FLAGSHIP VISUALIZATION</span>
      </h2>
      <p class="section-desc">
        Each period an unemployed worker draws wage w ~ F(w). Accept (get w forever) or
        reject (get benefit c, draw again next period). VFI solves the value function;
        the reservation wage w* is the kink where accepting beats waiting.
      </p>

      <div class="eq-grid">
        <EquationCard
          latex="V(w) = \max\!\left\{\frac{w}{1-\beta},\; c + \beta \sum_j V(w_j)\,f(w_j)\right\}"
          label="McCall Bellman Equation"
          tag="6.3.1"
          description="Two options: accept (get w/(1-β) forever) or reject (get c + discounted expected value)."
          :highlight="true"
          purpose="Defines the reservation value of unemployment as the fixed point between accepting the best available wage and continuing to search."
          intuition="The unemployed worker faces a stopping problem: accept wage w (and receive w/(1-β) forever) or search again. The reservation wage w* equates these two options — accept anything above w*, reject anything below."
          notation="V_u — value of unemployment; b — unemployment benefit; β — discount factor; w — wage offer; F(w) — wage offer distribution; w* — reservation wage"
        />
        <EquationCard
          latex="w^* : \;\frac{w^*}{1-\beta} = c + \beta \sum_j V(w_j)\, f(w_j)"
          label="Reservation Wage"
          tag="6.3.2"
          description="Accept iff w ≥ w*. Increasing in β (patient workers wait longer) and c (higher benefits raise option value)."
          color="var(--cyan)"
          purpose="Pins down w* as the wage that makes you indifferent between accepting and continuing to search."
          intuition="Raising b, increasing patience (β↑), or shifting F rightward all raise w*. Workers become pickier when search is less costly. The reservation wage also rises with the variance of the offer distribution (option value of search)."
          notation="w* — reservation wage; b — unemployment benefit; β — discount factor; F(w) — CDF of wage offers; V(w) = w/(1-β) — value of employment at wage w"
        />
      </div>

      <!-- Parameters -->
      <div class="params-grid">
        <SliderControl v-model="mc_beta" :min="0.80" :max="0.99" :step="0.005" label="\beta \text{ (discount)}" />
        <SliderControl v-model="mc_c"    :min="0.0"  :max="1.5"  :step="0.05"  label="c \text{ (benefit)}" />
        <SliderControl v-model="mc_muW"  :min="0.0"  :max="2.0"  :step="0.05"  label="\mu_w \text{ (log-wage mean)}" />
        <SliderControl v-model="mc_sigW" :min="0.1"  :max="1.0"  :step="0.05"  label="\sigma_w \text{ (log-wage std)}" />
        <SliderControl v-model="mc_N"    :min="30"   :max="150"  :step="5"     label="N \text{ (wage grid)}" :decimals="0" />
      </div>

      <!-- Animation controls -->
      <StepAnimator
        :state="mcAnim.state.value"
        :iter="mcAnim.iter.value"
        :convergence="mcErrors.at(-1) ?? null"
        convergenceLabel="|ΔV|"
        :maxIter="300"
        @play="mcAnim.play()"
        @pause="mcAnim.pause()"
        @step="mcAnim.step()"
        @reset="() => { mcAnim.reset(); resetMcCall() }"
      />

      <!-- Value function chart + insight -->
      <div class="charts-row">
        <div class="chart-panel">
          <div class="chart-label">Value Function V(w) and Wage Distribution f(w)</div>
          <svg viewBox="0 0 560 280" style="width:100%; height:auto">
            <g :transform="`translate(${mcM.l},${mcM.t})`">
              <line v-for="t in mcXTicks" :key="'mxg-'+t"
                :x1="mcXSc(t)" :x2="mcXSc(t)" :y1="0" :y2="mcIH"
                stroke="var(--border)" />
              <line v-for="y in mcYTicks" :key="'myg-'+y"
                :x1="0" :x2="mcIW" :y1="mcYSc(y)" :y2="mcYSc(y)"
                stroke="var(--border)" />

              <!-- Accept value line w/(1-β) -->
              <path :d="vAcceptPath" fill="none"
                stroke="var(--green)" stroke-width="1.5" stroke-dasharray="5 3" opacity="0.6" />

              <!-- PDF overlay -->
              <path :d="pdfPath" fill="none"
                stroke="var(--dim)" stroke-width="1" opacity="0.5" />

              <!-- Value function -->
              <path :d="vFunctionPath" fill="none"
                stroke="var(--accent)" stroke-width="2.5" />

              <!-- Reservation wage vertical line -->
              <line v-if="mcV.length > 0"
                :x1="mcXSc(reservationWage)" :x2="mcXSc(reservationWage)"
                :y1="0" :y2="mcIH"
                stroke="var(--cyan)" stroke-width="2" stroke-dasharray="6 3" />
              <text v-if="mcV.length > 0"
                :x="mcXSc(reservationWage) + 4" y="14"
                font-size="10" fill="var(--cyan)" font-weight="600">w* = {{ reservationWage.toFixed(3) }}</text>

              <!-- Legend -->
              <g transform="translate(4,28)">
                <rect x="0" y="0" width="120" height="52" rx="3" fill="var(--panel)" opacity="0.92" />
                <line x1="5" x2="20" y1="12" y2="12" stroke="var(--accent)" stroke-width="2.5" />
                <text x="24" y="15" font-size="9" fill="var(--muted)">V(w)</text>
                <line x1="5" x2="20" y1="26" y2="26" stroke="var(--green)" stroke-width="1.5" stroke-dasharray="5 3" />
                <text x="24" y="29" font-size="9" fill="var(--muted)">w/(1-β) (accept)</text>
                <line x1="5" x2="20" y1="40" y2="40" stroke="var(--dim)" stroke-width="1" />
                <text x="24" y="43" font-size="9" fill="var(--muted)">f(w) (PDF)</text>
              </g>

              <g :transform="`translate(0,${mcIH})`">
                <line :x2="mcIW" stroke="var(--border)" />
                <text v-for="t in mcXTicks" :key="'mxt-'+t"
                  :x="mcXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
                <text :x="mcIW/2" y="30" text-anchor="middle" font-size="9" fill="var(--muted)">wage w</text>
              </g>
              <g>
                <line :y2="mcIH" stroke="var(--border)" />
                <text v-for="y in mcYTicks" :key="'myt-'+y"
                  x="-5" :y="mcYSc(y)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ y.toFixed(1) }}</text>
              </g>
            </g>
          </svg>
        </div>

        <div class="mc-insight">
          <div class="insight-label">McCall Insights</div>
          <p>
            Reservation wage
            <span v-html="renderMath(`w^* = ${reservationWage.toFixed(3)}`, false)" />.
            Acceptance probability
            <span v-html="renderMath(`p = ${acceptProb.toFixed(3)}`, false)" />.
            Expected unemployment duration:
            <strong>{{ (1 / Math.max(acceptProb, 0.001)).toFixed(1) }} periods</strong>.
          </p>
          <p class="mt-8">
            <strong>Higher β</strong> → more patient → higher w* → longer unemployment.<br/>
            <strong>Higher c</strong> → stronger outside option → higher w* → longer unemployment.<br/>
            <strong>Higher σ<sub>w</sub></strong> → more dispersion → higher w* (option value of waiting rises).
          </p>
          <p class="mt-8">
            The kink in V(w) at w* is where the two lines cross:
            <span v-html="renderMath(`w/(1-\\beta)`, false)" /> intersects the horizontal
            continuation value. Below w*: reject. Above: accept.
          </p>
        </div>
      </div>

      <!-- Convergence -->
      <ConvergenceMonitor :errors="mcErrors" :width="500" :height="130" label="|ΔV| (McCall VFI)" />
    </section>

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 2: w*(β, c) HEATMAP                             -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Reservation Wage Heatmap w*(β, c)</h2>
      <p class="section-desc">
        Each cell shows w* for a given (β, c) pair, holding the wage distribution fixed.
        Warmer = higher reservation wage. w* is strictly increasing in both β and c.
      </p>

      <div class="heatmap-wrap">
        <svg viewBox="0 0 576 424" style="width:100%; height:auto">
          <!-- Cells -->
          <g v-for="bi in hmNBeta" :key="'hrow-'+bi">
            <g v-for="ci in hmNC" :key="'hcell-'+bi+'-'+ci">
              <rect
                :x="hmCell(bi-1, ci-1).x"
                :y="hmCell(bi-1, ci-1).y"
                :width="hmCellW - 1"
                :height="hmCellH - 1"
                :fill="hmCell(bi-1, ci-1).fill"
                rx="1"
              />
            </g>
          </g>

          <!-- X axis: β -->
          <g v-for="(b, bi) in hmBetas" :key="'hxl-'+bi">
            <text v-if="bi % 4 === 0"
              :x="hmMarginL + bi * hmCellW + hmCellW/2"
              :y="hmMarginT + hmNC * hmCellH + 16"
              text-anchor="middle" font-size="9" fill="var(--dim)">{{ b.toFixed(2) }}</text>
          </g>
          <text
            :x="hmMarginL + hmNBeta * hmCellW / 2"
            :y="hmMarginT + hmNC * hmCellH + 32"
            text-anchor="middle" font-size="10" fill="var(--muted)">β (discount)</text>

          <!-- Y axis: c (flipped — high c at top) -->
          <g v-for="(c, ci) in hmCs" :key="'hyl-'+ci">
            <text v-if="ci % 3 === 0"
              :x="hmMarginL - 4"
              :y="hmMarginT + (hmNC - 1 - ci) * hmCellH + hmCellH/2 + 4"
              text-anchor="end" font-size="9" fill="var(--dim)">{{ c.toFixed(1) }}</text>
          </g>
          <text
            :x="12"
            :y="hmMarginT + hmNC * hmCellH / 2"
            text-anchor="middle" font-size="10" fill="var(--muted)"
            transform="rotate(-90, 12, 180)">c (benefit)</text>

          <!-- Color legend bar -->
          <defs>
            <linearGradient id="hmGrad" x1="0" x2="1" y1="0" y2="0">
              <stop offset="0%"   :stop-color="hmGradLo" />
              <stop offset="100%" :stop-color="hmGradHi" />
            </linearGradient>
          </defs>
          <rect
            :x="hmMarginL" :y="hmMarginT + hmNC * hmCellH + 42"
            :width="hmNBeta * hmCellW" height="10"
            fill="url(#hmGrad)" rx="2"
          />
          <text :x="hmMarginL" :y="hmMarginT + hmNC * hmCellH + 64"
            font-size="8" fill="var(--dim)" text-anchor="start">Low w*</text>
          <text :x="hmMarginL + hmNBeta * hmCellW" :y="hmMarginT + hmNC * hmCellH + 64"
            font-size="8" fill="var(--dim)" text-anchor="end">High w*</text>
        </svg>
      </div>
    </section>

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 3: DURATION DISTRIBUTION                         -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Duration Distribution</h2>
      <p class="section-desc">
        Given w*, wages are drawn i.i.d. so acceptance is memoryless: unemployment duration
        T ~ Geometric(p) where p = P(w ≥ w*) = {{ acceptProb.toFixed(3) }}.
        Expected duration = 1/p = {{ (1 / Math.max(acceptProb, 0.001)).toFixed(1) }} periods.
      </p>

      <EquationCard
        latex="\Pr(T = t) = (1-p)^{t-1} p, \quad p = \Pr(w \geq w^*), \quad \mathbb{E}[T] = 1/p"
        label="Geometric Search Duration"
        description="With i.i.d. offers, no duration dependence — the hazard rate p is constant. Duration dependence requires non-stationary search or declining reservation wages."
        :highlight="true"
        purpose="Gives the distribution of the length of an unemployment spell when each period's offer is accepted with the same probability p (§6.3.4)."
        intuition="The spell ends in period t only if the first t − 1 offers were rejected and the t-th accepted. Because offers are i.i.d. and w* does not change, the exit hazard is the constant p and the mean spell is 1/p."
        notation="T — unemployment duration; p — acceptance probability P(w ≥ w*); w* — reservation wage; 𝔼[T] = 1/p — expected duration"
      />

      <div class="charts-row">
        <div class="chart-panel">
          <div class="chart-label">Search Duration: Simulated vs Geometric(p={{ acceptProb.toFixed(3) }})</div>
          <svg viewBox="0 0 480 240" style="width:100%; height:auto">
            <g :transform="`translate(${durM.l},${durM.t})`">
              <line v-for="t in durXSc.ticks(6)" :key="'dxg-'+t"
                :x1="durXSc(t)" :x2="durXSc(t)" :y1="0" :y2="durIH"
                stroke="var(--border)" />

              <!-- Histogram bars -->
              <rect
                v-for="d in durHistogram" :key="'db-'+d.t"
                :x="durXSc(d.t - 0.5)"
                :y="durYSc(d.freq)"
                :width="Math.max(durXSc(d.t + 0.5) - durXSc(d.t - 0.5) - 1, 1)"
                :height="durIH - durYSc(d.freq)"
                fill="var(--accent)" opacity="0.5" rx="1"
              />

              <!-- Geometric PMF -->
              <path :d="geomCDFPath" fill="none"
                stroke="var(--cyan)" stroke-width="2" />

              <g transform="translate(4,4)">
                <rect x="0" y="0" width="116" height="38" rx="3" fill="var(--panel)" opacity="0.92" />
                <rect x="5" y="5" width="12" height="10" fill="var(--accent)" opacity="0.5" rx="1" />
                <text x="22" y="14" font-size="9" fill="var(--muted)">Simulated (N={{ dur_N }})</text>
                <line x1="5" x2="17" y1="27" y2="27" stroke="var(--cyan)" stroke-width="2" />
                <text x="22" y="30" font-size="9" fill="var(--muted)">Geometric(p)</text>
              </g>

              <g :transform="`translate(0,${durIH})`">
                <line :x2="durIW" stroke="var(--border)" />
                <text v-for="t in durXSc.ticks(6)" :key="'dxt-'+t"
                  :x="durXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t }}</text>
                <text :x="durIW/2" y="30" text-anchor="middle" font-size="9" fill="var(--muted)">duration T (periods)</text>
              </g>
              <g>
                <line :y2="durIH" stroke="var(--border)" />
              </g>
            </g>
          </svg>
        </div>

        <!-- Cross-link card to Ch29 -->
        <div class="crosslink-card" @click="router.push('/ch29')">
          <div class="cl-badge">SEE ALSO</div>
          <div class="cl-title">Chapter 29</div>
          <div class="cl-subtitle">Search, Matching &amp; Lotteries</div>
          <p class="cl-body">
            Duration <em>dependence</em> — where the hazard rate changes with unemployment
            duration — requires non-stationary search, declining reservation wages, or
            employer screening. Ch. 29 develops the full Mortensen-Pissarides framework.
          </p>
          <div class="cl-arrow">→ Ch. 29</div>
        </div>
      </div>
    </section>

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 4: JOVANOVIC BELIEF UPDATING                     -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Jovanovic: Learning About Match Quality</h2>
      <p class="section-desc">
        A worker doesn't know the true quality μ of a new job. Each period they observe
        a noisy signal y_t = μ + ε_t and update their beliefs via Bayes/Kalman.
        Quit if the posterior mean falls below a threshold.
        This directly applies Ch. 2's Kalman filter.
      </p>

      <EquationCard
        latex="\hat\mu_{t+1} = \hat\mu_t + K_t(y_t - \hat\mu_t), \quad K_t = \frac{\Sigma_t}{\Sigma_t + \sigma_\varepsilon^2}"
        label="Bayesian Belief Update (Jovanovic)"
        tag="6.9.1a"
        description="The posterior mean follows the Kalman filter update. Variance Σ_t shrinks monotonically — workers become increasingly certain about match quality over time."
        color="var(--yellow)"
        :highlight="true"
        purpose="Updates the worker's estimate of match quality after observing a noisy output signal (the Kalman filter of §6.9, eq. 6.9.1a–c)."
        intuition="The new estimate moves toward the signal by the gain K_t. The gain is large when the prior is uncertain relative to the signal noise and shrinks as Σ_t falls, so early observations matter most."
        notation="μ̂_t — posterior mean of match quality; K_t — Kalman gain; y_t — noisy output signal; Σ_t — posterior variance; σ_ε — signal noise standard deviation"
      />

      <div class="params-grid">
        <SliderControl v-model="jov_mu0"  :min="-1" :max="2" :step="0.1"  label="\mu_0 \text{ (prior mean)}" />
        <SliderControl v-model="jov_sig0" :min="0.1" :max="1.5" :step="0.1" label="\sigma_0 \text{ (prior std)}" />
        <SliderControl v-model="jov_sigE" :min="0.1" :max="1.5" :step="0.05" label="\sigma_\varepsilon \text{ (signal noise)}" />
        <SliderControl v-model="jov_thr"  :min="-0.5" :max="1.5" :step="0.05" label="\underline{w} \text{ (quit threshold)}" />
        <SliderControl v-model="jov_seed" :min="1" :max="999" :step="1" label="\text{seed}" :decimals="0" />
      </div>

      <div class="charts-row">
        <div class="chart-panel">
          <div class="chart-label">Posterior Mean μ̂_t and Quit Decision</div>
          <svg viewBox="0 0 580 240" style="width:100%; height:auto">
            <g :transform="`translate(${jovM.l},${jovM.t})`">
              <line v-for="t in jovXTicks" :key="'jxg-'+t"
                :x1="jovXSc(t)" :x2="jovXSc(t)" :y1="0" :y2="jovIH"
                stroke="var(--border)" />
              <line v-for="y in jovYTicks" :key="'jyg-'+y"
                :x1="0" :x2="jovIW" :y1="jovYSc(y)" :y2="jovYSc(y)"
                stroke="var(--border)" />

              <!-- ±1σ band -->
              <path :d="jovBandPath" fill="var(--yellow)" opacity="0.08" />

              <!-- True quality (dim horizontal line) -->
              <line :x1="0" :x2="jovIW"
                :y1="jovYSc(jovData.trueQuality)" :y2="jovYSc(jovData.trueQuality)"
                stroke="var(--green)" stroke-width="1.5" stroke-dasharray="5 3" opacity="0.5" />
              <text :x="jovIW + 2" :y="jovYSc(jovData.trueQuality) + 4"
                font-size="9" fill="var(--green)">μ</text>

              <!-- Quit threshold -->
              <line :x1="0" :x2="jovIW"
                :y1="jovYSc(jov_thr)" :y2="jovYSc(jov_thr)"
                stroke="var(--red)" stroke-width="1.5" stroke-dasharray="4 3" opacity="0.7" />
              <text :x="4" :y="jovYSc(jov_thr) - 4"
                font-size="9" fill="var(--red)">threshold</text>

              <!-- Posterior mean path -->
              <path :d="muHatPath" fill="none" stroke="var(--yellow)" stroke-width="2.5" />

              <!-- Quit period marker -->
              <g v-if="jovData.quitPeriod !== null">
                <line
                  :x1="jovXSc(jovData.quitPeriod)" :x2="jovXSc(jovData.quitPeriod)"
                  :y1="0" :y2="jovIH"
                  stroke="var(--red)" stroke-width="2" opacity="0.6" />
                <text
                  :x="jovXSc(jovData.quitPeriod) + 4" :y="20"
                  font-size="9" fill="var(--red)">quit t={{ jovData.quitPeriod }}</text>
              </g>
              <text v-else x="4" y="16" font-size="9" fill="var(--green)">no quit</text>

              <!-- Legend -->
              <g transform="translate(4,28)">
                <rect x="0" y="0" width="110" height="52" rx="3" fill="var(--panel)" opacity="0.92" />
                <line x1="5" x2="20" y1="12" y2="12" stroke="var(--yellow)" stroke-width="2.5" />
                <text x="24" y="15" font-size="9" fill="var(--muted)">μ̂_t ±1σ</text>
                <line x1="5" x2="20" y1="26" y2="26" stroke="var(--green)" stroke-width="1.5" stroke-dasharray="5 3" />
                <text x="24" y="29" font-size="9" fill="var(--muted)">True μ</text>
                <line x1="5" x2="20" y1="40" y2="40" stroke="var(--red)" stroke-width="1.5" stroke-dasharray="4 3" />
                <text x="24" y="43" font-size="9" fill="var(--muted)">Quit threshold</text>
              </g>

              <g :transform="`translate(0,${jovIH})`">
                <line :x2="jovIW" stroke="var(--border)" />
                <text v-for="t in jovXTicks" :key="'jxt-'+t"
                  :x="jovXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t }}</text>
                <text :x="jovIW/2" y="30" text-anchor="middle" font-size="9" fill="var(--muted)">t</text>
              </g>
              <g>
                <line :y2="jovIH" stroke="var(--border)" />
                <text v-for="y in jovYTicks" :key="'jyt-'+y"
                  x="-5" :y="jovYSc(y)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ y.toFixed(1) }}</text>
              </g>
            </g>
          </svg>
        </div>

        <div class="jov-insight">
          <div class="insight-label">Jovanovic Insight</div>
          <p>
            True quality: <span v-html="renderMath(`\\mu = ${jovData.trueQuality.toFixed(3)}`, false)" />.
            Prior: <span v-html="renderMath(`\\mathcal{N}(${jov_mu0.toFixed(1)}, ${jov_sig0.toFixed(1)}^2)`, false)" />.
            <span v-if="jovData.quitPeriod !== null">
              Worker quits at period {{ jovData.quitPeriod }} — posterior mean fell below the threshold.
            </span>
            <span v-else>Worker stays — posterior mean remains above threshold.</span>
          </p>
          <p class="mt-8">
            <strong>High σ<sub>ε</sub></strong>: signals are noisy → beliefs update slowly → takes longer to learn.<br/>
            <strong>High σ<sub>0</sub></strong>: wide prior → early signals are highly informative → fast learning.<br/>
            This creates <em>tenure effects</em>: quit rates are highest early in a job.
          </p>
          <p class="mt-8">
            This is exactly the Ch. 2 Kalman filter with a = 1, c = 0 (static state). The connection
            between search theory and signal extraction is central to Ch. 6's contribution.
          </p>
          <div class="jov-crosslink" @click="router.push('/ch02')">
            ↗ See Kalman Filter in Ch. 2
          </div>
        </div>
      </div>
    </section>

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 5: CORE SEARCH THEORY EQUATIONS                  -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Core Search Theory — Equation Reference</h2>
      <p class="section-desc">
        The key analytical results from Ch. 6's search and unemployment framework.
        These equations underpin the reservation-wage property, the distribution of wages,
        and the welfare cost of unemployment.
      </p>
      <div class="eq-grid">
        <EquationCard
          latex="\bar{w} - c = \frac{\beta}{1-\beta} \int_{\bar{w}}^{B} (w' - \bar{w})\, dF(w')"
          label="Reservation Wage Equation"
          tag="6.3.3"
          description="The reservation wage is set where the gain from waiting (option value) exactly equals the cost of foregone income. Closed form for uniform F."
          :highlight="true"
          purpose="Pins down w* as the wage that makes you indifferent between accepting and continuing to search."
          intuition="Raising b, increasing patience (β↑), or shifting F rightward all raise w*. Workers become pickier when search is less costly. The reservation wage also rises with the variance of the offer distribution (option value of search)."
          notation="w* — reservation wage; b — unemployment benefit; β — discount factor; F(w) — CDF of wage offers; V(w) = w/(1-β) — value of employment at wage w"
        />
        <EquationCard
          latex="h(w) = \frac{\beta}{1-\beta} \int_w^B (w' - w)\, dF(w'), \quad h'(w) < 0"
          label="Option Value Function"
          tag="6.3.4"
          description="h(w) is strictly decreasing: higher current wage → lower value of waiting for a better offer. Reservation wage w* satisfies w* - c = h(w*)."
          color="var(--cyan)"
          purpose="Defines the reservation value of unemployment as the fixed point between accepting the best available wage and continuing to search."
          intuition="The unemployed worker faces a stopping problem: accept wage w (and receive w/(1-β) forever) or search again. The reservation wage w* equates these two options — accept anything above w*, reject anything below."
          notation="h(w) — option value of continued search at current wage w; B — upper bound of wage distribution; F(w) — CDF of wage offers; β — discount factor"
        />
        <EquationCard
          latex="Ep = \int_0^B [1 - F(p)]\, dp"
          label="Mean of a Non-Negative Variable"
          tag="6.2.2"
          description="Integration-by-parts formula for the mean. Used throughout Ch. 6 to compute expected wages and option values analytically."
          color="var(--yellow)"
          purpose="Defines the reservation value of unemployment as the fixed point between accepting the best available wage and continuing to search."
          intuition="The unemployed worker faces a stopping problem: accept wage w (and receive w/(1-β) forever) or search again. The reservation wage w* equates these two options — accept anything above w*, reject anything below."
          notation="p — wage or offer value; F(p) — CDF of the distribution; B — upper bound; E[p] — expected value"
        />
        <EquationCard
          latex="E\max(p_1,\ldots,p_n) = B - \int_0^B F(p)^n\, dp"
          label="Expected Maximum (n Draws)"
          tag="6.2.4"
          description="The gain from drawing n offers rather than one. As n→∞ this → B, the upper bound. Underlies the optimal sequential search problem."
          color="var(--green)"
          purpose="Defines the reservation value of unemployment as the fixed point between accepting the best available wage and continuing to search."
          intuition="The unemployed worker faces a stopping problem: accept wage w (and receive w/(1-β) forever) or search again. The reservation wage w* equates these two options — accept anything above w*, reject anything below."
          notation="p_1,...,p_n — i.i.d. wage draws; F(p) — CDF; B — upper bound; n — number of draws"
        />
      </div>
    </section>

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 6: RISK, FIRING AND THE LAKE MODEL                 -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Risk, Layoffs and the Lake Model
        <span class="section-badge">NEW</span>
      </h2>
      <p class="section-desc">
        Wage offers here are uniform on [1 − s, 1 + s], so the mean offer is always 1 and a larger s is a mean-preserving spread.
        Because the worker can turn down bad offers, only the upper tail matters to her, and a riskier offer distribution raises
        the reservation wage (§6.3.1). If a job ends each period with probability α (§6.3.5), a good offer is worth less and the
        worker becomes less choosy. The lake model (§6.4) turns the reservation wage into an unemployment rate.
      </p>

      <div class="eq-grid">
        <EquationCard
          :latex="'\\bar w - c = \\beta(Ew - c) + \\beta \\int_0^{\\bar w} F(w\')\\, dw\''"
          label="Reservation wage and risk"
          tag="6.3.5"
          color="var(--cyan)"
          purpose="Rewrites the reservation-wage equation (6.3.3) so that the offer distribution enters only through its mean Ew and the integral of its CDF below the reservation wage."
          intuition="A mean-preserving spread leaves Ew unchanged and raises ∫₀^y F(w′)dw′ for every y. The right side goes up, so w̄ goes up: more dispersion means a fatter upper tail, and the worker can always reject the lower tail."
          notation="w̄ — reservation wage; c — unemployment compensation; β — discount factor; Ew — mean offer; F — CDF of wage offers"
        />
        <EquationCard
          :latex="'\\frac{\\bar w}{1-\\beta} = c + \\beta \\int \\hat v(w\')\\, dF(w\') \\;\\Rightarrow\\; \\bar w - c = \\frac{\\beta}{1-\\beta+\\beta\\alpha}\\int_{\\bar w}^{B}(w\'-\\bar w)\\, dF(w\')'"
          label="Reservation wage with layoffs"
          tag="6.3.8"
          color="var(--accent)"
          purpose="Characterises the reservation wage when an employed worker is fired with probability α each period."
          intuition="The value of unemployment still equals w̄/(1−β). Substituting the value of a job, v̂(w) = (w + βα[c + βEv̂])/(1 − β(1−α)), shows that the gain from waiting for a better offer is discounted at the effective rate β/(1 − β + βα). That weight falls as α rises, so w̄ falls. With α = 0 it is (6.3.3)."
          notation="v̂ — value of a worker with wage offer w when jobs end with probability α; α — layoff probability; B — top of the offer support"
        />
        <EquationCard
          :latex="'U_{t+1} = \\alpha(1 - U_t) + F(\\bar w)\\,U_t, \\qquad U = \\frac{\\alpha}{\\alpha + 1 - F(\\bar w)}'"
          label="Lake model"
          tag="6.4.1"
          color="var(--yellow)"
          purpose="Tracks the unemployment rate when employed workers are laid off at rate α and unemployed workers find jobs at rate 1 − F(w̄)."
          intuition="Inflows into unemployment are α(1 − U), outflows are (1 − F(w̄))U. The steady state balances them. Dividing numerator and denominator by α(1 − F) shows U is mean unemployment duration divided by the sum of mean unemployment and mean employment durations."
          notation="U_t — unemployment rate; α — job-separation probability; F(w̄) — probability an offer is rejected; 1 − F(w̄) — job-finding probability"
        />
      </div>

      <div class="params-grid">
        <SliderControl v-model="lk_beta" :min="0.8" :max="0.99" :step="0.01" label="\beta" />
        <SliderControl v-model="lk_c" :min="0" :max="0.9" :step="0.05" label="c \text{ (benefit)}" />
        <SliderControl v-model="lk_s" :min="0.05" :max="1" :step="0.05" label="s \text{ (offer spread)}" />
        <SliderControl v-model="lk_alpha" :min="0.005" :max="0.3" :step="0.005" label="\alpha \text{ (layoff prob.)}" />
      </div>

      <div class="stats-row">
        <div class="stat-card"><div class="stat-label">w̄ with layoffs</div><div class="stat-val" :style="{ color: colors.accent }">{{ fmt(lkW, 4) }}</div></div>
        <div class="stat-card"><div class="stat-label">w̄ if α = 0</div><div class="stat-val" :style="{ color: colors.cyan }">{{ fmt(lkW0, 4) }}</div></div>
        <div class="stat-card"><div class="stat-label">job-finding prob. 1 − F(w̄)</div><div class="stat-val" :style="{ color: colors.green }">{{ fmt(1 - lkF, 4) }}</div></div>
        <div class="stat-card"><div class="stat-label">mean spell 1/(1 − F)</div><div class="stat-val" :style="{ color: colors.muted }">{{ fmt(lkDur, 2) }}</div></div>
        <div class="stat-card"><div class="stat-label">steady-state U</div><div class="stat-val" :style="{ color: colors.yellow }">{{ fmt(lkUstar * 100, 2) }}%</div></div>
      </div>

      <div class="two-charts">
        <PlotXY :series="lkSpreadSeries" :markers="lkSpreadMarkers"
          :vlines="[{ value: lk_s, color: colors.dim, dashed: true }]"
          :hlines="[{ value: 1, label: 'Ew = 1', color: colors.muted, dashed: true }]"
          x-label="offer spread s (mean held at 1)" y-label="reservation wage w̄"
          title="Mean-preserving spreads raise w̄" legend="top-left" />
        <PlotXY :series="lkUSeries" :markers="[{ x: lk_alpha, y: lkUstar, label: 'U', color: colors.yellow, r: 5 }]"
          :x-domain="[0, 0.3]"
          x-label="layoff probability α" y-label="rate"
          title="Steady-state unemployment (6.4.1)" legend="top-left" />
      </div>
      <p class="section-desc">
        In the right chart a higher α raises unemployment directly, through more separations, while the lower reservation wage
        raises the job-finding rate and works in the other direction. Over the slider ranges here the first effect always dominates.
      </p>
    </section>

    <!-- WORKED EXAMPLES -->
    <section class="section">
      <h2 class="section-title">Worked Examples</h2>
      <WorkedExample title="McCall reservation wage with uniform offers" reference="§6.3"
        problem="Offers are drawn each period from a uniform distribution on $[0, B]$, unemployment compensation is $c$, and accepted jobs last forever. Find the reservation wage $\bar w$ and the mean duration of unemployment."
        :steps="ex6McCallSteps"
        conclusion="Raising $c$ or $\beta$ raises $\bar w$ and lengthens unemployment spells. With a uniform distribution the option value is a quadratic in $\bar w$, so the reservation wage has a closed form.">
        <SliderControl v-model="ex6_beta" :min="0.5" :max="0.99" :step="0.01" label="\beta" />
        <SliderControl v-model="ex6_c" :min="0" :max="0.9" :step="0.05" label="c" />
        <SliderControl v-model="ex6_B" :min="0.5" :max="3" :step="0.1" label="B" />
      </WorkedExample>
      <WorkedExample title="Unemployment rate in the lake model" reference="§6.3.5, §6.4"
        problem="Using $\beta$, $c$, the offer spread $s$ and the layoff probability $\alpha$ set by the sliders in the section above, find the reservation wage, iterate the law of motion for unemployment from $U_0$, and compute the steady state."
        :steps="ex6LakeSteps"
        conclusion="The steady-state unemployment rate depends on the worker's choice through $F(\bar w)$. Policies that raise $\bar w$, such as more generous compensation $c$, lower the job-finding rate and raise $U$.">
        <SliderControl v-model="ex6_U0" :min="0" :max="0.6" :step="0.01" label="U_0" />
      </WorkedExample>
    </section>

    <!-- EXERCISES -->
    <section class="section">
      <h2 class="section-title">Exercises</h2>
      <ExerciseCard number="6.A" title="Expected best of three offers" difficulty="easy" reference="eq. 6.2.4"
        prompt="Prices $p_1, p_2, p_3$ are drawn independently from a uniform distribution on $[0, 1]$. Use $M_n = B - \int_0^B F(p)^n\, dp$ to compute $E\max(p_1, p_2, p_3)$."
        :answer="0.75" answer-label="$M_3 =$"
        :hints="['For the uniform distribution on $[0,1]$, $F(p) = p$.', '$\\int_0^1 p^3\\, dp = 1/4$.']"
        :solution="['$M_3 = 1 - \\int_0^1 p^3\\, dp = 1 - 1/4 = 0.75$.', 'In general $M_n = n/(n+1)$ for this distribution, so each extra draw adds less: $0.5, 0.667, 0.75, 0.8, \\ldots$']" />
      <ExerciseCard number="6.B" title="Reservation wage with uniform offers" difficulty="medium" reference="eq. 6.3.3"
        prompt="Offers are uniform on $[0, 1]$, $\beta = 0.9$ and $c = 0.2$. Jobs last forever. Compute the reservation wage $\bar w$."
        :answer="1 - (-1 + Math.sqrt(1 + 2 * 9 * 0.8)) / 9" answer-label="$\bar w =$"
        :hints="['The integral in (6.3.3) is $(1 - \\bar w)^2/2$, and $\\beta/(1-\\beta) = 9$.', 'With $x = 1 - \\bar w$: $4.5x^2 + x - 0.8 = 0$.']"
        :solution="['Equation (6.3.3) becomes $\\bar w - 0.2 = 9 \\cdot (1 - \\bar w)^2/2$.', 'With $x = 1 - \\bar w$: $4.5x^2 + x - 0.8 = 0$, so $x = (-1 + \\sqrt{1 + 14.4})/9 = (-1 + 3.9243)/9 = 0.3249$.', '$\\bar w = 1 - 0.3249 \\approx 0.6751$. Check with (6.3.5): $\\beta(Ew - c) + \\beta\\int_0^{\\bar w} F = 0.9(0.3) + 0.9(0.6751^2/2) = 0.4751 = \\bar w - c$.']" />
      <ExerciseCard number="6.C" title="Steady-state unemployment" difficulty="easy" reference="eq. 6.4.1"
        prompt="Workers are laid off with probability $\alpha = 0.02$ per period and an unemployed worker rejects an offer with probability $F(\bar w) = 0.7$. What is the steady-state unemployment rate $U$?"
        :answer="0.02 / (0.02 + 0.3)" answer-label="$U =$"
        :hints="['Set inflows $\\alpha(1-U)$ equal to outflows $(1 - F(\\bar w))U$.']"
        :solution="['$\\alpha(1 - U) = (1 - F)U$ gives $U = \\alpha/(\\alpha + 1 - F) = 0.02/(0.02 + 0.3) = 0.0625$.', 'Equivalently, mean unemployment duration is $1/0.3 = 3.33$ periods and mean job duration is $1/0.02 = 50$ periods, so $U = 3.33/(3.33 + 50) = 6.25\\%$.']" />
      <ExerciseCard number="6.D" title="Reservation wage with layoffs" difficulty="hard" reference="§6.3.5"
        prompt="Same as Exercise 6.B (offers uniform on $[0,1]$, $\beta = 0.9$, $c = 0.2$), but now a job ends with probability $\alpha = 0.1$ each period and the worker returns to unemployment. Compute the new reservation wage."
        :answer="1 - (-1 + Math.sqrt(1 + 2 * (0.9 / 0.19) * 0.8)) / (0.9 / 0.19)" answer-label="$\bar w =$"
        :hints="['The value of a job at wage $w$ is $\\hat v(w) = (w + \\beta\\alpha Q)/(1 - \\beta(1-\\alpha))$ with $Q = c + \\beta E\\hat v$; at $\\bar w$ it equals $Q$, which gives $Q = \\bar w/(1-\\beta)$.', 'This leads to $\\bar w - c = \\frac{\\beta}{1-\\beta+\\beta\\alpha}\\int_{\\bar w}^1 (w\' - \\bar w)\\, dw\'$, with weight $0.9/0.19 = 4.7368$.']"
        :solution="['Setting $\\hat v(\\bar w) = Q$ gives $\\bar w + \\beta\\alpha Q = Q(1 - \\beta + \\beta\\alpha)$, so $Q = \\bar w/(1-\\beta)$, which is (6.3.8).', 'Then $Q = c + \\beta[Q + \\int_{\\bar w}^1 (\\hat v(w\') - Q)\\, dw\']$ and $\\hat v(w) - Q = (w - \\bar w)/(1 - \\beta + \\beta\\alpha)$, so $\\bar w - c = 4.7368 \\cdot (1 - \\bar w)^2/2$.', 'With $x = 1 - \\bar w$: $2.3684x^2 + x - 0.8 = 0$, $x = (-1 + \\sqrt{1 + 7.5789})/4.7368 = 0.4072$, so $\\bar w \\approx 0.5928$, lower than $0.6751$ without layoffs.']" />
      <ExerciseCard number="6.E" title="What does a mean-preserving spread do?" difficulty="medium" reference="§6.3.1"
        prompt="In McCall's model without layoffs, the offer distribution $F$ is replaced by a mean-preserving spread of $F$. What happens to the reservation wage?"
        :choices="['It falls, because the worker dislikes risk.', 'It is unchanged, because the mean offer is unchanged.', 'It rises, because the worker can reject low offers, so extra dispersion only adds to the value of searching.', 'It rises only if $c > Ew$.']"
        :correct-choice="2"
        :hints="['Look at (6.3.5): $\\bar w - c = \\beta(Ew - c) + \\beta\\int_0^{\\bar w} F(w\')\\, dw\'$. Which terms change under a mean-preserving spread?']"
        :solution="['A mean-preserving spread leaves $Ew$ unchanged and raises $\\int_0^y F(w\')\\, dw\'$ for every $y$ (this is how a spread is defined in §6.2.2).', 'So the right side of (6.3.5) rises at every $\\bar w$, while the left side is unchanged; the solution $\\bar w$ must rise. The worker is risk neutral and holds an option: she keeps the upper tail and throws away the lower tail.']" />
    </section>

  <EquationDrawer :chapter="6" />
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
  display: flex; align-items: center; gap: 10px; flex-wrap: wrap;
}
.section-badge {
  font-size: 9px; font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase;
  color: var(--accent);
  background: color-mix(in srgb, var(--accent) 12%, transparent);
  border: 1px solid color-mix(in srgb, var(--accent) 30%, transparent);
  border-radius: 3px; padding: 2px 6px;
}
.section-desc { font-size: 13px; color: var(--muted); line-height: 1.6; }

.eq-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
  gap: 12px;
}
.params-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(175px, 1fr));
  gap: 16px;
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 16px;
}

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

.mc-insight, .jov-insight {
  flex: 0 0 240px; min-width: 200px;
  background: var(--panel); border: 1px solid var(--border); border-radius: var(--radius);
  padding: 14px 16px; font-size: 12.5px; color: var(--muted); line-height: 1.7;
  display: flex; flex-direction: column; gap: 8px;
}
.insight-label {
  font-size: 10px; font-weight: 700; text-transform: uppercase;
  letter-spacing: 0.07em; color: var(--dim); margin-bottom: 4px;
}

/* ── Heatmap ── */
.heatmap-wrap {
  overflow-x: auto;
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 8px;
}

/* ── Cross-link card ── */
.crosslink-card {
  flex: 0 0 220px; min-width: 180px;
  background: var(--panel); border: 1px solid var(--border); border-radius: var(--radius);
  padding: 16px; cursor: pointer; transition: all 0.2s;
  display: flex; flex-direction: column; gap: 6px;
}
.crosslink-card:hover {
  border-color: var(--cyan);
  background: color-mix(in srgb, var(--cyan) 6%, var(--panel));
}
.cl-badge {
  font-size: 9px; font-weight: 700; letter-spacing: 0.1em; text-transform: uppercase;
  color: var(--cyan); margin-bottom: 2px;
}
.cl-title { font-size: 18px; font-weight: 700; color: var(--text); }
.cl-subtitle { font-size: 12px; color: var(--muted); }
.cl-body { font-size: 11.5px; color: var(--muted); line-height: 1.6; flex: 1; }
.cl-arrow {
  font-size: 12px; font-weight: 600; color: var(--cyan);
  margin-top: 4px; text-align: right;
}

/* ── Jovanovic crosslink ── */
.jov-crosslink {
  margin-top: 4px;
  font-size: 11px; font-weight: 600; color: var(--cyan); cursor: pointer;
  padding: 4px 0;
  border-top: 1px solid var(--border);
}
.jov-crosslink:hover { color: var(--text); }

.mt-8 { margin-top: 8px; }
.text-accent { color: var(--accent); }

.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; margin-top: 12px; }
.stats-row { display: flex; gap: 10px; flex-wrap: wrap; }
.stat-card {
  background: var(--panel); border: 1px solid var(--border); border-radius: var(--radius);
  padding: 8px 14px; flex: 1; min-width: 150px;
}
.stat-label { font-size: 10px; color: var(--dim); text-transform: uppercase; letter-spacing: 0.06em; margin-bottom: 4px; }
.stat-val { font-size: 15px; font-family: var(--font-mono, monospace); font-weight: 600; }
</style>