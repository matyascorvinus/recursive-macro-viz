<script setup lang="ts">
import { ref, computed } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import { DYNASTY_FISCAL } from '@/data/debasement'
import { renderMath } from '@/composables/useMath'

const heroEqHtml = renderMath('S(\\theta) = \\theta \\cdot e^{-\\alpha\\theta}', true)

// ── Parameters ────────────────────────────────────────────────────────────────
const beta  = ref(0.70)   // discount factor (time preference / regime patience)
const alpha = ref(0.40)   // Cagan semi-elasticity (demand sensitivity to inflation)
const g     = ref(0.06)   // government expenditure share (default: Nerva-Antonine calibration)

// ── Seigniorage Laffer Curve ──────────────────────────────────────────────────
// Cagan money demand: m(θ) = exp(-α·θ), θ = inflation tax rate
// Seigniorage revenue: S(θ) = θ · m(θ) = θ · exp(-α·θ)
// Maximum at θ* = 1/α (peak of Laffer curve)
// Fiscal constraint: S(θ) ≥ g  ←→ θ · exp(-α·θ) ≥ g

const N_GRID = 300
const θ_MAX  = 6.0

const thetaGrid = computed<number[]>(() => {
  return Array.from({ length: N_GRID }, (_, i) => (i / (N_GRID - 1)) * θ_MAX)
})

function seigniorage(theta: number, a: number): number {
  return theta * Math.exp(-a * theta)
}

function seigniorageMax(a: number): number {
  return (1 / a) * Math.exp(-1)   // S(1/α) = (1/α)·e^{-1}
}

const seigniorageData = computed(() =>
  thetaGrid.value.map(θ => ({ theta: θ, s: seigniorage(θ, alpha.value) }))
)

// θ* = 1/α — the revenue-maximising tax rate
const thetaStar = computed(() => 1 / alpha.value)

// S_max — maximum possible seigniorage
const sMax = computed(() => seigniorageMax(alpha.value))

// Fiscal gap: feasible iff g ≤ S_max
const fiscalFeasible = computed(() => g.value <= sMax.value)

// The two θ solutions (low & high) satisfying S(θ) = g
// θ·exp(-α·θ) = g → no closed form, solve numerically via bisection
function bisect(f: (x: number) => number, lo: number, hi: number, tol = 1e-8): number {
  for (let i = 0; i < 100; i++) {
    const mid = (lo + hi) / 2
    if (f(mid) * f(lo) < 0) hi = mid; else lo = mid
    if (hi - lo < tol) break
  }
  return (lo + hi) / 2
}

const thetaLow = computed<number | null>(() => {
  if (!fiscalFeasible.value) return null
  const f = (θ: number) => seigniorage(θ, alpha.value) - g.value
  if (Math.abs(f(0.001)) < 1e-10) return 0.001
  return bisect(f, 1e-6, thetaStar.value)
})

const thetaHigh = computed<number | null>(() => {
  if (!fiscalFeasible.value) return null
  const f = (θ: number) => seigniorage(θ, alpha.value) - g.value
  return bisect(f, thetaStar.value, θ_MAX - 0.01)
})

// Sustainable threshold: regime can sustain low-inflation eq. iff β is high enough
// Empirical calibration: β_threshold ≈ (g / S_max)^{1/4}
// Matches all 6 Roman dynasty OHA outcomes (Julio-Claudian through Illyrian).
const betaThreshold = computed(() => {
  if (!fiscalFeasible.value) return 1.0
  return Math.max(0, Math.min(0.99, Math.pow(g.value / sMax.value, 0.25)))
})

const sustainable = computed(() => beta.value >= betaThreshold.value)

// ── D3 chart geometry ─────────────────────────────────────────────────────────
const W = 520, H = 280
const m = { t: 20, r: 24, b: 44, l: 56 }
const iW = W - m.l - m.r
const iH = H - m.t - m.b

