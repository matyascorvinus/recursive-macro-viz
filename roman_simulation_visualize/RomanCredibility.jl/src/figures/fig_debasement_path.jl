# Fig 3: Model vs Historical Debasement Path
println("Fig 3: Debasement Path")

let
    fig = Figure(size=(800, 450))
    ax = Axis(fig[1, 1],
              xlabel = "Year",
              ylabel = "Silver content (%)",
              title = "Denarius Fineness: Model vs Historical Data (27 BCE – 305 CE)")

    xlims!(ax, -50, 320)
    ylims!(ax, -5, 105)

    # Regime background bands
    for p in regime_periods()
        poly!(ax, Rect(p.start, 0, p.stop - p.start, 105),
              color=(regime_color(p.regime), 0.08))
    end

    # Historical data
    data = roman_debasement_data()
    for d in data
        scatter!(ax, [d.year], [d.fineness],
                 color=regime_color(d.regime), markersize=8, strokewidth=0.5,
                 strokecolor=TEXT_PRIMARY)
    end
    years_h, fine_h = fineness_timeseries(data)
    lines!(ax, years_h, fine_h, color=(TEXT_SECONDARY, 0.3), linewidth=1)

    # Model prediction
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

    # Key dates
    for (yr, lbl, col) in [(165, "Plague (165)", REGIME_EROSION),
                            (235, "Crisis (235)", REGIME_COLLAPSE),
                            (285, "Diocletian (285)", REGIME_RECOMMIT)]
        vlines!(ax, yr, color=col, linestyle=:dash, linewidth=1)
        text!(ax, yr + 3, 102, text=lbl, fontsize=9, color=col)
    end

    # Legend entries for data regimes
    scatter!(ax, [-100], [-100], color=REGIME_STABLE, markersize=8, label="Stable")
    scatter!(ax, [-100], [-100], color=REGIME_EROSION, markersize=8, label="Erosion")
    scatter!(ax, [-100], [-100], color=REGIME_COLLAPSE, markersize=8, label="Collapse")
    scatter!(ax, [-100], [-100], color=REGIME_RECOMMIT, markersize=8, label="Recommit")

    axislegend(ax, position=:lb)

    save_fig(fig, "fig3_debasement_path")
end
