<script setup lang="ts">
import { computed } from 'vue'
import * as d3 from 'd3'

type Vec2 = [number, number]

const props = withDefaults(defineProps<{
  /** f(x,y) → [dx, dy] */
  vectorField: (x: number, y: number) => Vec2
  /** Optional trajectories [[x0,y0]] → computed internally up to maxSteps */
  trajectories?: Vec2[]
  xDomain: Vec2
  yDomain: Vec2
  width?: number
  height?: number
  gridN?: number          // vector field grid density
  maxSteps?: number       // trajectory integration steps
  dt?: number             // Euler step size
  /** Colors: 0=accent, 1=cyan, 2=yellow */
  trajectoryColors?: string[]
}>(), {
  width: 400,
  height: 360,
  gridN: 18,
  maxSteps: 300,
  dt: 0.02,
  trajectoryColors: () => ['var(--accent)', 'var(--cyan)', 'var(--yellow)', 'var(--magenta)'],
})

const margin = { top: 12, right: 12, bottom: 36, left: 44 }

const iW = computed(() => props.width - margin.left - margin.right)
const iH = computed(() => props.height - margin.top - margin.bottom)

const xSc = computed(() => d3.scaleLinear().domain(props.xDomain).range([0, iW.value]))
const ySc = computed(() => d3.scaleLinear().domain(props.yDomain).range([iH.value, 0]))

/** Vector field arrows */
const arrows = computed(() => {
  const out: { x: number; y: number; dx: number; dy: number; mag: number }[] = []
  const nx = props.gridN
  const ny = Math.round(nx * iH.value / iW.value)
  const xs = d3.range(nx + 1).map((i) => props.xDomain[0] + (i / nx) * (props.xDomain[1] - props.xDomain[0]))
  const ys = d3.range(ny + 1).map((i) => props.yDomain[0] + (i / ny) * (props.yDomain[1] - props.yDomain[0]))
  const mags: number[] = []
  const raw = xs.flatMap((x) =>
    ys.map((y) => {
      const [dx, dy] = props.vectorField(x, y)
      const mag = Math.sqrt(dx * dx + dy * dy)
      mags.push(mag)
      return { x, y, dx, dy, mag }
    })
  )
  const maxMag = d3.max(mags) ?? 1
  const arrowLen = (iW.value / nx) * 0.42
  return raw.map(({ x, y, dx, dy, mag }) => {
    const norm = mag > 0 ? mag / maxMag : 0
    const len = norm * arrowLen
    const angle = Math.atan2(dy, dx)
    return { x, y, dx, dy, mag, norm, len, angle }
  })
})

/** Forward Euler integration from each starting point */
const paths = computed(() => {
  if (!props.trajectories?.length) return []
  return props.trajectories.map(([x0, y0]) => {
    const pts: Vec2[] = [[x0, y0]]
    let x = x0
    let y = y0
    for (let s = 0; s < props.maxSteps; s++) {
      const [dx, dy] = props.vectorField(x, y)
      x += dx * props.dt
      y += dy * props.dt
      if (
        x < props.xDomain[0] - 0.1 || x > props.xDomain[1] + 0.1 ||
        y < props.yDomain[0] - 0.1 || y > props.yDomain[1] + 0.1
      ) break
      pts.push([x, y])
    }
    return pts
  })
})

const lineGen = d3.line<Vec2>().curve(d3.curveCatmullRom)

function svgPath(pts: Vec2[]): string {
  return lineGen.x((p) => xSc.value(p[0])).y((p) => ySc.value(p[1]))(pts) ?? ''
}

const xTicks = computed(() => xSc.value.ticks(5))
const yTicks = computed(() => ySc.value.ticks(5))
</script>

<template>
  <div class="phase-portrait">
    <svg :width="width" :height="height">
      <defs>
        <marker id="arr" markerWidth="4" markerHeight="4" refX="2" refY="2" orient="auto">
          <path d="M0,0 L4,2 L0,4 Z" fill="var(--dim)" />
        </marker>
      </defs>

      <g :transform="`translate(${margin.left},${margin.top})`">
        <!-- Background grid -->
        <line v-for="t in xTicks" :key="`xg-${t}`"
          :x1="xSc(t)" :x2="xSc(t)" :y1="0" :y2="iH"
          stroke="var(--border)" stroke-width="1" />
        <line v-for="t in yTicks" :key="`yg-${t}`"
          :x1="0" :x2="iW" :y1="ySc(t)" :y2="ySc(t)"
          stroke="var(--border)" stroke-width="1" />

        <!-- Axes -->
        <line v-if="xDomain[0] <= 0 && xDomain[1] >= 0"
          :x1="xSc(0)" :x2="xSc(0)" :y1="0" :y2="iH"
          stroke="var(--dim)" stroke-width="1" />
        <line v-if="yDomain[0] <= 0 && yDomain[1] >= 0"
          :x1="0" :x2="iW" :y1="ySc(0)" :y2="ySc(0)"
          stroke="var(--dim)" stroke-width="1" />

        <!-- Vector field -->
        <g v-for="(a, idx) in arrows" :key="`a-${idx}`"
          :opacity="0.3 + a.norm * 0.55">
          <line
            :x1="xSc(a.x)"
            :y1="ySc(a.y)"
            :x2="xSc(a.x) + Math.cos(a.angle) * a.len"
            :y2="ySc(a.y) - Math.sin(a.angle) * a.len"
            stroke="var(--muted)"
            stroke-width="1"
            marker-end="url(#arr)"
          />
        </g>

        <!-- Trajectories -->
        <path
          v-for="(pts, pi) in paths"
          :key="`traj-${pi}`"
          :d="svgPath(pts)"
          fill="none"
          :stroke="trajectoryColors[pi % trajectoryColors.length]"
          stroke-width="2"
          opacity="0.9"
        />
        <!-- Start dots -->
        <circle
          v-for="([x0, y0], pi) in (trajectories ?? [])"
          :key="`dot-${pi}`"
          :cx="xSc(x0)"
          :cy="ySc(y0)"
          r="4"
          :fill="trajectoryColors[pi % trajectoryColors.length]"
        />

        <!-- X axis ticks -->
        <g :transform="`translate(0,${iH})`">
          <line :x1="0" :x2="iW" stroke="var(--border)" />
          <text v-for="t in xTicks" :key="`xt-${t}`"
            :x="xSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t }}</text>
        </g>
        <!-- Y axis ticks -->
        <g>
          <line :x1="0" :x2="0" :y1="0" :y2="iH" stroke="var(--border)" />
          <text v-for="t in yTicks" :key="`yt-${t}`"
            x="-6" :y="ySc(t) + 4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t }}</text>
        </g>
      </g>
    </svg>
  </div>
</template>

<style scoped>
.phase-portrait {
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  overflow: hidden;
  display: inline-block;
}
</style>
