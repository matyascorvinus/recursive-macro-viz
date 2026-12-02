<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted } from 'vue'
import * as d3 from 'd3'
import { chapters, colors, partColors } from '@/theme/anthropic'
import { useRouter } from 'vue-router'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import { renderMath } from '@/composables/useMath'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import PlotXY, { type PlotSeries, type PlotMarker } from '@/components/PlotXY.vue'
import WorkedExample, { type ExampleStep } from '@/components/WorkedExample.vue'
import ExerciseCard from '@/components/ExerciseCard.vue'
import { fmt } from '@/composables/useMath'
import { useSeededRNG } from '@/composables/useSeededRNG'

const router = useRouter()

// ── Book Map ───────────────────────────────────────────────
const svgRef = ref<SVGSVGElement | null>(null)
const containerRef = ref<HTMLDivElement | null>(null)
let simulation: d3.Simulation<d3.SimulationNodeDatum, undefined> | null = null

interface Node extends d3.SimulationNodeDatum {
  id: number
  title: string
  part: string
  route: string
}
interface Link extends d3.SimulationLinkDatum<Node> {
  source: Node
  target: Node
}

const nodes: Node[] = chapters.map((ch) => ({
  id: ch.id,
  title: ch.title,
  part: ch.part,
  route: ch.route,
}))

const links: Link[] = chapters.flatMap((ch) =>
  ch.prereqs.map((pre) => ({
    source: nodes.find((n) => n.id === pre)!,
    target: nodes.find((n) => n.id === ch.id)!,
  }))
)

const hoveredNode = ref<Node | null>(null)

function nodeColor(part: string) {
  return partColors[part] ?? colors.muted
}

function nodeR(id: number) {
  // Root chapter larger; appendices smaller
  if (id === 1) return 16
  if (id > 31) return 8
  return 11
}

onMounted(() => {
  if (!svgRef.value || !containerRef.value) return

  const W = containerRef.value.clientWidth
  const H = 440

  const svg = d3.select(svgRef.value)
    .attr('viewBox', `0 0 ${W} ${H}`)
    .style('width', '100%')
    .style('height', 'auto')
    .style('cursor', 'grab')

  // Defs: arrowhead
  svg.append('defs').append('marker')
    .attr('id', 'bm-arr')
    .attr('markerWidth', 6).attr('markerHeight', 6)
    .attr('refX', 14).attr('refY', 3)
    .attr('orient', 'auto')
    .append('path')
    .attr('d', 'M0,0 L6,3 L0,6 Z')
    .attr('fill', colors.dim)

  // Zoom/pan layer — all graph content lives here
  const zoomLayer = svg.append('g').attr('class', 'zoom-layer')

  // Pan + zoom on the whole SVG
  const zoomBehavior = d3.zoom<SVGSVGElement, unknown>()
    .scaleExtent([0.25, 4])
    .on('zoom', (event) => {
      zoomLayer.attr('transform', event.transform)
    })
  ;(svg as unknown as d3.Selection<SVGSVGElement, unknown, null, undefined>)
    .call(zoomBehavior)
    .on('dblclick.zoom', null)   // disable dblclick zoom reset

  svg
    .on('mousedown.grab', () => svg.style('cursor', 'grabbing'))
    .on('mouseup.grab', () => svg.style('cursor', 'grab'))

  simulation = d3.forceSimulation(nodes as d3.SimulationNodeDatum[])
    .force('link', d3.forceLink(links).id((d: any) => d.id).distance(80))
    .force('charge', d3.forceManyBody().strength(-220))
    .force('center', d3.forceCenter(W / 2, H / 2))
    .force('collide', d3.forceCollide().radius(20))

  const link = zoomLayer.append('g')
    .selectAll('line')
    .data(links)
    .join('line')
    .attr('stroke', colors.border)
    .attr('stroke-width', 1)
    .attr('marker-end', 'url(#bm-arr)')
    .attr('opacity', 0.6)

  const node = zoomLayer.append('g')
    .selectAll('g')
    .data(nodes)
    .join('g')
    .attr('cursor', 'pointer')
    .on('mouseover', (_, d) => { hoveredNode.value = d })
    .on('mouseout', () => { hoveredNode.value = null })
    .on('click', (event, d) => {
      // Only navigate on a clean click (not after a drag)
      if (event.defaultPrevented) return
      router.push(d.route)
    })

  ;(node as unknown as d3.Selection<SVGGElement, Node, SVGGElement, unknown>).call(
    d3.drag<SVGGElement, Node>()
      .on('start', (event, d) => {
        event.sourceEvent.stopPropagation()  // prevent SVG pan while dragging a node
        if (!event.active) simulation?.alphaTarget(0.3).restart()
        d.fx = d.x; d.fy = d.y
      })
      .on('drag', (event, d) => { d.fx = event.x; d.fy = event.y })
      .on('end', (event, d) => {
        if (!event.active) simulation?.alphaTarget(0)
        d.fx = null; d.fy = null
      })
  )

  node.append('circle')
    .attr('r', (d) => nodeR(d.id))
    .attr('fill', (d) => nodeColor(d.part))
    .attr('fill-opacity', 0.85)
    .attr('stroke', colors.bg)
    .attr('stroke-width', 2)

  node.append('text')
    .text((d) => d.id <= 31 ? String(d.id) : d.id === 32 ? 'A' : 'B')
    .attr('text-anchor', 'middle')
    .attr('dy', '0.35em')
    .attr('font-size', (d) => d.id === 1 ? '11px' : '9px')
    .attr('font-weight', '700')
    .attr('fill', colors.bg)
    .attr('pointer-events', 'none')

  simulation.on('tick', () => {
    link
      .attr('x1', (d: any) => d.source.x)
      .attr('y1', (d: any) => d.source.y)
      .attr('x2', (d: any) => d.target.x)
      .attr('y2', (d: any) => d.target.y)

    node.attr('transform', (d: any) => `translate(${d.x},${d.y})`)
  })
})

onUnmounted(() => simulation?.stop())

// ── Euler Equation Explorer ─────────────────────────────────
const beta = ref(0.96)
const sigma = ref(2.0)    // CRRA coefficient (u'''/u'' drives precautionary)
const R = ref(1.04)       // gross risk-free rate

// Consumption growth rate from Euler: β R (c_{t+1}/c_t)^{-σ} = 1
// → c_{t+1}/c_t = (β R)^{1/σ}
const growthRate = computed(() => Math.pow(beta.value * R.value, 1 / sigma.value))
const annualGrowth = computed(() => (growthRate.value - 1) * 100)

// Build consumption path over 20 periods
const T = 20
const consumptionPath = computed(() => {
  const g = growthRate.value
  return Array.from({ length: T + 1 }, (_, t) => ({ t, c: Math.pow(g, t) }))
})

// Euler residuals across a grid of c_t+1 values given c_t = 1
const eulerGrid = computed(() => {
  const ctGrid = d3.range(0.5, 2.01, 0.05)
  return ctGrid.map((ct1) => {
    // LHS = β R (u'(c_{t+1}) / u'(c_t=1))
    // u'(c) = c^{-σ}
    const residual = beta.value * R.value * Math.pow(ct1, -sigma.value) - 1
    return { ct1, residual }
  })
})

// SVG dimensions for the Euler explorer chart
const chartW = 420
const chartH = 240
const m = { top: 20, right: 20, bottom: 36, left: 52 }
const iW2 = chartW - m.left - m.right
const iH2 = chartH - m.top - m.bottom

