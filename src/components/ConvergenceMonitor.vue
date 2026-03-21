<script setup lang="ts">
import { computed } from 'vue'
import * as d3 from 'd3'

const props = withDefaults(defineProps<{
  /** Array of sup-norm errors, one per iteration */
  errors: number[]
  width?: number
  height?: number
  tolerance?: number
  label?: string
}>(), {
  width: 300,
  height: 120,
  tolerance: 1e-6,
  label: 'sup‖TV − V‖',
})

const margin = { top: 10, right: 16, bottom: 32, left: 50 }

const svgW = computed(() => props.width)
const svgH = computed(() => props.height)
const iW = computed(() => svgW.value - margin.left - margin.right)
const iH = computed(() => svgH.value - margin.top - margin.bottom)

const xScale = computed(() => {
  return d3.scaleLinear().domain([0, Math.max(props.errors.length - 1, 1)]).range([0, iW.value])
})

const yScale = computed(() => {
  const maxErr = d3.max(props.errors) ?? 1
  const minErr = d3.min(props.errors.filter((e) => e > 0)) ?? 1e-10
  return d3.scaleLog().domain([minErr * 0.5, maxErr * 2]).range([iH.value, 0]).clamp(true)
})

const linePath = computed(() => {
  if (props.errors.length < 2) return ''
  const line = d3.line<number>()
    .x((_, i) => xScale.value(i))
    .y((d) => yScale.value(Math.max(d, 1e-15)))
    .curve(d3.curveMonotoneX)
  return line(props.errors) ?? ''
})

const tolY = computed(() => yScale.value(props.tolerance))

const xTicks = computed(() => xScale.value.ticks(5))
const yTicks = computed(() => yScale.value.ticks(4))

const converged = computed(() => {
  const last = props.errors.at(-1)
  return last !== undefined && last < props.tolerance
})
</script>

<template>
  <div class="convergence-monitor">
    <div class="cm-header">
      <span class="cm-label">{{ label }}</span>
      <span class="cm-badge" :class="{ converged }">
        {{ converged ? '✓ converged' : `n = ${errors.length}` }}
      </span>
    </div>
    <svg :width="svgW" :height="svgH">
      <g :transform="`translate(${margin.left},${margin.top})`">
        <!-- Grid -->
        <line
          v-for="t in yTicks"
          :key="t"
          :x1="0" :x2="iW"
          :y1="yScale(t)" :y2="yScale(t)"
          stroke="var(--border)"
          stroke-width="1"
        />
        <!-- Tolerance line -->
        <line
          v-if="tolY > 0 && tolY < iH"
          :x1="0" :x2="iW"
          :y1="tolY" :y2="tolY"
          stroke="var(--green)"
          stroke-dasharray="4 3"
          stroke-width="1"
          opacity="0.7"
        />
        <text
          v-if="tolY > 0 && tolY < iH"
          :x="iW + 2"
          :y="tolY + 4"
          font-size="9"
          fill="var(--green)"
          opacity="0.7"
        >tol</text>

        <!-- Error path -->
        <path :d="linePath" fill="none" stroke="var(--accent)" stroke-width="1.5" />

        <!-- X axis -->
        <g :transform="`translate(0,${iH})`">
          <line :x1="0" :x2="iW" stroke="var(--border)" />
          <text
            v-for="t in xTicks"
            :key="t"
            :x="xScale(t)"
            y="18"
            text-anchor="middle"
            font-size="9"
            fill="var(--dim)"
          >{{ t }}</text>
          <text :x="iW / 2" y="30" text-anchor="middle" font-size="9" fill="var(--dim)">iteration</text>
        </g>

        <!-- Y axis -->
        <g>
          <line :x1="0" :x2="0" :y1="0" :y2="iH" stroke="var(--border)" />
          <text
            v-for="t in yTicks"
            :key="t"
            x="-4"
            :y="yScale(t) + 4"
            text-anchor="end"
            font-size="8"
            fill="var(--dim)"
          >{{ t.toExponential(0) }}</text>
        </g>
      </g>
    </svg>
  </div>
</template>

<style scoped>
.convergence-monitor {
  background: var(--panel);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 8px;
}

.cm-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 4px;
}

.cm-label {
  font-size: 10px;
  color: var(--muted);
  font-family: var(--font-mono);
}

.cm-badge {
  font-size: 10px;
  font-family: var(--font-mono);
  color: var(--dim);
  background: var(--card);
  border-radius: 3px;
  padding: 1px 5px;
  border: 1px solid var(--border);
}
.cm-badge.converged {
  color: var(--green);
  border-color: var(--green);
}
</style>
