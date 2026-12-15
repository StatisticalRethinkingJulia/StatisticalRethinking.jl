"""
# simulate

Used for counterfactual simulations.

$(SIGNATURES)

### Required arguments
```julia
* `df`                                 : DataFrame with coefficient samples
* `coefs`                              : Vector of coefficients
* `var_seq`                            : Input values for simulated effect
```

### Return values
```julia
* `m_sim::NamedTuple`                  : Array with predictions
```

"""
function simulate(df, coefs, var_seq)
  m_sim = zeros(size(df, 1), length(var_seq));
  for j in 1:size(df, 1)
    for i in 1:length(var_seq)
      d = Normal(df[j, coefs[1]] + df[j, coefs[2]] * var_seq[i], df[j, coefs[3]])
      m_sim[j, i] = rand(d)
    end
  end
  m_sim
end

"""
# simulate

Counterfactual predictions after manipulating a variable `X` that affects an
outcome `D` directly and through a mediator `M` (X -> M -> D and X -> D), as
R's `sim(m, data, vars = c("M", "D"))`.

$(SIGNATURES)

### Required arguments
```julia
* `df`        : DataFrame with coefficient samples
* `coefs`     : coefficients of the mediator: [intercept, slope of X, sigma]
* `var_seq`   : values of the manipulated variable X
* `coefs_ext` : coefficients of the outcome: [intercept, slope of X, slope of M, sigma]
```

### Return values
```julia
* `(m_sim, d_sim)` : simulated M and D, each draws × length(var_seq)
```

### Example
For the model `M ~ Normal(aM + bAM * A, sigma_M)`, `D ~ Normal(a + bA * A + bM * M, sigma)`:
```julia
m_sim, d_sim = simulate(post, [:aM, :bAM, :sigma_M], a_seq, [:a, :bA, :bM, :sigma])
```
"""
function simulate(df, coefs, var_seq, coefs_ext)
  length(coefs_ext) == 4 || throw(ArgumentError(
    "coefs_ext needs the outcome's [intercept, slope of X, slope of M, sigma], got $(coefs_ext)"))
  m_sim = simulate(df, coefs, var_seq)
  d_sim = zeros(size(df, 1), length(var_seq));
  for j in 1:size(df, 1)
    for i in 1:length(var_seq)
      d = Normal(df[j, coefs_ext[1]] + df[j, coefs_ext[2]] * var_seq[i] +
        df[j, coefs_ext[3]] * m_sim[j, i], df[j, coefs_ext[4]])
      d_sim[j, i] = rand(d)
    end
  end
  (m_sim, d_sim)
end


"""
# simulate

Generic simulate of predictions using callable returning distribution to sample from.

$(SIGNATURES)

## Required arguments
* `df::DataFrame`: data frame with parameters in each row
* `rx_to_dist::Function`: callable with two arguments: row object and x value. Have to return `Distribution` instance.
* `xrange`: iterable with arguments

## Optional arguments
* `return_dist::Bool = false`: if set to `true`, distributions will be returned, not their samples
* `seed::Int = missing`: sets the random seed

## Return value
A vector with one entry per value in `xrange`, as `link()` returns. Each entry
is a vector with one value per row of `df`: a draw from the distribution
`rx_to_dist(row, x)` returns. With `return_dist=true` the distributions are
returned instead of draws.

## Examples
```jldoctest
julia> using StatisticalRethinking

julia> d = DataFrame(:mu => [1.0, 2.0], :sigma => [0.0, 0.0])
2×2 DataFrame
 Row │ mu       sigma
     │ Float64  Float64
─────┼──────────────────
   1 │     1.0      0.0
   2 │     2.0      0.0

julia> simulate(d, (r,x) -> Normal(r.mu+x, r.sigma), [0, 10])
2-element Vector{Vector{Float64}}:
 [1.0, 2.0]
 [11.0, 12.0]

julia> simulate(d, (r,x) -> Normal(r.mu+x, r.sigma), [0, 10], return_dist=true)
2-element Vector{Vector{Normal{Float64}}}:
 [Normal{Float64}(μ=1.0, σ=0.0), Normal{Float64}(μ=2.0, σ=0.0)]
 [Normal{Float64}(μ=11.0, σ=0.0), Normal{Float64}(μ=12.0, σ=0.0)]

```
"""
function simulate(df::DataFrame, rx_to_dist::Function, xrange; return_dist::Bool=false,
    seed::Union{Int,Missing} = missing)
  ismissing(seed) || Random.seed!(seed)

  [
    [
      begin
        dist = rx_to_dist(row, x)
        return_dist ? dist : rand(dist)
      end
      for row ∈ eachrow(df)
    ]
    for x ∈ xrange
  ]
end


export
  simulate
