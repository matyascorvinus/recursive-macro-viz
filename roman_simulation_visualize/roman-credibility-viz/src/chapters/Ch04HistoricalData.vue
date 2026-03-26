<script setup lang="ts">
import { ref, computed } from 'vue'
import * as d3 from 'd3'
import ChapterIntro from '@/components/ChapterIntro.vue'
import EquationCard from '@/components/EquationCard.vue'
import { FINENESS_DATA, REGIME_BANDS, H_T_DATA, DYNASTY_FISCAL, type DebasementPoint, type RegimeBand, type HtPoint } from '@/data/debasement'

// ── UI state ──────────────────────────────────────────────────────────────────
const showBands     = ref(true)
const showEmperors  = ref(false)
const highlightRegime = ref<string | null>(null)

// ── Chart dimensions ──────────────────────────────────────────────────────────
const W = 740, H = 320
const m = { t: 20, r: 20, b: 48, l: 60 }
const iW = W - m.l - m.r
const iH = H - m.t - m.b

const YEAR_MIN = -27
const YEAR_MAX = 305

// ── D3 scales ─────────────────────────────────────────────────────────────────
const xScale = computed(() =>
  d3.scaleLinear().domain([YEAR_MIN, YEAR_MAX]).range([0, iW])
)

const yScale = computed(() =>
  d3.scaleLinear().domain([0, 105]).range([iH, 0])
)

// ── Regime color map ──────────────────────────────────────────────────────────
const REGIME_COLOR: Record<string, string> = {
  stable:   'var(--stable)',
  erosion:  'var(--erosion)',
  collapse: 'var(--collapse)',
  recommit: 'var(--recommit)',
}

// ── Fineness line path ────────────────────────────────────────────────────────
const linePath = computed(() => {
  const line = d3.line<DebasementPoint>()
    .x(d => xScale.value(d.year))
    .y(d => yScale.value(d.fineness))
    .curve(d3.curveCatmullRom.alpha(0.5))
  return line(FINENESS_DATA) ?? ''
})

// ── Coloured segments (per regime) ───────────────────────────────────────────
const segments = computed(() => {
  const result: Array<{ d: string; regime: string }> = []
  const pts = FINENESS_DATA
  for (let i = 0; i < pts.length - 1; i++) {
    const p0 = pts[i], p1 = pts[i + 1]
    const seg = d3.line<[number, number]>()
      .x(d => xScale.value(d[0]))
      .y(d => yScale.value(d[1]))
      .curve(d3.curveCatmullRom)
    result.push({
      d: seg([[p0.year, p0.fineness], [p1.year, p1.fineness]]) ?? '',
      regime: p0.regime,
    })
  }
  return result
})

// ── Regime band rects ─────────────────────────────────────────────────────────
const bandRects = computed(() =>
  REGIME_BANDS.map((b: RegimeBand) => ({
    x:      xScale.value(b.start),
    width:  xScale.value(b.end) - xScale.value(b.start),
    regime: b.regime,
    label:  b.label,
    midX:   xScale.value((b.start + b.end) / 2),
  }))
)

// ── Data point circles ────────────────────────────────────────────────────────
const circles = computed(() =>
  FINENESS_DATA.map((d: DebasementPoint) => ({
    cx: xScale.value(d.year),
    cy: yScale.value(d.fineness),
    regime: d.regime,
    emperor: d.emperor,
    dynasty: d.dynasty,
    year: d.year,
    fineness: d.fineness,
  }))
)

// ── Axis ticks ────────────────────────────────────────────────────────────────
const xTicks = computed(() => {
  const ticks = []
  for (let y = -27; y <= 305; y += 50) ticks.push(y)
  return ticks
})

const yTicks = computed(() => [0, 20, 40, 60, 80, 100])

// ── Key events ────────────────────────────────────────────────────────────────
interface KeyEvent { year: number; label: string; color: string }
const KEY_EVENTS: KeyEvent[] = [
  { year:  64, label: 'Great Fire\n(Nero)',    color: 'var(--erosion)'  },
  { year: 161, label: 'M. Aurelius',           color: 'var(--erosion)'  },
  { year: 212, label: 'Caracalla\nEdict',      color: 'var(--collapse)' },
  { year: 235, label: 'Crisis begins',         color: 'var(--collapse)' },
  { year: 274, label: "Aurelian's\nReform",    color: 'var(--recommit)' },
  { year: 301, label: "Edict on\nPrices",      color: 'var(--recommit)' },
]

