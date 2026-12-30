# Turing.jl: the functions of the TuringExt extension, which `using Turing, MCMCChains`
# loads. Their methods are in ext/TuringExt.

"""
    turing_sample(model; sampler = NUTS(1000, 0.8), ndraws = 1000, nchains = 4,
                  rng = default_rng(), ensemble = MCMCSerial(), init = nothing,
                  progress = false, kwargs...) -> MCMCChains.Chains

Sample the Turing.jl `model` with `sampler`, `nchains` chains of `ndraws` draws
each, after warmup. The default is NUTS with Stan's defaults: 1000 warmup
(adaptation) steps and a target acceptance rate of 0.8 (Turing's own default is
0.65). The result is an `MCMCChains.Chains`, which keeps the start and stop time
of each chain (see [`turing_elapsed`](@ref)).

Chains run one after another (`MCMCSerial()`); pass `ensemble = MCMCThreads()`
to run them on threads. The first run of a model includes Julia's compilation
of its code.

`init` is a NamedTuple of starting values, as Stan's `init`: every chain starts
there. By default Turing draws a starting point from the prior.

Other keywords go to Turing's `sample`. Stan's `Sample(delta = 0.99)` is
`sampler = NUTS(1000, 0.99)`; for models with hundreds of parameters use
`sampler = NUTS(1000, 0.8; adtype = AutoReverseDiff(; compile = true))`.

### Example
```julia
@model function m4_1(height)
    mu ~ Normal(178, 20)
    sigma ~ Uniform(0, 50)
    height ~ Normal(mu, sigma)    # or a loop over the observations
end
chn = turing_sample(m4_1(adults.height))
post = posterior_df(chn)
```

Needs `using Turing, MCMCChains`.
"""
function turing_sample end

"""
    sampler_summary(chn::Chains) -> DataFrame

The NUTS statistics of each chain: mean acceptance rate, mean tree depth, the number of
divergent transitions (`numerical_error`) and the adapted step size.

Needs `using Turing, MCMCChains`.
"""
function sampler_summary end

"""
    turing_summary(chn::Chains, pars = nothing) -> DataFrame
    turing_summary(post::DataFrame, pars = nothing; nchains = 4) -> DataFrame

Mean, standard deviation, bulk ESS and R̂ per parameter element. The second method does the
same for a table of draws with the chains stacked, as `posterior_df(chn)` returns it, so
columns computed from the draws (transformed parameters, generated quantities) can be
summarized too.

`pars` (Symbols or Strings) selects parameters. A name selects the scalar of that name and
every element of a container (`:b` selects `"b.1"`, `"b.2"`, …), in the order of `pars`.
"""
function turing_summary end

function turing_summary(post::DataFrame, pars = nothing; nchains::Integer = 4)
    A = reshape(Matrix{Float64}(post), nrow(post) ÷ nchains, nchains, ncol(post))
    summary_df(A, names(post), pars)
end

"""
    turing_elapsed(chn::Chains) -> Union{Float64, Missing}
    turing_elapsed(post::DataFrame) -> Union{Float64, Missing}

The elapsed time in seconds of all chains of a Turing run: the sum of each chain's stop minus
start time (warmup included). `posterior_df(chn)` keeps it as the metadata `"turing_elapsed"`
of the DataFrame, so it can be found from the draws; `missing` for a DataFrame without it,
e.g. draws from a prior.
"""
function turing_elapsed end

turing_elapsed(post::DataFrame) = metadata(post, "turing_elapsed", missing)

export
    turing_sample,
    turing_summary,
    sampler_summary,
    turing_elapsed
