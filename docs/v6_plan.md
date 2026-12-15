# Plan: StatisticalRethinking.jl v6.0.0 and the three support packages

Status: draft, 15 December 2026. Nothing in this plan has been carried out yet.

## Goal

StatisticalRethinking.jl v6 becomes the shared base of the three notebook
projects. The three support packages keep only the code that belongs to their
own sampler.

* **StatisticalRethinking.jl v6** holds all the data files, `sr_datadir`, and
  the functions that all three notebook projects use.
* **StatisticalRethinkingCmdStanPlutoSupport**,
  **StatisticalRethinkingDHMCPlutoSupport** and
  **StatisticalRethinkingTuringPlutoSupport** keep only code that is unique to
  CmdStan, DynamicHMC or Turing. A support package may also add a method to a
  function that StatisticalRethinking.jl declares, for example
  `posterior_df(::DHMCResult)`.
* Every function that a package keeps is used by its notebooks: shared code in
  all three projects, support code in its own project.

## 1. Where things stand (v5 and the support packages)

These are the versions surveyed:

* StatisticalRethinking.jl v5.0.0, commit `427db3d1`
* CmdStan support v0.2.1, commit `ac9d856`
* DHMC support v0.1.0, commit `791ad17`
* Turing support v0.1.0, commit `c76bef1`

### 1.1 StatisticalRethinking.jl v5

* The code in `src/` (about 1170 lines) is the old v4 support code:
  * `quap`, `precis`, `hmc`, `srtools`;
  * the `Requires` blocks for Turing, StanSample and LogDensityProblems in
    `src/require/`.
* No notebook in the three projects loads StatisticalRethinking.jl. They all
  load their own support package.
* The README already says that this support code will be dropped in v6.
* `data/` has 50 files plus a `data/2023/` folder, an older copy of the same
  datasets (8.6 MB in all).
* `test/` tests the old code against StanSample. `research/` and `TODO.md` are
  leftovers from v4.

### 1.2 The three support packages are largely copies of each other

The files were compared across the three packages, using checksums.

| Part | CmdStan | DHMC | Turing | State |
|---|:-:|:-:|:-:|---|
| `data/` (25 files) | ✓ | ✓ | ✓ | byte-identical in all three |
| `general/` hpdi, PI, link, lin, estimparam, meanlowerupper, simulate, logprob, model_summary, scale | ✓ | ✓ | ✓ | identical; only the package name in a docstring example differs |
| `rethinking/` sim_happiness, create_observation_matrix, sim_train_test, lppd, psis, sample_dataframe | ✓ | ✓ | ✓ | identical; only the docstring package name differs |
| `causal/` dag_types, dag, stubs | ✓ | ✓ | ✓ | identical |
| `notebook/layout.jl`, `utilities/` bin_vector, rank_vector | ✓ | ✓ | ✓ | identical |
| `plotting/stubs.jl` | ✓ | ✓ | ✓ | DHMC = Turing; CmdStan lacks the `plot_model_coef(Vector{Pair{String,DataFrame}})` method |
| `ext/` CausalInferenceExt, GraphVizExt, MakieExt (≈930 lines) | ✓ | ✓ | ✓ | identical apart from the package name |
| `summary_value` | stan/results.jl | general/summary_value.jl | stan/stubs.jl | same function in three different files |
| `compare_models`, `loglik` | stan/compare.jl | rethinking/compare_models.jl | general/compare_models.jl | same function; only CmdStan has `loglik(::StanResult)` in `src` |
| `posterior_df`, `fit_summary`, `distr` and `loglik` for a `StanResult` or `QuapResult` | src/stan/results.jl | ext/CmdStanExt.jl | ext/CmdStanExt.jl | the same code three times |
| `*_lpmf` (binomial_logit, poisson_log, categorical_logit, neg_binomial_2_log, ordered_logistic) | – | dhmc/lpmf.jl | turing/lpmf.jl | DHMC = Turing, byte-identical |
| `compare_posteriors` | – | dhmc/results.jl | turing/compare.jl | same function, different default labels |
| `compare_with_stan` | – | ext/CmdStanExt.jl | ext/CmdStanExt.jl | differs only in the timing column (`dhmc_s` / `turing_s`) |
| `Regression` | – | dhmc/regression.jl | turing/regression.jl | a different implementation for each sampler |

