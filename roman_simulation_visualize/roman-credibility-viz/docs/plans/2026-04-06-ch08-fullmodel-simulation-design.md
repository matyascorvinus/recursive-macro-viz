# Ch08 Full Model Simulation — Design Document
**Date:** 2026-04-06  
**Status:** Approved

## Overview

Transform `Ch08FullModel.vue` from a static equation catalog into a live interactive simulation chapter driven by the Julia OHA server. The chapter synthesises all prior chapters (Cagan, D(Ω), OHA, calibration, commodity money) into one unified research dashboard.

## Architecture

```
User adjusts sliders
        ↓
"Run Simulation" button
        ↓
POST /fullmodel  →  Julia server (localhost:8080)
        ↓
~5–15s computation (OHA + Laffer + calibration + commodity)
        ↓
JSON response parsed in Vue
        ↓
All 5 D3 panels update simultaneously
```

---

## Part 1: Julia `/fullmodel` Endpoint

### Add to `server.jl`

New route alongside existing `/oha` and `/health`.

**Request body:**
```json
{
  "beta":        0.8,
  "g":           0.056,
  "alpha":       0.45,
  "h_floor":     0.02,
  "delta_trade": 0.0
}
```
All fields required. Validation ranges:
- `beta` ∈ [0.10, 0.99]
- `g` ∈ [0.01, 0.30]
- `alpha` ∈ [0.20, 0.80]
- `h_floor` ∈ [0.00, 0.20]
- `delta_trade` ∈ [0.00, 0.15]

**Response body — 4 sub-objects:**

```json
{
  "params": {
    "beta": 0.8, "g": 0.056, "alpha": 0.45,
    "h_floor": 0.02, "delta_trade": 0.0
  },
  "oha": {
    "ce_vertices":        [[w, θ], ...],
    "s_vertices":         [[w, θ], ...],
    "ramsey_w":           float,
    "ramsey_theta":       float,
    "ramsey_sustainable": bool,
    "converged":          bool,
    "iterations":         int
  },
  "laffer": {
    "theta_grid":  [float, ...],
    "seigniorage": [float, ...],
    "theta_star":  float,
    "s_max":       float,
    "g_line":      float,
    "feasible":    bool
  },
  "calibration": {
    "debasement_arc": [
      { "year": int, "fineness": float, "h_t": float,
        "regime": "stable|erosion|collapse|recommit", "dynasty": string }
    ],
    "dynasties": [
      { "name": string, "beta": float, "g": float,
        "sustainable": bool, "years": [int, int] }
    ]
  },
  "commodity": {
    "melt_binding":           bool,
    "gresham_active":         bool,
    "effective_h_floor":      float,
    "sustainable_with_melt":  bool,
    "ce_vertices_commodity":  [[w, θ], ...],
    "s_vertices_commodity":   [[w, θ], ...]
  }
}
```

**Julia implementation:** Call existing functions in sequence:
1. `compute_oha(beta, g, alpha)` → `oha` block
2. `laffer_curve_points(alpha, g)` → `laffer` block  
3. `fineness_timeseries()` + dynasty metadata → `calibration` block
4. `compute_omega(beta, g, alpha, h_floor, delta_trade)` → `commodity` block

**Error response (500):**
```json
{ "error": "<message>" }
```

---

## Part 2: Vue Ch08 UI

### Layout (top to bottom)

#### ① Parameter Panel
- 5 `SliderControl` components:
  - β ∈ [0.10, 0.99], step 0.01, label `\beta` (discount factor)
  - g ∈ [0.02, 0.25], step 0.005, label `g` (fiscal pressure)
  - α ∈ [0.30, 0.70], step 0.01, label `\alpha` (Cagan semi-elasticity)
  - h_floor ∈ [0.00, 0.15], step 0.005, label `h_{\rm floor}` (melt constraint)
  - δ_trade ∈ [0.00, 0.10], step 0.005, label `\delta_{\rm trade}` (silver drain)
