```@meta
CurrentModule = StatisticalRethinking
```

# Functions

## Data

```@docs
sr_datadir
```

## Posteriors and summaries

These generic functions get their methods from the CmdStan extension
(`using CmdStan`) and from the DynamicHMC and Turing support packages.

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
sample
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
