using StatisticalRethinking
using CmdStan     # loads the CmdStanExt extension; running Stan needs ENV["CMDSTAN"]
using Test

@testset "StatisticalRethinking" begin
    include(joinpath(@__DIR__, "test_general.jl"))
    include(joinpath(@__DIR__, "test_rethinking.jl"))
    include(joinpath(@__DIR__, "test_shared.jl"))
    include(joinpath(@__DIR__, "test_makie.jl"))
    include(joinpath(@__DIR__, "test_PC_and_FCI.jl"))
    include(joinpath(@__DIR__, "test_dag.jl"))
    include(joinpath(@__DIR__, "test_cmdstan.jl"))
end
