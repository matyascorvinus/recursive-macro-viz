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
import { renderMath } from '@/composables/useMath'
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
          label="x_0 \\text{ (start)}"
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
          label="\\beta \\text{ (discount)}"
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
</style>