So roughly 1700 lines of source code and 812 KB of data are kept three times
over.

### 1.3 What the notebooks call

The calls to every function defined in the support packages were counted in
the notebooks of each project. The tables show the number of calls, with the
number of notebooks in brackets.

**Used by all three projects** (these go to StatisticalRethinking.jl v6):

| Function | CmdStan | DHMC | Turing |
|---|---|---|---|
| `sr_datadir` | 42 (18) | 43 (18) | 43 (18) |
| `posterior_df` | 114 (26) | 184 (28) | 183 (28) |
| `model_summary` | 62 (20) | 57 (19) | 57 (19) |
| `notebook_layout` | 24 | 24 | 24 |
| `estimparam`, `summary_value`, `link`, `PI`, `hpdi`, `meanlowerupper`, `simulate`, `logprob`, `scale_df_cols!` | ✓ | ✓ | ✓ |
| `compare_models`, `loglik`, `lppd`, `psisloo`, `waic`, `pk_qualify`, `sim_happiness`, `sim_train_test`, `create_observation_matrix`, `sample` (DataFrame method) | ✓ | ✓ | ✓ |
| `distr` | 3 | 5 | 5 |
| DAG functions: `DAG`, `dsep`, `backdoor_criterion`, `adjustment_sets`, `all_paths`, `implied_independencies`, `instrumental_variables`, `is_collider`, `equivalent_dags`, `create_fci_dag`, `create_pcalg_gauss_dag`, `create_png_image`, `gvplot`, `to_gv` | ✓ | ✓ | ✓ |
| Makie plots: `plot_model_coef`, `plot_chains`, `trankplot`, `pairplot`, `getellipsepoints` | ✓ | ✓ | ✓ |

**Used by one project only:**

| Project | Functions |
|---|---|
| CmdStan | `fit_summary` (104 calls, 21 notebooks), `create_ges_dag` (1) |
| DHMC | `dhmc_sample`, `dhmc_summary`, `dhmc_quap`, `transformation`, `tree_summary`, `loglik_terms` (defined in the notebooks), `OrderedVector`, `draws_array` (1) |
| Turing | `turing_sample`, `turing_summary`, `turing_quap`, `sampler_summary`, `turing_model` (1) |

**Used by DHMC and Turing, but not by CmdStan:**

* `Regression`, `compare_with_stan`, `pointwise_loglik`, and the five `*_lpmf`
  functions.
* In the CmdStan notebooks, `*_lpmf` appears only inside Stan program text.

**Defined but never called in any notebook:**

* `lin`, `create_pcalg_cmi_dag`, `quap_summary`, `compare_posteriors`,
  `dhmc_elapsed`, `turing_elapsed`.
* `compare_posteriors`, `dhmc_elapsed` and `turing_elapsed` are called
  internally by `compare_with_stan`.
* The rest of the unused names are internal helpers.

### 1.4 Data files

The notebooks read 25 datasets, all of them through `sr_datadir`. The support
packages hold the versions the v5 results were produced with. Compared with
StatisticalRethinking.jl's `data/`, they fall into four groups.

* **Identical** (6): Howell1, WaffleDivorce, cars, cherry_blossoms, milk,
  rugged.
* **Different format only** (11): Hurricanes, Kline, Kline2, Primates301,
  Trolley, UCBadmit, bangladesh, chimpanzees, nettle, reedfrogs, tulips.
  * StatisticalRethinking.jl quotes the strings and writes missing values as
    `NA`. The support packages leave strings unquoted and leave missing values
    empty.
  * `Kline.csv` differs only in its line endings.
  * Swapping the two versions changes how `CSV.read` sees missing values
    (`chimpanzees.recipient`, `Primates301`), unless the notebooks pass
    `missingstring = "NA"`.
* **Only in the support packages** (6): Boxes, Moralizing_gods, Panda_nuts,
  Primates301_tree, kl_dyads, kl_households.