const xSc = computed(() =>
  d3.scaleLinear().domain([0, T]).range([0, iW2])
)
const ySc = computed(() => {
  const maxC = Math.pow(growthRate.value, T)
  return d3.scaleLinear().domain([0, maxC * 1.05]).range([iH2, 0])
})

const consumptionLinePath = computed(() => {
  const line = d3.line<{ t: number; c: number }>()
    .x((d) => xSc.value(d.t))
    .y((d) => ySc.value(d.c))
    .curve(d3.curveMonotoneX)
  return line(consumptionPath.value) ?? ''
})

const xTicks = computed(() => [0, 5, 10, 15, 20])
const yTicks = computed(() => ySc.value.ticks(5))

// LaTeX annotation for current parameters
const eulerLatex = computed(
  () =>
    `\\beta R \\frac{u'(c_{t+1})}{u'(c_t)} = 1 \\implies \\frac{c_{t+1}}{c_t} = (\\beta R)^{1/\\sigma} = ${growthRate.value.toFixed(4)}`
)

const paramLatex = computed(
  () => `\\beta = ${beta.value.toFixed(2)},\\; R = ${R.value.toFixed(2)},\\; \\sigma = ${sigma.value.toFixed(1)}`
)

// ═══════════════════════════════════════════════════════════════
// SECTION 4: PERMANENT INCOME — RESPONSE TO INCOME NEWS (§1.3.1, eqs. 1.3.4–1.3.5)
// Quadratic utility, βR = 1. Income y_t = μ + z_t, z_t = ρ z_{t−1} + ε_t.
// c_t = [r/(1+r)] [A_t + E_t Σ_j (1+r)^{−j} y_{t+j}] = r/(1+r) A_t + μ + r/(1+r−ρ) z_t
// A_{t+1} = (1+r)(A_t + y_t − c_t)  ⇒  Δc_t = r/(1+r−ρ) ε_t (a random walk)
// ═══════════════════════════════════════════════════════════════
const pihR = ref(0.04)
const pihRho = ref(0.9)
const pihSigma = ref(0.2)
const pihMu = 1
const PIH_T = 80
const pihRng = useSeededRNG(11)
const pihEps = computed(() => {
  void pihRng.seed.value
  return pihRng.normal(PIH_T)
})
const pihMpc = computed(() => pihR.value / (1 + pihR.value - pihRho.value))

const pihSim = computed(() => {
  const r = pihR.value, rho = pihRho.value, sig = pihSigma.value
  const eps = pihEps.value
  let A = 0, z = 0
  const y: [number, number][] = [], c: [number, number][] = []
  const dc: number[] = [], dy: number[] = []
  let cPrev = NaN, yPrev = NaN
  for (let t = 0; t < PIH_T; t++) {
    z = rho * z + sig * eps[t]
    const yt = pihMu + z
    const ct = (r / (1 + r)) * A + pihMu + (r / (1 + r - rho)) * z
    y.push([t, yt]); c.push([t, ct])
    if (t > 0) { dc.push(ct - cPrev); dy.push(yt - yPrev) }
    cPrev = ct; yPrev = yt
    A = (1 + r) * (A + yt - ct)
  }
  const sd = (v: number[]) => {
    const m = v.reduce((s, x) => s + x, 0) / v.length
    return Math.sqrt(v.reduce((s, x) => s + (x - m) ** 2, 0) / v.length)
  }
  return { y, c, ratio: sd(dc) / sd(dy) }
})

const pihPathSeries = computed((): PlotSeries[] => [
  { name: 'income y_t', points: pihSim.value.y, color: colors.muted, width: 1.3 },
  { name: 'consumption c_t', points: pihSim.value.c, color: colors.accent, width: 2.2 },
])

const pihMpcSeries = computed((): PlotSeries[] => {
  const r = pihR.value
  const pts: [number, number][] = []
  for (let i = 0; i <= 100; i++) {
    const rho = i / 100
    pts.push([rho, r / (1 + r - rho)])
  }
  return [{ name: 'r / (1 + r − ρ)', points: pts, color: colors.accent }]
})
const pihMpcMarkers = computed((): PlotMarker[] => [
  { x: pihRho.value, y: pihMpc.value, label: `ρ = ${fmt(pihRho.value, 2)}`, color: colors.yellow, r: 5 },
  { x: 0, y: pihR.value / (1 + pihR.value), label: 'i.i.d.', color: colors.muted, r: 4 },
])

// ═══════════════════════════════════════════════════════════════
// SECTION 5: STOCHASTIC DISCOUNT FACTOR & HANSEN–JAGANNATHAN BOUND (§1.3.8–1.3.9)
// CRRA u = c^{1−γ}/(1−γ), log consumption growth g ~ N(μ, σ²)
// m = β e^{−γ g}:  E m = β exp(−γμ + γ²σ²/2),  σ(m)/E(m) = sqrt(exp(γ²σ²) − 1),  R_f = 1/E m
// ═══════════════════════════════════════════════════════════════
const hjBeta = ref(0.99)
const hjMu = ref(0.018)
const hjSig = ref(0.036)
const hjSR = ref(0.37)
const hjGamma = ref(2)
const GAMMA_MAX = 60

const hjRatio = (g: number) => Math.sqrt(Math.expm1(g * g * hjSig.value ** 2))
const hjRf = (g: number) => Math.exp(-Math.log(hjBeta.value) + g * hjMu.value - 0.5 * g * g * hjSig.value ** 2) - 1
const hjGammaMin = computed(() => Math.sqrt(Math.log(1 + hjSR.value ** 2)) / hjSig.value)

// plotted gamma range adapts to the bound so the interesting region stays visible
const hjXMax = computed(() => Math.min(GAMMA_MAX, Math.max(10, 2 * hjGammaMin.value, hjGamma.value + 2)))
const hjBoundSeries = computed((): PlotSeries[] => {
  const pts: [number, number][] = []
  for (let i = 0; i <= 200; i++) {
    const g = (hjXMax.value * i) / 200
    pts.push([g, hjRatio(g)])
  }
  return [{ name: 'σ(m)/E(m)', points: pts, color: colors.accent }]
})
const hjRfSeries = computed((): PlotSeries[] => {
  const pts: [number, number][] = []
  for (let i = 0; i <= 200; i++) {
    const g = (hjXMax.value * i) / 200
    pts.push([g, 100 * hjRf(g)])
  }
  return [{ name: 'net risk-free rate (%)', points: pts, color: colors.cyan }]
})
const hjBoundMarkers = computed((): PlotMarker[] => [
  { x: hjGamma.value, y: hjRatio(hjGamma.value), label: `γ = ${fmt(hjGamma.value, 1)}`, color: colors.yellow, r: 5 },
])
const hjRfMarkers = computed((): PlotMarker[] => {
  const out: PlotMarker[] = [{ x: hjGamma.value, y: 100 * hjRf(hjGamma.value), label: `γ = ${fmt(hjGamma.value, 1)}`, color: colors.yellow, r: 5 }]
  if (hjGammaMin.value <= hjXMax.value) out.push({ x: hjGammaMin.value, y: 100 * hjRf(hjGammaMin.value), label: 'γ_min', color: colors.magenta, r: 4.5 })
  return out
})

