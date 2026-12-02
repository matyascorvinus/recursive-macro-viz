<script setup lang="ts">
/**
 * Chapter 17: Self-Insurance
 * Visualizations:
 *   1. Consumption Function under Uncertainty — VFI policy c(a, y), concavity, precautionary gap
 *   2. Wealth Distribution Simulation — stationary distribution, buffer-stock target
 */

import { ref, computed, watch, onUnmounted } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import StepAnimator from '@/components/StepAnimator.vue'
import { useAnimation } from '@/composables/useAnimation'
import { colors } from '@/theme/anthropic'
import { renderMath } from '@/composables/useMath'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import PlotXY, { type PlotSeries } from '@/components/PlotXY.vue'
import WorkedExample, { type ExampleStep } from '@/components/WorkedExample.vue'
import ExerciseCard from '@/components/ExerciseCard.vue'
import { fmt } from '@/composables/useMath'

// ═══════════════════════════════════════════════════════════════
// MODEL PARAMETERS
// ═══════════════════════════════════════════════════════════════

const beta   = ref(0.94)    // discount factor
const r      = ref(0.04)    // interest rate
const sigma  = ref(2.0)     // CRRA risk aversion
const y_lo   = ref(0.7)     // low income state
const y_hi   = ref(1.3)     // high income state
const p_hh   = ref(0.90)    // prob(hi | hi) — income persistence
const p_ll   = ref(0.90)    // prob(lo | lo)
const a_min  = ref(-0.5)    // borrowing limit

const A_MIN_GRID = -1.5
const A_MAX      = 8.0
const N_ASSETS   = 70

// ── Grid utilities ─────────────────────────────────────────────
function linspace(lo: number, hi: number, n: number): number[] {
  return Array.from({ length: n }, (_, i) => lo + (i / (n - 1)) * (hi - lo))
}

// ── CRRA utility ───────────────────────────────────────────────
function u(c: number, sig: number): number {
  if (c <= 0) return -1e10
  return sig === 1 ? Math.log(c) : (Math.pow(c, 1 - sig) - 1) / (1 - sig)
}

// ── VFI solver (2-state Markov income) ─────────────────────────
interface VFIResult {
  aGrid: number[]
  cLo: number[]    // c(a, y_lo)
  cHi: number[]    // c(a, y_hi)
  aNextLo: number[] // a'(a, y_lo) — savings
  aNextHi: number[] // a'(a, y_hi)
  iters: number
}

function solveVFI(
  betaV: number, rV: number, sigV: number,
  yLoV: number, yHiV: number,
  pHH: number, pLL: number,
  aMinV: number,
): VFIResult {
  // Transition matrix P[yi][yj] = P(y' = yj | y = yi)
  // States: 0 = lo, 1 = hi
  const P = [
    [pLL,        1 - pLL],   // from lo
    [1 - pHH,   pHH      ],  // from hi
  ]
  const Y = [yLoV, yHiV]

  // Asset grid: ensure a_min is covered
  const aLo = Math.max(A_MIN_GRID, aMinV - 0.1)
  const aGrid = linspace(aLo, A_MAX, N_ASSETS)

  // Find index of borrowing limit in grid (first a >= a_min)
  const aMinIdx = aGrid.findIndex(a => a >= aMinV)
  const borrow = aMinIdx < 0 ? 0 : aMinIdx

  // Initialize V[yi][ai] = 0
  let V: number[][] = [new Array(N_ASSETS).fill(0), new Array(N_ASSETS).fill(0)]

  const polA: number[][] = [
    new Array(N_ASSETS).fill(aGrid[borrow]),
    new Array(N_ASSETS).fill(aGrid[borrow]),
  ]

  let iters = 0
  const MAX_ITER = 300
  const TOL = 1e-5

  for (iters = 0; iters < MAX_ITER; iters++) {
    let err = 0
    const newV: number[][] = [new Array(N_ASSETS), new Array(N_ASSETS)]

    for (let yi = 0; yi < 2; yi++) {
      for (let ai = 0; ai < N_ASSETS; ai++) {
        const wealth = (1 + rV) * aGrid[ai] + Y[yi]  // cash on hand
        let bestVal = -Infinity
        let bestApi = borrow

        for (let api = borrow; api < N_ASSETS; api++) {
          const c = wealth - aGrid[api]
          if (c <= 1e-8) continue
          const uc = u(c, sigV)
          const EV = P[yi][0] * V[0][api] + P[yi][1] * V[1][api]
          const val = uc + betaV * EV
          if (val > bestVal) {
            bestVal = val
            bestApi = api
          }
        }
        newV[yi][ai] = bestVal > -1e9 ? bestVal : V[yi][ai]
        polA[yi][ai] = aGrid[bestApi]
      }
    }

    // sup-norm error
    for (let yi = 0; yi < 2; yi++)
      for (let ai = 0; ai < N_ASSETS; ai++)
        err = Math.max(err, Math.abs(newV[yi][ai] - V[yi][ai]))

    V = newV
    if (err < TOL) { iters++; break }
  }

  // Derive consumption
  const cLo = aGrid.map((a, ai) => (1 + rV) * a + Y[0] - polA[0][ai])
  const cHi = aGrid.map((a, ai) => (1 + rV) * a + Y[1] - polA[1][ai])

  return {
    aGrid,
    cLo: cLo.map(c => Math.max(0, c)),
    cHi: cHi.map(c => Math.max(0, c)),
    aNextLo: polA[0],
    aNextHi: polA[1],
    iters,
  }
}

// ── Certainty comparison: y_lo = y_hi = ȳ ─────────────────────
function solveCertainty(betaV: number, rV: number, sigV: number, yBar: number, aMinV: number): VFIResult {
  return solveVFI(betaV, rV, sigV, yBar, yBar, 0.9, 0.9, aMinV)
}

// ── Main VFI result (reactive) ─────────────────────────────────
const vfiResult = computed<VFIResult>(() =>
  solveVFI(
    beta.value, r.value, sigma.value,
    y_lo.value, y_hi.value,
    p_hh.value, p_ll.value,
    a_min.value,
  )
)

const yBar = computed(() => (y_lo.value + y_hi.value) / 2)

const certResult = computed<VFIResult>(() =>
  solveCertainty(beta.value, r.value, sigma.value, yBar.value, a_min.value)
)

// Average uncertain consumption for precautionary gap
const cAvgUncertain = computed(() =>
  vfiResult.value.cLo.map((cL, i) => (cL + vfiResult.value.cHi[i]) / 2)
)

// Precautionary savings gap = certainty c - average uncertain c
const cGap = computed(() =>
  certResult.value.cLo.map((cCert, i) => cCert - cAvgUncertain.value[i])
)

// ═══════════════════════════════════════════════════════════════
// SECTION 1: CONSUMPTION FUNCTION SVG
// ═══════════════════════════════════════════════════════════════

const s1Margin = { top: 12, right: 12, bottom: 36, left: 50 }
const s1W = 480, s1H = 320
const s1IW = s1W - s1Margin.left - s1Margin.right
const s1IH = s1H - s1Margin.top - s1Margin.bottom

const s1XSc = computed(() => {
  const ag = vfiResult.value.aGrid
  return d3.scaleLinear().domain([ag[0], ag[ag.length - 1]]).range([0, s1IW])
})

const s1YSc = computed(() => {
  const allC = ([] as number[]).concat(
    vfiResult.value.cLo, vfiResult.value.cHi, certResult.value.cLo,
  ).filter(c => c > 0)
  const lo = d3.min(allC) ?? 0
  const hi = d3.max(allC) ?? 2
  return d3.scaleLinear().domain([Math.max(0, lo * 0.9), hi * 1.05]).range([s1IH, 0])
})

const lineGenPts = d3.line<[number, number]>()
function svgPath(pts: Array<[number, number]>, xSc: d3.ScaleLinear<number,number>, ySc: d3.ScaleLinear<number,number>): string {
  return lineGenPts.x(p => xSc(p[0])).y(p => ySc(p[1]))(pts) ?? ''
}

