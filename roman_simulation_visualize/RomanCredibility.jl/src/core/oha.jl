# ── Outer Hyperplane Approximation (OHA) Algorithm ───────────────────────────
#
# Computes:
#   CE = D(CE)      — competitive equilibrium set in (w, θ) space
#   S  = D̃(S)       — sustainable plan set in (w, θ) space (adds IC)
#
# Based on Judd, Yeltekin, and Conklin (2003) OHA method.
# Julia port of QuantEcon's changecon.py.
#
# Inner LPs are 2D problems solved analytically (no external solver):
#   - Euler equality (m < m̄): θ' is fixed → 1D interval arithmetic, O(N_g)
#   - Euler inequality (m = m̄): vertex enumeration over 2D polygon, O(N_g²)
#
# Reference: L&S (2018) Ch. 25, §25.6.2 and §25.7.

"""
    OHAResult

Result of the OHA computation: CE set, sustainable set, key equilibria.
"""
struct OHAResult
    # Competitive equilibrium set
    C_ce::Vector{Float64}        # hyperplane levels for CE (N_g)
    z_ce::Matrix{Float64}        # extremal (w,θ) points for CE (2 × N_g)
    w_bounds_ce::Tuple{Float64, Float64}
    θ_bounds_ce::Tuple{Float64, Float64}

    # Sustainable plan set
    C_s::Vector{Float64}         # hyperplane levels for S (N_g)
    z_s::Matrix{Float64}         # extremal (w,θ) points for S (2 × N_g)
    w_bounds_s::Tuple{Float64, Float64}
    θ_bounds_s::Tuple{Float64, Float64}

    # Key values
    ramsey_w::Float64            # Ramsey plan welfare
    ramsey_θ::Float64            # Ramsey plan θ
    best_spe_w::Float64          # best sustainable plan welfare
    worst_spe_w::Float64         # worst sustainable plan welfare (BR)
    ramsey_sustainable::Bool     # is Ramsey in S?

    iterations::Int
    converged::Bool
end

"""
    solve_chang_oha(model::ChangLSModel; maxiter=100, verbose=true) → OHAResult

Main entry point: compute CE and S via OHA iteration.
"""
function solve_chang_oha(model::ChangLSModel; maxiter::Int=100, verbose::Bool=true)
    β = model.β
    N_g = model.N_g
    H = model.H

    # ── Initialize hyperplane levels ─────────────────────────────────────
    feas = model.feasible
    u_feas = model.u_vec[feas]
    θ_feas = model.θ_vec[feas]

    w_min = minimum(u_feas) / (1.0 - β)
    w_max = maximum(u_feas) / (1.0 - β)
    θ_min_init = minimum(θ_feas)
    θ_max_init = maximum(θ_feas)

    # Initial C: large enough to contain all feasible (w, θ)
    C_ce = zeros(N_g)
    C_s  = zeros(N_g)
    for i in 1:N_g
        c_val = 0.0
        for (w, θ) in [(w_min, θ_min_init), (w_min, θ_max_init),
                        (w_max, θ_min_init), (w_max, θ_max_init)]
            c_val = max(c_val, H[i, 1] * w + H[i, 2] * θ)
        end
        C_ce[i] = c_val * 1.1
        C_s[i]  = c_val * 1.1
    end

    w_bnds_ce = (w_min, w_max)
    θ_bnds_ce = (θ_min_init, θ_max_init)
    w_bnds_s  = (w_min, w_max)
    θ_bnds_s  = (θ_min_init, θ_max_init)

    z_ce = zeros(2, N_g)
    z_s  = zeros(2, N_g)

    br_z = -Inf
    converged = false
    iter = 0

    for k in 1:maxiter
        iter = k
        C_ce_old = copy(C_ce)
        C_s_old  = copy(C_s)

        # ── Step 1: Worst SPE value BR(Z) ────────────────────────────────
        br_z = _solve_worst_spe(model, H, C_s, w_bnds_s, θ_bnds_s)

        # ── Step 2: Update CE and S via subgradient ───────────────────────
        z_ce_new, C_ce_new = _solve_subgradient_ce(model, H, C_ce, w_bnds_ce, θ_bnds_ce)
        z_s_new, C_s_new   = _solve_subgradient_s(model, H, C_s, w_bnds_s, θ_bnds_s, br_z)

        # ── Step 3: Update θ bounds only (w_bnds stay fixed at feasibility range) ──
        # Matching QuantEcon changecon.py: w box constraints are fixed throughout.
        # Updating w_bnds from z vertices causes premature bound collapse on the first
        # iteration — all directions map to w_max, bounds shrink to a degenerate point.
        valid_ce = isfinite.(z_ce_new[1, :])
        if any(valid_ce)
            θ_ce_pts = z_ce_new[2, valid_ce]
            θ_bnds_ce = (minimum(θ_ce_pts), maximum(θ_ce_pts))
        end

        valid_s = isfinite.(z_s_new[1, :])
        if any(valid_s)
            θ_s_pts = z_s_new[2, valid_s]
            θ_bnds_s = (minimum(θ_s_pts), maximum(θ_s_pts))
        end

        C_ce = C_ce_new
        C_s  = C_s_new
        z_ce = z_ce_new
        z_s  = z_s_new

        # ── Convergence check ─────────────────────────────────────────────
        diff_ce = maximum(abs.(C_ce .- C_ce_old))
        diff_s  = maximum(abs.(C_s  .- C_s_old))
        diff    = max(diff_ce, diff_s)

        if verbose
            @printf("  OHA iter %3d: Δ_CE=%.2e  Δ_S=%.2e  BR=%.4f  w_CE=[%.3f,%.3f]  θ_CE=[%.4f,%.4f]\n",
                    k, diff_ce, diff_s, br_z,
                    w_bnds_ce[1], w_bnds_ce[2], θ_bnds_ce[1], θ_bnds_ce[2])
        end

        if diff < model.tol
            converged = true
            verbose && println("  ✓ OHA converged at iteration $k")
            break
        end
    end

    # ── Extract key equilibria ────────────────────────────────────────────
    valid_ce = isfinite.(z_ce[1, :])
    ramsey_idx = argmax(z_ce[1, valid_ce])
    ramsey_w = z_ce[1, valid_ce][ramsey_idx]
    ramsey_θ = z_ce[2, valid_ce][ramsey_idx]

    valid_s = isfinite.(z_s[1, :])
    best_spe_w = any(valid_s) ? maximum(z_s[1, valid_s]) : -Inf

    ramsey_in_s = _point_in_set(ramsey_w, ramsey_θ, H, C_s)

    return OHAResult(
        C_ce, z_ce, w_bnds_ce, θ_bnds_ce,
        C_s, z_s, w_bnds_s, θ_bnds_s,
        ramsey_w, ramsey_θ, best_spe_w, br_z, ramsey_in_s,
        iter, converged
    )