// ── Worked example 1: steady-state capital with a capital tax (1.3.9, 1.3.11)
const ktAlpha = ref(0.33)
const ktRho = ref(0.04)
const ktDelta = ref(0.06)
const ktTau = ref(0.3)
const capTaxSteps = computed((): ExampleStep[] => {
  const a = ktAlpha.value, rho = ktRho.value, d = ktDelta.value, tau = ktTau.value
  const k0 = Math.pow(a / (rho + d), 1 / (1 - a))
  const kt = Math.pow((a * (1 - tau)) / (rho + d), 1 / (1 - a))
  const y0 = Math.pow(k0, a), yt = Math.pow(kt, a)
  const c0 = y0 - d * k0, ct = yt - d * kt
  return [
    { title: 'Steady-state Euler equation (1.3.9)', text: 'With $f(k) = k^{\\alpha}$, the condition $\\rho + \\delta = f\'(k)$ reads $\\alpha k^{\\alpha-1} = \\rho + \\delta$. Solve for $k$:', latex: `k^* = \\left(\\frac{\\alpha}{\\rho+\\delta}\\right)^{1/(1-\\alpha)} = \\left(\\frac{${fmt(a, 2)}}{${fmt(rho + d, 3)}}\\right)^{${fmt(1 / (1 - a), 3)}}`, result: `k^* = ${fmt(k0, 4)}` },
    { title: 'With a capital tax (1.3.11)', text: 'Now the **after-tax** marginal product must cover $\\rho + \\delta$: $(1-\\tau_k)\\alpha k^{\\alpha-1} = \\rho + \\delta$.', latex: `k_{\\tau} = \\left(\\frac{(1-\\tau_k)\\alpha}{\\rho+\\delta}\\right)^{1/(1-\\alpha)} = \\left(\\frac{${fmt((1 - tau) * a, 4)}}{${fmt(rho + d, 3)}}\\right)^{${fmt(1 / (1 - a), 3)}}`, result: `k_{\\tau} = ${fmt(kt, 4)}` },
    { title: 'Ratio', text: 'The preference and depreciation terms cancel in the ratio, which depends only on the tax and the capital share:', latex: `\\frac{k_{\\tau}}{k^*} = (1-\\tau_k)^{1/(1-\\alpha)} = ${fmt(1 - tau, 2)}^{${fmt(1 / (1 - a), 3)}}`, result: `\\frac{k_{\\tau}}{k^*} = ${fmt(kt / k0, 4)}` },
    { title: 'Output and consumption', text: 'Steady-state consumption is $c = k^{\\alpha} - \\delta k$:', latex: `y^* = ${fmt(y0, 4)},\\; c^* = ${fmt(c0, 4)} \\qquad y_{\\tau} = ${fmt(yt, 4)},\\; c_{\\tau} = ${fmt(ct, 4)}` },
    { title: 'Interpretation', text: `The tax lowers steady-state output by ${fmt(100 * (1 - yt / y0), 1)}% and consumption by ${fmt(100 * (1 - ct / c0), 1)}%. This long-run cost is behind the limiting result of §1.3.7: in the Chamley–Judd setting the optimal capital tax is zero in the long run.` },
  ]
})

// ── Worked example 2: how much risk aversion does the HJ bound require? (uses section 5 sliders)
const hjSteps = computed((): ExampleStep[] => {
  const b = hjBeta.value, mu = hjMu.value, sg = hjSig.value, sr = hjSR.value
  const gmin = hjGammaMin.value
  const rf = hjRf(gmin)
  return [
    { title: 'SDF under CRRA (1.3.16)', text: 'With $u(c) = c^{1-\\gamma}/(1-\\gamma)$ and $g_{t+1} = \\ln(c_{t+1}/c_t) \\sim N(\\mu, \\sigma^2)$:', latex: 'm_{t+1,t} = \\beta\\left(\\frac{c_{t+1}}{c_t}\\right)^{-\\gamma} = \\beta e^{-\\gamma g_{t+1}}' },
    { title: 'Moments of a lognormal', text: '$\\ln m \\sim N(\\ln\\beta - \\gamma\\mu,\\; \\gamma^2\\sigma^2)$, so', latex: 'E m = \\beta e^{-\\gamma\\mu + \\gamma^2\\sigma^2/2}, \\qquad \\frac{\\sigma(m)}{E m} = \\sqrt{e^{\\gamma^2\\sigma^2} - 1} \\approx \\gamma\\sigma' },
    { title: 'Hansen–Jagannathan bound', text: `For any excess return $R^e$, (1.3.17) gives $E[m R^e] = 0$, so $|E R^e| \\le \\sigma(m)\\,\\sigma(R^e)/E m$. With a Sharpe ratio $|E R^e|/\\sigma(R^e) = ${fmt(sr, 2)}$ this requires`, latex: `\\sqrt{e^{\\gamma^2 (${fmt(sg, 3)})^2} - 1} \\;\\ge\\; ${fmt(sr, 2)}` },
    { title: 'Smallest admissible γ', text: 'Solve with equality:', latex: `\\gamma_{\\min} = \\frac{\\sqrt{\\ln(1 + ${fmt(sr, 2)}^2)}}{${fmt(sg, 3)}} = \\frac{${fmt(Math.sqrt(Math.log(1 + sr * sr)), 4)}}{${fmt(sg, 3)}}`, result: `\\gamma_{\\min} = ${fmt(gmin, 2)}` },
    { title: 'Implied risk-free rate', text: 'Plug $\\gamma_{\\min}$ into $R_f = 1/E m$:', latex: `R_f - 1 = \\exp\\!\\left(-\\ln ${fmt(b, 3)} + ${fmt(gmin, 2)}(${fmt(mu, 3)}) - \\tfrac12 (${fmt(gmin, 2)})^2(${fmt(sg, 3)})^2\\right) - 1`, result: `r_f = ${fmt(100 * rf, 2)}\\%` },
    { title: 'Reading the result', text: `With these moments, matching the Sharpe ratio needs $\\gamma \\ge ${fmt(gmin, 1)}$, and at that $\\gamma$ the model predicts a risk-free rate of ${fmt(100 * rf, 1)}% per period. ${rf > 0.03 ? 'Observed safe real rates have been about 1%, so the γ that fits the Sharpe ratio gives far too high a risk-free rate. This is the equity-premium and risk-free-rate puzzle taken up in Chapter 14.' : 'With these settings the implied risk-free rate is not far from the roughly 1% observed in the data; lower the consumption volatility $\\sigma$ (which raises $\\gamma_{\\min}$) to see the puzzle appear.'}` },
  ]
})
</script>

