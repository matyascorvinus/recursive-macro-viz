# RomanCredibility.jl Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Build a complete Julia package containing the computational engine for Roman credible monetary policy simulation (D(Ω), B(W), commodity money), an interactive Makie dashboard, and publication figure generators.

**Architecture:** Three-layer monorepo — core engine (`src/core/`), interactive dashboard (`src/dashboard/`), publication figures (`src/figures/`). Core types define the model; operators iterate on sets; dashboard binds Observables to Makie plots; figure scripts produce camera-ready output.

**Tech Stack:** Julia 1.12, QuantEcon.jl, Optim.jl, NLsolve.jl, JuMP+HiGHS, GLMakie, CairoMakie, LaTeXStrings

---

### Task 1: Project Scaffold

**Files:**
- Create: `RomanCredibility.jl/Project.toml`
- Create: `RomanCredibility.jl/src/RomanCredibility.jl`
- Create: `RomanCredibility.jl/test/runtests.jl`
- Create: directory tree for `src/core/`, `src/dashboard/`, `src/dashboard/panels/`, `src/dashboard/widgets/`, `src/figures/`, `scripts/`, `data/`, `notebooks/`, `results/figures/`, `results/tables/`

**Step 1: Create Project.toml with all dependencies**

```toml
[deps]
CairoMakie, Colors, ColorSchemes, Distributions, GLMakie, HiGHS, JSON3, JuMP, LaTeXStrings, NLsolve, Optim, QuantEcon
```

**Step 2: Create module entry file**

`src/RomanCredibility.jl` — includes all submodules, exports public API.

**Step 3: Create placeholder test file**

`test/runtests.jl` — imports package, runs `@testset`.

**Step 4: Instantiate and verify**

Run: `julia --project=RomanCredibility.jl -e 'using Pkg; Pkg.instantiate(); using RomanCredibility'`
Expected: No errors, package loads.

**Step 5: Commit**

```bash
git add RomanCredibility.jl/
git commit -m "feat: scaffold RomanCredibility.jl package with deps and directory structure"
```

---

### Task 2: Core Types (`src/core/types.jl`)

**Files:**
- Create: `RomanCredibility.jl/src/core/types.jl`
- Modify: `RomanCredibility.jl/src/RomanCredibility.jl` (add include)

**Step 1: Write failing test**

Create `test/test_types.jl`:
```julia
@testset "Core Types" begin
    # ChangFiatModel construction
    model = ChangFiatModel(β=0.92, θ_min=0.0, θ_max=5.0, n_θ=200)
    @test model.β == 0.92
    @test length(model.θ_grid) == 200

    # OmegaSet construction
    Ω = OmegaSet(model.θ_grid)
    @test all(Ω.membership)  # starts as full set
    @test Ω.iteration == 0

    # CommodityMoneyModel wraps base
    cm = CommodityMoneyModel(model, h_floor=0.02, δ_trade=0.01)
    @test cm.base === model
    @test cm.h_floor == 0.02
end
```

**Step 2: Run test to verify it fails**

Run: `julia --project=RomanCredibility.jl -e 'using Pkg; Pkg.test()'`
Expected: FAIL — types not defined.

**Step 3: Implement types.jl**

Define: `AbstractCredibilityModel`, `ChangFiatModel`, `CommodityMoneyModel`, `OmegaSet`, `CrediblePlan`, `SPEValueSet`, `CalibrationParams`. Include utility functions from Chang (1998): `u(c) = log(c)`, `v(m) = log(m)`, `f(x) = 1 - x`.

**Step 4: Run test to verify it passes**

Run: `julia --project=RomanCredibility.jl -e 'using Pkg; Pkg.test()'`
Expected: PASS

**Step 5: Commit**

```bash
git commit -m "feat: core type hierarchy — ChangFiatModel, CommodityMoneyModel, OmegaSet"
```

---

### Task 3: Utility Functions (`src/core/utils.jl`)

**Files:**
- Create: `RomanCredibility.jl/src/core/utils.jl`
- Create: `test/test_utils.jl`

**Step 1: Write failing test**

```julia
@testset "Utils" begin
    grid = linspace_grid(0.0, 5.0, 100)
    @test length(grid) == 100
    @test grid[1] ≈ 0.0
    @test grid[end] ≈ 5.0

    # Convergence check: two identical OmegaSets should converge
    Ω1 = OmegaSet(grid)
    Ω2 = OmegaSet(grid)
    @test convergence_check(Ω1, Ω2) == true

    # Different sets should not converge
    Ω3 = OmegaSet(grid, falses(100), 1)
    @test convergence_check(Ω1, Ω3) == false
end
```

