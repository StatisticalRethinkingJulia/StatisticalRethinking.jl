function plot_model_coef(df::DataFrame, pars::Vector{Symbol};
    mname="", fig="", title="", labels=nothing)

  if length(mname) > 9
    mname = mname[1:9]
  end
 
  s = Vector{NamedTuple}(undef, 1)
  for mindx in 1:1
    m, l, u = estimparam(df)
    d = Dict{Symbol, NamedTuple}()
    for (indx, par) in enumerate(names(df))
      d[Symbol(par)] = (mean=m[indx], lower=l[indx], upper=u[indx])
    end
    s[mindx] =   (; d...)
  end

  plot_model_coef(s, pars; mnames=[mname], fig, title, labels)
end

function plot_model_coef(p::Pair{String, DataFrame}, pars::Vector{Symbol};
    fig="", title="", labels=nothing)

  mname = p.first
  if length(mname) > 9
    mname = mname[1:9]
  end
 
  s = Vector{NamedTuple}(undef, 1)
  for mindx in 1:1
    m, l, u = estimparam(p.second)
    d = Dict{Symbol, NamedTuple}()
    for (indx, par) in enumerate(names(p.second))
      d[Symbol(par)] = (mean=m[indx], lower=l[indx], upper=u[indx])
    end
    s[mindx] =   (; d...)
  end

  plot_model_coef(s, pars; mnames=[mname], fig, title, labels)
end

"""
    plot_model_coef(models::Vector{<:Pair{String, DataFrame}}, pars; fig = "", title = "", labels = nothing)

Compare the coefficients `pars` of several models, each given as
`name => draws`, e.g. `["m5.1" => post5_1_df, "m5.2" => post5_2_df]`. The
DataFrame version of the method for a vector of Stan fits. Model names are
shortened to 9 characters.
"""
function plot_model_coef(models::Vector{<:Pair{String, DataFrame}}, pars::Vector{Symbol};
    fig="", title="", labels=nothing)
  s = Vector{NamedTuple}(undef, length(models))
  for (i, (_, df)) in enumerate(models)
    m, l, u = estimparam(df)
    s[i] = NamedTuple(Symbol(par) => (mean = m[j], lower = l[j], upper = u[j])
      for (j, par) in enumerate(names(df)))
  end
  mnames = [first(name, 9) for (name, _) in models]
  plot_model_coef(s, pars; mnames, fig, title, labels)
end


"""

Create a trankplot.

$(SIGNATURES)

## Positional arguments
```julia
* `df::DataFrame` # DataFrame holding the draws
* `param::AbstractString` # Symbol to use
```

## Keyword arguments
```julia
* `bins = 40` # Number of bins
* `n_draws = 1000` # Number of draws in df
* `n_chains = 4` # Number of chains appended in df
* `n_eff = 0` # Effective number of samples
```

"""
function trankplot() end


"""

Plot the traces and densities of the chains.

$(SIGNATURES)

## Positional arguments
```julia
* `df::DataFrame` # DataFrame holding the draws
* `pars::Vector{Symbol}` # Vector of Symbols or Strings to be included
```

## Keyword arguments
```julia
* `no_of_chains = 4` # Number of chains
* 'no_of_draws = 1000' # Number of draws (after warmup) in each chain
```

KernelDensity.jl keyword arguments are passed on to `kde()`.

"""
function plot_chains() end


"""

Pairplot

$(SIGNATURES)

As rethinking's `pairs()`: the densities on the diagonal, scatter plots of at most `n` rows
above it and the correlations below it. With `diag = :name, lower = :scatter` it looks like
base R's `pairs()` instead: the column names on the diagonal and scatter plots on both sides.

## Positional arguments
```julia
* `df::DataFrame` # DataFrame holding the values
```

## Keyword arguments
```julia
* `diag = :density`                  # :density or :name
* `lower = :cor`                     # :cor or :scatter
* `n = 200`                          # the most rows in each scatter plot
* `stride = 1`                       # use every stride-th row
* `color = (:darkblue, 0.5)`, `markersize = 6`, `fsize = default_figure_resolution`
```

"""
function pairplot() end


"""
# getellipsepoints

Plot confidence intervals of a covariance matrix.

$(SIGNATURES)

Extended by the Makie extension.

"""
function getellipsepoints() end

"""
    _getellipsepoints(cx, cy, rx, ry, θ)

The points of an ellipse with center `(cx, cy)`, radii `rx` and `ry`, rotated
by `θ`, as `(x, y)`. Used by [`getellipsepoints`](@ref).

Extended by the Makie extension.
"""
function _getellipsepoints() end


export
    plot_model_coef,
    trankplot,
    plot_chains,
    pairplot,
    getellipsepoints,
    _getellipsepoints
