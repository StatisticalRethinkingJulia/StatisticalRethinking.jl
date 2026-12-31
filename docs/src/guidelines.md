# Guidelines for a book suite

A *book suite* is the set of Julia packages and Pluto notebook projects that work through one book. There are four: Statistical Rethinking (SR), Regression and Other Stories (ROS), Bayesian Workflow (BW) and ARM (Data Analysis Using Regression and Multilevel/Hierarchical Models).

These guidelines describe how a suite is put together, so that they look and work the same. SR is the reference: where a guideline leaves something open, do what the SR repositories do.

!!! note
    Each suite used to have a third layer: a support package per sampler. Their code is now in the base packages, as extensions, and the notebooks no longer use the support packages.

[Templates](#Templates) lists the files to copy.

## The parts of a suite

A suite has four repositories in one GitHub organization:

| Part | Number | SR example | Registered |
|:--|:-:|:--|:-:|
| Base package | 1 | StatisticalRethinking.jl | yes |
| Notebook project | 3, one per sampler | StatisticalRethinking**X**Pluto.jl | no |

**X** is the sampler: `CmdStan`, `DHMC` (DynamicHMC.jl) or `Turing`.

A notebook project depends on the base package and on the package of its sampler.

Below, `ORG` is the organization, `BASE` the base package, `NB` a notebook project and `PKG` any package.

### What goes where

**Base package.** Everything the three notebook projects share:

* the book's datasets, in `data/`, and one function that returns their path (`sr_datadir`); `data/README.md` lists the datasets, with their contents, original sources and license;
* the functions that only this suite uses;
* the exports: the base package loads StatBookSuiteTools.jl and exports the functions that its notebooks use;
* the documentation of the suite as a whole.

**Shared package.** [StatBookSuiteTools.jl](https://github.com/StatisticalRethinkingJulia/StatBookSuiteTools.jl) holds the functions that at least two suites use: summaries, intervals, model comparison, plotting, and the code for each sampler. It has nothing for one book. While it is at version 0.x, a change in results or behaviour gets a new minor version. A base package allows one minor version in `[compat]`, and moves to the next when its notebooks have been checked. ARM and SR use it; ROS and BW still have their own copies and follow.

Code that needs a heavy package (a sampler, Makie, CausalInference, …) is a package extension in `ext/`, with a documented stub in `src/`:

* The extension of a sampler loads with that sampler's package: `using CmdStan`, `using DynamicHMC`, or `using Turing, MCMCChains`.
* An extension can only load the packages that trigger it and the dependencies of the package it belongs to. So the smaller packages a sampler extension needs (ForwardDiff, TransformVariables, Optim, …) are ordinary dependencies.
* An extension can't export names. Each function it adds has a stub in `src/samplers/`, with the docstring and the `export`. The result types are there too, and code that needs no sampler, such as the summary of a table of draws.
* An error hint says which package to load when a function is called without its sampler (`EXTENSION_FUNCTIONS` in `src/interface.jl` of StatBookSuiteTools.jl).

**Notebook project.** The notebooks, their environment and the test script. A function that more than one notebook needs belongs in a package.

Two rules keep the packages clean:

* Every function in a base package is used by its notebooks, helps to run or check them (such as `cmdstan_info`), or is a documented shortcut for readers' own models (such as `Regression`). Remove the rest.
* Code that more than one extension needs goes in `src/`.

### Registration

The base package is registered in Julia's General registry, the notebook projects are not. A notebook project uses the registered version. `[sources]` entries that point to a local folder are only for the time before the first registration.

## Notebooks

* **Location:** `notebooks/<book>/`, with the chapter or section number first in the file name (`08-Conditional manatees.jl`, `09.4-Easy HMC.jl`). Other collections get their own folder next to it.
* **Environment:** each notebook starts with `Pkg.activate(expanduser("~/.julia/dev/NB"))`, so all notebooks share the project's environment.
* **Loading:** one `using` line with the base package and the packages of the sampler, which load its extension, plus `using CairoMakie` for the plots. For example `using StatisticalRethinking, DynamicHMC, TransformVariables`; see [Using a sampler](@ref).
* **Same notebooks in each project:** the CmdStan project is the reference, checked against the book's own code. The DHMC and Turing projects translate its models, under the same file names.
* **Format:** the files are as Pluto itself saves them, with the same Pluto version in all three projects (now 1.1.2); see [File format](#File-format).
* **Records:** open differences from the book go in `docs/Todo.md`. When an item there is closed, also update the base package's *Open items* page. How Stan constructs map to the sampler goes in `docs/Translation.md` (DHMC and Turing).

### File format

The first lines of a notebook file name the Pluto version that saved it (`# v1.1.2`). Move to a new Pluto version in all three projects at the same time, in pull requests that change nothing else: Pluto may also store cells in another order in the file, which makes the diffs large. The order shown in the notebook stays the same.

After editing a notebook outside Pluto, load it once with that version. This also saves it:

```julia
using Pluto     # 1.1.2
Pluto.load_notebook("notebooks/SR2/08-Conditional manatees.jl")
```

Then look at the diff: only your own change, the version line and the order of cells may differ. If Pluto warns that the notebook might not have loaded correctly, compare it with the backup file that the warning names, and don't commit that backup.

The test script runs the files as plain Julia scripts, so it doesn't notice these problems:

* **Something defined in two cells.** Pluto refuses this with "Multiple definitions". It also applies to a struct and a method that makes it callable, `(m::M5_1)(θ)`: keep them in one cell. Give a second version of the log density its own name, such as `logp13_4nc(m::M13_4, θ)` for the non-centered m13.4.
* **No blank line between the end of a cell and the next `# ╔═╡` line.** Pluto then drops the last character of the cell, so `end` becomes `en`.

The reverse also happens: a notebook that works in Pluto can fail as a script. Pluto only sees the variables inside a macro call such as `@time` after the notebook has run, and may until then store a cell before the one it depends on. Open and run such a notebook in Pluto, so that it is saved in the right order.

Close the notebooks in Pluto before `git pull`, and reopen them afterwards. An open notebook can write its old version back.

### Show every model

Readers compare the samplers by reading the models side by side. So in the DHMC and Turing projects each model is written out in the notebook, directly below the Stan version it translates:

* **DHMC:** a struct with the data, a method that returns the log density (in the same cell as the struct), and the transformation of the parameters.
* **Turing:** a `@model` function.

Use the same names for data and parameters as the Stan code, and write the priors out. For example, m5.1 of SR, with Stan's `D ~ normal(a + bA * A, sigma)`:

```julia
# DHMC
struct M5_1
    D::Vector{Float64}
    A::Vector{Float64}
end

function (m::M5_1)(θ)
    (; a, bA, sigma) = θ
    # Priors
    lp = logpdf(Normal(0, 0.2), a) + logpdf(Normal(0, 0.5), bA) + logpdf(Exponential(1), sigma)
    # Likelihood
    for i in eachindex(m.D)
        lp += logpdf(Normal(a + bA * m.A[i], sigma), m.D[i])
    end
    lp
end

t5_1 = as((a = asℝ, bA = asℝ, sigma = asℝ₊))
```

```julia
# Turing
@model function m5_1(D, A)
    a ~ Normal(0, 0.2)
    bA ~ Normal(0, 0.5)
    sigma ~ Exponential(1)
    for i in eachindex(D)
        D[i] ~ Normal(a + bA * A[i], sigma)
    end
end
```

Don't hide a model behind a function of the base package, even when many models have the same form. A package may offer such a function as a shortcut for readers' own models, as SR's `Regression` does, but the notebooks don't use it for the book's models.

One definition may serve several models if it is written out in the notebook itself, such as the polynomials of degree 1 to 6 in SR's 07.1.

### Stan in the DHMC and Turing projects

These projects must run without Stan. The Stan version of each model is shown in the notebook, but only runs on request:

* CmdStan.jl is not a dependency of the project. The comparison cells load it, which adds `compare_with_stan`.
* The comparison cells are switched on by one cell, which reads an environment variable:
  ```julia
  compare_stan = get(ENV, "SRP_STAN", "false") == "true"
  ```
* To run them, users add CmdStan.jl to their default environment.

A translation counts as done when its posterior means lie within about 0.1 posterior standard deviation of Stan's. The exceptions are explained on the results page.

### Checking against the book

The CmdStan notebooks are compared with the book's R code, code box by code box: numbers, tables and figures. Record in `docs/Todo.md`:

* the values of the notebook and of R, side by side;
* the versions of R, the book's R package and CmdStan;
* the boxes that were not run in R, and why.

Say whether a difference is only sampling noise or has another cause, such as sampling where the book uses `quap()`.

## Testing

### Packages

Each package has tests of its own functions in `test/`. They run in CI on the oldest supported Julia version (1.11) and on the current one. Tests that need CmdStan run only when `CMDSTAN` is set.

### Notebook projects

`test/runtests.jl` runs each notebook from top to bottom in its own Julia process, and records one test per notebook. Environment variables control the run. Each suite has its own prefix (`SRP_`, `ROS_`, `BWP_`); the rest of the name and its meaning are the same:

| Variable | Meaning | Default |
|:--|:--|:--|
| `SRP_NOTEBOOKS` | only notebooks whose path contains this text; several texts separated by commas | all |
| `SRP_NTASKS` | notebooks run at the same time | 4 |
| `SRP_TIMEOUT` | seconds per notebook | 2400 |
| `SRP_STAN` | `true`: also run the Stan comparisons (DHMC and Turing) | `false` |

The script stops with an error when no notebook matches, so that a typing error can't look like a passed test. Empty texts, such as after a trailing comma, are ignored.

The logs are kept after the run (`mktempdir(; cleanup = false)`). Without that, Julia deletes them when it exits, and a failed run on GitHub has nothing to upload.

The test shows that a notebook runs as a script, not that Pluto accepts it; see [File format](#File-format).

The variables are explained, with examples, on one page in the base package's documentation, for all three projects ([Testing the notebooks](https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/dev/testing/)).

## READMEs

A README is a summary: what the repository is, how to use it, and where to read more. Long lists, results and function references go in the documentation.

| Section | Base | Notebooks |
|:--|:-:|:-:|
| Badges: CI (or Notebooks) | ✓ | ✓ |
| Badges: documentation, coverage | ✓ | |
| Purpose, or a short introduction | ✓ | ✓ |
| The projects (table: project, sampler) | ✓ | |
| Usage, or Running the notebooks | ✓ | ✓ |
| Using the base package on its own | ✓ | |
| Using Pluto's package management | | ✓ |
| Notebooks | | ✓ |
| Documentation (links to the main pages) | ✓ | |
| Testing (one paragraph, with a link) | | ✓ |
| License | ✓ | ✓ |
| Acknowledgements | ✓ | ✓ |
| Questions and issues | ✓ | |
| References | ✓ | |

Make clear what a user has to install. Readers of the book install a notebook project, and that brings in the base package and the sampler.

### License

Every repository has an MIT `LICENSE.md`, with the organization as the copyright holder, and a License section that keeps code and data apart:

* base: "The code in this package is released under the MIT License. The data files in `data/` come from … and remain under the terms of their original sources; data/README.md names the sources."
* notebooks: "The code in this project is released under the MIT License. The datasets come with BASE and remain under the terms of their original sources."

The License section is also on the home page of the documentation site.

## Documentation

The base package has a Documenter.jl site on GitHub Pages. The notebook projects have none: what concerns them is in the base package's documentation.

Its pages are: Home, Using a sampler, Results per chapter, Open items per chapter, Testing the notebooks, Acknowledgements, References and Functions.

* **Home** has the same text as the README where the two overlap. Change both together.
* **Functions** documents every exported function. `checkdocs = :exports` in `docs/make.jl` makes the build fail when one is missing.

### Setting up a site

1. `docs/Project.toml`: Documenter, the package, and the packages that activate its extensions, each with a compat entry.
2. `docs/make.jl`: load those packages, and list the extensions in `modules`. Documenter only finds docstrings in the modules listed there:
   ```julia
   using PKG, Documenter
   using PKG: StatBookSuiteTools
   using CmdStan   # activates the CmdStan extension

   makedocs(
       sitename = "PKG.jl",
       modules = [PKG, StatBookSuiteTools, Base.get_extension(StatBookSuiteTools, :CmdStanExt)],
       checkdocs_ignored_modules = [StatBookSuiteTools],
       checkdocs = :exports,
       repo = Remotes.GitHub("ORG", "PKG.jl"),
       format = Documenter.HTML(prettyurls = haskey(ENV, "GITHUB_ACTIONS"), edit_link = "main"),
       pages = ["Home" => "index.md", "Using a sampler" => "samplers.md",
           "Functions" => "functions.md"],
   )
   deploydocs(repo = "github.com/ORG/PKG.jl.git", devbranch = "main", push_preview = true)
   ```
3. Add a `docs` job to `CI.yml` and `docs/build/` to `.gitignore`.
4. Push. The first docs job creates the `gh-pages` branch. Then turn on GitHub Pages, once per repository:
   ```bash
   gh api -X POST repos/ORG/PKG.jl/pages -f 'source[branch]=gh-pages' -f 'source[path]=/'
   ```

A push updates the `dev` version of a site; a release adds a version and moves `stable`. READMEs link to `dev`.

`[name](@ref)` only works within one site. Link to another package's function with its full address.

## GitHub setup

### Workflows

| File | Base | Notebooks | Does |
|:--|:-:|:-:|:--|
| `CI.yml` | ✓ | | tests, coverage, documentation |
| `Notebooks.yml` | | ✓ | runs the notebooks, weekly and on demand |
| `TagBot.yml` | ✓ | | tags and releases registered versions |
| `CompatHelper.yml` | ✓ | ✓ | proposes new compat bounds, nightly |
| `dependabot.yml` (in `.github/`) | ✓ | ✓ | updates the GitHub Actions |

The default branch is `main` (`master` in StatisticalRethinking.jl, for historical reasons). Branches are deleted automatically when their pull request is merged.

### Notebooks workflow

* Split the notebooks over about four parallel jobs with a matrix of groups, passed on as `SRP_NOTEBOOKS`. Balance the groups by run time, and check that each notebook is in exactly one group. For the SR Turing project this cut a run from more than 70 minutes to 16.
* Let the jobs share one package cache: `julia-actions/cache` with `include-matrix: false`.
* Run very slow notebooks only in the weekly run, with an input to include them in a manual run.
* GitHub's computers were 2.5 to 3 times slower than the Mac used for development. Set `SRP_TIMEOUT` to about three times the slowest local time.
* Run times on GitHub also differ from run to run: the slowest SR CmdStan notebook took 412 seconds in one run and 972 in the next. Raise `SRP_TIMEOUT` when a notebook comes near it, before one times out.
* Turing notebooks need more memory: `SRP_NTASKS: '2'`.
* Point `TMPDIR` to a folder in the workspace, for the logs, and create it in the first step after the checkout. If it doesn't exist when Julia first runs, the cache step reports "Failed to update registries". Don't use a hidden folder: `upload-artifact` skips those.
* Upload the notebook logs when a run fails.

A push doesn't start this workflow, so the badge shows the last weekly or manual run. After a fix, start one by hand. For a pull request that changes notebooks or the test script, run it on the branch before merging, with the slow notebooks if they changed:

```bash
gh workflow run Notebooks.yml -R ORG/NB.jl --ref main     # or the branch; add -f chapter14=true for SR's slowest notebook
```

A fix in the test script or workflow of one notebook project usually applies to the other two, and to the other suites. Change them together, and update these guidelines and the page on testing when a default changes.

### Keys and secrets

| Name | Where | Used for |
|:--|:--|:--|
| `DOCUMENTER_KEY` | each package; a deploy key with write access, and a secret with the same name | TagBot, CompatHelper |
| `CODECOV_TOKEN` | the organization, once | coverage uploads |

**`DOCUMENTER_KEY`** is needed because a tag or pull request made with GitHub's own token starts no CI, and that token can't push a tag whose commit changes a workflow file. The key is passed on as `ssh:` in `TagBot.yml` and as `COMPATHELPER_PRIV` in `CompatHelper.yml`. A deploy key belongs to one repository, so make one for each package:

```bash
for r in PKG1 PKG2; do K=$(mktemp -d)/key && ssh-keygen -q -t ed25519 -N "" -C DOCUMENTER_KEY -f "$K" && gh repo deploy-key add "$K.pub" -R ORG/$r.jl --title DOCUMENTER_KEY --allow-write && base64 -i "$K" | tr -d '\n' | gh secret set DOCUMENTER_KEY -R ORG/$r.jl && rm "$K" "$K.pub"; done
```

**`CODECOV_TOKEN`** is an organization secret. On codecov.io, also set the organization's upload token to *Not required* for public repositories; otherwise uploads can be refused.

```bash
gh secret set CODECOV_TOKEN --org ORG --visibility all
```

Never put the value of a key or token in a file, an issue or a chat.

## Dependencies

* Every dependency has a compat entry: in each `Project.toml`, for `julia` and the test dependencies too, and in `docs/Project.toml`.
* A compat entry lists only versions that can be installed together with the other dependencies.
* CompatHelper covers the main project and, in the packages, `docs/` (`subdirs = ["", "docs"]`).

What to do with a CompatHelper pull request:

| CI result | Action |
|:--|:--|
| passes | merge it |
| fails because another dependency doesn't allow the new version yet | leave it open, and merge it when CI passes |
| fails in our own code | adapt the code in the same pull request |

Don't close a pull request of the second kind: CompatHelper proposes the same change again in its next run. An example is MetaGraphs 0.9 in StatisticalRethinking.jl, which waits for CausalInference.jl.

CI tests these pull requests with the newest allowed versions, so they can fail while the main branch passes.

## Releases

1. **Is a release needed?** `git diff --stat vX.Y.Z..main` shows what changed since the last one. Changes to only workflows, the README or the license need none. Docstrings, documentation pages and new functions take a patch release. Breaking changes take a new major version (a new minor version for 0.x).
2. Change `version` in `Project.toml`, push, and wait until CI passes.
3. Register by commenting on that commit:
   ```
   @JuliaRegistrator register

   Release notes:

   ...
   ```
   New versions of a registered package are usually merged automatically within half an hour. A new package has a waiting period of three days.
4. TagBot then makes the tag and the GitHub release, and the tag starts the docs job for `stable`. Check all three.

Register the base package before the notebook projects use its new version: a project can only use what is in the registry.

If TagBot made the tag but not the release (error 403, after a commit that changes workflow files), make the release by hand:

```bash
gh release create vX.Y.Z -R ORG/PKG.jl --verify-tag --title vX.Y.Z --notes "..."
```

## Bringing a suite in line

This order worked for SR:

1. Move the data and the code that the notebooks share to the base package, and take what StatBookSuiteTools.jl has from there.
2. Set up the workflows, keys, coverage and compat entries in all repositories.
3. Base package: shorten the README, build the documentation, document all exported functions.
4. Notebook projects: make Stan optional, update the test script, split the workflow.
5. Use the sampler code of StatBookSuiteTools.jl.
6. Release and register the base package, then switch the notebook projects to it.
7. Link everything together, and check the links.

### Checklist

All repositories:

* `LICENSE.md` names the organization; the README has a License section
* base: `data/README.md` names the source of each dataset, or says that it is unknown
* compat entries for every dependency and for `julia`
* Dependabot and CompatHelper
* branches deleted after merging

Packages:

* tests on Julia 1.11 and the current version; coverage upload and badge
* `DOCUMENTER_KEY`, used by TagBot and CompatHelper
* documentation site online, with every exported function and a License section
* registered, tagged and released

Base package:

* holds all data, and the code that only this suite uses
* pages for results, open items and testing
* uses StatBookSuiteTools.jl for the samplers and the other shared functions

Notebook projects:

* use registered packages, without `[sources]`
* all notebooks saved by the same Pluto version, without multiple definitions
* DHMC and Turing: every model written out below its Stan version
* DHMC and Turing: run without CmdStan.jl
* test script accepts lists and fails when nothing matches, and keeps the logs
* `Notebooks.yml` in parallel groups, with a badge
* *Testing* section links to the page in the base documentation

## Templates

| What | File in StatisticalRethinkingJulia |
|:--|:--|
| README, base | [StatisticalRethinking.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinking.jl/blob/master/README.md) |
| README, notebooks | [StatisticalRethinkingTuringPluto.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingTuringPluto.jl/blob/main/README.md) |
| Documentation, base | [StatisticalRethinking.jl/docs](https://github.com/StatisticalRethinkingJulia/StatisticalRethinking.jl/tree/master/docs) |
| Workflows, packages | [StatisticalRethinking.jl/.github](https://github.com/StatisticalRethinkingJulia/StatisticalRethinking.jl/tree/master/.github) |
| Extensions | [StatBookSuiteTools.jl/ext](https://github.com/StatisticalRethinkingJulia/StatBookSuiteTools.jl/tree/main/ext) |
| Workflow, notebooks | [Notebooks.yml](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingTuringPluto.jl/blob/main/.github/workflows/Notebooks.yml) |
| Test script, notebooks | [runtests.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingTuringPluto.jl/blob/main/test/runtests.jl) |
