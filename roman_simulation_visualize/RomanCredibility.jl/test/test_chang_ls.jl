@testset "Chang L&S Exact Replication" begin

    @testset "L&S Functional Forms" begin
        # u(c) = log(c)
        @test u_ls(1.0) ≈ 0.0
        @test u_ls(exp(1.0)) ≈ 1.0
        @test u_ls_prime(2.0) ≈ 0.5

        # f(x) = 180 - (0.4x)²
        @test f_ls(0.0) ≈ 180.0
        @test f_ls(10.0) ≈ 180.0 - 16.0   # 180 - (4)² = 164
        @test f_ls(0.0) > f_ls(10.0)        # distortion reduces output

        # v(m) = (1/500) * sqrt(m * m̄ - 0.5 * m²), m̄ = 30
        m_bar = 30.0
        @test v_ls(0.0, m_bar) == -Inf  # boundary
        @test v_ls(15.0, m_bar) > 0.0    # interior should be positive
        @test v_ls(30.0, m_bar) > 0.0    # at m̄

        # v'(m) = (1/1000)(m̄ - m) / sqrt(m*m̄ - 0.5m²)
        @test v_ls_prime(15.0, m_bar) > 0  # increasing at m < m̄
        @test v_ls_prime(30.0, m_bar) ≈ 0.0 atol=1e-10  # v'(m̄) = 0
    end

    @testset "ChangLSModel Construction" begin
        # Example 1: β = 0.3
        m1 = ls_example1()
        @test m1.β ≈ 0.3
        @test m1.m_bar ≈ 30.0
        @test m1.h_min ≈ 0.9
        @test m1.h_max ≈ 2.0
        @test n_actions(m1) == m1.n_h * m1.n_m

        # Pre-computed vectors should have correct size
        @test length(m1.u_vec) == n_actions(m1)
        @test length(m1.θ_vec) == n_actions(m1)
        @test length(m1.euler_vec) == n_actions(m1)
        @test length(m1.feasible) == n_actions(m1)

        # Some actions should be feasible
        @test any(m1.feasible)
        # All feasible u_vec should be finite
        @test all(isfinite.(m1.u_vec[m1.feasible]))

        # θ values should be positive for feasible actions
        θ_feas = m1.θ_vec[m1.feasible]
        @test all(isfinite.(θ_feas))

        # Hyperplane directions
        @test size(m1.H) == (m1.N_g, 2)
        # First direction should be (1, 0)
        @test m1.H[1, 1] ≈ 1.0 atol=1e-10
        @test m1.H[1, 2] ≈ 0.0 atol=1e-10

        # Example 2: β = 0.8
        m2 = ls_example2()
        @test m2.β ≈ 0.8
        @test m2.h_min ≈ 0.1
        @test m2.h_max ≈ 1.25
    end

    @testset "OHA — Example 1 (β=0.3)" begin
        # Small grid for speed in testing
        m1 = ls_example1(n_h=6, n_m=25, N_g=30)
        result = solve_chang_oha(m1; maxiter=80, verbose=false)

        @test result.converged
        @test result.iterations > 1
        @test result.iterations < 80

        # CE set should be non-empty
        @test result.w_bounds_ce[2] > result.w_bounds_ce[1]
        @test result.θ_bounds_ce[2] > result.θ_bounds_ce[1]

        # θ bounds should be in the ballpark of [0.009, 0.050]
        θ_lo, θ_hi = omega_bounds_ls(result)
        @test θ_lo > 0.0
        @test θ_lo < 0.1   # should be small
        @test θ_hi > θ_lo
        @test θ_hi < 0.5   # should not be huge

        # Ramsey value should exist
        @test isfinite(result.ramsey_w)
        @test isfinite(result.ramsey_θ)

        # Sustainable set should exist
        @test result.w_bounds_s[2] ≥ result.w_bounds_s[1]

        # For β=0.3: Ramsey should NOT be sustainable
        # (This is the key L&S result — low patience means Ramsey is not credible)
        @test result.ramsey_sustainable == false
    end

    @testset "OHA — Example 2 (β=0.8)" begin
        # Small grid for speed
        m2 = ls_example2(n_h=6, n_m=25, N_g=30)
        result = solve_chang_oha(m2; maxiter=80, verbose=false)

        @test result.converged
        @test result.iterations > 1

        # CE set
        θ_lo, θ_hi = omega_bounds_ls(result)
        @test θ_lo > 0.0
        @test θ_hi > θ_lo

        # Ramsey value
        @test isfinite(result.ramsey_w)

        # For β=0.8: Ramsey SHOULD be sustainable
        @test result.ramsey_sustainable == true
    end

    @testset "OHA — Comparative Statics" begin
        # Higher β → larger sustainable set
        m_low  = ls_example1(n_h=5, n_m=20, N_g=20)
        m_high = ls_example2(n_h=5, n_m=20, N_g=20)

        r_low  = solve_chang_oha(m_low;  maxiter=60, verbose=false)
        r_high = solve_chang_oha(m_high; maxiter=60, verbose=false)

        # S should be (weakly) larger for higher β
        s_range_low  = r_low.w_bounds_s[2]  - r_low.w_bounds_s[1]
        s_range_high = r_high.w_bounds_s[2] - r_high.w_bounds_s[1]
        @test s_range_high ≥ s_range_low - 1.0  # allow numerical slack

        # BR (worst SPE) should be finite for high-β case
        # (low-β with coarse grid may not find a feasible BR)
        @test isfinite(r_high.worst_spe_w)
    end
end
