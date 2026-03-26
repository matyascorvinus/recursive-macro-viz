# Debasement panel — historical data vs model prediction
using GLMakie, LaTeXStrings

function create_debasement_panel(fig, row, col, obs::Dict)
    layout = fig[row, col] = GridLayout()

    ax = Axis(layout[1, 1],
              title = "Denarius Fineness: Data vs Model",
              xlabel = "Year",
              ylabel = "Silver content (%)",
              backgroundcolor = BG_SURFACE)

    xlims!(ax, -50, 320)
    ylims!(ax, -5, 105)

    # Regime background bands
    for p in regime_periods()
        poly!(ax, Rect(p.start, 0, p.stop - p.start, 105),
              color = (regime_color(p.regime), 0.08))
    end

    # Historical data points (regime-colored)
    data = roman_debasement_data()
    for d in data
        scatter!(ax, [d.year], [d.fineness],
                 color = regime_color(d.regime), markersize = 8)
    end
    years_h, fine_h = fineness_timeseries(data)
    lines!(ax, years_h, fine_h, color = (TEXT_SECONDARY, 0.3), linewidth = 1)

    # Model prediction line (reactive to sliders)
    model_years = -27:5:305 |> collect
    model_fineness = @lift begin
        g0 = 0.20
        τ = $obs[:τ_max]
        M = $obs[:M]
        plague = $obs[:plague]
        crisis = $obs[:crisis]

        map(model_years) do yr
            g = g0
            if yr >= 165
                g += plague * min((yr - 165) / 70.0, 1.0)
            end
            if yr >= 235
                g += crisis * min((yr - 235) / 40.0, 1.0)
            end
            if yr >= 285
                g -= crisis * 0.7 * min((yr - 285) / 20.0, 1.0)
            end
            g = max(g, 0.0)
            b = h_bounds(g, τ, M)
            b === nothing ? 0.0 : max(0.0, (1.0 - b[1]) * 100.0)
        end
    end

    lines!(ax, model_years, model_fineness,
           color = ACCENT_ORANGE, linewidth = 2.5, label = "Model h(g_t)")

    # Key date lines
    for (yr, lbl, col) in [(165, "Plague", REGIME_EROSION),
                            (235, "Crisis", REGIME_COLLAPSE),
                            (285, "Diocletian", REGIME_RECOMMIT)]
        vlines!(ax, yr, color = col, linestyle = :dash, linewidth = 1)
        text!(ax, yr + 3, 100, text = lbl, fontsize = 9, color = col)
    end

    axislegend(ax, position = :lb, backgroundcolor = (BG_SURFACE, 0.8),
               labelcolor = TEXT_PRIMARY, framecolor = BG_GRID)

    # Dynasty timeline below
    ax_tl = Axis(layout[2, 1], height = 50, backgroundcolor = BG_SURFACE,
                  yticks = ([], []), yticklabelsvisible = false,
                  xlabel = "Year", xlabelsize = 10, xticklabelsize = 9)
    xlims!(ax_tl, -50, 320)
    ylims!(ax_tl, 0, 1)
    for p in regime_periods()
        poly!(ax_tl, Rect(p.start, 0, p.stop - p.start, 1),
              color = (regime_color(p.regime), 0.3),
              strokecolor = regime_color(p.regime), strokewidth = 1)
        text!(ax_tl, (p.start + p.stop) / 2, 0.5, text = p.name,
              align = (:center, :center), fontsize = 9, color = TEXT_PRIMARY)
    end

    rowsize!(layout, 2, Fixed(60))

    return layout
end