**Step 2–4: Implement, run, verify.**

Functions: `linspace_grid`, `convergence_check`, `save_results`, `load_results` (JSON3).

**Step 5: Commit**

```bash
git commit -m "feat: utility functions — grids, convergence, JSON I/O"
```

---

### Task 4: Roman Historical Data (`data/`)

**Files:**
- Create: `RomanCredibility.jl/data/roman_debasement.jl`
- Create: `RomanCredibility.jl/data/military_costs.jl`
- Create: `RomanCredibility.jl/data/dynasty_metadata.jl`
- Create: `test/test_data.jl`

**Step 1: Write test**

```julia
@testset "Roman Data" begin
    deb = roman_debasement_data()
    @test length(deb) >= 21  # at least 21 data points (Augustus→Diocletian)
    @test deb[1].label == "Augustus"
    @test deb[1].year == -27
    @test deb[1].fineness ≈ 97.0

    dyn = dynasty_metadata()
    @test haskey(dyn, :Augustus)

    mil = military_costs()
    @test length(mil) >= 4  # at least 4 budget snapshots
end
```

**Step 2–4: Implement data as NamedTuple arrays.**

Source data from the `roman_debasement_dashboard.html` JavaScript arrays (already compiled in CLAUDE.md). Include Walker XRF pre-235 + NGC Ancients post-235 data points. Each entry: `(label, year, fineness, weight, type, regime, source)`.

**Step 5: Commit**

```bash
git commit -m "feat: Roman historical data — debasement, military costs, dynasty metadata"
```

---

### Task 5: Seigniorage Engine (`src/core/seigniorage.jl`)

**Files:**
- Create: `RomanCredibility.jl/src/core/seigniorage.jl`
- Create: `test/test_seigniorage.jl`

**Step 1: Write failing test**

```julia
@testset "Seigniorage" begin
    # Laffer curve: s(h) = h(1-h)M, max at h=0.5
    @test laffer(0.5, 1.0) ≈ 0.25
    @test laffer(0.0, 1.0) ≈ 0.0
    @test laffer(1.0, 1.0) ≈ 0.0

    # Fiscal threshold: g* = τ_max + M/4
    @test fiscal_threshold(0.25, 1.0) ≈ 0.5

    # h_min: minimum debasement for given g
    hmin, hmax = h_bounds(0.35, 0.25, 1.0)
    @test 0.0 < hmin < 0.5
    @test 0.5 < hmax < 1.0
    @test laffer(hmin, 1.0) ≈ 0.35 - 0.25 atol=1e-10

    # Infeasible: g > g*
    @test h_bounds(0.6, 0.25, 1.0) === nothing
end
```

**Step 2–4: Implement, run, verify.**

Functions: `laffer(h, M)`, `fiscal_threshold(τ_max, M)`, `h_bounds(g, τ_max, M)`, `seigniorage_revenue(h, M)`.

**Step 5: Commit**

```bash
git commit -m "feat: seigniorage Laffer curve engine with fiscal threshold"
```

---

### Task 6: Chang (1998) Baseline Model (`src/core/chang_baseline.jl`)

**Files:**
- Create: `RomanCredibility.jl/src/core/chang_baseline.jl`
- Create: `test/test_chang_replication.jl`

**Step 1: Write failing test — Chang (1998) Table 1 replication**

```julia
@testset "Chang (1998) Replication" begin
    # Build Chang's original parameterization
    model = chang_1998_model()

    # Compute Ramsey outcome
    ramsey = compute_ramsey(model)
    @test ramsey.θ > 0  # Ramsey θ exists

    # Compute Nash equilibrium (worst SPE)
    nash = compute_nash(model)
    @test nash.θ < ramsey.θ  # Nash is worse than Ramsey

    # The sustainable set should contain both
    Ω = compute_omega(model)
    @test θ_in_omega(ramsey.θ, Ω)
    @test θ_in_omega(nash.θ, Ω)

    # Ω should be a connected interval [θ_min, θ_max]
    @test omega_is_connected(Ω)
end
```

**Step 2–4: Implement Chang's environment.**