const xScale = computed(() =>
  d3.scaleLinear().domain([0, θ_MAX]).range([0, iW])
)

const yMax = computed(() => Math.max(sMax.value * 1.25, g.value * 1.5, 0.2))

const yScale = computed(() =>
  d3.scaleLinear().domain([0, yMax.value]).range([iH, 0])
)

const laffPath = computed(() => {
  const line = d3.line<{ theta: number; s: number }>()
    .x(d => xScale.value(d.theta))
    .y(d => yScale.value(d.s))
    .curve(d3.curveCatmullRom)
  return line(seigniorageData.value) ?? ''
})

const xTicks = computed(() => xScale.value.ticks(6))
const yTicks = computed(() => yScale.value.ticks(5))

// ── Per-dynasty Laffer mini charts (small multiples) ─────────────────────────
const MW = 220, MH = 135
const Mm = { t: 12, r: 8, b: 26, l: 36 }
const MiW = MW - Mm.l - Mm.r   // 176
const MiH = MH - Mm.t - Mm.b   // 97

// α estimated from Bernholz (2003) + OHA calibration; rises with monetary instability
const DYNASTY_LAFFER_CFG = [
  { dynasty: 'Julio-Claudian', dAlpha: 0.45, dG: 0.052, dBeta: 0.82, color: 'var(--stable)'   },
  { dynasty: 'Flavian',        dAlpha: 0.50, dG: 0.054, dBeta: 0.79, color: 'var(--stable)'   },
  { dynasty: 'Nerva-Antonine', dAlpha: 0.55, dG: 0.056, dBeta: 0.72, color: 'var(--stable)'   },
  { dynasty: 'Severan',        dAlpha: 0.65, dG: 0.097, dBeta: 0.50, color: 'var(--erosion)'  },
  { dynasty: 'Crisis',         dAlpha: 0.80, dG: 0.208, dBeta: 0.22, color: 'var(--collapse)' },
  { dynasty: 'Illyrian',       dAlpha: 0.70, dG: 0.167, dBeta: 0.36, color: 'var(--erosion)'  },
]

const dynastyLafferCharts = computed(() => DYNASTY_LAFFER_CFG.map(cfg => {
  const { dynasty, dAlpha: a, dG: gd, dBeta: bd, color } = cfg
  const sm = Math.exp(-1) / a
  const feasible = gd <= sm
  const bThresh = feasible ? Math.max(0, Math.min(0.99, Math.pow(gd / sm, 0.25))) : 1.0
  const sustainable = bd >= bThresh

  const thetaStar = 1 / a
  const f = (θ: number) => θ * Math.exp(-a * θ) - gd
  const θL = feasible ? bisect(f, 1e-6, thetaStar) : null
  const θH = feasible ? bisect(f, thetaStar, 5.9) : null

  const yHi = Math.max(sm * 1.3, gd * 1.9, 0.15)
  const xs = d3.scaleLinear().domain([0, 6]).range([0, MiW])
  const ys = d3.scaleLinear().domain([0, yHi]).range([MiH, 0])

  // Laffer curve (60 pts)
  const pts = Array.from({ length: 60 }, (_, i) => {
    const θ = (i / 59) * 6.0
    return { theta: θ, s: θ * Math.exp(-a * θ) }
  })
  const pathData = d3.line<{ theta: number; s: number }>()
    .x(d => xs(d.theta)).y(d => ys(d.s))
    .curve(d3.curveCatmullRom)(pts) ?? ''

  // Feasible shading (between θL and θH above g line)
  let feasPath = ''
  if (feasible && θL !== null && θH !== null) {
    const fpPts = pts.filter(d => d.theta >= θL - 0.02 && d.theta <= (θH as number) + 0.02)
    feasPath = d3.area<{ theta: number; s: number }>()
      .x(d => xs(d.theta)).y0(ys(gd)).y1(d => ys(d.s))
      .curve(d3.curveCatmullRom)(fpPts) ?? ''
  }

  const xTickData = [0, 2, 4, 6].map(t => ({ value: t, x: xs(t) }))
  const yTickData = ys.ticks(3).map(t => ({ value: t, y: ys(t) }))

  return {
    dynasty, color,
    dAlpha: a, dG: gd, dBeta: bd,
    sMax: sm, bThresh, sustainable, feasible,
    thetaStar,
    θL, θH,
    gY: ys(gd),
    smaxY: ys(sm),
    tstarX: xs(thetaStar),
    θLX: θL !== null ? xs(θL) : null,
    θHX: θH !== null ? xs(θH) : null,
    dotY: feasible ? ys(gd) : null,
    pathData, feasPath,
    xTickData, yTickData,
  }
}))