end

# ══════════════════════════════════════════════════════════════════════════════
# Analytic 2D LP solvers (no JuMP/HiGHS)
# ══════════════════════════════════════════════════════════════════════════════

"""
    _lp_1d(H, C, w_bnds, θ_fixed, maximize_w, w_ic_lb) → (w, θ, ok)

Euler-equality case: θ' is fixed → reduce to 1D interval problem in w'.
All constraints H[k]·(w', θ') ≤ C[k] with θ' = θ_fixed become bounds on w'.
"""
@inline function _lp_1d(H::Matrix{Float64}, C::Vector{Float64},
                          w_bnds::Tuple{Float64,Float64},
                          θ_bnds::Tuple{Float64,Float64},
                          θ_fixed::Float64, maximize_w::Bool,
                          w_ic_lb::Float64)
    # θ feasibility check
    (θ_fixed < θ_bnds[1] - 1e-8 || θ_fixed > θ_bnds[2] + 1e-8) && return NaN, NaN, false

    w_lo = max(w_bnds[1], w_ic_lb)
    w_hi = w_bnds[2]

    N_g = size(H, 1)
    @inbounds for k in 1:N_g
        rhs = C[k] - H[k, 2] * θ_fixed
        hk1 = H[k, 1]
        if abs(hk1) < 1e-12
            rhs < -1e-8 && return NaN, NaN, false  # θ direction infeasible
        elseif hk1 > 0.0
            w_hi = min(w_hi, rhs / hk1)
        else
            w_lo = max(w_lo, rhs / hk1)
        end
    end

    w_lo > w_hi + 1e-8 && return NaN, NaN, false
    w_star = maximize_w ? w_hi : w_lo
    isfinite(w_star) || return NaN, NaN, false
    return w_star, θ_fixed, true
end

