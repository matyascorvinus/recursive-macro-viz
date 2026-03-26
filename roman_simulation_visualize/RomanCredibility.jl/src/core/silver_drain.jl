# ── Open-Economy Silver Drain (§4.11) ────────────────────────────────────────
#
# Phase 3 extension: trade deficit causes silver outflow, tightening the
# government's effective budget constraint.
#
# Modified budget: g_t + δ^trade · m_t = x_t + m_t(1-h_t)
#   → g_effective = g + δ^trade · m  (silver drain adds to fiscal pressure)
#
# This is an additive term in the budget constraint, not a separate mechanism.
# Its main effect: the sustainable set Ω contracts as δ^trade rises.

"""
    silver_drain_budget(g, x, m, h, δ_trade) → Float64

Net fiscal balance under silver drain.
Returns the surplus/deficit: positive means budget is satisfied.
"""
function silver_drain_budget(g::Float64, x::Float64, m::Float64,
                              h::Float64, δ_trade::Float64)
    revenue = x + m * (1.0 - h)
    expenditure = g + δ_trade * m
    return revenue - expenditure
end

"""
    effective_fiscal_pressure(g, m, δ_trade) → Float64

Effective government spending inclusive of silver drain.
"""
effective_fiscal_pressure(g::Float64, m::Float64, δ_trade::Float64) = g + δ_trade * m

"""
    compute_omega_trade(model, δ_trade_range; kwargs...) → Vector{OmegaSet}

Compute Ω for a range of trade deficit parameters.
Shows how silver drain contracts the sustainable set.
"""
function compute_omega_trade(model::CommodityMoneyModel,
                              δ_trade_range::AbstractVector;
                              verbose::Bool=true)
    results = OmegaSet[]
    for δ in δ_trade_range
        m_trade = CommodityMoneyModel(model.base;
                                       h_floor=model.h_floor,
                                       δ_trade=δ,
                                       gresham_rate=model.gresham_rate)
        verbose && @printf("\n── δ_trade = %.3f ──\n", δ)
        Ω = compute_omega(m_trade; verbose=verbose)
        push!(results, Ω)
    end
    return results
end
