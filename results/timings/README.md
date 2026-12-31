# Timings of the SR2 models

The tables in [docs/src/timings.md](../../docs/src/timings.md) come from these files. They are the timings of the models that the three projects share, each with CmdStan, DynamicHMC and Turing.

* `<sampler>/<notebook>_runs.csv`: one line for each run. `fit` is the variable the result is assigned to in the notebook, or the name of the model for Stan. `compile_s` is the time Julia takes to compile a DynamicHMC or Turing model at its first run, which is not part of the other times.
* `<sampler>/<notebook>_models.csv`: which fit belongs to which model. The name of the model is the one in the notebook's Stan comparison.
* `stan/<notebook>_builds.csv`: the time to build each Stan program.
* `summary.csv`: one line for each model and sampler, with the medians over the seeds.

Some columns of the runs:

* `total_max_s`: the time of the slowest of the four chains, warmup and sampling together. `total_sum_s` is the sum over the chains.
* `wall_s`: the elapsed time of the whole call.
* `ess_bulk_min`: the smallest bulk effective sample size over the parameters.
* `load_before`: the load of the machine just before the run.

To time all notebooks with one sampler, and then write the tables:

```
$ cd ~/.julia/dev/StatisticalRethinking/results
$ ./timings.sh stan
$ ./timings.sh dhmc
$ ./timings.sh turing
$ julia --project=$HOME/.julia/dev/StatisticalRethinkingDHMCPluto timing_summary.jl
```

`./timings.sh stan 05.1 05.2` runs only those notebooks. A notebook that has results is skipped. This needs CmdStan.jl in the default environment and a CmdStan installation, as the Stan comparison in the notebooks does. With `SR_TIMINGS` set to a folder the files go there, and `SR_REPEATS=1` runs every model once, both for a test.

Run one sampler at a time, with nothing else running. The notebook files are only read.
