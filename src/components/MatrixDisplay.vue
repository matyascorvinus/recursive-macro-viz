<script setup lang="ts">
import { computed } from 'vue'
import * as d3 from 'd3'

const props = withDefaults(defineProps<{
  /** Row-major 2D array */
  data: number[][]
  rowLabels?: string[]
  colLabels?: string[]
  cellSize?: number
  colorScheme?: 'warm' | 'blue' | 'diverging'
  decimals?: number
  title?: string
}>(), {
  cellSize: 48,
  colorScheme: 'warm',
  decimals: 3,
})

const rows = computed(() => props.data.length)
const cols = computed(() => props.data[0]?.length ?? 0)

const flat = computed(() => props.data.flat())
const vMin = computed(() => d3.min(flat.value) ?? 0)
const vMax = computed(() => d3.max(flat.value) ?? 1)

const colorScale = computed(() => {
  const [lo, hi] = [vMin.value, vMax.value]
  if (props.colorScheme === 'diverging') {
    return d3.scaleSequentialSymlog(d3.interpolateRdBu).domain([hi, lo])
  }
  if (props.colorScheme === 'blue') {
    return d3.scaleSequential(d3.interpolateBlues).domain([lo, hi])
  }
  // warm — Anthropic accent
  return d3.scaleSequential([
    '#1a1815',
    '#C15F3C',
  ] as unknown as (t: number) => string).domain([lo, hi])
})

function cellColor(v: number): string {
  return colorScale.value(v)
}

function textColor(v: number): string {
  // Brightness check to switch label color
  const rgb = d3.rgb(cellColor(v))
  const lum = 0.299 * rgb.r + 0.587 * rgb.g + 0.114 * rgb.b
  return lum > 140 ? '#1a1815' : '#e8e6e3'
}

const svgWidth = computed(() => cols.value * props.cellSize + (props.rowLabels ? 48 : 0))
const svgHeight = computed(() => rows.value * props.cellSize + (props.colLabels ? 28 : 0) + (props.title ? 20 : 0))

const colOffset = computed(() => props.rowLabels ? 48 : 0)
const rowOffset = computed(() => (props.title ? 20 : 0) + (props.colLabels ? 28 : 0))
</script>

<template>
  <div class="matrix-display">
    <svg :width="svgWidth" :height="svgHeight">
      <!-- Title -->
      <text v-if="title" :x="svgWidth / 2" y="14" text-anchor="middle" font-size="11" fill="var(--muted)">{{ title }}</text>

      <!-- Column labels -->
      <g v-if="colLabels">
        <text
          v-for="(lbl, j) in colLabels"
          :key="`cl-${j}`"
          :x="colOffset + j * cellSize + cellSize / 2"
          :y="(title ? 20 : 0) + 18"
          text-anchor="middle"
          font-size="10"
          fill="var(--muted)"
          font-family="var(--font-mono)"
        >{{ lbl }}</text>
      </g>

      <!-- Row labels -->
      <g v-if="rowLabels">
        <text
          v-for="(lbl, i) in rowLabels"
          :key="`rl-${i}`"
          x="44"
          :y="rowOffset + i * cellSize + cellSize / 2 + 4"
          text-anchor="end"
          font-size="10"
          fill="var(--muted)"
          font-family="var(--font-mono)"
        >{{ lbl }}</text>
      </g>

      <!-- Cells -->
      <g v-for="(row, i) in data" :key="`row-${i}`">
        <g v-for="(val, j) in row" :key="`cell-${i}-${j}`">
          <rect
            :x="colOffset + j * cellSize"
            :y="rowOffset + i * cellSize"
            :width="cellSize - 1"
            :height="cellSize - 1"
            :fill="cellColor(val)"
            rx="2"
          />
          <text
            :x="colOffset + j * cellSize + cellSize / 2"
            :y="rowOffset + i * cellSize + cellSize / 2 + 4"
            text-anchor="middle"
            font-size="10"
            font-family="var(--font-mono)"
            :fill="textColor(val)"
          >{{ val.toFixed(decimals) }}</text>
        </g>
      </g>
    </svg>
  </div>
</template>

<style scoped>
.matrix-display {
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 8px;
  overflow-x: auto;
  display: inline-block;
}
</style>
