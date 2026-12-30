# Sampling with Turing.jl, loaded with `using Turing, MCMCChains`.

module TuringExt

using StatisticalRethinking
using StatisticalRethinking: flat_names, flat_values, unflatten, summary_df
import StatisticalRethinking: posterior_df, pointwise_loglik, turing_sample, draws_array,
    turing_summary, sampler_summary, turing_elapsed, turing_quap, turing_model
using Turing
using Turing: DynamicPPL
using MCMCChains: Chains, replacenames
import ForwardDiff
import ReverseDiff      # for `AutoReverseDiff`

include("sampling.jl")
include("results.jl")
include("quap.jl")
include("regression.jl")

end # module
