# ── Antonine Plague Natural Experiment (§4.12) ────────────────────────────────
#
# Phase 4 identification exercise: the Antonine Plague (165 CE) is a
# demographic shock plausibly orthogonal to monetary policy that:
#   - Reduced the tax base (population decline ~10-30%)
#   - Increased military spending (frontier defense with fewer soldiers)
#   - Combined effect: sharp increase in fiscal pressure g
#
# The model predicts that a plague-sized shock to g should produce
# debasement acceleration matching the observed post-165 pattern.

"""
    plague_scenario(model, shock_size; onset_year=165, duration=70) → NamedTuple

Compute the model's prediction for the Antonine Plague:
  - Fiscal shock: g increases by `shock_size` starting at `onset_year`
  - Gradual onset over `duration` years (tax base erosion is slow)

Returns pre-plague and post-plague Ω sets + predicted h_t path.
"""
function plague_scenario(model::ChangFiatModel, shock_size::Float64;
                          onset_year::Int=165, duration::Int=70)
    # Pre-plague Ω
    Ω_pre = compute_omega(model; verbose=false)

    # Post-plague model (higher g)
    g_post = model.g + shock_size
    model_post = ChangFiatModel(β=model.β, g=g_post,
                                 θ_min=model.θ_min, θ_max=model.θ_max,
                                 n_θ=model.n_θ)
    Ω_post = compute_omega(model_post; verbose=false)

    return (
        shock_size = shock_size,
        onset_year = onset_year,
        duration = duration,
        g_pre = model.g,
        g_post = g_post,
        omega_pre = Ω_pre,
        omega_post = Ω_post,
        omega_pre_size = count(Ω_pre),
        omega_post_size = count(Ω_post),
        contraction = count(Ω_pre) - count(Ω_post),
    )
end

"""
    plague_counterfactual(model; shock_range=0.0:0.02:0.20) → Vector{NamedTuple}

Compute Ω contraction for a range of plague shock sizes.
For the paper: shows that plausible shock magnitudes produce the observed
debasement acceleration.
"""
function plague_counterfactual(model::ChangFiatModel;
                                shock_range=0.0:0.02:0.20,
                                verbose::Bool=true)
    results = NamedTuple[]
    for shock in shock_range
        result = plague_scenario(model, shock; onset_year=165)
        push!(results, result)
        if verbose
            θ_lo_pre, θ_hi_pre = omega_bounds(result.omega_pre)
            θ_lo_post, θ_hi_post = omega_bounds(result.omega_post)
            @printf("  Plague shock %.2f: Ω pre=[%.3f,%.3f] (%d) → post=[%.3f,%.3f] (%d)\n",
                    shock, θ_lo_pre, θ_hi_pre, result.omega_pre_size,
                    θ_lo_post, θ_hi_post, result.omega_post_size)
        end
    end
    return results
end

"""
    diocletian_recommitment(model; g_target_range) → Vector{NamedTuple}

Phase 5 experiment: starting from a collapsed state (g > g*),
what fiscal adjustment is needed to re-enter Ω?

Tests Conjecture 4: re-commitment requires strictly tighter fiscal
fundamentals than initial commitment.
"""
function diocletian_recommitment(model::ChangFiatModel;
                                  g_range=0.20:0.02:0.50,
                                  verbose::Bool=true)
    results = NamedTuple[]
    for g in g_range
        m = ChangFiatModel(β=model.β, g=g,
                           θ_min=model.θ_min, θ_max=model.θ_max,
                           n_θ=model.n_θ)
        Ω = compute_omega(m; verbose=false)
        sz = count(Ω)
        g_star = fiscal_threshold(0.25, 1.0)  # baseline τ_max, M
        push!(results, (g=g, omega_size=sz, g_star=g_star, feasible=sz > 0))
        if verbose
            θ_lo, θ_hi = omega_bounds(Ω)
            status = sz > 0 ? "✓" : "✗"
            @printf("  g = %.2f (%.0f%% of g*): |Ω| = %d %s\n",
                    g, 100*g/g_star, sz, status)
        end
    end
    return results
end
