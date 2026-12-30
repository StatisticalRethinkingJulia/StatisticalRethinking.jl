# Sampling with DynamicHMC.jl, loaded with `using DynamicHMC`.

module DynamicHMCExt

using StatisticalRethinking
using StatisticalRethinking: flat_names, flat_values, unflatten, summary_df
import StatisticalRethinking: posterior_df, pointwise_loglik, dhmc_sample, draws_array,
    dhmc_summary, tree_summary, dhmc_quap, transformation, OrderedVector
using DynamicHMC, LogDensityProblems, TransformVariables, TransformedLogDensities
using LogDensityProblemsAD: ADgradient
import ForwardDiff
import ReverseDiff
import Optim

include("sampling.jl")
include("results.jl")
include("quap.jl")
include("ordered.jl")

transformation(m::Regression) =
    as(NamedTuple{(:a, keys(m.x)..., :sigma)}((asℝ, map(_ -> asℝ, values(m.x))..., asℝ₊)))

end # module
