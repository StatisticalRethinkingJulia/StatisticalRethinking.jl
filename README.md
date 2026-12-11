# StatisticalRethinking v4


| **Project Status**                                                               |  **Documentation**                                                               | **Build Status**                                                                                |
|:-------------------------------------------------------------------------------:|:-------------------------------------------------------------------------------:|:-----------------------------------------------------------------------------------------------:|
|![][project-status-img] | [![][docs-stable-img]][docs-stable-url] [![][docs-dev-img]][docs-dev-url] | ![][CI-build] |

## Purpose of this package

The StatisticalRethinking.jl `package` contains functions comparable to the functions in the R package "rethinking" associated with the book [Statistical Rethinking](https://xcelab.net/rm/statistical-rethinking/) by Richard McElreath. 

Its functions and datasets are used by the Turing.jl based notebook `projects` below, intended for hands-on use while studying the book or taking the course.

## Notebook projects

To work through the book using Julia, pick one of these projects:

| Project | Mcmc package | Notebooks |
|:--------|:-------------|:----------|
| [StatisticalRethinkingCmdStanPluto.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingCmdStanPluto.jl) | Stan, through [CmdStan.jl](https://github.com/StanJulia/CmdStan.jl) v7 | Pluto |
| [SR2TuringPluto.jl](https://github.com/StatisticalRethinkingJulia/SR2TuringPluto.jl) | Turing.jl (based on Max Lapan's work below) | Pluto |
| [rethinking-2ed-julia](https://github.com/Shmuma/rethinking-2ed-julia) by Max Lapan | Turing.jl | Jupyter |

The Turing.jl versions of the models are also available as a package with web pages: [TuringModels.jl](https://github.com/StatisticalRethinkingJulia/TuringModels.jl).

Only the two Turing.jl projects need StatisticalRethinking.jl. StatisticalRethinkingCmdStanPluto.jl gets its functions and datasets from [StatisticalRethinkingCmdStanPlutoSupport.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingCmdStanPlutoSupport.jl).

## Installation

To install the package (from the REPL):

```
] add StatisticalRethinking
```

In most cases this package will be a dependency of another package or project, e.g. SR2TuringPluto.jl.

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

