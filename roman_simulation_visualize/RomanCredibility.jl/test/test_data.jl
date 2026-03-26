@testset "Roman Data" begin
    # Debasement data
    deb = roman_debasement_data()
    @test length(deb) >= 21
    @test deb[1].label == "Augustus"
    @test deb[1].year == -27
    @test deb[1].fineness ≈ 97.0
    @test deb[1].regime == :stable
    @test deb[end].label == "Diocl. (arg.)"
    @test deb[end].fineness ≈ 95.0
    @test deb[end].regime == :recommit

    # Monotonic decline (overall trend, not strict)
    @test deb[1].fineness > deb[end-1].fineness  # Augustus > Diocl. radiate

    # Regime grouping
    by_regime = debasement_by_regime(deb)
    @test haskey(by_regime, :stable)
    @test haskey(by_regime, :collapse)
    @test length(by_regime[:stable]) >= 7
    @test length(by_regime[:collapse]) >= 8

    # Timeseries extraction
    years, fineness = fineness_timeseries(deb)
    @test length(years) == length(fineness)
    @test years[1] == -27
    @test fineness[1] ≈ 97.0

    # Military costs
    mil = military_costs()
    @test length(mil) >= 4
    @test mil[1].year == 14
    @test mil[1].army_pct > 0.5  # army was majority of budget
    @test mil[end].army_pct > mil[1].army_pct  # military share grew

    # Dynasty metadata
    dyn = dynasty_metadata()
    @test haskey(dyn, :julio_claudian)
    @test haskey(dyn, :crisis)
    @test dyn[:julio_claudian].β_proxy > dyn[:crisis].β_proxy

    # Emperor list
    emps = emperor_list()
    @test length(emps) >= 10
    @test emps[1].name == "Augustus"

    # Regime periods
    periods = regime_periods()
    @test length(periods) == 4
    @test periods[1].regime == :stable
end
