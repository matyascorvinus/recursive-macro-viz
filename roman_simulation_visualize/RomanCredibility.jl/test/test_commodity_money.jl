@testset "Commodity Money" begin
    base = ChangFiatModel(β=0.92, g=0.35, θ_min=0.1, θ_max=3.0, n_θ=50)

    # Melt constraint
    @test melt_constraint(0.05, 0.02)    # h=5% ≥ floor=2%
    @test !melt_constraint(0.01, 0.02)   # h=1% < floor=2%
    @test melt_constraint(0.02, 0.02)    # exact boundary

    # Gresham substitution
    @test gresham_substitution(1.0, 1.0, 0.5) ≈ 1.0     # no debasement → no substitution
    @test gresham_substitution(1.0, 0.0, 0.5) < 1.0     # full debasement → substitution
    @test gresham_substitution(1.0, 0.5, 0.5) < 1.0     # partial debasement
    @test gresham_substitution(1.0, 0.5, 0.0) ≈ 1.0     # zero gresham rate

    # CommodityMoneyModel: should produce smaller Ω than fiat
    Ω_fiat = compute_omega(base; verbose=false)

    cm = CommodityMoneyModel(base, h_floor=0.05, δ_trade=0.0, gresham_rate=0.5)
    Ω_cm = compute_omega(cm; verbose=false)

    # Commodity money Ω should be (weakly) smaller
    @test count(Ω_cm) ≤ count(Ω_fiat)

    # With melt floor = 0 and no Gresham, should recover fiat result
    cm_trivial = CommodityMoneyModel(base, h_floor=0.0, δ_trade=0.0, gresham_rate=0.0)
    Ω_trivial = compute_omega(cm_trivial; verbose=false)
    # Should be close to (but not necessarily identical to) fiat — numerical differences possible
    @test abs(count(Ω_trivial) - count(Ω_fiat)) ≤ 5  # within 5 grid points
end