<template>
  <div class="chapter-page">
    <!-- Header -->
    <header class="ch-header">
      <div class="ch-num mono">Chapter 1</div>
      <h1 class="ch-title">Overview</h1>
      <p class="ch-subtitle">The common ancestor of all recursive methods — a preview of every theme in L&amp;S</p>
    </header>

    <ChapterIntro
      overview="Chapter 1 maps the entire book: it introduces the recursive approach to dynamic economics, where problems are solved by finding value functions and policy rules that satisfy Bellman equations. Every subsequent chapter applies this toolkit to a specific economic question — from asset pricing to unemployment insurance."
      :keyIdeas="[
        'Recursive methods replace sequences of decisions with a single functional equation: the Bellman equation V(s) = max{r(s,a) + βV(s\')}. Once you find V, optimal policy follows automatically.',
        'The state variable s is the key concept. It summarizes all information relevant to future payoffs — compressing the past into a single number or vector.',
        'The prerequisite graph in the visualization shows how ideas build on each other. Dynamic programming (Ch 3–5) underpins almost everything; completing markets (Ch 8) and search (Ch 6) branch into the book\'s applied chapters.',
        'The book uses two solution strategies throughout: value function iteration (guess V, apply Bellman, repeat until convergence) and the Euler equation approach (use first-order conditions directly).'
      ]"
    />

    <!-- ── Book Map Section ── -->
    <section class="section">
      <h2 class="section-title">Book Map — Chapter Dependency Graph</h2>
      <p class="section-desc">
        Click any node to jump to that chapter's visualizations.
        <strong>Drag the canvas to pan · scroll to zoom · drag a node to reposition it.</strong>
        Edges show prerequisites.
      </p>

      <!-- Legend -->
      <div class="legend">
        <span v-for="(color, part) in partColors" :key="part" class="legend-item">
          <span class="legend-dot" :style="{ background: color }" />
          {{ part }}
        </span>
      </div>

      <div class="book-map-container" ref="containerRef">
        <svg ref="svgRef" class="book-map-svg" />
        <!-- Tooltip -->
        <Transition name="fade">
          <div
            v-if="hoveredNode"
            class="bm-tooltip"
          >
            <span class="mono" :style="{ color: nodeColor(hoveredNode.part) }">
              Ch.{{ hoveredNode.id }}
            </span>
            {{ hoveredNode.title }}
          </div>
        </Transition>
      </div>
    </section>

    <!-- ── Euler Equation Explorer ── -->
    <section class="section">
      <h2 class="section-title">Euler Equation Explorer</h2>
      <p class="section-desc">
        The Euler equation is the unifying thread of this entire book.
        Adjust parameters to see how it shapes consumption growth across all chapters.
      </p>

      <EquationCard
        latex="\beta \mathbb{E}_t R_{t+1} \frac{u'(c_{t+1})}{u'(c_t)} \leq 1"
        label="Euler Equation (eq. 1.3.3)"
        tag="1.3.3"
        description="The fundamental first-order condition for intertemporal optimization. Equality holds when the budget constraint is not binding."
        :highlight="true"
        purpose="States that the discounted expected return on any asset, weighted by marginal utility, must equal 1 at an optimum."
        intuition="If βE[R·u'(c')/u'(c)] < 1, you could increase welfare by consuming more today. Equality at the optimum means you are indifferent between consuming now and saving."
        notation="β — discount factor; R_{t+1} — gross return on savings; u'(c) — marginal utility of consumption; 𝔼_t — expectation conditional on time-t information"
      />

      <div class="explorer-grid">
        <!-- Sliders -->
        <div class="sliders-panel">
          <SliderControl v-model="beta" :min="0.80" :max="0.999" :step="0.001" label="\beta" :decimals="3" />
          <SliderControl v-model="R"    :min="1.00" :max="1.15"  :step="0.001" label="R" unit="(gross)" :decimals="3" />
          <SliderControl v-model="sigma" :min="0.5" :max="5.0"  :step="0.1"   label="\sigma" :decimals="1" />

          <!-- Live results -->
          <div class="result-box">
            <div class="result-row">
              <span class="result-label">Consumption growth</span>
              <span class="result-val mono" :class="{ 'text-accent': annualGrowth > 0, 'text-red': annualGrowth < 0 }">
                {{ annualGrowth > 0 ? '+' : '' }}{{ annualGrowth.toFixed(2) }}% / period
              </span>
            </div>
            <div class="result-row">
              <span class="result-label">βR</span>
              <span class="result-val mono">{{ (beta * R).toFixed(4) }}</span>
            </div>
            <div class="result-row">
              <span class="result-label">(βR)^{1/σ}</span>
              <span class="result-val mono">{{ growthRate.toFixed(5) }}</span>
            </div>
          </div>

          <!-- Derived equation -->
          <div class="derived-eq">
            <div class="derived-label">Current parameters:</div>
            <div v-html="renderMath(paramLatex, false)" />
            <div v-html="renderMath(eulerLatex, true)" class="mt-4" />
          </div>
        </div>

        <!-- Chart -->
        <div class="chart-area">
          <div class="chart-title-bar">Optimal Consumption Path — {{ T }} Periods</div>
          <svg viewBox="0 0 420 240" style="width:100%; height:auto">
            <g :transform="`translate(${m.left},${m.top})`">
              <!-- Grid -->
              <line v-for="t in xTicks" :key="`xg-${t}`"
                :x1="xSc(t)" :x2="xSc(t)" :y1="0" :y2="iH2"
                stroke="var(--border)" stroke-width="1" />
              <line v-for="y in yTicks" :key="`yg-${y}`"
                :x1="0" :x2="iW2" :y1="ySc(y)" :y2="ySc(y)"
                stroke="var(--border)" stroke-width="1" />

              <!-- Zero growth reference -->
              <line :x1="0" :x2="iW2" :y1="ySc(1)" :y2="ySc(1)"
                stroke="var(--dim)" stroke-dasharray="4 3" stroke-width="1" />
              <text :x="iW2 + 2" :y="ySc(1) + 4" font-size="9" fill="var(--dim)">c₀=1</text>

              <!-- Consumption path -->
              <path :d="consumptionLinePath" fill="none" stroke="var(--accent)" stroke-width="2.5" />
              <!-- Dots -->
              <circle
                v-for="d in consumptionPath"
                :key="`dot-${d.t}`"
                :cx="xSc(d.t)"
                :cy="ySc(d.c)"
                r="3"
                fill="var(--accent)"
                opacity="0.7"
              />

              <!-- Axes -->
              <g :transform="`translate(0,${iH2})`">
                <line :x2="iW2" stroke="var(--border)" />
                <text v-for="t in xTicks" :key="`xt-${t}`"
                  :x="xSc(t)" y="16" text-anchor="middle" font-size="10" fill="var(--dim)">{{ t }}</text>
                <text :x="iW2 / 2" y="30" text-anchor="middle" font-size="10" fill="var(--muted)">period</text>
              </g>
              <g>
                <line :y2="iH2" stroke="var(--border)" />
                <text v-for="y in yTicks" :key="`yt-${y}`"
                  x="-6" :y="ySc(y) + 4" text-anchor="end" font-size="10" fill="var(--dim)">{{ y.toFixed(1) }}</text>
                <text x="-40" :y="iH2/2" text-anchor="middle" font-size="10" fill="var(--muted)"
                  :transform="`rotate(-90,-40,${iH2/2})`">c_t</text>
              </g>
            </g>
          </svg>
        </div>
      </div>
    </section>

    <!-- ── Recursive Methods & Asset Pricing Equations ── -->
    <section class="section">
      <h2 class="section-title">Key Equations from Chapter 1</h2>
      <p class="section-desc">
        These equations preview every major theme in L&amp;S — from intertemporal optimization
        to asset pricing, recursive methods, and the stochastic discount factor.
      </p>
      <div class="eq-grid">
        <EquationCard
          latex="A_{t+1} = R_{t+1}(A_t + y_t - c_t)"
          label="Budget Constraint"
          tag="1.3.2"
          description="Wealth next period = gross return × (wealth + income − consumption). The foundation of all intertemporal models."
          :highlight="true"
          purpose="Describes how wealth evolves over time: invest what you don't consume, earn the gross return."
          intuition="This is the fundamental accounting identity of dynamic models. Every dollar of wealth today becomes R dollars next period; every dollar consumed is permanently gone. The constraint links all periods together."
          notation="A_t — wealth (assets) at time t; R_{t+1} — gross return on assets; y_t — labor income; c_t — consumption"
        />
        <EquationCard
          latex="c_t = \left[\frac{r}{1+r}\right] \left[E_t \sum_{j=0}^{\infty} \left(\frac{1}{1+r}\right)^j y_{t+j} + A_t\right]"
          label="Permanent Income (LQ)"
          tag="1.3.5"
          description="Consumption = annuity value of current wealth plus the expected present value of labor income. Hall's random-walk result follows."
          color="var(--cyan)"
          purpose="The optimal consumption level equals the annuity value of all expected future income plus current wealth."
          intuition="Hall's (1978) insight: under quadratic utility, consumption today equals lifetime average income. News about future income causes a permanent shift in consumption — the random-walk result. Temporary windfalls barely move consumption."
          notation="c_t — consumption; r — real interest rate; y_{t+j} — income j periods ahead; A_t — current wealth; E_t — expectations operator"
        />
        <EquationCard
          latex="m_{t+1,t} = \beta \frac{u'(c_{t+1})}{u'(c_t)}"
          label="Stochastic Discount Factor"
          tag="1.3.16"
          description="The SDF prices all assets via E[m R] = 1. Organizes all of Ch. 13–14 asset pricing theory."
          color="var(--yellow)"
          purpose="Defines the pricing kernel m that correctly discounts risky payoffs — it is the ratio of tomorrow's to today's marginal utility."
          intuition="Assets that pay off in bad states (when u'(c) is high) are worth more than assets paying off in good states. The SDF encodes this risk-price — it is high when consumption is low and marginal utility is high."
          notation="m_{t+1,t} — stochastic discount factor from t to t+1; β — subjective discount factor; u'(c) — marginal utility of consumption"
        />
        <EquationCard
          latex="q_t = E_t(m_{t+1,t}\, a_{t+1})"
          label="Asset Pricing Equation (Lucas 1978)"
          tag="1.3.18"
          description="Price of any asset = expected discounted payoff. The recursive formulation used throughout the book."
          color="var(--green)"
          purpose="Every asset's price today equals the expected discounted payoff tomorrow, with m as the discount rate."
          intuition="This is the universal pricing equation. It holds for stocks, bonds, options, and any other asset. Different assets have different prices only because they co-vary differently with m (i.e. with consumption growth)."
          notation="q_t — asset price at time t; m_{t+1,t} — stochastic discount factor; a_{t+1} — asset payoff next period; 𝔼_t — conditional expectation"
        />
        <EquationCard
          latex="V(A, s) = \max_c \left\{u(c) + \beta E[V(A', s') \mid s]\right\}"
          label="Bellman Equation (Savings)"
          tag="1.4.2"
          description="The recursive value function. Consumption and savings decisions are encoded in a time-invariant policy c=f(A,s)."
          color="var(--magenta)"
          purpose="Expresses the lifetime value of holding assets A in income state s as a recursive optimization."
          intuition="Instead of choosing an infinite sequence of consumptions, the agent solves a single fixed-point equation each period. The state (A, s) summarizes all that matters for future decisions — the rest of history is irrelevant."
          notation="V(A,s) — value function: lifetime utility given assets A and income state s; β — discount factor; A' — next-period assets; s' — next-period income state"
        />
        <EquationCard
          latex="P(v) = \max_{\{c_s, w_s\}} \sum_s \left[\bar{y}_s - c_s + \beta P(w_s)\right] \Pi_s"
          label="Principal's Problem (DP²)"
          tag="1.4.10"
          description="Dynamic contracting: the principal's profit function with promised utility v as the state. Previews Ch. 19–21 recursive contracts."
          color="var(--blue)"
          purpose="The principal (insurer/employer) chooses contracts to maximize profit while delivering promised utility v to the agent."
          intuition="By making v (promised utility) the state variable rather than the history of reports, the infinite-horizon contracting problem becomes recursive. This 'promise-keeping' device is the key to recursive contract theory."
          notation="P(v) — principal's profit given promised utility v; c_s — consumption in state s; w_s — promised continuation utility in state s; β — discount factor; Π_s — probability of state s"
        />
      </div>
    </section>

    <!-- ── Model Family Tree ── -->
    <section class="section">
      <h2 class="section-title">Model Family Tree</h2>
      <p class="section-desc">How the savings problem branches into the main models of the book.</p>
      <div class="family-tree">
        <div class="tree-root">
          <div class="tree-node root-node">Euler Equation<br><span class="mono" style="font-size:10px">β𝔼[Ru'(c')]= u'(c)</span></div>
        </div>
        <div class="tree-branches">
          <div v-for="branch in familyBranches" :key="branch.title" class="tree-branch">
            <div class="branch-connector" />
            <div class="branch-node" :style="{ borderColor: branch.color, color: branch.color }">
              <div class="branch-title">{{ branch.title }}</div>
              <div class="branch-ch mono">{{ branch.chs }}</div>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- ── SECTION 4: PERMANENT INCOME ── -->
    <section class="section">
      <h2 class="section-title">Permanent Income: How Consumption Responds to Income News <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        In the linear-quadratic savings problem of §1.3.1 with βR = 1, consumption is a martingale (1.3.4) and equals the annuity
        value of wealth plus expected labor income (1.3.5). Here income is y<sub>t</sub> = 1 + z<sub>t</sub> with
        z<sub>t</sub> = ρz<sub>t−1</sub> + ε<sub>t</sub>. Plugging the AR(1) forecast E<sub>t</sub>z<sub>t+j</sub> = ρ<sup>j</sup>z<sub>t</sub>
        into (1.3.5) gives c<sub>t</sub> = rA<sub>t</sub>/(1+r) + 1 + r z<sub>t</sub>/(1+r−ρ). The simulation applies this rule and the budget
        constraint (1.3.2) period by period, starting from A<sub>0</sub> = 0.
      </p>
      <div class="eq-row">
        <EquationCard :latex="'E_t c_{t+1} = c_t'" label="Consumption is a martingale" tag="1.3.4"
          purpose="With quadratic utility and βR = 1 the Euler equation (1.3.3) reduces to this: the best forecast of next period's consumption is today's consumption."
          intuition="Any predictable change in consumption could be smoothed away by borrowing or lending at rate r. So consumption only moves when news arrives."
          notation="c_t — consumption; E_t — expectation given time-t information" />
        <EquationCard :latex="'c_{t+1} - c_t = \\frac{r}{1+r-\\rho}\\,\\varepsilon_{t+1}'" label="Consumption response to an AR(1) income shock" :color="colors.cyan"
          purpose="Applies (1.3.5) to AR(1) income: the change in consumption is a fixed fraction of the income innovation."
          intuition="A shock raises expected income by ρ^j ε in period t+j. Its present value is ε(1+r)/(1+r−ρ), and consumption rises by the annuity value r/(1+r) of that. Transitory shocks (ρ = 0) move consumption by only r/(1+r); permanent shocks (ρ = 1) move it one for one."
          notation="r — net interest rate; ρ — persistence of income; ε_{t+1} — income innovation" />
      </div>
      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="pihR" :min="0.01" :max="0.1" :step="0.005" label="r" />
          <SliderControl v-model="pihRho" :min="0" :max="1" :step="0.01" label="\rho" :decimals="2" />
          <SliderControl v-model="pihSigma" :min="0.05" :max="0.4" :step="0.01" label="\sigma_{\varepsilon}" :decimals="2" />
          <button class="ghost-btn" @click="pihRng.seed.value++">New shock draw</button>
        </div>
        <div class="stats-col">
          <div class="stat-card"><div class="stat-label">Δc per unit shock r/(1+r−ρ)</div><div class="stat-val" :style="{ color: colors.accent }">{{ fmt(pihMpc, 4) }}</div></div>
          <div class="stat-card"><div class="stat-label">sd(Δc) / sd(Δy) in this sample</div><div class="stat-val" :style="{ color: colors.cyan }">{{ fmt(pihSim.ratio, 3) }}</div></div>
        </div>
      </div>
      <div class="two-charts">
        <PlotXY :series="pihPathSeries" x-label="t" y-label="level" title="Simulated income and consumption" legend="top-left" />
        <PlotXY :series="pihMpcSeries" :markers="pihMpcMarkers" :x-domain="[0, 1]" :y-domain="[0, 1.05]"
          x-label="persistence ρ" y-label="Δc per unit ε" title="Consumption response to an income innovation" legend="top-left" />
      </div>
    </section>

    <!-- ── SECTION 5: SDF & HANSEN–JAGANNATHAN ── -->
    <section class="section">
      <h2 class="section-title">The Stochastic Discount Factor and the Hansen–Jagannathan Bound <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        Equation (1.3.17), E<sub>t</sub>m<sub>t+1,t</sub>R<sub>j,t+1</sub> = 1, must hold for every asset. Applied to an excess return it
        bounds the Sharpe ratio by the volatility of m relative to its mean. With CRRA utility and lognormal consumption growth both sides can be
        computed in closed form, so you can see how large the risk-aversion coefficient γ must be to price a given Sharpe ratio,
        and what that γ implies for the risk-free rate.
      </p>
      <div class="eq-row">
        <EquationCard :latex="'E_t\\, m_{t+1,t} R_{j,t+1} = 1, \\qquad m_{t+1,t} = \\beta\\frac{u\'(c_{t+1})}{u\'(c_t)}'" label="Pricing equation for any return" tag="1.3.17"
          purpose="One discount factor prices every asset: the expected product of m and the gross return equals one."
          intuition="For an excess return R^e (a zero-cost position) the equation becomes E[mR^e] = 0. Writing the expectation as E m·E R^e + cov(m, R^e) and using |corr| ≤ 1 gives |E R^e|/σ(R^e) ≤ σ(m)/E m."
          notation="m_{t+1,t} — stochastic discount factor (1.3.16); R_{j,t+1} — gross return on asset j; u′ — marginal utility" />
        <EquationCard :latex="'\\frac{|E R^e|}{\\sigma(R^e)} \\le \\frac{\\sigma(m)}{E m} = \\sqrt{e^{\\gamma^2\\sigma_c^2}-1}'" label="Hansen–Jagannathan bound, CRRA–lognormal case" :color="colors.yellow"
          purpose="Turns the bound into a lower bound on risk aversion, given the volatility of consumption growth."
          intuition="With m = β(c_{t+1}/c_t)^{−γ}, the volatility of m is roughly γσ_c. Consumption growth is smooth (σ_c of a few percent), so a Sharpe ratio near 0.4 needs γ around ten or more."
          notation="R^e — excess return; γ — coefficient of relative risk aversion; σ_c — std. dev. of log consumption growth" />
      </div>
      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="hjGamma" :min="0" :max="60" :step="0.5" label="\gamma" :decimals="1" />
          <SliderControl v-model="hjSR" :min="0.1" :max="0.8" :step="0.01" label="\text{Sharpe ratio}" :decimals="2" />
          <SliderControl v-model="hjMu" :min="0" :max="0.04" :step="0.001" label="\mu_c" />
          <SliderControl v-model="hjSig" :min="0.01" :max="0.06" :step="0.001" label="\sigma_c" />
          <SliderControl v-model="hjBeta" :min="0.9" :max="0.999" :step="0.001" label="\beta" />
        </div>
        <div class="stats-col">
          <div class="stat-card"><div class="stat-label">σ(m)/E(m) at current γ</div><div class="stat-val" :style="{ color: hjRatio(hjGamma) >= hjSR ? colors.green : colors.red }">{{ fmt(hjRatio(hjGamma), 3) }}</div></div>
          <div class="stat-card"><div class="stat-label">γ needed to meet the bound</div><div class="stat-val" :style="{ color: colors.magenta }">{{ fmt(hjGammaMin, 2) }}</div></div>
          <div class="stat-card"><div class="stat-label">risk-free rate at current γ</div><div class="stat-val" :style="{ color: colors.cyan }">{{ fmt(100 * hjRf(hjGamma), 2) }}%</div></div>
        </div>
      </div>
      <div class="two-charts">
        <PlotXY :series="hjBoundSeries" :markers="hjBoundMarkers" :x-domain="[0, hjXMax]" :y-domain="[0, Math.max(1.6 * hjSR, hjRatio(hjXMax))]"
          :hlines="[{ value: hjSR, label: 'Sharpe ratio', color: colors.green, dashed: true }]"
          :vlines="hjGammaMin <= hjXMax ? [{ value: hjGammaMin, label: 'γ_min', color: colors.magenta, dashed: true }] : []"
          x-label="risk aversion γ" y-label="σ(m) / E(m)" title="Volatility of the SDF vs the Sharpe ratio" legend="none" />
        <PlotXY :series="hjRfSeries" :markers="hjRfMarkers" :x-domain="[0, hjXMax]"
          :hlines="[{ value: 1, label: '≈ 1% in data', color: colors.muted, dashed: true }]"
          x-label="risk aversion γ" y-label="r_f (% per period)" title="Implied risk-free rate R_f − 1 = 1/E m − 1" legend="none" />
      </div>
    </section>

    <!-- ── WORKED EXAMPLES ── -->
    <section class="section">
      <h2 class="section-title">Worked Examples</h2>
      <WorkedExample title="How a capital tax lowers steady-state capital" reference="§1.3.6"
        problem="Technology is $f(k) = k^{\alpha}$ per worker, households discount at rate $\rho$, and capital depreciates at rate $\delta$. Use the steady-state Euler equations (1.3.9) and (1.3.11) to compute steady-state capital without a tax and with a flat tax $\tau_k$ on capital income, and the resulting loss in output and consumption."
        :steps="capTaxSteps"
        conclusion="The tax works through one margin: it lowers the after-tax return, so households accumulate capital until $f'(k)$ is higher by the factor $1/(1-\tau_k)$. The ratio $k_\tau/k^* = (1-\tau_k)^{1/(1-\alpha)}$ does not depend on $\rho$ or $\delta$.">
        <SliderControl v-model="ktAlpha" :min="0.2" :max="0.5" :step="0.01" label="\alpha" :decimals="2" />
        <SliderControl v-model="ktRho" :min="0.01" :max="0.08" :step="0.005" label="\rho" />
        <SliderControl v-model="ktDelta" :min="0.02" :max="0.12" :step="0.005" label="\delta" />
        <SliderControl v-model="ktTau" :min="0" :max="0.6" :step="0.01" label="\tau_k" :decimals="2" />
      </WorkedExample>
      <WorkedExample title="How much risk aversion does the Sharpe ratio require?" reference="§1.3.9"
        problem="Use the sliders of the Hansen–Jagannathan section above ($\beta$, $\mu_c$, $\sigma_c$ and the Sharpe ratio). Find the smallest CRRA coefficient $\gamma$ whose stochastic discount factor satisfies the bound, and the risk-free rate it implies."
        :steps="hjSteps" />
    </section>

    <!-- ── EXERCISES ── -->
    <section class="section">
      <h2 class="section-title">Exercises</h2>
      <ExerciseCard number="1.A" title="Consumption growth from the Euler equation" difficulty="easy" reference="eq. 1.3.3"
        prompt="A household has CRRA utility $u(c) = c^{1-\sigma}/(1-\sigma)$ with $\sigma = 2$, discount factor $\beta = 0.96$, and faces a riskless gross return $R = 1.05$. The borrowing constraint does not bind. Compute the net growth rate of consumption $c_{t+1}/c_t - 1$ (as a decimal or a percentage)."
        :answer="Math.pow(0.96 * 1.05, 0.5) - 1" :abs-tol="0.00005" :rel-tol="0.005" answer-label="$c_{t+1}/c_t - 1 =$" :answer-decimals="5"
        :hints="['With equality, $\\beta R (c_{t+1}/c_t)^{-\\sigma} = 1$.', 'So $c_{t+1}/c_t = (\\beta R)^{1/\\sigma}$ and $\\beta R = 1.008$.']"
        :solution="['The Euler equation (1.3.3) holds with equality: $\\beta R\\, u\'(c_{t+1})/u\'(c_t) = 0.96 \\times 1.05 \\times (c_{t+1}/c_t)^{-2} = 1$.', '$c_{t+1}/c_t = 1.008^{1/2} = 1.003992$, so consumption grows by about $0.40\\%$ per period. Growth is positive because $\\beta R > 1$: the market pays more than the household’s impatience requires.']" />
      <ExerciseCard number="1.B" title="Marginal propensity to consume out of an income shock" difficulty="easy" reference="eq. 1.3.5"
        prompt="Income follows $y_t = \mu + z_t$, $z_t = 0.9\,z_{t-1} + \varepsilon_t$, and the interest rate is $r = 0.04$ with $\beta(1+r) = 1$ and quadratic utility. By how much does consumption rise when $\varepsilon_t = 1$?"
        :answer="0.04 / (1.04 - 0.9)" answer-label="$\Delta c_t =$"
        :hints="['The shock raises $E_t y_{t+j}$ by $0.9^j$.', 'Present value: $\\sum_j (1.04)^{-j} 0.9^j = 1.04/(1.04-0.9)$. Multiply by $r/(1+r)$.']"
        :solution="['By (1.3.5), $\\Delta c_t = \\frac{r}{1+r}\\sum_{j\\ge 0}\\left(\\frac{0.9}{1.04}\\right)^j = \\frac{r}{1+r}\\cdot\\frac{1.04}{1.04-0.9} = \\frac{r}{1+r-\\rho}$.', '$\\Delta c_t = 0.04/0.14 \\approx 0.2857$. The household consumes about 29 cents of each dollar of the shock now and saves the rest, because 90% of the shock persists into next period but it eventually dies out.']" />
      <ExerciseCard number="1.C" title="Capital tax and the capital stock" difficulty="medium" reference="eq. 1.3.11"
        prompt="With $f(k) = k^{1/3}$, steady-state capital satisfies $\rho + \delta = (1-\tau_k) f'(k)$. By what factor $k_\tau/k_0$ does a 30% capital tax shrink the steady-state capital stock relative to no tax?"
        :answer="Math.pow(0.7, 1.5)" answer-label="$k_\tau/k_0 =$"
        :hints="['Write $f\'(k) = \\tfrac13 k^{-2/3}$ and solve for $k$ in each case.', 'The ratio is $(1-\\tau_k)^{1/(1-\\alpha)}$.']"
        :solution="['From $(1-\\tau_k)\\alpha k^{\\alpha-1} = \\rho+\\delta$: $k = [(1-\\tau_k)\\alpha/(\\rho+\\delta)]^{1/(1-\\alpha)}$.', 'Dividing the taxed by the untaxed value, $\\rho$, $\\delta$ and $\\alpha$ in the numerator cancel: $k_\\tau/k_0 = 0.7^{1/(1-1/3)} = 0.7^{1.5} \\approx 0.5857$. The tax cuts capital by about 41%.']" />
      <ExerciseCard number="1.D" title="Risk aversion implied by the Hansen–Jagannathan bound" difficulty="hard" reference="eq. 1.3.17"
        prompt="Consumption growth is lognormal with $\sigma_c = 0.02$ and utility is CRRA with coefficient $\gamma$, so $\sigma(m)/E(m) = \sqrt{e^{\gamma^2\sigma_c^2}-1}$. The stock market has a Sharpe ratio of $0.4$. What is the smallest $\gamma$ consistent with the bound?"
        :answer="Math.sqrt(Math.log(1.16)) / 0.02" answer-label="$\gamma_{\min} =$" :answer-decimals="2"
        :hints="['Set $\\sqrt{e^{\\gamma^2\\sigma_c^2}-1} = 0.4$ and square both sides.', '$\\gamma^2\\sigma_c^2 = \\ln(1.16)$.']"
        :solution="['Squaring, $e^{\\gamma^2 \\sigma_c^2} = 1 + 0.4^2 = 1.16$, so $\\gamma^2\\sigma_c^2 = \\ln 1.16 = 0.14842$.', '$\\gamma = \\sqrt{0.14842}/0.02 = 0.38526/0.02 \\approx 19.26$. The approximation $\\sigma(m)/E(m) \\approx \\gamma\\sigma_c$ would give $0.4/0.02 = 20$.']" />
      <ExerciseCard number="1.E" title="The risk-free rate with high risk aversion" difficulty="medium"
        prompt="Keep CRRA utility with $\gamma = 10$, $\beta = 0.99$ and lognormal consumption growth with mean $\mu_c = 0.02$ and $\sigma_c = 0.02$. Compute the net risk-free rate $R_f - 1 = 1/E(m) - 1$."
        :answer="1 / (0.99 * Math.exp(-0.2 + 0.02)) - 1" answer-label="$R_f - 1 =$"
        :hints="['$E m = \\beta \\exp(-\\gamma\\mu_c + \\gamma^2\\sigma_c^2/2)$.', '$-\\gamma\\mu_c + \\gamma^2\\sigma_c^2/2 = -0.2 + 0.02 = -0.18$.']"
        :solution="['$E m = 0.99\\, e^{-0.18} = 0.99 \\times 0.83527 = 0.82692$.', '$R_f = 1/0.82692 = 1.2093$, a net rate of about $20.9\\%$. High $\\gamma$ makes households very eager to smooth a growing consumption path, so they need a high interest rate to hold safe assets. The precautionary term $\\gamma^2\\sigma_c^2/2$ offsets only a small part of this.']" />
      <ExerciseCard number="1.F" title="Complete markets and risk sharing" difficulty="medium" reference="eq. 1.3.6"
        prompt="With complete markets, every household $i$ satisfies $Q(s_{t+1}|s_t) = \beta\, \dfrac{u'(c^i_{t+1}(s_{t+1}))}{u'(c^i_t(s_t))}\, \pi(s_{t+1}|s_t)$ with common $\beta$ and $\pi$. What does this imply?"
        :choices="['Every household consumes the same amount in every state.', 'The ratio $u\'(c^i_t)/u\'(c^j_t)$ is the same at every date and in every state, so individual consumption moves only with aggregate resources.', 'Each household consumes its own endowment.', 'State prices $Q$ equal the probabilities $\\pi$.']"
        :correct-choice="1"
        :hints="['Write the condition for two households $i$ and $j$ in the same state and divide one by the other.']"
        :solution="['Divide the first-order condition for household $i$ by the one for household $j$: $Q$, $\\beta$ and $\\pi$ cancel, leaving $u\'(c^i_{t+1})/u\'(c^j_{t+1}) = u\'(c^i_t)/u\'(c^j_t)$ for every $s_{t+1}$. The ratio of marginal utilities is constant.', 'Consumption levels can differ (A is wrong) because they depend on initial wealth. Idiosyncratic endowment risk is fully insured, so consumption does not track own endowment (C is wrong). $Q = \\beta\\pi$ (1.3.7) holds only when there is no aggregate risk, and even then $Q$ includes $\\beta$ (D is wrong).']" />
    </section>

  <EquationDrawer :chapter="1" />
  </div>
