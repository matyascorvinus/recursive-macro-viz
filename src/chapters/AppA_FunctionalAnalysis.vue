<script setup lang="ts">
/**
 * Appendix A: Functional Analysis
 * Visualizations:
 *   1. Contraction Mapping Animation — cobweb diagram for f(x) = cos(x)
 *   2. Blackwell Conditions — Bellman operator contraction demonstration
 */

import { ref, computed, watch, onUnmounted } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import StepAnimator from '@/components/StepAnimator.vue'
import ConvergenceMonitor from '@/components/ConvergenceMonitor.vue'
import { useAnimation } from '@/composables/useAnimation'
import { colors } from '@/theme/anthropic'
import { renderMath, fmt } from '@/composables/useMath'
import PlotXY, { type PlotSeries, type PlotMarker } from '@/components/PlotXY.vue'
import WorkedExample, { type ExampleStep } from '@/components/WorkedExample.vue'
import ExerciseCard from '@/components/ExerciseCard.vue'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'

// ── Catalog equations — Appendix A ──────────────────────────
const eqContraction = 'd[f(x), f(y)] \\leq k\\, d(x,y) \\quad \\text{for all } x,y \\in X,\\; 0 \\leq k < 1'
const eqCauchy = 'd(x_n, x_m) \\leq \\frac{k^m}{1-k}\\, d(x_1, x)'
const eqBellmanDP = 'v(x) = \\max_{u \\in \\mathbb{R}^k}\\{r(x,u) + \\beta v(x\')\\},\\quad x\' \\leq g(x,u),\\quad 0 < \\beta < 1'
const eqBlackwell = '(\\text{Blackwell}) \\;\\begin{cases} v \\leq w \\Rightarrow Tv \\leq Tw & \\text{(monotone)} \\\\ T(v+c) = Tv + \\beta c & \\text{(discounts)} \\end{cases}'
const eqPolicyImprove = 'v_{\\bar{\\mu}}(x) \\geq v_{\\mu}(x) \\quad \\forall x \\in X \\quad \\text{after one improvement step}'

// ── SVG dimensions ──────────────────────────────────────────
const W = 480, H = 300
const m = { t: 16, r: 20, b: 40, l: 52 }
const iW = W - m.l - m.r
const iH = H - m.t - m.b

// ════════════════════════════════════════════════════════════
// VISUALIZATION 1: Contraction Mapping Animation
// ════════════════════════════════════════════════════════════

const FIXED_POINT = 0.7390851332151607 // cos(x*) = x*

const x0 = ref(2.5) // starting point

// Iteration state
const cobwebPoints = ref<{ x: number; y: number }[]>([])
const iterDistances = ref<number[]>([])
const ghostTrails = ref<{ x: number; y: number }[][]>([])

function resetContraction() {
  cobwebPoints.value = [{ x: x0.value, y: 0 }]
  iterDistances.value = []
  ghostTrails.value = []
}

resetContraction()

watch(x0, () => {
  animCM.reset()
  resetContraction()
})

const animCM = useAnimation({
  maxIter: 40,
  frameMs: 300,
  onStep: (_iter) => {
    const pts = cobwebPoints.value
    const last = pts[pts.length - 1]
    const xn = last.x
    const yn = Math.cos(xn)

    // vertical to curve
    const newPts = [...pts, { x: xn, y: yn }]
    // horizontal to 45-degree line
    newPts.push({ x: yn, y: yn })

    cobwebPoints.value = newPts

    const dist = Math.abs(yn - FIXED_POINT)
    iterDistances.value = [...iterDistances.value, dist]

    // Save ghost trail (previous iterate positions)
    ghostTrails.value = [...ghostTrails.value.slice(-7), [{ x: xn, y: yn }]]

    return dist > 1e-8
  },
})

onUnmounted(() => {
  animCM.reset()
  animBW.reset()
})

// Scales for contraction mapping chart
const cmXDomain = [0, Math.PI] as const
const cmYDomain = [-0.2, 1.2] as const

const cmXSc = computed(() =>
  d3.scaleLinear().domain([cmXDomain[0], cmXDomain[1]]).range([0, iW])
)
const cmYSc = computed(() =>
  d3.scaleLinear().domain([cmYDomain[0], cmYDomain[1]]).range([iH, 0])
)

// f(x) = cos(x) curve
const cosPath = computed(() => {
  const n = 200
  const pts: [number, number][] = []
  for (let i = 0; i <= n; i++) {
    const xv = cmXDomain[0] + (i / n) * (cmXDomain[1] - cmXDomain[0])
    pts.push([xv, Math.cos(xv)])
  }
  const line = d3.line<[number, number]>()
    .x(d => cmXSc.value(d[0]))
    .y(d => cmYSc.value(d[1]))
  return line(pts) ?? ''
})

// y = x line
const diagPath = computed(() => {
  const lo = Math.max(cmXDomain[0], cmYDomain[0])
  const hi = Math.min(cmXDomain[1], cmYDomain[1])
  return `M${cmXSc.value(lo)},${cmYSc.value(lo)} L${cmXSc.value(hi)},${cmYSc.value(hi)}`
})

// Cobweb path
const cobwebPath = computed(() => {
  const pts = cobwebPoints.value
  if (pts.length < 2) return ''
  return pts.map((p, i) => {
    const cmd = i === 0 ? 'M' : 'L'
    return `${cmd}${cmXSc.value(p.x)},${cmYSc.value(p.y)}`
  }).join(' ')
})

// Ghost trail circles
const ghostCircles = computed(() =>
  ghostTrails.value.map((trail, i) => ({
    cx: cmXSc.value(trail[0].x),
    cy: cmYSc.value(trail[0].y),
    opacity: 0.1 + (i / ghostTrails.value.length) * 0.3,
  }))
)

const cmXTicks = computed(() => cmXSc.value.ticks(5))
const cmYTicks = computed(() => cmYSc.value.ticks(5))

// Current iterate position
const currentIterate = computed(() => {
  const pts = cobwebPoints.value
  if (pts.length < 2) return null
  const last = pts[pts.length - 1]
  return { x: last.x, y: last.y }
})

// Convergence rate display
const convergenceRate = computed(() => {
  const d = iterDistances.value
  if (d.length < 2) return null
  return d[d.length - 1] / d[d.length - 2]
})

// ════════════════════════════════════════════════════════════
// VISUALIZATION 2: Blackwell Conditions
// ════════════════════════════════════════════════════════════

const betaBW = ref(0.90)
const alphaBW = 0.36 // capital share (fixed for simplicity)
const kGridN = 60
const kMinBW = 0.1
const kMaxBW = 4.0

function linspace(lo: number, hi: number, n: number): number[] {
  return Array.from({ length: n }, (_, i) => lo + (i / (n - 1)) * (hi - lo))
}

const kGrid = computed(() => linspace(kMinBW, kMaxBW, kGridN))

// Two initial value functions: v(k) = 0 ("low"), w(k) = ln(k) * 5 ("high")
// v <= w everywhere on our grid since ln(k)*5 > 0 for k > 1, and we clamp
function initV(): number[] {
  return new Array(kGridN).fill(0)
}

function initW(): number[] {
  return kGrid.value.map(k => 5 * Math.log(k))
}

// Bellman operator: Tv(k) = max_{k'} { ln(k^alpha - k') + beta * v(k') }
function applyBellman(V: number[], grid: number[], beta: number): number[] {
  const n = grid.length
  const newV = new Array(n)
  for (let i = 0; i < n; i++) {
    let bestVal = -Infinity
    const output = Math.pow(grid[i], alphaBW)
    for (let j = 0; j < n; j++) {
      const c = output - grid[j]
      if (c <= 1e-10) continue
      const val = Math.log(c) + beta * V[j]
      if (val > bestVal) bestVal = val
    }
    newV[i] = isFinite(bestVal) ? bestVal : V[i]
  }
  return newV
}