// ── Summary statistics ────────────────────────────────────────────────────────
const avgByRegime = computed(() => {
  const acc: Record<string, number[]> = {}
  FINENESS_DATA.forEach(d => {
    if (!acc[d.regime]) acc[d.regime] = []
    acc[d.regime].push(d.fineness)
  })
  return Object.entries(acc).map(([regime, vals]) => ({
    regime,
    avg: vals.reduce((a, b) => a + b, 0) / vals.length,
    min: Math.min(...vals),
    max: Math.max(...vals),
  }))
})

// ── h_t chart: inverse money growth proxy ────────────────────────────────────
// h_t = agNorm[t] / agNorm[t-1]  (silver per denarius-equiv, current/previous)
// h < 1 → debasement; h > 1 → recommitment
// Cap display at H_CAP to exclude the Diocletian argenteus outlier (new denomination)
const H_CAP = 3.0
const HW = 740, HH = 210
const hm = { t: 20, r: 20, b: 44, l: 60 }
const hiW = HW - hm.l - hm.r
const hiH = HH - hm.t - hm.b

const hxScale = computed(() =>
  d3.scaleLinear().domain([YEAR_MIN, YEAR_MAX]).range([0, hiW])
)
const hyScale = computed(() =>
  d3.scaleLinear().domain([0, H_CAP]).range([hiH, 0])
)
const hxTicks = computed(() => {
  const ticks = []
  for (let y = -27; y <= 305; y += 50) ticks.push(y)
  return ticks
})
const hyTicks = computed(() => [0, 0.5, 1.0, 1.5, 2.0, 2.5, 3.0])

// Map coin type to a display color category
function hBarColor(pt: HtPoint): string {
  if (pt.isDenomSwitch) return 'var(--dim)'
  if (pt.h >= 1.0) return 'var(--recommit)'
  if (pt.h >= 0.85) return 'var(--erosion)'
  return 'var(--collapse)'
}

const hBars = computed(() =>
  H_T_DATA
    .filter(pt => pt.year >= YEAR_MIN && pt.year <= YEAR_MAX)
    .map(pt => {
      const hCapped = Math.min(pt.h, H_CAP)
      const yTop    = hyScale.value(hCapped)
      const yOne    = hyScale.value(1.0)
      return {
        x:      hxScale.value(pt.yearPrev),
        width:  Math.max(2, hxScale.value(pt.year) - hxScale.value(pt.yearPrev) - 1),
        yTop,
        yOne,
        height: Math.abs(yOne - yTop),
        aboveOne: pt.h >= 1.0,
        capped:   pt.h > H_CAP,
        color:    hBarColor(pt),
        pt,
      }
    })
)
</script>