"""
    _lp_2d(H, C, w_bnds, θ_bnds, θ_lb, maximize_w, w_ic_lb) → (w, θ, ok)

Euler-inequality case: θ' ≥ θ_lb. Maximize (or minimize) w' over the 2D polytope.
Uses O(N_g²) vertex enumeration — fast for N_g ≤ 100.
"""
function _lp_2d(H::Matrix{Float64}, C::Vector{Float64},
                 w_bnds::Tuple{Float64,Float64},
                 θ_bnds::Tuple{Float64,Float64},
                 θ_lb::Float64, maximize_w::Bool,
                 w_ic_lb::Float64)
    N_g = size(H, 1)
    θ_lb_eff = max(θ_lb, θ_bnds[1])

    # Build constraint list: (a, b, d) for a*w + b*θ ≤ d
    # We store inline to avoid allocation pressure
    n_extra = isfinite(w_ic_lb) ? 5 : 4
    n_con = N_g + n_extra

    as = Vector{Float64}(undef, n_con)
    bs = Vector{Float64}(undef, n_con)
    ds = Vector{Float64}(undef, n_con)

    @inbounds for k in 1:N_g
        as[k] = H[k, 1]
        bs[k] = H[k, 2]
        ds[k] = C[k]
    end
    # Box: w ≥ w_lo → -w ≤ -w_lo
    as[N_g+1] = -1.0; bs[N_g+1] = 0.0; ds[N_g+1] = -w_bnds[1]
    # w ≤ w_hi
    as[N_g+2] =  1.0; bs[N_g+2] = 0.0; ds[N_g+2] =  w_bnds[2]
    # θ ≥ θ_lb_eff → -θ ≤ -θ_lb_eff
    as[N_g+3] = 0.0; bs[N_g+3] = -1.0; ds[N_g+3] = -θ_lb_eff
    # θ ≤ θ_hi
    as[N_g+4] = 0.0; bs[N_g+4] =  1.0; ds[N_g+4] =  θ_bnds[2]
    # IC: w ≥ w_ic_lb → -w ≤ -w_ic_lb
    if isfinite(w_ic_lb)
        as[N_g+5] = -1.0; bs[N_g+5] = 0.0; ds[N_g+5] = -w_ic_lb
    end

    best_w = maximize_w ? -Inf : Inf
    best_θ = NaN
    found = false

    @inbounds for i in 1:n_con
        ai, bi, di = as[i], bs[i], ds[i]
        @inbounds for j in (i+1):n_con
            aj, bj, dj = as[j], bs[j], ds[j]
            det = ai * bj - aj * bi
            abs(det) < 1e-10 && continue

            w_v = (di * bj - dj * bi) / det
            θ_v = (ai * dj - aj * di) / det

            # Check all constraints
            feas = true
            for k in 1:n_con
                as[k] * w_v + bs[k] * θ_v > ds[k] + 1e-7 && (feas = false; break)
            end
            feas || continue

            found = true
            if (maximize_w && w_v > best_w) || (!maximize_w && w_v < best_w)
                best_w = w_v
                best_θ = θ_v
            end
        end
    end

    found || return NaN, NaN, false
    return best_w, best_θ, true
end

"""
    _solve_lp(H, C, w_bnds, θ_bnds, β, euler_j, m_j, m_bar,
              maximize_w, w_ic_lb) → (w', θ', ok)

Dispatch: equality (m < m̄) or inequality (m = m̄) Euler constraint.
"""
@inline function _solve_lp(H::Matrix{Float64}, C::Vector{Float64},
                             w_bnds::Tuple{Float64,Float64},
                             θ_bnds::Tuple{Float64,Float64},
                             β::Float64,
                             euler_j::Float64, m_j::Float64, m_bar::Float64,
                             maximize_w::Bool, w_ic_lb::Float64=-Inf)
    if m_j < m_bar - 1e-8
        θ_euler = -euler_j / β
        return _lp_1d(H, C, w_bnds, θ_bnds, θ_euler, maximize_w, w_ic_lb)
    else
        θ_lb = -euler_j / β
        return _lp_2d(H, C, w_bnds, θ_bnds, θ_lb, maximize_w, w_ic_lb)
    end
end

# ══════════════════════════════════════════════════════════════════════════════
# Subgradient steps
# ══════════════════════════════════════════════════════════════════════════════

function _solve_subgradient_ce(model::ChangLSModel, H::Matrix{Float64},
                                C::Vector{Float64},
                                w_bnds::Tuple{Float64,Float64},
                                θ_bnds::Tuple{Float64,Float64})
    β = model.β
    N_g = model.N_g
    N_a = n_actions(model)

    z_new = fill(-Inf, 2, N_g)
    C_new = fill(-Inf, N_g)

    for i in 1:N_g
        h_w = H[i, 1]
        maximize_w = h_w >= 0.0
        best_obj = -Inf
        best_w = -Inf
        best_θ = NaN

        for j in 1:N_a
            model.feasible[j] || continue
            u_j = model.u_vec[j]
            θ_j = model.θ_vec[j]
            euler_j = model.euler_vec[j]
            m_j = model.m_grid[mod1(j, model.n_m)]
            isfinite(u_j) || continue

            w_prime, θ_prime, ok = _solve_lp(H, C, w_bnds, θ_bnds, β,
                                               euler_j, m_j, model.m_bar,
                                               maximize_w)
            ok || continue

            w_val = u_j + β * w_prime
            obj = H[i, 1] * w_val + H[i, 2] * θ_j

            if obj > best_obj
                best_obj = obj
                best_w   = w_val
                best_θ   = θ_j
            end
        end

        if isfinite(best_obj)
            z_new[1, i] = best_w
            z_new[2, i] = best_θ
            C_new[i] = best_obj
        else
            C_new[i] = C[i]
        end
    end

    return z_new, C_new
