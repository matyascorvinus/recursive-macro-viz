@testset "D(Ω) Operator" begin
    model = ChangFiatModel(β=0.92, g=0.35, n_θ=100)

    # Initialize: full grid
    Ω_full = initialize_omega(model)
    @test count(Ω_full) == 100
    @test Ω_full.iteration == 0

    # Competitive equilibrium: search for a feasible (θ, h) pair
    # and verify budget constraint, continuation, and welfare
    found_feasible = false
    m_good = 0.0; x_good = 0.0; h_good = 0.0; θ_good = 0.0
    for θ_try in [0.5, 1.0, 1.5, 2.0], h_try in [0.3, 0.5, 0.7]
        m_t, x_t, feas_t = competitive_equilibrium(θ_try, h_try, model)
        if feas_t && 0 < x_t < 0.99 && m_t > 0.01
            m_good, x_good, h_good, θ_good = m_t, x_t, h_try, θ_try
            found_feasible = true
            break
        end
    end
    @test found_feasible

    # Budget constraint: g ≈ x + m(1-h)
    @test model.g ≈ x_good + m_good * (1.0 - h_good) atol=1e-8

    # Continuation theta
    θ_next = continuation_theta(m_good, x_good, h_good, model)
    @test isfinite(θ_next)
    @test θ_next > 0

    # One-period welfare
    w = one_period_welfare(m_good, x_good)
    @test isfinite(w)

    # Single D(Ω) step: should shrink the set
    Ω_1 = domega_step(Ω_full, model)
    @test count(Ω_1) ≤ count(Ω_full)
    @test Ω_1.iteration == 1

    # Monotonicity: further steps should not increase
    Ω_2 = domega_step(Ω_1, model)
    @test count(Ω_2) ≤ count(Ω_1)

    # Full computation (small grid for speed)
    small_model = ChangFiatModel(β=0.92, g=0.35, θ_min=0.1, θ_max=3.0, n_θ=50)
    Ω_star = compute_omega(small_model; verbose=false)
    @test Ω_star.iteration > 0
    @test Ω_star.iteration < 200  # should converge

    # Fixed point: D(Ω*) = Ω*
    Ω_check = domega_step(Ω_star, small_model)
    @test convergence_check(Ω_star, Ω_check)

    # Non-empty result for feasible parameters
    @test count(Ω_star) > 0

    # High g should produce smaller Ω
    high_g_model = ChangFiatModel(β=0.92, g=0.45, θ_min=0.1, θ_max=3.0, n_θ=50)
    Ω_high = compute_omega(high_g_model; verbose=false)
    @test count(Ω_high) ≤ count(Ω_star)
end
