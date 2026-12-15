# Log probability functions named after their Stan counterparts. They work on
# the scale of the linear predictor, so they stay finite (and differentiable)
# where `logistic(eta)` rounds to 0 or 1, or `exp(eta)` overflows.

"""
    binomial_logit_lpmf(k, n, eta)

Stan's `binomial_logit_lpmf(k | n, eta)`: the log probability of `k`
successes in `n` trials with success probability `logistic(eta)`.
"""
binomial_logit_lpmf(k::Integer, n::Integer, eta) =
    first(logabsbinomial(n, k)) + k * eta - n * log1pexp(eta)

"""
    poisson_log_lpmf(k, eta)

Stan's `poisson_log_lpmf(k | eta)`: the log probability of `k` for a Poisson
distribution with rate `exp(eta)`.
"""
poisson_log_lpmf(k::Integer, eta) = k * eta - exp(eta) - loggamma(k + 1)

"""
    categorical_logit_lpmf(k, s)

Stan's `categorical_logit_lpmf(k | s)`: the log probability of category `k`
when the probabilities are `softmax(s)`. `s` can be a vector or a tuple.
"""
categorical_logit_lpmf(k::Integer, s) = s[k] - logsumexp(s)

"""
    neg_binomial_2_log_lpmf(k, eta, phi)

Stan's `neg_binomial_2_log_lpmf(k | eta, phi)`: the log probability of `k` for a
negative binomial (gamma-Poisson) distribution with mean `exp(eta)` and
precision `phi` (variance `mu + mu^2 / phi`).
"""
function neg_binomial_2_log_lpmf(k::Integer, eta, phi)
    log_mu_phi = logaddexp(eta, log(phi))           # log(exp(eta) + phi)
    loggamma(k + phi) - loggamma(k + 1) - loggamma(phi) +
        k * (eta - log_mu_phi) + phi * (log(phi) - log_mu_phi)
end

"""
    ordered_logistic_lpmf(k, eta, c)

Stan's `ordered_logistic_lpmf(k | eta, c)`: the log probability of response `k`
(1 to `length(c) + 1`) for an ordered logistic distribution with linear
predictor `eta` and increasing cutpoints `c`.
"""
function ordered_logistic_lpmf(k::Integer, eta, c)
    K = length(c) + 1
    loginvlogit(x) = -log1pexp(-x)                  # log(logistic(x))
    if k == 1
        -log1pexp(eta - c[1])                        # log(1 - logistic(eta - c[1]))
    elseif k == K
        loginvlogit(eta - c[K - 1])
    else
        # log(logistic(eta - c[k-1]) - logistic(eta - c[k]))
        la, lb = loginvlogit(eta - c[k - 1]), loginvlogit(eta - c[k])
        la + log1mexp(lb - la)
    end
end