end

function _solve_subgradient_s(model::ChangLSModel, H::Matrix{Float64},
                               C::Vector{Float64},
                               w_bnds::Tuple{Float64,Float64},
                               θ_bnds::Tuple{Float64,Float64},
                               br_z::Float64)
    β = model.β
    N_g = model.N_g
    N_a = n_actions(model)

    z_new = fill(-Inf, 2, N_g)
    C_new = fill(-Inf, N_g)

    for i in 1:N_g
        h_w = H[i, 1]
        maximize_w = h_w >= 0.0
        best_obj = -Inf
        best_w = -Inf
        best_θ = NaN

        for j in 1:N_a
            model.feasible[j] || continue
            u_j = model.u_vec[j]
            θ_j = model.θ_vec[j]
            euler_j = model.euler_vec[j]
            m_j = model.m_grid[mod1(j, model.n_m)]
            isfinite(u_j) || continue

            # Incentive constraint: u_j + β*w' ≥ br_z → w' ≥ (br_z - u_j)/β
            w_ic_lb = isfinite(br_z) ? (br_z - u_j) / β : -Inf

            # Pre-filter: if even best w' can't satisfy IC, skip
            if isfinite(br_z) && u_j + β * w_bnds[2] < br_z - 1e-8
                continue
            end

            w_prime, θ_prime, ok = _solve_lp(H, C, w_bnds, θ_bnds, β,
                                               euler_j, m_j, model.m_bar,
                                               maximize_w, w_ic_lb)
            ok || continue

            w_val = u_j + β * w_prime
            obj = H[i, 1] * w_val + H[i, 2] * θ_j

            if obj > best_obj
                best_obj = obj
                best_w   = w_val
                best_θ   = θ_j
            end
        end

        if isfinite(best_obj)
            z_new[1, i] = best_w
            z_new[2, i] = best_θ
            C_new[i] = best_obj
        else
            C_new[i] = C[i]
        end
    end

    return z_new, C_new
end

# ── Worst SPE (best response value) ─────────────────────────────────────────

function _solve_worst_spe(model::ChangLSModel, H::Matrix{Float64},
                           C_s::Vector{Float64},
                           w_bnds::Tuple{Float64,Float64},
                           θ_bnds::Tuple{Float64,Float64})
    β = model.β
    N_a = n_actions(model)

    p_vec = fill(NaN, N_a)

    for j in 1:N_a
        model.feasible[j] || continue
        u_j = model.u_vec[j]
        euler_j = model.euler_vec[j]
        m_j = model.m_grid[mod1(j, model.n_m)]
        isfinite(u_j) || continue

        # Minimize w' (worst continuation)
        w_prime, _, ok = _solve_lp(H, C_s, w_bnds, θ_bnds, β,
                                    euler_j, m_j, model.m_bar,
                                    false)  # minimize
        if ok
            p_vec[j] = u_j + β * w_prime
        end
    end

    # BR = max_h min_m p(h, m)
    p_mat = reshape(p_vec, model.n_m, model.n_h)
    br = -Inf
    for hi in 1:model.n_h
        col = p_mat[:, hi]
        valid = .!isnan.(col)
        any(valid) || continue
        min_over_m = minimum(col[valid])
        br = max(br, min_over_m)
    end
    return br
end

# ── Utilities ────────────────────────────────────────────────────────────────

function _point_in_set(w::Float64, θ::Float64, H::Matrix{Float64}, C::Vector{Float64})
    for i in axes(H, 1)
        H[i, 1] * w + H[i, 2] * θ > C[i] + 1e-6 && return false
    end
    return true
end

"""
    omega_bounds_ls(result::OHAResult) → (θ_min, θ_max)

Extract the competitive equilibrium θ set Ω from the CE result.
"""
omega_bounds_ls(r::OHAResult) = r.θ_bounds_ce

"""
    sustainable_bounds_ls(result::OHAResult) → (θ_min, θ_max)

Extract the sustainable plan θ bounds from S.
"""
sustainable_bounds_ls(r::OHAResult) = r.θ_bounds_s
