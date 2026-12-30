# The quadratic approximation of a Turing.jl model. The docstring is in src/samplers/quap.jl.

function turing_quap(model::DynamicPPL.Model; init = nothing, kwargs...)
    kw = isnothing(init) ? (; kwargs...) : (; initial_params = InitFromParams(init), kwargs...)
    mp = maximum_a_posteriori(model; kw...)
    template = (; (Symbol(string(k)) => v for (k, v) in pairs(mp.params))...)
    x̂ = flat_values(template)
    f(x) = logjoint(model, unflatten(template, x))
    H = ForwardDiff.hessian(f, x̂)
    # At a mode the negative Hessian is positive definite. It is not when the
    # optimizer stopped elsewhere, e.g. at a bound of a constrained parameter:
    # then the approximation is not usable; try another `init`.
    at_mode = isposdef(Symmetric(-H))
    at_mode || @warn "turing_quap: the negative Hessian is not positive definite, so this is not a mode; try another `init`." mode = x̂
    V = at_mode ? inv(Symmetric(-H)) : pinv(-H)
    converged = string(mp.optim_result.retcode) == "Success" && at_mode
    TuringQuap(template, flat_names(template), x̂, Matrix((V + V') / 2), converged, mp)
end

"""
    pointwise_loglik(model, q::TuringQuap; draws = 4000, rng = Random.default_rng())
        -> Matrix{Float64}

The pointwise log likelihood, draws × observations, for `draws` draws from the
quadratic approximation `q` (as `posterior_df(q; draws, rng)`), as rethinking's
`WAIC` and `PSIS` of a `quap` fit. The result can be passed to `compare_models`,
`psisloo` and `waic`.
"""
function pointwise_loglik(model::DynamicPPL.Model, q::TuringQuap; draws::Integer = 4000,
        rng = Random.default_rng())
    X = Matrix(posterior_df(q; draws, rng))
    ns = turing_names(q.template)
    # Turing finds the parameters of a chain through this mapping
    info = (varname_to_symbol = Dict(zip(turing_varnames(q.template), ns)),)
    pointwise_loglik(model, Chains(X, ns; info))
end

# Turing's names of the parameter elements: "b[1]", "S[1, 2]".
turing_names(θ::NamedTuple) =
    reduce(vcat, [v isa Real ? [Symbol(k)] :
        [Symbol(string(k), "[", join(Tuple(i), ", "), "]") for i in vec(CartesianIndices(v))]
        for (k, v) in pairs(θ)]; init = Symbol[])

# The VarNames of the parameter elements, in the order of `turing_names`.
function turing_varnames(θ::NamedTuple)
    APPL = DynamicPPL.AbstractPPL
    reduce(vcat, [v isa Real ? [APPL.VarName{k}()] :
        [APPL.VarName{k}(APPL.Index(Tuple(i), NamedTuple())) for i in vec(CartesianIndices(v))]
        for (k, v) in pairs(θ)]; init = APPL.VarName[])
end
