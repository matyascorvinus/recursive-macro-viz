<script setup lang="ts">
/**
 * Notation helper: a chat-style panel pinned to the bottom-right corner.
 *
 * Everything runs in the browser, with no server and no language model. Each question is matched against:
 *   - src/data/notation.json: per-chapter symbol tables, about 730 rows, keyed by chapter.
 *     L&S reuse symbols across chapters, so the current chapter's meaning is shown first.
 *   - src/data/equations/<ch>.json: the equation catalog, for equation numbers and for
 *     "equations here that use this symbol".
 * Both are lazy-loaded the first time the panel opens.
 */
import { ref, computed, watch, nextTick } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { chapters } from '@/theme/anthropic'
import { renderMath, renderRich } from '@/composables/useMath'

interface NotationRow { ch: number; s: string[]; m: string }
interface Equation { tag: string; latex: string; section: string; page: string; quality: string; status?: string; explanation?: string }

type Card =
  | { kind: 'sym'; ch: number; here: boolean; symHtml: string; meaningHtml: string }
  | { kind: 'eq'; tag: string; html: string; explanation: string; section: string; page: string }
interface Chip { html: string; query?: string; run?: () => void }
interface Msg { id: number; from: 'bot' | 'user'; html?: string; cards?: Card[]; chips?: Chip[]; note?: string }

const route = useRoute()
const router = useRouter()

const open = ref(false)
const input = ref('')
const showGreek = ref(false)
const messages = ref<Msg[]>([])
const scroller = ref<HTMLElement | null>(null)
const inputEl = ref<HTMLInputElement | null>(null)
let nextId = 1

const chapter = computed(() => chapters.find((c) => c.route === route.path) ?? null)
const chId = computed(() => chapter.value?.id ?? 0)

// ── data ──────────────────────────────────────────────────────────────────
const notation = ref<NotationRow[]>([])
async function ensureNotation() {
  if (!notation.value.length) notation.value = (await import('@/data/notation.json')).default as NotationRow[]
}
const loaders = import.meta.glob<{ default: Equation[] }>('../data/equations/*.json')
const eqCache = new Map<number, Equation[]>()
async function equationsFor(ch: number): Promise<Equation[]> {
  if (eqCache.has(ch)) return eqCache.get(ch)!
  const load = loaders[`../data/equations/${ch}.json`]
  const eqs = load ? (await load()).default : []
  eqCache.set(ch, eqs)
  return eqs
}

// ── symbol normalisation ─────────────────────────────────────────────────
const GREEK_UNI: Record<string, string> = {
  α: 'alpha', β: 'beta', γ: 'gamma', δ: 'delta', ε: 'epsilon', ϵ: 'epsilon', ζ: 'zeta', η: 'eta',
  θ: 'theta', ϑ: 'theta', ι: 'iota', κ: 'kappa', λ: 'lambda', μ: 'mu', ν: 'nu', ξ: 'xi', π: 'pi',
  ρ: 'rho', σ: 'sigma', ς: 'sigma', τ: 'tau', υ: 'upsilon', φ: 'phi', ϕ: 'phi', χ: 'chi', ψ: 'psi',
  ω: 'omega', Γ: 'Gamma', Δ: 'Delta', Θ: 'Theta', Λ: 'Lambda', Ξ: 'Xi', Π: 'Pi', Σ: 'Sigma',
  Υ: 'Upsilon', Φ: 'Phi', Ψ: 'Psi', Ω: 'Omega',
}
const GREEK_NAMES = new Set([...Object.values(GREEK_UNI), 'varepsilon', 'varphi', 'vartheta', 'varrho', 'varpi', 'varsigma'])
const GREEK_RE = new RegExp(`[${Object.keys(GREEK_UNI).join('')}]`, 'g')
const PALETTE = ['α', 'β', 'γ', 'δ', 'ε', 'θ', 'λ', 'μ', 'π', 'ρ', 'σ', 'τ', 'φ', 'ψ', 'ω', 'Δ', 'Φ', 'Π', 'Ω', 'Γ', 'Λ', 'Θ']