</template>

<script lang="ts">
const familyBranches = [
  { title: 'Permanent Income / LQ', chs: 'Ch. 2, 5', color: colors.cyan },
  { title: 'Asset Pricing (Lucas Tree)', chs: 'Ch. 13, 14', color: colors.yellow },
  { title: 'Precautionary Savings', chs: 'Ch. 17', color: colors.green },
  { title: 'Bewley / Aiyagari', chs: 'Ch. 18', color: colors.blue },
  { title: 'Optimal Taxation (Ramsey)', chs: 'Ch. 16, 20', color: colors.accent },
  { title: 'Credible Policies (APS)', chs: 'Ch. 24, 25', color: colors.magenta },
  { title: 'Seigniorage / Inflation', chs: 'Ch. 27', color: colors.red },
]
</script>

<style scoped>

/* Header */
.ch-header {
  border-bottom: 1px solid var(--border);
  padding-bottom: 20px;
}
.ch-num {
  font-size: 11px;
  color: var(--accent);
  font-weight: 700;
  letter-spacing: 0.08em;
  text-transform: uppercase;
  margin-bottom: 4px;
}
.ch-title {
  font-size: 26px;
  font-weight: 700;
  color: var(--text);
  margin-bottom: 6px;
}
.ch-subtitle {
  font-size: 14px;
  color: var(--muted);
}

