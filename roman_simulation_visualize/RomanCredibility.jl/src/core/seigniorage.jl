# ── Seigniorage Laffer Curve ──────────────────────────────────────────────────
#
# The government's revenue from debasement follows a Laffer curve:
#   s(h) = h(1-h)·M
# where h ∈ [0,1] is the debasement rate and M is the real money stock.
#
# Maximum seigniorage: s* = M/4 at h* = 1/2
# Fiscal threshold: g* = τ_max + M/4

"""
    laffer(h, M) → Float64

Seigniorage revenue from debasement rate h with money stock M.
s(h) = h(1-h)·M — quadratic Laffer curve.
"""
function laffer(h::Real, M::Real)
    h = Float64(h)
    M = Float64(M)
    (0.0 ≤ h ≤ 1.0) || return 0.0
    return h * (1.0 - h) * M
end

"""
    seigniorage_revenue(h, M) → Float64

Alias for `laffer(h, M)`.
"""
seigniorage_revenue(h, M) = laffer(h, M)

"""
    fiscal_threshold(τ_max, M) → Float64

The fiscal threshold g* = τ_max + M/4.
For g > g*, no feasible seigniorage plan exists (Ω = ∅).
"""
fiscal_threshold(τ_max::Real, M::Real) = Float64(τ_max) + Float64(M) / 4.0

"""
    h_bounds(g, τ_max, M) → Union{Tuple{Float64,Float64}, Nothing}

Given fiscal pressure g, max tax τ_max, money stock M, find the two
debasement rates that satisfy the budget constraint:
    s(h) = g - τ_max  →  h(1-h)M = g - τ_max

Returns (h_min, h_max) where h_min < 0.5 < h_max, or `nothing` if
g > g* (infeasible — seigniorage cannot cover the fiscal gap).
"""
function h_bounds(g::Real, τ_max::Real, M::Real)
    g, τ_max, M = Float64(g), Float64(τ_max), Float64(M)
    s_needed = g - τ_max
    if s_needed ≤ 0.0
        return (0.0, 0.0)  # no seigniorage needed
    end
    disc = 1.0 - 4.0 * s_needed / M
    if disc < 0.0
        return nothing  # infeasible: g > g*
    end
    sqrt_disc = sqrt(disc)
    h_lo = (1.0 - sqrt_disc) / 2.0
    h_hi = (1.0 + sqrt_disc) / 2.0
    return (h_lo, h_hi)
end

"""
    laffer_curve_points(M; n=200) → Vector{Tuple{Float64,Float64}}

Generate (h, s) pairs for plotting the Laffer curve.
"""
function laffer_curve_points(M::Real; n=200)
    hs = range(0.0, 1.0, length=n)
    return [(h, laffer(h, M)) for h in hs]
end

"""
    regime_from_g(g, τ_max, M) → Symbol

Classify the fiscal regime based on current g relative to g*.
"""
function regime_from_g(g::Real, τ_max::Real, M::Real)
    g_star = fiscal_threshold(τ_max, M)
    ratio = g / g_star
    if ratio < 0.6
        return :stable
    elseif ratio < 0.85
        return :erosion
    elseif ratio ≤ 1.0
        return :collapse
    else
        return :infeasible
    end
end
