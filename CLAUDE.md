# Recursive Macroeconomic Theory Visualizer

Interactive textbook companion for Ljungqvist & Sargent (2018) *Recursive Macroeconomic Theory* (4th Ed.). 31 chapters + 2 appendices; the drawer catalog has 3,136 equations (2,055 numbered, each with an explanation), verified against the PDF page images.

## Tech Stack

- **Framework:** Vue 3 (Composition API, `<script setup>`)
- **Language:** TypeScript (strict)
- **Build:** Vite 5
- **Charts:** D3 v7
- **Math:** KaTeX 0.16
- **Animation:** GSAP 3
- **Routing:** Vue Router 4 (hash mode)

## Project Structure

```
src/
├── chapters/              # 33 Vue components (Ch01Overview.vue – AppB_LinearProjections.vue)
├── components/            # EquationCard, EquationDrawer, SliderControl, StepAnimator, ConvergenceMonitor,
│                          # NotationHelper (bottom-right chat panel: symbol/equation lookup, client-side)
├── composables/           # useAnimation, useMath, useSeededRNG
├── data/equations/<ch>.json  # GENERATED per-chapter catalogs (lazy chunk per chapter) — do not hand-edit
├── data/notation.json     # per-chapter symbol tables {ch, s: [latex], m: meaning} — hand-editable
├── theme/anthropic.ts     # Color palette, chapter metadata
├── router/index.ts
├── App.vue                # Shell: collapsible sidebar + RouterView
└── style.css              # Global tokens, KaTeX overrides
equations/                 # 31 chapter markdown tables (original decode) + equation pipeline:
  equations_base.json      #   frozen catalog, 3,226 equations (page = real PDF page)
  patches/<ch>.json        #   corrected LaTeX + per-equation explanations (edit these)
  build_equations.mjs      #   base + patches → src/data/equations/, KaTeX-validates
  tools/align_pages.py     #   rebuilds tools/pagemap.json (docling page → real PDF page)
docs/plans/                # Design and implementation documents
package.json
```

## Key Conventions

- **Chapter naming:** `Ch{NN}{PascalName}.vue`
- **EquationCard LaTeX:** Use `:latex="'\\frac{...}'"` (bound JS string) so `\\` resolves to `\` for KaTeX. Do NOT use static `latex="..."`.
- **KaTeX CSS:** Must be imported at the top of `style.css` before any other rules.
- **Heavy computation:** Offload to Web Workers
- **No Python dependencies:** Everything runs client-side

## Build & Dev

```bash
npm install
npm run dev      # Vite dev server
npm run build    # Builds equation catalogs, type-checks, production build
npm run equations                              # rebuild src/data/equations/ only
node equations/build_equations.mjs --check     # validate patches, print per-chapter status
```

## Equation catalog

- Fix a drawer equation or add its explanation in `equations/patches/<ch>.json`, keyed by the
  0-based index into that chapter's array in `equations_base.json`; include `orig` (first ~25
  chars of the base LaTeX) so index drift is caught. Never edit `src/data/equations/` directly.
  A patch can also set `tag`, `section`, `page`, or `hide: true` (junk/misfiled/duplicate rows);
  `"add": [{after, tag, latex, page, section, explanation}]` inserts equations missing from the base.
- `page` = real PDF page (matches page_NNN.png); `docling_page` = the renumbered page used in
  equations/ch*.md tables and the book .md `<!-- page N -->` markers (docling dropped 27 pages).
  Page images live in
  `../../../research_docs/page_images/Recursive_Macroeconomic_Theory_Ljungqvist_Sargent_2018/`.
- Each row gets `status` ok/partial/broken at build time; the drawer shows non-ok rows as flagged source.

## Textbook Structure

| Part | Chapters | Theme |
|------|----------|-------|
| I    | 1–8      | Tools: linear algebra, dynamic programming, search |
| II   | 9–15     | Competitive equilibria, complete markets |
| III  | 16–19    | Bewley models, self-insurance, incomplete markets |
| IV   | 20–22    | Optimal contracting, mechanism design |
| V    | 23–28    | Monetary and fiscal economics |
| VI   | 29–31    | Labor, unemployment |
