@testset "Utilities" begin
    # linspace_grid
    grid = linspace_grid(0.0, 5.0, 100)
    @test length(grid) == 100
    @test grid[1] ≈ 0.0
    @test grid[end] ≈ 5.0
    @test grid[2] - grid[1] ≈ grid[3] - grid[2]  # uniform spacing

    # convergence_check
    Ω1 = OmegaSet(grid)
    Ω2 = OmegaSet(grid)
    @test convergence_check(Ω1, Ω2)

    Ω3 = OmegaSet(grid, falses(100), 1)
    @test !convergence_check(Ω1, Ω3)

    # omega_hausdorff
    @test omega_hausdorff(Ω1, Ω2) == 0
    @test omega_hausdorff(Ω1, Ω3) == 100

    # omega_size
    @test omega_size(Ω1) ≈ 1.0
    @test omega_size(Ω3) ≈ 0.0

    # save/load roundtrip
    tmpfile = tempname() * ".json"
    try
        test_data = Dict("a" => 1, "b" => [1.0, 2.0, 3.0])
        save_results(tmpfile, test_data)
        loaded = load_results(tmpfile)
        @test loaded["a"] == 1
        @test loaded["b"] == [1.0, 2.0, 3.0]
    finally
        isfile(tmpfile) && rm(tmpfile)
    end

    # save/load OmegaSet roundtrip
    tmpfile2 = tempname() * ".json"
    try
        mem = trues(100)
        mem[1:20] .= false
        Ω_save = OmegaSet(grid, mem, 7)
        save_omega(tmpfile2, Ω_save)
        Ω_load = load_omega(tmpfile2)
        @test Ω_load.membership == Ω_save.membership
        @test Ω_load.iteration == 7
        @test length(Ω_load.θ_grid) == 100
    finally
        isfile(tmpfile2) && rm(tmpfile2)
    end
end
