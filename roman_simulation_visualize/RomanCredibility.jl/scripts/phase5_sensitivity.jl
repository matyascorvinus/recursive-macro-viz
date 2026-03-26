# Phase 5: Sensitivity Analysis
# Usage: julia --project=. scripts/phase5_sensitivity.jl

using RomanCredibility
using Printf
using JSON3

println("=" ^ 70)
println("Phase 5: Sensitivity Analysis")
println("=" ^ 70)
println()

# β × g grid
n_β = 12
n_g = 15
β_range = range(0.70, 0.98, length=n_β) |> collect
g_range = range(0.15, 0.50, length=n_g) |> collect

heatmap = zeros(n_β, n_g)
bounds = fill((NaN, NaN), n_β, n_g)

total = n_β * n_g
done = 0

for (i, β) in enumerate(β_range)
    for (j, g) in enumerate(g_range)
        model = ChangFiatModel(β=β, g=g, θ_min=0.1, θ_max=3.0, n_θ=80)
        Ω = compute_omega(model; verbose=false)
        heatmap[i, j] = Float64(count(Ω))
        bounds[i, j] = omega_bounds(Ω)
        done += 1
    end
    @printf("  β = %.2f done (%d/%d)\n", β, done, total)
end

println()
println("─" ^ 70)
println("Results:")
@printf("  Grid: %d × %d = %d points\n", n_β, n_g, total)
@printf("  Max |Ω|: %.0f at β=%.2f, g=%.2f\n",
        maximum(heatmap), β_range[argmax(heatmap)[1]], g_range[argmax(heatmap)[2]])
@printf("  Empty Ω count: %d / %d\n", count(heatmap .== 0), total)
println("─" ^ 70)

# Save results
outfile = joinpath(@__DIR__, "..", "results", "sensitivity_grid.json")
mkpath(dirname(outfile))
results = Dict(
    "β_range" => β_range,
    "g_range" => g_range,
    "heatmap" => heatmap,
    "n_β" => n_β,
    "n_g" => n_g,
)
save_results(outfile, results)
println("Saved to: $outfile")
