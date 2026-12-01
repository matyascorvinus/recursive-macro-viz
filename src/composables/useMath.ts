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

function escapeHtml(s: string): string {
  return s
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
}

/**
 * Render prose that contains math: `$...$` is inline KaTeX, `$$...$$` is
 * display KaTeX, `**bold**` is bold, `\$` is a literal dollar sign and a
 * blank line starts a new paragraph. Everything else is HTML-escaped, so the
 * result is safe for v-html.
 *
 * Author strings with String.raw`...` (or doubled backslashes in bound
 * attributes) so `\beta` reaches KaTeX intact.
 */
export function renderRich(text: string): string {
  const DOLLAR = '\u0000'
  const src = text.replace(/\\\$/g, DOLLAR)
  const out: string[] = []
  const re = /\$\$([\s\S]+?)\$\$|\$([^$]+?)\$/g
  let last = 0
  let m: RegExpExecArray | null
  const prose = (s: string) =>
    escapeHtml(s.replace(new RegExp(DOLLAR, 'g'), '$'))
      .replace(/\*\*([^*]+)\*\*/g, '<strong>$1</strong>')
      .replace(/\n\s*\n/g, '<br><br>')
  while ((m = re.exec(src)) !== null) {
    out.push(prose(src.slice(last, m.index)))
    if (m[1] !== undefined) out.push(renderMath(m[1].replace(new RegExp(DOLLAR, 'g'), '\\$'), true))
    else out.push(renderMath(m[2].replace(new RegExp(DOLLAR, 'g'), '\\$'), false))
    last = re.lastIndex
  }
  out.push(prose(src.slice(last)))
  return out.join('')
}

/** Format a number for display in examples: fixed decimals, '−' minus sign, NaN-safe. */
export function fmt(x: number, decimals = 3): string {
  if (!Number.isFinite(x)) return x > 0 ? '∞' : x < 0 ? '−∞' : '—'
  const s = x.toFixed(decimals)
  return s.startsWith('-') ? '−' + s.slice(1) : s
}
