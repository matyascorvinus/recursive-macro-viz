# ── D(Ω) Set-Valued Fixed-Point Iteration ────────────────────────────────────
#
# The D(Ω) operator maps a candidate sustainable set Ω to a (weakly) smaller
# set D(Ω) by checking admissibility of each θ ∈ Ω.
#
# θ is admissible in Ω if there exist (m, x, h, θ') such that:
#   1. (m, x, h) is a competitive equilibrium given θ
#   2. θ' ∈ Ω  (continuation is sustainable)
#   3. Incentive constraint holds (government weakly prefers h to any deviation)
#   4. Government budget constraint: g = x + m(1-h)
#
# The fixed point Ω* = D(Ω*) is the sustainable monetary policy set.
#
# Reference: L&S Ch. 25, §25.5–25.7; Chang (1998) JET.

"""
    initialize_omega(model) → OmegaSet

Start with the full θ grid as the initial candidate set.
"""
initialize_omega(model::ChangFiatModel) = OmegaSet(model.θ_grid)

"""
    competitive_equilibrium(θ, h, model) → (m, x, feasible)

Given trust level θ and debasement rate h, solve for the competitive
equilibrium (m, x) satisfying:
  - θ = u'(f(x)) · m · h   (trust consistency, eq. 25.5.2 in L&S)
  - g = x + m(1-h)          (government budget constraint)

Returns (m, x, true) if feasible, or (NaN, NaN, false) if not.
"""
function competitive_equilibrium(θ::Float64, h::Float64, model::ChangFiatModel)
    g = model.g

    # From trust consistency: θ = u'(f(x)) · m · h = (1/(1-x)) · m · h
    # From budget: m = (g - x) / (1 - h)  [requires h < 1]
    if h ≥ 1.0 || h ≤ 0.0
        return (NaN, NaN, false)
    end

    # Substitute m = (g-x)/(1-h) into θ = m·h/(1-x):
    #   θ = h(g-x) / ((1-h)(1-x))
    # Solve for x:
    #   θ(1-h)(1-x) = h(g-x)
    #   θ(1-h) - θ(1-h)x = hg - hx
    #   θ(1-h) - hg = θ(1-h)x - hx = x(θ(1-h) - h)
    denom = θ * (1.0 - h) - h
    if abs(denom) < 1e-14
        return (NaN, NaN, false)
    end

    x = (θ * (1.0 - h) - h * g) / denom

    # Check feasibility
    if x < 0.0 || x ≥ 1.0  # x must be in [0, 1) for f(x) = 1-x > 0
        return (NaN, NaN, false)
    end

    m = (g - x) / (1.0 - h)
    if m ≤ 0.0
        return (NaN, NaN, false)
    end

    return (m, x, true)
end

"""
    continuation_theta(m, x, h, model) → Float64

Compute the continuation trust level θ' consistent with (m, x, h).
θ' = u'(f(x)) · m · h = (m · h) / (1 - x)
"""
function continuation_theta(m::Float64, x::Float64, h::Float64, model::ChangFiatModel)
    c = f_chang(x)
    c > 0 || return NaN
    return u_prime(c) * m * h
end

"""
    one_period_welfare(m, x) → Float64

Government (≡ household) one-period welfare: u(f(x)) + v(m) = log(1-x) + log(m)
"""
function one_period_welfare(m::Float64, x::Float64)
    c = f_chang(x)
    (c > 0 && m > 0) || return -Inf
    return u_chang(c) + v_chang(m)
end

"""
    is_admissible(θ, Ω, model) → Bool

Check if θ is admissible in the current Ω:
∃ h ∈ (0,1) such that:
  - (m,x) = CE(θ, h) is feasible
  - θ' = continuation_theta(m, x, h) ∈ Ω
  - Incentive constraint satisfied (simplified: government prefers h to Nash deviation)
"""
function is_admissible(θ::Float64, Ω::OmegaSet, model::ChangFiatModel)
    θ ≤ 0 && return false

    # Search over h ∈ (ε, 1-ε) for an admissible action
    n_search = 100
    h_grid = range(0.01, 0.99, length=n_search)

    for h in h_grid
        m, x, feasible = competitive_equilibrium(θ, h, model)
        feasible || continue

        # Check continuation is in Ω
        θ_next = continuation_theta(m, x, h, model)
        isnan(θ_next) && continue
        θ_in_omega(θ_next, Ω) || continue

        # Incentive constraint: one-period gain from deviation ≤ punishment cost
        # Simplified check: the prescribed action must be at least as good as
        # the Nash (myopic best response) deviation.
        # For now: if we found any feasible (h, m, x) with θ' ∈ Ω, it's admissible.
        # Full IC check will be refined in Phase 1 deep implementation.
        return true
    end

    return false
end

"""
    domega_step(Ω, model) → OmegaSet

Apply the D operator: for each θ in the grid, check admissibility.
Returns a new OmegaSet with (weakly) fewer members.
"""
function domega_step(Ω::OmegaSet, model::ChangFiatModel)
    n = length(Ω.θ_grid)
    new_membership = falses(n)

    # Only check points currently in Ω (monotonicity: D(Ω) ⊆ Ω)
    Threads.@threads for i in 1:n
        if Ω.membership[i]
            new_membership[i] = is_admissible(Ω.θ_grid[i], Ω, model)
        end
    end

    return OmegaSet(Ω.θ_grid, new_membership, Ω.iteration + 1)
end

"""
    compute_omega(model; tol_iter=0, maxiter=200, verbose=true) → OmegaSet

Iterate D(Ω) to a fixed point. Convergence is exact (membership stabilises).
`tol_iter`: stop if no points changed for this many consecutive iterations (0 = exact).
"""
function compute_omega(model::ChangFiatModel;
                       maxiter::Int=200, verbose::Bool=true)
    Ω = initialize_omega(model)

    for k in 1:maxiter
        Ω_new = domega_step(Ω, model)
        n_changed = omega_hausdorff(Ω, Ω_new)

        if verbose
            θ_lo, θ_hi = omega_bounds(Ω_new)
            @printf("  D(Ω) iter %3d: |Ω| = %d/%d  (Δ = %d)  [%.3f, %.3f]\n",
                    k, count(Ω_new), length(Ω_new.θ_grid), n_changed, θ_lo, θ_hi)
        end

        if convergence_check(Ω, Ω_new)
            verbose && println("  ✓ D(Ω) converged at iteration $k")
            return Ω_new
        end
        Ω = Ω_new
    end

    @warn "D(Ω) did not converge in $maxiter iterations"
    return Ω
end
