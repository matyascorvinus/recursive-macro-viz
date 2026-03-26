# Fig 6: Sensitivity Heatmaps (β × g)
println("Fig 6: Sensitivity Heatmaps")

let
    fig = Figure(size=(700, 500))

    n_β = 15
    n_g = 15
    β_range = range(0.70, 0.98, length=n_β) |> collect
    g_range = range(0.15, 0.50, length=n_g) |> collect

    heatmap_data = zeros(n_g, n_β)

    for (j, β) in enumerate(β_range)
        for (i, g) in enumerate(g_range)
            model = ChangFiatModel(β=β, g=g, θ_min=0.1, θ_max=3.0, n_θ=60)
            Ω = compute_omega(model; verbose=false)
            heatmap_data[i, j] = Float64(count(Ω))
        end
        @printf("  β = %.2f done\n", β)
    end

    ax = Axis(fig[1, 1],
              xlabel = L"Fiscal pressure $g$",
              ylabel = L"Discount factor $\beta$",
              title = L"$|\Omega|$: Sensitivity to $\beta$ and $g$")

    hm = heatmap!(ax, g_range, β_range, heatmap_data,
                   colormap=:YlOrRd_r)
    Colorbar(fig[1, 2], hm, label=L"|\Omega|")

    # g* line
    g_star = fiscal_threshold(0.25, 1.0)
    vlines!(ax, g_star, color=TEXT_PRIMARY, linestyle=:dash, linewidth=2)
    text!(ax, g_star + 0.01, 0.96, text=L"g^*", fontsize=12, color=TEXT_PRIMARY)

    # Historical markers
    scatter!(ax, [0.20], [0.95], color=REGIME_STABLE, markersize=12,
             marker=:star5, label="Augustus")
    scatter!(ax, [0.35], [0.85], color=REGIME_EROSION, markersize=12,
             marker=:star5, label="Severan")
    scatter!(ax, [0.48], [0.70], color=REGIME_COLLAPSE, markersize=12,
             marker=:star5, label="Crisis")

    axislegend(ax, position=:lt)

    save_fig(fig, "fig6_sensitivity")
end
