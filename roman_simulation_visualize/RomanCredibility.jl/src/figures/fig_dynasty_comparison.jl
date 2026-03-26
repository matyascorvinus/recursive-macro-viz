# Fig 5: Cross-Dynasty β Comparison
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

    # β labels on top of bars
    for (i, (s, β)) in enumerate(zip(sizes, betas))
        text!(ax, i, s + 1, text="β=$(round(β, digits=2))",
              fontsize=9, color=TEXT_SECONDARY, align=(:center, :bottom))
    end

    save_fig(fig, "fig5_dynasty_comparison")
end