/* Sections */
.section {
  display: flex;
  flex-direction: column;
  gap: 16px;
}
.section-title {
  font-size: 17px;
  font-weight: 600;
  color: var(--text);
}
.section-desc {
  font-size: 13px;
  color: var(--muted);
  line-height: 1.6;
}

/* Book Map */
.legend {
  display: flex;
  flex-wrap: wrap;
  gap: 12px;
}
.legend-item {
  display: flex;
  align-items: center;
  gap: 5px;
  font-size: 11px;
  color: var(--muted);
}
.legend-dot {
  width: 10px;
  height: 10px;
  border-radius: 50%;
  flex-shrink: 0;
}
.book-map-container {
  position: relative;
  width: 100%;
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: var(--radius-lg);
  overflow: hidden;
}
.book-map-svg {
  display: block;
  width: 100%;
}
.bm-tooltip {
  position: absolute;
  top: 12px;
  left: 12px;
  background: var(--panel);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 6px 10px;
  font-size: 12px;
  color: var(--text);
  pointer-events: none;
  display: flex;
  gap: 6px;
  align-items: center;
}

/* Euler Explorer */
.explorer-grid {
  display: grid;
  grid-template-columns: 300px 1fr;
  gap: 24px;
  align-items: start;
}
@media (max-width: 768px) {
  .explorer-grid { grid-template-columns: 1fr; }
}

