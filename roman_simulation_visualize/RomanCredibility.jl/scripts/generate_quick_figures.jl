# Generate quick figures that don't require OHA computation
# Usage: julia --project=. scripts/generate_quick_figures.jl
#
# Produces: fig1_laffer, fig3_debasement_path, fig5_dynasty_comparison

using RomanCredibility
using CairoMakie
using LaTeXStrings
using Printf

# Load theme
include(joinpath(@__DIR__, "..", "src", "dashboard", "theme.jl"))
set_theme!(anthropic_theme())

const OUTDIR = joinpath(@__DIR__, "..", "results", "figures")
mkpath(OUTDIR)

function save_fig(fig, name)
    save(joinpath(OUTDIR, "$name.pdf"), fig)
    save(joinpath(OUTDIR, "$name.png"), fig, px_per_unit=3)
    println("  ✓ $name.pdf + $name.png")
end

println("Generating quick figures (no OHA needed)...")
println()

# ── Fig 1: Seigniorage Laffer Curve ──────────────────────────────────────────
println("Fig 1: Laffer Curve")
let
    fig = Figure(size=(600, 400))
    ax = Axis(fig[1, 1],
              xlabel = L"Debasement rate $h$",
              ylabel = L"Seigniorage $s(h)$",
              title = "Seigniorage Laffer Curve")

    M = 1.0; τ_max = 0.25; g = 0.35
    hs = range(0, 1, length=200) |> collect
    ss = [laffer(h, M) for h in hs]

    lines!(ax, hs, ss, color=ACCENT_ORANGE, linewidth=2.5, label=L"s(h) = h(1-h)M")
    scatter!(ax, [0.5], [0.25], color=ACCENT_PEACH, markersize=12)
    text!(ax, 0.53, 0.255, text=L"s^* = M/4", fontsize=12, color=ACCENT_PEACH)

    s_needed = g - τ_max
    hlines!(ax, s_needed, color=REGIME_EROSION, linestyle=:dash, linewidth=1.5,
            label=L"g - \tau_{\max} = 0.10")

    feasible_hs = filter(h -> laffer(h, M) ≥ s_needed, hs)
    if !isempty(feasible_hs)
        band!(ax, feasible_hs,
              fill(s_needed, length(feasible_hs)),
              [laffer(h, M) for h in feasible_hs],
              color=(REGIME_RECOMMIT, 0.2), label="Feasible region")
    end

    b = h_bounds(g, τ_max, M)
    if b !== nothing
        scatter!(ax, [b[1], b[2]], [s_needed, s_needed],
                 color=REGIME_STABLE, markersize=10, marker=:diamond)
        text!(ax, b[1] - 0.06, s_needed - 0.02, text=L"h_{\min}", fontsize=11, color=REGIME_STABLE)
        text!(ax, b[2] + 0.02, s_needed - 0.02, text=L"h_{\max}", fontsize=11, color=REGIME_STABLE)
    end

    axislegend(ax, position=:rt)
    save_fig(fig, "fig1_laffer")
end

# ── Fig 3: Model vs Historical Debasement Path ──────────────────────────────
println("Fig 3: Debasement Path")
let
    fig = Figure(size=(800, 450))
    ax = Axis(fig[1, 1],
              xlabel = "Year",
              ylabel = "Silver content (%)",
              title = "Denarius Fineness: Model vs Historical Data (27 BCE – 305 CE)")

    xlims!(ax, -50, 320)
    ylims!(ax, -5, 105)

    for p in regime_periods()
        poly!(ax, Rect(p.start, 0, p.stop - p.start, 105),
              color=(regime_color(p.regime), 0.08))
    end

    data = roman_debasement_data()
    for d in data
        scatter!(ax, [d.year], [d.fineness],
                 color=regime_color(d.regime), markersize=8, strokewidth=0.5,
                 strokecolor=TEXT_PRIMARY)
    end
    years_h, fine_h = fineness_timeseries(data)
    lines!(ax, years_h, fine_h, color=(TEXT_SECONDARY, 0.3), linewidth=1)

    τ = 0.25; M = 1.0
    model_years = -27:2:305 |> collect
    model_fine = map(model_years) do yr
        g = 0.20
        yr > 0 && (g += 0.0003 * yr)
        yr ≥ 165 && (g += 0.10 * min((yr - 165) / 70.0, 1.0))
        yr ≥ 235 && (g += 0.20 * min((yr - 235) / 40.0, 1.0))
        yr ≥ 285 && (g -= 0.14 * min((yr - 285) / 20.0, 1.0))
        g = max(g, 0.0)
        b = h_bounds(g, τ, M)
        b === nothing ? 0.0 : max(0.0, (1.0 - b[1]) * 100.0)
    end

    lines!(ax, model_years, model_fine,
           color=ACCENT_ORANGE, linewidth=2.5, label="Model prediction")

    for (yr, lbl, col) in [(165, "Plague (165)", REGIME_EROSION),
                            (235, "Crisis (235)", REGIME_COLLAPSE),
                            (285, "Diocletian (285)", REGIME_RECOMMIT)]
        vlines!(ax, yr, color=col, linestyle=:dash, linewidth=1)
        text!(ax, yr + 3, 102, text=lbl, fontsize=9, color=col)
    end

    scatter!(ax, [-100], [-100], color=REGIME_STABLE, markersize=8, label="Stable")
    scatter!(ax, [-100], [-100], color=REGIME_EROSION, markersize=8, label="Erosion")
    scatter!(ax, [-100], [-100], color=REGIME_COLLAPSE, markersize=8, label="Collapse")
    scatter!(ax, [-100], [-100], color=REGIME_RECOMMIT, markersize=8, label="Recommit")

    axislegend(ax, position=:lb)
    save_fig(fig, "fig3_debasement_path")
