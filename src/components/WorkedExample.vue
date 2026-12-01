<script setup lang="ts">
/**
 * WorkedExample — a step-by-step calculation the reader can reveal one step
 * at a time. Steps can be computed from the chapter's sliders, so the numbers
 * update live; put those sliders in the default slot.
 *
 * Text fields accept rich text: `$inline$`, `$$display$$`, `**bold**`.
 */
import { computed, ref, watch } from 'vue'
import { renderRich, renderMath } from '@/composables/useMath'

export interface ExampleStep {
  /** Short heading for the step, e.g. "Factor prices" */
  title?: string
  /** Explanation (rich text) */
  text?: string
  /** Display equation for the step (plain LaTeX, no $) */
  latex?: string
  /** Highlighted numeric result, plain LaTeX, e.g. "k^* = 0.192" */
  result?: string
}

const props = withDefaults(defineProps<{
  title: string
  /** Book reference shown as a pill, e.g. "§9.3" or "Example 3.1" */
  reference?: string
  /** Problem statement (rich text) */
  problem?: string
  steps: ExampleStep[]
  /** Takeaway shown after the final step (rich text) */
  conclusion?: string
  /** Reveal steps one at a time (default) or show all at once */
  stepwise?: boolean
}>(), {
  stepwise: true,
})

const shown = ref(props.stepwise ? 1 : props.steps.length)
watch(() => props.steps.length, (n) => { if (shown.value > n) shown.value = n })

const visible = computed(() => props.steps.slice(0, shown.value))
const done = computed(() => shown.value >= props.steps.length)

const problemHtml = computed(() => (props.problem ? renderRich(props.problem) : ''))
const conclusionHtml = computed(() => (props.conclusion ? renderRich(props.conclusion) : ''))
const stepHtml = computed(() =>
  visible.value.map((s) => ({
    title: s.title,
    text: s.text ? renderRich(s.text) : '',
    latex: s.latex ? renderMath(s.latex, true) : '',
    result: s.result ? renderMath(s.result, false) : '',
  })),
)
</script>

<template>
  <div class="worked">
    <div class="we-head">
      <span class="we-pill">Worked example</span>
      <span v-if="reference" class="we-ref mono">{{ reference }}</span>
      <h3 class="we-title">{{ title }}</h3>
    </div>
    <div v-if="problem" class="we-problem" v-html="problemHtml" />
    <div v-if="$slots.default" class="we-controls"><slot /></div>

    <ol class="we-steps">
      <li v-for="(s, i) in stepHtml" :key="i" class="we-step">
        <span class="we-num mono">{{ i + 1 }}</span>
        <div class="we-body">
          <div v-if="s.title" class="we-step-title">{{ s.title }}</div>
          <div v-if="s.text" class="we-text" v-html="s.text" />
          <div v-if="s.latex" class="we-latex" v-html="s.latex" />
          <div v-if="s.result" class="we-result"><span class="we-arrow">⇒</span> <span v-html="s.result" /></div>
        </div>
      </li>
    </ol>

    <div v-if="done && conclusion" class="we-conclusion" v-html="conclusionHtml" />

    <div class="we-actions">
      <button v-if="!done" class="we-btn primary" @click="shown++">Next step ({{ shown + 1 }}/{{ steps.length }})</button>
      <button v-if="!done" class="we-btn" @click="shown = steps.length">Show all</button>
      <button v-if="stepwise && shown > 1" class="we-btn" @click="shown = 1">Start over</button>
    </div>
  </div>
</template>

<style scoped>
.worked {
  background: var(--panel);
  border: 1px solid var(--border);
  border-left: 3px solid var(--cyan);
  border-radius: var(--radius-lg);
  padding: 16px 18px;
  margin-bottom: 16px;
}
.we-head { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; margin-bottom: 8px; }
.we-pill {
  font-size: 10.5px; font-weight: 700; letter-spacing: .06em; text-transform: uppercase;
  color: var(--cyan); background: rgba(38, 198, 218, 0.12); padding: 2px 8px; border-radius: 4px;
}
.we-ref { font-size: 11px; color: var(--muted); border: 1px solid var(--border); border-radius: 4px; padding: 1px 6px; }
.we-title { font-size: 15px; font-weight: 600; color: var(--text); margin: 0; flex-basis: 100%; }
.we-problem { color: var(--text); font-size: 13.5px; line-height: 1.7; margin-bottom: 10px; opacity: .92; }
.we-controls {
  display: grid; grid-template-columns: repeat(auto-fill, minmax(200px, 1fr)); gap: 10px 18px;
  background: var(--bg); border: 1px solid var(--border); border-radius: var(--radius); padding: 10px 12px; margin-bottom: 12px;
}
.we-steps { list-style: none; padding: 0; margin: 0; display: flex; flex-direction: column; gap: 10px; }
.we-step { display: flex; gap: 12px; align-items: flex-start; animation: we-in .25s ease; }
@keyframes we-in { from { opacity: 0; transform: translateY(4px); } to { opacity: 1; transform: none; } }
.we-num {
  flex: 0 0 22px; height: 22px; border-radius: 50%; background: var(--card); border: 1px solid var(--border);
  color: var(--cyan); font-size: 11px; display: flex; align-items: center; justify-content: center; margin-top: 1px;
}
.we-body { flex: 1; min-width: 0; }
.we-step-title { font-size: 12.5px; font-weight: 600; color: var(--accent-light); margin-bottom: 2px; }
.we-text { font-size: 13px; color: var(--text); line-height: 1.65; opacity: .9; }
.we-latex { overflow-x: auto; overflow-y: hidden; margin: 2px 0; }
.we-latex :deep(.katex-display) { margin: 6px 0; text-align: left; }
.we-result {
  display: inline-flex; align-items: center; gap: 6px; margin-top: 4px; padding: 3px 10px;
  background: rgba(193, 95, 60, 0.12); border: 1px solid rgba(193, 95, 60, 0.35); border-radius: 5px; color: var(--text);
}
.we-arrow { color: var(--accent-light); }
.we-conclusion {
  margin-top: 12px; padding: 10px 12px; border-radius: var(--radius); background: var(--highlight);
  border: 1px dashed var(--border); font-size: 13px; line-height: 1.65; color: var(--text);
}
.we-actions { display: flex; gap: 8px; margin-top: 12px; flex-wrap: wrap; }
.we-btn {
  font-size: 12px; padding: 5px 12px; border-radius: 5px; cursor: pointer;
  background: var(--card); color: var(--text); border: 1px solid var(--border);
}
.we-btn:hover { border-color: var(--dim); }
.we-btn.primary { background: rgba(38, 198, 218, 0.14); border-color: rgba(38, 198, 218, 0.45); color: var(--cyan); }
</style>
