<script setup lang="ts">
import { computed } from 'vue'
import * as d3 from 'd3'
import type { FullModelResponse } from '@/types/fullmodel'

const props = defineProps<{ result: FullModelResponse }>()

const W = 520, H = 300
const mg = { top: 20, right: 24, bottom: 44, left: 56 }
const iW = W - mg.left - mg.right
const iH = H - mg.top - mg.bottom

const lf = computed(() => props.result.laffer)

const xS = computed(() => d3.scaleLinear().domain([0, 1]).range([0, iW]))
const yS = computed(() => d3.scaleLinear().domain([0, lf.value.s_max * 1.15]).range([iH, 0]))

const linePath = computed(() => {
  const line = d3.line<number>()
    .x((_, i) => xS.value(lf.value.h_grid[i]))
    .y(v => yS.value(v))
  return line(lf.value.seigniorage) ?? ''
})

// Infeasible shading: horizontal band above s_max
const infeasibleY = computed(() => yS.value(lf.value.s_max))

// g horizontal line y
const gY = computed(() => yS.value(Math.min(lf.value.g_line, lf.value.s_max * 1.1)))

// h* vertical line x
const hStarX = computed(() => xS.value(lf.value.h_star))

const xTicks = computed(() => xS.value.ticks(6).map(t => ({ v: t, x: xS.value(t) })))
const yTicks = computed(() => yS.value.ticks(5).map(t => ({ v: t, y: yS.value(t) })))
</script>

<template>
  <div class="panel">
    <h2 class="panel-title">Seigniorage Laffer Curve</h2>
    <p class="panel-sub">
      Revenue s(h) = h(1−h)·M, peaks at h* = 0.5. Horizontal line = current g.
      <span :class="lf.feasible ? 'feasible' : 'infeasible'">
        {{ lf.feasible ? '✓ g is feasible' : '✗ g > g* — no equilibrium' }}
      </span>
    </p>
    <svg :width="W" :height="H">
      <g :transform="`translate(${mg.left},${mg.top})`">
        <!-- Infeasible zone: above s_max -->
        <rect :x="0" :y="0" :width="iW" :height="infeasibleY" fill="#e57373" fill-opacity="0.10"/>
        <!-- Grid -->
        <line v-for="t in xTicks" :key="t.v" :x1="t.x" :x2="t.x" :y1="0" :y2="iH" stroke="var(--border)" stroke-width="0.5"/>
        <line v-for="t in yTicks" :key="t.v" :x1="0" :x2="iW" :y1="t.y" :y2="t.y" stroke="var(--border)" stroke-width="0.5"/>
        <!-- Laffer curve -->
        <path :d="linePath" fill="none" stroke="var(--accent)" stroke-width="2"/>
        <!-- h* dashed vertical -->
        <line :x1="hStarX" :x2="hStarX" :y1="0" :y2="iH" stroke="var(--cyan)" stroke-width="1" stroke-dasharray="4,3"/>
        <text :x="hStarX + 4" y="14" fill="var(--cyan)" font-size="10">h*=0.5</text>
        <!-- s_max dashed horizontal -->
        <line :x1="0" :x2="iW" :y1="infeasibleY" :y2="infeasibleY" stroke="#e57373" stroke-width="1" stroke-dasharray="4,3"/>
        <text :x="iW - 4" :y="infeasibleY - 4" text-anchor="end" fill="#e57373" font-size="10">s_max</text>
        <!-- g horizontal line -->
        <line :x1="0" :x2="iW" :y1="gY" :y2="gY" stroke="var(--yellow)" stroke-width="1.5" stroke-dasharray="6,3"/>
        <text x="4" :y="gY - 4" fill="var(--yellow)" font-size="10">g={{ lf.g_line.toFixed(3) }}</text>
        <!-- Axes -->
        <line :x1="0" :x2="iW" :y1="iH" :y2="iH" stroke="var(--border)"/>
        <line :x1="0" :x2="0" :y1="0" :y2="iH" stroke="var(--border)"/>
        <g v-for="t in xTicks" :key="t.v" :transform="`translate(${t.x},${iH+12})`">
          <text text-anchor="middle" fill="var(--dim)" font-size="10">{{ t.v.toFixed(1) }}</text>
        </g>
        <text :x="iW/2" :y="iH+36" text-anchor="middle" fill="var(--muted)" font-size="11">h (debasement rate)</text>
        <g v-for="t in yTicks" :key="t.v" :transform="`translate(-8,${t.y})`">
          <text text-anchor="end" dominant-baseline="middle" fill="var(--dim)" font-size="10">{{ t.v.toFixed(2) }}</text>
        </g>
        <text transform="rotate(-90)" :x="-iH/2" y="-42" text-anchor="middle" fill="var(--muted)" font-size="11">s(h)</text>
      </g>
    </svg>
  </div>
</template>

<style scoped>
.panel { margin-bottom: 32px; }
.panel-title { font-size: 15px; font-weight: 700; color: var(--text); margin-bottom: 4px; }
.panel-sub { font-size: 12px; color: var(--muted); margin-bottom: 12px; }
.feasible   { color: var(--green, #4caf50); font-weight: 600; }
.infeasible { color: #e57373; font-weight: 600; }
</style>
