# ── Chang (1998) Exact L&S Parameterization ──────────────────────────────────
#
# Faithful replication of Ljungqvist & Sargent (2018) Chapter 25.
# Parameterization matches QuantEcon's changecon.py and L&S Figures 25.6.1/25.6.2.
#
# u(c) = log(c)
# v(m) = (1/500) * sqrt(m * m̄ - 0.5 * m²)
# f(x) = 180 - (0.4x)²
# m̄ = 30

"""
    ChangLSModel

L&S Chapter 25 exact parameterization of Chang's (1998) monetary model.
"""
struct ChangLSModel
    β::Float64
    m_bar::Float64      # upper bound on real balances
    h_min::Float64      # lower bound on inverse money growth (π)
    h_max::Float64      # upper bound on inverse money growth (π̄)
    n_h::Int            # grid points for h
    n_m::Int            # grid points for m
    N_g::Int            # number of subgradient directions
    tol::Float64        # convergence tolerance

    # Pre-computed grids
    h_grid::Vector{Float64}
    m_grid::Vector{Float64}

    # Pre-computed action-space vectors (n_h * n_m each)
    x_vec::Vector{Float64}      # tax distortion: x = m(h-1)
    u_vec::Vector{Float64}      # one-period utility: u(f(x)) + v(m)
    θ_vec::Vector{Float64}      # promised theta: u'(f(x))·(m+x)
    euler_vec::Vector{Float64}  # Euler RHS: -m·[u'(f(x)) - v'(m)]
    f_vec::Vector{Float64}      # output: f(x)
    feasible::BitVector         # f(x) > 0

    # Hyperplane directions (2 × N_g)
    H::Matrix{Float64}
end

# ── L&S Functional Forms ─────────────────────────────────────────────────────

"u(c) = log(c)"
u_ls(c::Float64) = c > 0.0 ? log(c) : -Inf

"u'(c) = 1/c"
u_ls_prime(c::Float64) = c > 0.0 ? 1.0 / c : Inf

"f(x) = 180 - (0.4x)² — output as function of tax distortion"
f_ls(x::Float64) = 180.0 - (0.4 * x)^2

"v(m) = (1/500) * sqrt(m * m̄ - 0.5 * m²)"
function v_ls(m::Float64, m_bar::Float64)
    arg = m * m_bar - 0.5 * m^2
    arg > 0.0 ? (1.0 / 500.0) * sqrt(arg) : -Inf
end

"v'(m) = (1/1000) * (m̄ - m) / sqrt(m * m̄ - 0.5 * m²)"
function v_ls_prime(m::Float64, m_bar::Float64)
    arg = m * m_bar - 0.5 * m^2
    arg > 0.0 ? (1.0 / 1000.0) * (m_bar - m) / sqrt(arg) : Inf
end

"""
    ChangLSModel(; β, m_bar, h_min, h_max, n_h, n_m, N_g, tol)

Construct a Chang model with L&S parameterization and pre-compute action grids.

Default parameterization: β=0.3, h ∈ [0.9, 2.0], m̄=30 (L&S Figure 25.6.1).
"""
function ChangLSModel(; β::Float64=0.3,
                        m_bar::Float64=30.0,
                        h_min::Float64=0.9,
                        h_max::Float64=2.0,
                        n_h::Int=8,
                        n_m::Int=35,
                        N_g::Int=50,
                        tol::Float64=1e-5)

    h_grid = range(h_min, h_max, length=n_h) |> collect
    m_grid = range(1e-8, m_bar, length=n_m) |> collect

    N_a = n_h * n_m  # total actions

    x_vec     = zeros(N_a)
    u_vec     = zeros(N_a)
    θ_vec     = zeros(N_a)
    euler_vec = zeros(N_a)
    f_vec     = zeros(N_a)
    feasible  = trues(N_a)

    idx = 0
    for h in h_grid
        for m in m_grid
            idx += 1
            x = m * (h - 1.0)
            fx = f_ls(x)
            f_vec[idx] = fx

            if fx ≤ 0.0
                feasible[idx] = false
                x_vec[idx] = x
                u_vec[idx] = -Inf
                θ_vec[idx] = NaN
                euler_vec[idx] = NaN
                continue
            end

            c = fx
            u_c = u_ls(c)
            v_m = v_ls(m, m_bar)
            u_prime_c = u_ls_prime(c)
            v_prime_m = v_ls_prime(m, m_bar)

            x_vec[idx]     = x
            u_vec[idx]     = u_c + v_m
            θ_vec[idx]     = u_prime_c * (m + x)
            euler_vec[idx] = -m * (u_prime_c - v_prime_m)
            # euler_vec > 0 when u' > v' (i.e., money is scarce)
        end
    end

    # Hyperplane directions: uniform on unit circle
    H = zeros(N_g, 2)
    for i in 1:N_g
        angle = 2π * (i - 1) / N_g
        H[i, 1] = cos(angle)
        H[i, 2] = sin(angle)
    end

    ChangLSModel(β, m_bar, h_min, h_max, n_h, n_m, N_g, tol,
                  h_grid, m_grid,
                  x_vec, u_vec, θ_vec, euler_vec, f_vec, feasible,
                  H)
end

"Number of actions in the grid"
n_actions(model::ChangLSModel) = model.n_h * model.n_m

"Get (h_index, m_index) from flat action index j"
function action_indices(model::ChangLSModel, j::Int)
    mi = mod1(j, model.n_m)
    hi = div(j - 1, model.n_m) + 1
    return (hi, mi)
end

"""
    ls_example1() → ChangLSModel

L&S Figure 25.6.1: β=0.3, h ∈ [0.9, 2.0], m̄=30.
Low patience — Ramsey plan is NOT sustainable.
"""
ls_example1(; n_h=8, n_m=35, N_g=50) =
    ChangLSModel(β=0.3, m_bar=30.0, h_min=0.9, h_max=2.0,
                  n_h=n_h, n_m=n_m, N_g=N_g)

"""
    ls_example2() → ChangLSModel

L&S Figure 25.6.2: β=0.8, h ∈ [0.1, 1.25], m̄=30.
High patience — Ramsey plan IS sustainable.
"""
ls_example2(; n_h=8, n_m=35, N_g=50) =
    ChangLSModel(β=0.8, m_bar=30.0, h_min=0.1, h_max=1.25,
                  n_h=n_h, n_m=n_m, N_g=N_g)
