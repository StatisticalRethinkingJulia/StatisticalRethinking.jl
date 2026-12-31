```@meta
CurrentModule = StatisticalRethinking
```

# Functions

Most of these functions come from [StatBookSuiteTools.jl](https://github.com/StatisticalRethinkingJulia/StatBookSuiteTools.jl) and are exported here.

```@docs
StatisticalRethinking
```

## Data

```@docs
sr_datadir
```

## Posteriors and summaries

These functions get their methods when the package of the sampler is loaded;
see [Using a sampler](@ref).

```@docs
posterior_df
fit_summary
distr
pointwise_loglik
```

```@docs
model_summary
summary_value
estimparam
compare_posteriors
```

## CmdStan.jl

These need `using CmdStan`.

```@docs
compare_with_stan
cmdstan_info
```

## DynamicHMC.jl

These need `using DynamicHMC`.

```@docs
dhmc_sample
DHMCResult
dhmc_quap
DHMCQuap
dhmc_summary
draws_array
tree_summary
dhmc_elapsed
OrderedVector
```

## Turing.jl

These need `using Turing, MCMCChains`.
[`draws_array`](@ref) also works on `Chains`.

```@docs
turing_sample
turing_quap
TuringQuap
turing_summary
sampler_summary
turing_elapsed
```

## Linear regression

```@docs
Regression
transformation
turing_model
```

## Intervals, link and simulate

```@docs
PI
hpdi
meanlowerupper
link
simulate
logprob
scale_df_cols!
```

## Model comparison

```@docs
loglik
compare_models
lppd
psisloo
waic
pk_qualify
var2
```

## Chapter helpers

```@docs
sim_happiness
sim_train_test
create_observation_matrix
sample(::DataFrame, ::Any)
```

## Causal inference

`DAG` and the DAG types are part of StatisticalRethinking.jl. The functions
that analyse or estimate a DAG are implemented in the CausalInference extension
(`using CausalInference, MetaGraphs`); `gvplot` and `create_png_image` in the
GraphViz extension (`using GraphViz, CairoMakie`).

```@docs
DAG
AbstractDAG
PCDAG
FCIDAG
GESDAG
ConditionalIndependence
InstrumentalVariable
create_tuple_list
adjustment_sets
implied_independencies
equivalent_dags
instrumental_variables
all_paths
skeleton_graph
create_pcalg_gauss_dag
create_fci_dag
create_ges_dag
to_gv
get_mark
is_in
Path
gvplot
create_png_image
```

The CausalInference extension also adds methods for the DAG types to these
CausalInference.jl functions:

```@docs
Main.CausalInference.dsep(::AbstractDAG, ::Symbol, ::Symbol, ::Vector{Symbol})
Main.CausalInference.backdoor_criterion(::AbstractDAG, ::Symbol, ::Symbol, ::Vector{Symbol})
Main.CausalInference.list_backdoor_adjustment(::AbstractDAG, ::Symbol, ::Symbol)
```

## Plotting

These need `using CairoMakie`, except `getellipsepoints`; `plot_model_coef` for Stan fits
also needs `using CmdStan`.

```@docs
trankplot
plot_chains
pairplot
plot_model_coef
getellipsepoints
```

## Stan-style log probability functions

```@docs
binomial_logit_lpmf
poisson_log_lpmf
categorical_logit_lpmf
neg_binomial_2_log_lpmf
ordered_logistic_lpmf
```

## Notebooks

```@docs
notebook_layout
default_figure_resolution
```
