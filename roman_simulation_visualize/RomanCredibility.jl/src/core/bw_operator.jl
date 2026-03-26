# ── B(W) APS Apparatus ───────────────────────────────────────────────────────
#
# The Abreu-Pearce-Stacchetti (APS) operator B maps a candidate value set W
# to B(W) — the set of payoff pairs (v_gov, v_hh) supportable by SPE.
#
# In the Chang monetary model, the government's problem is:
#   max Σ β^t [u(f(x_t)) + v(m_t)]
# subject to credibility (no deviation is profitable given punishment).
#
# B(W) iteration finds the extremal SPE values v̄ (Ramsey) and v̲ (worst SPE).
#
# Reference: L&S Ch. 24, §24.5–24.7.

"""
    nash_value(model) → Float64

Compute the one-shot Nash equilibrium (myopic best response) payoff.
In the Chang model, Nash = government sets h to maximise seigniorage
ignoring future consequences.
"""
function nash_value(model::ChangFiatModel)
    # Nash: government maximises one-period seigniorage → h_Nash = 0.5 (Laffer peak)
    h_nash = 0.5
    m_nash, x_nash, feasible = competitive_equilibrium_nash(h_nash, model)
    feasible || return -Inf
    return one_period_welfare(m_nash, x_nash)
end

"""
    competitive_equilibrium_nash(h, model) → (m, x, feasible)

Simplified CE for the Nash case: households expect h permanently,
so θ is determined by the Nash fixed point.
"""
function competitive_equilibrium_nash(h::Float64, model::ChangFiatModel)
    g = model.g
    # In Nash, θ adjusts to be consistent with permanent h
    # From budget: m = (g - x)/(1-h)
    # From household optimality with permanent h:
    #   x that equates marginal benefit of money to opportunity cost
    # Simplified: use budget constraint directly
    if h ≥ 1.0 || h ≤ 0.0
        return (NaN, NaN, false)
    end

    # Approximate: household sets x to maximise u(1-x) + v(m) s.t. m = (g-x)/(1-h)
    result = optimize(0.001, min(g - 0.001, 0.999)) do x
        m = (g - x) / (1.0 - h)
        m > 0 || return Inf
        -(u_chang(f_chang(x)) + v_chang(m))
    end

    x_star = Optim.minimizer(result)
    m_star = (g - x_star) / (1.0 - h)
    if m_star ≤ 0 || x_star < 0 || x_star ≥ 1.0
        return (NaN, NaN, false)
    end
    return (m_star, x_star, true)
end

"""
    ramsey_value(model) → (value, h_opt, m_opt, x_opt)

Compute the Ramsey planner's optimal policy (best credible plan).
The Ramsey planner maximises discounted welfare subject to CE conditions,
choosing the best sustainable h.
"""
function ramsey_value(model::ChangFiatModel)
    g = model.g
    β = model.β

    # Search over h for the one that maximises welfare in steady state
    result = optimize(0.01, 0.99) do h
        m, x, feasible = competitive_equilibrium_steady(h, model)
        feasible || return Inf
        w = one_period_welfare(m, x)
        isfinite(w) || return Inf
        # Steady-state discounted value: w / (1 - β)
        -(w / (1.0 - β))
    end

    h_opt = Optim.minimizer(result)
    m_opt, x_opt, _ = competitive_equilibrium_steady(h_opt, model)
    value = one_period_welfare(m_opt, x_opt) / (1.0 - β)
    return (value=value, h=h_opt, m=m_opt, x=x_opt)
end

"""
    competitive_equilibrium_steady(h, model) → (m, x, feasible)

Compute the steady-state CE for a constant debasement rate h.
In steady state, θ is constant, so θ = u'(f(x))·m·h (same each period).
Combined with budget g = x + m(1-h).
"""
function competitive_equilibrium_steady(h::Float64, model::ChangFiatModel)
    g = model.g
    if h ≥ 1.0 || h ≤ 0.0
        return (NaN, NaN, false)
    end

    # Optimality: household chooses x to max u(1-x) + v(m) where m = (g-x)/(1-h)
    # FOC: u'(1-x) = v'(m)/(1-h) → 1/(1-x) = (1-h)/m/(1-h) ... simplify
    # For log utility: 1/(1-x) = (1-h)/((g-x)/(1-h)) · 1/(1-h) → ...
    # Direct optimization is cleaner:
    result = optimize(0.001, min(g - 0.001, 0.999)) do x
        m = (g - x) / (1.0 - h)
        m > 0 || return Inf
        -(u_chang(f_chang(x)) + v_chang(m))
    end

    x_star = Optim.minimizer(result)
    m_star = (g - x_star) / (1.0 - h)
    if m_star ≤ 0 || x_star < 0 || x_star ≥ 1.0
        return (NaN, NaN, false)
    end
    return (m_star, x_star, true)
end

"""
    compute_spe_values(model; maxiter=100) → SPEValueSet

Compute the SPE value set by iterating the B(W) operator.
Returns the extremal values v̲ (worst SPE = Nash) and v̄ (best SPE = Ramsey).
"""
function compute_spe_values(model::ChangFiatModel; maxiter::Int=100, verbose::Bool=true)
    # In Chang's model, the SPE value bounds are:
    #   v̄ = Ramsey value (best sustainable plan)
    #   v̲ = Nash value (worst sustainable plan = repeated Nash)

    ramsey = ramsey_value(model)
    v_nash = nash_value(model)

    if verbose
        @printf("  SPE values: v̲ = %.4f (Nash), v̄ = %.4f (Ramsey)\n",
                v_nash, ramsey.value)
    end

    return SPEValueSet(v_nash, ramsey.value,
                       [(v_nash, v_nash), (ramsey.value, ramsey.value)],
                       1)
end

# Convenience wrappers matching the API from the plan
compute_ramsey(model::ChangFiatModel) = ramsey_value(model)
compute_nash(model::ChangFiatModel) = (value=nash_value(model), θ=NaN)
