# Generate all publication figures for the paper
# Usage: julia --project=. src/figures/generate_all.jl

using RomanCredibility
using CairoMakie
using LaTeXStrings
using Colors
using Printf

# Load theme
include(joinpath(@__DIR__, "..", "dashboard", "theme.jl"))
set_theme!(anthropic_theme())

const OUTDIR = joinpath(@__DIR__, "..", "..", "results", "figures")
mkpath(OUTDIR)

function save_fig(fig, name)
    save(joinpath(OUTDIR, "$name.pdf"), fig)
    save(joinpath(OUTDIR, "$name.png"), fig, px_per_unit=3)
    println("  Saved: $name.pdf, $name.png")
end

println("Generating publication figures...")
println("Output: $OUTDIR\n")

# ── Fig 1: Seigniorage Laffer Curve ──────────────────────────────────────────
include(joinpath(@__DIR__, "fig_laffer.jl"))

# ── Fig 2: Ω Contraction Under Rising g ─────────────────────────────────────
include(joinpath(@__DIR__, "fig_omega_contraction.jl"))

# ── Fig 3: Model vs Historical Debasement ────────────────────────────────────
include(joinpath(@__DIR__, "fig_debasement_path.jl"))

# ── Fig 4: Antonine Plague Counterfactual ────────────────────────────────────
include(joinpath(@__DIR__, "fig_plague_experiment.jl"))

# ── Fig 5: Cross-Dynasty β Comparison ────────────────────────────────────────
include(joinpath(@__DIR__, "fig_dynasty_comparison.jl"))

# ── Fig 6: Sensitivity Heatmaps ─────────────────────────────────────────────
include(joinpath(@__DIR__, "fig_sensitivity.jl"))

# ── Fig 7: Commodity Money vs Fiat Ω ────────────────────────────────────────
include(joinpath(@__DIR__, "fig_commodity_vs_fiat.jl"))

# ── Fig 8: L&S Replication (CE and S sets in (w,θ) space) ───────────────────
# WARNING: This runs OHA (~30 min total). Skip with SKIP_OHA=true env var.
if get(ENV, "SKIP_OHA", "false") != "true"
    include(joinpath(@__DIR__, "fig_ls_replication.jl"))
else
    println("Fig 8: SKIPPED (SKIP_OHA=true)")
end

println("\n✓ All figures generated.")
