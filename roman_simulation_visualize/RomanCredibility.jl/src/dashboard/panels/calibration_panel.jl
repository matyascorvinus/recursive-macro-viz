# Calibration panel — sensitivity heatmaps and parameter exploration
using GLMakie, LaTeXStrings

function create_calibration_panel(fig, row, col, obs::Dict)
    layout = fig[row, col] = GridLayout()

    Label(layout[1, 1:2], "Parameter Sensitivity",
          fontsize=16, color=ACCENT_ORANGE, halign=:left)

    # β × g heatmap
    ax_heat = Axis(layout[2, 1:2],
                    title = "|Ω| Heatmap: β × g",
                    xlabel = "g (fiscal pressure)",
                    ylabel = "β (discount factor)",
                    backgroundcolor = BG_SURFACE)

    heat_btn = Button(layout[3, 1], label="Compute heatmap (slow)", fontsize=11)
    heat_status = Observable("10×10 grid — may take ~30 seconds")
    Label(layout[3, 2], heat_status, fontsize=10, color=TEXT_SECONDARY)

    on(heat_btn.clicks) do _
        heat_status[] = "Computing..."
        Threads.@spawn begin
            n_β = 10
            n_g = 10
            β_range = range(0.70, 0.98, length=n_β) |> collect
            g_range = range(0.15, 0.55, length=n_g) |> collect
            heatmap_data = zeros(n_β, n_g)

            total = n_β * n_g
            done = 0
            for (i, β) in enumerate(β_range)
                for (j, g) in enumerate(g_range)
                    model = ChangFiatModel(β=β, g=g, n_θ=80)
                    Ω = compute_omega(model; verbose=false)
                    heatmap_data[i, j] = Float64(count(Ω))
                    done += 1
                    if done % 10 == 0
                        heat_status[] = "Computing... $(done)/$(total)"
                    end
                end
            end

            empty!(ax_heat)
            heatmap!(ax_heat, g_range, β_range, heatmap_data',
                     colormap=:YlOrRd, colorrange=(0, maximum(heatmap_data)))
            # g* contour
            for (i, β) in enumerate(β_range)
                g_star = fiscal_threshold(obs[:τ_max][], obs[:M][])
                vlines!(ax_heat, g_star, color=TEXT_PRIMARY, linestyle=:dash)
            end
            heat_status[] = "Done ($(n_β)×$(n_g) = $(total) points)"
        end
    end

    # Current params indicator
    Label(layout[4, 1:2],
          @lift("Current: β=$(round($obs[:β], digits=2)), g=$(round($obs[:g], digits=2)), " *
                "g*=$(round(fiscal_threshold($obs[:τ_max], $obs[:M]), digits=3))"),
          fontsize=11, color=ACCENT_PEACH)

    return layout
end