// State for Blackwell visualization
const vBW = ref<number[]>(initV())
const wBW = ref<number[]>(initW())
const gapHistory = ref<number[]>([])
const boundHistory = ref<number[]>([])

function resetBlackwell() {
  vBW.value = initV()
  wBW.value = initW()
  gapHistory.value = []
  boundHistory.value = []
}

watch(betaBW, () => {
  animBW.reset()
  resetBlackwell()
})

const animBW = useAnimation({
  maxIter: 60,
  frameMs: 200,
  onStep: (_iter) => {
    const g = kGrid.value
    const b = betaBW.value
    const newV = applyBellman(vBW.value, g, b)
    const newW = applyBellman(wBW.value, g, b)

    // Compute sup norm gap
    const gap = Math.max(...newV.map((v, i) => Math.abs(v - newW[i])))
    const prevGap = gapHistory.value.length > 0
      ? gapHistory.value[gapHistory.value.length - 1]
      : Math.max(...vBW.value.map((v, i) => Math.abs(v - wBW.value[i])))

    gapHistory.value = [...gapHistory.value, gap]
    boundHistory.value = [...boundHistory.value, b * prevGap]

    vBW.value = newV
    wBW.value = newW

    return gap > 1e-6
  },
})

// Scales for Blackwell chart
const bwXSc = computed(() =>
  d3.scaleLinear().domain([kMinBW, kMaxBW]).range([0, iW])
)

const bwYSc = computed(() => {
  const allVals = [...vBW.value, ...wBW.value].filter(isFinite)
  const [lo, hi] = d3.extent(allVals) as [number, number]
  const pad = Math.max(Math.abs(hi - lo) * 0.05, 0.5)
  return d3.scaleLinear().domain([lo - pad, hi + pad]).range([iH, 0]).nice()
})

function makePathBW(vals: number[]): string {
  const line = d3.line<number>()
    .x((_, i) => bwXSc.value(kGrid.value[i]))
    .y(v => bwYSc.value(v))
    .defined(v => isFinite(v))
    .curve(d3.curveBasis)
  return line(vals) ?? ''
}

const vPathBW = computed(() => makePathBW(vBW.value))
const wPathBW = computed(() => makePathBW(wBW.value))

const bwXTicks = computed(() => bwXSc.value.ticks(5))
const bwYTicks = computed(() => bwYSc.value.ticks(5))

// Gap fill region between v and w
const gapFillPath = computed(() => {
  const g = kGrid.value
  const v = vBW.value
  const w = wBW.value
  if (v.length === 0) return ''
  const top = g.map((k, i) => `${i === 0 ? 'M' : 'L'}${bwXSc.value(k)},${bwYSc.value(Math.max(v[i], w[i]))}`)
  const bot = g.slice().reverse().map((k, i) => {
    const idx = g.length - 1 - i
    return `L${bwXSc.value(k)},${bwYSc.value(Math.min(v[idx], w[idx]))}`
  })
  return top.join(' ') + ' ' + bot.join(' ') + ' Z'
})

// Current gap value
const currentGap = computed(() => {
  if (vBW.value.length === 0) return 0
  return Math.max(...vBW.value.map((v, i) => Math.abs(v - wBW.value[i])))
})

// Gap chart scales
const gapChartW = 400, gapChartH = 140
const gapM = { t: 10, r: 16, b: 30, l: 50 }
const gapIW = gapChartW - gapM.l - gapM.r
const gapIH = gapChartH - gapM.t - gapM.b

const gapXSc = computed(() =>
  d3.scaleLinear().domain([0, Math.max(gapHistory.value.length - 1, 1)]).range([0, gapIW])
)

const gapYSc = computed(() => {
  const allVals = [...gapHistory.value, ...boundHistory.value].filter(v => isFinite(v) && v > 0)
  if (allVals.length === 0) return d3.scaleLog().domain([0.001, 10]).range([gapIH, 0])
  const [lo, hi] = d3.extent(allVals) as [number, number]
  return d3.scaleLog().domain([Math.max(lo * 0.5, 1e-8), hi * 2]).range([gapIH, 0])
})

const gapLinePath = computed(() => {
  const line = d3.line<number>()
    .x((_, i) => gapXSc.value(i))
    .y(v => gapYSc.value(Math.max(v, 1e-10)))
    .defined(v => isFinite(v) && v > 0)
  return line(gapHistory.value) ?? ''
})

const boundLinePath = computed(() => {
  const line = d3.line<number>()
    .x((_, i) => gapXSc.value(i))
    .y(v => gapYSc.value(Math.max(v, 1e-10)))
    .defined(v => isFinite(v) && v > 0)
  return line(boundHistory.value) ?? ''
})

// Equation strings for display
const eqCobweb = 'x_{n+1} = \\cos(x_n) \\;\\longrightarrow\\; x^* \\approx 0.7391'
const eqBlackwellGap = '\\|Tv - Tw\\|_{\\sup} \\leq \\beta \\|v - w\\|_{\\sup}'

// ═══════════════════════════════════════════════════════════════
// SECTION 3: POLICY IMPROVEMENT ALGORITHM (§A.2.1)
// Growth model with log utility and full depreciation on a capital grid:
//   T_μ(v)(k) = ln(k^α − μ(k)) + β v(μ(k));  v_μ = lim T_μ^n(v_0);  μ̄ = argmax (greedy w.r.t. v_μ).
// Compared with value iteration v_{n+1} = T v_n from v_0 = 0. α is the same as in Section 2.
// ═══════════════════════════════════════════════════════════════

const piBeta = ref(0.9)
const piS0 = ref(0.1)
const PI_N = 60
const PI_KMIN = 0.04, PI_KMAX = 0.4
const piGrid = linspace(PI_KMIN, PI_KMAX, PI_N)
const piCons = piGrid.map(k => piGrid.map(kp => Math.pow(k, alphaBW) - kp))

const piResult = computed(() => {
  const beta = piBeta.value, N = PI_N
  const R = piCons.map(row => row.map(c => (c > 1e-12 ? Math.log(c) : -Infinity)))
  const supDiff = (a: number[], b: number[]) => { let d = 0; for (let i = 0; i < N; i++) d = Math.max(d, Math.abs(a[i] - b[i])); return d }
  // initial policy: save the fraction s0 of output, rounded down to the grid and kept feasible
  let mu = piGrid.map((k, i) => {
    const target = piS0.value * Math.pow(k, alphaBW)
    let j = 0
    for (let jj = 0; jj < N; jj++) if (piGrid[jj] <= target) j = jj
    while (j > 0 && !Number.isFinite(R[i][j])) j--
    return j
  })
  const evaluate = (pol: number[]) => {
    let v = new Array(N).fill(0)
    for (let it = 0; it < 20000; it++) {
      const nv = v.map((_, i) => R[i][pol[i]] + beta * v[pol[i]])
      const d = supDiff(nv, v)
      v = nv
      if (d < 1e-11) break
    }
    return v
  }
  const improve = (v: number[]) => v.map((_, i) => {
    let best = 0, bv = -Infinity
    for (let j = 0; j < N; j++) { const x = R[i][j] + beta * v[j]; if (x > bv) { bv = x; best = j } }
    return best
  })
  const values: number[][] = []
  const policies: number[][] = [mu]
  for (let it = 0; it < 40; it++) {
    const v = evaluate(mu)
    values.push(v)
    const nm = improve(v)
    if (nm.every((j, i) => j === mu[i])) break
    mu = nm
    policies.push(mu)
  }
  const vStar = values[values.length - 1]
  const piErr = values.map(v => supDiff(v, vStar))
  // value iteration from v_0 = 0
  let v = new Array(N).fill(0)
  const vfiErr = [supDiff(v, vStar)]
  let vfiIters = 0
  while (vfiIters < 1000) {
    v = improve(v).map((j, i) => R[i][j] + beta * v[j])
    vfiIters++
    const e = supDiff(v, vStar)
    vfiErr.push(e)
    if (e < 1e-6) break
  }
  // closed form with continuous k: v(k) = E + F ln k, F = α/(1−αβ)
  const a = alphaBW
  const F = a / (1 - a * beta)
  const E = (Math.log(1 - a * beta) + (a * beta / (1 - a * beta)) * Math.log(a * beta)) / (1 - beta)
  const analytic = piGrid.map(k => E + F * Math.log(k))
  return { values, policies, piErr, vfiErr, vfiIters, piIters: values.length, gridErr: supDiff(analytic, vStar), analytic }
})

