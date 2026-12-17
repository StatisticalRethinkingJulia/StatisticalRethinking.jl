# StatisticalRethinking v6

[![CI](https://github.com/StatisticalRethinkingJulia/StatisticalRethinking.jl/actions/workflows/CI.yml/badge.svg?branch=master)](https://github.com/StatisticalRethinkingJulia/StatisticalRethinking.jl/actions/workflows/CI.yml)
[![Coverage](https://codecov.io/gh/StatisticalRethinkingJulia/StatisticalRethinking.jl/branch/master/graph/badge.svg)](https://codecov.io/gh/StatisticalRethinkingJulia/StatisticalRethinking.jl)
[![Docs stable](https://img.shields.io/badge/docs-stable-blue.svg)](https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/stable)
[![Docs dev](https://img.shields.io/badge/docs-dev-blue.svg)](https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/dev)
![Lifecycle](https://img.shields.io/badge/lifecycle-stable-green.svg)

## Purpose

[Statistical Rethinking](https://xcelab.net/rm/statistical-rethinking/) (2nd edition) by Richard McElreath is a hands-on course: the book's R code, written with the "rethinking" package, is meant to be run, changed and run again. The StatisticalRethinkingJulia organization offers three Julia projects that work through the book's code, chapter by chapter, in [Pluto](https://plutojl.org) notebooks. Each project has a support package with the functions and datasets its notebooks use.

StatisticalRethinking.jl is the entry point to these projects and their shared base. This README describes them; the [documentation](https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/dev/) compares their results with the book's R code and with each other, and lists, per chapter, what still differs.

From v6 the package also holds what the three projects share: the "rethinking" datasets (`sr_datadir`) and the functions all three notebook projects use. Each project's support package re-exports it and adds only the code for its own sampler.

> **Note:** v6 dropped the support functions of StatisticalRethinking.jl v4 (`quap`, `precis`, the `Requires`-based Stan and Turing code, …). Code that still needs them should stay on v4.4.4 (see the note for rethinking-2ed-julia users below).

## The projects

| Project | Models written in | Support package | Registered |
|:--|:--|:--|:--|
| [StatisticalRethinkingCmdStanPluto.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingCmdStanPluto.jl) | Stan, run through [CmdStan.jl](https://github.com/StanJulia/CmdStan.jl) v7 | [StatisticalRethinkingCmdStanPlutoSupport.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingCmdStanPlutoSupport.jl) | yes |
| [StatisticalRethinkingDHMCPluto.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingDHMCPluto.jl) | Julia, sampled with [DynamicHMC.jl](https://github.com/tpapp/DynamicHMC.jl) | [StatisticalRethinkingDHMCPlutoSupport.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingDHMCPlutoSupport.jl) | yes |
| [StatisticalRethinkingTuringPluto.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingTuringPluto.jl) | [Turing.jl](https://github.com/TuringLang/Turing.jl) `@model`s | [StatisticalRethinkingTuringPlutoSupport.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingTuringPlutoSupport.jl) | yes |
| [rethinking-2ed-julia](https://github.com/Shmuma/rethinking-2ed-julia) by Max Lapan | Turing.jl, in Jupyter notebooks | – | – |

Max Lapan's [rethinking-2ed-julia](https://github.com/Shmuma/rethinking-2ed-julia) works through the book with Turing.jl in Jupyter notebooks. It is not part of the comparison below.

> **For rethinking-2ed-julia users:** its notebooks use the support functions of StatisticalRethinking.jl v4, which v6 dropped. Its `Manifest.toml` holds StatisticalRethinking v4.4.4, but its `Project.toml` has no compat bound, so updating the environment can move it to v6. Two ways to keep the notebooks working:
>
> 1. **Stay on v4.4.4.** Add a compat entry to the project's `Project.toml`:
>    ```toml
>    [compat]
>    StatisticalRethinking = "=4.4.4"
>    ```
>    or pin it in the Julia REPL with `] pin StatisticalRethinking@4.4.4`.
> 2. **Switch to a support package.** [StatisticalRethinkingTuringPlutoSupport.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingTuringPlutoSupport.jl) re-exports StatisticalRethinking.jl v6, with the same datasets and most of the same helpers, next to Turing.jl helpers: replace `using StatisticalRethinking` by `using StatisticalRethinkingTuringPlutoSupport`. It plots with Makie.jl instead of StatisticalRethinkingPlots' Plots.jl, and some functions differ in name or arguments, so each notebook needs checking.

**StatisticalRethinkingCmdStanPluto** is the reference project. Its models are the Stan programs that rethinking's `ulam()` generates, and where the book uses `quap()` it uses CmdStan.jl's quadratic approximation. Its 32 SR2 notebooks were checked box by box against the book's R code (R 4.6, rethinking 2.42, cmdstanr). It also has notebooks on causal inference and further explorations.

**StatisticalRethinkingDHMCPluto** translates every Stan model of the CmdStan notebooks into a plain Julia log density, sampled with DynamicHMC.jl's NUTS. `quap()` becomes `dhmc_quap`. How Stan constructs map to Julia is described in its `docs/Translation.md`.

**StatisticalRethinkingTuringPluto** translates the same models into Turing.jl, starting from the DynamicHMC versions. `quap()` becomes `turing_quap`. Its `docs/Translation.md` covers the Turing side.

The DynamicHMC and Turing notebooks end with the Stan version of their models. With `SRP_STAN=true` (and a CmdStan installation) they run both, show the posteriors side by side (`compare_posteriors`) and time both runs (`stan_timing`). Without it, they need neither CmdStan.jl nor CmdStan.

## The support packages

StatisticalRethinking.jl v6 holds the "rethinking" datasets (`sr_datadir`, see [data/README.md](data/README.md)) and the functions all three projects use: `link`, `simulate`, `hpdi`, `PI`, `lppd`, `psisloo`, `waic`, `compare_models`, `model_summary`, `summary_value`, `notebook_layout`, the Stan-style `*_lpmf` functions and `compare_posteriors`. Package extensions add the plotting functions (`pairplot`, `plot_model_coef`, `trankplot`, … with Makie), the `DAG` functions (with CausalInference.jl and GraphViz) and, with CmdStan.jl loaded, `posterior_df`, `fit_summary`, `distr` and `loglik` for Stan results.

Each support package re-exports StatisticalRethinking.jl, so a notebook needs one `using` line, and adds what is unique to its sampler:

* **StatisticalRethinkingCmdStanPlutoSupport**: a thin wrapper that also re-exports CmdStan.jl.
* **StatisticalRethinkingDHMCPlutoSupport**: `dhmc_sample`, `dhmc_quap`, `posterior_df` and `pointwise_loglik` of DynamicHMC results, `dhmc_summary`, `tree_summary`, `Regression` and `OrderedVector`. CmdStan.jl is a weak dependency, for `compare_with_stan`.
* **StatisticalRethinkingTuringPlutoSupport**: `turing_sample`, `turing_quap`, `posterior_df` and `pointwise_loglik` of Turing results, `turing_summary`, `sampler_summary` and `Regression` as a Turing `@model`. CmdStan.jl is again a weak dependency.

The design and the moves are described in [docs/v6_plan.md](docs/v6_plan.md).

## Which project to use

* To follow the book with the models it actually runs, use the **CmdStan** project. It needs a CmdStan installation.
* To see the models written out in Julia, without a modelling language, use the **DynamicHMC** project.
* To use a probabilistic programming language in Julia, use the **Turing** project.

All three run on Julia 1.11 or later. The notebooks activate their project's environment (`~/.julia/dev/<project>`), so clone the project into `~/.julia/dev`; each project's README shows how. Each project installs its support package from the registry.

## Results and open items per chapter

How the three projects compare chapter by chapter (the R check of the CmdStan notebooks, DHMC and Turing against Stan, and run times) is in the documentation: [Results per chapter](https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/dev/results/). Where the CmdStan notebooks still differ from the book is in [Open items per chapter](https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/dev/open_items/).

## Installation

To work through the book, install one of the three projects as its README shows; its support package brings in StatisticalRethinking.jl.

To use the datasets and shared functions on their own:

```julia
] add StatisticalRethinking
```

## Acknowledgements

Of course, without the excellent textbook by Richard McElreath, this package would not have been possible. The author has also been supportive of this work and gave permission to use the datasets.

This work builds on earlier versions of StatisticalRethinking.jl, and on work by Karajan, Max Lapan and many other contributors.

## Questions and issues

Questions and contributions are very welcome, as are feature requests and suggestions. Please open an [issue](https://github.com/StatisticalRethinkingJulia/StatisticalRethinking.jl/issues) if you encounter any problems or have a question.