* **Present in both, under a different name** (2):
  * `Lynx_Hare.csv` and StatisticalRethinking.jl's `lynx_hare.csv`. The two
    names clash on macOS's case-insensitive file system.
  * `islandsDistMatrix.csv` and StatisticalRethinking.jl's
    `islandDistMatrix.csv`. The column headers also differ: full island names
    versus abbreviations.

## 2. Target layout

### 2.1 StatisticalRethinking.jl v6.0.0

```
StatisticalRethinking.jl/
  data/                  all datasets (section 3)
  src/
    StatisticalRethinking.jl
    general/             hpdi, PI, link, estimparam, meanlowerupper, simulate,
                         logprob, model_summary, summary_value, scale (scale_df_cols!)
    rethinking/          sim_happiness, create_observation_matrix, sim_train_test,
                         lppd, psis (psisloo, waic, pk_qualify), sample_dataframe,
                         compare_models + generic loglik
    interface.jl         generic functions the support packages add methods to
    notebook/layout.jl   notebook_layout, default_figure_resolution
    causal/              dag_types, dag, stubs
    plotting/stubs.jl    plot_model_coef (incl. the Vector{Pair{String,DataFrame}} method),
                         plot_chains, trankplot, pairplot, getellipsepoints
    utilities/           bin_vector, rank_vector
  ext/
    MakieExt.jl          (weakdep Makie)
    CausalInferenceExt.jl (weakdeps CausalInference, MetaGraphs)
    GraphVizExt.jl       (weakdeps GraphViz, CairoMakie)
    CmdStanExt.jl        (weakdep CmdStan): posterior_df / fit_summary / distr /
                         loglik for StanResult and QuapResult, and
                         plot_model_coef(::Vector{<:StanResult}, ...)
  test/                  the support packages' test_general, test_rethinking,
                         test_dag, test_PC_and_FCI, test_makie, test_cmdstan
```

**`interface.jl`.** It declares the generic functions that every project calls
and that the support packages add methods to:

* `posterior_df`
* `loglik`
* `pointwise_loglik`
* `distr`
* `fit_summary`

These are empty `function f end` declarations with their docstrings. They
replace the stubs and error hints that each support package carries now.

**Why CmdStan becomes an extension of StatisticalRethinking.jl.**

* `posterior_df`, `fit_summary`, `distr` and `loglik` for Stan results are
  used in all three projects:
  * the CmdStan notebooks use them throughout;
  * the DHMC and Turing notebooks use them in their `compare_stan` cells, after
    `using CmdStan`.
* That fits the rule for shared code.
* It also removes the two copies in the DHMC and Turing `CmdStanExt`.

**Exports.**

* Everything listed in section 1.3 as used by all three projects is exported.
* The package re-exports CSV, DataFrames, Distributions, StatsBase,
  Statistics, Random, LinearAlgebra, NamedArrays, KernelDensity, LaTeXStrings,
  Graphs and the StatsFuns functions the notebooks use (`logistic`,
  `logsumexp`, `log1pexp`, `softmax`, `logaddexp`, `log1mexp`).

**Dependencies.**

* Kept or added: CSV, DataFrames, Distributions, StatsBase, Statistics,
  Random, LinearAlgebra, NamedArrays, KernelDensity, LaTeXStrings, Graphs,
  PSIS, StatsFuns, CategoricalArrays, DocStringExtensions, Reexport.
* Weak dependencies: Makie, CairoMakie, CausalInference, MetaGraphs, GraphViz,
  CmdStan.
* Dropped: Requires, MCMCChains, MonteCarloMeasurements, Optim,
  ParetoSmoothedImportanceSampling, StructuralCausalModels, PrettyTables,
  NamedTupleTools, Parameters, OrderedCollections, Tables, Unicode, Dates,
  Documenter (from the main deps), Test (from the main deps).
* Julia compat: `1.11`, the same as the notebook projects.

**Removed.**

* All of the v5 `src/`, including `src/require/`.
* The old `test/`, `research/` and `TODO.md`.
* `data/2023/` (section 3).

