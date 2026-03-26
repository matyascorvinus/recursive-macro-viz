# Convergence monitor for D(Ω) iteration
using GLMakie

"""
    create_convergence_monitor(fig, row, col) → (ax, obs)

Live convergence tracking widget. Returns axis and observables for updates.
"""
function create_convergence_monitor(fig, row, col)
    ax = Axis(fig[row, col],
              title = "D(Ω) Convergence",
              xlabel = "Iteration",
              ylabel = "|Ω| (set size)",
              backgroundcolor = BG_SURFACE)

    iter_obs = Observable(Int[])
    size_obs = Observable(Float64[])

    lines!(ax, iter_obs, size_obs, color=ACCENT_ORANGE, linewidth=2)
    scatter!(ax, iter_obs, size_obs, color=ACCENT_ORANGE, markersize=6)

    status_text = Observable("Ready")
    Label(fig[row, col], status_text, fontsize=11, color=REGIME_RECOMMIT,
          halign=:right, valign=:top, padding=(0, 10, 10, 0))

    return (ax=ax, iterations=iter_obs, sizes=size_obs, status=status_text)
end

"""
    update_convergence!(monitor, iteration, omega_size, converged)

Push a new data point to the convergence monitor.
"""
function update_convergence!(monitor, iteration::Int, omega_size::Int, converged::Bool)
    push!(monitor.iterations[], iteration)
    push!(monitor.sizes[], Float64(omega_size))
    notify(monitor.iterations)
    notify(monitor.sizes)
    monitor.status[] = converged ? "✓ Converged (k=$iteration)" :
                                   "Iterating... k=$iteration, |Ω|=$omega_size"
end