/** Unicode Greek → \name, and a bare Greek name ("beta", "Phi") → \name. */
function toLatex(q: string): string {
  let s = q.replace(GREEK_RE, (c) => `\\${GREEK_UNI[c]} `).trim()
  s = s.replace(/(^|[^\\A-Za-z])([A-Za-z]+)(?![A-Za-z])/g, (all, pre, w) => (GREEK_NAMES.has(w) ? `${pre}\\${w}` : all))
  return s
}
function canon(l: string): string {
  return l
    .replace(/\\var(epsilon|phi|theta|rho|pi|sigma)(?![A-Za-z])/g, '\\$1')
    .replace(/\\(?:left|right|displaystyle)(?![A-Za-z])|\\[,;!:]|\\q?quad(?![A-Za-z])/g, '')
    .replace(/\\(?:mathrm|text|operatorname|mathbf|boldsymbol|bm)(?![A-Za-z])/g, '')
    .replace(/\s+/g, '')
    .replace(/[{}]/g, '')
}
const DECOR = /^\\(bar|hat|tilde|check|dot|ddot|vec|overline|underline|widehat|widetilde|mathbf|boldsymbol|bm|mathcal|mathbb|mathscr|mathfrak|mathrm|text|operatorname)(?![A-Za-z])\s*\{?\s*/
const DECOR_ALIAS: Record<string, string> = { overline: 'bar', widehat: 'hat', widetilde: 'tilde' }
const PLAIN_STYLE = new Set(['mathrm', 'text', 'operatorname', 'mathbf', 'boldsymbol', 'bm'])
/** Leading symbol plus its accent: "\bar y_s" → { h: "y", d: "bar" }. */
function head(l: string): { h: string; d: string } {
  let s = l.trim()
  let d = ''
  let m: RegExpMatchArray | null
  while ((m = s.match(DECOR))) {
    if (!PLAIN_STYLE.has(m[1])) d = DECOR_ALIAS[m[1]] ?? m[1]
    s = s.slice(m[0].length)
  }
  const t = canon(s).match(/^\\[A-Za-z]+|^[A-Za-z0-9]/)
  return { h: t ? t[0] : '', d }
}
function symbolScore(row: NotationRow, q: string): number {
  const qc = canon(q)
  const qh = head(q)
  let best = 0
  for (const s of row.s) {
    const sc = canon(s)
    if (sc === qc) return 100
    // "\beta" matches "\beta\in(0,1)"; "R" matches "R_{t+1}"
    const sh = head(s)
    if (sh.h && sh.h === qh.h) {
      let v = sh.d === qh.d ? 70 : 40
      if (sc.startsWith(qc) && qc.length > sh.h.length) v += 15
      // prefer the bare symbol over long expressions that merely start with it
      v -= Math.min(10, Math.max(0, sc.length - qc.length) / 2)
      best = Math.max(best, v)
    }
  }
  return best
}

// ── text search ──────────────────────────────────────────────────────────
const STOP = new Set('the a an of in on for to and or is are what which does do did mean means meaning symbol symbols notation about with by at it that this how why where when whats define definition explain stand stands denote denotes represent represents used use letter variable'.split(' '))
function stems(q: string): string[] {
  return q.toLowerCase().split(/[^a-z0-9-]+/).filter((w) => w.length > 2 && !STOP.has(w))
    .map((w) => (w.length > 4 && w.endsWith('ies') ? w.slice(0, -3) + 'y' : w.length > 3 && w.endsWith('s') && !w.endsWith('ss') ? w.slice(0, -1) : w))
}
function textScore(hay: string, toks: string[], phrase: string): number {
  if (!toks.length) return 0
  const h = hay.toLowerCase()
  const hit = toks.filter((t) => h.includes(t)).length
  if (hit < Math.ceil(toks.length * 0.66)) return 0
  return hit * 10 + (phrase.length > 3 && h.includes(phrase) ? 25 : 0)
}

// ── rendering helpers ────────────────────────────────────────────────────
function esc(s: string) { return s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;') }
function symCard(r: NotationRow): Card {
  return {
    kind: 'sym', ch: r.ch, here: r.ch === chId.value,
    symHtml: r.s.map((s) => renderMath(s)).join('<span class="nh-sep">,</span> '),
    meaningHtml: renderRich(r.m),
  }
}
function eqCard(e: Equation): Card {
  return { kind: 'eq', tag: e.tag, html: renderMath(e.latex, true), explanation: e.explanation ?? '', section: e.section, page: e.page }
}
function chLabel(id: number) {
  if (id === 32) return 'App. A'
  if (id === 33) return 'App. B'
  return `Ch ${id}`
}
function goChapter(id: number) {
  const c = chapters.find((x) => x.id === id)
  if (c) router.push(c.route)
}

function say(m: Omit<Msg, 'id' | 'from'>) {
  messages.value.push({ id: nextId++, from: 'bot', ...m })
  scrollDown()
}
function scrollDown() {
  nextTick(() => { if (scroller.value) scroller.value.scrollTop = scroller.value.scrollHeight })
}

// ── answering ────────────────────────────────────────────────────────────
const EQ_RE = /(?:^|[\s(])(?:eq(?:uation|n)?\.?\s*)?\(?\s*(\d{1,2}|[AaBb])\.(\d{1,2})\.(\d{1,3})([a-z])?\s*\)?(?=$|[\s?.,)])/

async function answer(raw: string) {
  const q0 = raw.trim()
  if (!q0) return
  await ensureNotation()
  const lower = q0.toLowerCase()

  if (/^(help|\?|hi|hello|hey)\b/.test(lower)) return welcome(false)
  if (/^(clear|reset)$/.test(lower)) { messages.value = []; return welcome(true) }

  // equation number, e.g. "9.2.3", "(16.5.4)", "eq 1.3.19"
  const em = q0.match(EQ_RE)
  if (em) return answerEquation(em)

  // optional chapter scope: "beta in chapter 13", "ch 9 phi"
  let scope = 0
  let q = q0.replace(/\b(?:in\s+)?(?:chapter|ch\.?)\s*(\d{1,2})\b/i, (_, n) => { scope = +n; return ' ' }).trim()

  if (/^(all|list|table|show all|everything)?\s*(notation|symbols|table|list|all)?(\s+(here|in this chapter))?$/i.test(q) && q.length) {
    return listChapter(scope || chId.value)
  }

  // strip conversational wrapping, keeping case (Phi ≠ phi)
  q = q.replace(/^(what'?s|what\s+(is|are|does|do)|who\s+is|define|explain|meaning\s+of|tell\s+me\s+about)\s+/i, '')
    .replace(/\s*(mean|means|stand\s+for|stands\s+for|denote|denotes|represent|represents)?\s*\??$/i, '')
    .replace(/^(the\s+)?(symbol|notation|letter|variable)\s+/i, '')
    .replace(/^["'`$]+|["'`$]+$/g, '')
    .trim()
  if (!q) return listChapter(scope || chId.value)

  const latexQ = toLatex(q)
  const looksSymbolic = /[\\_^]/.test(latexQ) || /^[A-Za-z]{1,2}(\(.*\))?$/.test(q) || /^[A-Za-z]{1,2}[_^(']/.test(q)

  const pool = scope ? notation.value.filter((r) => r.ch === scope) : notation.value
  const ctx = scope || chId.value

  if (looksSymbolic) {
    const hits = pool.map((r) => ({ r, v: symbolScore(r, latexQ) })).filter((x) => x.v >= 40)
    if (hits.length) return presentSymbols(latexQ, hits, ctx)
  }

  // text search over meanings (+ equation explanations in the chapter in view)
  const toks = stems(q)
  const phrase = q.toLowerCase()
  const hits = pool.map((r) => ({ r, v: textScore(r.m, toks, phrase) })).filter((x) => x.v > 0)
  const eqs = ctx ? (await equationsFor(ctx)).filter((e) => e.quality === 'tagged' && e.explanation)
    .map((e) => ({ e, v: textScore(`${e.explanation} ${e.section}`, toks, phrase) }))
    .filter((x) => x.v > 0).sort((a, b) => b.v - a.v).slice(0, 3) : []

  if (!hits.length && !eqs.length) {
    const eqEx = `${chId.value && chId.value <= 31 ? chId.value : 9}.2.1`
    return say({
      html: `I couldn't find <strong>${esc(q)}</strong>. Try a single symbol (<code>β</code>, <code>R_t</code>, <code>\\Phi</code>), an equation number like <code>${eqEx}</code>, or one or two key words.`,
      chips: starterChips(),
    })
  }
  const ranked = hits.sort((a, b) => (b.v + (b.r.ch === ctx ? 30 : 0)) - (a.v + (a.r.ch === ctx ? 30 : 0)))
  const here = ranked.filter((x) => x.r.ch === ctx).map((x) => x.r)
  const other = ranked.filter((x) => x.r.ch !== ctx).map((x) => x.r)
  const cards = [...here.slice(0, 5), ...other.slice(0, here.length ? 3 : 6)].map(symCard)
  const shown = Math.min(here.length, 5) + Math.min(other.length, here.length ? 3 : 6)
  const total = here.length + other.length
  say({
    html: hits.length
      ? `Symbols whose meaning mentions <strong>${esc(q)}</strong>${ctx && here.length ? ` (this chapter first)` : ''}:`
      : `No symbol definitions mention <strong>${esc(q)}</strong>, but these equations do:`,
    cards: [...cards, ...eqs.map((x) => eqCard(x.e))],
    chips: total > shown ? [{ html: `Show all ${total} matches`, run: () => say({ html: `All ${total} matches for <strong>${esc(q)}</strong>:`, cards: ranked.map((x) => symCard(x.r)) }) }] : undefined,
  })
}

async function presentSymbols(latexQ: string, hits: { r: NotationRow; v: number }[], ctx: number) {
  hits.sort((a, b) => b.v - a.v || a.r.ch - b.r.ch)
  const here = hits.filter((x) => x.r.ch === ctx).map((x) => x.r)
  const other = hits.filter((x) => x.r.ch !== ctx).map((x) => x.r)
  const qHtml = renderMath(latexQ.replace(/\s+$/, ''))
  const cards: Card[] = []
  let html: string
  if (here.length) {
    html = `In <strong>${chLabel(ctx)}</strong>, ${qHtml} is:`
    cards.push(...here.slice(0, 4).map(symCard))
  } else if (ctx && ctx <= 31) {
    html = `${qHtml} isn't in ${chLabel(ctx)}'s notation table. Elsewhere in the book:`
  } else {
    html = `Here's what ${qHtml} means across the book:`
  }
  // other chapters: one card per distinct meaning, nearest chapters first
  const seen = new Set(here.map((r) => r.m.toLowerCase()))
  const distinct = other.filter((r) => { const k = r.m.toLowerCase(); if (seen.has(k)) return false; seen.add(k); return true })
  const limit = here.length ? 3 : 6
  const extra = distinct.slice(0, limit)
  const chips: Chip[] = []
  if (distinct.length > limit) chips.push({ html: `${distinct.length - limit} more meanings`, run: () => say({ html: `Every meaning of ${qHtml} in the book:`, cards: distinct.map(symCard) }) })

  // equations in the chapter in view that use a Greek/command symbol
  const hd = head(latexQ).h
  let note: string | undefined
  if (ctx && hd.startsWith('\\')) {
    const re = new RegExp(hd.replace(/\\/g, '\\\\') + '(?![A-Za-z])')
    const using = (await equationsFor(ctx)).filter((e) => e.quality === 'tagged' && re.test(e.latex))
    if (using.length) {
      note = `Appears in ${using.length} numbered equation${using.length > 1 ? 's' : ''} in ${chLabel(ctx)}:`
      for (const e of using.slice(0, 6)) chips.push({ html: `(${e.tag})`, query: e.tag })
    }
  }
  say({ html, cards })
  if (extra.length) {
    say({ html: here.length ? 'L&amp;S reuse symbols, so in other chapters it means:' : '', cards: extra.map(symCard), note, chips })
  } else if (chips.length || note) {
    say({ note, chips })
  }
}

async function answerEquation(m: RegExpMatchArray) {
  const c = m[1].toUpperCase()
  const ch = c === 'A' ? 32 : c === 'B' ? 33 : +c
  const tag = `${c === 'A' || c === 'B' ? c : ch}.${m[2]}.${m[3]}${m[4] ?? ''}`
  const eqs = await equationsFor(ch)
  let found = eqs.filter((e) => e.tag === tag)
  if (!found.length && !m[4]) found = eqs.filter((e) => e.tag.startsWith(tag) && /^[a-z]$/.test(e.tag.slice(tag.length)))
  if (!found.length) {
    return say({ html: `I don't have equation <strong>(${esc(tag)})</strong> in the catalog. It may be unnumbered in the source, or the number may be mistyped.` })
  }
  const chips: Chip[] = []
  if (ch !== chId.value) chips.push({ html: `Open ${chLabel(ch)}`, run: () => goChapter(ch) })
  say({ html: found.length > 1 ? `Equation (${esc(tag)}) has ${found.length} parts:` : '', cards: found.slice(0, 4).map(eqCard), chips })
}

async function listChapter(ch: number) {
  if (!ch || ch > 31) {
    return say({ html: 'Which chapter? Notation tables exist for chapters 1–31. Try <code>notation ch 13</code>, or open a chapter and ask me again.' })
  }
  const rows = notation.value.filter((r) => r.ch === ch)
  say({ html: `All ${rows.length} symbols in <strong>${chLabel(ch)}</strong>'s notation table:`, cards: rows.map(symCard) })
}

function starterChips(): Chip[] {
  const chips: Chip[] = []
  const id = chId.value
  if (id && id <= 31) {
    chips.push({ html: 'All notation here', query: 'all notation' })
    const rows = notation.value.filter((r) => r.ch === id)
    const greek = rows.filter((r) => /^\\[A-Za-z]/.test(r.s[0]) && GREEK_NAMES.has(head(r.s[0]).h.slice(1)))
    for (const r of [...greek, ...rows].filter((r, i, a) => a.indexOf(r) === i).slice(0, 3)) {
      chips.push({ html: renderMath(r.s[0]), query: r.s[0] })
    }
  } else {
    chips.push({ html: renderMath('\\beta'), query: '\\beta' }, { html: renderMath('\\Phi'), query: '\\Phi' })
  }
  chips.push({ html: 'discount factor', query: 'discount factor' })
  return chips
}

async function welcome(fresh: boolean) {
  await ensureNotation()
  const c = chapter.value
  const where = c ? (c.id <= 31 ? `<strong>${chLabel(c.id)}: ${esc(c.title)}</strong>` : `<strong>${esc(c.title)}</strong> (no notation table, so I'll search the whole book)`) : 'the whole book'
  const chips = starterChips()
  const tagged = c ? (await equationsFor(c.id)).find((e) => e.quality === 'tagged') : undefined
  if (tagged) chips.splice(chips.length - 1, 0, { html: `(${tagged.tag})`, query: tagged.tag })
  say({
    html: `${fresh ? 'Hi! ' : ''}I explain the book's notation for ${where}. Ask me:`
      + '<ul class="nh-help"><li>a symbol: <code>β</code>, <code>\\beta</code>, <code>beta</code>, <code>R_{t+1}</code></li>'
      + '<li>an equation number: <code>9.2.3</code></li>'
      + '<li>an idea: <code>discount factor</code>, <code>Euler equation</code></li></ul>',
    chips,
  })
}

// ── interaction ──────────────────────────────────────────────────────────
function send(text?: string, labelHtml?: string) {
  const t = (text ?? input.value).trim()
  if (!t) return
  messages.value.push({ id: nextId++, from: 'user', html: labelHtml ?? esc(t) })
  input.value = ''
  scrollDown()
  answer(t)
}
function clickChip(c: Chip) {
  if (c.run) c.run()
  else if (c.query) send(c.query, c.html)
}
function insert(g: string) {
  input.value += g
  inputEl.value?.focus()
}
async function toggle() {
  open.value = !open.value
  if (open.value) {
    if (!messages.value.length) await welcome(true)
    nextTick(() => inputEl.value?.focus())
    scrollDown()
  }
}
watch(chId, (id, old) => {
  if (id === old || !messages.value.length) return
  const c = chapter.value
  messages.value.push({ id: nextId++, from: 'bot', html: `<span class="nh-divider">Now on ${c ? `${chLabel(c.id)}: ${esc(c.title)}` : 'the home page'}</span>`, chips: open.value ? starterChips() : undefined })
  scrollDown()
})
</script>

<template>
  <div class="nh-root">
    <Transition name="nh-pop">
      <section v-if="open" class="nh-panel" role="dialog" aria-label="Notation helper" @keydown.esc="open = false">
        <header class="nh-head">
          <div class="nh-avatar" aria-hidden="true">Σ</div>
          <div class="nh-title">
            <span>Notation helper</span>
            <small>{{ chapter ? (chapter.id <= 31 ? `Chapter ${chapter.id}` : chapter.title) : 'Whole book' }} · 728 symbols, 3,212 equations</small>
          </div>
          <button class="nh-icon-btn" title="Close (Esc)" aria-label="Close" @click="open = false">✕</button>
        </header>

        <div ref="scroller" class="nh-body">
          <div v-for="msg in messages" :key="msg.id" class="nh-msg" :class="msg.from">
            <div v-if="msg.html" class="nh-bubble" v-html="msg.html" />
            <div v-if="msg.cards?.length" class="nh-cards">
              <template v-for="(c, i) in msg.cards" :key="i">
                <div v-if="c.kind === 'sym'" class="nh-card" :class="{ here: c.here }">
                  <div class="nh-sym" v-html="c.symHtml" />
                  <div class="nh-meaning" v-html="c.meaningHtml" />
                  <button v-if="!c.here" class="nh-ch" :title="`Open ${chLabel(c.ch)}`" @click="goChapter(c.ch)">{{ chLabel(c.ch) }}</button>
                </div>
                <div v-else class="nh-card eq">
                  <div class="nh-eq-tag">({{ c.tag }}) <span class="nh-eq-meta">{{ c.section }}<template v-if="c.page"> · p. {{ c.page }}</template></span></div>
                  <div class="nh-eq" v-html="c.html" />
                  <div v-if="c.explanation" class="nh-meaning">{{ c.explanation }}</div>
                </div>
              </template>
            </div>
            <div v-if="msg.note" class="nh-note">{{ msg.note }}</div>
            <div v-if="msg.chips?.length" class="nh-chips">
              <button v-for="(c, i) in msg.chips" :key="i" class="nh-chip" @click="clickChip(c)" v-html="c.html" />
            </div>
          </div>
        </div>

        <div v-if="showGreek" class="nh-greek">
          <button v-for="g in PALETTE" :key="g" @click="insert(g)">{{ g }}</button>
        </div>
        <form class="nh-input" @submit.prevent="send()">
          <button type="button" class="nh-icon-btn" :class="{ on: showGreek }" title="Greek letters" aria-label="Greek letters" @click="showGreek = !showGreek">αβ</button>
          <input ref="inputEl" v-model="input" type="text" placeholder="Ask about a symbol or equation…" aria-label="Ask about notation" autocomplete="off" spellcheck="false" />
          <button type="submit" class="nh-send" :disabled="!input.trim()" aria-label="Send">➤</button>
        </form>
      </section>
    </Transition>

    <button class="nh-fab" :class="{ open }" :aria-label="open ? 'Close notation helper' : 'Open notation helper'" :title="open ? 'Close' : 'Notation helper: what does this symbol mean?'" @click="toggle">
      <span v-if="!open" class="nh-fab-glyph">β?</span>
      <span v-else class="nh-fab-glyph">✕</span>
    </button>
  </div>
</template>

<style scoped>
.nh-root { position: fixed; right: 20px; bottom: 20px; z-index: 1000; display: flex; flex-direction: column; align-items: flex-end; gap: 12px; pointer-events: none; }
.nh-root > * { pointer-events: auto; }

.nh-fab {
  width: 54px; height: 54px; border-radius: 50%; border: none; cursor: pointer;
  background: var(--accent); color: #FBF1E6;
  box-shadow: 0 6px 20px rgba(0, 0, 0, .45), 0 0 0 1px rgba(255, 255, 255, .06) inset;
  display: grid; place-items: center; transition: transform .15s, background .15s;
}
.nh-fab:hover { transform: translateY(-2px); background: var(--accent-light); }
.nh-fab.open { background: var(--card); color: var(--text); border: 1px solid var(--border); }
.nh-fab-glyph { font: 600 19px/1 Georgia, 'Times New Roman', serif; font-style: italic; letter-spacing: -.5px; }
.nh-fab.open .nh-fab-glyph { font: 500 18px/1 var(--font-sans); font-style: normal; }

.nh-panel {
  width: 390px; height: min(600px, calc(100vh - 110px));
  background: var(--panel); border: 1px solid var(--border); border-radius: 14px;
  box-shadow: 0 18px 50px rgba(0, 0, 0, .55);
  display: flex; flex-direction: column; overflow: hidden; transform-origin: bottom right;
}
.nh-pop-enter-active, .nh-pop-leave-active { transition: opacity .16s, transform .16s; }
.nh-pop-enter-from, .nh-pop-leave-to { opacity: 0; transform: translateY(10px) scale(.97); }

.nh-head { display: flex; align-items: center; gap: 10px; padding: 12px 12px 12px 14px; border-bottom: 1px solid var(--border); background: var(--highlight); }
.nh-avatar { width: 32px; height: 32px; border-radius: 9px; background: var(--accent); color: #FBF1E6; display: grid; place-items: center; font: 600 17px/1 Georgia, serif; flex-shrink: 0; }
.nh-title { display: flex; flex-direction: column; flex: 1; min-width: 0; }
.nh-title span { font-size: 14px; font-weight: 600; color: var(--text); }
.nh-title small { font-size: 11px; color: var(--muted); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.nh-icon-btn { background: transparent; border: 1px solid transparent; color: var(--muted); border-radius: 8px; height: 32px; min-width: 32px; padding: 0 6px; cursor: pointer; font-size: 13px; }
.nh-icon-btn:hover, .nh-icon-btn.on { color: var(--text); background: var(--card); border-color: var(--border); }

.nh-body { flex: 1; overflow-y: auto; padding: 14px 12px; display: flex; flex-direction: column; gap: 12px; overscroll-behavior: contain; }
.nh-msg { display: flex; flex-direction: column; gap: 8px; align-items: flex-start; max-width: 100%; }
.nh-msg.user { align-items: flex-end; }
.nh-bubble { font-size: 13.5px; line-height: 1.5; color: var(--text); background: var(--card); border: 1px solid var(--border); padding: 8px 11px; border-radius: 4px 12px 12px 12px; max-width: 92%; overflow-x: auto; }
.nh-msg.user .nh-bubble { background: var(--accent-dark); border-color: var(--accent); color: #fff; border-radius: 12px 4px 12px 12px; }
.nh-bubble :deep(code) { font-family: var(--font-mono); font-size: 12px; background: var(--highlight); border: 1px solid var(--border); border-radius: 4px; padding: 0 4px; }
.nh-bubble :deep(.nh-help) { margin: 6px 0 0; padding-left: 18px; }
.nh-bubble :deep(.nh-help li) { margin: 2px 0; }
.nh-msg.bot:has(.nh-divider) .nh-bubble { background: transparent; border: none; padding: 0; color: var(--dim); font-size: 11px; text-transform: uppercase; letter-spacing: .06em; align-self: center; }

.nh-cards { display: flex; flex-direction: column; gap: 6px; width: 100%; }
.nh-card { position: relative; display: grid; grid-template-columns: minmax(64px, auto) 1fr; gap: 10px; align-items: baseline; background: var(--bg); border: 1px solid var(--border); border-left: 3px solid var(--dim); border-radius: 8px; padding: 8px 10px; }
.nh-card.here { border-left-color: var(--accent); }
.nh-card:has(.nh-ch) { padding-right: 52px; }
.nh-sym { font-size: 15px; color: var(--accent-light); white-space: nowrap; }
.nh-sym :deep(.nh-sep) { color: var(--dim); }
.nh-meaning { font-size: 13px; line-height: 1.45; color: var(--text); }
.nh-ch { position: absolute; top: 7px; right: 7px; font: 500 10.5px var(--font-mono); color: var(--muted); background: var(--card); border: 1px solid var(--border); border-radius: 10px; padding: 2px 7px; cursor: pointer; }
.nh-ch:hover { color: var(--accent-light); border-color: var(--accent); }
.nh-card.eq { display: block; border-left-color: var(--cyan); }
.nh-eq-tag { font: 600 12px var(--font-mono); color: var(--cyan); }
.nh-eq-meta { font: 400 11px var(--font-sans); color: var(--muted); margin-left: 4px; }
.nh-eq { overflow-x: auto; overflow-y: hidden; font-size: 13px; margin: 4px 0; }
.nh-eq :deep(.katex-display) { margin: 4px 0; text-align: left; }
.nh-note { font-size: 12px; color: var(--muted); }

.nh-chips { display: flex; flex-wrap: wrap; gap: 6px; }
.nh-chip { font-size: 12.5px; color: var(--text); background: var(--card); border: 1px solid var(--border); border-radius: 14px; padding: 4px 11px; cursor: pointer; }
.nh-chip:hover { border-color: var(--accent); color: var(--accent-light); }

.nh-greek { display: flex; flex-wrap: wrap; gap: 4px; padding: 8px 12px 0; border-top: 1px solid var(--border); }
.nh-greek button { width: 28px; height: 28px; border-radius: 6px; border: 1px solid var(--border); background: var(--card); color: var(--text); font: 15px Georgia, serif; cursor: pointer; }
.nh-greek button:hover { border-color: var(--accent); color: var(--accent-light); }
.nh-input { display: flex; gap: 6px; align-items: center; padding: 10px 10px 12px; border-top: 1px solid var(--border); }
.nh-greek + .nh-input { border-top: none; }
.nh-input input { flex: 1; min-width: 0; height: 36px; background: var(--bg); color: var(--text); border: 1px solid var(--border); border-radius: 10px; padding: 0 12px; font-size: 14px; outline: none; }
.nh-input input:focus { border-color: var(--accent); }
.nh-send { width: 36px; height: 36px; border-radius: 10px; border: none; background: var(--accent); color: #fff; cursor: pointer; font-size: 14px; }
.nh-send:disabled { background: var(--card); color: var(--dim); cursor: default; }

@media (max-width: 520px) {
  .nh-root { right: 12px; bottom: 12px; }
  .nh-panel { width: calc(100vw - 24px); height: calc(100vh - 96px); }
}
@media print { .nh-root { display: none; } }
</style>
