"""
    StatisticalRethinking

The datasets and the functions shared by the three Statistical Rethinking
(2nd edition) notebook projects: StatisticalRethinkingCmdStanPluto,
StatisticalRethinkingDHMCPluto and StatisticalRethinkingTuringPluto.

It holds the datasets (`sr_datadir`) and the functions that only these notebooks use
(`compare_models`, `sim_happiness`, `plot_model_coef`, the causal graphs, …). It also exports
the functions of StatBookSuiteTools.jl, which the notebooks share with those of other books
(`posterior_df`, `model_summary`, `link`, `lppd`, `psisloo`, …). The code for each sampler, the
plotting functions and the functions for causal graphs load with these packages:

* `using CmdStan`: `posterior_df`, `fit_summary`, `distr` and `loglik` for CmdStan.jl results,
  `compare_with_stan`, `cmdstan_info`;
* `using DynamicHMC`: `dhmc_sample`, `dhmc_quap` and the functions for their results;
* `using Turing, MCMCChains`: `turing_sample`, `turing_quap` and the functions for their results;
* `using Makie` or `using CairoMakie`: the plotting functions;
* `using CausalInference, MetaGraphs` and `using GraphViz, CairoMakie`: causal graphs.
"""
module StatisticalRethinking

using Reexport

@reexport using CSV, DataFrames, Distributions
@reexport using StatsBase, Statistics, Random, LinearAlgebra
@reexport using NamedArrays, KernelDensity, LaTeXStrings, Graphs

# The functions that the notebooks of several book suites share
using StatBookSuiteTools
using StatBookSuiteTools: _getellipsepoints
using DocStringExtensions: SIGNATURES

"""
    sr_datadir(parts...)

Path to a dataset shipped with StatisticalRethinking.

### Example
```julia
df = CSV.read(sr_datadir("Howell1.csv"), DataFrame)
```
"""
sr_datadir(parts...) = normpath(joinpath(@__DIR__, "..", "data", parts...))

# General helpers
include("general/PI.jl")
include("general/estimparam.jl")
include("general/meanlowerupper.jl")
include("general/logprob.jl")

# Chapter 6, 7 and later helpers
include("rethinking/sim_happiness.jl")
include("rethinking/create_observation_matrix.jl")
include("rethinking/sim_train_test.jl")
include("rethinking/compare_models.jl")

# Function stubs and types filled in by the package extensions
include("plotting/stubs.jl")
include("causal/dag_types.jl")
include("causal/dag.jl")
include("causal/stubs.jl")

# The functions of StatBookSuiteTools.jl that the notebooks use
export
    # draws and summaries
    posterior_df,
    fit_summary,
    distr,
    model_summary,
    summary_value,
    compare_posteriors,
    hpdi,
    link,
    simulate,
    scale_df_cols!,
    # samplers
    compare_with_stan,
    cmdstan_info,
    DHMCResult,
    dhmc_sample,
    draws_array,
    dhmc_summary,
    tree_summary,
    dhmc_elapsed,
    OrderedVector,
    DHMCQuap,
    dhmc_quap,
    turing_sample,
    turing_summary,
    sampler_summary,
    turing_elapsed,
    TuringQuap,
    turing_quap,
    Regression,
    transformation,
    turing_model,
    # log probabilities and model comparison
    logistic,
    logsumexp,
    log1pexp,
    softmax,
    logaddexp,
    log1mexp,
    binomial_logit_lpmf,
    poisson_log_lpmf,
    categorical_logit_lpmf,
    neg_binomial_2_log_lpmf,
    ordered_logistic_lpmf,
    loglik,
    pointwise_loglik,
    lppd,
    psisloo,
    pk_qualify,
    waic,
    var2,
    # plots and notebooks
    trankplot,
    plot_chains,
    getellipsepoints,
    _getellipsepoints,
    notebook_layout,
    default_figure_resolution

export
    sr_datadir

end # module