### 2.2 StatisticalRethinkingCmdStanPlutoSupport (next version 0.3.0)

* Depends on `StatisticalRethinking = "6"` and CmdStan, and does
  `@reexport using StatisticalRethinking, CmdStan`.
* Its own code becomes small: it loads CmdStan, so StatisticalRethinking.jl's
  CmdStanExt is always active.
* Candidates to keep in the package itself: `create_ges_dag`, if it is not
  kept with the other DAG functions (decision D4), and any CmdStan notebook
  helpers added later.
* Without its own code, the package is the "environment" package for the
  CmdStan notebooks: one `using` that brings in StatisticalRethinking.jl,
  CmdStan and the right compat bounds. That is worth keeping, so the
  notebooks stay unchanged.
* Its `data/`, `general/`, `rethinking/`, `causal/`, `plotting/`, `utilities/`,
  `notebook/`, `stan/` and `ext/` all go.

### 2.3 StatisticalRethinkingDHMCPlutoSupport (next version 0.2.0)

* Depends on `StatisticalRethinking = "6"` and does
  `@reexport using StatisticalRethinking`, plus DynamicHMC and friends, as
  now.
* Keeps the `dhmc/` sources:
  * `DHMCResult`, `dhmc_sample`, `dhmc_summary`, `tree_summary`,
    `draws_array`, `dhmc_elapsed`;
  * `DHMCQuap`, `dhmc_quap`;
  * `Regression` with `transformation`;
  * `OrderedVector`;
  * `posterior_df(::DHMCResult)`, `posterior_df(::DHMCQuap)`,
    `pointwise_loglik(f, ::DHMCResult)`.
* Keeps `compare_with_stan` in a slimmer `ext/CmdStanExt.jl`. It only times
  the DHMC run against Stan; the Stan-result methods now come from
  StatisticalRethinking.jl.
* Drops everything listed in section 2.2 as going, and its copies of
  `summary_value`, `compare_models` and the CmdStan methods.

### 2.4 StatisticalRethinkingTuringPlutoSupport (next version 0.2.0)

This mirrors the DHMC package.

* Keeps the `turing/` sources:
  * `turing_sample`, `turing_summary`, `sampler_summary`, `turing_elapsed`;
  * `TuringQuap`, `turing_quap`;
  * `Regression` with `turing_model`;
  * `posterior_df(::Chains)`, `posterior_df(::TuringQuap)`,
    `pointwise_loglik` for Turing.
* Keeps its `compare_with_stan` extension.
* Re-exports Turing, `MCMCChains.Chains` and `replacenames`.

### 2.5 Code shared by DHMC and Turing only

The rule says that shared code must be used by all three projects. Three
pieces of code are shared by DHMC and Turing but not used by CmdStan.

| Code | Recommendation |
|---|---|
| `*_lpmf` (5 functions, identical in both) | Move to StatisticalRethinking.jl v6 as Julia versions of Stan's log mass functions. One copy is better than two, and they are sampler-independent. This is a documented exception to the rule (decision D1). |
| `compare_posteriors` (same function, different default labels) | Move to StatisticalRethinking.jl v6 with the labels as a required argument. Each `compare_with_stan` passes its own labels. Also an exception (D1). |
| `compare_with_stan` | Keep one copy per package: its timing uses `dhmc_elapsed` or `turing_elapsed`. |

## 3. Data

1. Make the 25 files the notebooks read the reference versions. Copy the
   support-package versions over StatisticalRethinking.jl's `data/`:
   * the 11 files that differ only in format;
   * the 6 files missing from StatisticalRethinking.jl;
   * the 2 files StatisticalRethinking.jl has under another name (step 2).

   These are the files the v5 results were produced with, so the notebook
   numbers stay the same.
2. Name clashes:
   * Keep `Lynx_Hare.csv` and remove `lynx_hare.csv`; the names clash on macOS.
   * Keep `islandsDistMatrix.csv` (the notebooks use it) and remove
     `islandDistMatrix.csv`.
3. Keep the other StatisticalRethinking.jl datasets, even though the notebooks
   do not read them yet:
   * AMTL, Achehunting, AustinCats, …;
   * the `.rda` files;
   * `homeworkch3.R`.

   They belong to the book's `rethinking` package and are useful for the
   practice problems.