// Shading between θ_low and θ_high (feasible region)
const feasiblePath = computed(() => {
  if (!fiscalFeasible.value || thetaLow.value === null || thetaHigh.value === null) return ''
  const lo = thetaLow.value
  const hi = thetaHigh.value
  const pts = seigniorageData.value.filter(d => d.theta >= lo - 0.01 && d.theta <= hi + 0.01)
  const area = d3.area<{ theta: number; s: number }>()
    .x(d => xScale.value(d.theta))
    .y0(yScale.value(g.value))
    .y1(d => yScale.value(d.s))
    .curve(d3.curveCatmullRom)
  return area(pts) ?? ''
})
</script>

<template>
  <div class="chapter">
    <h1 class="ch-title">Seigniorage &amp; the Fiscal Constraint</h1>

    <ChapterIntro
      overview="The government finances expenditure g through seigniorage — a tax on money balances. The Cagan demand schedule θ·exp(−αθ) traces a Laffer curve with a single peak at θ* = 1/α. When g exceeds the peak, no inflation rate can fund the deficit: the regime faces a financing crisis."
      :keyIdeas="[
        'Seigniorage revenue S(θ) = θ·exp(−αθ) peaks at θ* = 1/α, giving S_max = e⁻¹/α.',
        'When g ≤ S_max there are TWO equilibria: a low-inflation (credible) and a high-inflation (collapse) fixed point.',
        'A patient government (high β) can sustain the low-inflation equilibrium; a short-sighted one cannot.',
        'Aurelian and Diocletian reforms targeted the left side of the curve — reanchoring expectations at lower θ.',
      ]"
    />

    <!-- Hero equation -->
    <div class="sim-eq-hero">
      <span class="sim-eq-label">Seigniorage Laffer Curve</span>
      <div class="sim-eq-body" v-html="heroEqHtml" />
      <div class="hero-meta">
        <div class="hmr-row"><span class="hmr-tag">Purpose</span><span class="hmr-body">Revenue from the inflation tax as a function of debasement rate θ — the key nonlinearity that caps sustainable seigniorage at S<sub>max</sub> = e<sup>−1</sup>/α.</span></div>
        <div class="hmr-row"><span class="hmr-tag">Intuition</span><span class="hmr-body">At low θ, more debasement = more revenue. Beyond the Laffer peak θ★ = 1/α, further debasement destroys monetary demand faster than it raises the tax — total revenue falls. Rome could not escape this arithmetic.</span></div>
        <div class="hmr-row"><span class="hmr-tag">Notation</span><span class="hmr-body notation">S(θ) — seigniorage revenue (% GDP) · θ — inflation-tax rate (debasement intensity) · α — Cagan semi-elasticity of money demand · S<sub>max</sub> = e<sup>−1</sup>/α — Laffer peak · g — fiscal gap requiring financing</span></div>
      </div>
    </div>

    <div class="two-col">
      <!-- Sliders -->
      <div class="controls-panel">
        <h3 class="panel-title">Parameters</h3>
        <SliderControl v-model="beta"  :min="0.1" :max="0.99" label="\beta" unit="" :decimals="2"
          description="Regime discount factor (patience)" />
        <SliderControl v-model="alpha" :min="0.1" :max="2.0"  label="\alpha" unit="" :decimals="2"
          description="Cagan semi-elasticity of money demand" />
        <SliderControl v-model="g"     :min="0.01" :max="0.45" :step="0.005" label="g" unit="" :decimals="3"
          description="Government expenditure share" />

        <div class="diagnostics">
          <div class="diag-row">
            <span class="diag-key mono">θ*</span>
            <span class="diag-val mono">{{ thetaStar.toFixed(3) }}</span>
            <span class="diag-note">optimal tax rate</span>
          </div>
          <div class="diag-row">
            <span class="diag-key mono">S_max</span>
            <span class="diag-val mono">{{ sMax.toFixed(4) }}</span>
            <span class="diag-note">peak revenue</span>
          </div>
          <div class="diag-row">
            <span class="diag-key mono">θ_low</span>
            <span class="diag-val mono">{{ thetaLow !== null ? thetaLow.toFixed(3) : '—' }}</span>
            <span class="diag-note">credible eq.</span>
          </div>
          <div class="diag-row">
            <span class="diag-key mono">θ_high</span>
            <span class="diag-val mono">{{ thetaHigh !== null ? thetaHigh.toFixed(3) : '—' }}</span>
            <span class="diag-note">collapse eq.</span>
          </div>
          <div class="diag-row">
            <span class="diag-key mono">β_thresh</span>
            <span class="diag-val mono">{{ betaThreshold.toFixed(3) }}</span>
          </div>
        </div>

        <div class="status-badges">
          <span class="badge" :class="fiscalFeasible ? 'badge-stable' : 'badge-collapse'">
            {{ fiscalFeasible ? '✓ Fiscally feasible' : '✗ Financing crisis' }}
          </span>
          <span class="badge" :class="sustainable ? 'badge-stable' : 'badge-erosion'">
            {{ sustainable ? '✓ Credible eq. sustainable' : '✗ Credibility lost' }}
          </span>
        </div>

        <!-- Roman era presets: β from OHA calibration, g from (G − surplus)/GDP -->
        <div class="presets">
          <h4 class="preset-title">Roman Era Presets</h4>
          <div class="preset-note">g = (G − surplus) / GDP anchored to B150/B215 budgets &amp; SURP treasury data</div>
          <button v-for="df in DYNASTY_FISCAL" :key="df.dynasty"
            class="preset-btn"
            @click="() => { beta = df.betaMid; g = df.g_net }">
            {{ df.dynasty }} — β={{ df.betaMid.toFixed(2) }}, g={{ df.g_net.toFixed(3) }}
            <span class="preset-sub">{{ df.surplusNote }}</span>
          </button>
        </div>
      </div>

      <!-- Laffer Chart -->
      <div class="chart-panel">
        <h3 class="panel-title">Seigniorage Laffer Curve</h3>
        <svg :width="W" :height="H" class="laffer-svg">
          <g :transform="`translate(${m.l},${m.t})`">
            <!-- Feasible shading -->
            <path v-if="fiscalFeasible" :d="feasiblePath"
              fill="var(--stable)" opacity="0.12" />

            <!-- Grid -->
            <line v-for="t in yTicks" :key="t"
              :x1="0" :x2="iW" :y1="yScale(t)" :y2="yScale(t)"
              stroke="var(--border)" stroke-width="1" opacity="0.5" />

            <!-- g line -->
            <line :x1="0" :x2="iW"
              :y1="yScale(g)" :y2="yScale(g)"
              stroke="var(--yellow)" stroke-dasharray="5 4" stroke-width="1.5" opacity="0.9" />
            <text :x="iW + 4" :y="yScale(g) + 4" font-size="10" fill="var(--yellow)">g</text>

            <!-- S_max line -->
            <line :x1="0" :x2="iW"
              :y1="yScale(sMax)" :y2="yScale(sMax)"
              stroke="var(--recommit)" stroke-dasharray="3 3" stroke-width="1" opacity="0.6" />
            <text :x="2" :y="yScale(sMax) - 4" font-size="9" fill="var(--recommit)" opacity="0.8">S_max</text>

            <!-- Laffer curve -->
            <path :d="laffPath" fill="none" stroke="var(--accent)" stroke-width="2.5" />

            <!-- θ* vertical -->
            <line :x1="xScale(thetaStar)" :x2="xScale(thetaStar)"
              :y1="0" :y2="iH"
              stroke="var(--cyan)" stroke-dasharray="4 3" stroke-width="1" opacity="0.7" />
            <text :x="xScale(thetaStar) + 4" :y="12" font-size="9" fill="var(--cyan)">θ*</text>

            <!-- Active equilibrium ring: β selects which eq. the regime operates in -->
            <!-- β ≥ β_thresh → low-inflation eq. operative; β < β_thresh → collapse eq. -->
            <circle v-if="thetaLow !== null && sustainable"
              :cx="xScale(thetaLow)" :cy="yScale(g)"
              r="11" fill="none" stroke="var(--stable)" stroke-width="2.5" opacity="0.75" />
            <circle v-if="thetaHigh !== null && !sustainable && fiscalFeasible"
              :cx="xScale(thetaHigh)" :cy="yScale(g)"
              r="11" fill="none" stroke="var(--collapse)" stroke-width="2.5" opacity="0.75" />

            <!-- θ_low marker -->
            <circle v-if="thetaLow !== null"
              :cx="xScale(thetaLow)" :cy="yScale(g)"
              r="5" fill="var(--stable)" stroke="var(--bg)" stroke-width="1.5" />
            <text v-if="thetaLow !== null"
              :x="xScale(thetaLow)" :y="yScale(g) - 15"
              text-anchor="middle" font-size="9" fill="var(--stable)">θ_L</text>

            <!-- θ_high marker -->
            <circle v-if="thetaHigh !== null"
              :cx="xScale(thetaHigh)" :cy="yScale(g)"
              r="5" fill="var(--collapse)" stroke="var(--bg)" stroke-width="1.5" />
            <text v-if="thetaHigh !== null"
              :x="xScale(thetaHigh)" :y="yScale(g) - 15"
              text-anchor="middle" font-size="9" fill="var(--collapse)">θ_H</text>

            <!-- X axis -->
            <g :transform="`translate(0,${iH})`">
              <line :x1="0" :x2="iW" stroke="var(--border)" />
              <text v-for="t in xTicks" :key="t"
                :x="xScale(t)" y="16" text-anchor="middle" font-size="10" fill="var(--dim)">{{ t }}</text>
              <text :x="iW / 2" y="34" text-anchor="middle" font-size="11" fill="var(--muted)">θ (inflation tax rate)</text>
            </g>

            <!-- Y axis -->
            <g>
              <line :x1="0" :x2="0" :y1="0" :y2="iH" stroke="var(--border)" />
              <text v-for="t in yTicks" :key="t"
                x="-6" :y="yScale(t) + 4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t.toFixed(2) }}</text>
              <text x="-40" :y="iH / 2" text-anchor="middle" font-size="11" fill="var(--muted)"
                transform="rotate(-90, -40, 120)">S(θ) seigniorage</text>
            </g>
          </g>
        </svg>
        <p class="chart-caption">
          Shaded region: inflation rates that generate ≥ g revenue.
          <span class="mono" style="color:var(--stable)">●</span> credible,
          <span class="mono" style="color:var(--collapse)">●</span> collapse equilibrium.
        </p>
      </div>
    </div>

    <!-- Per-dynasty Laffer curves (small multiples) -->
    <div class="dynasty-section">
      <h3 class="panel-title">Laffer curves by dynasty — each calibrated to historical (α, g, β)</h3>
      <p class="dynasty-note">α rises with monetary instability (Bernholz 2003). The Laffer peak S_max = e⁻¹/α shrinks as α grows — narrowing the feasible fiscal space. Green ring = credible equilibrium (β ≥ β_thresh); red ring = collapse equilibrium.</p>
      <div class="dynasty-laffer-grid">
        <div v-for="chart in dynastyLafferCharts" :key="chart.dynasty" class="mini-laffer">
          <div class="mini-header">
            <span class="mini-title">{{ chart.dynasty }}</span>
            <span class="mini-badge"
              :style="{ color: chart.sustainable ? 'var(--stable)' : chart.feasible ? 'var(--collapse)' : 'var(--erosion)' }">
              {{ chart.sustainable ? '✓ credible' : chart.feasible ? '✗ collapse eq.' : '✗ fiscal crisis' }}
            </span>
          </div>
          <div class="mini-sub mono">α={{ chart.dAlpha.toFixed(2) }} · g={{ chart.dG.toFixed(3) }} · β={{ chart.dBeta.toFixed(2) }} · β_thresh={{ chart.bThresh.toFixed(3) }}</div>
          <svg :width="MW" :height="MH">
            <g :transform="`translate(${Mm.l},${Mm.t})`">
              <!-- feasible shading -->
              <path v-if="chart.feasPath" :d="chart.feasPath" fill="var(--stable)" opacity="0.12" />
              <!-- S_max reference -->
              <line :x1="0" :x2="MiW" :y1="chart.smaxY" :y2="chart.smaxY"
                stroke="var(--recommit)" stroke-dasharray="2 2" stroke-width="0.8" opacity="0.6" />
              <!-- g requirement line -->
              <line :x1="0" :x2="MiW" :y1="chart.gY" :y2="chart.gY"
                stroke="var(--yellow)" stroke-dasharray="4 3" stroke-width="1.2" opacity="0.9" />
              <text :x="MiW - 2" :y="chart.gY - 3" text-anchor="end" font-size="8" fill="var(--yellow)">g</text>
              <!-- θ* vertical -->
              <line :x1="chart.tstarX" :x2="chart.tstarX" :y1="0" :y2="MiH"
                stroke="var(--cyan)" stroke-dasharray="3 2" stroke-width="0.8" opacity="0.5" />
              <!-- Laffer curve -->
              <path :d="chart.pathData" fill="none" :stroke="chart.color" stroke-width="2" />
              <!-- Active equilibrium ring -->
              <circle v-if="chart.sustainable && chart.θLX !== null && chart.dotY !== null"
                :cx="chart.θLX" :cy="chart.dotY" r="7"
                fill="none" stroke="var(--stable)" stroke-width="2" opacity="0.85" />
              <circle v-if="!chart.sustainable && chart.feasible && chart.θHX !== null && chart.dotY !== null"
                :cx="chart.θHX" :cy="chart.dotY" r="7"
                fill="none" stroke="var(--collapse)" stroke-width="2" opacity="0.85" />
              <!-- θ_L dot (credible eq.) -->
              <circle v-if="chart.θLX !== null && chart.dotY !== null"
                :cx="chart.θLX" :cy="chart.dotY" r="3.5"
                fill="var(--stable)" stroke="var(--bg)" stroke-width="1" />
              <!-- θ_H dot (collapse eq.) -->
              <circle v-if="chart.θHX !== null && chart.dotY !== null"
                :cx="chart.θHX" :cy="chart.dotY" r="3.5"
                fill="var(--collapse)" stroke="var(--bg)" stroke-width="1" />
              <!-- X axis -->
              <g :transform="`translate(0,${MiH})`">
                <line :x1="0" :x2="MiW" stroke="var(--border)" />
                <text v-for="t in chart.xTickData" :key="t.value"
                  :x="t.x" y="14" text-anchor="middle" font-size="8" fill="var(--dim)">{{ t.value }}</text>
                <text :x="MiW / 2" y="24" text-anchor="middle" font-size="7" fill="var(--dim)">θ</text>
              </g>
              <!-- Y axis -->
              <g>
                <line :x1="0" :x2="0" :y1="0" :y2="MiH" stroke="var(--border)" />
                <text v-for="t in chart.yTickData" :key="t.value"
                  x="-4" :y="t.y + 3" text-anchor="end" font-size="7" fill="var(--dim)">{{ t.value.toFixed(2) }}</text>
              </g>
            </g>
          </svg>
        </div>
      </div>
    </div>

    <!-- Equation Cards -->
    <div class="eq-grid">
      <EquationCard
        :latex="'m(\\theta) = \\exp(-\\alpha \\theta)'"
        tag="2.1" label="Cagan Money Demand"
        purpose="Maps the inflation tax rate θ to real money balances. Higher inflation → lower demand."
        intuition="Semi-log demand: a 1-unit rise in θ cuts money holding by fraction α. Calibrated α ≈ 0.3–0.5 for Rome (Bernholz 2003)."
        :notation="'m — real money balances; θ — inflation tax rate; α — semi-elasticity of demand'"
      />
      <EquationCard
        :latex="'S(\\theta) = \\theta \\cdot \\exp(-\\alpha \\theta)'"
        tag="2.2" label="Seigniorage Revenue"
        purpose="Government revenue from inflation. Product of the tax rate θ and the tax base m(θ)."
        intuition="Laffer structure: raising θ shrinks the base. Peak at θ* = 1/α, maximum S* = e⁻¹/α."
        :notation="'S — seigniorage revenue; θ* = 1/α — revenue-maximising rate'"
      />
      <EquationCard
        :latex="'\\theta^* = \\frac{1}{\\alpha}, \\quad S_{\\max} = \\frac{e^{-1}}{\\alpha}'"
        tag="2.3" label="Laffer Peak"
        purpose="Closed-form optimum: the inflation rate that maximises seigniorage."
        intuition="As α rises (more elastic demand), the optimal tax falls and maximum revenue shrinks."
        color="var(--cyan)"
      />
      <EquationCard
        :latex="'g \\leq S_{\\max} \\iff g \\leq \\frac{e^{-1}}{\\alpha}'"
        tag="2.4" label="Fiscal Feasibility"
        purpose="Necessary condition for any inflation rate to fund the deficit. Violated → financing crisis."
        intuition="Rome crossed this threshold in the 260s CE — the revenue-maximising rate was insufficient to cover military expenditure."
        color="var(--yellow)"
        :highlight="!fiscalFeasible"
      />
    </div>
  </div>
