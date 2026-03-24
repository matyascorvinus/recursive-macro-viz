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
        label="Euler Equation (Ch. 1, eq. 1.1)"
        tag="1.1"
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
          latex="c_t = \left[\frac{r}{1+r}\right] E_t \sum_{j=0}^{\infty} \left(\frac{1}{1+r}\right)^j y_{t+j} + A_t"
          label="Permanent Income (LQ)"
          tag="1.3.5"
          description="Consumption = annuity value of expected lifetime income plus current wealth. Hall's random-walk result follows."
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
          latex="P(v) = \max_{c_s, w_s} \left[\bar{y}_s - c_s + \beta P(w_s)\right] \Pi_s"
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
</style>