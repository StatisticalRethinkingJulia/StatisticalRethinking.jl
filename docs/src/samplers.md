# Using a sampler

StatisticalRethinking.jl works with three samplers. The code for each is a [package extension](https://pkgdocs.julialang.org/v1/creating-packages/#Conditional-loading-of-code-in-packages-(Extensions)): it loads when you load the packages of that sampler next to StatisticalRethinking.jl. The extensions are in [StatBookSuiteTools.jl](https://github.com/StatisticalRethinkingJulia/StatBookSuiteTools.jl), which StatisticalRethinking.jl loads.

| Sampler | Load with | Adds |
|:--|:--|:--|
| CmdStan.jl | `using StatisticalRethinking, CmdStan` | `posterior_df`, `fit_summary`, `distr` and `loglik` for Stan results, `compare_with_stan`, `cmdstan_info` |
| DynamicHMC.jl | `using StatisticalRethinking, DynamicHMC, TransformVariables` | `dhmc_sample`, `dhmc_quap`, `posterior_df` and `pointwise_loglik` of its results, `dhmc_summary`, `tree_summary`, `OrderedVector` |
| Turing.jl | `using StatisticalRethinking, Turing, MCMCChains` | `turing_sample`, `turing_quap`, `posterior_df` and `pointwise_loglik` of its results, `turing_summary`, `sampler_summary` |

The packages of the sampler must be in your environment, for example after `Pkg.add(["StatisticalRethinking", "Turing", "MCMCChains"])`. TransformVariables.jl has the transformations (`as`, `asℝ`, `asℝ₊`) that a DynamicHMC model needs.

The examples below fit m4.1, the heights of the adults in the Howell data.

## CmdStan.jl

```julia
using StatisticalRethinking, CmdStan

howell = CSV.read(sr_datadir("Howell1.csv"), DataFrame)
adults = howell[howell.age .>= 18, :]

m4_1 = StanModel("m4_1", "
data { int N; vector[N] height; }
parameters { real mu; real<lower=0, upper=50> sigma; }
model {
    mu ~ normal(178, 20);
    height ~ normal(mu, sigma);
}")

fit = stan(m4_1, Sample(); data = (N = nrow(adults), height = adults.height))
post = posterior_df(fit)
model_summary(post, [:mu, :sigma])
```

## DynamicHMC.jl

A struct holds the data, and calling it with the parameters `θ` returns the log density. The transformation has the constraints of the parameters.

```julia
using StatisticalRethinking, DynamicHMC, TransformVariables

howell = CSV.read(sr_datadir("Howell1.csv"), DataFrame)
adults = howell[howell.age .>= 18, :]

struct M4_1
    height::Vector{Float64}
end
(m::M4_1)(θ) = logpdf(Normal(178, 20), θ.mu) + logpdf(Uniform(0, 50), θ.sigma) +
    loglikelihood(Normal(θ.mu, θ.sigma), m.height)

t4_1 = as((mu = asℝ, sigma = as(Real, 0, 50)))

r = dhmc_sample(M4_1(adults.height), t4_1)
dhmc_summary(r)
post = posterior_df(r)

q = dhmc_quap(M4_1(adults.height), t4_1; init = (mu = 170.0, sigma = 10.0))   # rethinking's quap()
```

## Turing.jl

Constraints come from the support of the priors: `sigma ~ Uniform(0, 50)` keeps `sigma` in (0, 50).

```julia
using StatisticalRethinking, Turing, MCMCChains

howell = CSV.read(sr_datadir("Howell1.csv"), DataFrame)
adults = howell[howell.age .>= 18, :]

@model function m4_1(height)
    mu ~ Normal(178, 20)
    sigma ~ Uniform(0, 50)
    for i in eachindex(height)
        height[i] ~ Normal(mu, sigma)
    end
end

chn = turing_sample(m4_1(adults.height))
turing_summary(chn)
post = posterior_df(chn)

q = turing_quap(m4_1(adults.height); init = (mu = 170.0, sigma = 10.0))       # rethinking's quap()
```

Stan's `ordered` is `ordered` of Bijectors.jl: `using Turing.Bijectors: ordered`.

## Comparing with Stan

After `using CmdStan`, [`compare_with_stan`](@ref) runs the Stan version of a model and puts its posterior next to DynamicHMC or Turing draws.

## Moving from the support packages

Up to v6, each sampler had a support package that re-exported StatisticalRethinking.jl. Their code is now in StatisticalRethinking.jl, under the same names. Replace the `using` line, and in your environment the support package by StatisticalRethinking.jl v7 and the packages of the sampler:

| Before | After |
|:--|:--|
| `using StatisticalRethinkingCmdStanPlutoSupport` | `using StatisticalRethinking, CmdStan` |
| `using StatisticalRethinkingDHMCPlutoSupport` | `using StatisticalRethinking, DynamicHMC, TransformVariables` |
| `using StatisticalRethinkingTuringPlutoSupport` | `using StatisticalRethinking, Turing, MCMCChains` |

What else is different:

* The Turing support package also exported `ordered`: add `using Turing.Bijectors: ordered` where you use it.
* The DynamicHMC support package also re-exported LogDensityProblems.jl and TransformedLogDensities.jl: load them yourself if you call them.
* `OrderedVector(n)` still makes the transformation, but `OrderedVector` is now a function and no longer a type.
* `cmdstan_info()` no longer has the field `support`.

The support packages only work with v6, so an environment can't hold both.