4. Remove `data/2023/`: it is an older copy, and the git history keeps it.
5. Add `data/README.md`, listing each file, the book chapter that uses it, and
   the CSV conventions:
   * `;` as the delimiter;
   * missing values written as empty fields;
   * no quoting.
6. `sr_datadir(parts...)` keeps its current form,
   `normpath(joinpath(@__DIR__, "..", "data", parts...))`. Since the support
   packages re-export StatisticalRethinking.jl, the notebooks' existing
   `sr_datadir("Howell1.csv")` calls now resolve to StatisticalRethinking.jl's
   `data/`.

## 4. Order of work

Each step leaves all three notebook projects running.

1. **StatisticalRethinking.jl, branch `v6`.**
   * Set the version to 6.0.0.
   * Replace `src/` with the shared code from section 2.1, taken from the
     CmdStan support package: it is the reference copy. Also add the DHMC and
     Turing `plot_model_coef` DataFrame method and `interface.jl`.
   * Move the three shared extensions over and add `CmdStanExt.jl`.
   * Update `data/` (section 3).
   * Bring over the support packages' shared tests and make
     `Pkg.test("StatisticalRethinking")` pass, with and without CmdStan.
2. **CmdStan support package, branch `v0.3`.**
   * Depend on StatisticalRethinking.jl through `[sources]` (a path to
     `../StatisticalRethinking`) until v6 is registered.
   * Delete the moved code and run its tests.
   * Run the CmdStan notebooks in full (`test/runtests.jl`) and compare them
     with the v5 results.
3. **DHMC and Turing support packages, the same way.**
   * Then run all DHMC and Turing notebooks with `SRP_STAN=true`.
   * The `*_cmp.csv` and `*_time.csv` files in StatisticalRethinking.jl's
     `results/` are the reference. The z values should not change, since the
     models and seeds are the same.
4. **Notebooks.**
   * Changes are needed only where names change. With the re-export, a
     notebook's `using StatisticalRethinkingXPlutoSupport` cell stays as it is.
   * Check that no notebook relied on a function that was dropped (the
     "never called" list in section 1.3).
5. **Register, in this order:**
   1. StatisticalRethinking.jl v6.0.0. It is breaking, so the release notes say
      "breaking" and list the removed v5 functions.
   2. The three support packages, each with compat
      `StatisticalRethinking = "6"`.
   3. Remove the temporary `[sources]` entries before each support package is
      registered.
6. **Docs and READMEs.**
   * The StatisticalRethinking.jl README describes v6 as the shared base:
     "data and shared functions; the support packages add the sampler".
   * Each support README shrinks to its sampler-specific functions.
   * `docs/` (Documenter) documents the v6 API.
   * The note for rethinking-2ed-julia users (pin `=4.4.4`) stays.

## 5. Open decisions

* **D1.** Move the `*_lpmf` functions and `compare_posteriors` into
  StatisticalRethinking.jl v6 although CmdStan does not use them (recommended),
  or keep a copy in both the DHMC and Turing packages?
* **D2.** Keep StatisticalRethinkingCmdStanPlutoSupport as a thin package that
  re-exports StatisticalRethinking.jl and CmdStan (recommended), or retire it
  and let the CmdStan notebooks run `using StatisticalRethinking, CmdStan`?
* **D3.** The 11 datasets that differ in format: use the support-package
  versions as the reference (recommended, since the results were produced with
  them), or keep StatisticalRethinking.jl's `NA` versions and add
  `missingstring = "NA"` to the notebooks?
* **D4.** Functions that no notebook calls:
  * the exported names `lin`, `create_pcalg_cmi_dag`, `quap_summary`;
  * `create_ges_dag`, which only one CmdStan notebook calls.

  Drop them, or keep them with the other DAG and summary functions?
* **D5.** The Turing support package's registration (General#180497) is due to
  merge on 17 December. Register its v0.1.0 first and start this refactor
  afterwards (recommended), so v0.1.0 matches the v5 results?
