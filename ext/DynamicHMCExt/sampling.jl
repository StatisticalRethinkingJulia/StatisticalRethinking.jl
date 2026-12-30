# Sampling a translated model with DynamicHMC.jl, and the diagnostics of the result. The
# docstrings are with the function stubs in src/samplers/dhmc.jl.

function dhmc_sample(model, t; ndraws::Integer = 1000, nchains::Integer = 4,
        rng::AbstractRNG = Random.default_rng(), ad = :ForwardDiff,
        reporter = NoProgressReport(),
        warmup_stages = default_warmup_stages(), init = nothing)
    ℓ = TransformedLogDensity(t, model)
    # ReverseDiff with a compiled tape: much faster for models with many parameters,
    # valid when the log density has no branches that depend on the parameter values
    ∇ℓ = ad === :ReverseDiff ?
        ADgradient(:ReverseDiff, ℓ; compile = Val(true), x = zeros(TransformVariables.dimension(t))) :
        ADgradient(ad, ℓ)
    initialization = isnothing(init) ? () :
        (q = collect(Float64, TransformVariables.inverse(t, init)),)
    elapsed = Float64[]
    chains = map(1:nchains) do _
        t0 = time_ns()
        ch = mcmc_with_warmup(rng, ∇ℓ, ndraws; reporter, warmup_stages, initialization)
        push!(elapsed, (time_ns() - t0) / 1e9)
        ch
    end
    x = first(chains).posterior_matrix[:, 1]
    names = flat_names(TransformVariables.transform(t, x))
    DHMCResult(t, names, chains, elapsed)
end

function draws_array(r::DHMCResult)
    nd = size(first(r.chains).posterior_matrix, 2)
    A = Array{Float64}(undef, nd, length(r.chains), length(r.names))
    for (c, ch) in enumerate(r.chains), d in 1:nd
        A[d, c, :] = flat_values(TransformVariables.transform(r.transformation, ch.posterior_matrix[:, d]))
    end
    A
end

dhmc_summary(r::DHMCResult, pars = nothing) =
    summary_df(draws_array(r), r.names, pars)

tree_summary(r::DHMCResult) =
    DynamicHMC.Diagnostics.summarize_tree_statistics(
        reduce(vcat, [ch.tree_statistics for ch in r.chains]))
