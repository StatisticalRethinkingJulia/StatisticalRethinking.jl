# Generic functions that the notebooks of all three projects call. Their methods are in the
# extension of each sampler: CmdStanExt (`using CmdStan`), DynamicHMCExt (`using DynamicHMC`)
# and TuringExt (`using Turing, MCMCChains`).

"""
    posterior_df(result) -> DataFrame

The draws of `result` as a `DataFrame` with one column per parameter element
(`"mu"`, `"b.1"`, …), chains stacked. `model_summary`, `estimparam` and the
plotting functions work on this layout.

Methods:
* `StanResult`, `QuapResult`: the CmdStanExt extension (`using CmdStan`).
* `DHMCResult`: the DynamicHMCExt extension (`using DynamicHMC`).
* `Chains`: the TuringExt extension (`using Turing, MCMCChains`).
* `DHMCQuap`, `TuringQuap`: draws from the quadratic approximation.
"""
function posterior_df end

"""
    fit_summary(fit::StanResult, pars = nothing; kwargs...) -> DataFrame

CmdStan's `stansummary` of `fit` as a `DataFrame`, restricted to `pars`
(Symbols or Strings) when given. A name selects the scalar of that name and
every element of a container (`:b` selects `"b[1]"`, `"b[2]"`, …). Names
that are not in the summary are ignored. Keywords go to `stan_summary`
(e.g. `percentiles = [5.5, 50, 94.5]`).

Replaces v10's `describe(m, [:a, :b])`. Defined by the CmdStanExt extension:
needs `using CmdStan`.
"""
function fit_summary end

"""
    distr(q)

A quadratic approximation as a Distributions.jl distribution: `Normal` for a
model with one parameter, otherwise `MvNormal` over the parameters of `q` (in
the order of `q`'s names).

Methods:
* `QuapResult`: the CmdStanExt extension (`using CmdStan`).
* `DHMCQuap`, `TuringQuap`: the results of `dhmc_quap` and `turing_quap`.

### Example
```julia
q = quap(m; data, init)
lines!(x, pdf.(distr(q), x))
```
"""
function distr end

"""
    pointwise_loglik(f, result) -> Matrix{Float64}

The pointwise log likelihood, draws × observations, of a DynamicHMC or Turing
result, for `compare_models`, `psisloo` and `waic`. The methods are in the DynamicHMCExt
extension (`using DynamicHMC`) and the TuringExt extension (`using Turing, MCMCChains`).
"""
function pointwise_loglik end

# The functions whose methods are in an extension, with the packages that load it
const EXTENSION_FUNCTIONS = (
    CmdStanExt = ("CmdStan.jl", "using CmdStan",
        (:posterior_df, :fit_summary, :distr, :loglik, :compare_with_stan, :cmdstan_info)),
    DynamicHMCExt = ("DynamicHMC.jl", "using DynamicHMC",
        (:posterior_df, :pointwise_loglik, :dhmc_sample, :draws_array, :dhmc_summary,
         :tree_summary, :dhmc_quap, :transformation, :OrderedVector)),
    TuringExt = ("Turing.jl", "using Turing, MCMCChains",
        (:posterior_df, :pointwise_loglik, :turing_sample, :draws_array, :turing_summary,
         :sampler_summary, :turing_elapsed, :turing_quap, :turing_model)),
)

# A MethodError for a function of an extension that isn't loaded says how to load it.
function extension_error_hint(io, exc, argtypes, kwargs)
    f = exc.f
    f isa Function && parentmodule(f) === (@__MODULE__) || return
    for (ext, (package, load, functions)) in pairs(EXTENSION_FUNCTIONS)
        nameof(f) in functions && Base.get_extension((@__MODULE__), ext) === nothing || continue
        print(io, "\n$(nameof(f)) has methods for $package once it is loaded: run `$load` first.")
    end
end

export
    posterior_df,
    fit_summary,
    distr,
    pointwise_loglik
