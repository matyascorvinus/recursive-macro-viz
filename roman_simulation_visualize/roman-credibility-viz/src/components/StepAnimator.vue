<script setup lang="ts">
import type { AnimationState } from '@/composables/useAnimation'

const props = defineProps<{
  state: AnimationState
  iter: number
  maxIter?: number
  label?: string
  error?: number
  tolerance?: number
}>()

const emit = defineEmits<{
  play: []
  pause: []
  step: []
  reset: []
}>()

function statusLabel(): string {
  if (props.state === 'idle') return 'Ready'
  if (props.state === 'playing') return 'Running…'
  if (props.state === 'paused') return `Paused (k=${props.iter})`
  return `Done (k=${props.iter})`
}

function statusClass(): string {
  if (props.state === 'done') return 'done'
  if (props.state === 'playing') return 'running'
  return ''
}

const converged = () =>
  props.error !== undefined && props.tolerance !== undefined && props.error < props.tolerance
</script>

<template>
  <div class="step-animator">
    <div class="anim-controls">
      <button class="anim-btn" @click="emit('play')" :disabled="state === 'playing' || state === 'done'" title="Play">▶</button>
      <button class="anim-btn" @click="emit('pause')" :disabled="state !== 'playing'" title="Pause">⏸</button>
      <button class="anim-btn" @click="emit('step')" :disabled="state === 'playing' || state === 'done'" title="Step">⏭</button>
      <button class="anim-btn reset" @click="emit('reset')" title="Reset">↺</button>

      <div class="anim-info">
        <span class="iter-badge mono">k={{ iter }}<span v-if="maxIter"> / {{ maxIter }}</span></span>
        <span class="status-badge" :class="statusClass()">{{ statusLabel() }}</span>
        <span v-if="converged()" class="conv-badge">✓ converged</span>
      </div>
    </div>

    <div class="anim-label" v-if="label">{{ label }}</div>
  </div>
</template>

<style scoped>
.step-animator { display: flex; flex-direction: column; gap: 6px; }
.anim-controls { display: flex; align-items: center; gap: 6px; flex-wrap: wrap; }
.anim-btn { background: var(--card); border: 1px solid var(--border); color: var(--text); cursor: pointer; border-radius: 4px; padding: 4px 10px; font-size: 13px; transition: background 0.15s, color 0.15s; }
.anim-btn:hover:not(:disabled) { background: var(--highlight); border-color: var(--dim); }
.anim-btn:disabled { opacity: 0.4; cursor: not-allowed; }
.anim-btn.reset { color: var(--muted); }
.anim-info { display: flex; align-items: center; gap: 8px; margin-left: 4px; flex-wrap: wrap; }
.iter-badge { font-size: 11px; color: var(--accent); background: color-mix(in srgb, var(--accent) 10%, transparent); border-radius: 3px; padding: 2px 7px; }
.status-badge { font-size: 11px; color: var(--muted); }
.status-badge.running { color: var(--cyan); }
.status-badge.done { color: var(--recommit); }
.conv-badge { font-size: 11px; font-weight: 700; color: var(--recommit); background: color-mix(in srgb, var(--recommit) 12%, transparent); border-radius: 3px; padding: 2px 7px; }
.anim-label { font-size: 11px; color: var(--dim); font-style: italic; }
</style>
