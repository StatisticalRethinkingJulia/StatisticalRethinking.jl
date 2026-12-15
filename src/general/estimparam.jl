"""
# estimparam

Mean and lower/upper quantiles of each column of `data`.

$(SIGNATURES)

`PI` gives the lower and upper probabilities; the default `(0.055, 0.945)`
is an 89% interval. `data` is anything `eachcol` accepts, e.g. a `DataFrame`
of draws from `posterior_df`.

## Returns
* `(m, lower, upper)` : three vectors, one entry per column.

Used by `plot_model_coef`.
"""
function estimparam(data, PI = (0.055, 0.945))
    m = mean.(eachcol(data))
    lower = quantile.(eachcol(data), PI[1])
    upper = quantile.(eachcol(data), PI[2])
    return m, lower, upper
end

export
    estimparam
