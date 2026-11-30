<script setup lang="ts">
import { ref, computed, watch } from 'vue'
import katex from 'katex'

interface Equation {
  tag: string
  latex: string
  description: string
  quality: 'tagged' | 'untagged_plausible'
  section: string
  page: string                  // PDF page of the 2018 edition
  status?: 'ok' | 'partial' | 'broken'   // set by equations/build_equations.mjs
  explanation?: string          // what the equation says, in words
}

// One lazy chunk per chapter (built by `npm run equations`), so opening the
// drawer fetches ~30 KB instead of the whole 3,226-equation catalog.
const loaders = import.meta.glob<{ default: Equation[] }>('../data/equations/*.json')

const props = defineProps<{ chapter: number }>()

const open      = ref(false)
const taggedOnly = ref(true)
const loading   = ref(false)
const page      = ref(0)
const PAGE_SIZE = 30

const allEqs = ref<Equation[]>([])

// Lazy-load the JSON only when the drawer is first opened
watch(open, async (isOpen) => {
  if (!isOpen || allEqs.value.length > 0) return
  loading.value = true
  try {
    const load = loaders[`../data/equations/${props.chapter}.json`]
    allEqs.value = load ? (await load()).default : []
  } finally {
    loading.value = false
  }
}, { immediate: false })

// Reset page when filter or chapter changes
watch(taggedOnly, () => { page.value = 0 })

const filtered = computed(() =>
  taggedOnly.value
    ? allEqs.value.filter((e) => e.quality === 'tagged')
    : allEqs.value
)

const taggedCount = computed(() => allEqs.value.filter((e) => e.quality === 'tagged').length)
const totalCount  = computed(() => allEqs.value.length)

// Paginated slice
const visible   = computed(() => filtered.value.slice(0, (page.value + 1) * PAGE_SIZE))
const hasMore   = computed(() => visible.value.length < filtered.value.length)
const remaining = computed(() => filtered.value.length - visible.value.length)

function loadMore() { page.value++ }

// Group visible equations by section
const grouped = computed(() => {
  const map = new Map<string, Equation[]>()
  for (const eq of visible.value) {
    const sec = eq.section || 'General'
    if (!map.has(sec)) map.set(sec, [])
    map.get(sec)!.push(eq)
  }
  return map
})

// Lightweight render: KaTeX display only, no full EquationCard overhead.
// Equations whose decode still does not parse (or was cut off with "...")
// are shown as flagged source instead of KaTeX's red error dump; the build
// script reports how many remain.
type Rendered = { html: string; status: 'ok' | 'partial' | 'broken' }

function escapeHtml(s: string) {
  return s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
}

const renderCache = new Map<string, Rendered>()
function renderEq(latex: string): Rendered {
  const hit = renderCache.get(latex)
  if (hit) return hit
  const truncated = /\.\.\.\s*$/.test(latex.trim())
  let out: Rendered
  try {
    const html = katex.renderToString(latex, { displayMode: true, throwOnError: true, strict: false })
    out = { html, status: truncated ? 'partial' : 'ok' }
  } catch {
    out = { html: `<code class="eq-raw">${escapeHtml(latex)}</code>`, status: 'broken' }
  }
  renderCache.set(latex, out)
  return out
}

// Descriptions are surrounding book text cut at 120 chars by the extractor.
function contextText(desc: string) {
  const d = desc.trim()
  if (d.length >= 118 && !/[.!?:)]$/.test(d)) return d + '…'
  return d
}
</script>

