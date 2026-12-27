# StatisticalRethinking v6

[![CI](https://github.com/StatisticalRethinkingJulia/StatisticalRethinking.jl/actions/workflows/CI.yml/badge.svg?branch=master)](https://github.com/StatisticalRethinkingJulia/StatisticalRethinking.jl/actions/workflows/CI.yml)
[![Coverage](https://codecov.io/gh/StatisticalRethinkingJulia/StatisticalRethinking.jl/branch/master/graph/badge.svg)](https://codecov.io/gh/StatisticalRethinkingJulia/StatisticalRethinking.jl)
[![Docs stable](https://img.shields.io/badge/docs-stable-blue.svg)](https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/stable)
[![Docs dev](https://img.shields.io/badge/docs-dev-blue.svg)](https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/dev)
![Lifecycle](https://img.shields.io/badge/lifecycle-stable-green.svg)

## Purpose

[Statistical Rethinking](https://xcelab.net/rm/statistical-rethinking/) (2nd edition) by Richard McElreath is a hands-on course: the book's R code, written with the "rethinking" package, is meant to be run, changed and run again.

The StatisticalRethinkingJulia organization offers three Julia projects that work through the book's code, chapter by chapter, in [Pluto](https://plutojl.org) notebooks.

StatisticalRethinking.jl is their shared base: the "rethinking" datasets (`sr_datadir`) and the functions all three notebook projects use. Each project's support package re-exports it and adds only the code for its own sampler.

> **Note:** v6 dropped the support functions of StatisticalRethinking.jl v4 (`quap`, `precis`, the `Requires`-based Stan and Turing code, …). Code that still needs them, such as Max Lapan's rethinking-2ed-julia, should stay on v4.4.4; the [documentation](https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/dev/#For-rethinking-2ed-julia-users) shows how.

## The projects

| Project | Sampler | Support package |
|:--|:--|:--|
| [StatisticalRethinkingCmdStanPluto.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingCmdStanPluto.jl) | [CmdStan.jl](https://github.com/StanJulia/CmdStan.jl) | [StatisticalRethinkingCmdStanPlutoSupport.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingCmdStanPlutoSupport.jl) |
| [StatisticalRethinkingDHMCPluto.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingDHMCPluto.jl) | [DynamicHMC.jl](https://github.com/tpapp/DynamicHMC.jl) | [StatisticalRethinkingDHMCPlutoSupport.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingDHMCPlutoSupport.jl) |
| [StatisticalRethinkingTuringPluto.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingTuringPluto.jl) | [Turing.jl](https://github.com/TuringLang/Turing.jl) | [StatisticalRethinkingTuringPlutoSupport.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingTuringPlutoSupport.jl) |

* To follow the book with the models it actually runs, use the **CmdStan** project. It needs a CmdStan installation.
* To see the models written out in Julia, without a modelling language, use the **DynamicHMC** project.
* To use a probabilistic programming language in Julia, use the **Turing** project.

## Documentation

The [documentation](https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/dev/) describes the projects and the support packages in more detail, and has:

* [Results per chapter](https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/dev/results/): the R check of the CmdStan notebooks, DHMC and Turing against Stan, and run times;
* [Open items per chapter](https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/dev/open_items/): where the CmdStan notebooks still differ from the book;
* [Testing the notebooks](https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/dev/testing/): the test script of the notebook projects and its `SRP_...` variables, with examples;
* [Guidelines for a book suite](https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/dev/guidelines/): how the packages and notebook projects of a book are put together, for maintainers;
* [Functions](https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/dev/functions/): the reference of StatisticalRethinking.jl's functions.

Each support package has its own documentation, with its contents, an example and the reference of its functions: [CmdStan](https://statisticalrethinkingjulia.github.io/StatisticalRethinkingCmdStanPlutoSupport.jl/dev/), [DynamicHMC](https://statisticalrethinkingjulia.github.io/StatisticalRethinkingDHMCPlutoSupport.jl/dev/) and [Turing](https://statisticalrethinkingjulia.github.io/StatisticalRethinkingTuringPlutoSupport.jl/dev/).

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

The CmdStan project also needs a [CmdStan](https://mc-stan.org/docs/cmdstan-guide/installation.html) installation, with the environment variable `CMDSTAN` set to its folder. Each project's README has more details.

## Using StatisticalRethinking.jl on its own

The datasets and shared functions can be used without the notebooks, e.g. for updating the functions:

```julia
] add StatisticalRethinking
```

To use them with a sampler, add that sampler's support package instead; it re-exports StatisticalRethinking.jl.

## License

The code in this package is released under the [MIT License](LICENSE.md). The data files in `data/`, most of them from the `rethinking` R package, remain under the terms of their original sources; [data/README.md](data/README.md) names the sources, as far as they are known.

## Acknowledgements

Of course, without the excellent textbook by Richard McElreath, this package would not have been possible. The author has also been supportive of this work and gave permission to use the datasets.

This work builds on earlier versions of StatisticalRethinking.jl, and on work by Karajan, Max Lapan and many other contributors.

## Questions and issues

Questions and contributions are very welcome, as are feature requests and suggestions. Please open an [issue](https://github.com/StatisticalRethinkingJulia/StatisticalRethinking.jl/issues) if you encounter any problems or have a question.

## References

Of course this package is focused on:

0. [McElreath: Statistical Rethinking, 2nd edition](https://xcelab.net/rm/statistical-rethinking/)

There is no shortage of other good books on Bayesian statistics. A few of my favorites are:

1. [Bolstad: Introduction to Bayesian statistics](http://www.wiley.com/WileyCDA/WileyTitle/productCd-1118593227.html)

2. [Bolstad: Understanding Computational Bayesian Statistics](http://www.wiley.com/WileyCDA/WileyTitle/productCd-0470046090.html)

3. [Gelman, Hill: Data Analysis Using Regression and Multilevel/Hierarchical Models](http://www.stat.columbia.edu/~gelman/arm/)

4. [Gelman, Hill, Vehtari: Regression and Other Stories](https://www.cambridge.org/highereducation/books/regression-and-other-stories/DD20DD6C9057118581076E54E40C372C#overview)

5. [Kruschke: Doing Bayesian Data Analysis](https://sites.google.com/site/doingbayesiandataanalysis/what-s-new-in-2nd-ed)

6. [Lee, Wagenmakers: Bayesian Cognitive Modeling](https://www.cambridge.org/us/academic/subjects/psychology/psychology-research-methods-and-statistics/bayesian-cognitive-modeling-practical-course?format=PB&isbn=9781107603578)

7. [Betancourt: A Conceptual Introduction to Hamiltonian Monte Carlo](https://arxiv.org/abs/1701.02434)

8. [Gelman, Carlin, and others: Bayesian Data Analysis](http://www.stat.columbia.edu/~gelman/book/)

9. [Pearl, Glymour, Jewell: Causal Inference in Statistics: A Primer](https://www.wiley.com/en-us/Causal+Inference+in+Statistics%3A+A+Primer-p-9781119186847)

10. [Pearl, Judea and MacKenzie, Dana: The Book of Why](https://www.basicbooks.com/titles/judea-pearl/the-book-of-why/9780465097616/)

11. [Scott Cunningham: Causal Inference - the mixtapes](https://mixtape.scunning.com)

12. [Gelman, Vehtari, McElreath et al.: Bayesian Workflow](https://github.com/avehtari/Bayesian-Workflow) (CRC Press, 2026)

A good book to understand most of the Julia constructs used in the notebooks is:

13. [Bogumił Kamiński: Julia for Data Analysis](https://www.manning.com/books/julia-for-data-analysis).
