import { ref, onUnmounted } from 'vue'

export type AnimationState = 'idle' | 'playing' | 'paused' | 'done'

export interface AnimationOptions {
  maxIter?: number
  frameMs?: number
  /** Return false to stop, or call done manually */
  onStep: (iter: number) => boolean | void
  onDone?: () => void
}

export function useAnimation(opts: AnimationOptions) {
  const iter = ref(0)
  const state = ref<AnimationState>('idle')
  const maxIter = opts.maxIter ?? 500

  let rafId: number | null = null
  let lastTs = 0

  function tick(ts: number) {
    if (state.value !== 'playing') return
    const frameMs = opts.frameMs ?? 120
    if (ts - lastTs < frameMs) {
      rafId = requestAnimationFrame(tick)
      return
    }
    lastTs = ts

    const cont = opts.onStep(iter.value)
    iter.value++

    if (cont === false || iter.value >= maxIter) {
      state.value = 'done'
      opts.onDone?.()
      return
    }
    rafId = requestAnimationFrame(tick)
  }

  function play() {
    if (state.value === 'done') return
    state.value = 'playing'
    lastTs = 0
    rafId = requestAnimationFrame(tick)
  }

  function pause() {
    if (rafId !== null) cancelAnimationFrame(rafId)
    if (state.value === 'playing') state.value = 'paused'
  }

  function step() {
    if (state.value === 'done') return
    const cont = opts.onStep(iter.value)
    iter.value++
    if (cont === false || iter.value >= maxIter) {
      state.value = 'done'
      opts.onDone?.()
    } else {
      state.value = 'paused'
    }
  }

  function reset() {
    if (rafId !== null) cancelAnimationFrame(rafId)
    iter.value = 0
    state.value = 'idle'
  }

  onUnmounted(() => {
    if (rafId !== null) cancelAnimationFrame(rafId)
  })

  return { iter, state, play, pause, step, reset }
}
