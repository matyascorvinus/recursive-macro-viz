<script setup lang="ts">
import { computed, ref } from 'vue'
import * as d3 from 'd3'
import type { FullModelResponse, ModelPathPoint } from '@/types/fullmodel'

const props = defineProps<{ result: FullModelResponse }>()

const W = 660, H = 320
const mg = { top: 20, right: 24, bottom: 44, left: 52 }
const iW = W - mg.left - mg.right
const iH = H - mg.top - mg.bottom

const arc       = computed(() => props.result.calibration.debasement_arc)
const modelPath = computed(() => props.result.calibration.model_path)
const bands     = computed(() => props.result.calibration.regime_bands)

const xS = computed(() => d3.scaleLinear().domain([-27, 305]).range([0, iW]))
const yS = computed(() => d3.scaleLinear().domain([0, 105]).range([iH, 0]))

// Historical scatter dots (observed XRF data)
const dots = computed(() => arc.value.map(d => ({
  ...d,
  cx: xS.value(d.year),
  cy: yS.value(d.fineness),
})))

// Model h*(t) line — Laffer equilibrium selection per dynasty (β, g)
const modelLinePath = computed(() => {
  const pts = modelPath.value
  if (!pts || pts.length === 0) return ''
  // Sample every 5 years for a smooth but not overly dense line
  const sampled = pts.filter((_, i) => i % 5 === 0 || i === pts.length - 1)
  const line = d3.line<ModelPathPoint>()
    .x(d => xS.value(d.year))
    .y(d => yS.value(d.fineness))
    .curve(d3.curveMonotoneX)
  return line(sampled) ?? ''
})

const REGIME_COLORS: Record<string, string> = {
  stable:   'var(--cyan)',
  erosion:  'var(--yellow)',
  collapse: 'var(--collapse, #e88cc1)',
  recommit: 'var(--recommit, #a8e6cf)',
}

const xTicks = computed(() =>
  [-27, 0, 50, 100, 150, 200, 250, 305].map(v => ({ v, x: xS.value(v) }))
)
const yTicks = computed(() => yS.value.ticks(5).map(t => ({ v: t, y: yS.value(t) })))

// Tooltip
const tooltip = ref<{ visible: boolean; text: string; x: number; y: number }>({ visible: false, text: '', x: 0, y: 0 })
function showTip(d: typeof dots.value[0]) {
  tooltip.value = {
    visible: true,
    text: `${d.dynasty} (${d.year < 0 ? Math.abs(d.year)+'BCE' : d.year+'CE'}): ${d.fineness}%`,
    x: d.cx + mg.left,
    y: d.cy + mg.top - 10,
  }
}
function hideTip() { tooltip.value.visible = false }
</script>

<template>
  <div class="panel">
    <h2 class="panel-title">330-year Debasement Arc</h2>
    <p class="panel-sub">Historical XRF fineness (dots) vs. model-predicted fineness (dashed) from Laffer equilibrium selection given each dynasty's (β, g). Phase bands: Stable → Erosion → Collapse → Recommitment.</p>
    <div style="position:relative">
      <svg :width="W" :height="H">
        <g :transform="`translate(${mg.left},${mg.top})`">
          <!-- Regime bands -->
          <rect v-for="b in bands" :key="b.name"
            :x="xS(b.start)" :y="0"
            :width="xS(b.stop) - xS(b.start)"
            :height="iH"
            :fill="REGIME_COLORS[b.regime] ?? '#888'"
            fill-opacity="0.10"
          />
          <!-- Grid -->
          <line v-for="t in yTicks" :key="t.v" :x1="0" :x2="iW" :y1="t.y" :y2="t.y" stroke="var(--border)" stroke-width="0.5"/>
          <!-- Model h*(t) dashed line -->
          <path :d="modelLinePath" fill="none" stroke="#ff8a65" stroke-width="2.5" stroke-dasharray="8,4" opacity="0.9"/>
          <!-- Historical dots -->
          <circle v-for="d in dots" :key="d.year"
            :cx="d.cx" :cy="d.cy" r="5"
            :fill="REGIME_COLORS[d.regime] ?? '#888'"
            stroke="#1a1815" stroke-width="1.5"
            style="cursor:pointer"
            @mouseenter="showTip(d)" @mouseleave="hideTip"
          />
          <!-- 100% line -->
          <line :x1="0" :x2="iW" :y1="yS(100)" :y2="yS(100)" stroke="var(--border)" stroke-dasharray="2,4"/>
          <!-- Axes -->
          <line :x1="0" :x2="iW" :y1="iH" :y2="iH" stroke="var(--border)"/>
          <line :x1="0" :x2="0" :y1="0" :y2="iH" stroke="var(--border)"/>
          <g v-for="t in xTicks" :key="t.v" :transform="`translate(${t.x},${iH+12})`">
            <text text-anchor="middle" fill="var(--dim)" font-size="10">{{ t.v < 0 ? Math.abs(t.v)+'B' : t.v }}</text>
          </g>
          <text :x="iW/2" :y="iH+36" text-anchor="middle" fill="var(--muted)" font-size="11">Year (BCE / CE)</text>
          <g v-for="t in yTicks" :key="t.v" :transform="`translate(-8,${t.y})`">
            <text text-anchor="end" dominant-baseline="middle" fill="var(--dim)" font-size="10">{{ t.v }}%</text>
          </g>
          <text transform="rotate(-90)" :x="-iH/2" y="-40" text-anchor="middle" fill="var(--muted)" font-size="11">Silver fineness</text>
          <!-- Regime labels -->
          <g v-for="b in bands" :key="b.name+'label'"
             :transform="`translate(${xS((b.start+b.stop)/2)}, 12)`">
            <text text-anchor="middle" :fill="REGIME_COLORS[b.regime]" font-size="9" font-weight="700" opacity="0.8">
              {{ b.name }}
            </text>
          </g>
        </g>
      </svg>
      <!-- Tooltip -->
      <div v-if="tooltip.visible" class="tooltip"
           :style="{ left: tooltip.x + 'px', top: tooltip.y + 'px' }">
        {{ tooltip.text }}
      </div>
    </div>
    <!-- Legend -->
    <div class="legend">
      <span v-for="(color, regime) in REGIME_COLORS" :key="regime" class="leg-item">
        <span class="swatch" :style="{ background: color }" />
        {{ regime }}
      </span>
      <span class="leg-item">
        <span class="swatch dashed" /> model h*(t) — Laffer eq.
      </span>
    </div>
  </div>
</template>

<style scoped>
.panel { margin-bottom: 32px; }
.panel-title { font-size: 15px; font-weight: 700; color: var(--text); margin-bottom: 4px; }
.panel-sub { font-size: 12px; color: var(--muted); margin-bottom: 12px; }
.tooltip {
  position: absolute; transform: translate(-50%, -100%);
  background: var(--card); border: 1px solid var(--border);
  padding: 4px 8px; border-radius: 4px; font-size: 11px;
  color: var(--text); pointer-events: none; white-space: nowrap;
}
.legend { display: flex; gap: 16px; margin-top: 8px; flex-wrap: wrap; }
.leg-item { display: flex; align-items: center; gap: 4px; font-size: 11px; color: var(--muted); }
.swatch { display: inline-block; width: 12px; height: 12px; border-radius: 2px; }
.swatch.dashed { background: none; border-bottom: 2px dashed #ff8a65; opacity: 0.9; border-radius: 0; }
</style>
