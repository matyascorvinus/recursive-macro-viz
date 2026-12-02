<script setup lang="ts">
/**
 * ExerciseCard — a self-check exercise. Either a numeric answer (checked
 * within a tolerance) or a multiple-choice question; or neither, in which
 * case the reader works it out and reveals the solution.
 *
 * Text fields accept rich text: `$inline$`, `$$display$$`, `**bold**`.
 * An optional default slot can hold an interactive widget for the exercise.
 */
import { computed, ref } from 'vue'
import { renderRich, fmt } from '@/composables/useMath'

const props = withDefaults(defineProps<{
  /** Exercise number, e.g. "9.2" */
  number?: string
  title: string
  difficulty?: 'easy' | 'medium' | 'hard'
  /** Book reference, e.g. "Exercise 9.4" or "§9.5" */
  reference?: string
  prompt: string
  /** Numeric answer (checked against reader input) */
  answer?: number
  /** Relative tolerance for numeric answers (default 1%) */
  relTol?: number
  /** Absolute tolerance floor (default 1e-3) */
  absTol?: number
  /** Label in front of the input, e.g. "k* =" (rich text) */
  answerLabel?: string
  /** Decimals used when revealing the numeric answer */
  answerDecimals?: number
  choices?: string[]
  correctChoice?: number
  hints?: string[]
  /** Solution, one paragraph per entry (rich text) */
  solution: string[]
}>(), {
  difficulty: 'medium',
  relTol: 0.01,
  absTol: 1e-3,
  answerDecimals: 4,
  hints: () => [],
})

const input = ref('')
const picked = ref<number | null>(null)
const verdict = ref<'idle' | 'right' | 'wrong'>('idle')
const hintsShown = ref(0)
const showSolution = ref(false)

const r = (s: string) => renderRich(s)
const promptHtml = computed(() => r(props.prompt))
const labelHtml = computed(() => (props.answerLabel ? r(props.answerLabel) : ''))
const choiceHtml = computed(() => (props.choices ?? []).map(r))
const hintHtml = computed(() => props.hints.map(r))
const solutionHtml = computed(() => props.solution.map(r))
const hasNumeric = computed(() => props.answer !== undefined && Number.isFinite(props.answer))
const hasChoices = computed(() => (props.choices?.length ?? 0) > 0 && props.correctChoice !== undefined)

function parseNum(s: string): number {
  const t = s.trim().replace(/−/g, '-').replace(/,/g, '')
  if (t.endsWith('%')) return parseFloat(t) / 100
  if (t.includes('/')) {
    const [a, b] = t.split('/')
    return parseFloat(a) / parseFloat(b)
  }
  return parseFloat(t)
}

function check() {
  if (hasNumeric.value) {
    const v = parseNum(input.value)
    if (!Number.isFinite(v)) { verdict.value = 'wrong'; return }
    const a = props.answer as number
    const tol = Math.max(Math.abs(a) * props.relTol, props.absTol)
    verdict.value = Math.abs(v - a) <= tol ? 'right' : 'wrong'
  } else if (hasChoices.value) {
    verdict.value = picked.value === props.correctChoice ? 'right' : 'wrong'
  }
}

function pick(i: number) {
  picked.value = i
  verdict.value = 'idle'
}

const diffColor = computed(() => ({ easy: 'var(--green)', medium: 'var(--yellow)', hard: 'var(--red)' })[props.difficulty])
</script>

<template>
  <div class="exercise" :class="verdict">
    <div class="ex-head">
      <span class="ex-pill">{{ number ? `Exercise ${number}` : 'Exercise' }}</span>
      <span class="ex-diff" :style="{ color: diffColor, borderColor: diffColor }">{{ difficulty }}</span>
      <span v-if="reference" class="ex-ref mono">{{ reference }}</span>
      <h3 class="ex-title">{{ title }}</h3>
    </div>

    <div class="ex-prompt" v-html="promptHtml" />
    <div v-if="$slots.default" class="ex-widget"><slot /></div>

    <div v-if="hasChoices" class="ex-choices">
      <button v-for="(c, i) in choiceHtml" :key="i" class="ex-choice"
        :class="{ picked: picked === i, right: verdict === 'right' && picked === i, wrong: verdict === 'wrong' && picked === i }"
        @click="pick(i)">
        <span class="ex-letter mono">{{ String.fromCharCode(65 + i) }}</span>
        <span v-html="c" />
      </button>
    </div>

    <div v-if="hasNumeric || hasChoices" class="ex-answer-row">
      <template v-if="hasNumeric">
        <label class="ex-label" v-if="answerLabel" v-html="labelHtml" />
        <input v-model="input" class="ex-input mono" type="text" inputmode="decimal" placeholder="your answer"
          @keydown.enter="check" @input="verdict = 'idle'" />
      </template>
      <button class="ex-btn primary" :disabled="hasNumeric ? !input.trim() : picked === null" @click="check">Check</button>
      <span v-if="verdict === 'right'" class="ex-verdict ok">✓ Correct</span>
      <span v-else-if="verdict === 'wrong'" class="ex-verdict bad">✗ Not quite. Try again or take a hint.</span>
    </div>

    <ul v-if="hintsShown > 0" class="ex-hints">
      <li v-for="(h, i) in hintHtml.slice(0, hintsShown)" :key="i"><span class="ex-hint-tag">Hint {{ i + 1 }}</span> <span v-html="h" /></li>
    </ul>

    <div class="ex-actions">
      <button v-if="hintsShown < hints.length" class="ex-btn" @click="hintsShown++">
        {{ hintsShown === 0 ? 'Hint' : 'Another hint' }} ({{ hintsShown + 1 }}/{{ hints.length }})
      </button>
      <button class="ex-btn" @click="showSolution = !showSolution">{{ showSolution ? 'Hide solution' : 'Show solution' }}</button>
    </div>

    <div v-if="showSolution" class="ex-solution">
      <div class="ex-sol-head">Solution</div>
      <p v-for="(p, i) in solutionHtml" :key="i" v-html="p" />
      <p v-if="hasNumeric" class="ex-final mono">Answer: {{ fmt(answer as number, answerDecimals) }}</p>
      <p v-else-if="hasChoices" class="ex-final mono">Answer: {{ String.fromCharCode(65 + (correctChoice as number)) }}</p>
    </div>
  </div>
