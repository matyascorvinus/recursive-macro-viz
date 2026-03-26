# Fig 4: Antonine Plague Counterfactual
println("Fig 4: Plague Experiment")

let
    fig = Figure(size=(700, 400))
    ax = Axis(fig[1, 1],
              xlabel = "Plague shock magnitude",
              ylabel = L"$|\Omega|$ (sustainable set size)",
              title = "Antonine Plague Counterfactual: Ω Contraction vs Shock Size")

    model = ChangFiatModel(β=0.92, g=0.25, θ_min=0.1, θ_max=3.0, n_θ=80)
    shocks = 0.00:0.02:0.25 |> collect
    sizes_pre = Float64[]
    sizes_post = Float64[]

    for shock in shocks
        result = plague_scenario(model, shock; onset_year=165)
        push!(sizes_pre, Float64(result.omega_pre_size))
        push!(sizes_post, Float64(result.omega_post_size))
    end

    # Pre vs post
    lines!(ax, shocks, sizes_pre, color=REGIME_STABLE, linewidth=2,
           label="Pre-plague Ω")
    lines!(ax, shocks, sizes_post, color=REGIME_COLLAPSE, linewidth=2,
           label="Post-plague Ω")
    scatter!(ax, shocks, sizes_post, color=REGIME_COLLAPSE, markersize=6)

    # Contraction band
    band!(ax, shocks, sizes_post, sizes_pre, color=(REGIME_EROSION, 0.15))

    # Plausible range annotation
    vspan!(ax, 0.08, 0.15, color=(ACCENT_ORANGE, 0.1))
    text!(ax, 0.115, maximum(sizes_pre) * 0.9,
          text="Plausible\nrange", fontsize=10, color=ACCENT_ORANGE,
          align=(:center, :center))

    axislegend(ax, position=:rt)

    save_fig(fig, "fig4_plague_experiment")
end
