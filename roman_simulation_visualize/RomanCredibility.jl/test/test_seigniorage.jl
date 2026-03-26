@testset "Seigniorage" begin
    # Laffer curve basic properties
    @test laffer(0.5, 1.0) ≈ 0.25
    @test laffer(0.0, 1.0) ≈ 0.0
    @test laffer(1.0, 1.0) ≈ 0.0
    @test laffer(0.5, 2.0) ≈ 0.50

    # Laffer is symmetric around h=0.5
    @test laffer(0.3, 1.0) ≈ laffer(0.7, 1.0)
    @test laffer(0.1, 1.0) ≈ laffer(0.9, 1.0)

    # Laffer maximum at h=0.5
    for h in 0.0:0.01:1.0
        @test laffer(h, 1.0) ≤ laffer(0.5, 1.0) + 1e-10
    end

    # Out of bounds returns 0
    @test laffer(-0.1, 1.0) == 0.0
    @test laffer(1.1, 1.0) == 0.0

    # Fiscal threshold
    @test fiscal_threshold(0.25, 1.0) ≈ 0.5
    @test fiscal_threshold(0.0, 1.0) ≈ 0.25
    @test fiscal_threshold(0.25, 2.0) ≈ 0.75

    # h_bounds: feasible case
    result = h_bounds(0.35, 0.25, 1.0)
    @test result !== nothing
    hmin, hmax = result
    @test 0.0 < hmin < 0.5
    @test 0.5 < hmax < 1.0
    @test laffer(hmin, 1.0) ≈ 0.35 - 0.25 atol=1e-10
    @test laffer(hmax, 1.0) ≈ 0.35 - 0.25 atol=1e-10

    # h_bounds: no seigniorage needed (g ≤ τ_max)
    result2 = h_bounds(0.20, 0.25, 1.0)
    @test result2 == (0.0, 0.0)

    # h_bounds: infeasible (g > g*)
    @test h_bounds(0.6, 0.25, 1.0) === nothing

    # h_bounds: exactly at g*
    result3 = h_bounds(0.5, 0.25, 1.0)
    @test result3 !== nothing
    @test result3[1] ≈ 0.5 atol=1e-10
    @test result3[2] ≈ 0.5 atol=1e-10

    # Laffer curve points
    pts = laffer_curve_points(1.0; n=100)
    @test length(pts) == 100
    @test pts[1][1] ≈ 0.0
    @test pts[end][1] ≈ 1.0

    # Regime classification
    @test regime_from_g(0.20, 0.25, 1.0) == :stable
    @test regime_from_g(0.40, 0.25, 1.0) == :erosion
    @test regime_from_g(0.48, 0.25, 1.0) == :collapse
    @test regime_from_g(0.60, 0.25, 1.0) == :infeasible
end
