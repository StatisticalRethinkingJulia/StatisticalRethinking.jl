# The Turing.jl model of a `Regression` (src/samplers/regression.jl).

@model function regression_model(y, X, a_prior, b_prior)
    a ~ a_prior
    b ~ filldist(b_prior, size(X, 2))
    sigma ~ Exponential(1)
    mu = a .+ X * b
    for i in eachindex(y)
        y[i] ~ Normal(mu[i], sigma)
    end
end

turing_model(m::Regression) = regression_model(m.y,
    reduce(hcat, [collect(Float64, v) for v in values(m.x)]; init = zeros(length(first(values(m.x))), 0)),
    m.a_prior, m.b_prior)

slope_names(m::Regression) =
    Dict(Symbol("b[$i]") => Symbol(k) for (i, k) in enumerate(keys(m.x)))

turing_sample(m::Regression; kwargs...) =
    replacenames(turing_sample(turing_model(m); kwargs...), slope_names(m))

function turing_quap(m::Regression; init = nothing, kwargs...)
    if !isnothing(init)
        init = (a = init.a, b = [init[k] for k in keys(m.x)], sigma = init.sigma)
    end
    q = turing_quap(turing_model(m); init, kwargs...)
    names = [get(slope_names(m), Symbol(replace(n, r"^b\.(\d+)$" => s"b[\1]")), Symbol(n)) for n in q.names]
    TuringQuap(q.template, string.(names), q.mode, q.vcov, q.converged, q.map)
end

pointwise_loglik(m::Regression, r::Union{Chains, TuringQuap}; kwargs...) =
    pointwise_loglik(turing_model(m), unname(m, r); kwargs...)

unname(m::Regression, chn::Chains) =
    replacenames(chn, Dict(v => k for (k, v) in slope_names(m)))
unname(::Regression, q::TuringQuap) = q