end

# ── Fig 5: Dynasty β Comparison (uses simplified Ω, not OHA) ────────────────
println("Fig 5: Dynasty Comparison")
let
    fig = Figure(size=(700, 400))
    ax = Axis(fig[1, 1],
              xlabel = "Dynasty",
              ylabel = L"$|\Omega|$ (sustainable set size)",
              title = L"Sustainable Set Size by Dynasty ($\beta$ variation)")

    dynasties = dynasty_discount_factors()
    g = 0.35
    names = String[]
    sizes = Float64[]
    betas = Float64[]
    cols = [REGIME_STABLE, ACCENT_ORANGE, REGIME_STABLE,
            REGIME_EROSION, REGIME_COLLAPSE, REGIME_RECOMMIT]

    for (i, d) in enumerate(dynasties)
        model = ChangFiatModel(β=d.β, g=g, θ_min=0.1, θ_max=3.0, n_θ=80)
        Ω = compute_omega(model; verbose=false)
        push!(names, d.name)
        push!(sizes, Float64(count(Ω)))
        push!(betas, d.β)
    end

    barplot!(ax, 1:length(dynasties), sizes,
             color=cols[1:length(dynasties)], strokewidth=0)
    ax.xticks = (1:length(dynasties), names)
    ax.xticklabelrotation = π/6

    for (i, (s, β)) in enumerate(zip(sizes, betas))
        text!(ax, i, s + 1, text="β=$(round(β, digits=2))",
              fontsize=9, color=TEXT_SECONDARY, align=(:center, :bottom))
    end

    save_fig(fig, "fig5_dynasty_comparison")
end

# ── Fig 9: Fiscal Pressure Timeline ─────────────────────────────────────────
println("Fig 9: Fiscal Pressure Timeline")
let
    fig = Figure(size=(800, 400))
    ax = Axis(fig[1, 1],
              xlabel = "Year",
              ylabel = L"g_t \text{ (fiscal pressure)}",
              title = "Fiscal Pressure Path with Shocks (27 BCE – 305 CE)")

    xlims!(ax, -50, 320)

    path = fiscal_pressure_path(-27, 305)
    years = [p.year for p in path]
    gs = [p.g for p in path]

    for p in regime_periods()
        poly!(ax, Rect(p.start, 0, p.stop - p.start, 0.6),
              color=(regime_color(p.regime), 0.08))
    end

    lines!(ax, years, gs, color=ACCENT_ORANGE, linewidth=2.5, label=L"g_t")

    g_star = fiscal_threshold(0.25, 1.0)
    hlines!(ax, g_star, color=REGIME_COLLAPSE, linestyle=:dash, linewidth=2,
            label=L"g^* = \tau_{\max} + M/4")

    for (yr, lbl, col) in [(165, "Plague", REGIME_EROSION),
                            (235, "Crisis", REGIME_COLLAPSE),
                            (285, "Reform", REGIME_RECOMMIT)]
        vlines!(ax, yr, color=col, linestyle=:dot, linewidth=1)
        text!(ax, yr + 3, maximum(gs) * 0.95, text=lbl, fontsize=9, color=col)
    end

    axislegend(ax, position=:lt)
    save_fig(fig, "fig9_fiscal_pressure")
end

println("\n✓ Quick figures generated in results/figures/")