<template>
  <div class="chapter">
    <h1 class="ch-title">Historical Debasement Record</h1>

    <ChapterIntro
      overview="The denarius silver content traces a 330-year arc from near-purity (97%) under Augustus to near-worthlessness (2–5%) in the late third century. The data reveal four distinct monetary regimes, each corresponding to a different equilibrium in the Chang model."
      :keyIdeas="[
        'Stable era (27 BCE – 64 CE): Fineness maintained at 90–98%. Consistent with high-β regime: Ramsey equilibrium is sustainable.',
        'Erosion phase (64–215 CE): Gradual decline driven by military expenditures, with partial Flavian-era recommitment.',
        'Collapse (215–274 CE): Third-century crisis — fineness falls to 2%. β collapses below the threshold for any sustainable equilibrium.',
        'Recommitment (274–305 CE): Aurelian and Diocletian reforms pushed fineness back to ~5%, but credibility was not fully restored.',
      ]"
    />

    <!-- Controls -->
    <div class="chart-controls">
      <label class="toggle-label">
        <input type="checkbox" v-model="showBands" />
        <span>Regime bands</span>
      </label>
      <label class="toggle-label">
        <input type="checkbox" v-model="showEmperors" />
        <span>Data labels</span>
      </label>
      <div class="regime-legend">
        <span v-for="(color, r) in REGIME_COLOR" :key="r"
          class="legend-item"
          :class="{ dimmed: highlightRegime !== null && highlightRegime !== r }"
          @mouseenter="highlightRegime = r"
          @mouseleave="highlightRegime = null">
          <span class="legend-dot" :style="{ background: color }" />
          <span class="legend-label">{{ r }}</span>
        </span>
      </div>
    </div>

    <!-- Main chart -->
    <div class="chart-wrap">
      <svg :width="W" :height="H" class="history-svg">
        <defs>
          <clipPath id="chart-clip">
            <rect :x="0" :y="0" :width="iW" :height="iH + 4" />
          </clipPath>
        </defs>
        <g :transform="`translate(${m.l},${m.t})`">
          <!-- Regime background bands -->
          <g v-if="showBands" clip-path="url(#chart-clip)">
            <rect v-for="(b, i) in bandRects" :key="i"
              :x="b.x" :y="0" :width="b.width" :height="iH"
              :fill="REGIME_COLOR[b.regime]"
              :opacity="highlightRegime === null || highlightRegime === b.regime ? 0.08 : 0.02"
              class="band-rect"
            />
          </g>

          <!-- Grid lines -->
          <line v-for="t in yTicks" :key="t"
            :x1="0" :x2="iW" :y1="yScale(t)" :y2="yScale(t)"
            stroke="var(--border)" stroke-width="1" opacity="0.5" />

          <!-- Key event verticals -->
          <g v-for="ev in KEY_EVENTS" :key="ev.year" clip-path="url(#chart-clip)">
            <line :x1="xScale(ev.year)" :x2="xScale(ev.year)"
              :y1="0" :y2="iH"
              :stroke="ev.color" stroke-dasharray="3 3" stroke-width="1" opacity="0.5" />
          </g>

          <!-- Coloured segments -->
          <g clip-path="url(#chart-clip)">
            <path v-for="(seg, i) in segments" :key="i"
              :d="seg.d" fill="none"
              :stroke="REGIME_COLOR[seg.regime]"
              :opacity="highlightRegime === null || highlightRegime === seg.regime ? 1 : 0.2"
              stroke-width="2.5"
            />
          </g>

          <!-- Data point circles -->
          <g clip-path="url(#chart-clip)">
            <circle v-for="(c, i) in circles" :key="i"
              :cx="c.cx" :cy="c.cy" r="4"
              :fill="REGIME_COLOR[c.regime]"
              :opacity="highlightRegime === null || highlightRegime === c.regime ? 1 : 0.2"
              stroke="var(--bg)" stroke-width="1.5"
            >
              <title>{{ c.year < 0 ? -c.year + ' BCE' : c.year + ' CE' }}{{ c.emperor ? ' · ' + c.emperor : '' }}: {{ c.fineness.toFixed(1) }}%</title>
            </circle>
            <!-- Emperor labels -->
            <g v-if="showEmperors">
              <text v-for="(c, i) in circles.filter(c => c.emperor)" :key="i"
                :x="c.cx" :y="c.cy - 8"
                text-anchor="middle" font-size="8"
                :fill="REGIME_COLOR[c.regime]" opacity="0.8">
                {{ c.emperor }}
              </text>
            </g>
          </g>

          <!-- X axis -->
          <g :transform="`translate(0,${iH})`">
            <line :x1="0" :x2="iW" stroke="var(--border)" stroke-width="1.5" />
            <text v-for="t in xTicks" :key="t" :x="xScale(t)" y="16"
              text-anchor="middle" font-size="10" fill="var(--dim)">
              {{ t < 0 ? (-t) + ' BCE' : t + ' CE' }}
            </text>
            <text :x="iW / 2" y="36" text-anchor="middle" font-size="11" fill="var(--muted)">Year</text>
          </g>

          <!-- Y axis -->
          <g>
            <line :x1="0" :x2="0" :y1="0" :y2="iH" stroke="var(--border)" stroke-width="1.5" />
            <text v-for="t in yTicks" :key="t" x="-8" :y="yScale(t) + 4"
              text-anchor="end" font-size="10" fill="var(--dim)">{{ t }}%</text>
            <text x="-42" :y="iH / 2" text-anchor="middle" font-size="11" fill="var(--muted)"
              :transform="`rotate(-90, -42, ${iH/2})`">Silver fineness (%)</text>
          </g>

          <!-- Regime band labels at top -->
          <g v-if="showBands">
            <text v-for="(b, i) in bandRects" :key="i"
              :x="b.midX" y="-6"
              text-anchor="middle" font-size="8" :fill="REGIME_COLOR[b.regime]" opacity="0.7">
              {{ b.regime }}
            </text>
          </g>
        </g>
      </svg>
    </div>

    <!-- Regime summary table -->
    <div class="regime-table-wrap">
      <h3 class="panel-title">Regime Statistics</h3>
      <table class="regime-table">
        <thead>
          <tr>
            <th>Regime</th><th>Avg fineness</th><th>Min</th><th>Max</th><th>Chang model β</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="r in avgByRegime" :key="r.regime"
            :class="{ 'row-highlighted': highlightRegime === r.regime }"
            @mouseenter="highlightRegime = r.regime"
            @mouseleave="highlightRegime = null">
            <td><span class="regime-dot" :style="{ background: REGIME_COLOR[r.regime] }" />{{ r.regime }}</td>
            <td class="mono">{{ r.avg.toFixed(1) }}%</td>
            <td class="mono">{{ r.min.toFixed(1) }}%</td>
            <td class="mono">{{ r.max.toFixed(1) }}%</td>
            <td class="mono">
              <span v-if="r.regime === 'stable'">β ≈ 0.75–0.85</span>
              <span v-else-if="r.regime === 'erosion'">β ≈ 0.55–0.74</span>
              <span v-else-if="r.regime === 'collapse'">β ≈ 0.15–0.45</span>
              <span v-else-if="r.regime === 'recommit'">β ≈ 0.28–0.45</span>
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <!-- h_t chart -->
    <div class="section-head">
      <h2 class="section-title">h<sub>t</sub> — Inverse Money Growth Rate</h2>
      <p class="section-desc">
        h<sub>t</sub> = Ag per denarius-equiv<sub>t</sub> / Ag per denarius-equiv<sub>t−1</sub>
        (silver grams per coin, normalized to denarius-equivalent via Walker XRF data).
        In the Chang commodity-money model h<sub>t</sub> &lt; 1 means debasement (more nominal money per unit silver);
        h<sub>t</sub> &gt; 1 means recommitment. Chart capped at 3×; dashed bars = denomination switch.
      </p>
    </div>
    <div class="chart-wrap">
      <svg :width="HW" :height="HH" class="ht-svg">
        <g :transform="`translate(${hm.l},${hm.t})`">
          <!-- Grid -->
          <line v-for="t in hyTicks" :key="t"
            :x1="0" :x2="hiW" :y1="hyScale(t)" :y2="hyScale(t)"
            stroke="var(--border)" stroke-width="1" opacity="0.5" />

          <!-- Reference line h=1 -->
          <line :x1="0" :x2="hiW"
            :y1="hyScale(1)" :y2="hyScale(1)"
            stroke="var(--text)" stroke-width="1.5" opacity="0.6" />
          <text :x="hiW + 3" :y="hyScale(1) + 4" font-size="9" fill="var(--text)" opacity="0.7">h=1</text>

          <!-- Bars -->
          <g v-for="(bar, i) in hBars" :key="i">
            <rect
              :x="bar.x"
              :y="bar.aboveOne ? bar.yTop : hyScale(1)"
              :width="bar.width"
              :height="bar.height"
              :fill="bar.color"
              :opacity="bar.pt.isDenomSwitch ? 0.3 : 0.75"
              :stroke="bar.pt.isDenomSwitch ? 'var(--dim)' : 'none'"
              stroke-dasharray="2 2"
              stroke-width="1"
            />
            <!-- Capped indicator -->
            <text v-if="bar.capped"
              :x="bar.x + bar.width / 2" :y="bar.yTop - 3"
              text-anchor="middle" font-size="7" fill="var(--recommit)">↑</text>
            <title>{{ bar.pt.labelPrev }} → {{ bar.pt.label }}: h={{ bar.pt.h.toFixed(3) }}{{ bar.pt.isDenomSwitch ? ' (denom. switch)' : '' }}</title>
          </g>

          <!-- Key events at h=1 line -->
          <g v-for="ev in KEY_EVENTS" :key="ev.year">
            <line :x1="hxScale(ev.year)" :x2="hxScale(ev.year)"
              :y1="0" :y2="hiH"
              :stroke="ev.color" stroke-dasharray="3 3" stroke-width="1" opacity="0.4" />
          </g>

          <!-- X axis -->
          <g :transform="`translate(0,${hiH})`">
            <line :x1="0" :x2="hiW" stroke="var(--border)" stroke-width="1.5" />
            <text v-for="t in hxTicks" :key="t" :x="hxScale(t)" y="16"
              text-anchor="middle" font-size="10" fill="var(--dim)">
              {{ t < 0 ? (-t) + ' BCE' : t + ' CE' }}
            </text>
            <text :x="hiW / 2" y="36" text-anchor="middle" font-size="11" fill="var(--muted)">Year</text>
          </g>

          <!-- Y axis -->
          <g>
            <line :x1="0" :x2="0" :y1="0" :y2="hiH" stroke="var(--border)" stroke-width="1.5" />
            <text v-for="t in hyTicks" :key="t" x="-8" :y="hyScale(t) + 4"
              text-anchor="end" font-size="10" fill="var(--dim)">{{ t.toFixed(1) }}</text>
            <text x="-44" :y="hiH / 2" text-anchor="middle" font-size="11" fill="var(--muted)"
              :transform="`rotate(-90, -44, ${hiH/2})`">h<tspan font-size="8" dy="3">t</tspan></text>
          </g>
        </g>
      </svg>
    </div>
    <p class="chart-caption ht-legend">
      <span class="dot" style="background:var(--recommit)" /> recommitment (h&gt;1) &nbsp;
      <span class="dot" style="background:var(--erosion)" /> mild debasement (0.85–1) &nbsp;
      <span class="dot" style="background:var(--collapse)" /> severe debasement (h&lt;0.85) &nbsp;
      <span class="dot" style="background:var(--dim);opacity:0.4" /> denomination switch
    </p>

    <!-- Fiscal calibration table -->
    <div class="regime-table-wrap fiscal-table-wrap">
      <h3 class="panel-title">Dynasty Fiscal Calibration (g<sub>net</sub> = (G − surplus) / GDP)</h3>
      <p class="fiscal-note">
        g anchored to B150L/B215L budget data + SURP treasury surplus events.
        m̄ scaled from CIRC_V (20,513 M HS at AD 150) by fineness ratio.
      </p>
      <table class="regime-table">
        <thead>
          <tr>
            <th>Dynasty</th>
            <th>G (M HS/yr)</th>
            <th>Surplus (M HS/yr)</th>
            <th>GDP (M HS)</th>
            <th>g<sub>net</sub></th>
            <th>m̄</th>
            <th>β<sub>mid</sub></th>
            <th>Source</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="df in DYNASTY_FISCAL" :key="df.dynasty">
            <td>{{ df.dynasty }}</td>
            <td class="mono">{{ df.G_annual_mHS.toLocaleString() }}</td>
            <td class="mono" :style="{ color: df.surplus_annual_mHS < 0 ? 'var(--collapse)' : 'var(--stable)' }">
              {{ df.surplus_annual_mHS > 0 ? '+' : '' }}{{ df.surplus_annual_mHS }}
            </td>
            <td class="mono">{{ (df.GDP_mHS / 1000).toFixed(0) }}B</td>
            <td class="mono accent">{{ df.g_net.toFixed(3) }}</td>
            <td class="mono">{{ df.mBar.toFixed(2) }}</td>
            <td class="mono">{{ df.betaMid.toFixed(2) }}</td>
            <td class="source-note">{{ df.surplusNote }}</td>
          </tr>
        </tbody>
      </table>
    </div>

    <!-- Calibration equations -->
    <div class="eq-grid">
      <EquationCard
        :latex="'h_t = \\frac{\\text{Ag}_{t}}{\\text{Ag}_{t-1}}'"
        tag="RC.1" label="Debasement Rate h_t"
        purpose="The ratio of silver per coin-equivalent in consecutive periods, derived from Walker XRF measurements."
        intuition="h_t < 1 means debasement (less silver issued per nominal unit). h_t > 1 means recommitment. Capped at 3× to exclude the Diocletian argenteus denomination switch."
        :notation="'h_t — inverse money growth (silver content ratio); \\text{Ag}_t — grams of silver per denarius-equivalent at time t'"
        color="var(--stable)"
      />
      <EquationCard
        :latex="'g_{\\rm net} = \\frac{G_{\\rm annual} - \\text{surplus}}{\\text{GDP}}'"
        tag="RC.2" label="Net Fiscal Pressure g"
        purpose="The fraction of GDP that must be financed by seigniorage after using up conventional tax revenue and treasury surpluses."
        intuition="Calibrated from B150/B215 budget data (Goldsmith 1987) plus SURP surplus events. Julio-Claudian g ≈ 0.052; Crisis g ≈ 0.208."
        :notation="'g_{\\rm net} — net fiscal pressure; G_{\\rm annual} — government outlays; \\text{surplus} — treasury surplus (negative = deficit)'"
        color="var(--yellow)"
      />
      <EquationCard
        :latex="'\\bar{m}_t = \\bar{m}_{\\rm ref} \\cdot \\frac{F_t}{F_{\\rm ref}}'"
        tag="RC.3" label="Real Money Stock m̄"
        purpose="Dynasty-specific real money stock, scaled from the Antonine reference stock (CIRC_V = 20,513 M HS at AD 150) by the silver fineness ratio."
        intuition="As fineness falls the effective real money stock shrinks — the same number of coins buys less because each coin contains less silver. Feeds directly into the Cagan demand calibration."
        :notation="'\\bar{m}_t — real money stock; F_t — silver fineness at time t; F_{\\rm ref} — Antonine-era reference fineness (\\approx 76\\%)'"
        color="var(--cyan)"
      />
    </div>
  </div>