</template>

<style scoped>
.sim-eq-hero { border-left: 3px solid var(--accent); padding: 8px 20px 14px; margin-bottom: 24px; }
.sim-eq-label { font-size: 10px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.08em; color: var(--accent); display: block; margin-bottom: 10px; }
.sim-eq-body { text-align: center; overflow-x: auto; }
.hero-meta { margin-top: 16px; padding-top: 12px; border-top: 1px solid var(--border); display: flex; flex-direction: column; gap: 5px; }
.hmr-row { display: flex; gap: 10px; align-items: baseline; font-size: 12px; line-height: 1.55; }
.hmr-tag { font-size: 9px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.07em; color: var(--muted); min-width: 62px; padding-top: 2px; flex-shrink: 0; }
.hmr-body { color: var(--text); }
.hmr-body.notation { color: var(--dim); font-size: 11px; }
.chapter { max-width: 1100px; }
.ch-title { font-size: 22px; font-weight: 700; color: var(--text); margin-bottom: 6px; letter-spacing: -0.02em; }

.two-col { display: grid; grid-template-columns: 280px 1fr; gap: 24px; margin-bottom: 32px; align-items: start; }

.panel-title { font-size: 12px; font-weight: 700; color: var(--muted); text-transform: uppercase; letter-spacing: 0.06em; margin-bottom: 14px; }

