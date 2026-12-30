# Sampling a Turing.jl model. The docstring is in src/samplers/turing.jl.

function turing_sample(model::DynamicPPL.Model; sampler = NUTS(1000, 0.8), ndraws::Integer = 1000,
        nchains::Integer = 4, rng::AbstractRNG = Random.default_rng(), ensemble = MCMCSerial(),
        init = nothing, progress::Bool = false, kwargs...)
    kw = isnothing(init) ? (; kwargs...) :
        (; initial_params = fill(InitFromParams(init), nchains), kwargs...)
    sample(rng, model, sampler, ensemble, ndraws, nchains; chain_type = Chains, progress, kw...)
end
