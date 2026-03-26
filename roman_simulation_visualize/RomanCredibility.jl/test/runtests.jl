using Test
using RomanCredibility

@testset "RomanCredibility.jl" begin
    include("test_types.jl")
    include("test_utils.jl")
    include("test_seigniorage.jl")
    include("test_data.jl")
    include("test_domega.jl")
    include("test_bw_operator.jl")
    include("test_calibration.jl")
    include("test_chang_replication.jl")
    include("test_commodity_money.jl")
    include("test_chang_ls.jl")
end
