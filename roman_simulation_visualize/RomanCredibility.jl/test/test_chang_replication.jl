@testset "Chang (1998) Replication" begin
    # Build Chang's model
    model = chang_1998_model()
    @test model.β == 0.92
    @test model.g == 0.35

    # Compute sustainable set
    Ω = compute_omega(model; verbose=false)
    @test Ω.iteration > 0
    @test Ω.iteration < 200

    # Ω should be non-empty for these parameters
    @test count(Ω) > 0

    # Ω should be a connected interval
    @test omega_is_connected(Ω)

    # Boundaries should be positive
    θ_lo, θ_hi = omega_bounds(Ω)
    @test θ_lo > 0
    @test θ_hi > θ_lo

    # Ramsey equilibrium
    ramsey = compute_ramsey(model)
    @test isfinite(ramsey.value)
    @test 0 < ramsey.h < 1

    # Full replication table
    results = replicate_chang_table1(verbose=false)
    @test results.iterations > 0
    @test results.iterations < 200
    @test count(results.omega) > 0
    @test results.θ_lo > 0
    @test results.θ_hi > results.θ_lo
    @test isfinite(results.ramsey.value)
end
