module RomanCredibility

using LinearAlgebra
using Printf
using Optim
using NLsolve
using Distributions
using JSON3
using LaTeXStrings
using Colors, ColorSchemes

# ── Core types and utilities ─────────────────────────────────────────────────
include("core/types.jl")
include("core/utils.jl")
include("core/seigniorage.jl")
include("core/domega_operator.jl")
include("core/bw_operator.jl")
include("core/chang_baseline.jl")
include("core/commodity_money.jl")
include("core/silver_drain.jl")
include("core/plague_shock.jl")
include("core/calibration.jl")

# ── Exact L&S replication (Phase 1) ─────────────────────────────────────────
include("core/chang_ls.jl")
include("core/oha.jl")

# ── Data ─────────────────────────────────────────────────────────────────────
include("../data/roman_debasement.jl")
include("../data/military_costs.jl")
include("../data/dynasty_metadata.jl")

# ── Exports ──────────────────────────────────────────────────────────────────

# Types
export AbstractCredibilityModel, ChangFiatModel, CommodityMoneyModel
export OmegaSet, CrediblePlan, SPEValueSet, CalibrationParams
export RomanDataPoint, DynastyInfo, BudgetSnapshot

# Household primitives
export u_chang, u_prime, v_chang, v_prime, f_chang, f_inv

# Seigniorage
export laffer, fiscal_threshold, h_bounds, seigniorage_revenue
export laffer_curve_points, regime_from_g

# D(Ω) operator
export domega_step, compute_omega, initialize_omega
export competitive_equilibrium, continuation_theta, one_period_welfare
export is_admissible, θ_in_omega, omega_is_connected, omega_bounds, omega_hausdorff

# B(W) APS
export compute_spe_values, compute_ramsey, compute_nash
export nash_value, ramsey_value
export competitive_equilibrium_steady, competitive_equilibrium_nash

# Chang baseline
export chang_1998_model, replicate_chang_table1

# Commodity money (Phase 3)
export melt_constraint, gresham_substitution

# Silver drain
export silver_drain_budget, effective_fiscal_pressure, compute_omega_trade

# Plague / experiments
export plague_scenario, plague_counterfactual, diocletian_recommitment

# Calibration
export augustan_baseline, crisis_parameters, diocletian_reform
export fiscal_pressure_path, dynasty_discount_factors

# Data
export roman_debasement_data, military_costs, dynasty_metadata
export debasement_by_regime, fineness_timeseries
export emperor_list, regime_periods
export legionary_pay_index, donativa_records

# Utilities
export linspace_grid, convergence_check, save_results, load_results
export omega_size, save_omega, load_omega

# Exact L&S replication (Chang 1998)
export ChangLSModel, OHAResult
export ls_example1, ls_example2
export solve_chang_oha, omega_bounds_ls, sustainable_bounds_ls
export u_ls, u_ls_prime, f_ls, v_ls, v_ls_prime, n_actions

# Dashboard (loaded on demand to avoid GLMakie precompilation cost)
function launch_dashboard()
    @eval using GLMakie
    include(joinpath(@__DIR__, "dashboard", "theme.jl"))
    include(joinpath(@__DIR__, "dashboard", "app.jl"))
    _launch_dashboard()
end

export launch_dashboard

end # module
