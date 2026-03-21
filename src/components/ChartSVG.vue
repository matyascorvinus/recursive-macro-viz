<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted } from 'vue'

const props = withDefaults(defineProps<{
  width?: number
  height?: number
  /** If true, uses ResizeObserver to fill container */
  responsive?: boolean
  /** Margins for axes */
  marginTop?: number
  marginRight?: number
  marginBottom?: number
  marginLeft?: number
  /** Optional title */
  title?: string
}>(), {
  width: 600,
  height: 360,
  responsive: true,
  marginTop: 20,
  marginRight: 20,
  marginBottom: 40,
  marginLeft: 52,
})

const containerRef = ref<HTMLDivElement | null>(null)
const containerW = ref(props.width)
const containerH = ref(props.height)

let ro: ResizeObserver | null = null

onMounted(() => {
  if (!props.responsive || !containerRef.value) return
  ro = new ResizeObserver((entries) => {
    const entry = entries[0]
    if (entry) {
      containerW.value = entry.contentRect.width
      containerH.value = entry.contentRect.height
    }
  })
  ro.observe(containerRef.value)
})

onUnmounted(() => ro?.disconnect())

/** Expose inner drawing area dimensions to slot */
const innerW = computed(() => containerW.value - props.marginLeft - props.marginRight)
const innerH = computed(() => containerH.value - props.marginTop - props.marginBottom)
</script>

<template>
  <div class="chart-container" ref="containerRef">
    <div class="chart-title" v-if="title">{{ title }}</div>
    <svg
      :width="containerW"
      :height="containerH"
      class="chart-svg"
    >
      <g :transform="`translate(${marginLeft},${marginTop})`">
        <!-- Default slot receives inner dimensions -->
        <slot :w="innerW" :h="innerH" :margin="{ top: marginTop, right: marginRight, bottom: marginBottom, left: marginLeft }" />
      </g>
    </svg>
  </div>
</template>

<style scoped>
.chart-container {
  position: relative;
  width: 100%;
  height: 100%;
  min-height: 200px;
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  overflow: hidden;
}

.chart-title {
  position: absolute;
  top: 8px;
  left: 0;
  right: 0;
  text-align: center;
  font-size: 12px;
  font-weight: 600;
  color: var(--muted);
  pointer-events: none;
  z-index: 1;
}

.chart-svg {
  display: block;
}
</style>
