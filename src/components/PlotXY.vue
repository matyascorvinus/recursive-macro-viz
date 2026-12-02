<script setup lang="ts">
/**
 * PlotXY — a small, declarative SVG chart for chapter visualizations.
 *
 *   <PlotXY
 *     :series="[{ name: 'V(k)', points: pts, color: colors.accent }]"
 *     :markers="[{ x: kStar, y: vStar, label: 'k*' }]"
 *     :vlines="[{ value: kGR, label: 'k_GR', color: colors.yellow }]"
 *     x-label="k" y-label="V(k)" />
 *
 * Series kinds: 'line' (default), 'step', 'area' (filled to y=0 or to `base`),
 * 'scatter', 'bar'. Non-finite points break a line rather than drawing to ∞.
 * The chart scales with its container (viewBox), like the hand-drawn charts.
 */
import { computed } from 'vue'
import * as d3 from 'd3'
import { colors } from '@/theme/anthropic'

export interface PlotSeries {
  name?: string
  points: [number, number][]
  color?: string
  kind?: 'line' | 'step' | 'area' | 'scatter' | 'bar'
  dashed?: boolean
  width?: number
  opacity?: number
  /** For kind 'area': lower boundary (constant, or per-point y values aligned with points) */
  base?: number | number[]
  /** For kind 'scatter': radius */
  r?: number
}
export interface PlotMarker { x: number; y: number; label?: string; color?: string; r?: number }
export interface PlotRefLine { value: number; label?: string; color?: string; dashed?: boolean }
export interface PlotBand { from: number; to: number; color?: string; label?: string; axis?: 'x' | 'y' }
export interface PlotArrow { x1: number; y1: number; x2: number; y2: number; color?: string }

const props = withDefaults(defineProps<{
  series: PlotSeries[]
  markers?: PlotMarker[]
  vlines?: PlotRefLine[]
  hlines?: PlotRefLine[]
  bands?: PlotBand[]
  arrows?: PlotArrow[]
  xLabel?: string
  yLabel?: string
  title?: string
  xDomain?: [number, number]
  yDomain?: [number, number]
  width?: number
  height?: number
  xDecimals?: number
  yDecimals?: number
  xTicks?: number
  yTicks?: number
  logY?: boolean
  /** Draw a 45° line y = x (for law-of-motion / cobweb charts) */
  diagonal?: boolean
  legend?: 'top-left' | 'top-right' | 'bottom-left' | 'bottom-right' | 'none'
}>(), {
  markers: () => [],
  vlines: () => [],
  hlines: () => [],
  bands: () => [],
  arrows: () => [],
  width: 520,
  height: 320,
  xTicks: 6,
  yTicks: 5,
  logY: false,
  diagonal: false,
  legend: 'top-right',
})

const m = computed(() => ({ top: props.title ? 30 : 16, right: 18, bottom: 46, left: 60 }))
const iw = computed(() => props.width - m.value.left - m.value.right)
const ih = computed(() => props.height - m.value.top - m.value.bottom)

const finite = (v: number) => Number.isFinite(v)

function pad([lo, hi]: [number, number]): [number, number] {
  if (!finite(lo) || !finite(hi)) return [0, 1]
  if (lo === hi) return [lo - (Math.abs(lo) || 1) * 0.5, hi + (Math.abs(hi) || 1) * 0.5]
  return [lo, hi]
}

const xDom = computed<[number, number]>(() => {
  if (props.xDomain) return props.xDomain
  const xs: number[] = []
  for (const s of props.series) for (const [x] of s.points) if (finite(x)) xs.push(x)
  for (const mk of props.markers) if (finite(mk.x)) xs.push(mk.x)
  const ext = d3.extent(xs) as [number | undefined, number | undefined]
  return pad([ext[0] ?? 0, ext[1] ?? 1])
})

const yDom = computed<[number, number]>(() => {
  if (props.yDomain) return props.yDomain
  const ys: number[] = []
  for (const s of props.series) {
    for (const [, y] of s.points) if (finite(y) && (!props.logY || y > 0)) ys.push(y)
    if (s.kind === 'bar' || (s.kind === 'area' && s.base === undefined)) ys.push(props.logY ? (d3.min(ys) ?? 1) : 0)
    if (typeof s.base === 'number') ys.push(s.base)
    else if (Array.isArray(s.base)) for (const b of s.base) if (finite(b)) ys.push(b)
  }
  for (const mk of props.markers) if (finite(mk.y)) ys.push(mk.y)
  for (const h of props.hlines) if (finite(h.value)) ys.push(h.value)
  const ext = d3.extent(ys) as [number | undefined, number | undefined]
  let [lo, hi] = pad([ext[0] ?? 0, ext[1] ?? 1])
  if (!props.logY) {
    const span = hi - lo
    lo -= span * 0.04
    hi += span * 0.06
  }
  return [lo, hi]
})