const piValueSeries = computed((): PlotSeries[] => {
  const r = piResult.value
  const n = r.values.length
  const palette = [colors.magenta, colors.blue, colors.cyan, colors.green, colors.yellow]
  const out: PlotSeries[] = []
  const show = Array.from(new Set([0, 1, 2, 3, n - 1])).filter(j => j < n)
  show.forEach((j, idx) => {
    out.push({
      name: j === n - 1 ? `v_μ${j} = v* (grid)` : `v_μ${j}`,
      points: piGrid.map((k, i): [number, number] => [k, r.values[j][i]]),
      color: j === n - 1 ? colors.accent : palette[idx % palette.length],
      width: j === n - 1 ? 2.6 : 1.6,
    })
  })
  out.push({ name: 'closed form E + F ln k', points: piGrid.map((k, i): [number, number] => [k, r.analytic[i]]), color: colors.text, dashed: true, width: 1 })
  return out
})
const piValueDomain = computed((): [number, number] => {
  const all = piResult.value.values.flat().concat(piResult.value.analytic)
  const lo = Math.min(...all), hi = Math.max(...all)
  return [lo - 0.6 * (hi - lo), hi + 0.05 * (hi - lo)]
})
const piErrSeries = computed((): PlotSeries[] => {
  const r = piResult.value
  const vfi = r.vfiErr.slice(0, 121).map((e, i): [number, number] => [i, e > 0 ? e : NaN])
  const pi = r.piErr.map((e, i): [number, number] => [i, e > 1e-9 ? e : NaN])
  return [
    { name: 'value iteration ‖v_n − v*‖', points: vfi, color: colors.cyan },
    { name: 'policy iteration ‖v_μj − v*‖', points: pi, color: colors.accent, width: 2.4 },
    { points: pi, color: colors.accent, kind: 'scatter', r: 3.5 },
  ]
})
const piErrMarkers = computed((): PlotMarker[] => {
  const r = piResult.value
  return [{ x: r.piIters - 1, y: 1e-6, label: 'exact', color: colors.accent, r: 4 }]
})

function sciTex(x: number): string {
  if (x === 0) return '0'
  const e = Math.floor(Math.log10(Math.abs(x)))
  return `${fmt(x / Math.pow(10, e), 2)}\\times 10^{${e}}`
}

// ── Worked example 1: the a-priori error bound (†) for f(x) = cos x on X = [0, 1]
const cbX0 = ref(0.2)
const cbTolExp = ref(4)
const cbSteps = computed((): ExampleStep[] => {
  const x0 = cbX0.value, tol = Math.pow(10, -cbTolExp.value)
  const k = Math.sin(1)
  const x1 = Math.cos(x0)
  const d1 = Math.abs(x1 - x0)
  const nNeed = d1 > 0 ? Math.max(0, Math.ceil(Math.log(tol * (1 - k) / d1) / Math.log(k))) : 0
  let x = x0
  for (let i = 0; i < nNeed; i++) x = Math.cos(x)
  const actual = Math.abs(x - FIXED_POINT)
  let nActual = 0, y = x0
  while (Math.abs(y - FIXED_POINT) > tol && nActual < 500) { y = Math.cos(y); nActual++ }
  return [
    { title: 'Contraction modulus', text: '$\\cos$ maps $[0,1]$ into $[\\cos 1, 1] \\subset [0,1]$, and by the mean value theorem $|\\cos x - \\cos y| \\le \\max_{[0,1]}|\\sin|\\cdot|x-y|$:', latex: `k = \\sin 1 = ${fmt(k, 4)} < 1` },
    { title: 'First step', latex: `x_1 = \\cos(${fmt(x0, 2)}) = ${fmt(x1, 4)}, \\qquad d(x_1, x_0) = ${fmt(d1, 4)}` },
    { title: 'A-priori bound (†)', text: 'Letting $n \\to \\infty$ in $d(x_n, x_m) \\le \\frac{k^m}{1-k}d(x_1, x_0)$ bounds the distance of the $m$-th iterate from the fixed point:', latex: `d(x_m, x^*) \\le \\frac{${fmt(k, 4)}^{m}}{${fmt(1 - k, 4)}}\\times ${fmt(d1, 4)}` },
    { title: 'Iterations needed', text: `Solve $\\frac{k^m}{1-k}d(x_1,x_0) \\le 10^{-${cbTolExp.value}}$ for $m$:`, latex: `m \\ge \\frac{\\ln\\!\\left(10^{-${cbTolExp.value}}\\,(1-k)/d(x_1,x_0)\\right)}{\\ln k} \\;\\Rightarrow\\; m = ${nNeed}`, result: `m = ${nNeed}` },
    { title: 'How conservative is it?', text: `After ${nNeed} iterations the actual error is $|x_{${nNeed}} - x^*| = ${sciTex(actual)}$; the tolerance is first reached after only **${nActual}** iterations. Near $x^* = 0.7391$ the local rate is $|\\sin x^*| = 0.6736$, well below the global modulus $\\sin 1$.` },
  ]
})

