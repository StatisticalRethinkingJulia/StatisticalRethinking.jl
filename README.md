# StatisticalRethinking v4


| **Project Status**                                                               |  **Documentation**                                                               | **Build Status**                                                                                |
|:-------------------------------------------------------------------------------:|:-------------------------------------------------------------------------------:|:-----------------------------------------------------------------------------------------------:|
|![][project-status-img] | [![][docs-stable-img]][docs-stable-url] [![][docs-dev-img]][docs-dev-url] | ![][CI-build] |

## Purpose of this package

The StatisticalRethinking.jl `package` contains functions comparable to the functions in the R package "rethinking" associated with the book [Statistical Rethinking](https://xcelab.net/rm/statistical-rethinking/) by Richard McElreath. 

Its functions and datasets are used by `projects` with Pluto or Jupyter notebooks, intended for hands-on use while studying the book or taking the course.

## Notebook projects

To work through the book using Julia, pick one of these projects:

| Project | Mcmc package | Notebooks |
|:--------|:-------------|:----------|
| [StatisticalRethinkingCmdStanPluto.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingCmdStanPluto.jl) | Stan, through [CmdStan.jl](https://github.com/StanJulia/CmdStan.jl) v7 | Pluto |
| [SR2StanPluto.jl](https://github.com/StatisticalRethinkingJulia/SR2StanPluto.jl) | Stan, through StanSample.jl and StanQuap.jl (the older version of the project above) | Pluto |
| [SR2TuringPluto.jl](https://github.com/StatisticalRethinkingJulia/SR2TuringPluto.jl) | Turing.jl (based on Max Lapan's work below) | Pluto |
| [rethinking-2ed-julia](https://github.com/Shmuma/rethinking-2ed-julia) by Max Lapan | Turing.jl | Jupyter |

The Turing.jl versions of the models are also available as a package with web pages: [TuringModels.jl](https://github.com/StatisticalRethinkingJulia/TuringModels.jl).

StatisticalRethinkingCmdStanPluto.jl doesn't need StatisticalRethinking.jl: the functions and datasets it uses are in [StatisticalRethinkingCmdStanPlutoSupport.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingCmdStanPlutoSupport.jl).

## Installation

To install the package (from the REPL):

```
] add StatisticalRethinking
```

In most cases this package will be a dependency of another package or project, e.g. SR2TuringPluto.jl.

## Workflow

1. Prepare the data, typically using CSV.jl, DataFrames.jl, StatsBase.jl and Statistics.jl. Simulated data needs Distributions.jl and a few functions in StatisticalRethinking.jl.

2. Define the mcmc model, e.g. using Turing.jl or StanSample.jl, and obtain draws from the model.

3. Convert the draws to a DataFrame for further processing.

4. Inspect the draws using statistical and visual methods. StatisticalRethinking.jl doesn't depend on a graphical package. [StatisticalRethinkingPlots.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingPlots.jl) contains functions based on Plots.jl.

These steps could all be done by just using Turing.jl or Stan.

**The book Statistical Rethinking has a different objective and studies how models compare, how models can help (or mislead) and why multilevel modeling might help in some cases.**

StatisticalRethinking.jl uses two packages for this:

* [ParetoSmoothedImportanceSampling.jl](https://github.com/StatisticalRethinkingJulia/ParetoSmoothedImportanceSampling.jl) provides the PSIS and WAIC statistics for model comparison.
* [StructuralCausalModels.jl](https://github.com/StatisticalRethinkingJulia/StructuralCausalModels.jl) is an early, experimental package for causal models (DAGs). [CausalInference.jl](https://github.com/mschauer/CausalInference.jl) and [Dagitty.jl](https://github.com/Shmuma/Dagitty.jl) are alternatives.

## Versions

As listed in issue [#145](https://github.com/StatisticalRethinkingJulia/StatisticalRethinking.jl/issues/145#issue-1064657635) some very old Jupyter notebook files are still present in the history of this repository, which makes an initial download, e.g. when `dev`-ing the package, rather long. This is not a problem when you just `add` the package.

### Version 4

- Drop the heavy use of @reexport.
- Independent of the graphical package used: all graphics moved to StatisticalRethinkingPlots.jl.
- Many more improvements by Max Lapan (@shmuma).

### Versions 3.2.1 - 3.3.6

- Improvements by Max Lapan.
- Added trankplot.jl.
- Added compare() and plot_models() abstractions.

### Version 3.2.0

- Option to retrieve sampling results as a NamedTuple.
- Added new method to plotbounds() to handle NamedTuples.
- Added plotlines().

### Versions 3.1.1 - 3.1.8

- Updates from CompatHelper.
- Switch to Github actions (CI, Documenter).
- Updates from Rik Huijzer (link function).
- Redo quap() based on StanOptimize.
- Start updating notebooks in ch 2-8 using new quap().
- Redoing and updating the models in the models subdirectory.

### Version 3.1.0

Align (stanbased) quap with Turing quap. quap() now returns a NamedTuple that includes a field `distr` which represents the quadratic Normal (MvNormal) approximation.

### Version 3.0.0

StatisticalRethinking.jl v3 is independent of the underlying mcmc package. All scripts previously in StatisticalRethinking.jl v2 holding the snippets have been replaced by Pluto notebooks in the above mentioned mcmc specific `project` repositories.

### Version 2.2.9

The latest release available in the StatisticalRethinking.jl v2 format.

## Documentation

- [**STABLE**][docs-stable-url] &mdash; **documentation of the most recently tagged version.**
- [**DEVEL**][docs-dev-url] &mdash; *documentation of the in-development version.*

## Acknowledgements

Of course, without the excellent textbook by Richard McElreath, this package would not have been possible. The author has also been supportive of this work and gave permission to use the datasets.

## Questions and issues

Questions and contributions are very welcome, as are feature requests and suggestions. Please open an [issue][issues-url] if you encounter any problems or have a question.

[docs-dev-img]: https://img.shields.io/badge/docs-dev-blue.svg
[docs-dev-url]: https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/dev

[docs-stable-img]: https://img.shields.io/badge/docs-stable-blue.svg
[docs-stable-url]: https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/stable

[CI-build]: https://github.com/StatisticalRethinkingJulia/StatisticalRethinking.jl/workflows/CI/badge.svg?branch=master

[issues-url]: https://github.com/StatisticalRethinkingJulia/StatisticalRethinking.jl/issues

[project-status-img]: https://img.shields.io/badge/lifecycle-stable-green.svg

