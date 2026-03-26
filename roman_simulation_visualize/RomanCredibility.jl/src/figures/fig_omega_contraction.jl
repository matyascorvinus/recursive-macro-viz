# Fig 2: Ω Set Contraction Under Rising Fiscal Pressure
println("Fig 2: Ω Contraction")

let
    fig = Figure(size=(700, 400))
    ax = Axis(fig[1, 1],
              xlabel = L"Fiscal pressure $g$",
              ylabel = L"$|\Omega|$ (sustainable set size)",
              title = L"Contraction of $\Omega$ as Fiscal Pressure Rises")

    g_range = range(0.10, 0.50, length=25) |> collect
    sizes = Float64[]
    bounds_lo = Float64[]
    bounds_hi = Float64[]

    for g in g_range
        model = ChangFiatModel(β=0.92, g=g, θ_min=0.1, θ_max=3.0, n_θ=80)
        Ω = compute_omega(model; verbose=false)
        push!(sizes, Float64(count(Ω)))
        lo, hi = omega_bounds(Ω)
        push!(bounds_lo, isnan(lo) ? 0.0 : lo)
        push!(bounds_hi, isnan(hi) ? 0.0 : hi)
    end

    # Bar plot of |Ω|
    colors = [s > 0 ? ACCENT_ORANGE : REGIME_COLLAPSE for s in sizes]
    barplot!(ax, 1:length(g_range), sizes, color=colors, strokewidth=0)
    ax.xticks = (1:5:length(g_range),
                 [string(round(g_range[i], digits=2)) for i in 1:5:length(g_range)])

    # g* line
    g_star = fiscal_threshold(0.25, 1.0)
    g_star_idx = findfirst(g -> g >= g_star, g_range)
    if g_star_idx !== nothing
        vlines!(ax, g_star_idx, color=REGIME_COLLAPSE, linestyle=:dash,
                linewidth=2, label=L"g^*")
    end

    axislegend(ax, position=:rt)

    # Inset: Ω interval bounds
    ax2 = Axis(fig[1, 2], width=250,
               xlabel=L"g", ylabel=L"\theta",
               title=L"\Omega = [\underline{\theta}, \bar{\theta}]")
    valid = sizes .> 0
    if any(valid)
        band!(ax2, g_range[valid], bounds_lo[valid], bounds_hi[valid],
              color=(ACCENT_ORANGE, 0.3))
        lines!(ax2, g_range[valid], bounds_hi[valid], color=ACCENT_ORANGE, linewidth=2)
        lines!(ax2, g_range[valid], bounds_lo[valid], color=ACCENT_PEACH, linewidth=2)
    end
    vlines!(ax2, g_star, color=REGIME_COLLAPSE, linestyle=:dash, linewidth=1.5)

    save_fig(fig, "fig2_omega_contraction")
end
