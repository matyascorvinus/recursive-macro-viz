# Fig 7: Commodity Money vs Fiat Money Ω Comparison
println("Fig 7: Commodity vs Fiat")

let
    fig = Figure(size=(700, 400))
    ax = Axis(fig[1, 1],
              xlabel = L"Fiscal pressure $g$",
              ylabel = L"$|\Omega|$",
              title = L"Sustainable Set: Commodity Money $\Omega^{cm}$ vs Fiat $\Omega^{fiat}$")

    g_range = range(0.10, 0.50, length=20) |> collect
    sizes_fiat = Float64[]
    sizes_cm = Float64[]

    for g in g_range
        base = ChangFiatModel(β=0.92, g=g, θ_min=0.1, θ_max=3.0, n_θ=60)

        # Fiat
        Ω_f = compute_omega(base; verbose=false)
        push!(sizes_fiat, Float64(count(Ω_f)))

        # Commodity money (h_floor = 5%, Gresham rate = 0.5)
        cm = CommodityMoneyModel(base, h_floor=0.05, δ_trade=0.0, gresham_rate=0.5)
        Ω_c = compute_omega(cm; verbose=false)
        push!(sizes_cm, Float64(count(Ω_c)))
    end

    lines!(ax, g_range, sizes_fiat, color=REGIME_STABLE, linewidth=2.5,
           label=L"\Omega^{fiat}")
    lines!(ax, g_range, sizes_cm, color=ACCENT_ORANGE, linewidth=2.5,
           label=L"\Omega^{cm}", linestyle=:dash)

    scatter!(ax, g_range, sizes_fiat, color=REGIME_STABLE, markersize=5)
    scatter!(ax, g_range, sizes_cm, color=ACCENT_ORANGE, markersize=5)

    # Difference band
    band!(ax, g_range, sizes_cm, sizes_fiat, color=(REGIME_EROSION, 0.15))

    # g* line
    g_star = fiscal_threshold(0.25, 1.0)
    vlines!(ax, g_star, color=REGIME_COLLAPSE, linestyle=:dash, linewidth=1.5,
            label=L"g^*")

    # Annotation
    mid_idx = div(length(g_range), 2)
    if sizes_fiat[mid_idx] > sizes_cm[mid_idx]
        text!(ax, g_range[mid_idx], (sizes_fiat[mid_idx] + sizes_cm[mid_idx]) / 2,
              text="Melt constraint\nbinds here",
              fontsize=10, color=ACCENT_PEACH, align=(:center, :center))
    end

    axislegend(ax, position=:rt)

    save_fig(fig, "fig7_commodity_vs_fiat")
end
