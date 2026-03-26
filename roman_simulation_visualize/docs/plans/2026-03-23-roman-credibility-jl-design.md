# RomanCredibility.jl — Design Document

**Date:** 2026-03-23
**Status:** Approved
**Scope:** All-Julia monorepo for Roman credible monetary policy simulation and visualization

---

## 1. Problem Statement

The research plan (§12.3) identifies three custom components that must be built:

1. **D(Ω) operator** — set-valued fixed-point iteration for Chang's (1998) sustainable monetary policy set
2. **B(W) operator** — APS apparatus for SPE value sets (Ch. 24)
3. **Commodity-money mechanics** — melt constraint, Gresham's Law, open-economy silver drain

These compose into a calibrated model applied to the Roman Empire (27 BCE – 305 CE). The research plan estimated ~2,000–3,000 lines of custom code, plus visualization.

## 2. Decision: All Julia

**Previous plan:** Python for Phase 1 prototyping, Julia if Phase 3 demands it.

**New decision:** Julia from the start. Rationale:

- Julia 1.12.5 available on this machine
- QuantEcon.jl already in the repo with `compute_fixed_point`, `MarkovChain`, `tauchen`, matrix equation solvers
- The Phase 3 computational bottleneck (30k-point grids, §12.5) makes Julia's native speed essential — no Numba JIT workaround needed
- Makie.jl (GLMakie/CairoMakie/WGLMakie) provides interactive dashboard + publication figures in one ecosystem
- Single-language stack eliminates Python↔Julia interop friction
- LaTeXStrings.jl renders equations natively in Makie plots

## 3. Architecture: Three Layers in One Package

```
RomanCredibility.jl/
├── src/
│   ├── RomanCredibility.jl      # Module entry
│   ├── core/                    # Layer 1: Computational engine
│   ├── dashboard/               # Layer 2: Interactive Makie dashboard
│   └── figures/                 # Layer 3: Publication figures (CairoMakie)
├── test/                        # Test suite
├── scripts/                     # Phase-aligned runner scripts
├── data/                        # Roman historical data as Julia modules
├── notebooks/                   # Pluto.jl exploration (optional)
└── results/                     # Generated outputs (figures/, tables/)
```

### Layer 1: Core Computational Engine (`src/core/`)

| File | Responsibility | Key Types/Functions |
|------|---------------|-------------------|
| `types.jl` | Abstract types, result containers | `ChangModel`, `CommodityMoneyModel`, `OmegaSet`, `CrediblePlan`, `SPEValueSet`, `CalibrationParams` |
| `seigniorage.jl` | Laffer curve, fiscal threshold | `laffer(h, M)`, `fiscal_threshold(τ_max, M)`, `h_min(g, τ_max, M)` |
| `domega_operator.jl` | D(Ω) set-valued iteration | `domega_step(Ω, model)`, `compute_omega(model; tol, maxiter)` |
| `bw_operator.jl` | B(W) APS operator for SPE values | `bw_step(W, model)`, `compute_spe_values(model; tol)` |
| `chang_baseline.jl` | Chang (1998) fiat-money replication | `ChangFiatModel <: ChangModel`, `replicate_chang_table1()` |
| `commodity_money.jl` | Melt constraint, Gresham's Law | `CommodityMoneyModel`, `melt_constraint(h, m)`, `gresham_substitution(θ, h)` |
| `silver_drain.jl` | Open-economy extension (§4.11) | `silver_drain_rate(h, δ_trade)`, modified budget constraint |
| `plague_shock.jl` | Antonine Plague experiment (§4.12) | `plague_scenario(model, shock_size)`, counterfactual paths |
| `calibration.jl` | Roman parameter sets | `augustan_baseline()`, `crisis_parameters()`, `dynasty_configs()` |
| `utils.jl` | Grids, convergence, I/O | `linspace_grid`, `convergence_check`, `save_results`, `load_results` |

**Key design pattern:** The D(Ω) operator follows QuantEcon.jl's `compute_fixed_point` pattern — an outer iteration loop calling an inner operator that maps sets to sets. The inner optimization uses `Optim.jl` (Brent for 1D, NelderMead for 2D). LP for extremal SPE values uses `JuMP` + `HiGHS`.

### Layer 2: Interactive Dashboard (`src/dashboard/`)

| File | Responsibility |
|------|---------------|
| `app.jl` | Main entry: creates Figure, links panels, runs event loop |
| `theme.jl` | Anthropic warm dark palette for Makie |
| `panels/overview_panel.jl` | Paper summary, key result cards, debasement sparkline |
| `panels/laffer_panel.jl` | Seigniorage Laffer curve, feasible region, g* threshold |
| `panels/omega_panel.jl` | D(Ω) iteration animation, Ω contraction, Ω^cm vs Ω^fiat |
| `panels/debasement_panel.jl` | Historical h_t data vs model overlay, regime bands |
| `panels/experiments_panel.jl` | Plague shock, Diocletian re-commitment, dynasty β variation |
| `panels/calibration_panel.jl` | Sensitivity heatmaps, parameter sweep contours |
| `widgets/slider_bank.jl` | Parameter sliders (β, g, τ_max, M, etc.) |
| `widgets/equation_display.jl` | LaTeXStrings rendered in Makie |
| `widgets/convergence_monitor.jl` | Live sup-norm + iteration counter |
| `widgets/dynasty_timeline.jl` | Emperor regime color-coded bar |
| `widgets/regime_indicator.jl` | stable/erosion/collapse/recommit state badge |

