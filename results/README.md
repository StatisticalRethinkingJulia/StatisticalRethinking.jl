# Results of the notebook runs

The per-chapter tables in the package README (`../README.md`) come from these files. Every SR2 notebook of StatisticalRethinkingDHMCPluto (`dhmc/`) and StatisticalRethinkingTuringPluto (`turing/`) was run with the Stan comparison on (`SRP_STAN=true`), on one Apple Silicon Mac with Julia 1.13.4 and CmdStan 2.40, on 14 December 2026.

Per notebook (named by its number, e.g. `05.1`):

* `<nb>_cmp.csv`: `compare_posteriors` of every model: posterior mean and sd of each parameter with DynamicHMC or Turing and with Stan, and z = (mean − mean_Stan) / sd_Stan.
* `<nb>_time.csv`: `stan_timing`: elapsed seconds of the DynamicHMC or Turing run (`dhmc_s`, `turing_s`), of the CmdStan run (`stan_s`), Stan's own time for its 4 chains summed (`stan_chains_s`) and compiling the Stan program (`stan_compile_s`).
* `<nb>_nb.txt`: elapsed seconds of the whole notebook.

Notebooks without models have only `_nb.txt`.

To run them again, with both projects and their support packages cloned in `~/.julia/dev`:

```
./runall.sh ~/.julia/dev/StatisticalRethinkingDHMCPluto dhmc
./runall.sh ~/.julia/dev/StatisticalRethinkingTuringPluto turing
```

`runall.sh` skips notebooks that already have results; delete the folder for a fresh run. `collect.jl` runs one notebook and writes its files. `chapters.jl` builds the per-chapter table; run it with a project that has CSV.jl and DataFrames.jl, e.g. `julia --project=$HOME/.julia/dev/StatisticalRethinkingDHMCPluto chapters.jl`. It also counts the fixed and open items per chapter in StatisticalRethinkingCmdStanPluto's `docs/Todo.md`.
