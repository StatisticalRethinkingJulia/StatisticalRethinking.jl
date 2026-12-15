"""

Compute logprobability values for a set of observation values.

$(SIGNATURES)

## Required arguments
* `ndf::DataFrame`: *Nested* dataframe with parameter set b (b.1, b.2, ...)
* `mass::Matrix{Floats64}`: Values os size(no of obs, length of b)
* `obs`: Observation values
* `sigma::Vector{Float64}`: Sigma values used in logpdf calculation
* `k::Int`: Length of b vactor

## Return values
Vector{Float64} of logpdf values

"""
function logprob(ndf::DataFrame, mass::Matrix, obs::Vector, sigma::Vector{Float64}, k)
    b = Matrix(hcat(ndf.b...)')
    mu = ndf.a .+ b * mass[:, 1:k]'
    logpdf.(Normal.(mu , sigma),  obs')
end

"""

Compute logprobability values from a posterior DataFrame with columns
`a`, `b.1` ... `b.k` and `sigma`.

$(SIGNATURES)

## Required arguments
* `post_df::DataFrame`: Posterior draws
* `x::Matrix`: Observation matrix
* `y::Vector`: Observation values
* `k`: Number of `b` coefficients

## Return values
Matrix of logpdf values (draws x observations)

"""
function logprob(post_df::DataFrame, x::Matrix, y::Vector, k)
    b = Matrix(hcat(post_df[:, [Symbol("b.$i") for i in 1:k]]))
    mu = post_df.a .+ b * x[:, 1:k]'
    logpdf.(Normal.(mu , post_df.sigma),  y')
end

export
    logprob
