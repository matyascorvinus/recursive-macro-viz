# Laffer panel — seigniorage curve with fiscal threshold
using GLMakie, LaTeXStrings

function create_laffer_panel(fig, row, col, obs::Dict)
    layout = fig[row, col] = GridLayout()

    ax = Axis(layout[1, 1],
              title = "Seigniorage Laffer Curve",
              xlabel = "Debasement rate h",
              ylabel = "Seigniorage s(h)",
              backgroundcolor = BG_SURFACE)

    # Laffer curve (reactive)
    hs = range(0, 1, length=200) |> collect
    laffer_ys = @lift [laffer(h, $obs[:M]) for h in hs]
    lines!(ax, hs, laffer_ys, color=ACCENT_ORANGE, linewidth=2.5,
           label="s(h) = h(1-h)M")

    # Peak marker
    peak_y = @lift $obs[:M] / 4
    scatter!(ax, [0.5], @lift([$peak_y]), color=ACCENT_PEACH, markersize=10)
    text!(ax, 0.52, @lift($peak_y + 0.01),
          text=@lift("s* = $(round($peak_y, digits=3))"),
          fontsize=10, color=ACCENT_PEACH)

    # Seigniorage needed line
    s_needed = @lift max(0.0, $obs[:g] - $obs[:τ_max])
    hlines!(ax, s_needed, color=REGIME_EROSION, linestyle=:dash, linewidth=1.5,
            label="s needed = g - τ_max")

    # g* threshold line
    g_star_s = @lift $obs[:M] / 4  # at the peak = maximum possible seigniorage
    hlines!(ax, g_star_s, color=REGIME_COLLAPSE, linestyle=:dot, linewidth=1,
            label="s_max (g* threshold)")

    # Feasible region shading
    feasible_ys = @lift begin
        sn = max(0.0, $obs[:g] - $obs[:τ_max])
        [max(0.0, laffer(h, $obs[:M]) - sn) for h in hs]
    end
    band!(ax, hs, @lift(fill(0.0, 200)), feasible_ys,
          color=(REGIME_RECOMMIT, 0.15))

    # Intersection points (h_min, h_max)
    bounds_pts = @lift begin
        b = h_bounds($obs[:g], $obs[:τ_max], $obs[:M])
        b === nothing ? Float64[] : [b[1], b[2]]
    end
    bounds_ys = @lift begin
        b = h_bounds($obs[:g], $obs[:τ_max], $obs[:M])
        b === nothing ? Float64[] : [laffer(b[1], $obs[:M]), laffer(b[2], $obs[:M])]
    end
    scatter!(ax, bounds_pts, bounds_ys, color=REGIME_STABLE, markersize=12,
             marker=:diamond)

    # Equation cards
    Label(layout[2, 1], L"s(h) = h(1-h) \cdot M, \quad g^* = \tau_{\max} + \frac{M}{4}",
          fontsize=13, color=TEXT_PRIMARY)

    axislegend(ax, position=:rt, backgroundcolor=(BG_SURFACE, 0.8),
               labelcolor=TEXT_PRIMARY, framecolor=BG_GRID)

    return layout
end
