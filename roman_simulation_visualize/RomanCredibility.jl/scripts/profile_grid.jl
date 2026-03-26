# Profile D(Ω) performance for different grid sizes
# Usage: julia --project=. scripts/profile_grid.jl

using RomanCredibility
using Printf

println("=" ^ 60)
println("D(Ω) Performance Profiling")
println("=" ^ 60)
println()

for n_θ in [50, 100, 200, 300, 500]
    model = ChangFiatModel(β=0.92, g=0.35, θ_min=0.1, θ_max=3.0, n_θ=n_θ)

    # Warm-up
    compute_omega(model; verbose=false)

    # Timed run
    t = @elapsed begin
        Ω = compute_omega(model; verbose=false)
    end

    @printf("  n_θ = %4d: %.3f sec, %d iterations, |Ω| = %d\n",
            n_θ, t, Ω.iteration, count(Ω))
end

println()
println("Note: Phase 3 will need n_θ ≥ 200 for publication quality.")
println("If n_θ=500 > 60s, consider optimizing inner loop.")
