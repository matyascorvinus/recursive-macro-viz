import katex from 'katex'

/** One-shot render to HTML string (for v-html) */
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
