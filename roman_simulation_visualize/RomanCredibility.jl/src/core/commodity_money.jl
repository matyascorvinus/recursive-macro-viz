# ── Commodity Money Extension ─────────────────────────────────────────────────
#
# Phase 3 core contribution: extend Chang (1998) to commodity money.
#
# Three new mechanisms:
#   1. Melt constraint: h ≥ h̲(m) — debasement bounded by intrinsic silver value
#   2. Gresham's Law: debased coins drive out good coins
#   3. Open-economy silver drain: trade deficit erodes monetary base
#
# This file provides the theoretical machinery. Full implementation in Phase 3.

"""
    melt_constraint(h, h_floor) → Bool

Check if debasement rate h satisfies the melt constraint.
In commodity money, the coin's silver content cannot drop below the
intrinsic melt value h̲ — agents would melt coins for silver.
"""
melt_constraint(h::Float64, h_floor::Float64) = h ≥ h_floor

"""
    effective_h_floor(m, silver_price) → Float64

Compute the endogenous melt floor given real balances m and silver price.
When m is high (many coins), the melt value per coin is lower.
"""
function effective_h_floor(m::Float64, silver_price::Float64)
    # h̲ = silver_price / face_value ≈ silver_price · (1/m)
    # Higher m → lower per-coin silver → lower floor
    return silver_price / max(m, 0.01)
end

"""
    gresham_substitution(θ, h, gresham_rate) → Float64

Gresham's Law adjustment: when coins are debased (h low), agents
substitute away from official coinage. Returns the effective money
demand multiplier ∈ (0, 1].
"""
function gresham_substitution(θ::Float64, h::Float64, gresham_rate::Float64)
    # Full trust (h ≈ 1): multiplier = 1 (no substitution)
    # Low h: multiplier < 1 (agents use alternatives)
    return 1.0 / (1.0 + gresham_rate * (1.0 - h))
end

"""
    is_admissible_commodity(θ, Ω, model::CommodityMoneyModel) → Bool

Admissibility check for commodity money: same as fiat but with melt constraint.
"""
function is_admissible_commodity(θ::Float64, Ω::OmegaSet, model::CommodityMoneyModel)
    θ ≤ 0 && return false
    base = model.base

    n_search = 100
    h_lo = max(0.01, model.h_floor)  # melt constraint binds from below
    h_grid = range(h_lo, 0.99, length=n_search)

    for h in h_grid
        # Melt constraint
        melt_constraint(h, model.h_floor) || continue

        # Gresham adjustment to money demand
        gresham_mult = gresham_substitution(θ, h, model.gresham_rate)

        m, x, feasible = competitive_equilibrium(θ / gresham_mult, h, base)
        feasible || continue
        m *= gresham_mult  # adjust money demand

        # Silver drain reduces effective seigniorage
        effective_g = base.g + model.δ_trade * m
        actual_seigniorage = m * (1.0 - h)
        actual_seigniorage ≥ (effective_g - x) || continue

        # Continuation check
        θ_next = continuation_theta(m, x, h, base)
        isnan(θ_next) && continue
        θ_in_omega(θ_next, Ω) || continue

        return true
    end

    return false
end

"""
    domega_step(Ω, model::CommodityMoneyModel) → OmegaSet

D(Ω) operator for commodity money — adds melt constraint and Gresham's Law.
"""
function domega_step(Ω::OmegaSet, model::CommodityMoneyModel)
    n = length(Ω.θ_grid)
    new_membership = falses(n)

    Threads.@threads for i in 1:n
        if Ω.membership[i]
            new_membership[i] = is_admissible_commodity(Ω.θ_grid[i], Ω, model)
        end
    end

    return OmegaSet(Ω.θ_grid, new_membership, Ω.iteration + 1)
end

"""
    compute_omega(model::CommodityMoneyModel; kwargs...) → OmegaSet

Compute the commodity-money sustainable set Ω^cm.
"""
function compute_omega(model::CommodityMoneyModel;
                       maxiter::Int=200, verbose::Bool=true)
    Ω = OmegaSet(model.base.θ_grid)

    for k in 1:maxiter
        Ω_new = domega_step(Ω, model)
        n_changed = omega_hausdorff(Ω, Ω_new)

        if verbose
            θ_lo, θ_hi = omega_bounds(Ω_new)
            @printf("  D(Ω^cm) iter %3d: |Ω| = %d/%d  (Δ = %d)  [%.3f, %.3f]\n",
                    k, count(Ω_new), length(Ω_new.θ_grid), n_changed, θ_lo, θ_hi)
        end

        if convergence_check(Ω, Ω_new)
            verbose && println("  ✓ D(Ω^cm) converged at iteration $k")
            return Ω_new
        end
        Ω = Ω_new
    end

    @warn "D(Ω^cm) did not converge in $maxiter iterations"
    return Ω
end
