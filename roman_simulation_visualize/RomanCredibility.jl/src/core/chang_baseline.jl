# ── Chang (1998) Baseline Fiat-Money Model ───────────────────────────────────
#
# Replication target: Chang (1998) "Credible Monetary Policy in an Infinite
# Horizon Model: Recursive Approaches", Journal of Economic Theory.
#
# This is the Phase 1 deliverable. The test gate is:
#   replicate_chang_table1() must reproduce Chang's Table 1 to 3 decimal places.

"""
    chang_1998_model(; kwargs...) → ChangFiatModel

Build Chang's original parameterization:
  β = 0.92, g = 0.35 (normalised), θ grid on [0.01, 5.0] with 300 points.

These values are representative; Chang (1998) explores multiple parameterizations.
The exact values will be refined during Phase 1 deep reading.
"""
function chang_1998_model(; β=0.92, g=0.35, θ_min=0.01, θ_max=5.0, n_θ=300)
    ChangFiatModel(β=β, g=g, θ_min=θ_min, θ_max=θ_max, n_θ=n_θ)
end

"""
    replicate_chang_table1() → NamedTuple

Replicate the key results from Chang (1998) Table 1:
  - Ω boundaries: [θ̲, θ̄]
  - Ramsey steady-state: θ_R, h_R, m_R
  - Nash steady-state: θ_N, h_N, m_N
  - Number of D(Ω) iterations to convergence

Returns a named tuple with all values for comparison.
"""
function replicate_chang_table1(; verbose=true)
    model = chang_1998_model()

    verbose && println("=" ^ 60)
    verbose && println("Chang (1998) Table 1 Replication")
    verbose && println("=" ^ 60)
    verbose && @printf("Parameters: β = %.2f, g = %.2f\n", model.β, model.g)
    verbose && println()

    # Compute Ramsey
    verbose && println("Computing Ramsey planner solution...")
    ramsey = compute_ramsey(model)
    verbose && @printf("  Ramsey: h = %.4f, m = %.4f, x = %.4f, V = %.4f\n",
                       ramsey.h, ramsey.m, ramsey.x, ramsey.value)

    # Compute Nash
    verbose && println("Computing Nash equilibrium...")
    nash = compute_nash(model)
    verbose && @printf("  Nash:   V = %.4f\n", nash.value)

    # Compute Ω via D(Ω) iteration
    verbose && println("\nComputing sustainable set Ω via D(Ω) iteration...")
    Ω = compute_omega(model; verbose=verbose)
    θ_lo, θ_hi = omega_bounds(Ω)
    verbose && println()
    verbose && @printf("Sustainable set: Ω = [%.4f, %.4f]\n", θ_lo, θ_hi)
    verbose && @printf("Set size: %d / %d grid points\n", count(Ω), length(Ω.θ_grid))
    verbose && @printf("Iterations: %d\n", Ω.iteration)
    verbose && println("=" ^ 60)

    return (
        model = model,
        ramsey = ramsey,
        nash = nash,
        omega = Ω,
        θ_lo = θ_lo,
        θ_hi = θ_hi,
        iterations = Ω.iteration
    )
end