<template>
  <div class="eq-drawer">
    <!-- Toggle bar -->
    <button class="drawer-toggle" @click="open = !open">
      <span class="toggle-icon" :class="{ open }">▶</span>
      <span class="toggle-label">
        All equations from the textbook
        <span class="toggle-counts" v-if="allEqs.length">
          {{ taggedCount }} tagged · {{ totalCount }} total
        </span>
      </span>
      <span class="toggle-hint">{{ open ? 'collapse' : 'expand' }}</span>
    </button>

    <Transition name="drawer">
      <div v-if="open" class="drawer-body">

        <!-- Loading -->
        <div v-if="loading" class="loading-msg">Loading equations…</div>

        <template v-else-if="allEqs.length">
          <!-- Filter bar -->
          <div class="filter-bar">
            <label class="filter-toggle">
              <input type="checkbox" v-model="taggedOnly" @change="page = 0" />
              <span>Tagged only ({{ taggedCount }})</span>
            </label>
            <span class="filter-note">
              Showing {{ visible.length }} of {{ filtered.length }}
            </span>
          </div>

          <!-- Grouped equations — lightweight rows -->
          <div v-for="[section, eqs] in grouped" :key="section" class="eq-group">
            <div class="group-header">{{ section }}</div>
            <div class="eq-rows">
              <div v-for="(eq, i) in eqs" :key="i" class="eq-row-item">
                <div class="eq-meta">
                  <span v-if="eq.tag" class="eq-tag">{{ eq.tag }}</span>
                  <span v-if="eq.page" class="eq-page" title="PDF page">p.{{ eq.page }}</span>
                  <span
                    v-if="renderEq(eq.latex).status !== 'ok'"
                    class="eq-flag"
                    :title="renderEq(eq.latex).status === 'broken'
                      ? 'Decoded LaTeX does not parse — showing source. Check the textbook page.'
                      : 'Equation was cut off during extraction — see the textbook page for the full form.'"
                  >{{ renderEq(eq.latex).status === 'broken' ? 'source' : 'partial' }}</span>
                </div>
                <div class="eq-math" v-html="renderEq(eq.latex).html" />
                <div v-if="eq.explanation" class="eq-explain">{{ eq.explanation }}</div>
                <div v-if="eq.description" class="eq-desc">
                  <span class="eq-desc-label">Context</span> {{ contextText(eq.description) }}
                </div>
              </div>
            </div>
          </div>

          <!-- Load more -->
          <div v-if="hasMore" class="load-more">
            <button class="load-btn" @click="loadMore">
              Show {{ Math.min(PAGE_SIZE, remaining) }} more
              <span class="remain">({{ remaining }} remaining)</span>
            </button>
          </div>
        </template>

        <div v-else-if="!loading" class="empty-msg">No equations found for this chapter.</div>
      </div>
    </Transition>
  </div>
</template>

