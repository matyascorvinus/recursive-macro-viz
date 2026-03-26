# Experiments panel — plague shock, Diocletian, dynasty comparison
using GLMakie, LaTeXStrings

function create_experiments_panel(fig, row, col, obs::Dict)
    layout = fig[row, col] = GridLayout()

    Label(layout[1, 1:2], "Counterfactual Experiments",
          fontsize=16, color=ACCENT_ORANGE, halign=:left)

    # Experiment: Ω size vs fiscal pressure g
    ax_sweep = Axis(layout[2, 1],
                     title = "|Ω| vs Fiscal Pressure g",
                     xlabel = "g",
                     ylabel = "|Ω| (grid points)",
                     backgroundcolor = BG_SURFACE)

    g_sweep = range(0.10, 0.55, length=20) |> collect
    omega_sizes = Observable(Float64[])

    sweep_btn = Button(layout[3, 1], label="Run g sweep", fontsize=11)
    sweep_status = Observable("Click to compute |Ω| across g values")
    Label(layout[4, 1], sweep_status, fontsize=10, color=TEXT_SECONDARY)

    on(sweep_btn.clicks) do _
        sweep_status[] = "Computing..."
        Threads.@spawn begin
            sizes = Float64[]
            for g in g_sweep
                model = ChangFiatModel(β=obs[:β][], g=g, n_θ=100)
                Ω = compute_omega(model; verbose=false)
                push!(sizes, Float64(count(Ω)))
            end
            omega_sizes[] = sizes
            sweep_status[] = "Done — $(length(sizes)) points computed"

            # Plot
            empty!(ax_sweep)
            barplot!(ax_sweep, 1:length(g_sweep), sizes,
                     color=[s > 0 ? ACCENT_ORANGE : REGIME_COLLAPSE for s in sizes])
            ax_sweep.xticks = (1:4:length(g_sweep),
                               [string(round(g_sweep[i], digits=2)) for i in 1:4:length(g_sweep)])
            g_star = fiscal_threshold(obs[:τ_max][], obs[:M][])
            vlines!(ax_sweep, findfirst(g -> g >= g_star, g_sweep),
                    color=REGIME_COLLAPSE, linestyle=:dash, label="g*")
        end
    end

    # Experiment: Dynasty β comparison
    ax_dynasty = Axis(layout[2, 2],
                       title = "Ω Size by Dynasty β",
                       xlabel = "Dynasty",
                       ylabel = "|Ω|",
                       backgroundcolor = BG_SURFACE)

    dynasty_btn = Button(layout[3, 2], label="Run dynasty comparison", fontsize=11)
    dynasty_status = Observable("Click to compare Ω across dynasties")
    Label(layout[4, 2], dynasty_status, fontsize=10, color=TEXT_SECONDARY)

    on(dynasty_btn.clicks) do _
        dynasty_status[] = "Computing..."
        Threads.@spawn begin
            dynasties = dynasty_discount_factors()
            names = [d.name for d in dynasties]
            sizes = Float64[]
            for d in dynasties
                model = ChangFiatModel(β=d.β, g=obs[:g][], n_θ=100)
                Ω = compute_omega(model; verbose=false)
                push!(sizes, Float64(count(Ω)))
            end

            empty!(ax_dynasty)
            barplot!(ax_dynasty, 1:length(dynasties), sizes,
                     color=PALETTE_COLORS[1:length(dynasties)])
            ax_dynasty.xticks = (1:length(dynasties), names)
            ax_dynasty.xticklabelrotation = π/6
            dynasty_status[] = "Done"
        end
    end

    return layout
end