function areaPath(xArr: number[], yLo: number[], yHi: number[], xSc: d3.ScaleLinear<number,number>, ySc: d3.ScaleLinear<number,number>): string {
  const upper = xArr.map((a, i) => [xSc(a), ySc(yHi[i])] as [number, number])
  const lower = [...xArr.map((a, i) => [xSc(a), ySc(yLo[i])] as [number, number])].reverse()
  const all = [...upper, ...lower]
  return `M${all.map(([x, y]) => `${x},${y}`).join(' L')} Z`
}

const s1CLoPath  = computed(() => svgPath(vfiResult.value.aGrid.map((a, i) => [a, vfiResult.value.cLo[i]] as [number, number]), s1XSc.value, s1YSc.value))
const s1CHiPath  = computed(() => svgPath(vfiResult.value.aGrid.map((a, i) => [a, vfiResult.value.cHi[i]] as [number, number]), s1XSc.value, s1YSc.value))
const s1CCertPath = computed(() => svgPath(certResult.value.aGrid.map((a, i) => [a, certResult.value.cLo[i]] as [number, number]), s1XSc.value, s1YSc.value))
const s1BandPath = computed(() =>
  areaPath(
    vfiResult.value.aGrid,
    vfiResult.value.cLo,
    vfiResult.value.cHi,
    s1XSc.value,
    s1YSc.value,
  )
)

const s1XTicks = computed(() => s1XSc.value.ticks(6))
const s1YTicks = computed(() => s1YSc.value.ticks(5))

// a_min vertical line position
const aMinX = computed(() => s1XSc.value(a_min.value))

// ─ Precautionary gap panel ─────────────────────────────────────
const gapW = 480, gapH = 140
const gapMargin = { top: 8, right: 12, bottom: 30, left: 50 }
const gapIW = gapW - gapMargin.left - gapMargin.right
const gapIH = gapH - gapMargin.top - gapMargin.bottom

const gapXSc = computed(() => s1XSc.value.copy().range([0, gapIW]))
const gapYSc = computed(() => {
  const hi = d3.max(cGap.value) ?? 0.1
  return d3.scaleLinear().domain([Math.min(0, d3.min(cGap.value) ?? 0) * 1.1, hi * 1.15]).range([gapIH, 0])
})

const gapPath = computed(() =>
  svgPath(vfiResult.value.aGrid.map((a, i) => [a, cGap.value[i]] as [number, number]), gapXSc.value, gapYSc.value)
)
const gapXTicks = computed(() => gapXSc.value.ticks(6))
const gapYTicks = computed(() => gapYSc.value.ticks(3))

// ═══════════════════════════════════════════════════════════════
// SECTION 2: WEALTH DISTRIBUTION SIMULATION
// ═══════════════════════════════════════════════════════════════

const N_AGENTS = 300
const SIM_T    = 400    // total periods simulated
const HIST_BINS = 30

// Simulation state
const simWealth = ref<Float64Array>(new Float64Array(N_AGENTS))
const simIncome = ref<Uint8Array>(new Uint8Array(N_AGENTS))  // 0 = lo, 1 = hi
const simPeriod = ref(0)
const simHist   = ref<{ bins: number[]; counts: number[] }>({ bins: [], counts: [] })
const simRunning = ref(false)

function initSim() {
  const w = new Float64Array(N_AGENTS)
  const y = new Uint8Array(N_AGENTS)
  for (let i = 0; i < N_AGENTS; i++) {
    w[i] = 0  // start at 0 wealth
    y[i] = i % 2  // alternating income states
  }
  simWealth.value = w
  simIncome.value = y
  simPeriod.value = 0
  computeHist(w)
}

function computeHist(w: Float64Array) {
  const ag = vfiResult.value.aGrid
  const lo = ag[0], hi = ag[ag.length - 1]
  const bins = linspace(lo, hi, HIST_BINS + 1)
  const counts = new Array(HIST_BINS).fill(0)
  for (let i = 0; i < N_AGENTS; i++) {
    const idx = Math.floor(((w[i] - lo) / (hi - lo)) * HIST_BINS)
    const clipped = Math.min(Math.max(idx, 0), HIST_BINS - 1)
    counts[clipped]++
  }
  simHist.value = { bins: bins.slice(0, HIST_BINS), counts }
}

// Simulate one period for all agents
function simStep() {
  const res = vfiResult.value
  const pHH = p_hh.value, pLL = p_ll.value
  const w = new Float64Array(simWealth.value)
  const y = new Uint8Array(simIncome.value)
  const ag = res.aGrid
  const n  = ag.length

  for (let i = 0; i < N_AGENTS; i++) {
    const ai = y[i]
    // Bilinear interpolation for a'(a, y)
    const pol = ai === 0 ? res.aNextLo : res.aNextHi
    const aVal = w[i]
    const idx  = d3.bisectLeft(ag, aVal)
    let aNext: number
    if (idx <= 0) {
      aNext = pol[0]
    } else if (idx >= n) {
      aNext = pol[n - 1]
    } else {
      const t = (aVal - ag[idx - 1]) / (ag[idx] - ag[idx - 1])
      aNext = pol[idx - 1] * (1 - t) + pol[idx] * t
    }
    w[i] = Math.max(a_min.value, aNext)

    // Transition income state
    const prob = ai === 1 ? pHH : pLL
    y[i] = Math.random() < prob ? ai : (1 - ai) as 0 | 1
  }

  simWealth.value = w
  simIncome.value = y
  simPeriod.value++
  computeHist(w)
}

const simAnim = useAnimation({
  frameMs: 60,
  maxIter: SIM_T,
  onStep() {
    simStep()
    return simPeriod.value < SIM_T
  },
  onDone() { simRunning.value = false },
})

function resetSim() {
  simAnim.reset()
  simRunning.value = false
  initSim()
}

// Re-init when parameters change
watch([beta, r, sigma, y_lo, y_hi, p_hh, p_ll, a_min], resetSim)

// Initialize on mount
initSim()

// ── Histogram SVG ──────────────────────────────────────────────
const hW = 480, hH = 220
const hMargin = { top: 8, right: 12, bottom: 36, left: 44 }
const hIW = hW - hMargin.left - hMargin.right
const hIH = hH - hMargin.top - hMargin.bottom

const hXSc = computed(() => {
  const ag = vfiResult.value.aGrid
  return d3.scaleLinear().domain([ag[0], ag[ag.length - 1]]).range([0, hIW])
})

const hYSc = computed(() => {
  const maxCount = d3.max(simHist.value.counts) ?? 1
  return d3.scaleLinear().domain([0, maxCount * 1.1]).range([hIH, 0])
})

const barWidth = computed(() => {
  const bins = simHist.value.bins
  if (bins.length < 2) return 10
  return Math.max(1, hXSc.value(bins[1]) - hXSc.value(bins[0]) - 1)
})

const hXTicks = computed(() => hXSc.value.ticks(6))
const hYTicks = computed(() => hYSc.value.ticks(4))

// Buffer stock target: wealth where E[Δa] ≈ 0
// Estimate as the mode of the simulated distribution
const bufferStockTarget = computed(() => {
  const { bins, counts } = simHist.value
  if (!counts.length || d3.max(counts) === 0) return 0
  const maxIdx = counts.indexOf(d3.max(counts) as number)
  return bins[maxIdx] ?? 0
})

// E[a_{t+1}|a] vs a (supermartingale check)
// Compute for each asset grid point: weighted average of a'(a, y_lo) and a'(a, y_hi)
// using stationary income distribution π_lo, π_hi
const piStat = computed(() => {
  const pHH = p_hh.value, pLL = p_ll.value
  // Stationary distribution of 2-state Markov
  const piLo = (1 - pHH) / (2 - pHH - pLL)
  const piHi = 1 - piLo
  return { lo: piLo, hi: piHi }
})

const eNextA = computed(() => {
  const res = vfiResult.value
  const { lo, hi } = piStat.value
  return res.aGrid.map((_, i) => lo * res.aNextLo[i] + hi * res.aNextHi[i])
})

// Supermartingale SVG: E[a'] vs a, plus 45-degree line
const smW = 280, smH = 220
const smMargin = { top: 8, right: 8, bottom: 30, left: 44 }
const smIW = smW - smMargin.left - smMargin.right
const smIH = smH - smMargin.top - smMargin.bottom