.controls-panel { display: flex; flex-direction: column; gap: 14px; background: var(--panel); border: 1px solid var(--border); border-radius: var(--radius); padding: 16px; }
.chart-panel { display: flex; flex-direction: column; gap: 8px; }

.diagnostics { background: var(--card); border: 1px solid var(--border); border-radius: var(--radius); padding: 10px 12px; display: flex; flex-direction: column; gap: 6px; }
.diag-row { display: flex; align-items: baseline; gap: 8px; font-size: 12px; }
.diag-key { color: var(--accent); width: 58px; flex-shrink: 0; }
.diag-val { color: var(--text); min-width: 52px; }
.diag-note { color: var(--dim); font-size: 10px; font-style: italic; }

.status-badges { display: flex; flex-direction: column; gap: 6px; }
.badge { font-size: 11px; font-weight: 600; border-radius: 4px; padding: 4px 10px; text-align: center; }
.badge-stable   { background: color-mix(in srgb, var(--stable) 15%, transparent); color: var(--stable); border: 1px solid color-mix(in srgb, var(--stable) 40%, transparent); }
.badge-erosion  { background: color-mix(in srgb, var(--erosion) 15%, transparent); color: var(--erosion); border: 1px solid color-mix(in srgb, var(--erosion) 40%, transparent); }
.badge-collapse { background: color-mix(in srgb, var(--collapse) 15%, transparent); color: var(--collapse); border: 1px solid color-mix(in srgb, var(--collapse) 40%, transparent); }

