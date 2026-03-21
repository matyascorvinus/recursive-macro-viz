import { ref, onMounted, watchEffect, type Ref } from 'vue'
import katex from 'katex'

/** Render LaTeX into a ref'd DOM element */
export function useMath(
  el: Ref<HTMLElement | null | undefined>,
  latex: Ref<string>,
  options: { displayMode?: boolean; throwOnError?: boolean } = {}
) {
  const error = ref<string | null>(null)

  watchEffect(() => {
    if (!el.value || !latex.value) return
    try {
      katex.render(latex.value, el.value, {
        displayMode: options.displayMode ?? false,
        throwOnError: false,
        strict: false,
        ...options,
      })
      error.value = null
    } catch (e) {
      error.value = String(e)
    }
  })

  return { error }
}

/** One-shot render to string (for v-html) */
export function renderMath(latex: string, displayMode = false): string {
  try {
    return katex.renderToString(latex, {
      displayMode,
      throwOnError: false,
      strict: false,
    })
  } catch {
    return `<span style="color:var(--red)">[LaTeX error]</span>`
  }
}

/** Composable for inline math inside template using v-html */
export function useInlineMath(latex: Ref<string>) {
  const html = ref('')

  watchEffect(() => {
    html.value = renderMath(latex.value, false)
  })

  return { html }
}

/** Composable for display math */
export function useDisplayMath(latex: Ref<string>) {
  const html = ref('')

  watchEffect(() => {
    html.value = renderMath(latex.value, true)
  })

  return { html }
}