This is the core Phase 1 deliverable. Implement:
- `chang_1998_model()` — returns a `ChangFiatModel` with Chang's exact parameterization
- `compute_ramsey(model)` — solve the Ramsey planner's problem
- `compute_nash(model)` — compute the Markov perfect (Nash) equilibrium
- `competitive_equilibrium(h, model)` — given debasement h, solve for (m, x, θ')
- `is_admissible(θ, Ω, model)` — check if θ is admissible given current Ω

**Step 5: Commit**

```bash
git commit -m "feat: Chang (1998) baseline model — Ramsey, Nash, competitive equilibrium"
```

---

### Task 7: D(Ω) Operator (`src/core/domega_operator.jl`)

**Files:**
- Create: `RomanCredibility.jl/src/core/domega_operator.jl`
- Create: `test/test_domega.jl`

**Step 1: Write failing test**

```julia
@testset "D(Ω) Operator" begin
    model = chang_1998_model()

    # Single step: D(Ω_full) should be smaller than Ω_full
    Ω_full = OmegaSet(model.θ_grid)  # start with full grid
    Ω_1 = domega_step(Ω_full, model)
    @test count(Ω_1.membership) < count(Ω_full.membership)

    # Monotonicity: D is monotone — if Ω' ⊆ Ω, then D(Ω') ⊆ D(Ω)
    # (subset should map to subset)

    # Fixed point: iterate to convergence
    Ω_star = compute_omega(model; tol=1e-6, maxiter=200)
    @test Ω_star.iteration > 0
    @test Ω_star.iteration < 200  # should converge

    # D(Ω*) = Ω* (fixed point property)
    Ω_check = domega_step(Ω_star, model)
    @test convergence_check(Ω_star, Ω_check)
end
```

**Step 2–4: Implement the D(Ω) set-valued iteration.**

Core algorithm:
1. For each θ on grid, check if ∃ admissible (m, x, h, θ') such that:
   - (m, x, h) is a competitive equilibrium given θ
   - θ' ∈ Ω (continuation is sustainable)
   - Incentive constraint holds (government doesn't want to deviate)
2. Use `Optim.optimize` (Brent method) for 1D inner optimization
3. Thread-parallel over grid points via `Threads.@threads`

**Step 5: Commit**

```bash
git commit -m "feat: D(Ω) set-valued fixed-point iteration operator"
```

---

### Task 8: B(W) APS Operator (`src/core/bw_operator.jl`)

**Files:**
- Create: `RomanCredibility.jl/src/core/bw_operator.jl`
- Create: `test/test_bw_operator.jl`

**Step 1: Write failing test**

```julia
@testset "B(W) APS Operator" begin
    model = chang_1998_model()

    # Compute SPE value set
    spe = compute_spe_values(model; tol=1e-6)
    @test spe.v_min < spe.v_max

    # Ramsey value should be the upper bound
    ramsey = compute_ramsey(model)
    @test spe.v_max ≈ ramsey.value atol=1e-3

    # Nash value should be the lower bound
    nash = compute_nash(model)
    @test spe.v_min ≈ nash.value atol=1e-3
end
```

**Step 2–4: Implement B(W) iteration.**

Uses `JuMP` + `HiGHS` for LP to compute extremal values (v̄, v̲). Iterates on the value set W until convergence.

**Step 5: Commit**

```bash
git commit -m "feat: B(W) APS apparatus for SPE value sets"
```

---

### Task 9: Calibration Module (`src/core/calibration.jl`)

**Files:**
- Create: `RomanCredibility.jl/src/core/calibration.jl`
- Create: `test/test_calibration.jl`

**Step 1: Write failing test**

```julia
@testset "Calibration" begin
    params = augustan_baseline()
    @test 0.9 < params.β < 1.0
    @test params.g > 0
    @test params.τ_max > 0

    crisis = crisis_parameters()
    @test crisis.g > params.g  # crisis has higher fiscal pressure

    # Model g_t path
    g_path = fiscal_pressure_path(-27, 305)
    @test length(g_path) > 0
    @test g_path[1].g < g_path[end].g  # fiscal pressure rises over time
end
```

**Step 2–4: Implement parameter sets.**

- `augustan_baseline()` — stable era (27 BCE – 165 CE)
- `crisis_parameters()` — 3rd century crisis
- `fiscal_pressure_path(year_start, year_end)` — g_t trajectory with plague/crisis shocks
- `dynasty_discount_factors()` — β values for each dynasty

**Step 5: Commit**

```bash
git commit -m "feat: Roman calibration — Augustan baseline, crisis parameters, g_t path"
```

---

### Task 10: Makie Theme and Dashboard Scaffold

**Files:**
- Create: `RomanCredibility.jl/src/dashboard/theme.jl`
- Create: `RomanCredibility.jl/src/dashboard/app.jl`
- Create: `RomanCredibility.jl/scripts/launch_dashboard.jl`

**Step 1: Implement Anthropic theme**

```julia
const ANTHROPIC_THEME = Theme(
    backgroundcolor = colorant"#1a1815",
    textcolor = colorant"#e8e6e3",
    Axis = (backgroundcolor = colorant"#242220",
            xgridcolor = colorant"#3a3835", ygridcolor = colorant"#3a3835",
            xlabelcolor = colorant"#e8e6e3", ylabelcolor = colorant"#e8e6e3",
            xticklabelcolor = colorant"#a8a6a3", yticklabelcolor = colorant"#a8a6a3"),
    palette = (color = [colorant"#C15F3C", colorant"#E8A87C",
                        colorant"#6EC4E8", colorant"#A8E6CF",
                        colorant"#F2D06B", colorant"#E88CC1"],)
)
```

**Step 2: Create app.jl with 6-panel grid layout**

Empty panels with titles, Observable bank, sidebar with slider controls.

**Step 3: Create launch script**

```julia
# scripts/launch_dashboard.jl
using RomanCredibility
RomanCredibility.launch_dashboard()
```

**Step 4: Verify dashboard opens**

Run: `julia --project=RomanCredibility.jl scripts/launch_dashboard.jl`
Expected: GLMakie window opens with 6 empty panels in Anthropic theme.

**Step 5: Commit**

```bash
git commit -m "feat: Makie dashboard scaffold with Anthropic theme and 6-panel layout"
```

---

### Task 11: Laffer Panel (`src/dashboard/panels/laffer_panel.jl`)

**Files:**
- Create: `RomanCredibility.jl/src/dashboard/panels/laffer_panel.jl`
- Create: `RomanCredibility.jl/src/dashboard/widgets/slider_bank.jl`
- Create: `RomanCredibility.jl/src/dashboard/widgets/equation_display.jl`

**Step 1: Implement slider_bank.jl**

Observable sliders for β, g, τ_max, M with labeled ranges.

**Step 2: Implement equation_display.jl**

Render LaTeXStrings in Makie text elements.

**Step 3: Implement laffer_panel.jl**

- Seigniorage Laffer curve `s(h) = h(1-h)M`
- Feasible region shading (above s_needed line, below Laffer curve)
- g* threshold line
- h_min and h_max intersection markers
- All reactive to slider Observables

**Step 4: Verify**

Run dashboard, adjust τ_max slider → Laffer curve and feasible region update in real time.

**Step 5: Commit**

```bash
git commit -m "feat: Laffer panel with interactive seigniorage curve and fiscal threshold"
```

---

### Task 12: Debasement Panel (`src/dashboard/panels/debasement_panel.jl`)

**Files:**
- Create: `RomanCredibility.jl/src/dashboard/panels/debasement_panel.jl`
- Create: `RomanCredibility.jl/src/dashboard/widgets/dynasty_timeline.jl`
- Create: `RomanCredibility.jl/src/dashboard/widgets/regime_indicator.jl`

**Step 1: Implement dynasty_timeline.jl**

Color-coded horizontal bar: cyan (stable) → yellow (erosion) → magenta (collapse) → green (recommit). Emperor labels at key dates.

**Step 2: Implement debasement_panel.jl**

- Historical denarius fineness data points (regime-colored scatter)
- Model h_t prediction line (reactive to sliders: plague shock, crisis shock)
- Key date vertical lines (Augustus, Plague 165, Crisis 235, Diocletian 285)
- Credibility threshold h* annotation
- Timeline widget below the chart

**Step 3: Verify**

Adjust plague shock slider → model curve shifts, showing earlier/later debasement acceleration.

**Step 4: Commit**

```bash
git commit -m "feat: debasement panel with historical data overlay and regime timeline"
```

---

### Task 13: Ω Set Panel (`src/dashboard/panels/omega_panel.jl`)

**Files:**
- Create: `RomanCredibility.jl/src/dashboard/panels/omega_panel.jl`
- Create: `RomanCredibility.jl/src/dashboard/widgets/convergence_monitor.jl`

**Step 1: Implement convergence_monitor.jl**

Live display of: current iteration k, |Ω_k| (set size), sup-norm change, convergence status. Optionally a small convergence plot (iteration vs set size).

**Step 2: Implement omega_panel.jl**

- θ-axis showing Ω as a shaded interval
- Animated D(Ω) iteration: watch Ω shrink step by step
- Play/Pause/Step controls for iteration animation
- Side-by-side: Ω at low g vs Ω at high g (contraction visualization)
- Future (Phase 3): Ω^cm vs Ω^fiat overlay

**Step 3: Verify**

Click "Play" → D(Ω) iterates visually, convergence monitor counts up, Ω converges.

**Step 4: Commit**

```bash
git commit -m "feat: Ω set panel with animated D(Ω) iteration and convergence monitor"
```

---

### Task 14: Experiments Panel (`src/dashboard/panels/experiments_panel.jl`)

**Files:**
- Create: `RomanCredibility.jl/src/dashboard/panels/experiments_panel.jl`

**Step 1: Implement experiments_panel.jl**

Three experiment modes (selectable via menu/toggle):
1. **Antonine Plague** — Counterfactual: h_t path with vs without plague shock
2. **Diocletian Re-commitment** — Starting from debased state, what g reduction needed?
3. **Dynasty β variation** — Compare Ω across stable vs contested dynasties

Each mode shows relevant charts + parameter sliders.

**Step 2: Verify each experiment mode.**

**Step 3: Commit**

```bash
git commit -m "feat: experiments panel — plague, Diocletian, dynasty comparison"
```

---

### Task 15: Calibration Panel (`src/dashboard/panels/calibration_panel.jl`)

**Files:**
- Create: `RomanCredibility.jl/src/dashboard/panels/calibration_panel.jl`

**Step 1: Implement calibration_panel.jl**

- Sensitivity heatmap: 2D grid of (β, g) → Ω size (using CairoMakie heatmap or GLMakie surface)
- Parameter sweep contours: iso-Ω-size lines
- Convergence diagnostics: iterations-to-convergence across parameter space
- Interactive: click a point on the heatmap → update other panels to that (β, g)

**Step 2: Verify**

Heatmap renders, clicking updates global Observables.

**Step 3: Commit**

```bash
git commit -m "feat: calibration panel — sensitivity heatmaps and parameter explorer"
```

---

### Task 16: Overview Panel (`src/dashboard/panels/overview_panel.jl`)

**Files:**
- Create: `RomanCredibility.jl/src/dashboard/panels/overview_panel.jl`

**Step 1: Implement overview_panel.jl**

- Paper title and abstract (LaTeXStrings)
- Key result cards: g* value, Ω size at baseline, critical transition date
- Debasement sparkline (small version of debasement chart)
- Key equations: budget constraint, credibility constraint, D(Ω) operator

**Step 2: Commit**

```bash
git commit -m "feat: overview panel — paper summary, key results, equations"
```

---

### Task 17: Publication Figures (`src/figures/`)

**Files:**
- Create: all 7 `fig_*.jl` files + `generate_all.jl`

**Step 1: Implement each figure script**

Each uses CairoMakie with the Anthropic theme, outputs to `results/figures/` as both PDF (for LaTeX) and PNG (for slides).

**Step 2: Run generate_all.jl**

Run: `julia --project=RomanCredibility.jl src/figures/generate_all.jl`
Expected: 7 PDF + 7 PNG files in `results/figures/`.

**Step 3: Commit**

```bash
git commit -m "feat: publication figure generators — 7 figures for paper"
```

---

### Task 18: Final Integration and Test

**Step 1: Run full test suite**

Run: `julia --project=RomanCredibility.jl -e 'using Pkg; Pkg.test()'`
Expected: All tests pass.

**Step 2: Launch dashboard end-to-end**

Run: `julia --project=RomanCredibility.jl scripts/launch_dashboard.jl`
Expected: All 6 panels render, sliders work, D(Ω) animates.

**Step 3: Generate all figures**

Run: `julia --project=RomanCredibility.jl src/figures/generate_all.jl`
Expected: All figures generated.

**Step 4: Commit**

```bash
git commit -m "feat: RomanCredibility.jl v0.1.0 — complete initial build"
```