// ── Worked example 2: one policy-improvement step by hand (two states, deterministic)
// States G, B. G: harvest r = 3 → B, wait r = 1 → G. B: harvest r = 1 → B, wait r = 0 → G.
const tsBeta = ref(0.8)
type TsAction = 'harvest' | 'wait'
const TS: Record<'G' | 'B', Record<TsAction, { r: number; next: 'G' | 'B' }>> = {
  G: { harvest: { r: 3, next: 'B' }, wait: { r: 1, next: 'G' } },
  B: { harvest: { r: 1, next: 'B' }, wait: { r: 0, next: 'G' } },
}
function tsEvaluate(pol: Record<'G' | 'B', TsAction>, beta: number) {
  // v = r + β P v, 2×2 linear system
  const rG = TS.G[pol.G].r, rB = TS.B[pol.B].r
  const nG = TS.G[pol.G].next, nB = TS.B[pol.B].next
  const a11 = 1 - (nG === 'G' ? beta : 0), a12 = -(nG === 'B' ? beta : 0)
  const a21 = -(nB === 'G' ? beta : 0), a22 = 1 - (nB === 'B' ? beta : 0)
  const det = a11 * a22 - a12 * a21
  return { G: (rG * a22 - a12 * rB) / det, B: (a11 * rB - a21 * rG) / det }
}
const tsSteps = computed((): ExampleStep[] => {
  const b = tsBeta.value
  const mu0: Record<'G' | 'B', TsAction> = { G: 'harvest', B: 'harvest' }
  const v0 = tsEvaluate(mu0, b)
  const q = (s: 'G' | 'B', a: TsAction, v: { G: number; B: number }) => TS[s][a].r + b * v[TS[s][a].next]
  const gH = q('G', 'harvest', v0), gW = q('G', 'wait', v0), bH = q('B', 'harvest', v0), bW = q('B', 'wait', v0)
  const mu1: Record<'G' | 'B', TsAction> = { G: gH >= gW ? 'harvest' : 'wait', B: bH >= bW ? 'harvest' : 'wait' }
  const changed = mu1.G !== mu0.G || mu1.B !== mu0.B
  const v1 = tsEvaluate(mu1, b)
  const steps: ExampleStep[] = [
    { title: 'Evaluate μ₀ = “always harvest”', text: 'Policy evaluation solves $v_{\\mu} = T_{\\mu}(v_{\\mu})$. In $B$ harvesting keeps the state at $B$; in $G$ it moves the state to $B$:', latex: `v_{\\mu_0}(B) = \\frac{1}{1-\\beta} = ${fmt(v0.B, 4)}, \\qquad v_{\\mu_0}(G) = 3 + \\beta\\, v_{\\mu_0}(B) = ${fmt(v0.G, 4)}` },
    { title: 'Improve in state G', text: 'Compute $T(v_{\\mu_0})(G)$ by comparing both actions with continuation values $v_{\\mu_0}$:', latex: `\\underbrace{3 + \\beta v_{\\mu_0}(B)}_{\\text{harvest}} = ${fmt(gH, 4)} \\quad\\text{vs}\\quad \\underbrace{1 + \\beta v_{\\mu_0}(G)}_{\\text{wait}} = ${fmt(gW, 4)}` },
    { title: 'Improve in state B', latex: `\\underbrace{1 + \\beta v_{\\mu_0}(B)}_{\\text{harvest}} = ${fmt(bH, 4)} \\quad\\text{vs}\\quad \\underbrace{0 + \\beta v_{\\mu_0}(G)}_{\\text{wait}} = ${fmt(bW, 4)}`, result: `\\bar\\mu = (G: \\text{${mu1.G}},\\; B: \\text{${mu1.B}})` },
  ]
  if (!changed) {
    steps.push({ title: 'Already optimal', text: `With $\\beta = ${fmt(b, 2)} \\le 0.5$ harvesting in $B$ is still the better action, so $\\bar\\mu = \\mu_0$: $T_{\\bar\\mu}(v_{\\mu_0}) = T(v_{\\mu_0}) = v_{\\mu_0}$ and $v_{\\mu_0}$ is the fixed point of $T$.` })
    return steps
  }
  steps.push(
    { title: 'Evaluate the new policy', text: 'Under $\\bar\\mu$ the state cycles $G \\to B \\to G$, so $v(G) = 3 + \\beta v(B)$ and $v(B) = \\beta v(G)$:', latex: `v_{\\bar\\mu}(G) = \\frac{3}{1-\\beta^2} = ${fmt(v1.G, 4)} \\ge ${fmt(v0.G, 4)}, \\qquad v_{\\bar\\mu}(B) = \\frac{3\\beta}{1-\\beta^2} = ${fmt(v1.B, 4)} \\ge ${fmt(v0.B, 4)}`, result: `v_{\\bar\\mu} \\ge v_{\\mu_0}` },
    { title: 'Check for a further improvement', text: `Repeating the comparison with $v_{\\bar\\mu}$: in $G$, harvest gives $${fmt(q('G', 'harvest', v1), 4)}$ vs wait $${fmt(q('G', 'wait', v1), 4)}$; in $B$, harvest gives $${fmt(q('B', 'harvest', v1), 4)}$ vs wait $${fmt(q('B', 'wait', v1), 4)}$. The greedy policy does not change, so $v_{\\bar\\mu} = T(v_{\\bar\\mu})$ and the algorithm has converged after one improvement.` },
  )
  return steps
})
</script>