<style scoped>
.eq-drawer {
  margin-top: 2.5rem;
  border-top: 1px solid var(--border, #2a2a2a);
}

/* Toggle */
.drawer-toggle {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  width: 100%;
  padding: 0.75rem 0.5rem;
  background: transparent;
  border: none;
  color: var(--muted, #888);
  font-size: 0.85rem;
  cursor: pointer;
  text-align: left;
  transition: color 0.15s;
}
.drawer-toggle:hover { color: var(--fg, #e2e2e2); }

.toggle-icon {
  font-size: 0.6rem;
  transition: transform 0.2s ease;
  color: var(--accent, #c8a96e);
  flex-shrink: 0;
}
.toggle-icon.open { transform: rotate(90deg); }

.toggle-label { flex: 1; font-weight: 500; }

.toggle-counts {
  margin-left: 0.5rem;
  font-weight: 400;
  opacity: 0.6;
  font-size: 0.78rem;
}

.toggle-hint { font-size: 0.73rem; opacity: 0.4; }

/* Body */
.drawer-body { padding: 0 0 2rem; }

.drawer-enter-active,
.drawer-leave-active {
  transition: opacity 0.18s ease;
}
.drawer-enter-from,
.drawer-leave-to { opacity: 0; }

/* Filter */
.filter-bar {
  display: flex;
  align-items: center;
  gap: 1.25rem;
  padding: 0.5rem 0 0.75rem;
  flex-wrap: wrap;
}
.filter-toggle {
  display: flex;
  align-items: center;
  gap: 0.4rem;
  cursor: pointer;
  font-size: 0.82rem;
  color: var(--fg, #e2e2e2);
  user-select: none;
}
.filter-toggle input { accent-color: var(--accent, #c8a96e); }
.filter-note { font-size: 0.75rem; color: var(--dim, #555); }

/* Groups */
.eq-group { margin-bottom: 1.25rem; }

.group-header {
  font-size: 0.7rem;
  font-weight: 600;
  text-transform: uppercase;
  letter-spacing: 0.07em;
  color: var(--dim, #555);
  padding: 0.3rem 0;
  border-bottom: 1px solid var(--border, #2a2a2a);
  margin-bottom: 0.5rem;
}

/* Equation rows — compact, no full card */
.eq-rows { display: flex; flex-direction: column; gap: 0.4rem; }

.eq-row-item {
  display: grid;
  grid-template-columns: 60px 1fr;
  grid-template-rows: auto auto;
  gap: 0 0.75rem;
  padding: 0.5rem 0.4rem;
  border-radius: 4px;
  background: var(--card, #111);
  border-left: 2px solid var(--border, #2a2a2a);
  transition: border-color 0.15s;
}
.eq-row-item:hover { border-left-color: var(--accent, #c8a96e); }

.eq-meta {
  grid-row: 1;
  grid-column: 1;
  display: flex;
  align-items: center;
  padding-top: 0.25rem;
}
.eq-tag {
  font-size: 0.7rem;
  font-family: monospace;
  color: var(--accent, #c8a96e);
  background: color-mix(in srgb, var(--accent, #c8a96e) 12%, transparent);
  border-radius: 3px;
  padding: 1px 4px;
  white-space: nowrap;
}
.eq-page {
  font-size: 0.68rem;
  font-family: monospace;
  color: var(--dim, #555);
}

.eq-meta { flex-direction: column; align-items: flex-start; gap: 3px; }
.eq-flag {
  font-size: 0.62rem;
  font-weight: 600;
  text-transform: uppercase;
  letter-spacing: 0.04em;
  color: var(--yellow);
  background: color-mix(in srgb, var(--yellow) 12%, transparent);
  border-radius: 3px;
  padding: 0 4px;
  cursor: help;
}
.eq-math :deep(.eq-raw) {
  display: block;
  font-family: var(--font-mono);
  font-size: 0.72rem;
  color: var(--muted);
  white-space: pre-wrap;
  word-break: break-word;
}
.eq-explain {
  grid-column: 2;
  font-size: 0.78rem;
  color: var(--text);
  line-height: 1.5;
  margin-top: 0.3rem;
  padding-left: 0.5rem;
  border-left: 2px solid color-mix(in srgb, var(--cyan) 50%, transparent);
}
.eq-desc-label {
  font-size: 0.6rem;
  font-weight: 600;
  text-transform: uppercase;
  letter-spacing: 0.05em;
  color: var(--dim);
  margin-right: 0.3rem;
}

.eq-math {
  grid-row: 1;
  grid-column: 2;
  overflow-x: auto;
  font-size: 0.9em;
  padding: 0.1rem 0;
}

.eq-desc {
  grid-row: 2;
  grid-column: 2;
  font-size: 0.72rem;
  color: var(--muted, #888);
  line-height: 1.4;
  margin-top: 0.2rem;
}

/* Load more */
.load-more {
  text-align: center;
  padding: 1rem 0 0.5rem;
}
.load-btn {
  padding: 0.45rem 1.25rem;
  background: var(--card, #111);
  border: 1px solid var(--border, #333);
  border-radius: 6px;
  color: var(--fg, #e2e2e2);
  font-size: 0.82rem;
  cursor: pointer;
  transition: border-color 0.15s, background 0.15s;
}
.load-btn:hover {
  border-color: var(--accent, #c8a96e);
  background: color-mix(in srgb, var(--accent, #c8a96e) 8%, var(--card, #111));
}
.remain { color: var(--dim, #555); margin-left: 0.35rem; }

.loading-msg, .empty-msg {
  padding: 1rem 0.5rem;
  color: var(--muted, #888);
  font-size: 0.85rem;
  font-style: italic;
}
</style>
