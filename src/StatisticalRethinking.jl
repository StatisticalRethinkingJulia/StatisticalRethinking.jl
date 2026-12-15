"""
    StatisticalRethinking

The datasets and the functions shared by the three Statistical Rethinking
(2nd edition) notebook projects: StatisticalRethinkingCmdStanPluto,
StatisticalRethinkingDHMCPluto and StatisticalRethinkingTuringPluto.

Each project loads its support package (StatisticalRethinkingCmdStanPlutoSupport,
StatisticalRethinkingDHMCPlutoSupport or StatisticalRethinkingTuringPlutoSupport),
which re-exports this package and adds the code for its sampler.

Plotting, causal-graph and CmdStan.jl functions live in package extensions and
become available once Makie/CairoMakie, CausalInference and MetaGraphs,
GraphViz or CmdStan is loaded.
"""
module StatisticalRethinking

using Reexport

@reexport using CSV, DataFrames, Distributions
@reexport using StatsBase, Statistics, Random, LinearAlgebra
@reexport using NamedArrays, KernelDensity, LaTeXStrings, Graphs

using PSIS: PSIS
using StatsFuns: logistic, logsumexp, log1pexp, softmax, logaddexp, log1mexp
using SpecialFunctions: loggamma, logabsbinomial
using CategoricalArrays: CategoricalArrays
using DocStringExtensions: SIGNATURES

"""
Default figure size used by the plotting functions and the notebooks.
"""
default_figure_resolution = (1100, 600)

"""
    sr_datadir(parts...)

Path to a dataset shipped with StatisticalRethinking.

### Example
```julia
df = CSV.read(sr_datadir("Howell1.csv"), DataFrame)
```
"""
sr_datadir(parts...) = normpath(joinpath(@__DIR__, "..", "data", parts...))

# Generic functions the support packages and the CmdStan extension add methods to
include("interface.jl")

# General helpers
include("general/hpdi.jl")
include("general/PI.jl")
include("general/link.jl")
include("general/estimparam.jl")
include("general/meanlowerupper.jl")
include("general/simulate.jl")
include("general/logprob.jl")
include("general/model_summary.jl")
include("general/summary_value.jl")
include("general/scale.jl")
include("general/compare_posteriors.jl")

# Chapter 6, 7 and later helpers
include("rethinking/sim_happiness.jl")
include("rethinking/create_observation_matrix.jl")
include("rethinking/sim_train_test.jl")
include("rethinking/lppd.jl")
include("rethinking/psis.jl")
include("rethinking/sample_dataframe.jl")
include("rethinking/compare_models.jl")
include("rethinking/lpmf.jl")

include("notebook/layout.jl")

# Internal utilities for the plotting extension
include("utilities/bin_vector.jl")
include("utilities/rank_vector.jl")

# Function stubs and types filled in by the package extensions
include("plotting/stubs.jl")
include("causal/dag_types.jl")
include("causal/dag.jl")
include("causal/stubs.jl")

function __init__()
    Base.Experimental.register_error_hint(cmdstan_error_hint, MethodError)
end

export
    default_figure_resolution,
    sr_datadir,
    logistic,
    logsumexp,
    log1pexp,
    softmax,
    logaddexp,
    log1mexp,
    summary_value,
    notebook_layout,
    binomial_logit_lpmf,
    poisson_log_lpmf,
    categorical_logit_lpmf,
    neg_binomial_2_log_lpmf,
    ordered_logistic_lpmf

end # module