<template>
  <div class="chapter-page">
    <header class="ch-header">
      <div class="ch-num mono">Appendix A</div>
      <h1 class="ch-title">Functional Analysis</h1>
      <p class="ch-subtitle">Banach spaces, contraction mappings, Blackwell conditions</p>
    </header>

    <ChapterIntro
      overview="Appendix A provides the mathematical foundations for the contraction mapping theorem and its applications. Metric spaces, Banach spaces, and the Blackwell sufficient conditions are the tools that guarantee existence and uniqueness of value functions throughout the book. This appendix makes the existence proofs in Chapter 3 rigorous."
      :keyIdeas="[
        'A metric space (S, d) is complete if every Cauchy sequence converges. The space of bounded continuous functions C(X) with the sup-norm is a complete metric space (Banach space) — the setting where Bellman operators live.',
        'The contraction mapping theorem: if T: S → S satisfies d(Tx, Ty) ≤ β·d(x,y) for some β < 1, then T has a unique fixed point x* = Tx*, and iterating from any x₀ converges: T^n x₀ → x*. The key step in proving value function convergence.',
        'Blackwell\'s sufficient conditions for a contraction: (1) monotonicity — if f ≤ g then Tf ≤ Tg; (2) discounting — T(f + a) ≤ Tf + βa. Together, these imply ||Tf - Tg|| ≤ β||f - g||. Easy to verify for the Bellman operator.',
        'The theorem of the maximum: if the constraint correspondence Γ(x) is continuous and the objective F is continuous, the value function V(x) = max_{y∈Γ(x)} F(x,y) is continuous, and the policy correspondence is upper hemicontinuous. This ensures value function iteration preserves continuity.',
      ]"
    />

    <!-- Key Equations section -->
    <section class="section">
      <h2 class="cs-title" style="text-align:left; margin-bottom: 8px;">Key Equations</h2>
      <p class="cs-desc" style="text-align:left; margin-bottom: 12px;">
        The mathematical foundations used throughout the textbook: fixed-point theory,
        Bellman operators, and the policy improvement algorithm.
      </p>

      <div class="eq-grid">
        <EquationCard
          label="Contraction mapping definition"
          :latex="eqContraction"
          tag="Def. A.1.7"
          color="cyan"
          description="A map f on a metric space is a contraction if it shrinks distances uniformly by factor k < 1. By the Banach fixed-point theorem, f has a unique fixed point."
          purpose="Defines a contraction: a map T that strictly reduces distances by a factor β < 1 — the mathematical foundation for convergence of VFI."
          intuition="The key property: repeated application of T brings any two points closer together. In DP, T is the Bellman operator and x represents value functions. The contraction property guarantees that VFI converges from any initial guess — the starting point doesn't matter."
          notation="T — operator (e.g. Bellman operator); d(·,·) — metric; β ∈ (0,1) — contraction modulus; x,y — elements of metric space S"
        />
        <EquationCard
          label="Banach fixed-point estimate"
          :latex="eqCauchy"
          tag="Banach"
          color="yellow"
          description="Cauchy convergence bound: iterates x_n = f^n(x) converge geometrically; the gap shrinks at rate k^m as m grows."
          purpose="Gives a computable bound on how far the current iterate T^n x₀ is from the fixed point x*."
          intuition="This error bound is extremely useful in practice: it tells you how many VFI iterations to run before the approximation error is below tolerance. Since β < 1, the error shrinks geometrically — doubling iterations halves the log of the error."
          notation="T^n x₀ — n-th iterate of T starting at x₀; x* — fixed point; β — contraction modulus; d(T x₀, x₀) — distance moved in first iteration"
        />
        <EquationCard
          label="Discounted DP Bellman equation (A.2.1)"
          :latex="eqBellmanDP"
          tag="A.2.1"
          color="green"
          description="The Bellman operator T is a contraction on the space of bounded continuous functions when β ∈ (0,1) — Blackwell's conditions are sufficient."
          purpose="The standard Bellman equation for discounted dynamic programming — the fixed-point equation that value function iteration solves."
          intuition="Bellman's principle of optimality: whatever the current state and action, the remaining decisions must be optimal from the next state onward. This principle converts the infinite sequence problem into a single functional equation, enabling recursive solution methods."
          notation="V*(x) — optimal value function; F(x,a) — stage return; β — discount factor; T(x,a) — state transition; Γ(x) — feasible action set"
        />
        <EquationCard
          label="Blackwell's sufficient conditions"
          :latex="eqBlackwell"
          tag="Blackwell"
          color="magenta"
          description="Monotonicity + discounting implies T is a contraction with modulus β. Used to establish existence and uniqueness of the value function."
          purpose="Two easy-to-check conditions (monotonicity + discounting) that together guarantee the Bellman operator is a contraction."
          intuition="Blackwell's theorem is the practical workhorse: instead of verifying the contraction property directly (which requires bounding all distances), just check these two conditions. Monotonicity holds if higher value functions map to higher images; discounting holds because of the β < 1 multiplier."
          notation="T — Bellman operator; f,g — bounded functions with f ≤ g; β ∈ (0,1) — discount factor; a ≥ 0 — constant shift"
        />
        <EquationCard
          label="Policy improvement theorem"
          :latex="eqPolicyImprove"
          tag="Pol. impr."
          description="The policy improvement algorithm produces a weakly better policy at every step; convergence to v* follows from the contraction property of T_mu."
          purpose="States that replacing the current policy with its greedy improvement always (weakly) increases value — the foundation of policy iteration."
          intuition="If you greedily maximize V^π today (taking V^π as given), the resulting policy π' satisfies V^{π'} ≥ V^π everywhere. Repeating this process converges to V* faster than VFI — typically in far fewer iterations since each iteration solves a linear system rather than a max."
          notation="V^π — value of policy π; T^π — policy evaluation operator; T — Bellman operator; π' — greedy improvement of π"
        />
      </div>
    </section>

    <!-- ══════════════════════════════════════════════════════ -->
    <!-- VISUALIZATION 1: Contraction Mapping Animation        -->
    <!-- ══════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">
        <span class="section-badge" style="background: var(--cyan);">1</span>
        Contraction Mapping Animation
      </h2>
      <p class="section-desc">
        Cobweb iteration of <span v-html="renderMath('f(x) = \\cos(x)', false)" />
        converging to its unique fixed point
        <span v-html="renderMath('x^* \\approx 0.7391', false)" />.
      </p>

      <EquationCard
        label="Cobweb iteration"
        :latex="eqCobweb"
        tag="A.1"
        color="cyan"
        description="Starting from any x0, the iterates x_{n+1} = cos(x_n) converge geometrically to the fixed point."
        purpose="Illustrates the contraction mapping theorem on the simplest possible operator: repeated application of f = cos from any starting point reaches the unique fixed point x* = cos(x*)."
        intuition="Because |cos'(x)| = |sin x| ≤ sin 1 ≈ 0.84 on [−1, 1], and cos maps every real number into [−1, 1], cos is a contraction after one step, so successive gaps shrink at least by that factor. Near x* the local rate is |sin x*| ≈ 0.67, and because cos' < 0 the iterates alternate sides of x*, which is why the cobweb spirals inward instead of staircasing. Moving the slider for x_0 changes only the first few steps, never the limit: that is uniqueness of the fixed point."
        notation="x_n — n-th iterate; x_{n+1} — next iterate; \cos — the mapping f applied each step; x^* — fixed point satisfying x^* = \cos x^*"
      />

      <!-- Parameters -->
      <div class="params-grid">
        <SliderControl
          v-model="x0"
          :min="0"
          :max="3.14"
          :step="0.01"
          label="x_0 \text{ (start)}"
          :decimals="2"
        />
      </div>

      <!-- Animator -->
      <StepAnimator
        :state="animCM.state.value"
        :iter="animCM.iter.value"
        :convergence="iterDistances.length > 0 ? iterDistances[iterDistances.length - 1] : null"
        :maxIter="40"
        @play="animCM.play"
        @pause="animCM.pause"
        @step="animCM.step"
        @reset="() => { animCM.reset(); resetContraction(); }"
      />

      <!-- Chart -->
      <div class="charts-row">
        <div class="chart-panel">
          <div class="chart-label">Cobweb Diagram</div>
          <svg :width="W" :height="H" class="chart-svg">
            <g :transform="`translate(${m.l},${m.t})`">
              <!-- Grid lines -->
              <line
                v-for="yt in cmYTicks" :key="'yg'+yt"
                :x1="0" :x2="iW" :y1="cmYSc(yt)" :y2="cmYSc(yt)"
                class="grid-line"
              />
              <line
                v-for="xt in cmXTicks" :key="'xg'+xt"
                :x1="cmXSc(xt)" :x2="cmXSc(xt)" :y1="0" :y2="iH"
                class="grid-line"
              />

              <!-- y = x (45-degree line) -->
              <path :d="diagPath" fill="none" :stroke="colors.dim" stroke-width="1" stroke-dasharray="4,3" />

              <!-- f(x) = cos(x) -->
              <path :d="cosPath" fill="none" :stroke="colors.cyan" stroke-width="2" />

              <!-- Ghost trail circles -->
              <circle
                v-for="(gc, gi) in ghostCircles" :key="'ghost'+gi"
                :cx="gc.cx" :cy="gc.cy" r="3"
                :fill="colors.cyan" :opacity="gc.opacity"
              />

              <!-- Cobweb path -->
              <path
                v-if="cobwebPath"
                :d="cobwebPath" fill="none" :stroke="colors.accent" stroke-width="1.5" opacity="0.8"
              />

              <!-- Fixed point marker -->
              <circle
                :cx="cmXSc(FIXED_POINT)" :cy="cmYSc(FIXED_POINT)"
                r="4" :fill="colors.yellow" stroke="none"
              />
              <text
                :x="cmXSc(FIXED_POINT) + 8" :y="cmYSc(FIXED_POINT) - 8"
                class="chart-annotation" :fill="colors.yellow"
              >x*</text>

              <!-- Current iterate -->
              <circle
                v-if="currentIterate"
                :cx="cmXSc(currentIterate.x)" :cy="cmYSc(currentIterate.y)"
                r="4" :fill="colors.accent" stroke="white" stroke-width="1"
              />

              <!-- Axes -->
              <line :x1="0" :x2="iW" :y1="iH" :y2="iH" :stroke="colors.dim" />
              <line :x1="0" :x2="0" :y1="0" :y2="iH" :stroke="colors.dim" />

              <!-- Tick labels -->
              <text
                v-for="xt in cmXTicks" :key="'xl'+xt"
                :x="cmXSc(xt)" :y="iH + 16"
                class="tick-label"
              >{{ xt.toFixed(1) }}</text>
              <text
                v-for="yt in cmYTicks" :key="'yl'+yt"
                :x="-8" :y="cmYSc(yt) + 4"
                class="tick-label" text-anchor="end"
              >{{ yt.toFixed(1) }}</text>

              <!-- Axis labels -->
              <text :x="iW / 2" :y="iH + 34" class="axis-label">x</text>
              <text :x="-34" :y="iH / 2" class="axis-label" transform-origin="center" :transform="`rotate(-90, -34, ${iH/2})`">f(x)</text>
            </g>
          </svg>
        </div>
      </div>

      <!-- Convergence monitor -->
      <div class="convergence-row">
        <ConvergenceMonitor
          :errors="iterDistances"
          :width="400"
          :height="120"
          label="|x_n - x*|"
        />
        <div class="iteration-insight" v-if="convergenceRate !== null">
          <span class="insight-label">Convergence rate:</span>
          <span v-html="renderMath(`\\frac{|x_{n+1} - x^*|}{|x_n - x^*|} \\approx ${convergenceRate.toFixed(4)}`, false)" />
          <br />
          <span class="insight-label text-muted" style="font-size: 11px;">
            (Compare to |f'(x*)| = |sin(x*)| ≈ 0.6736)
          </span>
        </div>
      </div>
    </section>

    <!-- ══════════════════════════════════════════════════════ -->
    <!-- VISUALIZATION 2: Blackwell Conditions                 -->
    <!-- ══════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">
        <span class="section-badge" style="background: var(--magenta);">2</span>
        Blackwell Conditions
      </h2>
      <p class="section-desc">
        Monotonicity + discounting implies the Bellman operator is a contraction.
        Watch two different initial value functions converge to the same fixed point.
      </p>

      <EquationCard
        label="Contraction bound"
        :latex="eqBlackwellGap"
        tag="Blackwell"
        color="magenta"
        description="The sup-norm gap between Tv and Tw shrinks by at least factor beta each iteration."
        purpose="States the conclusion of Blackwell's sufficient conditions (Theorem A.1.2): a monotone operator that discounts is a contraction of modulus β in the sup norm."
        intuition="Write c = ‖v − w‖, so v ≤ w + c pointwise. Monotonicity gives Tv ≤ T(w + c), and discounting gives T(w + c) = Tw + βc; swapping v and w yields the bound. Iterating, two arbitrary starting guesses end up within βⁿ‖v − w‖ of each other, so they converge to the same fixed point. Raising β toward 1 slows convergence sharply: the gap halves roughly every ln 2 / (1 − β) iterations, about 7 at β = 0.9 but about 69 at β = 0.99."
        notation="T — Bellman operator; v — first value function guess; w — second value function guess; \|\cdot\|_{\sup} — sup norm, the largest absolute gap over the state space; \beta — discount factor, the contraction modulus"
      />

      <!-- Parameters -->
      <div class="params-grid">
        <SliderControl
          v-model="betaBW"
          :min="0.50"
          :max="0.99"
          :step="0.01"
          label="\beta \text{ (discount)}"
        />
      </div>

      <!-- Animator -->
      <StepAnimator
        :state="animBW.state.value"
        :iter="animBW.iter.value"
        :convergence="currentGap"
        :maxIter="60"
        @play="animBW.play"
        @pause="animBW.pause"
        @step="animBW.step"
        @reset="() => { animBW.reset(); resetBlackwell(); }"
      />

      <!-- Value functions chart -->
      <div class="charts-row">
        <div class="chart-panel">
          <div class="chart-label">Value Functions: v (low start) vs w (high start)</div>
          <svg :width="W" :height="H" class="chart-svg">
            <g :transform="`translate(${m.l},${m.t})`">
              <!-- Grid lines -->
              <line
                v-for="yt in bwYTicks" :key="'byg'+yt"
                :x1="0" :x2="iW" :y1="bwYSc(yt)" :y2="bwYSc(yt)"
                class="grid-line"
              />
              <line
                v-for="xt in bwXTicks" :key="'bxg'+xt"
                :x1="bwXSc(xt)" :x2="bwXSc(xt)" :y1="0" :y2="iH"
                class="grid-line"
              />

              <!-- Gap fill between v and w -->
              <path
                v-if="gapFillPath"
                :d="gapFillPath"
                :fill="colors.magenta" opacity="0.1"
              />

              <!-- v (low) -->
              <path :d="vPathBW" fill="none" :stroke="colors.cyan" stroke-width="2" />
              <!-- w (high) -->
              <path :d="wPathBW" fill="none" :stroke="colors.yellow" stroke-width="2" />

              <!-- Axes -->
              <line :x1="0" :x2="iW" :y1="iH" :y2="iH" :stroke="colors.dim" />
              <line :x1="0" :x2="0" :y1="0" :y2="iH" :stroke="colors.dim" />

              <!-- Tick labels -->
              <text
                v-for="xt in bwXTicks" :key="'bxl'+xt"
                :x="bwXSc(xt)" :y="iH + 16"
                class="tick-label"
              >{{ xt.toFixed(1) }}</text>
              <text
                v-for="yt in bwYTicks" :key="'byl'+yt"
                :x="-8" :y="bwYSc(yt) + 4"
                class="tick-label" text-anchor="end"
              >{{ yt.toFixed(1) }}</text>

              <!-- Axis labels -->
              <text :x="iW / 2" :y="iH + 34" class="axis-label">k</text>
              <text :x="-34" :y="iH / 2" class="axis-label" :transform="`rotate(-90, -34, ${iH/2})`">v(k)</text>

              <!-- Legend -->
              <g :transform="`translate(${iW - 100}, 10)`">
                <line x1="0" x2="16" y1="0" y2="0" :stroke="colors.cyan" stroke-width="2" />
                <text x="20" y="4" class="chart-annotation" :fill="colors.cyan">v (low)</text>
                <line x1="0" x2="16" y1="16" y2="16" :stroke="colors.yellow" stroke-width="2" />
                <text x="20" y="20" class="chart-annotation" :fill="colors.yellow">w (high)</text>
              </g>
            </g>
          </svg>
        </div>
      </div>

      <!-- Gap convergence chart -->
      <div class="convergence-row">
        <div class="chart-panel">
          <div class="chart-label">Gap Contraction (log scale)</div>
          <svg :width="gapChartW" :height="gapChartH" class="chart-svg">
            <g :transform="`translate(${gapM.l},${gapM.t})`">
              <!-- Actual gap -->
              <path
                v-if="gapLinePath"
                :d="gapLinePath" fill="none" :stroke="colors.magenta" stroke-width="2"
              />
              <!-- beta * prev gap bound -->
              <path
                v-if="boundLinePath"
                :d="boundLinePath" fill="none" :stroke="colors.dim" stroke-width="1" stroke-dasharray="4,3"
              />

              <!-- Axes -->
              <line :x1="0" :x2="gapIW" :y1="gapIH" :y2="gapIH" :stroke="colors.dim" />
              <line :x1="0" :x2="0" :y1="0" :y2="gapIH" :stroke="colors.dim" />

              <text :x="gapIW / 2" :y="gapIH + 24" class="axis-label">iteration</text>
              <text :x="-36" :y="gapIH / 2" class="axis-label" :transform="`rotate(-90, -36, ${gapIH/2})`">gap</text>

              <!-- Legend -->
              <g :transform="`translate(${gapIW - 120}, 4)`">
                <line x1="0" x2="14" y1="0" y2="0" :stroke="colors.magenta" stroke-width="2" />
                <text x="18" y="4" class="chart-annotation" :fill="colors.magenta">||Tv-Tw||</text>
                <line x1="0" x2="14" y1="14" y2="14" :stroke="colors.dim" stroke-width="1" stroke-dasharray="4,3" />
                <text x="18" y="18" class="chart-annotation" :fill="colors.dim">β·prev</text>
              </g>
            </g>
          </svg>
        </div>

        <div class="iteration-insight">
          <span class="insight-label">Current gap:</span>
          <span class="text-accent">{{ currentGap.toFixed(6) }}</span>
          <br />
          <span class="insight-label">β = {{ betaBW.toFixed(2) }}</span>
          <span class="text-muted" style="font-size: 11px; margin-left: 8px;">
            (smaller β = faster contraction)
          </span>
        </div>
      </div>
    </section>

    <!-- ══════════════════════════════════════════════════════ -->
    <!-- SECTION 3: Policy improvement algorithm (§A.2.1)      -->
    <!-- ══════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">
        <span class="section-badge" style="background: var(--green);">3</span>
        Policy Improvement Algorithm <span class="new-pill">NEW</span>
      </h2>
      <p class="section-desc">
        §A.2.1 proves that evaluating a policy and then acting greedily with respect to its value never makes things worse:
        v<sub>μ̄</sub> ≥ v<sub>μ</sub>. Here the operator is the one from Section 2 (log utility, k′ = k<sup>α</sup> − c, α = 0.36),
        on a grid of {{ PI_N }} capital levels in [{{ PI_KMIN }}, {{ PI_KMAX }}]. The initial policy μ<sub>0</sub> saves a fixed
        fraction s<sub>0</sub> of output. Each policy is evaluated exactly by iterating T<sub>μ</sub> to its fixed point, and the
        next policy is the greedy one. The right panel compares the distance to the grid solution v* with plain value iteration
        started from v<sub>0</sub> = 0. The dashed line is the closed-form value function for continuous k.
      </p>
      <div class="eq-grid">
        <EquationCard :latex="'T_{\\mu}(v)(x) = r[x, \\mu(x)] + \\beta\\, v\\{g[x, \\mu(x)]\\}, \\qquad v_{\\mu} = \\lim_{n\\to\\infty} T_{\\mu}^{n}(v_0)'" label="Policy evaluation" tag="A.2.1" color="cyan"
          purpose="Defines the operator that values a fixed policy μ and computes that value as the limit of repeated application."
          intuition="With the decision rule fixed there is no maximization, so T_μ is linear in v. It is monotone and discounts by β, so by Blackwell it is a contraction and v_μ is its unique fixed point, whatever v_0 is."
          notation="T_\mu — policy-evaluation operator; r[x, \mu(x)] — one-period return under μ; g — law of motion; \beta — discount factor; v_\mu — value of following μ forever" />
        <EquationCard :latex="'T_{\\bar{\\mu}}(v_{\\mu}) = T(v_{\\mu}) \\ge T_{\\mu}(v_{\\mu}) = v_{\\mu} \\;\\Rightarrow\\; v_{\\bar{\\mu}} = \\lim_{n\\to\\infty} T_{\\bar{\\mu}}^{n}(v_{\\mu}) \\ge v_{\\mu}'" label="Policy improvement" tag="A.2.1" color="green"
          purpose="Shows that the greedy policy μ̄ with respect to v_μ is at least as good as μ in every state."
          intuition="One application of T_μ̄ to v_μ already weakly raises it, and since T_μ̄ is monotone each further application raises it again; the limit is v_μ̄. If μ̄ = μ, then v_μ = T(v_μ), so v_μ is the optimal value function. On a finite grid there are finitely many policies, so the algorithm stops after finitely many steps."
          notation="\mu — current policy; \bar\mu — greedy policy, the maximizer that attains T(v_μ); T — Bellman operator; v_\mu, v_{\bar\mu} — values of the two policies" />
      </div>
      <div class="params-grid">
        <SliderControl v-model="piBeta" :min="0.5" :max="0.95" :step="0.01" label="\beta" :decimals="2" />
        <SliderControl v-model="piS0" :min="0.02" :max="0.95" :step="0.01" label="s_0 \text{ (initial saving rate)}" :decimals="2" />
      </div>
      <div class="stat-row">
        <div class="iteration-insight"><span class="insight-label">Policy iterations:</span> <span class="text-accent">{{ piResult.piIters }}</span></div>
        <div class="iteration-insight"><span class="insight-label">Value iterations to 10⁻⁶:</span> <span :style="{ color: colors.cyan }">{{ piResult.vfiIters }}</span></div>
        <div class="iteration-insight"><span class="insight-label">‖v<sub>μ0</sub> − v*‖:</span> <span :style="{ color: colors.magenta }">{{ fmt(piResult.piErr[0], 4) }}</span></div>
        <div class="iteration-insight"><span class="insight-label">Grid vs closed form:</span> <span class="text-muted">{{ fmt(piResult.gridErr, 5) }}</span></div>
      </div>
      <div class="two-charts">
        <PlotXY :series="piValueSeries" x-label="capital k" y-label="value" title="Values of successive policies"
          legend="bottom-right" :x-domain="[PI_KMIN, PI_KMAX]" :y-domain="piValueDomain" />
        <PlotXY :series="piErrSeries" :markers="piErrMarkers" log-y x-label="iteration" y-label="sup-norm distance to v*"
          title="Policy iteration vs value iteration" legend="top-right" :x-domain="[0, Math.min(120, piResult.vfiErr.length - 1)]" :x-decimals="0" />
      </div>
    </section>

    <!-- ══ Worked examples ══════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Worked Examples</h2>
      <WorkedExample title="How many iterations does the contraction bound promise?" reference="§A.1"
        problem="Iterate $x_{n+1} = \cos x_n$ on $X = [0, 1]$ with the usual metric. Use the a-priori bound $(\dagger)$ from the proof of the contraction mapping theorem to find how many iterations guarantee $|x_m - x^*| \le 10^{-p}$, then compare with what actually happens."
        :steps="cbSteps"
        conclusion="The bound uses only $k$ and the first step, so it can be computed before iterating. It is valid but conservative, because it uses the worst-case modulus on the whole space; value-function iteration stopping rules based on $\beta$ are conservative for the same reason.">
        <SliderControl v-model="cbX0" :min="0" :max="1" :step="0.01" label="x_0" :decimals="2" />
        <SliderControl v-model="cbTolExp" :min="2" :max="10" :step="1" label="p" :decimals="0" />
      </WorkedExample>
      <WorkedExample title="One policy-improvement step by hand" reference="§A.2.1"
        problem="A deterministic problem has two states. In state $G$, “harvest” pays 3 and moves to $B$, while “wait” pays 1 and stays in $G$. In state $B$, “harvest” pays 1 and stays in $B$, while “wait” pays 0 and moves to $G$. Start from $\mu_0$ = always harvest, evaluate it, and apply one improvement step."
        :steps="tsSteps"
        conclusion="Policy evaluation is a linear problem; improvement is a one-step maximization. A patient planner ($\beta > 0.5$) gives up a period of output in $B$ to return to the high-yield state, and the algorithm finds this in one step.">
        <SliderControl v-model="tsBeta" :min="0.3" :max="0.95" :step="0.01" label="\beta" :decimals="2" />
      </WorkedExample>
    </section>

    <!-- ══ Exercises ═════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Exercises</h2>
      <ExerciseCard number="A.A" title="Iterations from the contraction modulus" difficulty="easy" reference="§A.1"
        prompt="The Bellman operator $T$ satisfies Blackwell’s conditions with $\beta = 0.95$, and your initial guess satisfies $\|v_0 - v^*\| \le 100$. What is the smallest $n$ that guarantees $\|T^n v_0 - v^*\| \le 1$?"
        :answer="90" answer-label="$n =$" :answer-decimals="0"
        :hints="['A contraction with modulus $\\beta$ gives $\\|T^n v_0 - v^*\\| \\le \\beta^n \\|v_0 - v^*\\|$.', 'Solve $100 \\times 0.95^n \\le 1$.']"
        :solution="['We need $0.95^n \\le 0.01$, i.e. $n \\ge \\ln 0.01/\\ln 0.95 = 89.78$.', 'So $n = 90$. Halving the error takes $\\ln 2/(-\\ln 0.95) \\approx 13.5$ iterations, which is why value iteration is slow when $\\beta$ is close to one.']" />
      <ExerciseCard number="A.B" title="The a-priori bound" difficulty="easy" reference="eq. (†)"
        prompt="A contraction $f$ has modulus $k = 0.5$ and the first iterate moves $d(x_1, x_0) = 2$. Use $d(x_m, x^*) \le \frac{k^m}{1-k}\,d(x_1, x_0)$ to bound $d(x_{10}, x^*)$."
        :answer="Math.pow(0.5, 10) / 0.5 * 2" answer-label="bound $=$" :answer-decimals="6"
        :hints="['$0.5^{10} = 1/1024$.']"
        :solution="['$\\frac{0.5^{10}}{1 - 0.5} \\times 2 = \\frac{2}{1024 \\times 0.5} = \\frac{4}{1024} = 0.00390625$.']" />
      <ExerciseCard number="A.C" title="Guess and verify the fixed point" difficulty="medium" reference="§A.2"
        prompt="For $Tv(k) = \max_{k^{\prime}}\{\ln(k^{\alpha} - k^{\prime}) + \beta v(k^{\prime})\}$, guess $v(k) = E + F\ln k$. Find the coefficient $F$ of the fixed point when $\alpha = 0.36$ and $\beta = 0.9$."
        :answer="0.36 / (1 - 0.36 * 0.9)" answer-label="$F =$"
        :hints="['The first-order condition gives $k^{\\prime} = \\frac{\\beta F}{1 + \\beta F}\\,k^{\\alpha}$.', 'Match the coefficients on $\\ln k$ on both sides of $v = Tv$.']"
        :solution="['With $k^{\\prime} = \\frac{\\beta F}{1+\\beta F}k^{\\alpha}$, both $\\ln(k^{\\alpha} - k^{\\prime})$ and $\\beta F \\ln k^{\\prime}$ are linear in $\\ln k$ with total coefficient $\\alpha + \\alpha\\beta F$.', 'Setting $F = \\alpha(1 + \\beta F)$ gives $F = \\alpha/(1 - \\alpha\\beta) = 0.36/0.676 \\approx 0.5325$.', 'The policy is $k^{\\prime} = \\alpha\\beta k^{\\alpha}$, the saving rate $0.324$. In the chart above, policy iteration from any $s_0$ ends at the grid version of this rule.']" />
      <ExerciseCard number="A.D" title="Value of the improved policy" difficulty="hard" reference="§A.2.1"
        prompt="In the two-state example of the second worked example, let $\beta = 0.8$. After one improvement step the policy is: harvest in $G$, wait in $B$. Compute $v_{\bar\mu}(G)$."
        :answer="3 / (1 - 0.64)" answer-label="$v_{\bar\mu}(G) =$"
        :hints="['Under the new policy the state alternates $G, B, G, B, \\dots$', 'Write $v(G) = 3 + \\beta v(B)$ and $v(B) = 0 + \\beta v(G)$.']"
        :solution="['Substituting, $v(G) = 3 + \\beta^2 v(G)$, so $v(G) = 3/(1-\\beta^2) = 3/0.36 \\approx 8.333$.', 'For comparison, always harvesting gives $v_{\\mu_0}(G) = 3 + 0.8/(1-0.8) = 7$, so the improvement raised the value, as the theorem promises.']" />
      <ExerciseCard number="A.E" title="Which space is not complete?" difficulty="medium" reference="§A.1"
        prompt="The contraction mapping theorem needs a complete metric space. Which of the following is **not** complete?"
        :choices="['$\\mathbb{R}$ with $d(x,y) = |x - y|$', '$C[0,T]$ with the sup metric $d_\\infty(f,g) = \\max_t |f(t) - g(t)|$', '$C[0,T]$ with $d_1(f,g) = \\int_0^T |f(t) - g(t)|\\,dt$', '$l_p[0,\\infty)$ with $d_p$, $1 \\le p < \\infty$']"
        :correct-choice="2"
        :solution="['Continuous functions can converge in the integral metric to a discontinuous limit. On $[0,2]$, let $f_n$ be $0$ up to $t = 1$, rise linearly to $1$ on $[1, 1 + 1/n]$ and stay at $1$. The sequence is Cauchy in $d_1$, but its limit is a step function, which is not in $C[0,2]$.', 'Under the sup metric the same sequence is not Cauchy, and uniform limits of continuous functions are continuous, which is why value functions are studied in $C(X)$ with the sup norm.']" />
    </section>

    <EquationDrawer :chapter="32" />
  </div>
</template>

<style scoped>
.ch-header { border-bottom: 1px solid var(--border); padding-bottom: 20px; }
.ch-num { font-size: 11px; color: var(--accent); font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; margin-bottom: 4px; }
.ch-title { font-size: 26px; font-weight: 700; color: var(--text); margin-bottom: 6px; }
.ch-subtitle { font-size: 14px; color: var(--muted); }
.section { display: flex; flex-direction: column; gap: 16px; }

.section-title {
  font-size: 18px;
  font-weight: 600;
  color: var(--text);
  display: flex;
  align-items: center;
  gap: 10px;
}
.section-badge {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 24px;
  height: 24px;
  border-radius: 50%;
  font-size: 12px;
  font-weight: 700;
  color: var(--bg);
}
.section-desc { font-size: 13px; color: var(--muted); line-height: 1.5; }

.params-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(220px, 1fr));
  gap: 12px;
}

