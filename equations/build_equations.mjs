#!/usr/bin/env node
// Build the per-chapter equation catalogs the EquationDrawer lazy-loads.
//
//   equations/equations_base.json   frozen decode (3,226 equations, with PDF page numbers)
// + equations/patches/<ch>.json      hand/vision corrections and explanations
// = src/data/equations/<ch>.json     what the app ships (one chunk per chapter)
//
// Patch file format (keys are 0-based indices into that chapter's base array):
//   {
//     "12": {
//       "orig": "first 20+ chars of the base latex",   // guards against index drift
//       "latex": "corrected LaTeX",                      // optional
//       "explanation": "one or two plain sentences",     // optional
//       "tag": "26.2.15a",                               // optional tag correction
//       "section": "Section 19.5: ...",                  // optional section correction
//       "hide": true                                     // drop junk / misfiled / duplicate rows
//     },
//     "add": [                                           // equations missing from the base
//       { "after": 12, "tag": "20.2.3", "latex": "...", "page": "898",
//         "section": "Section 20.2: ...", "explanation": "..." }   // after = base index (-1 = top)
//     ]
//   }
//
// Usage:  node equations/build_equations.mjs          (build + report)
//         node equations/build_equations.mjs --check  (report only, exit 1 on patch errors)

import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'
import katex from 'katex'

const here = path.dirname(fileURLToPath(import.meta.url))
const root = path.resolve(here, '..')
const base = JSON.parse(fs.readFileSync(path.join(here, 'equations_base.json'), 'utf8'))
const patchDir = path.join(here, 'patches')
const outDir = path.join(root, 'src', 'data', 'equations')
const checkOnly = process.argv.includes('--check')

const norm = (s) => s.replace(/\s+/g, '')

function status(latex) {
  try {
    katex.renderToString(latex, { displayMode: true, throwOnError: true, strict: 'ignore' })
  } catch {
    return 'broken'
  }
  return /\.\.\.\s*$/.test(latex.trim()) ? 'partial' : 'ok'
}

const errors = []
const totals = { hidden: 0, added: 0, n: 0, ok: 0, partial: 0, broken: 0, explained: 0, taggedExplained: 0, tagged: 0, patched: 0 }
const perChapter = []

if (!checkOnly) fs.mkdirSync(outDir, { recursive: true })

for (const [ch, eqs] of Object.entries(base)) {
  const patchFile = path.join(patchDir, `${ch}.json`)
  const patches = fs.existsSync(patchFile) ? JSON.parse(fs.readFileSync(patchFile, 'utf8')) : {}

  const adds = Array.isArray(patches.add) ? patches.add : []
  delete patches.add
  for (const [j, a] of adds.entries()) {
    if (!a.latex || status(a.latex) === 'broken') errors.push(`ch${ch} add[${j}]: missing or unparseable latex`)
    if (!Number.isInteger(a.after) || a.after < -1 || a.after >= eqs.length) errors.push(`ch${ch} add[${j}]: bad "after"`)
  }

  for (const [key, p] of Object.entries(patches)) {
    const i = Number(key)
    if (!Number.isInteger(i) || i < 0 || i >= eqs.length) {
      errors.push(`ch${ch} patch ${key}: index out of range (0..${eqs.length - 1})`)
      continue
    }
    if (p.orig && !norm(eqs[i].latex).startsWith(norm(p.orig))) {
      errors.push(`ch${ch} patch ${key}: orig does not match base latex "${eqs[i].latex.slice(0, 40)}"`)
    }
    if (p.latex && status(p.latex) === 'broken') {
      errors.push(`ch${ch} patch ${key}: patched latex does not parse`)
    }
  }

  const mkAdd = (a) => {
    const row = {
      tag: a.tag ?? '', latex: a.latex, description: a.description ?? '',
      quality: a.tag ? 'tagged' : 'untagged_plausible', section: a.section ?? '', page: a.page ?? '',
      status: status(a.latex),
    }
    if (a.explanation) row.explanation = a.explanation
    return row
  }
  const out = adds.filter((a) => a.after === -1).map(mkAdd)
  let hidden = 0
  eqs.forEach((e, i) => {
    const p = patches[String(i)] ?? {}
    if (p.hide) hidden++
    else {
      const latex = p.latex ?? e.latex
      const row = {
        tag: p.tag ?? e.tag,
        latex,
        description: e.description,
        quality: p.tag === undefined ? e.quality : p.tag ? 'tagged' : 'untagged_plausible',
        section: p.section ?? e.section,
        page: p.page ?? e.page,
        status: status(latex),
      }
      if (p.explanation) row.explanation = p.explanation
      out.push(row)
    }
    for (const a of adds) if (a.after === i) out.push(mkAdd(a))
  })

  const c = { ch, n: out.length, hidden, added: adds.length, ok: 0, partial: 0, broken: 0, explained: 0, tagged: 0, taggedExplained: 0, patched: Object.keys(patches).length }
  for (const r of out) {
    c[r.status]++
    if (r.explanation) c.explained++
    if (r.quality === 'tagged') { c.tagged++; if (r.explanation) c.taggedExplained++ }
  }
  perChapter.push(c)
  for (const k of Object.keys(totals)) totals[k] += c[k] ?? 0

  if (!checkOnly) fs.writeFileSync(path.join(outDir, `${ch}.json`), JSON.stringify(out))
}

console.log('ch   n    ok  partial broken  tagged explained(tagged)  patches')
for (const c of perChapter.sort((a, b) => a.ch - b.ch)) {
  console.log(
    `${c.ch.padStart(2)} ${String(c.n).padStart(4)} ${String(c.ok).padStart(5)} ${String(c.partial).padStart(8)} ${String(c.broken).padStart(6)} ${String(c.tagged).padStart(7)} ${String(c.taggedExplained).padStart(10)} ${String(c.patched).padStart(15)}`,
  )
}
console.log(
  `\nTOTAL ${totals.n} equations — ok ${totals.ok}, partial ${totals.partial}, broken ${totals.broken}; ` +
    `explained ${totals.explained} (${totals.taggedExplained}/${totals.tagged} tagged); patched ${totals.patched}; hidden ${totals.hidden}; added ${totals.added}`,
)
if (errors.length) {
  console.error(`\n${errors.length} patch error(s):\n  ` + errors.join('\n  '))
  process.exit(1)
}
