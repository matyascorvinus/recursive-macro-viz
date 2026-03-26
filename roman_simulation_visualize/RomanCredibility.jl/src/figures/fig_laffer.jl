# Fig 1: Seigniorage Laffer Curve with Feasible Region
println("Fig 1: Seigniorage Laffer Curve")

let
    fig = Figure(size=(600, 400))
    ax = Axis(fig[1, 1],
              xlabel = L"Debasement rate $h$",
              ylabel = L"Seigniorage $s(h)$",
              title = "Seigniorage Laffer Curve")

    M = 1.0
    τ_max = 0.25
    g = 0.35

    hs = range(0, 1, length=200) |> collect
    ss = [laffer(h, M) for h in hs]

    # Laffer curve
    lines!(ax, hs, ss, color=ACCENT_ORANGE, linewidth=2.5, label=L"s(h) = h(1-h)M")

    # Peak
    scatter!(ax, [0.5], [0.25], color=ACCENT_PEACH, markersize=12)
    text!(ax, 0.53, 0.255, text=L"s^* = M/4", fontsize=12, color=ACCENT_PEACH)

    # s_needed line
    s_needed = g - τ_max
    hlines!(ax, s_needed, color=REGIME_EROSION, linestyle=:dash, linewidth=1.5,
            label=L"g - \tau_{\max}")

    # Feasible region
    feasible_hs = filter(h -> laffer(h, M) ≥ s_needed, hs)
    if !isempty(feasible_hs)
        band!(ax, feasible_hs,
              fill(s_needed, length(feasible_hs)),
              [laffer(h, M) for h in feasible_hs],
              color=(REGIME_RECOMMIT, 0.2), label="Feasible region")
    end

    # Intersection markers
    b = h_bounds(g, τ_max, M)
    if b !== nothing
        scatter!(ax, [b[1], b[2]], [s_needed, s_needed],
                 color=REGIME_STABLE, markersize=10, marker=:diamond)
        text!(ax, b[1] - 0.05, s_needed - 0.02, text=L"h_{\min}", fontsize=11, color=REGIME_STABLE)
        text!(ax, b[2] + 0.02, s_needed - 0.02, text=L"h_{\max}", fontsize=11, color=REGIME_STABLE)
    end

    axislegend(ax, position=:rt)

    save_fig(fig, "fig1_laffer")
end
