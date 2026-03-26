@testset "B(W) APS Operator" begin
    model = ChangFiatModel(β=0.92, g=0.35)

    # Compute SPE values
    spe = compute_spe_values(model; verbose=false)
    @test spe.v_min < spe.v_max
    @test isfinite(spe.v_min)
    @test isfinite(spe.v_max)
    @test spe.iteration > 0

    # Ramsey value
    ramsey = compute_ramsey(model)
    @test isfinite(ramsey.value)
    @test 0 < ramsey.h < 1
    @test ramsey.m > 0
    @test 0 < ramsey.x < 1

    # Ramsey should be the upper bound
    @test spe.v_max ≈ ramsey.value atol=1e-2

    # Nash value
    nash = compute_nash(model)
    @test isfinite(nash.value)
    @test nash.value < ramsey.value  # Nash is worse

    # Steady-state CE
    m, x, feas = competitive_equilibrium_steady(0.3, model)
    @test feas
    @test m > 0
    @test 0 < x < 1

    # Budget constraint holds in steady state
    @test model.g ≈ x + m * (1.0 - 0.3) atol=0.01

    # Nash CE
    m_n, x_n, feas_n = competitive_equilibrium_nash(0.5, model)
    @test feas_n
    @test m_n > 0
end