const xs = computed(() => d3.scaleLinear(xDom.value, [0, iw.value]))
const ys = computed(() =>
  props.logY
    ? d3.scaleLog([Math.max(yDom.value[0], 1e-12), Math.max(yDom.value[1], 1e-11)], [ih.value, 0])
    : d3.scaleLinear(yDom.value, [ih.value, 0]),
)

const xTickVals = computed(() => xs.value.ticks(props.xTicks))
const yTickVals = computed(() => (props.logY ? (ys.value as d3.ScaleLogarithmic<number, number>).ticks(props.yTicks) : (ys.value as d3.ScaleLinear<number, number>).ticks(props.yTicks)))

function autoDecimals(ticks: number[]): number {
  if (ticks.length < 2) return 2
  const step = Math.abs(ticks[1] - ticks[0])
  if (step === 0) return 2
  return Math.max(0, Math.min(4, Math.ceil(-Math.log10(step) + 0.001)))
}
function fmtTick(v: number, d: number | undefined, ticks: number[]): string {
  const dec = d ?? autoDecimals(ticks)
  if (Math.abs(v) >= 1e4 || (Math.abs(v) < 1e-3 && v !== 0)) return d3.format('.1e')(v)
  const s = v.toFixed(dec)
  return s.startsWith('-') ? '−' + s.slice(1) : s
}

const clampY = (y: number) => Math.max(-ih.value * 2, Math.min(ih.value * 3, y))

const palette = [colors.accent, colors.cyan, colors.yellow, colors.magenta, colors.green, colors.blue, colors.red]
const seriesColor = (s: PlotSeries, i: number) => s.color ?? palette[i % palette.length]

function okPoint(p: [number, number]) {
  return finite(p[0]) && finite(p[1]) && (!props.logY || p[1] > 0)
}

const linePaths = computed(() =>
  props.series.map((s) => {
    const kind = s.kind ?? 'line'
    if (kind === 'scatter' || kind === 'bar') return ''
    const gen = d3.line<[number, number]>()
      .defined(okPoint)
      .x((p) => xs.value(p[0]))
      .y((p) => clampY(ys.value(p[1])))
    if (kind === 'step') gen.curve(d3.curveStepAfter)
    if (kind === 'area') {
      const base = s.base
      const area = d3.area<[number, number]>()
        .defined((p, i) => okPoint(p) && (!Array.isArray(base) || finite(base[i])))
        .x((p) => xs.value(p[0]))
        .y0((_, i) => clampY(ys.value(Array.isArray(base) ? base[i] : base ?? (props.logY ? yDom.value[0] : 0))))
        .y1((p) => clampY(ys.value(p[1])))
      return area(s.points) ?? ''
    }
    return gen(s.points) ?? ''
  }),
)

const barWidth = (s: PlotSeries) => {
  const pts = s.points.filter(okPoint)
  if (pts.length < 2) return 12
  const dx = Math.abs(xs.value(pts[1][0]) - xs.value(pts[0][0]))
  return Math.max(1, dx * 0.8)
}
const zeroY = computed(() => {
  const [lo, hi] = yDom.value
  return ys.value(props.logY ? lo : Math.min(Math.max(0, lo), hi))
})

const legendItems = computed(() =>
  props.series.map((s, i) => ({ name: s.name, color: seriesColor(s, i), dashed: s.dashed, kind: s.kind ?? 'line' })).filter((s) => s.name),
)
const legendPos = computed(() => {
  const w = 14 + Math.max(0, ...legendItems.value.map((l) => (l.name?.length ?? 0) * 6.2)) + 30
  const h = legendItems.value.length * 16 + 8
  const left = props.legend.endsWith('left')
  const top = props.legend.startsWith('top')
  return { x: left ? 8 : iw.value - w, y: top ? 4 : ih.value - h, w, h }
})

const inX = (x: number) => finite(x) && x >= xDom.value[0] && x <= xDom.value[1]
const inY = (y: number) => finite(y) && y >= yDom.value[0] && y <= yDom.value[1]
const clipId = `plotclip-${Math.random().toString(36).slice(2, 9)}`
</script>