**Reactivity model:** Makie `Observable`s. Each slider produces an `Observable{Float64}`. Panels `@lift` from these to recompute and redraw. Heavy computations (D(Ω) iteration) run in a background `Task` with progress pushed to the convergence monitor.

### Layer 3: Publication Figures (`src/figures/`)

One file per paper figure, all using CairoMakie for PDF/PNG output:

| File | Paper Figure |
|------|-------------|
| `fig_laffer.jl` | Fig 1: Seigniorage Laffer curve with feasible region |
| `fig_omega_contraction.jl` | Fig 2: Ω set under rising fiscal pressure g |
| `fig_debasement_path.jl` | Fig 3: Model h_t vs historical data (27 BCE–305 CE) |
| `fig_plague_experiment.jl` | Fig 4: Antonine Plague counterfactual |
| `fig_dynasty_comparison.jl` | Fig 5: Cross-dynasty β variation |
| `fig_sensitivity.jl` | Fig 6: Sensitivity heatmaps (β × g grid) |
| `fig_commodity_vs_fiat.jl` | Fig 7: Ω^cm vs Ω^fiat comparison |
| `generate_all.jl` | One-shot generation of all figures for paper |

## 4. Dependencies

```toml
[deps]
CairoMakie = "..."      # Publication figures (PDF/PNG)
Colors = "..."           # Theme colors
ColorSchemes = "..."     # Heatmap palettes
Distributions = "..."    # Shock processes
GLMakie = "..."          # Interactive desktop dashboard
HiGHS = "..."            # LP solver backend
JSON3 = "..."            # Result serialization
JuMP = "..."             # LP for extremal SPE values
LaTeXStrings = "..."     # Equation rendering
NLsolve = "..."          # Root-finding for incentive constraints
Optim = "..."            # Inner optimization in D(Ω)
QuantEcon = "..."        # MarkovChain, compute_fixed_point, tauchen
```

## 5. Phased Build (Aligned with Research Timeline)

| Research Phase | Julia Deliverables | Gate |
|----------------|-------------------|------|
| Phase 1 (mo 1–7) | `types.jl`, `seigniorage.jl`, `chang_baseline.jl`, `domega_operator.jl`, `bw_operator.jl` + tests + Laffer panel | Chang Table 1 to 3dp |
| Phase 3 (mo 8–13) | `commodity_money.jl`, `silver_drain.jl` + Ω panel + commodity vs fiat figure | Ω^cm ≠ Ω^fiat |
| Phase 4 (mo 14–16) | `calibration.jl`, `plague_shock.jl` + all `fig_*.jl` + debasement/experiments panels | Falsification criteria |
| Phase 5 (mo 17–19) | Sensitivity scripts + calibration panel + heatmaps | Robustness |

## 6. Anthropic Theme (Makie)

Forked from recursive-macro-viz's color system:

```
Background:  #1a1815 (warm black)
Surface:     #242220 (card/axis background)
Grid:        #3a3835 (subtle grid lines)
Text:        #e8e6e3 (warm white)
Accent:      #C15F3C (Anthropic orange — primary)
Secondary:   #E8A87C (warm peach)
Cyan:        #6EC4E8 (stable regime)
Green:       #A8E6CF (recommitment)
Yellow:      #F2D06B (erosion regime)
Magenta:     #E88CC1 (collapse regime)
```

## 7. Data Architecture

Historical data embedded as Julia `NamedTuple` arrays (not CSV files — keeps the package self-contained):

- `roman_debasement.jl` — Walker XRF + Butcher & Ponting + NGC Ancients data (matches dashboard `ARC` array)
- `military_costs.jl` — Budget snapshots from Duncan-Jones (1994)
- `dynasty_metadata.jl` — Emperor list, β proxy, regime classification
- `egyptian_prices.jl` — Rathbone (1996) sparse price data

## 8. Testing Strategy

- **Unit tests:** Each core function tested independently (Laffer properties, grid construction, convergence)
- **Replication gate:** `test_chang_replication.jl` must reproduce Chang (1998) Table 1 to 3 decimal places — this is the Phase 1 hard gate
- **Property tests:** D(Ω) monotonicity (Ω_{k+1} ⊆ Ω_k), B(W) convergence, melt constraint binding
- **Integration:** Full pipeline from parameters → Ω set → credible path → figure

## 9. What This Design Does NOT Include

- **No web server / API** — Dashboard is desktop GLMakie (WGLMakie+Bonito deferred)
- **No political economy extension** (§4.13) — Deferred per research plan
- **No Pluto notebooks in initial build** — Optional addition after core is working
- **No CI/CD** — Single-developer research code
