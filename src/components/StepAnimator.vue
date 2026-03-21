<script setup lang="ts">
import type { AnimationState } from '@/composables/useAnimation'

const props = defineProps<{
  state: AnimationState
  iter: number
  convergence?: number | null
  convergenceLabel?: string
  maxIter?: number
}>()

const emit = defineEmits<{
  play: []
  pause: []
  step: []
  reset: []
}>()
</script>

<template>
  <div class="step-animator">
    <div class="controls">
      <button
        class="btn-icon"
        title="Reset"
        @click="emit('reset')"
        :disabled="state === 'idle'"
      >⟳</button>

      <button
        v-if="state !== 'playing'"
        class="btn-icon accent"
        title="Play"
        @click="emit('play')"
        :disabled="state === 'done'"
      >▶</button>
      <button
        v-else
        class="btn-icon"
        title="Pause"
        @click="emit('pause')"
      >⏸</button>

      <button
        class="btn-icon"
        title="Step"
        @click="emit('step')"
        :disabled="state === 'playing' || state === 'done'"
      >⏭</button>
    </div>

    <div class="stats">
      <div class="stat">
        <span class="stat-label">Iteration</span>
        <span class="stat-val mono">{{ iter }}<span v-if="maxIter" class="stat-max"> / {{ maxIter }}</span></span>
      </div>
      <div class="stat" v-if="convergence != null">
        <span class="stat-label">{{ convergenceLabel ?? 'sup‖ΔV‖' }}</span>
        <span class="stat-val mono" :class="{ 'text-green': convergence < 1e-4 }">
          {{ convergence.toExponential(2) }}
        </span>
      </div>
      <div class="stat">
        <span class="stat-label">Status</span>
        <span class="stat-val mono" :class="{
          'text-accent': state === 'playing',
          'text-green':  state === 'done',
          'text-muted':  state === 'idle' || state === 'paused',
        }">{{ state }}</span>
      </div>
    </div>
  </div>
</template>

<style scoped>
.step-animator {
  display: flex;
  align-items: center;
  gap: 16px;
  background: var(--panel);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 8px 14px;
  flex-wrap: wrap;
}

.controls {
  display: flex;
  gap: 6px;
}

.btn-icon {
  background: var(--card);
  border: 1px solid var(--border);
  color: var(--text);
  cursor: pointer;
  border-radius: 4px;
  padding: 4px 10px;
  font-size: 13px;
  transition: background 0.15s, color 0.15s;
  line-height: 1.4;
}
.btn-icon:hover:not(:disabled) {
  background: var(--highlight);
  border-color: var(--dim);
}
.btn-icon.accent {
  background: var(--accent);
  border-color: var(--accent);
  color: #fff;
}
.btn-icon.accent:hover:not(:disabled) {
  background: var(--accent-light);
}
.btn-icon:disabled {
  opacity: 0.4;
  cursor: not-allowed;
}

.stats {
  display: flex;
  gap: 16px;
  flex-wrap: wrap;
}

.stat {
  display: flex;
  flex-direction: column;
  gap: 1px;
}

.stat-label {
  font-size: 10px;
  color: var(--dim);
  text-transform: uppercase;
  letter-spacing: 0.05em;
}

.stat-val {
  font-size: 13px;
  color: var(--text);
}

.stat-max {
  color: var(--dim);
}
</style>
