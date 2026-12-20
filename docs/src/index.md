# StatisticalRethinking.jl

[Statistical Rethinking](https://xcelab.net/rm/statistical-rethinking/) (2nd edition) by Richard McElreath is a hands-on course: the book's R code, written with the "rethinking" package, is meant to be run, changed and run again. The [StatisticalRethinkingJulia](https://github.com/StatisticalRethinkingJulia) organization offers three Julia projects that work through the book's code, chapter by chapter, in [Pluto](https://plutojl.org) notebooks.

StatisticalRethinking.jl is the shared base of these projects. It holds the "rethinking" datasets (`sr_datadir`) and the functions all three notebook projects use. Each project has a support package that re-exports StatisticalRethinking.jl and adds only the code for its own sampler.

!!! note
    v6 dropped the support functions of StatisticalRethinking.jl v4 (`quap`, `precis`, the `Requires`-based Stan and Turing code, …). Code that still needs them should stay on v4.4.4 (see [For rethinking-2ed-julia users](@ref) below).

## The projects

| Project | Sampler | Support package |
|:--|:--|:--|
| [StatisticalRethinkingCmdStanPluto.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingCmdStanPluto.jl) | [CmdStan.jl](https://github.com/StanJulia/CmdStan.jl) | [StatisticalRethinkingCmdStanPlutoSupport.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingCmdStanPlutoSupport.jl) |
| [StatisticalRethinkingDHMCPluto.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingDHMCPluto.jl) | [DynamicHMC.jl](https://github.com/tpapp/DynamicHMC.jl) | [StatisticalRethinkingDHMCPlutoSupport.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingDHMCPlutoSupport.jl) |
| [StatisticalRethinkingTuringPluto.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingTuringPluto.jl) | [Turing.jl](https://github.com/TuringLang/Turing.jl) | [StatisticalRethinkingTuringPlutoSupport.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingTuringPlutoSupport.jl) |

All three support packages are registered.

**StatisticalRethinkingCmdStanPluto** is the reference project. Its models are the Stan programs that rethinking's `ulam()` generates, and where the book uses `quap()` it uses CmdStan.jl's quadratic approximation. Its 32 SR2 notebooks were checked box by box against the book's R code (R 4.6, rethinking 2.42, cmdstanr). It also has notebooks on causal inference and further explorations.

**StatisticalRethinkingDHMCPluto** translates every Stan model of the CmdStan notebooks into a plain Julia log density, sampled with DynamicHMC.jl's NUTS. `quap()` becomes `dhmc_quap`. How Stan constructs map to Julia is described in its [docs/Translation.md](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingDHMCPluto.jl/blob/main/docs/Translation.md).

**StatisticalRethinkingTuringPluto** translates the same models into Turing.jl, starting from the DynamicHMC versions. `quap()` becomes `turing_quap`. Its [docs/Translation.md](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingTuringPluto.jl/blob/main/docs/Translation.md) covers the Turing side.

The DynamicHMC and Turing notebooks end with the Stan version of their models. With `SRP_STAN=true` (and a CmdStan installation) they run both, show the posteriors side by side (`compare_posteriors`) and time both runs (`stan_timing`). Without it, they need neither CmdStan.jl nor CmdStan.

How the three compare, chapter by chapter, is in [Results per chapter](@ref); where the CmdStan notebooks still differ from the book is in [Open items per chapter](@ref).

## Which project to use

* To follow the book with the models it actually runs, use the **CmdStan** project. It needs a CmdStan installation.
* To see the models written out in Julia, without a modelling language, use the **DynamicHMC** project.
* To use a probabilistic programming language in Julia, use the **Turing** project.

All three run on Julia 1.11 or later. The notebooks activate their project's environment (`~/.julia/dev/<project>`), so clone the project into `~/.julia/dev`; each project's README shows how. Each project installs its support package from the registry.

## The support packages

StatisticalRethinking.jl v6 holds the "rethinking" datasets (`sr_datadir`, see [data/README.md](https://github.com/StatisticalRethinkingJulia/StatisticalRethinking.jl/blob/master/data/README.md)) and the functions all three projects use: `link`, `simulate`, `hpdi`, `PI`, `lppd`, `psisloo`, `waic`, `compare_models`, `model_summary`, `summary_value`, `notebook_layout`, the Stan-style `*_lpmf` functions and `compare_posteriors` (see [Functions](@ref)). Package extensions add the plotting functions (`pairplot`, `plot_model_coef`, `trankplot`, … with Makie), the `DAG` functions (with CausalInference.jl and GraphViz) and, with CmdStan.jl loaded, `posterior_df`, `fit_summary`, `distr` and `loglik` for Stan results.

Each support package re-exports StatisticalRethinking.jl, so a notebook needs one `using` line, and adds what is unique to its sampler:

* **StatisticalRethinkingCmdStanPlutoSupport**: a thin wrapper that also re-exports CmdStan.jl.
* **StatisticalRethinkingDHMCPlutoSupport**: `dhmc_sample`, `dhmc_quap`, `posterior_df` and `pointwise_loglik` of DynamicHMC results, `dhmc_summary`, `tree_summary`, `Regression` and `OrderedVector`. CmdStan.jl is a weak dependency, for `compare_with_stan`.
* **StatisticalRethinkingTuringPlutoSupport**: `turing_sample`, `turing_quap`, `posterior_df` and `pointwise_loglik` of Turing results, `turing_summary`, `sampler_summary` and `Regression` as a Turing `@model`. CmdStan.jl is again a weak dependency.

So the organization has three layers: StatisticalRethinking.jl (datasets, shared functions, extensions), the three support packages (one per sampler), and the notebook projects. The design and the moves of v6 are described in [docs/v6_plan.md](https://github.com/StatisticalRethinkingJulia/StatisticalRethinking.jl/blob/master/docs/v6_plan.md).

## For rethinking-2ed-julia users

Max Lapan's [rethinking-2ed-julia](https://github.com/Shmuma/rethinking-2ed-julia) works through the book with Turing.jl in Jupyter notebooks. It is not part of the comparison in [Results per chapter](@ref).

Its notebooks use the support functions of StatisticalRethinking.jl v4, which v6 dropped. Its `Manifest.toml` holds StatisticalRethinking v4.4.4, but its `Project.toml` has no compat bound, so updating the environment can move it to v6. Two ways to keep the notebooks working:

1. **Stay on v4.4.4.** Add a compat entry to the project's `Project.toml`:
   ```toml
   [compat]
   StatisticalRethinking = "=4.4.4"
   ```
   or pin it in the Julia REPL with `] pin StatisticalRethinking@4.4.4`.
2. **Switch to a support package.** [StatisticalRethinkingTuringPlutoSupport.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingTuringPlutoSupport.jl) re-exports StatisticalRethinking.jl v6, with the same datasets and most of the same helpers, next to Turing.jl helpers: replace `using StatisticalRethinking` by `using StatisticalRethinkingTuringPlutoSupport`. It plots with Makie.jl instead of StatisticalRethinkingPlots' Plots.jl, and some functions differ in name or arguments, so each notebook needs checking.

## Running the notebooks

Each project is a Julia environment with chapter-by-chapter Pluto notebooks. Installing a project pulls in both StatisticalRethinking.jl and the support package for its sampler, from the registry; you do not add them yourself. The projects run on Julia 1.11 or later. The example uses the CmdStan project; for the others, replace `CmdStan` by `DHMC` or `Turing`.

1. Clone the project into `~/.julia/dev` (the notebooks activate the environment at that path) and install its dependencies:

   ```
   $ cd ~/.julia/dev
   $ git clone https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingCmdStanPluto.jl.git StatisticalRethinkingCmdStanPluto
   $ cd StatisticalRethinkingCmdStanPluto
   $ julia --project=. -e 'using Pkg; Pkg.instantiate()'
   ```

2. Start Pluto from an environment that includes it, e.g. Julia's default environment (add it once with `julia -e 'using Pkg; Pkg.add("Pluto")'`):

   ```
   $ cd notebooks
   $ julia -e 'using Pluto; Pluto.run()'
   ```

3. Pluto opens in your browser. Type `./` in the `open a file` box and pick a notebook collection and a notebook.

The CmdStan project also needs a [CmdStan](https://mc-stan.org/docs/cmdstan-guide/installation.html) installation, with the environment variable `CMDSTAN` set to its folder. Each project's README has more details. To check that the notebooks run, see [Testing the notebooks](@ref).

## Using StatisticalRethinking.jl on its own

The datasets and shared functions can be used without the notebooks, e.g. for updating the functions:

```julia
] add StatisticalRethinking
```

To use them with a sampler, add that sampler's support package instead; it re-exports StatisticalRethinking.jl.

## License

The code in this package is released under the [MIT License](https://github.com/StatisticalRethinkingJulia/StatisticalRethinking.jl/blob/master/LICENSE.md). The data files in `data/`, most of them from the `rethinking` R package, remain under the terms of their original sources; [data/README.md](https://github.com/StatisticalRethinkingJulia/StatisticalRethinking.jl/blob/master/data/README.md) names the sources, as far as they are known.
