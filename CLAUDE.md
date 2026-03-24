# Recursive Macroeconomic Theory Visualizer

Interactive textbook companion for Ljungqvist & Sargent (2018) *Recursive Macroeconomic Theory* (4th Ed.). 31 chapters + 2 appendices with 3,226 equations decoded from the textbook.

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
├── components/            # EquationCard, EquationDrawer, SliderControl, StepAnimator, ConvergenceMonitor
├── composables/           # useAnimation, useMath, useSeededRNG
├── data/equations.json    # 3,226 equations (lazy-loaded, paginated, filterable)
├── theme/anthropic.ts     # Color palette, chapter metadata
├── router/index.ts
├── App.vue                # Shell: collapsible sidebar + RouterView
└── style.css              # Global tokens, KaTeX overrides
equations/                 # 31 chapter markdown files with decoded equations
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
npm run build    # Production build
```

## Textbook Structure

| Part | Chapters | Theme |
|------|----------|-------|
| I    | 1–8      | Tools: linear algebra, dynamic programming, search |
| II   | 9–15     | Competitive equilibria, complete markets |
| III  | 16–19    | Bewley models, self-insurance, incomplete markets |
| IV   | 20–22    | Optimal contracting, mechanism design |
| V    | 23–28    | Monetary and fiscal economics |
| VI   | 29–31    | Labor, unemployment |
