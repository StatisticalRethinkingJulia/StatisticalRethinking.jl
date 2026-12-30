# DynamicHMC results in the layout the notebooks use for CmdStan.jl fits.

"""
    posterior_df(r::DHMCResult) -> DataFrame

The draws as a `DataFrame` with one column per parameter element, chains
stacked; the same layout as `posterior_df` of a CmdStan.jl fit, so
`model_summary` and the plotting code work unchanged. The elapsed time of the
run is kept as the metadata `"dhmc_elapsed"` (see [`dhmc_elapsed`](@ref)).
"""
function posterior_df(r::DHMCResult)
    A = draws_array(r)
    nd, nc, np = size(A)
    df = DataFrame(reshape(A, nd * nc, np), r.names)
    metadata!(df, "dhmc_elapsed", dhmc_elapsed(r); style = :note)
end

# Pointwise log likelihoods for PSIS and WAIC (`compare_models`, `psisloo`, `waic`).

"""
    pointwise_loglik(f, r::DHMCResult) -> Matrix{Float64}

The pointwise log likelihood, draws × observations, for PSIS and WAIC: row `s`
is `f(θ)` for draw `s`, with `θ` the NamedTuple of parameters of that draw.
`f` returns the log likelihood of each observation, as the `log_lik` vector in
a Stan program's `generated quantities` block does. Draws are in the order of
`posterior_df(r)` (chains stacked).

The result can be passed to `compare_models`, `psisloo` and `waic`.

### Example
```julia
loglik_terms(m::M11_10, θ) = [poisson_log_lpmf(m.tools[i], θ.a[m.cid[i]] + θ.b[m.cid[i]] * m.P[i])
                              for i in eachindex(m.tools)]
ll11_10 = pointwise_loglik(θ -> loglik_terms(m11_10, θ), r11_10)
compare_models("m11.9" => ll11_9, "m11.10" => ll11_10; criterion = :PSIS)
```
"""
function pointwise_loglik(f, r::DHMCResult)
    rows = [f(TransformVariables.transform(r.transformation, ch.posterior_matrix[:, d]))
            for ch in r.chains for d in axes(ch.posterior_matrix, 2)]
    Matrix{Float64}(permutedims(reduce(hcat, rows)))
end
