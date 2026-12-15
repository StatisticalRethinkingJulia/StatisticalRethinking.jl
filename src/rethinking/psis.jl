"""
    psisloo(log_lik; reff=1, warn=false)

Pareto-smoothed importance sampling leave-one-out cross-validation (PSIS-LOO),
using PSIS.jl for the smoothing.

`log_lik` is a matrix of log likelihoods (draws × observations). `reff` is the
relative efficiency of the draws: one number or one per observation. With
`warn=true`, PSIS.jl warns about large Pareto k values.

Returns `(loo, loos, ks)`: the expected log pointwise predictive density, its
value for each observation and the Pareto k value of each observation.
"""
function psisloo(log_lik::AbstractMatrix{<:Real}; reff=1, warn::Bool=false)
    ndraws, nobs = size(log_lik)
    # PSIS.jl wants draws × chains × observations
    res = PSIS.psis(reshape(-log_lik, ndraws, 1, nobs), reff; warn)
    logw = reshape(res.log_weights, ndraws, nobs)
    loos = vec(logsumexp(logw .+ log_lik; dims=1))
    (sum(loos), loos, vec(collect(res.pareto_shape)))
end

"""
    pk_qualify(ks)

Count the Pareto k values that are `good` (k ≤ 0.5), `ok` (0.5 < k ≤ 0.7),
`bad` (0.7 < k ≤ 1) and `very_bad` (k > 1, or not available).
"""
pk_qualify(ks::AbstractVector{<:Real}) = (
    good = count(k -> k <= 0.5, ks),
    ok = count(k -> 0.5 < k <= 0.7, ks),
    bad = count(k -> 0.7 < k <= 1, ks),
    very_bad = count(k -> k > 1 || isnan(k), ks),
)

"""
    var2(x)

Variance of `x`, dividing by `length(x)` as R's `rethinking` package does.
"""
var2(x) = var(x; corrected=false)

"""
    waic(log_lik; pointwise=false)

Widely Applicable Information Criterion. `log_lik` is a matrix of log
likelihoods (draws × observations).

Returns `(WAIC, lppd, penalty, std_err)`. With `pointwise=true`, all but
`std_err` are vectors with one value per observation.
"""
function waic(log_lik::AbstractMatrix{<:Real}; pointwise::Bool=false)
    lpd = lppd(log_lik)
    penalty = var2.(eachcol(log_lik))
    w = -2 .* (lpd .- penalty)
    std_err = sqrt(length(w) * var2(w))
    pointwise ? (; WAIC=w, lppd=lpd, penalty, std_err) :
        (; WAIC=sum(w), lppd=sum(lpd), penalty=sum(penalty), std_err)
end

export
    psisloo,
    pk_qualify,
    var2,
    waic