.charts-row {
  display: flex;
  gap: 16px;
  flex-wrap: wrap;
}
.chart-panel {
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: var(--radius-lg);
  padding: 12px;
  flex: 1;
  min-width: 320px;
}
.chart-label {
  font-size: 11px;
  font-weight: 600;
  color: var(--muted);
  text-transform: uppercase;
  letter-spacing: 0.06em;
  margin-bottom: 8px;
}
.chart-svg { display: block; max-width: 100%; height: auto; }

.grid-line { stroke: var(--border); stroke-width: 0.5; }
.tick-label { font-size: 10px; fill: var(--dim); font-family: var(--font-mono); text-anchor: middle; }
.axis-label { font-size: 11px; fill: var(--muted); text-anchor: middle; }
.chart-annotation { font-size: 10px; font-family: var(--font-mono); }

.convergence-row {
  display: flex;
  gap: 16px;
  align-items: flex-start;
  flex-wrap: wrap;
}
.iteration-insight {
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 12px 16px;
  font-size: 13px;
  color: var(--text);
  line-height: 1.8;
}
.insight-label { color: var(--muted); font-size: 11px; margin-right: 4px; }

.text-accent { color: var(--accent); }
.text-muted { color: var(--muted); }

.cs-title { font-size: 18px; font-weight: 600; color: var(--text); }
.cs-desc { font-size: 13px; color: var(--muted); }
code { font-family: var(--font-mono); color: var(--accent); }
.eq-grid { display: flex; gap: 12px; flex-wrap: wrap; margin: 0.8rem 0; }
.new-pill { font-size: 11px; font-weight: 600; background: #1a3a2a; color: #4ade80; padding: 2px 8px; border-radius: 4px; letter-spacing: .04em; }
.stat-row { display: flex; gap: 12px; flex-wrap: wrap; }
.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; margin-top: 12px; }
</style>