.sliders-panel {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.result-box {
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 10px 14px;
  display: flex;
  flex-direction: column;
  gap: 6px;
}
.result-row {
  display: flex;
  justify-content: space-between;
  align-items: baseline;
  gap: 8px;
}
.result-label {
  font-size: 11px;
  color: var(--muted);
  font-family: var(--font-mono);
}
.result-val {
  font-size: 12px;
  color: var(--text);
}

.derived-eq {
  background: var(--panel);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 10px 12px;
  font-size: 12px;
  color: var(--muted);
}
.derived-label {
  font-size: 10px;
  text-transform: uppercase;
  letter-spacing: 0.05em;
  color: var(--dim);
  margin-bottom: 4px;
}
.mt-4 { margin-top: 4px; }

.chart-area {
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  overflow: hidden;
}
.chart-title-bar {
  padding: 8px 14px;
  font-size: 11px;
  font-weight: 600;
  color: var(--muted);
  border-bottom: 1px solid var(--border);
  text-transform: uppercase;
  letter-spacing: 0.06em;
}

/* Family Tree */
.family-tree {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 16px;
}
.tree-root {
  display: flex;
  justify-content: center;
}
.tree-node.root-node {
  background: var(--card);
  border: 2px solid var(--accent);
  border-radius: var(--radius);
  padding: 10px 18px;
  text-align: center;
  font-size: 12px;
  font-weight: 600;
  color: var(--text);
  line-height: 1.5;
}
.tree-branches {
  display: flex;
  flex-wrap: wrap;
  gap: 12px;
  justify-content: center;
}
.tree-branch {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 0;
}
.branch-connector {
  width: 1px;
  height: 16px;
  background: var(--border);
}
.branch-node {
  background: var(--panel);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 8px 12px;
  text-align: center;
  min-width: 130px;
  border-top-width: 2px;
}
.branch-title {
  font-size: 11px;
  font-weight: 600;
  margin-bottom: 2px;
}
.branch-ch {
  font-size: 10px;
  color: var(--dim);
}

/* New sections (visualizations, examples, exercises) */
.section-title { display: flex; align-items: center; gap: 12px; flex-wrap: wrap; }
.section-badge { font-size: 11px; font-weight: 600; background: #1a3a2a; color: #4ade80; padding: 2px 8px; border-radius: 4px; letter-spacing: .04em; }
.eq-row { display: flex; gap: 12px; flex-wrap: wrap; }
.eq-row > * { flex: 1 1 320px; }
.controls-row { display: flex; gap: 32px; align-items: flex-start; flex-wrap: wrap; }
.slider-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 8px 20px; min-width: 300px; flex: 1 1 380px; }
.stats-col { display: flex; flex-direction: column; gap: 10px; min-width: 220px; }
.stat-card { background: var(--card); border: 1px solid var(--border); border-radius: var(--radius); padding: 10px 14px; }
.stat-label { font-size: 11px; color: var(--muted); margin-bottom: 4px; }
.stat-val { font-size: 18px; font-family: var(--font-mono); font-weight: 600; }
.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; }
.ghost-btn { align-self: center; justify-self: start; background: transparent; border: 1px solid var(--border); color: var(--muted); border-radius: var(--radius); padding: 6px 12px; font-size: 12px; cursor: pointer; }
.ghost-btn:hover { color: var(--text); border-color: var(--accent); }
</style>