- 3 dynasty preset buttons: **Augustan** / **Crisis** / **Diocletian** — fill all 5 sliders at once
- **"Run Simulation"** button — triggers `POST /fullmodel`
- Stale-data badge `"⟳ Parameters changed"` — shown when sliders differ from last-run params

#### ② Status Bar
- Idle: dim "Ready"
- Loading: spinner + "Computing OHA…"
- Done: green badge "Converged in N iterations" (or red "Did not converge")
- Error: red "Julia server error: …"

#### ③ CE / S Phase Plane  *(oha block)*
- D3 SVG, axes: θ (x), w (y)
- CE polygon: cyan fill, low opacity
- S polygon: green fill, low opacity
- Ramsey point: orange dot + label "Ramsey"
- Legend: CE / S / Ramsey

#### ④ Seigniorage Laffer  *(laffer block)*
- D3 SVG, axes: θ (x), S(θ) (y)
- Laffer curve: accent color line
- θ* marker: dashed vertical line + label
- g horizontal line: yellow dashed
- Region above S_max: red shaded fill (infeasible)
- Caption: "feasible" or "INFEASIBLE — no equilibrium exists"

#### ⑤ 330-year Debasement Arc  *(calibration.debasement_arc)*
- D3 SVG, axes: year (x), fineness % (y)
- Phase background bands: stable=cyan, erosion=yellow, collapse=magenta, recommit=green (low opacity)
- Historical scatter: dots per data point, colored by regime
- Model h*(t) line: dashed white overlay
- Tooltip on hover: year, dynasty, fineness, regime

#### ⑥ Dynasty Phase Diagram  *(calibration.dynasties + live slider state)*
- D3 SVG, axes: β (x), g (y)
- 6 dynasty dots: cyan = sustainable, red = unsustainable
- Dynasty labels next to dots
- Current slider position: live crosshair (no API call — just reacts to slider refs directly)
- Feasibility boundary line: derived from `g* = S_max(α)` at current α

#### ⑦ Equation Catalog
- Existing search/filter browser (43 equations, 6 sections)
- Unchanged — moved to bottom of chapter

---

## Part 3: Data Flow & State

```typescript
// Core state
const params = reactive({ beta: 0.82, g: 0.056, alpha: 0.45, h_floor: 0.02, delta_trade: 0.0 })
const lastRunParams = ref<typeof params | null>(null)
const result = ref<FullModelResponse | null>(null)
const status = ref<'idle' | 'loading' | 'done' | 'error'>('idle')
const errorMsg = ref('')

// Stale indicator
const isStale = computed(() =>
  lastRunParams.value !== null &&
  JSON.stringify(params) !== JSON.stringify(lastRunParams.value)
)

// Trigger
async function runSimulation() {
  status.value = 'loading'
  try {
    const res = await fetch('http://localhost:8080/fullmodel', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(params)
    })
    result.value = await res.json()
    lastRunParams.value = { ...params }
    status.value = 'done'
  } catch (e) {
    status.value = 'error'
    errorMsg.value = String(e)
  }
}
```

Dynasty crosshair in panel ⑥ is computed directly from `params.beta` and `params.g` with no fetch — instant feedback while sliders move.

---

## Implementation Order

1. **Julia server** — add `POST /fullmodel` to `server.jl`, wire existing core functions
2. **TypeScript types** — `FullModelResponse` interface matching response schema
3. **Parameter panel + status bar** — sliders, presets, run button, stale badge
4. **CE/S Phase Plane** (panel ③)
5. **Seigniorage Laffer** (panel ④)
6. **Debasement Arc** (panel ⑤)
7. **Dynasty Phase Diagram** (panel ⑥)
8. **Wire equation catalog** to bottom (move existing code)
9. **Integration test** — full round-trip with all 3 presets

Steps 4–7 are independent and can be built in parallel.
