<script setup lang="ts">
import { computed } from 'vue'
import katex from 'katex'
import { renderMath } from '@/composables/useMath'

const props = withDefaults(defineProps<{
  latex: string
  label?: string
  tag?: string         // e.g. "3.1.5"
  description?: string
  highlight?: boolean
  color?: string       // override accent color
  // structured explanation props
  purpose?: string     // what this equation does / why it exists
  intuition?: string   // economic/mathematical intuition
  notation?: string    // key symbols, semicolon-separated e.g. "β — discount; k — capital"
}>(), {
  highlight: false,
})

const mathHtml = computed(() => renderMath(props.latex, true))

// Chapters pass both theme token names (color="cyan") and CSS values
// (color="var(--cyan)", colors.cyan hex). Bare names must map to the theme
// variable, otherwise "cyan"/"green" resolve to raw CSS keywords and
// "accent" is not a colour at all.
const THEME_TOKENS = new Set(['accent', 'cyan', 'yellow', 'green', 'magenta', 'blue', 'red', 'muted', 'text'])
const accentColor = computed(() => {
  const c = props.color?.trim()
  if (!c) return undefined
  return THEME_TOKENS.has(c) ? `var(--${c})` : c
})

// Render a notation symbol with KaTeX when it is math ("k_{t+1}", "\beta",
// "V^{FT}"); fall back to plain text for prose like "participation constraint".
function renderSym(sym: string): string | null {
  const bare = sym
    .replace(/\\(text|mathrm|operatorname|mathit|mathbf)\{[^}]*\}/g, '')
    .replace(/\\[a-zA-Z]+/g, '')
  if (/[a-zA-Z]{3,}/.test(bare)) return null
  try {
    return katex.renderToString(sym, { throwOnError: true, strict: false })
  } catch {
    return null
  }
}

// Parse "sym — meaning; sym — meaning" into [{sym, meaning}]
const notationItems = computed(() => {
  if (!props.notation) return []
  return props.notation.split(';').map(s => {
    const idx = s.indexOf('—')
    const sym = (idx === -1 ? s : s.slice(0, idx)).trim()
    const meaning = idx === -1 ? '' : s.slice(idx + 1).trim()
    return { sym, meaning, html: sym ? renderSym(sym) : null }
  }).filter(x => x.sym)
})

const hasExplainer = computed(() => !!(props.purpose || props.intuition || props.notation))
</script>

<template>
  <div class="eq-card" :class="{ highlight }" :style="accentColor ? { '--eq-accent': accentColor } : {}">
    <div class="eq-header" v-if="tag || label">
      <span class="eq-tag mono" v-if="tag">({{ tag }})</span>
      <span class="eq-label" v-if="label">{{ label }}</span>
    </div>
    <div class="eq-body" v-html="mathHtml" />
    <p class="eq-desc" v-if="description">{{ description }}</p>

    <div class="eq-explainer" v-if="hasExplainer">
      <div class="explainer-divider" />
      <div class="explainer-row" v-if="purpose">
        <span class="explainer-pill purpose">Purpose</span>
        <span class="explainer-text">{{ purpose }}</span>
      </div>
      <div class="explainer-row" v-if="intuition">
        <span class="explainer-pill intuition">Intuition</span>
        <span class="explainer-text">{{ intuition }}</span>
      </div>
      <div class="explainer-row notation-row" v-if="notationItems.length">
        <span class="explainer-pill notation">Notation</span>
        <span class="notation-list">
          <span class="notation-item" v-for="(item, i) in notationItems" :key="i">
            <span v-if="item.html" class="notation-sym notation-math" v-html="item.html" />
            <code v-else class="notation-sym">{{ item.sym }}</code>
            <span class="notation-meaning" v-if="item.meaning"> — {{ item.meaning }}</span>
          </span>
        </span>
      </div>
    </div>
  </div>
</template>

<style scoped>
.eq-card {
  --eq-accent: var(--accent);
  background: var(--card);
  border: 1px solid var(--border);
  border-left: 3px solid var(--eq-accent);
  border-radius: var(--radius);
  padding: 12px 16px;
  transition: border-color 0.2s, background 0.2s;
}
.eq-card.highlight {
  background: var(--highlight);
  border-color: var(--eq-accent);
  box-shadow: 0 0 0 1px color-mix(in srgb, var(--eq-accent) 20%, transparent);
}

.eq-header {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 8px;
}

.eq-tag {
  font-size: 11px;
  color: var(--eq-accent);
  background: color-mix(in srgb, var(--eq-accent) 12%, transparent);
  border-radius: 3px;
  padding: 1px 5px;
}

.eq-label {
  font-size: 12px;
  color: var(--muted);
  font-weight: 500;
}

.eq-body {
  text-align: center;
  overflow-x: auto;
  padding: 4px 0;
}

.eq-desc {
  font-size: 12px;
  color: var(--muted);
  margin-top: 8px;
  line-height: 1.5;
}

/* ── Explainer block ── */
.eq-explainer {
  margin-top: 10px;
}

.explainer-divider {
  height: 1px;
  background: var(--border);
  margin-bottom: 10px;
}

.explainer-row {
  display: flex;
  align-items: flex-start;
  gap: 8px;
  margin-bottom: 7px;
  font-size: 12px;
  line-height: 1.55;
}

.explainer-pill {
  flex-shrink: 0;
  font-size: 10px;
  font-weight: 700;
  letter-spacing: 0.05em;
  text-transform: uppercase;
  border-radius: 3px;
  padding: 2px 6px;
  margin-top: 1px;
}

.explainer-pill.purpose {
  background: color-mix(in srgb, var(--accent) 15%, transparent);
  color: var(--accent);
}

.explainer-pill.intuition {
  background: color-mix(in srgb, var(--cyan) 15%, transparent);
  color: var(--cyan);
}

.explainer-pill.notation {
  background: color-mix(in srgb, var(--yellow) 15%, transparent);
  color: var(--yellow);
}

.explainer-text {
  color: var(--text);
  flex: 1;
}

.notation-row {
  align-items: flex-start;
}

.notation-list {
  display: flex;
  flex-wrap: wrap;
  gap: 6px 14px;
  flex: 1;
}

.notation-item {
  display: inline-flex;
  align-items: baseline;
  gap: 2px;
  color: var(--text);
}

.notation-sym {
  font-family: var(--font-mono);
  font-size: 11.5px;
  color: var(--yellow);
  background: color-mix(in srgb, var(--yellow) 10%, transparent);
  border-radius: 3px;
  padding: 0 4px;
}

.notation-math {
  font-family: inherit;
  font-size: 12.5px;
  padding: 0 5px;
}
.notation-math :deep(.katex) {
  font-size: 1em;
  color: var(--yellow);
}

.notation-meaning {
  color: var(--muted);
  font-size: 12px;
}
</style>