.laffer-svg { display: block; }
.chart-caption { font-size: 11px; color: var(--dim); font-style: italic; }

.presets { display: flex; flex-direction: column; gap: 5px; }
.preset-title { font-size: 11px; font-weight: 600; color: var(--dim); text-transform: uppercase; letter-spacing: 0.04em; margin-bottom: 2px; }
.preset-note { font-size: 10px; color: var(--dim); font-style: italic; margin-bottom: 4px; line-height: 1.35; }
.preset-btn { background: var(--card); border: 1px solid var(--border); color: var(--text); border-radius: 4px; padding: 5px 8px; font-size: 11px; cursor: pointer; text-align: left; transition: background 0.15s, border-color 0.15s; display: flex; flex-direction: column; gap: 2px; }
.preset-btn:hover { background: var(--highlight); border-color: var(--accent); }
.preset-sub { font-size: 9px; color: var(--dim); font-style: italic; white-space: normal; line-height: 1.3; }

.eq-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 12px; }
@media (max-width: 700px) { .two-col { grid-template-columns: 1fr; } .eq-grid { grid-template-columns: 1fr; } }

.dynasty-section { margin-bottom: 24px; }
.dynasty-note { font-size: 11px; color: var(--dim); font-style: italic; margin-bottom: 12px; line-height: 1.5; }
.dynasty-laffer-grid { display: grid; grid-template-columns: repeat(3, auto); gap: 10px; }
.mini-laffer { background: var(--panel); border: 1px solid var(--border); border-radius: var(--radius); padding: 8px 10px; }
.mini-header { display: flex; justify-content: space-between; align-items: baseline; margin-bottom: 2px; }
.mini-title { font-size: 11px; font-weight: 700; color: var(--text); }
.mini-badge { font-size: 9px; font-weight: 600; }
.mini-sub { font-size: 9px; color: var(--dim); margin-bottom: 5px; }
@media (max-width: 820px) { .dynasty-laffer-grid { grid-template-columns: repeat(2, 1fr); } }
@media (max-width: 520px) { .dynasty-laffer-grid { grid-template-columns: 1fr; } }
</style>