</template>

<style scoped>
.exercise {
  background: var(--panel);
  border: 1px solid var(--border);
  border-left: 3px solid var(--magenta);
  border-radius: var(--radius-lg);
  padding: 16px 18px;
  margin-bottom: 16px;
  transition: border-color .2s;
}
.exercise.right { border-left-color: var(--green); }
.ex-head { display: flex; align-items: center; gap: 8px; flex-wrap: wrap; margin-bottom: 8px; }
.ex-pill {
  font-size: 10.5px; font-weight: 700; letter-spacing: .06em; text-transform: uppercase;
  color: var(--magenta); background: rgba(171, 71, 188, 0.14); padding: 2px 8px; border-radius: 4px;
}
.ex-diff { font-size: 10.5px; text-transform: uppercase; letter-spacing: .05em; border: 1px solid; border-radius: 4px; padding: 1px 6px; }
.ex-ref { font-size: 11px; color: var(--muted); border: 1px solid var(--border); border-radius: 4px; padding: 1px 6px; }
.ex-title { font-size: 15px; font-weight: 600; color: var(--text); margin: 0; flex-basis: 100%; }
.ex-prompt { font-size: 13.5px; line-height: 1.7; color: var(--text); opacity: .92; }
.ex-prompt :deep(.katex-display), .ex-solution :deep(.katex-display) { margin: 8px 0; overflow-x: auto; overflow-y: hidden; }
.ex-widget { margin-top: 10px; background: var(--bg); border: 1px solid var(--border); border-radius: var(--radius); padding: 10px 12px; }
.ex-choices { display: flex; flex-direction: column; gap: 6px; margin-top: 10px; }
.ex-choice {
  display: flex; gap: 10px; align-items: flex-start; text-align: left; font-size: 13px; line-height: 1.55;
  background: var(--card); color: var(--text); border: 1px solid var(--border); border-radius: 6px; padding: 7px 10px; cursor: pointer;
}
.ex-choice:hover { border-color: var(--dim); }
.ex-choice.picked { border-color: var(--magenta); }
.ex-choice.right { border-color: var(--green); background: rgba(76, 175, 80, 0.1); }
.ex-choice.wrong { border-color: var(--red); background: rgba(255, 107, 107, 0.08); }
.ex-letter { color: var(--magenta); font-weight: 700; }
.ex-answer-row { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; margin-top: 12px; }
.ex-label { font-size: 13px; color: var(--text); }
.ex-input {
  width: 140px; background: var(--bg); color: var(--text); border: 1px solid var(--border); border-radius: 5px;
  padding: 5px 8px; font-size: 13px;
}
.ex-input:focus { outline: none; border-color: var(--magenta); }
.ex-verdict { font-size: 12.5px; }
.ex-verdict.ok { color: var(--green); }
.ex-verdict.bad { color: var(--red); }
.ex-hints { list-style: none; padding: 0; margin: 12px 0 0; display: flex; flex-direction: column; gap: 6px; }
.ex-hints li { font-size: 13px; line-height: 1.6; color: var(--text); background: var(--highlight); border-radius: 5px; padding: 6px 10px; }
.ex-hint-tag { font-size: 10.5px; font-weight: 700; color: var(--yellow); text-transform: uppercase; letter-spacing: .05em; margin-right: 4px; }
.ex-actions { display: flex; gap: 8px; margin-top: 12px; flex-wrap: wrap; }
.ex-btn {
  font-size: 12px; padding: 5px 12px; border-radius: 5px; cursor: pointer;
  background: var(--card); color: var(--text); border: 1px solid var(--border);
}
.ex-btn:hover:not(:disabled) { border-color: var(--dim); }
.ex-btn:disabled { opacity: .45; cursor: default; }
.ex-btn.primary { background: rgba(171, 71, 188, 0.16); border-color: rgba(171, 71, 188, 0.5); color: #d59ee0; }
.ex-solution { margin-top: 12px; padding: 12px 14px; border-radius: var(--radius); background: var(--bg); border: 1px solid var(--border); }
.ex-sol-head { font-size: 11px; font-weight: 700; text-transform: uppercase; letter-spacing: .06em; color: var(--green); margin-bottom: 6px; }
.ex-solution p { font-size: 13px; line-height: 1.7; color: var(--text); margin-bottom: 6px; }
.ex-final { color: var(--accent-light) !important; font-size: 12.5px !important; }
</style>
