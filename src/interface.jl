# Generic functions that the notebooks of all three projects call. Their methods
# for CmdStan.jl results are in the CmdStanExt extension (`using CmdStan`); the
# support packages add methods for their own sampler's results, e.g.
# `posterior_df(::DHMCResult)` or `posterior_df(::Chains)`.

"""
    posterior_df(result) -> DataFrame

The draws of `result` as a `DataFrame` with one column per parameter element
(`"mu"`, `"b.1"`, …), chains stacked. `model_summary`, `estimparam` and the
plotting functions work on this layout.

Methods:
* `StanResult`, `QuapResult`: the CmdStanExt extension (`using CmdStan`).
* DynamicHMC and Turing results: StatisticalRethinkingDHMCPlutoSupport and
  StatisticalRethinkingTuringPlutoSupport.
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
* The DynamicHMC and Turing quadratic approximations: their support packages.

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
result, for `compare_models`, `psisloo` and `waic`. The methods are in
StatisticalRethinkingDHMCPlutoSupport and StatisticalRethinkingTuringPlutoSupport.
"""
function pointwise_loglik end

const CMDSTAN_FUNCTIONS = (:posterior_df, :fit_summary, :distr)

# A MethodError for a CmdStan.jl result says to load CmdStan.jl.
function cmdstan_error_hint(io, exc, argtypes, kwargs)
    f = exc.f
    if f isa Function && nameof(f) in CMDSTAN_FUNCTIONS && parentmodule(f) === (@__MODULE__) &&
            Base.get_extension((@__MODULE__), :CmdStanExt) === nothing
        print(io, "\n$(nameof(f)) has methods for CmdStan.jl results once CmdStan.jl ",
            "is loaded: run `using CmdStan` first.")
    end
end

export
    posterior_df,
    fit_summary,
    distr,
    pointwise_loglik
