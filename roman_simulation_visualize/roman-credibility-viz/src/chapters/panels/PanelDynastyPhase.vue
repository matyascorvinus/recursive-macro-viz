<script setup lang="ts">
import { computed } from 'vue'
import * as d3 from 'd3'
import type { FullModelResponse, FullModelParams } from '@/types/fullmodel'

const props = defineProps<{
  result: FullModelResponse
  params: FullModelParams
}>()

const W = 480, H = 340
const mg = { top: 20, right: 24, bottom: 48, left: 56 }
const iW = W - mg.left - mg.right
const iH = H - mg.top - mg.bottom

const dynasties = computed(() => props.result.calibration.dynasties)

const xS = computed(() => d3.scaleLinear().domain([0, 1]).range([0, iW]))
const yS = computed(() => d3.scaleLinear().domain([0, 0.25]).range([iH, 0]))

// Sustainability boundary: β_thresh ≈ 0.55
const sustainThreshold = 0.55
const threshX = computed(() => xS.value(sustainThreshold))

// Current crosshair — live from params (no fetch needed)
const curX = computed(() => xS.value(props.params.beta))
const curY = computed(() => yS.value(Math.min(props.params.g, 0.25)))

const dots = computed(() => dynasties.value.map(d => ({
  ...d,
  cx: xS.value(Math.min(d.beta, 0.99)),
  cy: yS.value(Math.min(d.g, 0.24)),
})))

const xTicks = computed(() => xS.value.ticks(6).map(t => ({ v: t, x: xS.value(t) })))
const yTicks = computed(() => yS.value.ticks(5).map(t => ({ v: t, y: yS.value(t) })))
</script>

<template>
  <div class="panel">
    <h2 class="panel-title">Dynasty Phase Diagram</h2>
    <p class="panel-sub">6 Roman dynasties in (β, g) parameter space. Cyan = Ramsey-sustainable; red = autarky only. Crosshair = current sliders.</p>
    <svg :width="W" :height="H">
      <g :transform="`translate(${mg.left},${mg.top})`">
        <!-- Sustainable region shading -->
        <rect :x="threshX" :y="0" :width="iW - threshX" :height="iH"
              fill="var(--cyan)" fill-opacity="0.06"/>
        <!-- Threshold line -->
        <line :x1="threshX" :x2="threshX" :y1="0" :y2="iH"
              stroke="var(--cyan)" stroke-width="1" stroke-dasharray="5,3"/>
        <text :x="threshX + 4" y="14" fill="var(--cyan)" font-size="10">β_thresh≈0.55</text>
        <!-- Grid -->
        <line v-for="t in xTicks" :key="t.v" :x1="t.x" :x2="t.x" :y1="0" :y2="iH" stroke="var(--border)" stroke-width="0.5"/>
        <line v-for="t in yTicks" :key="t.v" :x1="0" :x2="iW" :y1="t.y" :y2="t.y" stroke="var(--border)" stroke-width="0.5"/>
        <!-- Dynasty dots -->
        <g v-for="d in dots" :key="d.name">
          <circle :cx="d.cx" :cy="d.cy" r="7"
                  :fill="d.sustainable ? 'var(--cyan)' : '#e57373'"
                  :fill-opacity="0.85"
                  stroke="#1a1815" stroke-width="1.5"/>
          <text :x="d.cx + 9" :y="d.cy + 4"
                fill="var(--text)" font-size="10">{{ d.name.split(' ')[0] }}</text>
        </g>
        <!-- Current param crosshair -->
        <line :x1="curX" :x2="curX" :y1="0" :y2="iH"
              stroke="var(--accent)" stroke-width="1.5" stroke-dasharray="3,3"/>
        <line :x1="0" :x2="iW" :y1="curY" :y2="curY"
              stroke="var(--accent)" stroke-width="1.5" stroke-dasharray="3,3"/>
        <circle :cx="curX" :cy="curY" r="4" fill="var(--accent)"/>
        <!-- Axes -->
        <line :x1="0" :x2="iW" :y1="iH" :y2="iH" stroke="var(--border)"/>
        <line :x1="0" :x2="0" :y1="0" :y2="iH" stroke="var(--border)"/>
        <g v-for="t in xTicks" :key="t.v" :transform="`translate(${t.x},${iH+12})`">
          <text text-anchor="middle" fill="var(--dim)" font-size="10">{{ t.v.toFixed(1) }}</text>
        </g>
        <text :x="iW/2" :y="iH+36" text-anchor="middle" fill="var(--muted)" font-size="11">β (discount factor)</text>
        <g v-for="t in yTicks" :key="t.v" :transform="`translate(-8,${t.y})`">
          <text text-anchor="end" dominant-baseline="middle" fill="var(--dim)" font-size="10">{{ t.v.toFixed(2) }}</text>
        </g>
        <text transform="rotate(-90)" :x="-iH/2" y="-42" text-anchor="middle" fill="var(--muted)" font-size="11">g (fiscal pressure)</text>
      </g>
    </svg>
    <div class="legend">
      <span class="leg-item"><span class="swatch" style="background:var(--cyan)"/>&nbsp;Sustainable</span>
      <span class="leg-item"><span class="swatch" style="background:#e57373"/>&nbsp;Autarky only</span>
      <span class="leg-item"><span class="swatch accent"/>&nbsp;Current (β={{ params.beta.toFixed(2) }}, g={{ params.g.toFixed(3) }})</span>
    </div>
  </div>
</template>

<style scoped>
.panel { margin-bottom: 32px; }
.panel-title { font-size: 15px; font-weight: 700; color: var(--text); margin-bottom: 4px; }
.panel-sub { font-size: 12px; color: var(--muted); margin-bottom: 12px; }
.legend { display: flex; gap: 20px; margin-top: 8px; flex-wrap: wrap; }
.leg-item { display: flex; align-items: center; gap: 4px; font-size: 11px; color: var(--muted); }
.swatch { display: inline-block; width: 12px; height: 12px; border-radius: 2px; }
.swatch.accent { background: var(--accent); border-radius: 50%; }
</style>