</template>

<style scoped>
.chapter { max-width: 1100px; }
.ch-title { font-size: 22px; font-weight: 700; color: var(--text); margin-bottom: 6px; letter-spacing: -0.02em; }
.panel-title { font-size: 12px; font-weight: 700; color: var(--muted); text-transform: uppercase; letter-spacing: 0.06em; margin-bottom: 10px; }

.chart-controls { display: flex; align-items: center; gap: 16px; margin-bottom: 10px; flex-wrap: wrap; }
.toggle-label { display: flex; align-items: center; gap: 6px; font-size: 12px; color: var(--muted); cursor: pointer; }
.toggle-label input { accent-color: var(--accent); }

.regime-legend { display: flex; gap: 12px; flex-wrap: wrap; }
.legend-item { display: flex; align-items: center; gap: 5px; font-size: 11px; color: var(--muted); cursor: pointer; transition: opacity 0.15s; }
.legend-item.dimmed { opacity: 0.35; }
.legend-dot { width: 9px; height: 9px; border-radius: 50%; flex-shrink: 0; }

.chart-wrap { overflow-x: auto; margin-bottom: 24px; }
.history-svg { display: block; }
.band-rect { transition: opacity 0.2s; }

.regime-table-wrap { background: var(--panel); border: 1px solid var(--border); border-radius: var(--radius); padding: 14px 16px; max-width: 680px; }
.regime-table { width: 100%; border-collapse: collapse; font-size: 12px; }
.regime-table th { text-align: left; color: var(--muted); font-weight: 600; padding: 4px 12px 8px 0; border-bottom: 1px solid var(--border); }
.regime-table td { padding: 6px 12px 6px 0; color: var(--text); border-bottom: 1px solid color-mix(in srgb, var(--border) 50%, transparent); }
.regime-table tr:last-child td { border-bottom: none; }
.row-highlighted { background: color-mix(in srgb, var(--accent) 5%, transparent); }
.regime-dot { display: inline-block; width: 8px; height: 8px; border-radius: 50%; margin-right: 8px; }
.legend-label { text-transform: capitalize; }
.chart-caption { font-size: 11px; color: var(--dim); font-style: italic; margin-bottom: 18px; }
.ht-legend { display: flex; flex-wrap: wrap; gap: 14px; align-items: center; }
.dot { display: inline-block; width: 8px; height: 8px; border-radius: 50%; margin-right: 3px; vertical-align: middle; }
.section-head { margin-top: 28px; margin-bottom: 10px; }
.section-title { font-size: 15px; font-weight: 700; color: var(--text); margin-bottom: 6px; }
.section-desc { font-size: 12px; color: var(--muted); line-height: 1.6; margin: 0; max-width: 720px; }
.fiscal-table-wrap { max-width: 100%; margin-top: 24px; }
.fiscal-note { font-size: 11px; color: var(--dim); font-style: italic; margin-bottom: 10px; }
.accent { color: var(--yellow) !important; font-weight: 700; }
.source-note { font-size: 10px; color: var(--dim); font-style: italic; max-width: 220px; line-height: 1.4; }
.eq-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(300px, 1fr)); gap: 12px; margin-top: 28px; }
</style>