const smXSc = computed(() => {
  const ag = vfiResult.value.aGrid
  return d3.scaleLinear().domain([ag[0], Math.min(ag[ag.length - 1], 6)]).range([0, smIW])
})

const smYSc = computed(() => smXSc.value.copy().range([smIH, 0]))

const smPath = computed(() =>
  svgPath(
    vfiResult.value.aGrid.map((a, i) => [a, eNextA.value[i]] as [number, number])
      .filter(([a]) => a <= 6),
    smXSc.value, smYSc.value,
  )
)

const sm45Path = computed(() =>
  svgPath([[smXSc.value.domain()[0], smXSc.value.domain()[0]], [6, 6]], smXSc.value, smYSc.value)
)

const smXTicks = computed(() => smXSc.value.ticks(4))
const smYTicks = computed(() => smYSc.value.ticks(4))

onUnmounted(() => {
  simAnim.reset()
})
// ═══════════════════════════════════════════════════════════════
// SECTION 3: NONSTOCHASTIC INCOME WITH NO BORROWING (§17.3.1)
// β(1+r) = 1, cash on hand a_t: a_{t+1} = (1+r)(a_t − c_t) + y_{t+1}, c_t ≤ a_t.
// Euler (17.3.8): c_t nondecreasing, constant until the constraint binds.
// Optimal segment level: c = min_m [a_t + Σ_{j=1}^{m−1} R^{−j} y_{t+j}] / Σ_{j=0}^{m−1} R^{−j}.
// x_t (17.3.11) = annuity value of income from t; lim c_t = sup_t x_t (17.3.12).
// ═══════════════════════════════════════════════════════════════

const dtR = ref(0.05)
const dtAmp = ref(0.4)
const dtPeriod = ref(12)
const dtPhase = ref(0.75)   // fraction of a cycle; 0.75 starts at the income trough
const DT_T = 60
const DT_H = 1500           // truncation of infinite sums

const dtIncome = computed(() => Array.from({ length: DT_T + DT_H + 2 }, (_, t) =>
  1 + dtAmp.value * Math.sin(2 * Math.PI * (t / dtPeriod.value + dtPhase.value))))

const dtSolution = computed(() => {
  const y = dtIncome.value, R = 1 + dtR.value
  const x: number[] = []
  for (let t = 0; t < DT_T; t++) {
    let sum = 0, d = 1
    for (let j = 0; j < DT_H; j++) { sum += d * y[t + j]; d /= R }
    x.push((dtR.value / R) * sum)
  }
  const c: number[] = [], cash: number[] = []
  let t = 0, a = y[0]
  while (t < DT_T) {
    let num = a, den = 1, d = 1, best = Infinity, bm = 1
    for (let m = 1; m <= DT_H; m++) {
      const cm = num / den
      if (cm < best - 1e-12) { best = cm; bm = m }
      d /= R; num += d * y[t + m]; den += d
    }
    for (let k = 0; k < bm && t < DT_T; k++) {
      c.push(best); cash.push(a)
      a = R * (a - best) + y[t + 1]
      t++
    }
  }
  return { x, c, cash, supX: Math.max(...x) }
})
const dtSeries = computed((): PlotSeries[] => {
  const sol = dtSolution.value, y = dtIncome.value
  return [
    { name: 'income y_t', points: sol.c.map((_, t) => [t, y[t]]), color: colors.muted, width: 1.5 },
    { name: 'annuity value x_t (17.3.11)', points: sol.x.map((v, t) => [t, v]), color: colors.cyan, dashed: true },
    { name: 'consumption c_t*', points: sol.c.map((v, t) => [t, v]), color: colors.accent, kind: 'step', width: 2.5 },
  ]
})
const dtSaveSeries = computed((): PlotSeries[] => {
  const sol = dtSolution.value
  return [
    { name: 'savings a_t − c_t', points: sol.c.map((v, t) => [t, sol.cash[t] - v]), color: colors.yellow, kind: 'area', opacity: 0.25 },
    { name: 'cash on hand a_t', points: sol.cash.map((v, t) => [t, v]), color: colors.green },
  ]
})
// dates at which the constraint binds (savings exactly zero)
const dtBindCount = computed(() => dtSolution.value.c.filter((v, t) => dtSolution.value.cash[t] - v < 1e-9).length)

// ── Worked example 1: first segment of the constrained path (uses section-3 sliders)
const dtSteps = computed((): ExampleStep[] => {
  const y = dtIncome.value, R = 1 + dtR.value, sol = dtSolution.value
  const cands: string[] = []
  let num = y[0], den = 1, d = 1
  for (let m = 1; m <= 6; m++) {
    cands.push(`c(${m}) = ${fmt(num / den, 4)}`)
    d /= R; num += d * y[m]; den += d
  }
  const c0 = sol.c[0]
  let mStar = 0
  while (mStar < sol.c.length && Math.abs(sol.c[mStar] - c0) < 1e-10) mStar++
  return [
    { title: 'Income and the annuity value', text: `Income starts at $y_0 = ${fmt(y[0], 4)}$ and the consumer has no assets, so cash on hand is $a_0 = y_0$. If borrowing were allowed, consumption would be flat at the annuity value (17.3.11):`,
      latex: `x_0 = \\frac{r}{1+r}\\sum_{j\\ge 0}(1+r)^{-j}y_j = ${fmt(sol.x[0], 4)}` },
    { title: 'Candidate levels', text: 'With $\\beta(1+r) = 1$ consumption is flat until the no-borrowing constraint binds. Spending all cash on hand by the end of period $m-1$ allows the level $c(m) = [a_0 + \\sum_{j=1}^{m-1} R^{-j}y_j]/\\sum_{j=0}^{m-1}R^{-j}$:',
      latex: cands.slice(0, 3).join(',\\quad ') + ',\\\\ ' + cands.slice(3).join(',\\quad ') },
    { title: 'Pick the smallest', text: 'Any higher level would violate $c_t \\le a_t$ at some date, so the first segment uses the minimum over all $m$, including $m = \\infty$, which gives $x_0$:',
      result: `c_0^* = ${fmt(c0, 4)}\\;\\text{for}\\; t = 0,\\dots,${mStar - 1}` },
    { title: 'Restart and the limit (17.3.12)', text: `${mStar < sol.c.length ? `At $t = ${mStar - 1}$ assets are exhausted, the Euler equation (17.3.8) holds as an inequality, and consumption steps up. ` : ''}Each restart applies the same rule. Consumption never falls and converges to $\\sup_t x_t = ${fmt(sol.supX, 4)}$; at $t = ${DT_T - 1}$ it is ${fmt(sol.c[DT_T - 1], 4)}.` },
  ]
})

// ── Worked example 2: precautionary saving in a two-period problem (17.5.4)
const psSigma = ref(2)
const psSpread = ref(0.5)
const psCash = ref(2)
function psSolveS(sig: number, spread: number, a: number): number {
  // u'(a − s) = ½[u'(s + 1 − Δ) + u'(s + 1 + Δ)], r = 0, β = 1, mean income 1
  const up = (c: number) => Math.pow(c, -sig)
  let lo = Math.max(0, spread - 1) + 1e-9, hi = a - 1e-9
  for (let i = 0; i < 100; i++) {
    const s = (lo + hi) / 2
    const h = up(a - s) - 0.5 * (up(s + 1 - spread) + up(s + 1 + spread))
    if (h < 0) lo = s; else hi = s
  }
  return (lo + hi) / 2
}
const psSteps = computed((): ExampleStep[] => {
  const sig = psSigma.value, D = psSpread.value, a = psCash.value
  const sCE = (a - 1) / 2
  const s = psSolveS(sig, D, a)
  return [
    { title: 'Setup', text: `Cash on hand today is $a = ${fmt(a, 2)}$; tomorrow’s income is $1 \\pm ${fmt(D, 2)}$ with probability ½ each. Take $\\beta = 1$, $r = 0$ (so $\\beta(1+r) = 1$) and $u(c) = c^{1-\\sigma}/(1-\\sigma)$. With positive saving the Euler equation (17.5.4) holds with equality:`,
      latex: `(a - s)^{-\\sigma} = \\tfrac12\\left[(s + ${fmt(1 - D, 2)})^{-\\sigma} + (s + ${fmt(1 + D, 2)})^{-\\sigma}\\right]` },
    { title: 'Certainty-equivalent benchmark', text: 'If tomorrow’s income were 1 for sure, the consumer would equate consumption in the two periods:',
      latex: `a - s = s + 1 \\;\\Rightarrow\\; s^{CE} = \\frac{a - 1}{2}`, result: `s^{CE} = ${fmt(sCE, 4)}` },
    { title: 'Solve with risk', text: `Solve the Euler equation numerically (bisection) with $\\sigma = ${fmt(sig, 1)}$:`, result: `s = ${fmt(s, 4)},\\quad c_0 = ${fmt(a - s, 4)}` },
    { title: 'Precautionary saving', text: `Risk raises saving by $s - s^{CE} = ${fmt(s - sCE, 4)}$. Marginal utility is convex ($u''' > 0$, relative prudence $\\sigma + 1 = ${fmt(sig + 1, 1)}$), so a spread in tomorrow’s consumption raises expected marginal utility tomorrow and the consumer moves resources forward. With quadratic utility $u'$ is linear, the extra term is zero, and certainty equivalence (17.4.3) holds.` },
  ]
})
</script>

