# The quadratic approximation, as rethinking's quap(): the result types of `dhmc_quap` and
# `turing_quap`, and what does not depend on the sampler. The two functions are in the
# DynamicHMCExt and TuringExt extensions.

# `names`, `mode`, `vcov` and `converged` are fields of both types
abstract type QuadraticApproximation end

"""
The result of [`dhmc_quap`](@ref): the posterior mode and covariance of the
quadratic approximation, on the scale of the parameters.

* `names`: parameter element names, as in `posterior_df` (`"mu"`, `"b.1"`, …)
* `mode`: the posterior mode, one value per name
* `vcov`: the covariance of the approximation
* `converged`: whether the optimizer converged
* `optim`: the Optim.jl result, on the unconstrained scale
"""
struct DHMCQuap{T,O} <: QuadraticApproximation
    transformation::T
    names::Vector{String}
    mode::Vector{Float64}
    vcov::Matrix{Float64}
    converged::Bool
    optim::O
end

"""
The result of [`turing_quap`](@ref): the posterior mode and covariance of the
quadratic approximation, on the scale of the parameters.

* `names`: parameter element names, as in `posterior_df` (`"mu"`, `"b.1"`, …)
* `mode`: the posterior mode, one value per name
* `vcov`: the covariance of the approximation
* `converged`: whether the optimizer converged to a mode (the negative Hessian
  there is positive definite)
* `map`: Turing's `maximum_a_posteriori` result
"""
struct TuringQuap{P<:NamedTuple,M} <: QuadraticApproximation
    template::P
    names::Vector{String}
    mode::Vector{Float64}
    vcov::Matrix{Float64}
    converged::Bool
    map::M
end

"""
    dhmc_quap(model, t; init = nothing) -> DHMCQuap

The quadratic approximation of the posterior of `model` (a callable returning
the log density for a NamedTuple of parameters, as for [`dhmc_sample`](@ref))
with transformation `t`, as rethinking's `quap()` computes it: the posterior
mode, and a Normal distribution at the mode whose covariance is the inverse of
the negative Hessian of the log density there.

The log density is taken on the scale of the parameters, without the Jacobian
of `t`: the mode is that of the posterior of the parameters themselves, as in
`quap()`. The optimizer works on the unconstrained scale of `t`, so bounds are
respected; the covariance is mapped back to the scale of the parameters.

`init` is a NamedTuple of starting values for the parameters; by default the
optimizer starts at zero on the unconstrained scale.

Use `distr(q)` for the approximation as a distribution and
`posterior_df(q; draws)` for draws from it (rethinking's `extract.samples`).

### Example
```julia
q = dhmc_quap(M4_1(d2.height), as((mu = as(Real, 0, 250), sigma = as(Real, 0, 50))))
q.mode, q.vcov
```

Needs `using DynamicHMC`.
"""
function dhmc_quap end

"""
    turing_quap(model; init = nothing, kwargs...) -> TuringQuap

The quadratic approximation of the posterior of the Turing.jl `model`, as
rethinking's `quap()` computes it: the posterior mode (Turing's
`maximum_a_posteriori`, on the scale of the parameters, without a Jacobian),
and a Normal distribution at the mode whose covariance is the inverse of the
negative Hessian of the log density there.

`init` is a NamedTuple of starting values for the optimizer. Other keywords go
to `maximum_a_posteriori`.

Use `distr(q)` for the approximation as a distribution, `posterior_df(q; draws)`
for draws from it (rethinking's `extract.samples`) and `show(q)` for
rethinking's `precis()`.

### Example
```julia
q = turing_quap(m4_1(adults.height); init = (mu = 170.0, sigma = 10.0))
q.mode, q.vcov
```

Needs `using Turing, MCMCChains`.
"""
function turing_quap end

"""
    distr(q::DHMCQuap)
    distr(q::TuringQuap)

The quadratic approximation as a distribution: `Normal` for one parameter,
otherwise `MvNormal` over `q.names`.
"""
function distr(q::QuadraticApproximation)
    length(q.mode) == 1 && return Normal(q.mode[1], sqrt(q.vcov[1, 1]))
    MvNormal(q.mode, q.vcov)
end

"""
    posterior_df(q::DHMCQuap; draws = 4000, rng = Random.default_rng()) -> DataFrame
    posterior_df(q::TuringQuap; draws = 4000, rng = Random.default_rng()) -> DataFrame

Draws from the quadratic approximation, one column per parameter element, as
rethinking's `extract.samples(m, n = draws)`.
"""
function posterior_df(q::QuadraticApproximation; draws::Integer = 4000, rng = Random.default_rng())
    d = distr(q)
    X = length(q.mode) == 1 ? reshape(rand(rng, d, draws), draws, 1) : permutedims(rand(rng, d, draws))
    DataFrame(X, q.names)
end

# Mode, standard deviation and 89% interval of each parameter, as rethinking's
# `precis()` of a `quap()` result: what `show` prints.
function quap_summary(q::QuadraticApproximation)
    sd = sqrt.(max.(0, [q.vcov[i, i] for i in eachindex(q.names)]))
    z = quantile(Normal(), 0.945)
    DataFrame(parameters = q.names, mean = q.mode, sd = sd,
        var"5.5%" = q.mode .- z .* sd, var"94.5%" = q.mode .+ z .* sd)
end

function Base.show(io::IO, ::MIME"text/plain", q::QuadraticApproximation)
    println(io, "Quadratic approximation", q.converged ? "" : " (optimizer did not converge)")
    show(io, MIME"text/plain"(), quap_summary(q); summary = false, eltypes = false)
end

# The NamedTuple of `template`'s shape with the values of the flat vector `v`
# (in the order of `flat_names`: column-major within an array).
function unflatten(template::NamedTuple, v::AbstractVector)
    i = Ref(0)
    vals = map(values(template)) do x
        if x isa Real
            i[] += 1
            v[i[]]
        else
            n = length(x)
            y = reshape(v[i[] + 1:i[] + n], size(x))
            i[] += n
            y
        end
    end
    NamedTuple{keys(template)}(vals)
end

export
    DHMCQuap,
    dhmc_quap,
    TuringQuap,
    turing_quap
