# StatisticalRethinking v6

[![CI](https://github.com/StatisticalRethinkingJulia/StatisticalRethinking.jl/actions/workflows/CI.yml/badge.svg?branch=master)](https://github.com/StatisticalRethinkingJulia/StatisticalRethinking.jl/actions/workflows/CI.yml)
[![Coverage](https://codecov.io/gh/StatisticalRethinkingJulia/StatisticalRethinking.jl/branch/master/graph/badge.svg)](https://codecov.io/gh/StatisticalRethinkingJulia/StatisticalRethinking.jl)
[![Docs stable](https://img.shields.io/badge/docs-stable-blue.svg)](https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/stable)
[![Docs dev](https://img.shields.io/badge/docs-dev-blue.svg)](https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/dev)
![Lifecycle](https://img.shields.io/badge/lifecycle-stable-green.svg)

## Purpose

[Statistical Rethinking](https://xcelab.net/rm/statistical-rethinking/) (2nd edition) by Richard McElreath is a hands-on course: the book's R code, written with the "rethinking" package, is meant to be run, changed and run again. The StatisticalRethinkingJulia organization offers three Julia projects that work through the book's code, chapter by chapter, in [Pluto](https://plutojl.org) notebooks. Each project has a support package with the functions and datasets its notebooks use.

StatisticalRethinking.jl is the entry point to these projects and their shared base. This README describes them, compares their results with the book's R code and with each other, and lists, per chapter, what still differs.

From v6 the package also holds what the three projects share: the "rethinking" datasets (`sr_datadir`) and the functions all three notebook projects use. Each project's support package re-exports it and adds only the code for its own sampler.

> **Note:** v6 dropped the support functions of StatisticalRethinking.jl v4 (`quap`, `precis`, the `Requires`-based Stan and Turing code, …). Code that still needs them should stay on v4.4.4 (see the note for rethinking-2ed-julia users below).

## The projects

| Project | Models written in | Support package | Registered |
|:--|:--|:--|:--|
| [StatisticalRethinkingCmdStanPluto.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingCmdStanPluto.jl) | Stan, run through [CmdStan.jl](https://github.com/StanJulia/CmdStan.jl) v7 | [StatisticalRethinkingCmdStanPlutoSupport.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingCmdStanPlutoSupport.jl) | yes |
| [StatisticalRethinkingDHMCPluto.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingDHMCPluto.jl) | Julia, sampled with [DynamicHMC.jl](https://github.com/tpapp/DynamicHMC.jl) | [StatisticalRethinkingDHMCPlutoSupport.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingDHMCPlutoSupport.jl) | no |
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

All three run on Julia 1.11 or later. The notebooks activate their project's environment (`~/.julia/dev/<project>`), so clone the project into `~/.julia/dev`; each project's README shows how. The CmdStan and Turing projects install their support package from the registry. The DynamicHMC project uses a clone of its support package next to the project.

## Results per chapter

How the three projects compare, chapter by chapter:

* **R vs CmdStan**: the result of checking the CmdStan notebooks against the book's R code: items fixed, and items that still differ (from StatisticalRethinkingCmdStanPluto's `docs/Todo.md`).
* **DHMC vs Stan** and **Turing vs Stan**: the number of models compared and the largest |z| over all their parameters, where z = (mean − mean_Stan) / sd_Stan. A translation counts as done when |z| stays below about 0.1.
* **Time**: elapsed seconds of the DynamicHMC and Turing runs (4 chains one after another, including Julia's compilation of each model's first run) and Stan's own time for its 4 chains, summed over the chapter's models.

| Chapter | R vs CmdStan: fixed / open | DHMC vs Stan: models, max \|z\| | Turing vs Stan: models, max \|z\| | DHMC (s) | Turing (s) | Stan chains (s) |
|:--|:-:|:-:|:-:|--:|--:|--:|
| 0. Preface | – | 1, 0.04 | 1, 0.08 | 0.1 | 1.8 | 0.2 |
| 2. Small Worlds and Large Worlds | 1 / 1 | 1, 0.03 | 1, 0.07 | 0.0 | 1.6 | 0.0 |
| 3. Sampling the Imaginary | 5 / 0 | 0, – | 0, – | – | – | – |
| 4. Geocentric Models | 19 / 0 | 9, 0.05 | 9, 0.12 | 57.6 | 102 | 84.5 |
| 5. The Many Variables & The Spurious Waffles | 14 / 2 | 20, 0.06 | 20, 0.06 | 1.4 | 17.6 | 2.9 |
| 6. The Haunted DAG & The Causal Terror | 10 / 0 | 18, 0.07 | 18, 0.07 | 53.2 | 51.1 | 53.3 |
| 7. Ulysses' Compass | 14 / 0 | 17, 0.17 | 17, 0.62 | 8.8 | 22.2 | 15.1 |
| 8. Conditional Manatees | 0 / 0 | 5, 0.06 | 5, 0.05 | 0.6 | 4.8 | 2.9 |
| 9. Markov Chain Monte Carlo | 8 / 0 | 8, 1.42 | 8, 0.31 | 29.8 | 33.4 | 38.8 |
| 10. Big Entropy and the Generalized Linear Model | 0 / 0 | 2, 0.04 | 2, 0.02 | 0.2 | 2.7 | 0.2 |
| 11. God Spiked the Integers | 1 / 1 | 11, 0.07 | 11, 0.11 | 5.5 | 21.7 | 14.6 |
| 12. Monsters and Mixtures | 1 / 0 | 9, 0.07 | 9, 0.12 | 17.4 | 32.8 | 98.8 |
| 13. Models With Memory | 1 / 0 | 10, 0.26 | 10, 0.93 | 40.3 | 46.5 | 26.7 |
| 14. Adventures in Covariance | 3 / 1 | 14, 0.12 | 14, 0.12 | 501 | 818 | 206 |
| 15. Missing Data and Other Opportunities | 2 / 0 | 10, 0.09 | 10, 0.07 | 15.5 | 29.8 | 6.2 |
| 16. Generalized Linear Madness | 1 / 0 | 4, 0.06 | 4, 0.07 | 104 | 93.7 | 70.9 |
| **Total** | | 139 | 139 | 836 | 1279 | 621 |

All 32 notebooks of each project ran without an error, with the Stan comparison on (`SRP_STAN=true`). Of the 139 models, |z| stays below 0.1 for all parameters of 129 models with DynamicHMC and of 128 with Turing. The others are mostly the models the book uses to show sampling going wrong:

* **9.5** m9.4, the non-identified a1 + a2 with very wide priors (|z| 1.42 DHMC, 0.31 Turing): only their sum is identified, so each chain's a1 and a2 wander, with every sampler. The Cauchy target (0.20, 0.13) has no mean to agree on. m5.8s2, the legs with a constrained slope (0.13 DHMC).
* **13** m13.7, the centered Devil's funnel (0.26, 0.93), and the centered multilevel chimpanzees m13.4 (0.19 DHMC) and m13.6 (0.12, 0.12), which have divergent transitions; Turing has more of them than Stan. The non-centered m13.7nc agrees (0.07, 0.05); m13.4nc is at 0.12 (DHMC).
* **7.1b** the 4th to 6th degree polynomials m7.4 - m7.6 on 7 points (0.17, 0.09, 0.13 DHMC; 0.20, 0.17, 0.62 Turing); m7.4 and m7.5 diverge with Stan too.
* Just above the line, about a tenth of a posterior sd: m4.7 (0.12 Turing), m11.11 in chapters 11 and 12 (0.11, 0.12 Turing) and m14.2 (0.12, 0.12).

Timings were measured on one Apple Silicon Mac, with Julia 1.13.4, CmdStan 2.40 and all three projects' current versions, on 14 December 2026. The DHMC and Turing columns are elapsed times of 4 chains run one after another, and include Julia's compilation of each model's first run, which dominates for the small models. The Stan column is Stan's own time for its 4 chains, summed, so it compares with the other two; compiling the Stan programs is not included. Chapter 14's social relations model m14.7 (656 parameters) takes most of that chapter's time: 349 s with Turing (ReverseDiff), against 31 s for Stan. The results of every model, and the scripts that produced them, are in [results/](results/README.md).

## Open items per chapter

The R comparison of the CmdStan notebooks left these differences from the book (StatisticalRethinkingCmdStanPluto's `docs/Todo.md` gives all items, with the R values). The DynamicHMC and Turing translations have no open items: every chapter is translated (their `docs/Todo.md`).

* **Chapter 2.** CmdStan.jl's `quap()` gives an sd of 0.15 for the globe tossing model, R 0.157: its Laplace approximation is Normal on the logit scale. So in Figure 2.8 the quadratic approximation lies closer to the exact posterior than in the book. (DynamicHMC's and Turing's quadratic approximations give the book's 0.16.)
* **Chapter 5.** m5.7 (05.2) is sampled where the book uses `quap()`. With 17 rows the posterior is not Gaussian, and the means of the correlated bN and bM are pulled toward 0 compared with the mode; CmdStan's `quap()` on the same data gives R's values. The 5.15 prediction intervals (05.1) come from the MCMC draws of m5.3, so they are about 0.1 wider than R's `sim()` of the `quap()` fit.
* **Chapter 11.** The data of 11.35, of the monasteries (11.50 - 11.54) and of the family incomes (11.59) are simulated in the book without a seed, so m11.12 and m11.14 differ from the book's numbers; the conclusions carry over.
* **Chapter 14.** The phylogenetic regressions m14.10 and m14.11 (14.47 - 14.54) were not checked against R: they need the R package ape.

Throughout, many CmdStan notebooks sample where the book uses `quap()`: coefficients agree within a fraction of their sd, and `sigma` comes out a little larger. Where the book seeds a simulation, the notebooks use R's data; unseeded simulations differ from the book's, and only the conclusions carry over. The R packages dagitty, gtools, ellipse and ape were not installed, so a few boxes (5.7 - 5.9, 5.44, 6.18 - 6.19, 6.29 - 6.31, 12.32 - 12.33, 14.9, 14.15, 14.17, 14.29, 14.34 and 14.47 - 14.54) were not run in R.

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