<template>
  <svg :viewBox="`0 0 ${width} ${height}`" class="plotxy" role="img" :aria-label="title || yLabel || 'chart'">
    <text v-if="title" :x="width / 2" y="16" text-anchor="middle" class="plot-title">{{ title }}</text>
    <defs>
      <clipPath :id="clipId"><rect x="0" y="-2" :width="iw" :height="ih + 4" /></clipPath>
      <marker :id="clipId + '-arr'" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse">
        <path d="M0,0 L10,5 L0,10 z" fill="context-stroke" />
      </marker>
    </defs>
    <g :transform="`translate(${m.left},${m.top})`">
      <!-- grid -->
      <line v-for="t in xTickVals" :key="'gx' + t" :x1="xs(t)" :x2="xs(t)" y1="0" :y2="ih" class="grid" />
      <line v-for="t in yTickVals" :key="'gy' + t" x1="0" :x2="iw" :y1="ys(t)" :y2="ys(t)" class="grid" />

      <g :clip-path="`url(#${clipId})`">
        <!-- bands -->
        <template v-for="(b, i) in bands" :key="'b' + i">
          <rect v-if="(b.axis ?? 'x') === 'x'" :x="xs(Math.max(Math.min(b.from, b.to), xDom[0]))" y="0"
            :width="Math.max(0, xs(Math.min(Math.max(b.from, b.to), xDom[1])) - xs(Math.max(Math.min(b.from, b.to), xDom[0])))"
            :height="ih" :fill="b.color ?? colors.accent" fill-opacity="0.12" />
          <rect v-else x="0" :y="ys(Math.max(b.from, b.to))" :width="iw"
            :height="Math.max(0, ys(Math.min(b.from, b.to)) - ys(Math.max(b.from, b.to)))" :fill="b.color ?? colors.accent" fill-opacity="0.12" />
        </template>

        <line v-if="diagonal" :x1="xs(Math.max(xDom[0], yDom[0]))" :y1="ys(Math.max(xDom[0], yDom[0]))"
          :x2="xs(Math.min(xDom[1], yDom[1]))" :y2="ys(Math.min(xDom[1], yDom[1]))" :stroke="colors.muted" stroke-dasharray="6,4" stroke-width="1.2" />

        <!-- zero axis -->
        <line v-if="!logY && yDom[0] < 0 && yDom[1] > 0" x1="0" :x2="iw" :y1="ys(0)" :y2="ys(0)" class="zero" />
        <line v-if="xDom[0] < 0 && xDom[1] > 0" :x1="xs(0)" :x2="xs(0)" y1="0" :y2="ih" class="zero" />

        <!-- series -->
        <template v-for="(s, i) in series" :key="'s' + i">
          <path v-if="(s.kind ?? 'line') === 'area'" :d="linePaths[i]" :fill="seriesColor(s, i)" :fill-opacity="s.opacity ?? 0.22" stroke="none" />
          <path v-else-if="s.kind !== 'scatter' && s.kind !== 'bar'" :d="linePaths[i]" fill="none" :stroke="seriesColor(s, i)"
            :stroke-width="s.width ?? 2.2" :stroke-dasharray="s.dashed ? '6,4' : undefined" :stroke-opacity="s.opacity ?? 1"
            stroke-linejoin="round" stroke-linecap="round" />
          <template v-else-if="s.kind === 'scatter'">
            <circle v-for="(p, j) in s.points.filter(okPoint)" :key="j" :cx="xs(p[0])" :cy="ys(p[1])" :r="s.r ?? 3"
              :fill="seriesColor(s, i)" :fill-opacity="s.opacity ?? 0.85" />
          </template>
          <template v-else>
            <rect v-for="(p, j) in s.points.filter(okPoint)" :key="j" :x="xs(p[0]) - barWidth(s) / 2"
              :y="Math.min(ys(p[1]), zeroY)" :width="barWidth(s)" :height="Math.abs(zeroY - ys(p[1]))"
              :fill="seriesColor(s, i)" :fill-opacity="s.opacity ?? 0.75" />
          </template>
        </template>

        <!-- reference lines -->
        <g v-for="(v, i) in vlines.filter((l) => inX(l.value))" :key="'v' + i">
          <line :x1="xs(v.value)" :x2="xs(v.value)" y1="0" :y2="ih" :stroke="v.color ?? colors.muted"
            :stroke-dasharray="v.dashed === false ? undefined : '5,4'" stroke-width="1.3" />
          <text v-if="v.label" :x="xs(v.value) + 4" y="12" class="ref-label" :fill="v.color ?? colors.muted">{{ v.label }}</text>
        </g>
        <g v-for="(h, i) in hlines.filter((l) => inY(l.value))" :key="'h' + i">
          <line x1="0" :x2="iw" :y1="ys(h.value)" :y2="ys(h.value)" :stroke="h.color ?? colors.muted"
            :stroke-dasharray="h.dashed === false ? undefined : '5,4'" stroke-width="1.3" />
          <text v-if="h.label" :x="iw - 4" :y="ys(h.value) - 5" text-anchor="end" class="ref-label" :fill="h.color ?? colors.muted">{{ h.label }}</text>
        </g>

        <line v-for="(a, i) in arrows" :key="'a' + i" :x1="xs(a.x1)" :y1="ys(a.y1)" :x2="xs(a.x2)" :y2="ys(a.y2)"
          :stroke="a.color ?? colors.text" stroke-width="1.4" :marker-end="`url(#${clipId}-arr)`" />
      </g>

      <!-- markers (unclipped so labels can sit at the edge) -->
      <g v-for="(mk, i) in markers.filter((q) => inX(q.x) && inY(q.y))" :key="'m' + i">
        <circle :cx="xs(mk.x)" :cy="ys(mk.y)" :r="mk.r ?? 5.5" :fill="mk.color ?? colors.yellow" stroke="#0d0d0d" stroke-width="1.5" />
        <text v-if="mk.label" :x="xs(mk.x) + 8" :y="ys(mk.y) - 8" class="mk-label"
          :text-anchor="xs(mk.x) > iw * 0.8 ? 'end' : 'start'" :dx="xs(mk.x) > iw * 0.8 ? -16 : 0">{{ mk.label }}</text>
      </g>

      <!-- axes -->
      <line x1="0" :y1="ih" :x2="iw" :y2="ih" class="axis" />
      <line x1="0" y1="0" x2="0" :y2="ih" class="axis" />
      <g v-for="t in xTickVals" :key="'xt' + t" :transform="`translate(${xs(t)},${ih})`">
        <line y2="5" class="axis" />
        <text y="17" text-anchor="middle" class="tick">{{ fmtTick(t, xDecimals, xTickVals) }}</text>
      </g>
      <g v-for="t in yTickVals" :key="'yt' + t" :transform="`translate(0,${ys(t)})`">
        <line x2="-5" class="axis" />
        <text x="-8" dy="4" text-anchor="end" class="tick">{{ fmtTick(t, yDecimals, yTickVals) }}</text>
      </g>
      <text v-if="xLabel" :x="iw / 2" :y="ih + 38" text-anchor="middle" class="axis-label">{{ xLabel }}</text>
      <text v-if="yLabel" :x="-ih / 2" y="-46" text-anchor="middle" class="axis-label" transform="rotate(-90)">{{ yLabel }}</text>

      <!-- legend -->
      <g v-if="legend !== 'none' && legendItems.length" :transform="`translate(${legendPos.x},${legendPos.y})`">
        <rect :width="legendPos.w" :height="legendPos.h" rx="4" class="legend-bg" />
        <g v-for="(l, i) in legendItems" :key="'l' + i" :transform="`translate(8,${12 + i * 16})`">
          <circle v-if="l.kind === 'scatter'" cx="10" cy="0" r="3.5" :fill="l.color" />
          <rect v-else-if="l.kind === 'bar' || l.kind === 'area'" x="2" y="-5" width="16" height="10" :fill="l.color" fill-opacity="0.6" />
          <line v-else x1="0" x2="20" y1="0" y2="0" :stroke="l.color" stroke-width="2.2" :stroke-dasharray="l.dashed ? '5,3' : undefined" />
          <text x="26" y="4" class="legend-text">{{ l.name }}</text>
        </g>
      </g>
    </g>
  </svg>
</template>

<style scoped>
.plotxy { width: 100%; height: auto; display: block; overflow: visible; }
.grid { stroke: var(--border); stroke-width: 0.6; opacity: 0.6; }
.zero { stroke: var(--dim); stroke-width: 1; }
.axis { stroke: var(--dim); stroke-width: 1.2; }
.tick { fill: var(--muted); font-size: 11px; font-family: var(--font-mono); }
.axis-label { fill: var(--text); font-size: 12.5px; opacity: 0.85; }
.plot-title { fill: var(--text); font-size: 13px; font-weight: 600; }
.ref-label { font-size: 11px; font-family: var(--font-mono); }
.mk-label { fill: var(--text); font-size: 11.5px; font-family: var(--font-mono); paint-order: stroke; stroke: var(--bg); stroke-width: 3px; }
.legend-bg { fill: var(--bg); fill-opacity: 0.82; stroke: var(--border); }
.legend-text { fill: var(--text); font-size: 11px; }
</style>
