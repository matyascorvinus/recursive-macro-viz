# ── Core Type Hierarchy ───────────────────────────────────────────────────────
#
# Model types for credible monetary policy analysis.
# Based on Chang (1998) and Ljungqvist & Sargent (2018), Chapters 24–25.

abstract type AbstractCredibilityModel end

"""
    ChangFiatModel <: AbstractCredibilityModel

Chang's (1998) fiat-money credible monetary policy model.

State: θ (public trust / competitive equilibrium index)
Controls: h (debasement rate), m (real balances), x (tax revenue)

Household preferences: u(c) + v(m), where c = f(x) = 1 - x
Government budget: g = x + m(1-h)
Trust evolution: θ' = u'(f(x')) · m' · h'
"""
struct ChangFiatModel <: AbstractCredibilityModel
    β::Float64          # discount factor
    g::Float64          # government spending (fiscal pressure)
    θ_grid::Vector{Float64}   # grid for θ (trust/CE index)
    θ_min::Float64
    θ_max::Float64
    n_θ::Int
end

function ChangFiatModel(; β=0.82, g=0.056, θ_min=0.0, θ_max=5.0, n_θ=200)
    θ_grid = range(θ_min, θ_max, length=n_θ) |> collect
    ChangFiatModel(β, g, θ_grid, θ_min, θ_max, n_θ)
end

# ── Household primitives (Chang's specification) ─────────────────────────────

"Utility from consumption: u(c) = log(c)"
u_chang(c) = c > 0 ? log(c) : -Inf

"Marginal utility: u'(c) = 1/c"
u_prime(c) = c > 0 ? 1.0 / c : Inf

"Utility from real balances: v(m) = log(m)"
v_chang(m) = m > 0 ? log(m) : -Inf

"Marginal value: v'(m) = 1/m"
v_prime(m) = m > 0 ? 1.0 / m : Inf

"Production function: f(x) = 1 - x (linear, labor is the only input)"
f_chang(x) = 1.0 - x

"Inverse: given c = f(x) = 1-x, x = 1-c"
f_inv(c) = 1.0 - c

# ── Commodity Money Extension ────────────────────────────────────────────────

"""
    CommodityMoneyModel <: AbstractCredibilityModel

Extension of Chang (1998) to commodity money with:
- Melt constraint: h ≥ h̲ (silver content cannot drop below intrinsic value)
- Gresham's Law: agents substitute away from debased coinage
- Open-economy silver drain: trade deficit erodes monetary base

Nests ChangFiatModel when h_floor=0.0 and δ_trade=0.0.
"""
struct CommodityMoneyModel <: AbstractCredibilityModel
    base::ChangFiatModel
    h_floor::Float64     # melt constraint floor (intrinsic silver value)
    δ_trade::Float64     # silver drain rate (open economy)
    gresham_rate::Float64  # Gresham substitution intensity
end

function CommodityMoneyModel(base::ChangFiatModel;
                              h_floor=0.02, δ_trade=0.0, gresham_rate=0.5)
    CommodityMoneyModel(base, h_floor, δ_trade, gresham_rate)
end

# Forward accessors
Base.getproperty(m::CommodityMoneyModel, s::Symbol) =
    s in fieldnames(CommodityMoneyModel) ? getfield(m, s) :
    getproperty(getfield(m, :base), s)

# ── Result Containers ────────────────────────────────────────────────────────

"""
    OmegaSet

The sustainable monetary policy set Ω — the set of θ values for which
a credible monetary equilibrium exists.
"""
mutable struct OmegaSet
    θ_grid::Vector{Float64}
    membership::BitVector    # membership[i] = true iff θ_grid[i] ∈ Ω
    iteration::Int
end

function OmegaSet(θ_grid::Vector{Float64})
    OmegaSet(θ_grid, trues(length(θ_grid)), 0)
end

"""Construct OmegaSet with validation."""
function validated_omega(θ_grid::Vector{Float64}, membership::BitVector, iteration::Int)
    @assert length(θ_grid) == length(membership)
    OmegaSet(θ_grid, membership, iteration)
end

"Number of grid points currently in Ω"
Base.count(Ω::OmegaSet) = count(Ω.membership)

"Check if θ is in the current Ω (nearest grid point)"
function θ_in_omega(θ::Float64, Ω::OmegaSet)
    idx = argmin(abs.(Ω.θ_grid .- θ))
    return Ω.membership[idx]
end

"Check if Ω is a connected interval (no interior gaps)"
function omega_is_connected(Ω::OmegaSet)
    m = Ω.membership
    first_true = findfirst(m)
    last_true = findlast(m)
    isnothing(first_true) && return true  # empty set is trivially connected
    return all(m[first_true:last_true])
end

"Boundaries of Ω: (θ_min, θ_max) of the sustainable set"
function omega_bounds(Ω::OmegaSet)
    first_idx = findfirst(Ω.membership)
    last_idx = findlast(Ω.membership)
    isnothing(first_idx) && return (NaN, NaN)
    return (Ω.θ_grid[first_idx], Ω.θ_grid[last_idx])
end

"""
    CrediblePlan

A time path of actions and states consistent with a credible monetary equilibrium.
"""
struct CrediblePlan
    T::Int                       # horizon length
    h_path::Vector{Float64}      # debasement rate path
    m_path::Vector{Float64}      # real balances path
    x_path::Vector{Float64}      # tax revenue path
    θ_path::Vector{Float64}      # trust/CE index path
    w_path::Vector{Float64}      # continuation welfare path
    g_path::Vector{Float64}      # fiscal pressure path
    years::Vector{Int}           # calendar years (for Roman application)
end

"""
    SPEValueSet

The subgame-perfect equilibrium value set [v̲, v̄] from the B(W) apparatus (Ch. 24).
"""
struct SPEValueSet
    v_min::Float64
    v_max::Float64
    W::Vector{Tuple{Float64,Float64}}  # (v_gov, v_hh) pairs in value set
    iteration::Int
end

"""
    CalibrationParams

A named parameter configuration for a specific historical scenario.
"""
struct CalibrationParams
    name::String
    β::Float64           # discount factor
    g::Float64           # baseline government spending
    τ_max::Float64       # maximum tax revenue
    M::Float64           # real money stock (normalised)
    h_floor::Float64     # melt constraint (0 for fiat)
    δ_trade::Float64     # silver drain rate (0 for closed economy)
    plague_shock::Float64  # Antonine Plague fiscal shock
    crisis_shock::Float64  # 3rd-century crisis shock
end

# ── Data types ───────────────────────────────────────────────────────────────

struct RomanDataPoint
    label::String
    year::Int            # negative = BCE
    fineness::Float64    # silver content %
    weight::Float64      # grams
    coin_type::Symbol    # :den, :ant, :aur, :arg, :num, :rad
    regime::Symbol       # :stable, :erosion, :collapse, :recommit
    source::String
end

struct DynastyInfo
    name::String
    start_year::Int
    end_year::Int
    β_proxy::Float64     # stability proxy for discount factor
    succession::Symbol   # :hereditary, :adopted, :military, :civil_war
end

struct BudgetSnapshot
    year::Int
    label::String
    army_pct::Float64    # military share of budget
    civilian_pct::Float64
    total_denarii::Float64  # millions of denarii (estimated)
end
