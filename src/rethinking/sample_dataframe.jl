import StatsBase: sample

"""

# sample

Sample rows from a DataFrame

### Method
```julia
sample(df, n; replace, ordered) 
```

### Required arguments
```julia
* `df::DataFrame`                      : DataFrame
* `n::Int`                             : Number of samples
```

### Optional argument
```julia
* `rng::AbstractRNG`                   : Random number generator
* `replace::Bool=true`                 : Sample with replace 
* `ordered::Bool=false`                : Sort sample 
```

### Return values
```julia
* `result`                             : DataFrame with the sampled rows
```

"""
function sample(df::DataFrame, n; replace=true, ordered=false)
  sample(Random.default_rng(), df, n; replace, ordered)
end

function sample(rng::AbstractRNG, df::DataFrame, n; replace=true, ordered=false)
  indxs = sample(rng,
    1:size(df,1), 
    n,
    replace=replace, ordered=ordered)
  df[indxs, :]
end
