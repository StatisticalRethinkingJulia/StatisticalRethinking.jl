# Testing the notebooks

Each notebook project has a test script, `test/runtests.jl`, that runs its notebooks from top to bottom, each in its own Julia process, and records one test per notebook. It works the same way in the CmdStan, DHMC and Turing projects.

The test checks that every cell runs without an error. It does not check plots or interactive behaviour, and it does not compare results; those comparisons are in [Results per chapter](@ref).

## Running the test

Run it from the project's folder. This example uses the CmdStan project; for the others, replace `CmdStan` by `DHMC` or `Turing`:

```
$ cd ~/.julia/dev/StatisticalRethinkingCmdStanPluto
$ julia --project=. test/runtests.jl
```

This runs all notebooks of the project, which can take an hour or more. The first line shows how many notebooks were selected and where their logs are; the results follow when all of them have finished:

```
Running 2 notebooks, 4 at a time (logs in /var/folders/.../jl_O4vYbS).
ok           77s  SR2/00-Preface.jl
ok           84s  SR2/02-Small Worlds and Large World.jl
Test Summary: | Pass  Total  Time
Notebooks     |    2      2  0.0s
```

A notebook that fails is marked `FAILED` or `TIMED OUT`, with the path of its log and, if there is one, the start of the error message.

## The SRP variables

Environment variables control the run:

| Variable | Meaning | Default |
|:--|:--|:--|
| `SRP_NOTEBOOKS` | which notebooks to run | all |
| `SRP_NTASKS` | number of notebooks run at the same time | 4 |
| `SRP_TIMEOUT` | seconds allowed per notebook | 2400 |
| `SRP_STAN` | `true`: also run the Stan comparisons (DHMC and Turing only) | `false` |

Put them in front of the command to set them for that run only. The examples below are run from the project's folder.

### SRP\_NOTEBOOKS: select notebooks

A notebook runs if its path below `notebooks/` contains the given text. Upper and lower case matter. Several texts are separated by commas; a notebook then needs to match only one of them.

One notebook:

```
$ SRP_NOTEBOOKS="SR2/09.4" julia --project=. test/runtests.jl
```

All notebooks of chapter 9:

```
$ SRP_NOTEBOOKS="SR2/09" julia --project=. test/runtests.jl
```

Chapters 4, 5 and 11:

```
$ SRP_NOTEBOOKS="SR2/04,SR2/05,SR2/11" julia --project=. test/runtests.jl
```

Only the causal inference notebooks (CmdStan project):

```
$ SRP_NOTEBOOKS="CausalInference/" julia --project=. test/runtests.jl
```

Include the folder, as in `SR2/14`: the text `14` alone matches any path with 14 in it. If no notebook matches, the script stops with an error. A text in a list that matches nothing is not reported as long as another one does match, so check the number of notebooks on the first line.

### SRP\_NTASKS: notebooks at the same time

Each notebook is a separate Julia process, so running fewer at a time needs less memory. Turing notebooks need the most; on a computer with 16 GB, use 2:

```
$ SRP_NTASKS=2 julia --project=. test/runtests.jl
```

One at a time, e.g. when the timings matter:

```
$ SRP_NTASKS=1 SRP_NOTEBOOKS="SR2/13" julia --project=. test/runtests.jl
```

### SRP\_TIMEOUT: time per notebook

A notebook that takes longer is stopped and counts as a failure. Chapter 14 is by far the slowest; on a slow computer, its Turing version can need more than the default. This allows 90 minutes:

```
$ SRP_TIMEOUT=5400 SRP_NOTEBOOKS="SR2/14" julia --project=. test/runtests.jl
```

### SRP\_STAN: compare with Stan

The DHMC and Turing notebooks list the Stan version of their models, but do not run it unless `SRP_STAN` is `true`. That needs CmdStan.jl in Julia's default environment (add it once with `julia -e 'using Pkg; Pkg.add("CmdStan")'`) and a [CmdStan](https://mc-stan.org/docs/cmdstan-guide/installation.html) installation:

```
$ SRP_STAN=true SRP_NOTEBOOKS="SR2/08" julia --project=. test/runtests.jl
```

`SRP_STAN` is read by the notebooks themselves, so it also works in Pluto, where you can see the comparison:

```
$ SRP_STAN=true julia -e 'using Pluto; Pluto.run()'
```

Or set `compare_stan` to `true` in a notebook's `compare_stan` cell. The notebooks of the CmdStan project always run Stan and ignore `SRP_STAN`.

### From the Julia REPL

Where the shell has no `NAME=value command` form, as on Windows, set the variables in Julia. Start it with `julia --project=.` in the project's folder:

```julia
withenv("SRP_NOTEBOOKS" => "SR2/04,SR2/05", "SRP_NTASKS" => "2") do
    include("test/runtests.jl")
end
```

## On GitHub

Each project's *Notebooks* workflow runs the same script every Monday, and can be started by hand from the project's Actions page. The DHMC and Turing workflows use `SRP_NOTEBOOKS` to split the notebooks over four parallel jobs. A run started by hand there skips chapter 14, unless its `chapter14` box is checked.

## Tests of the packages

StatisticalRethinking.jl has its own tests, of its data, its own functions and the use of each sampler. The tests of the shared functions are in [StatBookSuiteTools.jl](https://github.com/StatisticalRethinkingJulia/StatBookSuiteTools.jl). Run them with Julia's package manager, e.g.:

```julia
using Pkg
Pkg.test("StatisticalRethinking")
```
