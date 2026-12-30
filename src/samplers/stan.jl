# CmdStan.jl: functions of the CmdStanExt extension, which `using CmdStan` loads.

"""
    compare_with_stan(name, prog, data, post; sampler = nothing, method = Sample(),
                      params = Symbol.(names(post)), kwargs...)
        -> (comparison, timing, fit, model)

Compile the Stan program `prog` and run it with CmdStan.jl (`kwargs` go to
`stan`, e.g. `seed` or `init`), then compare its posterior with the DynamicHMC or
Turing.jl draws `post` (see [`compare_posteriors`](@ref)).

* `comparison`: the `compare_posteriors` table, with a first column `model = name`.
* `timing`: a NamedTuple of elapsed seconds, a row of a timing table:
  * `dhmc_s` or `turing_s`: the run of `post`, chains one after another (`dhmc_elapsed(post)` or
    `turing_elapsed(post)`; `missing` when `post` has no time, e.g. draws from a quadratic
    approximation).
  * `stan_s`: the CmdStan run, chains in parallel.
  * `stan_chains_s`: Stan's own time of the chains (warmup and sampling), summed:
    the time the chains would take one after another, as `dhmc_s` and `turing_s`.
  * `stan_compile_s`: compiling the Stan program; close to 0 when CmdStan.jl
    reuses an executable it built earlier.
* `fit`: the CmdStan.jl result; `model`: the compiled `StanModel`.

`sampler`, `"dhmc"` or `"turing"`, says where `post` comes from. By default that is read from
the metadata that `posterior_df` adds to the draws or, without it, from the sampler that is
loaded.

`prog` can also be a `StanModel`, for example the `model` of an earlier result, to compare
several fits of one program without compiling it again.

Needs `using CmdStan` and a CmdStan installation.
"""
function compare_with_stan end

"""
    cmdstan_info()

The versions of StatisticalRethinking.jl and CmdStan.jl, and the CmdStan installation CmdStan.jl
uses, as a NamedTuple; e.g. for a bug report.

`cmdstan_home` and `cmdstan_version` are `nothing` when no CmdStan installation
is set (see `cmdstan_home()` of CmdStan.jl).

```julia
julia> cmdstan_info()
(statisticalrethinking = v"7.0.0", cmdstan_jl = v"7.0.3",
 cmdstan_home = "/Users/me/cmdstan-2.40.0", cmdstan_version = v"2.40.0")
```

Needs `using CmdStan`.
"""
function cmdstan_info end

# The sampler of a table of draws: "dhmc" or "turing"
function draws_sampler(post::DataFrame)
    for s in ("dhmc", "turing")
        "$(s)_elapsed" in metadatakeys(post) && return s
    end
    loaded = [s for (s, ext) in ("dhmc" => :DynamicHMCExt, "turing" => :TuringExt)
              if !isnothing(Base.get_extension(@__MODULE__, ext))]
    length(loaded) == 1 && return only(loaded)
    throw(ArgumentError("the draws don't say which sampler made them: add " *
        "`sampler = \"dhmc\"` or `sampler = \"turing\"`"))
end

export
    compare_with_stan,
    cmdstan_info
