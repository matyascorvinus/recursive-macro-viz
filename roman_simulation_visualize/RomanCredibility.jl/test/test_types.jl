@testset "Core Types" begin
    # ChangFiatModel construction
    model = ChangFiatModel(β=0.92, g=0.35, θ_min=0.0, θ_max=5.0, n_θ=200)
    @test model.β == 0.92
    @test model.g == 0.35
    @test length(model.θ_grid) == 200
    @test model.θ_grid[1] ≈ 0.0
    @test model.θ_grid[end] ≈ 5.0

    # Default construction
    model_default = ChangFiatModel()
    @test model_default.β == 0.92
    @test model_default.n_θ == 200

    # OmegaSet construction — starts as full set
    Ω = OmegaSet(model.θ_grid)
    @test all(Ω.membership)
    @test Ω.iteration == 0
    @test count(Ω) == 200

    # OmegaSet with explicit membership
    mem = falses(200)
    mem[50:150] .= true
    Ω2 = OmegaSet(model.θ_grid, mem, 5)
    @test count(Ω2) == 101
    @test Ω2.iteration == 5
    @test omega_is_connected(Ω2)

    # Disconnected set
    mem3 = falses(200)
    mem3[10:20] .= true
    mem3[180:190] .= true
    Ω3 = OmegaSet(model.θ_grid, mem3, 1)
    @test !omega_is_connected(Ω3)

    # θ_in_omega
    @test θ_in_omega(model.θ_grid[100], Ω)
    @test !θ_in_omega(model.θ_grid[1], Ω3)

    # omega_bounds
    lo, hi = omega_bounds(Ω2)
    @test lo ≈ model.θ_grid[50]
    @test hi ≈ model.θ_grid[150]

    # CommodityMoneyModel wraps base
    cm = CommodityMoneyModel(model, h_floor=0.02, δ_trade=0.01)
    @test cm.base === model
    @test cm.h_floor == 0.02
    @test cm.δ_trade == 0.01
    @test cm.β == 0.92  # forwarded accessor

    # CalibrationParams
    params = CalibrationParams("test", 0.9, 0.3, 0.25, 1.0, 0.02, 0.0, 0.0, 0.0)
    @test params.name == "test"
    @test params.β == 0.9

    # RomanDataPoint
    dp = RomanDataPoint("Augustus", -27, 97.0, 3.9, :den, :stable, "Walker")
    @test dp.label == "Augustus"
    @test dp.year == -27

    # Household primitives
    @test u_chang(1.0) ≈ 0.0
    @test u_chang(ℯ) ≈ 1.0
    @test u_prime(2.0) ≈ 0.5
    @test v_chang(1.0) ≈ 0.0
    @test f_chang(0.3) ≈ 0.7
end
