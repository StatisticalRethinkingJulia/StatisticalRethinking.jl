# A Gaussian linear regression, the form of many models of chapters 5 and 6.

"""
    Regression(y, x::NamedTuple, a_sd, b_sd)
    Regression(y, x::NamedTuple, a_prior::Normal, b_prior::Normal)

A Gaussian linear regression of outcome `y` on the predictors in `x`, keyed by
the name of their slope. The priors of the intercept and of each slope are
`Normal(0, a_sd)` and `Normal(0, b_sd)`, or the given Normal distributions,
e.g. `Normal(10, 100)`. It stands for the Stan model

```stan
model {
  vector[N] mu = a + b1 * x1 + b2 * x2 + ...;
  a ~ normal(0, a_sd);        // or a_prior
  b1 ~ normal(0, b_sd);       // or b_prior
  ...
  sigma ~ exponential(1);
  y ~ normal(mu, sigma);
}
```

An empty `y` samples the priors.

With DynamicHMC.jl, `m` is the model: called with a NamedTuple of parameters it returns the
log posterior density. `transformation(m)` gives the matching transformation, with
parameters `a`, the slopes in the order of `x`, and `sigma` (positive).

With Turing.jl, `turing_sample(m)` and `turing_quap(m)` fit `turing_model(m)`, which has the
slopes as a vector `b`, and name the slopes after the keys of `x`. So `posterior_df` has the
same columns for both: `a`, the slope names in the order of `x`, and `sigma`.

### Example
```julia
m5_3 = Regression(d.D, (bA = d.A, bM = d.M), 0.2, 0.5)   # a, bA, bM, sigma
r5_3 = dhmc_sample(m5_3, transformation(m5_3))            # DynamicHMC.jl
post5_3 = posterior_df(turing_sample(m5_3))               # Turing.jl
```
"""
struct Regression{X <: NamedTuple}
    y::Vector{Float64}       # outcome (empty: sample the priors)
    x::X                     # predictors, keyed by the name of their slope
    a_prior::Normal{Float64}
    b_prior::Normal{Float64}
end

Regression(y, x::NamedTuple, a_sd::Real, b_sd::Real) =
    Regression(y, x, Normal(0, a_sd), Normal(0, b_sd))

function (m::Regression)(θ)
    lp = logpdf(m.a_prior, θ.a) + logpdf(Exponential(1), θ.sigma)
    for k in keys(m.x)
        lp += logpdf(m.b_prior, θ[k])
    end
    for i in eachindex(m.y)
        mu = θ.a + sum(θ[k] * m.x[k][i] for k in keys(m.x))
        lp += logpdf(Normal(mu, θ.sigma), m.y[i])
    end
    lp
end

"""
    transformation(m::Regression)

The TransformVariables.jl transformation of the parameters of `m`: `a` and
the slopes unconstrained, `sigma` positive.

Needs `using DynamicHMC`.
"""
function transformation end

"""
    turing_model(m::Regression)

The Turing.jl model of the regression `m`: parameters `a`, `b` (the slopes,
in the order of `m.x`) and `sigma`.

Needs `using Turing, MCMCChains`.
"""
function turing_model end

export
    Regression,
    transformation,
    turing_model
