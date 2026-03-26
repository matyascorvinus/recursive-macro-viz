# Dynasty timeline widget — color-coded regime bar
using GLMakie

"""
    create_dynasty_timeline(fig, row, col)

Horizontal bar showing regime periods with emperor labels.
"""
function create_dynasty_timeline(fig, row, col)
    ax = Axis(fig[row, col],
              xlabel = "Year",
              height = 60,
              backgroundcolor = BG_SURFACE,
              yticks = ([], []),
              yticklabelsvisible = false)

    ylims!(ax, 0, 1)
    xlims!(ax, -50, 320)

    # Regime bands
    periods = [
        (-27, 165, REGIME_STABLE,   "Pax Romana"),
        (165, 235, REGIME_EROSION,  "Erosion"),
        (235, 284, REGIME_COLLAPSE, "Crisis"),
        (284, 305, REGIME_RECOMMIT, "Reform"),
    ]

    for (start, stop, color, label) in periods
        poly!(ax, Rect(start, 0, stop - start, 1),
              color = (color, 0.3), strokecolor = color, strokewidth = 1)
        text!(ax, (start + stop) / 2, 0.5, text = label,
              align = (:center, :center), fontsize = 10, color = TEXT_PRIMARY)
    end

    # Key dates
    key_dates = [
        (-27, "Augustus"), (165, "Plague"), (235, "Crisis"), (285, "Diocletian")
    ]
    for (yr, lbl) in key_dates
        vlines!(ax, yr, color = TEXT_SECONDARY, linestyle = :dash, linewidth = 0.5)
    end

    return ax
end