<template>
  <div class="chapter-page">
    <header class="ch-header">
      <div class="ch-num mono">Chapter 17</div>
      <h1 class="ch-title">Self-Insurance</h1>
      <p class="ch-subtitle">Precautionary saving, borrowing constraints, buffer-stock target, supermartingale convergence</p>
    </header>

    <ChapterIntro
      overview="Chapter 17 studies how agents save to self-insure against idiosyncratic income risk when markets are incomplete. Without insurance markets, households use precautionary saving as a buffer stock. The Bewley model with borrowing constraints shows that the equilibrium wealth distribution is endogenous and highly unequal — consistent with US data."
      :keyIdeas="[
        'Precautionary saving motive: with incomplete markets and borrowing constraints, the marginal utility of wealth tomorrow exceeds its expected value — agents save extra beyond the pure life-cycle motive to build a \'buffer stock\' against bad luck.',
        'The individual problem: V(a, y) = max u(c) + β E[V(a\', y\')] subject to c + a\' = (1+r)a + y, a\' ≥ -b. The borrowing constraint b is the key friction — it prevents full consumption smoothing.',
        'Consumption function properties: with a borrowing constraint, the consumption function is concave in wealth (not linear as in the permanent income model). Near the constraint, agents consume less than their permanent income would predict — the \'excess sensitivity\' puzzle.',
        'The stationary wealth distribution arises from the tension between dissaving (mean-reverting income) and precautionary saving (concavity of utility). The resulting distribution is right-skewed — many poor, few very wealthy — matching empirical wealth Lorenz curves.'
      ]"
    />

    <!-- ═══ SECTION 1: CONSUMPTION FUNCTION ═══════════════════ -->
    <section class="section">
      <h2 class="section-title">
        Consumption Function under Uncertainty
        <span class="section-badge">FLAGSHIP VISUALIZATION</span>
      </h2>
      <p class="section-desc">
        The incomplete-markets agent solves a VFI problem with 2-state Markov income and a
        borrowing constraint. CRRA utility creates a concave, state-dependent consumption function.
        The precautionary motive (Jensen's inequality applied to u') shifts the function below the
        certainty-equivalent, especially near the borrowing limit.
      </p>

      <div class="eq-row">
        <EquationCard
          latex="V(a,y) = \max_{a' \ge \bar{a}} u\!\left((1+r)a + y - a'\right) + \beta \sum_{y'} \Pi(y,y') V(a',y')"
          label="Bellman equation"
          purpose="Defines the value of holding assets a in income state y as the best achievable utility, subject to the borrowing constraint."
          intuition="The borrowing constraint a' ≥ ā is the key friction: it prevents agents from borrowing enough to smooth consumption fully. Near the constraint, agents consume less than their permanent income would suggest — the excess sensitivity of consumption to current income."
          notation="V(a,y) — value function; a — assets; y — income; ā — borrowing limit; r — interest rate; β — discount factor; Π(y,y') — income transition probability"
        />
        <EquationCard
          latex="u(c) = \dfrac{c^{1-\sigma}}{1-\sigma}"
          label="CRRA utility"
          :color="colors.cyan"
          purpose="Defines the constant relative risk aversion utility function used throughout the chapter."
          intuition="CRRA preferences have the property that risk aversion (the curvature of u) is constant as a fraction of wealth: -cu''(c)/u'(c) = σ. This makes behavior scale-invariant and is the standard assumption in quantitative macro. As σ→1, CRRA approaches log utility."
          notation="u(c) — period utility; c — consumption; σ — coefficient of relative risk aversion; 1-σ — exponent in denominator"
        />
        <EquationCard
          latex="u''(c) < 0 \Rightarrow \text{precautionary saving}"
          label="Precautionary motive"
          :color="colors.yellow"
          description="Prudent agents (u‴ > 0) save extra against income risk"
          :highlight="true"
          purpose="States the mathematical condition for precautionary saving: convex marginal utility (u'' < 0, u''' > 0) implies agents save extra against income uncertainty."
          intuition="With u'' < 0, marginal utility is convex (u''' > 0). Jensen's inequality then implies E[u'(c')] > u'(E[c']), meaning the expected marginal utility of future consumption exceeds its certainty-equivalent. Agents save more to reduce this expected marginal utility — precautionary saving."
          notation="u''(c) — second derivative of utility (concavity); u'''(c) — third derivative (convexity of marginal utility); E — expectations operator"
        />
      </div>

      <div class="eq-grid">
        <EquationCard
          latex="a_{t+1} = (1+r)(a_t - c_t) + y_{t+1}"
          label="17.2.2 — Budget constraint"
          tag="17.2.2"
          description="Assets next period = gross savings plus stochastic income; (1+r)β = 1 typically"
          :color="colors.cyan"
          purpose="The law of motion for individual assets: save all after-consumption resources at gross rate (1+r)."
          intuition="This is the microeconomic analogue of the national savings identity. Each agent's asset accumulation depends on their own savings decision — unlike complete-markets models, individual consumption tracks individual income shocks (imperfectly)."
          notation="a_{t+1} — assets next period; r — net interest rate; a_t — current assets; c_t — consumption; y_{t+1} — next-period income"
        />
        <EquationCard
          latex="u'(c_t) \geq \sum_{s=1}^{S} \beta(1+r)\,\Pi_s\, V'\!\left[(1+r)(a_t-c_t)+\bar{y}_s\right]"
          label="17.5.1 — Euler inequality"
          tag="17.5.1"
          description="With binding borrowing constraint the Euler equation holds with inequality"
          :color="colors.yellow"
          :highlight="true"
          purpose="The first-order condition for consumption: an inequality because the borrowing constraint may bind."
          intuition="When the constraint doesn't bind (interior solution), this holds with equality — the standard Euler equation. When the constraint binds (agent wants to borrow but cannot), marginal utility is higher than the right side: the agent is consuming less than optimal and would like to borrow more."
          notation="u'(c_t) — marginal utility today; β — discount factor; r — interest rate; Π_s — probability of income state s; ȳ_s — income in state s; V'(·) — derivative of value function"
        />
        <EquationCard
          latex="u'(c_t) \geq \sum_{s=1}^{S} \beta(1+r)\,\Pi_s\, u'(c_s')"
          label="17.5.4 — Euler (consumption form)"
          tag="17.5.4"
          description="Euler inequality in consumption: equals u'(c_{t+1}) only when constraint is slack"
          :color="colors.magenta"
          purpose="Rewrites the Euler inequality (17.5.1) in terms of marginal utility of consumption via the Benveniste-Scheinkman formula u'(c) = V'(a)."
          intuition="With β(1+r) = 1 the inequality says u'(c_t) is a nonnegative supermartingale, so by the martingale convergence theorem it must converge. A positive limit would require consumption to settle at a finite level, which the i.i.d. income draws rule out — so u'(c) → 0 and consumption and assets drift to infinity. When the borrowing constraint binds, today's marginal utility strictly exceeds the expected discounted value: the agent is consuming less than he would like."
          notation="u'(c_t) — marginal utility of current consumption; β — discount factor; r — net interest rate; S — number of income states; \Pi_s — probability of income state s; c_s' — next-period consumption if income state s occurs"
        />
        <EquationCard
          latex="E_t c_{t+1} = c_t"
          label="17.4.3 — Martingale (quadratic)"
          tag="17.4.3"
          description="With quadratic preferences and no borrowing constraint: consumption is a martingale (Hall 1978)"
          purpose="States Hall's random-walk result: with quadratic utility, β(1+r) = 1 and only a weak no-Ponzi restriction, the best forecast of tomorrow's consumption is today's consumption."
          intuition="Quadratic utility makes marginal utility linear, u'(c) = γ − c, so the Euler equation u'(c_t) = E_t u'(c_{t+1}) translates directly into a statement about expected consumption. Income risk has no effect on saving here (certainty equivalence) — there is no precautionary motive, because u''' = 0. Consumption moves only when news arrives about lifetime income, so it has a unit root; contrast this with the concave CRRA consumption function in the visualization."
          notation="E_t — expectation conditional on time-t information; c_{t+1} — next-period consumption; c_t — current consumption"
        />
        <EquationCard
          latex="c_t = \frac{r}{1+r}\!\left[-b_t + E_t\sum_{j=0}^{\infty}\!\left(\frac{1}{1+r}\right)^{\!j} y_{t+j}\right]"
          label="17.4.4 — Permanent income"
          tag="17.4.4"
          description="Permanent income hypothesis: consume annuity value of expected lifetime income"
          :color="colors.cyan"
          purpose="Combines the martingale property (17.4.3) with the present-value budget constraint to give the consumption rule in closed form."
          intuition="The consumer eats the annuity value — the fraction r/(1+r) — of total wealth: nonhuman wealth −b_t plus human wealth, the expected present value of future income. A transitory income gain raises wealth by only one unit, so consumption rises by just r/(1+r) of it; a permanent gain raises consumption one-for-one. Since only expected PV matters, income volatility does not affect consumption — the certainty-equivalence benchmark that precautionary saving overturns."
          notation="c_t — consumption; r — net interest rate; b_t — debt carried into t (−b_t is nonhuman wealth); E_t — conditional expectation; y_{t+j} — income j periods ahead; j — horizon index"
        />
        <EquationCard
          latex="\bar{c} \equiv \lim_{t\to\infty} c_t^* = \sup_t x_t \equiv \bar{x}"
          label="17.3.12 — Convergence theorem"
          tag="17.3.12"
          description="Proposition 1 (nonstochastic endowment + borrowing constraint): optimal consumption is nondecreasing and converges to the supremum of the annuity values x_t"
          :color="colors.yellow"
          :highlight="true"
          purpose="Proposition 1 (nonstochastic endowment): pins down the limit of the nondecreasing optimal consumption path for a borrowing-constrained consumer with β(1+r) = 1."
          intuition="Without the borrowing constraint the consumer would consume a constant annuity of lifetime income from the start. With it, consumption can only stay flat or rise, and rises exactly at dates when the constraint binds — when future income is high and he wants to borrow against it. The constraint stops mattering once the annuity value of remaining income, x_t, reaches its maximum, so consumption converges to the supremum of these annuity values."
          notation="\bar{c} — limit of optimal consumption; c_t^* — optimal consumption at t; x_t — annuity value of the income stream from t onward (17.3.11); \bar{x} — supremum of x_t over t"
        />
      </div>

      <div class="slider-grid">
        <SliderControl v-model="beta"  :min="0.85" :max="0.99" :step="0.005" label="\beta" />
        <SliderControl v-model="r"     :min="0.01" :max="0.10" :step="0.005" label="r" />
        <SliderControl v-model="sigma" :min="0.5"  :max="4.0"  :step="0.1"   label="\sigma \text{ (risk aversion)}" />
        <SliderControl v-model="y_lo"  :min="0.2"  :max="0.95" :step="0.05"  label="y_{\text{lo}}" />
        <SliderControl v-model="y_hi"  :min="1.05" :max="2.0"  :step="0.05"  label="y_{\text{hi}}" />
        <SliderControl v-model="p_hh"  :min="0.5"  :max="0.99" :step="0.01"  label="p_{hh} \text{ (income persistence)}" />
        <SliderControl v-model="a_min" :min="-1.5" :max="0.0"  :step="0.1"   label="\bar{a} \text{ (borrowing limit)}" />
      </div>

      <!-- Consumption function chart -->
      <div class="chart-panel">
        <div class="chart-title">Consumption policy c(a, y) — VFI converged in {{ vfiResult.iters }} iterations</div>
        <svg viewBox="0 0 480 320" style="width:100%; height:auto">
          <g :transform="`translate(${s1Margin.left},${s1Margin.top})`">
            <!-- Grid -->
            <line v-for="t in s1XTicks" :key="`xg-${t}`"
              :x1="s1XSc(t)" :x2="s1XSc(t)" :y1="0" :y2="s1IH"
              stroke="var(--border)" stroke-width="1" />
            <line v-for="t in s1YTicks" :key="`yg-${t}`"
              :x1="0" :x2="s1IW" :y1="s1YSc(t)" :y2="s1YSc(t)"
              stroke="var(--border)" stroke-width="1" />

            <!-- Uncertainty band (between c_lo and c_hi) -->
            <path :d="s1BandPath"
              :fill="colors.accent" opacity="0.10" />

            <!-- Certainty c(a, ȳ) -->
            <path :d="s1CCertPath"
              fill="none" :stroke="colors.muted" stroke-width="1.5"
              stroke-dasharray="6,3" opacity="0.7" />

            <!-- c(a, y_lo) -->
            <path :d="s1CLoPath"
              fill="none" :stroke="colors.accent" stroke-width="2.5" />
            <!-- c(a, y_hi) -->
            <path :d="s1CHiPath"
              fill="none" :stroke="colors.cyan" stroke-width="2.5" />

            <!-- Borrowing limit vertical -->
            <line :x1="aMinX" :x2="aMinX" :y1="0" :y2="s1IH"
              stroke="var(--yellow)" stroke-width="1.5" stroke-dasharray="4,3" opacity="0.8" />
            <text :x="aMinX + 4" y="14" font-size="10" fill="var(--yellow)">ā={{ a_min }}</text>

            <!-- Axes -->
            <g :transform="`translate(0,${s1IH})`">
              <line :x1="0" :x2="s1IW" stroke="var(--border)" />
              <text v-for="t in s1XTicks" :key="`xt-${t}`"
                :x="s1XSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
              <text :x="s1IW / 2" y="30" text-anchor="middle" font-size="10" fill="var(--muted)">wealth a</text>
            </g>
            <g>
              <line :x1="0" :x2="0" :y1="0" :y2="s1IH" stroke="var(--border)" />
              <text v-for="t in s1YTicks" :key="`yt-${t}`"
                x="-6" :y="s1YSc(t) + 4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t.toFixed(2) }}</text>
              <text x="-38" :y="s1IH / 2" text-anchor="middle" font-size="10" fill="var(--muted)"
                :transform="`rotate(-90, -38, ${s1IH / 2})`">consumption c</text>
            </g>
          </g>
        </svg>

        <!-- Legend -->
        <div class="ts-legend">
          <span class="leg-item"><span class="leg-line" :style="{ background: colors.accent }"></span>c(a, y_lo={{ y_lo.toFixed(2) }})</span>
          <span class="leg-item"><span class="leg-line" :style="{ background: colors.cyan }"></span>c(a, y_hi={{ y_hi.toFixed(2) }})</span>
          <span class="leg-item"><span class="leg-dash"></span>Certainty c(a, ȳ={{ yBar.toFixed(2) }})</span>
        </div>
      </div>

      <!-- Precautionary gap -->
      <div class="chart-panel">
        <div class="chart-title">Precautionary Savings Gap: c_certainty(a) − c̄_uncertain(a)</div>
        <svg viewBox="0 0 480 140" style="width:100%; height:auto">
          <g :transform="`translate(${gapMargin.left},${gapMargin.top})`">
            <line v-for="t in gapXTicks" :key="`gxg-${t}`"
              :x1="gapXSc(t)" :x2="gapXSc(t)" :y1="0" :y2="gapIH"
              stroke="var(--border)" stroke-width="1" />
            <!-- Zero line -->
            <line :x1="0" :x2="gapIW" :y1="gapYSc(0)" :y2="gapYSc(0)"
              stroke="var(--dim)" stroke-width="1" />
            <!-- Gap area -->
            <path
              :d="svgPath(vfiResult.aGrid.map((a, i) => [a, cGap[i]] as [number, number]), gapXSc, gapYSc)"
              fill="none" :stroke="colors.yellow" stroke-width="2"
            />
            <!-- Fill above zero -->
            <path
              :d="gapPath + ` L${gapXSc(vfiResult.aGrid[vfiResult.aGrid.length-1])},${gapYSc(0)} L${gapXSc(vfiResult.aGrid[0])},${gapYSc(0)} Z`"
              :fill="colors.yellow" opacity="0.12"
            />
            <!-- Axes -->
            <g :transform="`translate(0,${gapIH})`">
              <line :x1="0" :x2="gapIW" stroke="var(--border)" />
              <text v-for="t in gapXTicks" :key="`gxt-${t}`"
                :x="gapXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
              <text :x="gapIW / 2" y="28" text-anchor="middle" font-size="10" fill="var(--muted)">wealth a</text>
            </g>
            <g>
              <line :x1="0" :x2="0" :y1="0" :y2="gapIH" stroke="var(--border)" />
              <text v-for="t in gapYTicks" :key="`gyt-${t}`"
                x="-6" :y="gapYSc(t) + 4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t.toFixed(3) }}</text>
            </g>
            <text :x="gapIW * 0.7" :y="gapIH * 0.3" font-size="10" fill="var(--yellow)" opacity="0.8">
              precautionary saving
            </text>
          </g>
        </svg>
        <p class="chart-note">
          Positive gap = certainty agents consume more (less saving motive).
          Uncertainty forces extra saving near the borrowing constraint (precautionary hump near ā).
        </p>
      </div>
    </section>

    <!-- ═══ SECTION 2: WEALTH DISTRIBUTION ═══════════════════ -->
    <section class="section">
      <h2 class="section-title">Wealth Distribution &amp; Buffer-Stock Target</h2>
      <p class="section-desc">
        Simulate {{ N_AGENTS }} agents using the VFI policy. Starting from a = 0,
        agents accumulate precautionary wealth until the stationary distribution emerges.
        The buffer-stock target is the wealth level where the precautionary motive vanishes
        (mode of the ergodic distribution).
      </p>

      <StepAnimator
        :state="simAnim.state.value"
        :iter="simPeriod"
        :convergence="null"
        @play="simAnim.play()"
        @pause="simAnim.pause()"
        @step="simStep(); simAnim.reset()"
        @reset="resetSim()"
      />

      <div class="chart-row wrap">
        <!-- Histogram -->
        <div class="chart-panel">
          <div class="chart-title">Wealth distribution — period {{ simPeriod }}</div>
          <svg viewBox="0 0 480 220" style="width:100%; height:auto">
            <g :transform="`translate(${hMargin.left},${hMargin.top})`">
              <line v-for="t in hYTicks" :key="`hyg-${t}`"
                :x1="0" :x2="hIW" :y1="hYSc(t)" :y2="hYSc(t)"
                stroke="var(--border)" stroke-width="1" />

              <!-- Histogram bars -->
              <rect
                v-for="(count, i) in simHist.counts"
                :key="`bar-${i}`"
                :x="hXSc(simHist.bins[i])"
                :y="hYSc(count)"
                :width="barWidth"
                :height="hIH - hYSc(count)"
                :fill="colors.accent"
                opacity="0.7"
              />

              <!-- Buffer stock target vertical -->
              <line
                v-if="simPeriod > 20"
                :x1="hXSc(bufferStockTarget)" :x2="hXSc(bufferStockTarget)"
                :y1="0" :y2="hIH"
                :stroke="colors.cyan" stroke-width="2" stroke-dasharray="5,3"
              />
              <text v-if="simPeriod > 20"
                :x="hXSc(bufferStockTarget) + 5" y="14"
                font-size="10" :fill="colors.cyan">
                buffer a*≈{{ bufferStockTarget.toFixed(2) }}
              </text>

              <!-- Axes -->
              <g :transform="`translate(0,${hIH})`">
                <line :x1="0" :x2="hIW" stroke="var(--border)" />
                <text v-for="t in hXTicks" :key="`hxt-${t}`"
                  :x="hXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
                <text :x="hIW / 2" y="30" text-anchor="middle" font-size="10" fill="var(--muted)">wealth a</text>
              </g>
              <g>
                <line :x1="0" :x2="0" :y1="0" :y2="hIH" stroke="var(--border)" />
                <text v-for="t in hYTicks" :key="`hyt-${t}`"
                  x="-6" :y="hYSc(t) + 4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t }}</text>
                <text x="-32" :y="hIH / 2" text-anchor="middle" font-size="10" fill="var(--muted)"
                  :transform="`rotate(-90, -32, ${hIH / 2})`">agents</text>
              </g>
            </g>
          </svg>
        </div>

        <!-- Supermartingale panel -->
        <div class="chart-panel">
          <div class="chart-title">Supermartingale: E[a' | a] vs a</div>
          <svg viewBox="0 0 280 220" style="width:100%; height:auto">
            <g :transform="`translate(${smMargin.left},${smMargin.top})`">
              <line v-for="t in smXTicks" :key="`smxg-${t}`"
                :x1="smXSc(t)" :x2="smXSc(t)" :y1="0" :y2="smIH"
                stroke="var(--border)" stroke-width="1" />
              <line v-for="t in smYTicks" :key="`smyg-${t}`"
                :x1="0" :x2="smIW" :y1="smYSc(t)" :y2="smYSc(t)"
                stroke="var(--border)" stroke-width="1" />

              <!-- 45° line: E[a'] = a (martingale) -->
              <path :d="sm45Path" fill="none" stroke="var(--dim)" stroke-width="1.5" stroke-dasharray="4,3" />

              <!-- E[a' | a] -->
              <path :d="smPath" fill="none" :stroke="colors.yellow" stroke-width="2.5" />

              <!-- Buffer stock target (where E[a'|a] = a) -->
              <circle
                v-if="simPeriod > 20"
                :cx="smXSc(Math.min(bufferStockTarget, 6))"
                :cy="smYSc(Math.min(bufferStockTarget, 6))"
                r="5" :fill="colors.cyan" stroke="var(--bg)" stroke-width="1.5"
              />

              <!-- Axes -->
              <g :transform="`translate(0,${smIH})`">
                <line :x1="0" :x2="smIW" stroke="var(--border)" />
                <text v-for="t in smXTicks" :key="`smxt-${t}`"
                  :x="smXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
                <text :x="smIW / 2" y="28" text-anchor="middle" font-size="10" fill="var(--muted)">a</text>
              </g>
              <g>
                <line :x1="0" :x2="0" :y1="0" :y2="smIH" stroke="var(--border)" />
                <text v-for="t in smYTicks" :key="`smyt-${t}`"
                  x="-6" :y="smYSc(t) + 4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
              </g>
              <text x="4" :y="12" font-size="9" fill="var(--yellow)">E[a'|a]</text>
              <text :x="smIW - 4" :y="smIH - 4" text-anchor="end" font-size="9" fill="var(--dim)">45°</text>
            </g>
          </svg>
          <p class="chart-note" style="max-width: 260px; font-size: 11px;">
            When E[a'|a] &gt; a (yellow above 45°), precautionary motive drives wealth up.
            The crossing point (cyan dot) is the buffer-stock target.
          </p>
        </div>
      </div>

      <!-- Insight card connecting to Ch18 and Ch24/25 research agenda -->
      <div class="crosslink-card">
        <div class="crosslink-header">
          <span class="crosslink-icon">→</span>
          <span class="crosslink-label">Connections to Research Agenda</span>
        </div>
        <p class="crosslink-body">
          Self-insurance here uses only private savings against idiosyncratic income risk.
          <strong>Chapter 18</strong> (Bewley/Aiyagari) aggregates these heterogeneous-agent decisions
          into a general equilibrium, endogenizing the interest rate r.
          For the Roman monetary research agenda, the precautionary saving motive applies
          to <em>political actors</em>: dynasties facing uncertain fiscal shocks (wars, plagues)
          self-insure via coinage debasement reserves, trading off credibility (Ch 24–25)
          against insurance.
        </p>
        <div class="crosslink-badges">
          <span class="xlink-badge">Ch 18: Aiyagari GE</span>
          <span class="xlink-badge">Ch 24: APS + credibility</span>
          <span class="xlink-badge">Ch 25: Chang monetary</span>
        </div>
      </div>
    </section>

    <!-- SECTION 3: NONSTOCHASTIC INCOME WITH A NO-BORROWING CONSTRAINT -->
    <section class="section">
      <h2 class="section-title">Deterministic Income and a No-Borrowing Constraint (§17.3.1) <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        Even without risk, a borrowing constraint changes consumption. Here income is known and cycles around 1, β(1 + r) = 1, and the
        consumer starts with no assets and can never hold negative assets. Without the constraint consumption would be flat at the annuity
        value x<sub>0</sub>. With it, consumption is flat until assets run out, then steps up, and never falls. It converges to
        sup<sub>t</sub> x<sub>t</sub> (17.3.12), the largest annuity value of income from any date on. The path is computed exactly: at each
        restart the consumer picks the lowest level that can be sustained until some future date with zero assets.
      </p>
      <div class="eq-grid">
        <EquationCard :latex="'u^{\\prime}(c_t^*) \\ge u^{\\prime}(c_{t+1}^*), \\quad = \\text{ if } c_t^* < a_t^*'" label="17.3.8 — Euler inequality" tag="17.3.8"
          purpose="With β(1+r) = 1, marginal utility can only fall over time: consumption is constant while the constraint is slack and can jump up only when it binds."
          intuition="When the consumer would like to borrow against higher future income but cannot, today’s marginal utility is too high relative to tomorrow’s. The step chart shows these jumps."
          notation="c_t^* — optimal consumption; a_t^* — cash on hand (assets plus current income); u′ — marginal utility" />
        <EquationCard :latex="'x_t \\equiv \\frac{r}{1+r}\\sum_{j=0}^{\\infty}(1+r)^{-j}\\,y_{t+j}'" label="17.3.11 — Annuity value of income" tag="17.3.11" :color="colors.cyan"
          purpose="The constant consumption level that income from date t onward could finance if the consumer could borrow freely."
          intuition="x_t is high just before high-income seasons and low just before low-income seasons. A consumer starting at a trough cannot borrow against the coming peak, so it consumes less than x_0 at first."
          notation="x_t — annuity value at t; r — interest rate; y_{t+j} — future income" />
        <EquationCard :latex="'\\bar c \\equiv \\lim_{t\\to\\infty} c_t^* = \\sup_t x_t \\equiv \\bar x'" label="17.3.12 — Limit of consumption" tag="17.3.12" :color="colors.accent"
          purpose="Long-run consumption equals the largest annuity value the consumer ever faces."
          intuition="Once the consumer reaches the date with the largest annuity value it can finance x at that date forever without ever borrowing, and it never chooses less. The dashed line in the left chart marks this level."
          notation="c̄ — limiting consumption; x̄ — supremum of the annuity values x_t" />
      </div>
      <div class="chart-row">
        <div class="slider-grid">
          <SliderControl v-model="dtR" :min="0.01" :max="0.1" :step="0.005" label="r \;(\beta = 1/(1+r))" />
          <SliderControl v-model="dtAmp" :min="0" :max="0.8" :step="0.02" label="\text{income amplitude}" />
          <SliderControl v-model="dtPeriod" :min="4" :max="30" :step="1" label="\text{cycle length}" />
          <SliderControl v-model="dtPhase" :min="0" :max="1" :step="0.05" label="\text{starting phase}" />
        </div>
        <div class="stats-col">
          <div class="stat-card"><div class="stat-label">x₀ (borrowing allowed)</div><div class="stat-val" :style="{ color: colors.cyan }">{{ fmt(dtSolution.x[0], 4) }}</div></div>
          <div class="stat-card"><div class="stat-label">c₀* (no borrowing)</div><div class="stat-val" :style="{ color: colors.accent }">{{ fmt(dtSolution.c[0], 4) }}</div></div>
          <div class="stat-card"><div class="stat-label">sup x_t = lim c_t*</div><div class="stat-val" :style="{ color: colors.yellow }">{{ fmt(dtSolution.supX, 4) }}</div></div>
          <div class="stat-card"><div class="stat-label">periods with binding constraint</div><div class="stat-val">{{ dtBindCount }}</div></div>
        </div>
      </div>
      <div class="two-charts">
        <PlotXY :series="dtSeries" :hlines="[{ value: dtSolution.supX, label: 'sup x_t', color: colors.yellow, dashed: true }]"
          x-label="t" y-label="goods" title="Income, annuity value and constrained consumption" legend="bottom-right" />
        <PlotXY :series="dtSaveSeries" x-label="t" y-label="goods" title="Cash on hand and savings (zero = constraint binds)" legend="top-left" />
      </div>
    </section>

    <!-- WORKED EXAMPLES -->
    <section class="section">
      <h2 class="section-title">Worked Examples</h2>
      <WorkedExample title="Consumption under a no-borrowing constraint" reference="§17.3.1"
        problem="For the income path in the section above, compute the first flat segment of the optimal consumption path and check that consumption converges to $\sup_t x_t$. The sliders are shared with that section."
        :steps="dtSteps"
        conclusion="The constraint matters when income is about to rise: the consumer would like to borrow against it and cannot. Whatever the starting phase, consumption ends at $\sup_t x_t$; the phase only changes how low consumption starts and how long it takes to get there. Starting at the income trough (phase 0.75) gives the lowest $c_0^* = y_0$.">
        <SliderControl v-model="dtPhase" :min="0" :max="1" :step="0.05" label="\text{starting phase}" />
        <SliderControl v-model="dtAmp" :min="0" :max="0.8" :step="0.02" label="\text{amplitude}" />
      </WorkedExample>
      <WorkedExample title="Precautionary saving in two periods" reference="§17.5, §17.7"
        problem="A consumer lives two periods, has cash on hand $a$ today and receives uncertain income tomorrow. Compute saving with and without risk and isolate the precautionary motive."
        :steps="psSteps"
        conclusion="Precautionary saving grows with the spread of income and with prudence. In the infinite-horizon model of the first section this motive drives the consumption function below the certainty one, most strongly near the borrowing limit.">
        <SliderControl v-model="psSigma" :min="0.5" :max="5" :step="0.1" label="\sigma" />
        <SliderControl v-model="psSpread" :min="0" :max="0.9" :step="0.05" label="\Delta \text{ (income spread)}" />
        <SliderControl v-model="psCash" :min="1.2" :max="4" :step="0.1" label="a" />
      </WorkedExample>
    </section>

    <!-- EXERCISES -->
    <section class="section">
      <h2 class="section-title">Exercises</h2>
      <ExerciseCard number="17.A" title="Annuity value of an income stream" difficulty="easy" reference="eq. 17.3.11"
        prompt="With $r = 0.05$, income is $y_0 = 2$ and $y_t = 1$ for all $t \ge 1$. Compute $x_0 = \frac{r}{1+r}\sum_{j\ge0}(1+r)^{-j}y_j$."
        :answer="(0.05 / 1.05) * (2 + 20)" answer-label="$x_0 =$"
        :hints="['$\\sum_{j\\ge1} 1.05^{-j} = 1/0.05 = 20$.']"
        :solution="['The present value of income is $2 + 20 = 22$.', '$x_0 = (0.05/1.05) \\times 22 \\approx 1.0476$. Here income falls after date 0, so the no-borrowing constraint never binds and $c_t^* = x_0$ for all $t$: the consumer saves part of the windfall.']" />
      <ExerciseCard number="17.B" title="When the constraint binds" difficulty="medium" reference="eqs. 17.3.8–17.3.12"
        prompt="With $r = 0.05$ and $\beta(1+r) = 1$, income is $y_0 = y_1 = 1$ and $y_t = 2$ for $t \ge 2$; initial assets are zero and borrowing is not allowed. Compute the annuity value $x_0$ that the consumer would consume if it could borrow."
        :answer="(0.05 / 1.05) * (1 + 1 / 1.05 + 2 * 20 / 1.05)" answer-label="$x_0 =$"
        :hints="['$\\sum_{j\\ge2}1.05^{-j} = 20/1.05 = 19.048$.', 'Present value of income $= 1 + 0.9524 + 2 \\times 19.048$.']"
        :solution="['PV of income $= 1 + 0.95238 + 38.0952 = 40.0476$, so $x_0 = (0.05/1.05)\\times 40.0476 \\approx 1.907$.', 'Without borrowing, cash on hand at date 0 is only 1, so $c_0^* = 1$ and also $c_1^* = 1$ (the candidates are $c(1) = c(2) = 1$, and longer horizons give more). From $t = 2$ on income is 2 forever, so $c_t^* = 2 = \\sup_t x_t$, as (17.3.12) says.']" />
      <ExerciseCard number="17.C" title="Precautionary saving with log utility" difficulty="medium" reference="§17.5"
        prompt="Two periods, $\beta = 1$, $r = 0$, $u = \ln c$. Cash on hand today is $a = 2$; tomorrow’s income is $0.5$ or $1.5$ with probability ½ each. Find saving $s$ from $1/(2 - s) = \tfrac12[1/(s + 0.5) + 1/(s + 1.5)]$."
        :answer="(-1 + Math.sqrt(11)) / 4" answer-label="$s =$"
        :hints="['Combine the right side: $\\tfrac12 \\cdot \\frac{2s + 2}{(s+0.5)(s+1.5)}$.', 'You get the quadratic $2s^2 + s - 1.25 = 0$.']"
        :solution="['Cross-multiplying gives $(s+0.5)(s+1.5) = (s+1)(2-s)$, i.e. $s^2 + 2s + 0.75 = -s^2 + s + 2$, so $2s^2 + s - 1.25 = 0$.', '$s = (-1 + \\sqrt{1 + 10})/4 = (-1 + 3.3166)/4 \\approx 0.5792$. Without risk $s^{CE} = (2 - 1)/2 = 0.5$, so about 0.079 is precautionary saving.']" />
      <ExerciseCard number="17.D" title="Marginal propensity to consume out of an income shock" difficulty="hard" reference="eq. 17.4.4"
        prompt="Quadratic preferences, $\beta(1+r) = 1$, $r = 0.04$. Income follows $y_{t+1} - \bar y = \rho(y_t - \bar y) + \varepsilon_{t+1}$ with $\rho = 0.9$. Using (17.4.4) with $N = \infty$, by how much does $c_t$ rise per unit of a surprise $\varepsilon_t$?"
        :answer="0.04 / (1.04 - 0.9)" answer-label="$\partial c_t/\partial \varepsilon_t =$"
        :hints="['A unit shock raises $E_t y_{t+j}$ by $\\rho^j$.', '$\\sum_{j\\ge0}(\\rho/(1+r))^j = (1+r)/(1+r-\\rho)$.']"
        :solution="['From (17.4.4), $\\Delta c_t = \\frac{r}{1+r}\\sum_{j\\ge 0}\\left(\\frac{\\rho}{1+r}\\right)^j = \\frac{r}{1+r}\\cdot\\frac{1+r}{1+r-\\rho} = \\frac{r}{1+r-\\rho}$.', 'With $r = 0.04$, $\\rho = 0.9$: $0.04/0.14 \\approx 0.286$. For a permanent shock ($\\rho = 1$) the response is 1; for an i.i.d. shock ($\\rho = 0$) it is $r/(1+r) \\approx 0.038$.']" />
      <ExerciseCard number="17.E" title="Assets when β(1+r) = 1 and income is random" difficulty="easy" reference="§17.5"
        prompt="Income is i.i.d. and nondegenerate, $\beta(1+r) = 1$, and the consumer cannot borrow. By (17.5.4), $u'(c_t)$ is a nonnegative supermartingale. What happens in the long run?"
        :choices="['Assets settle at a finite buffer stock and consumption fluctuates around it.', 'Consumption converges to a constant equal to mean income.', 'Assets diverge to $+\\infty$ almost surely, so consumption rises without bound.', 'The borrowing constraint binds forever.']"
        :correct-choice="2"
        :solution="['A nonnegative supermartingale converges almost surely, so $u\'(c_t)$ converges. With random income, consumption cannot settle at a finite random level, because a low-income draw would eventually push it down.', 'The only way out is $u\'(c_t) \\to 0$, i.e. $c_t \\to \\infty$ and assets $\\to \\infty$. A finite buffer stock, as in the simulation above, requires $\\beta(1+r) < 1$.']" />
    </section>

  <EquationDrawer :chapter="17" />
  </div>
</template>

<style scoped>

.ch-header { border-bottom: 1px solid var(--border); padding-bottom: 20px; }
.ch-num { font-size: 11px; color: var(--accent); font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; margin-bottom: 4px; }
.ch-title { font-size: 26px; font-weight: 700; color: var(--text); margin-bottom: 6px; }
.ch-subtitle { font-size: 14px; color: var(--muted); }

.section { display: flex; flex-direction: column; gap: 18px; }
.section-title {
  font-size: 16px; font-weight: 700; color: var(--text);
  display: flex; align-items: center; gap: 10px; flex-wrap: wrap;
}
.section-badge {
  font-size: 10px; font-weight: 700; color: var(--accent);
  background: color-mix(in srgb, var(--accent) 12%, transparent);
  border: 1px solid var(--accent);
  border-radius: 4px; padding: 2px 7px; letter-spacing: 0.05em;
}
.section-desc { font-size: 13px; color: var(--muted); line-height: 1.6; max-width: 720px; }

.eq-row { display: flex; gap: 12px; flex-wrap: wrap; }
.eq-row > * { flex: 1; min-width: 220px; }
.eq-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(240px, 1fr)); gap: 12px; }

.slider-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; max-width: 620px; }

.chart-row { display: flex; gap: 24px; align-items: flex-start; flex-wrap: wrap; }

.chart-panel {
  background: var(--card); border: 1px solid var(--border);
  border-radius: var(--radius-lg); padding: 14px;
  display: flex; flex-direction: column; gap: 8px;
}
.chart-title { font-size: 11px; color: var(--muted); font-weight: 600; letter-spacing: 0.04em; }
.chart-note { font-size: 12px; color: var(--dim); line-height: 1.5; margin: 0; max-width: 480px; }

.ts-legend { display: flex; gap: 16px; flex-wrap: wrap; }
.leg-item {
  display: flex; align-items: center; gap: 6px;
  font-size: 11px; color: var(--muted);
}
.leg-line { width: 16px; height: 2.5px; border-radius: 1px; flex-shrink: 0; }
.leg-dash {
  width: 16px; height: 0; border-top: 2px dashed var(--muted);
  opacity: 0.6; flex-shrink: 0;
}

.crosslink-card {
  background: var(--card); border: 1px solid var(--border);
  border-left: 3px solid var(--cyan); border-radius: var(--radius);
  padding: 14px 18px; display: flex; flex-direction: column; gap: 8px;
}
.crosslink-header { display: flex; align-items: center; gap: 8px; }
.crosslink-icon { font-size: 16px; color: var(--cyan); }
.crosslink-label { font-size: 13px; font-weight: 700; color: var(--cyan); }
.crosslink-body { font-size: 13px; color: var(--muted); line-height: 1.6; margin: 0; }
.crosslink-badges { display: flex; gap: 8px; flex-wrap: wrap; }
.xlink-badge {
  font-size: 11px; padding: 2px 9px;
  background: color-mix(in srgb, var(--cyan) 12%, transparent);
  border: 1px solid var(--cyan); border-radius: 20px; color: var(--cyan);
}

.mono { font-family: var(--font-mono); }
.stats-col { display: flex; flex-direction: column; gap: 10px; min-width: 180px; }
.stat-card { background: var(--card); border: 1px solid var(--border); border-radius: var(--radius); padding: 10px 14px; display: flex; flex-direction: column; gap: 4px; }
.stat-label { font-size: 11px; color: var(--muted); }
.stat-val { font-size: 18px; font-weight: 700; color: var(--text); font-family: var(--font-mono); }
.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; margin-top: 12px; }
</style>