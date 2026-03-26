# Pre-compute OHA results for both L&S examples and save to JSON
# Usage: julia --project=. scripts/precompute_oha.jl
#
# Saves results to results/oha_example1.json and results/oha_example2.json
# These are loaded by the dashboard to avoid 15-min computation on launch.

using RomanCredibility
using JSON3
using Printf

const OUTDIR = joinpath(@__DIR__, "..", "results")
mkpath(OUTDIR)

function save_oha_result(filepath, r::OHAResult, model::ChangLSModel)
    data = Dict(
        "beta" => model.β,
        "h_min" => model.h_min,
        "h_max" => model.h_max,
        "m_bar" => model.m_bar,
        "n_h" => model.n_h,
        "n_m" => model.n_m,
        "N_g" => model.N_g,
        "converged" => r.converged,
        "iterations" => r.iterations,
        # CE set
        "C_ce" => r.C_ce,
        "z_ce_w" => r.z_ce[1, :],
        "z_ce_theta" => r.z_ce[2, :],
        "w_bounds_ce" => [r.w_bounds_ce...],
        "theta_bounds_ce" => [r.θ_bounds_ce...],
        # Sustainable set
        "C_s" => r.C_s,
        "z_s_w" => r.z_s[1, :],
        "z_s_theta" => r.z_s[2, :],
        "w_bounds_s" => [r.w_bounds_s...],
        "theta_bounds_s" => [r.θ_bounds_s...],
        # Key values
        "ramsey_w" => r.ramsey_w,
        "ramsey_theta" => r.ramsey_θ,
        "best_spe_w" => r.best_spe_w,
        "worst_spe_w" => r.worst_spe_w,
        "ramsey_sustainable" => r.ramsey_sustainable,
        # Hyperplane directions
        "H" => [model.H[i, :] for i in 1:model.N_g],
    )
    open(filepath, "w") do io
        JSON3.pretty(io, data)
    end
    println("  Saved: $filepath")
end

println("=" ^ 60)
println("Pre-computing OHA results")
println("=" ^ 60)

# Example 1: β = 0.3
println("\n── Example 1: β = 0.3 ──")
m1 = ls_example1(n_h=8, n_m=35, N_g=50)
t1 = @elapsed r1 = solve_chang_oha(m1; maxiter=80, verbose=true)
@printf("  Time: %.1f sec, Converged: %s, Iterations: %d\n", t1, r1.converged, r1.iterations)
@printf("  CE θ ∈ [%.4f, %.4f], w ∈ [%.2f, %.2f]\n", r1.θ_bounds_ce..., r1.w_bounds_ce...)
@printf("  S  θ ∈ [%.4f, %.4f], w ∈ [%.2f, %.2f]\n", r1.θ_bounds_s..., r1.w_bounds_s...)
@printf("  Ramsey sustainable: %s\n", r1.ramsey_sustainable)
save_oha_result(joinpath(OUTDIR, "oha_example1.json"), r1, m1)

# Example 2: β = 0.8
println("\n── Example 2: β = 0.8 ──")
m2 = ls_example2(n_h=8, n_m=35, N_g=50)
t2 = @elapsed r2 = solve_chang_oha(m2; maxiter=80, verbose=true)
@printf("  Time: %.1f sec, Converged: %s, Iterations: %d\n", t2, r2.converged, r2.iterations)
@printf("  CE θ ∈ [%.4f, %.4f], w ∈ [%.2f, %.2f]\n", r2.θ_bounds_ce..., r2.w_bounds_ce...)
@printf("  S  θ ∈ [%.4f, %.4f], w ∈ [%.2f, %.2f]\n", r2.θ_bounds_s..., r2.w_bounds_s...)
@printf("  Ramsey sustainable: %s\n", r2.ramsey_sustainable)
save_oha_result(joinpath(OUTDIR, "oha_example2.json"), r2, m2)

println("\n" * "=" ^ 60)
println("✓ Pre-computation complete. Results in results/")
println("=" ^ 60)
