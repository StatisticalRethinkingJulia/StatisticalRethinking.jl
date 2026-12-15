# The methods of StatisticalRethinking's generic functions for CmdStan.jl results.
# Loaded with `using CmdStan`: always in the CmdStan notebooks, and in the DynamicHMC
# and Turing notebooks when they compare a model with Stan.

module CmdStanExt

using StatisticalRethinking
import StatisticalRethinking: posterior_df, fit_summary, distr, loglik, plot_model_coef
using StatisticalRethinking: estimparam
using StatisticalRethinking.DataFrames: DataFrame, select, select!, Not, Cols
using StatisticalRethinking.Distributions: Normal, MvNormal
using CmdStan: CmdStan, StanResult, QuapResult, stan_summary, stan_variables

"""
    posterior_df(fit::StanResult; nested = false) -> DataFrame
    posterior_df(q::QuapResult) -> DataFrame

The draws as a `DataFrame` with one column per program variable element
(`"mu"`, `"b.1"`, …), chains stacked: `DataFrame(fit)` without the `chain`,
`draw` and `__` columns. This is what v10's `read_samples(m, :dataframe)`
returned.

With `nested = true` there is one column per program variable instead, and a
container variable's value in each row is its array for that draw (v10's
`read_samples(m, :nesteddataframe)`).

For a `QuapResult` these are the draws of the quadratic approximation
(CmdStan's Laplace draws at the mode); v10's `sample(qm)`.

### Example
```julia
fit = stan(m, Sample(); data)
post = posterior_df(fit)
model_summary(post, [:a, :b, :sigma])
```
"""
function posterior_df(fit::StanResult; nested::Bool = false)
    if nested
        vars = stan_variables(fit)
        return DataFrame([name => (ndims(v) == 1 ? v : collect.(eachslice(v; dims = 1)))
            for (name, v) in pairs(vars)])
    end
    df = DataFrame(fit)
    select!(df, Not(Cols(:chain, :draw, r"__$")))
end
posterior_df(q::QuapResult) = posterior_df(q.laplace)

function fit_summary(fit::StanResult, pars = nothing; kwargs...)
    df = DataFrame(stan_summary(fit; kwargs...))
    isnothing(pars) && return df
    want = string.(pars)
    keep = [any(p -> n == p || startswith(n, p * "["), want) for n in df.name]
    df[keep, :]
end

"""
    distr(q::QuapResult)

The quadratic approximation as a Distributions.jl distribution: `Normal`
for a model with one parameter, otherwise `MvNormal` over `q.names`
(in that order). Replaces v10's `qm.distr`.
"""
function distr(q::QuapResult)
    length(q.mode) == 1 && return Normal(q.mode[1], sqrt(q.vcov[1, 1]))
    MvNormal(q.mode, (q.vcov + q.vcov') / 2)
end

# Pointwise log likelihood of a fit: its `log_lik` columns (`vector[N] log_lik`
# in `generated quantities`)
loglik(fit::Union{StanResult, QuapResult}) = Matrix(select(posterior_df(fit), r"^log_lik"))

"""
    plot_model_coef(fits::Vector{<:StanResult}, pars::Vector{Symbol}; fig = "", title = "", labels = nothing)

Compare the mean and 89% interval of `pars` across models (needs Makie or
CairoMakie). Model names (first 9 characters) label the rows. `labels`, one
string per parameter, replaces the parameter names on the y axis.
"""
function plot_model_coef(fits::Vector{<:StanResult}, pars::Vector{Symbol};
        fig = "", title = "", labels = nothing)
    mnames = [first(f.model.name, 9) for f in fits]
    s = Vector{NamedTuple}(undef, length(fits))
    for (i, f) in enumerate(fits)
        df = posterior_df(f)
        m, l, u = estimparam(df)
        s[i] = NamedTuple(Symbol(par) => (mean = m[j], lower = l[j], upper = u[j])
            for (j, par) in enumerate(names(df)))
    end
    plot_model_coef(s, pars; mnames, fig, title, labels)
end

end # module
