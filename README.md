# Recursive Macro Viz

Interactive textbook companion for **Ljungqvist & Sargent (2018) — *Recursive Macroeconomic Theory*, 4th Edition**.

All 31 chapters and 2 appendices rendered as interactive visualizations: animated algorithms, live parameter sliders, KaTeX-typeset equations, and a full equation browser drawn from the textbook catalog.

---

## Features

### Interactive Visualizations
Each chapter has at least two interactive sections with real-time parameter controls:

| Chapter range | Key visualizations |
|---|---|
| Ch. 1 | Euler Equation Explorer, Book Map dependency graph (pan + zoom) |
| Ch. 2 | Markov Chain simulator, Kalman filter, IRFs |
| Ch. 3–4 | Value Function Iteration (animated), Howard policy improvement |
| Ch. 5 | Riccati convergence animation, LQ optimal control |
| Ch. 6 | McCall search model, reservation wage, offer distributions |
| Ch. 7–8 | Cobweb / rational-expectations convergence, Arrow-Debreu pricing |
| Ch. 9 | OLG phase diagram, Golden Rule, seigniorage Laffer curve |
| Ch. 11 | Shooting algorithm, term structure yield curve |
| Ch. 13–14 | Lucas tree asset pricing, Hansen-Jagannathan bound, equity premium puzzle |
| Ch. 15 | Solow phase diagram, AK vs Solow growth paths |
| Ch. 16 | Chamley-Judd capital tax wedge, Barro tax smoothing |
| Ch. 17–18 | Supermartingale convergence, full Aiyagari VFI (N=60 grid), Lorenz curve, Gini |
| Ch. 19 | Barro-Gordon tâtonnement, Dynamic Stackelberg augmented state |
| Ch. 20 | Recursive Ramsey, AMSS martingale taxes |
| Ch. 21–23 | Thomas-Worrall promised-value dynamics, Hopenhayn-Nicolini UI |
| Ch. 24 | APS apparatus — B(W) operator iteration, SPE value set |
| Ch. 25 | Chang monetary model — D(Ω) operator, Roman denarius debasement (27 BCE – 305 CE) |
| Ch. 26 | Recursive tariff game, gradualism in liberalization |
| Ch. 27 | Seigniorage Laffer curve, 10 Monetary Doctrines dashboard, Sargent-Wallace |
| Ch. 28 | Townsend turnpike, credit/currency equilibrium, banking balance sheet |
| Ch. 29–30 | DMP Beveridge curve, Nash wage bargaining, Shimer puzzle, Hagedorn-Manovskii |
| Ch. 31 | Employment lotteries, Prescott labor supply, Ben-Porath human capital |
| App. A–B | Contraction mapping, Banach fixed point, Kalman projections |

### Equation Browser
Every chapter includes a collapsible **"All equations from the textbook"** drawer:
- **3,226 equations** parsed from the L&S equation catalog
- Lazy-loaded on first open (no bundle cost until needed)
- Paginated display (30 at a time) with KaTeX rendering
- Filter toggle: tagged equations only vs. all plausible
- Grouped by textbook section

### Curated Equation Panels
~312 key equations displayed inline alongside each visualization — the Bellman operators, Euler conditions, IC constraints, Riccati equations, and other anchors a reader needs to see while interacting with the charts.

---

## Stack

| Layer | Library |
|---|---|
| Framework | Vue 3 (Composition API, `<script setup>`) |
| Language | TypeScript (strict) |
| Build | Vite 5 |
| Charts | D3 v7 |
| Math | KaTeX 0.16 |
| Animation | GSAP 3, `requestAnimationFrame` composables |
| Routing | Vue Router 4 |

---

## Getting Started

```bash
# Install dependencies
npm install

# Development server (hot reload)
npm run dev

# Type-check
npm run typecheck

# Production build
npm run build

# Preview production build
npm run preview
```

The dev server starts at `http://localhost:5173`.

---

## Project Structure

```
src/
├── chapters/          # 33 Vue components (Ch01Overview.vue … AppB_LinearProjections.vue)
├── components/
│   ├── EquationCard.vue      # Single KaTeX equation display
│   ├── EquationDrawer.vue    # Collapsible full-catalog equation browser
│   ├── SliderControl.vue     # Labeled parameter slider
│   ├── StepAnimator.vue      # Play/pause/step animation controller
│   └── ConvergenceMonitor.vue
├── composables/
│   ├── useAnimation.ts       # rAF-based animation loop
│   ├── useMath.ts            # KaTeX renderMath helper
│   └── useSeededRNG.ts       # Deterministic random number generator
├── data/
│   └── equations.json        # 3,226 equations parsed from textbook catalog
├── theme/
│   └── anthropic.ts          # Color palette, chapter metadata, part structure
├── router/index.ts
├── App.vue                   # Shell: collapsible sidebar + RouterView
└── style.css                 # Global tokens and layout
```

---

## Theoretical Background

The app covers all six parts of L&S 4th Ed.:

- **Part II — Tools** (Ch. 2–6): Time series, DP, LQ control, search
- **Part III — Competitive Equilibria** (Ch. 7–16): RCE, complete markets, OLG, asset pricing, growth, optimal taxation
- **Part IV — Savings / Bewley** (Ch. 17–18): Self-insurance, Aiyagari incomplete markets
- **Part V — Recursive Contracts** (Ch. 19–26): Stackelberg, Ramsey, incentives, APS/SPE, Chang monetary model, international trade
- **Part VI — Monetary & Labor** (Ch. 27–31): Fiscal-monetary theories, credit and currency, DMP search and matching, labor supply

The Ch. 25 Roman Empire debasement visualization is part of an ongoing research project applying Chang's (1998) monetary credibility model to the complete lifecycle of a commodity-money regime (27 BCE – 305 CE), using denarius fineness data from Walker (1976) and Butcher & Ponting (2014).

---

## License

Private research repository.
