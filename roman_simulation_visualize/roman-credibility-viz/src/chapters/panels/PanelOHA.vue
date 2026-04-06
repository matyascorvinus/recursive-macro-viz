<script setup lang="ts">
import { computed } from 'vue'
import * as d3 from 'd3'
import type { FullModelResponse } from '@/types/fullmodel'

const props = defineProps<{ result: FullModelResponse }>()

const W = 520, H = 320
const mg = { top: 20, right: 20, bottom: 44, left: 56 }
const iW = W - mg.left - mg.right
const iH = H - mg.top - mg.bottom

const ceVerts = computed(() => props.result.oha.ce_vertices)
const sVerts  = computed(() => props.result.oha.s_vertices)

const xDom = computed(() => {
  const all = [...ceVerts.value, ...sVerts.value].map(v => v[1])  // θ is index 1
  return all.length ? [Math.min(...all), Math.max(...all)] : [0, 5]
})
const yDom = computed(() => {
  const all = [...ceVerts.value, ...sVerts.value].map(v => v[0])  // w is index 0
  return all.length ? [Math.min(...all), Math.max(...all)] : [-20, 0]
})

const xS = computed(() => d3.scaleLinear().domain(xDom.value).range([0, iW]).nice())
const yS = computed(() => d3.scaleLinear().domain(yDom.value).range([iH, 0]).nice())

function toPath(verts: [number, number][]) {
  if (!verts.length) return ''
  const hull = d3.polygonHull(verts.map(v => [xS.value(v[1]), yS.value(v[0])]))
  if (!hull) return ''
  return 'M' + hull.map(p => p.join(',')).join('L') + 'Z'
}

const cePath = computed(() => toPath(ceVerts.value))
const sPath  = computed(() => toPath(sVerts.value))

const ramseyX = computed(() => xS.value(props.result.oha.ramsey_theta))
const ramseyY = computed(() => yS.value(props.result.oha.ramsey_w))

// Axis tick data
const xTicks = computed(() => xS.value.ticks(6).map(t => ({ v: t, x: xS.value(t) })))
const yTicks = computed(() => yS.value.ticks(5).map(t => ({ v: t, y: yS.value(t) })))
</script>

<template>
  <div class="panel">
    <h2 class="panel-title">CE / S Phase Plane</h2>
    <p class="panel-sub">Competitive equilibrium (CE) and sustainable (S) sets in (θ, w) space. Ramsey = lowest sustainable θ.</p>
    <svg :width="W" :height="H">
      <g :transform="`translate(${mg.left},${mg.top})`">
        <!-- Grid -->
        <line v-for="t in xTicks" :key="t.v" :x1="t.x" :x2="t.x" :y1="0" :y2="iH" stroke="var(--border)" stroke-width="0.5"/>
        <line v-for="t in yTicks" :key="t.v" :x1="0" :x2="iW" :y1="t.y" :y2="t.y" stroke="var(--border)" stroke-width="0.5"/>
        <!-- CE polygon -->
        <path :d="cePath" fill="var(--cyan)" fill-opacity="0.15" stroke="var(--cyan)" stroke-width="1.5"/>
        <!-- S polygon -->
        <path :d="sPath" fill="var(--green, #4caf50)" fill-opacity="0.20" stroke="var(--green, #4caf50)" stroke-width="1.5"/>
        <!-- Ramsey point -->
        <circle :cx="ramseyX" :cy="ramseyY" r="6" fill="var(--accent)" stroke="#fff" stroke-width="1.5"/>
        <text :x="ramseyX + 8" :y="ramseyY + 4" fill="var(--accent)" font-size="11">Ramsey</text>
        <!-- X axis -->
        <line :x1="0" :x2="iW" :y1="iH" :y2="iH" stroke="var(--border)"/>
        <g v-for="t in xTicks" :key="t.v" :transform="`translate(${t.x},${iH+12})`">
          <text text-anchor="middle" fill="var(--dim)" font-size="10">{{ t.v.toFixed(1) }}</text>
        </g>
        <text :x="iW/2" :y="iH+36" text-anchor="middle" fill="var(--muted)" font-size="11">θ (trust index)</text>
        <!-- Y axis -->
        <line :x1="0" :x2="0" :y1="0" :y2="iH" stroke="var(--border)"/>
        <g v-for="t in yTicks" :key="t.v" :transform="`translate(-8,${t.y})`">
          <text text-anchor="end" dominant-baseline="middle" fill="var(--dim)" font-size="10">{{ t.v.toFixed(0) }}</text>
        </g>
        <text transform="rotate(-90)" :x="-iH/2" y="-40" text-anchor="middle" fill="var(--muted)" font-size="11">w (welfare)</text>
      </g>
    </svg>
    <!-- Legend -->
    <div class="legend">
      <span class="leg-item"><span class="swatch" style="background:var(--cyan);opacity:0.5"/>&nbsp;CE set</span>
      <span class="leg-item"><span class="swatch" style="background:var(--green,#4caf50);opacity:0.5"/>&nbsp;S set</span>
      <span class="leg-item"><span class="swatch" style="background:var(--accent);border-radius:50%"/>&nbsp;Ramsey</span>
      <span class="leg-ramsey">
        {{ result.oha.ramsey_sustainable ? '✓ Ramsey inside S' : '✗ Ramsey outside S' }}
      </span>
    </div>
  </div>
</template>

<style scoped>
.panel { margin-bottom: 32px; }
.panel-title { font-size: 15px; font-weight: 700; color: var(--text); margin-bottom: 4px; }
.panel-sub { font-size: 12px; color: var(--muted); margin-bottom: 12px; }
.legend { display: flex; gap: 20px; align-items: center; margin-top: 8px; flex-wrap: wrap; }
.leg-item { display: flex; align-items: center; font-size: 11px; color: var(--muted); gap: 4px; }
.swatch { display: inline-block; width: 12px; height: 12px; border-radius: 2px; }
.leg-ramsey { font-size: 11px; margin-left: auto;
  color: v-bind("result.oha.ramsey_sustainable ? 'var(--green, #4caf50)' : '#e57373'");
  font-weight: 600; }
</style>
