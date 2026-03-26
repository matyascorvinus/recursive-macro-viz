@testset "Calibration" begin
    # Augustan baseline
    params = augustan_baseline()
    @test 0.9 < params.β < 1.0
    @test params.g > 0
    @test params.τ_max > 0
    @test params.M > 0
    @test params.plague_shock == 0.0
    @test params.crisis_shock == 0.0

    # Crisis parameters
    crisis = crisis_parameters()
    @test crisis.g > params.g          # crisis has higher fiscal pressure
    @test crisis.β < params.β          # contested succession → lower β
    @test crisis.δ_trade > params.δ_trade  # silver drain

    # Diocletian reform
    dio = diocletian_reform()
    @test dio.β > crisis.β             # tetrarchy more stable than crisis
    @test dio.g < crisis.g             # reduced spending
    @test dio.τ_max > params.τ_max     # tax reform increased capacity

    # Fiscal pressure path
    g_path = fiscal_pressure_path(-27, 305)
    @test length(g_path) == 333  # -27 to 305 inclusive
    @test g_path[1].year == -27
    @test g_path[end].year == 305
    @test g_path[1].g < g_path[end].g  # fiscal pressure rises

    # Fiscal pressure rises with plague and crisis
    g_at_100 = g_path[128].g   # ~100 CE
    g_at_250 = g_path[278].g   # ~250 CE
    @test g_at_250 > g_at_100

    # Regime classification
    @test g_path[1].regime == :stable
    @test g_path[200].regime == :erosion  # ~173 CE
    @test g_path[280].regime in [:erosion, :collapse]  # ~253 CE

    # Dynasty discount factors
    dynasties = dynasty_discount_factors()
    @test length(dynasties) >= 6
    @test dynasties[1].name == "Julio-Claudian"
    @test dynasties[1].β > dynasties[end-1].β  # Julio-Claudian more stable than crisis
end
