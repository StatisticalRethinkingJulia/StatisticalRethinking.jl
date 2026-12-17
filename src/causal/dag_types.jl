"""
    create_tuple_list(d_str, vars)

The edges of the DAG `d_str` as tuples of positions in `vars`. See
[`DAG`](@ref) for what `d_str` can contain.
"""
function create_tuple_list(d_str::AbstractString, vars::Vector{Symbol})
    function index(v)
        i = findfirst(==(v), vars)
        isnothing(i) && throw(ArgumentError("`$v` is in the DAG, but isn't one of the variables $(join(vars, ", "))"))
        i
    end
    [(index(a), index(b)) for (a, b) in parse_dag(d_str).edges]
end

"""
    AbstractDAG

Supertype of the DAG types: [`DAG`](@ref) (a DAG without data) and
[`PCDAG`](@ref), [`FCIDAG`](@ref) and [`GESDAG`](@ref) (an assumed DAG next to
the graph a causal discovery algorithm estimates from data). The causal
functions, such as [`adjustment_sets`](@ref) and [`all_paths`](@ref), accept
any of them.
"""
abstract type AbstractDAG end

"""
    Path(f, l, path, visited, next_node)

A partial path from node `f` to node `l`, used by [`all_paths`](@ref) while it
searches the graph: the nodes on the path so far, the nodes visited and the
node to visit next. Not meant to be used directly.
"""
mutable struct Path
  f::Int
  l::Int
  path::Vector{Int}
  visited::Vector{Int}
  next_node::Int
end

"""
Directed acyclic graph struct to hold PC algorithm output

### Mutable struct
```julia
DAG(
* `name::AbstractString` : Name for the DAG object
* `g::Graphs.SimpleGraphs.SimpleDiGraph{Int64}` : CausalInference.DiGraph
* `g_tuple_list::Vector{Tuple{Int, Int}}` : DAG definition as vector of edges, e.g. [(:a, :b), ...]
* `g_dot_str::AbstractString` : DAG dot representation (e.g. used for GraphViz)
* `vars::Vector{Symbol}` : Variables in initial DAG
* `est_g::Graphs.SimpleGraphs.SimpleDiGraph{Int64}` : CausalInference.DiGraph
* `est_g_tuple_list::Vector{Tuple{Int, Int}}` : DAG definition as vector of edges, e.g. [(:a, :b), ...]
* `est_g_dot_str::AbstractString` : DAG dot representation (e.g. used for GraphViz)
* `df::DataFrame` : Variable observations
* `cov::NamedArray` : Covariance matrix as NamedArray
)
```

Part of API, exported.
"""
mutable struct PCDAG <: AbstractDAG
    name::AbstractString
    
    # Assumed DAG
    g::Graphs.SimpleGraphs.SimpleDiGraph{Int64}
    g_tuple_list::Vector{Tuple{Int, Int}}
    g_dot_str::AbstractString
    vars::Vector{Symbol}
    
    #Estimated PCDAG
    est_g::Graphs.SimpleGraphs.SimpleDiGraph{Int64}
    est_g_tuple_list::Vector{Tuple{Int, Int}}
    est_g_dot_str::AbstractString
    
    # p value used in testing
    p::Float64
    # Df used for est_g
    df::DataFrame
    # Covariance matrix from df
    covm::NamedArray
end


"""
Directed acyclic graph struct to hold FCI algorithm output

### Mutable struct
```julia
DAG(
* `name::AbstractString` : Name for the DAG object
* `g::Graphs.SimpleGraphs.SimpleDiGraph{Int64}` : CausalInference.DiGraph
* `g_tuple_list::Vector{Tuple{Int, Int}}` : DAG definition as vector of edges, e.g. [(:a, :b), ...]
* `g_dot_str::AbstractString` : DAG dot representation (e.g. used for GraphViz)
* `vars::Vector{Symbol}` : Variables in initial DAG
* `est_g::Graphs.SimpleGraphs.SimpleDiGraph{Int64}` : CausalInference.DiGraph
* `est_g_tuple_list::Vector{Tuple{Int, Int}}` : DAG definition as vector of edges, e.g. [(:a, :b), ...]
* `est_g_dot_str::AbstractString` : DAG dot representation (e.g. used for GraphViz)
* `df::DataFrame` : Variable observations
* `cov::NamedArray` : Covariance matrix as NamedArray
)
```

Part of API, exported.
"""
mutable struct FCIDAG <: AbstractDAG
    name::AbstractString
    
    # Assumed DAG
    g::Graphs.SimpleGraphs.SimpleDiGraph{Int64}
    g_tuple_list::Vector{Tuple{Int, Int}}
    g_dot_str::AbstractString
    vars::Vector{Symbol}
    
    #Estimated FCIDAG
    est_g::Graphs.AbstractGraph  # a MetaGraphs.MetaDiGraph, as returned by CausalInference.fcialg
    est_g_dot_str::AbstractString
    
    # p value used in testing
    p::Float64
    # Df used for est_g
    df::DataFrame
    # Covariance matrix from df
    covm::NamedArray
    # What est_g is based on: `dseporacle` (the assumed DAG), or a test of the data
    est_func::Function
end

"""
Directed acyclic graph struct to hold GES algorithm output, as returned by
[`create_ges_dag`](@ref).

Fields: `name`; the assumed DAG `g`, `g_tuple_list`, `g_dot_str` and `vars`;
the estimated graph `est_g` and `est_g_dot_str`; the data `df`; the GES
`method`, `penalty`, `score` and `elapsed` time; and the covariance matrix
`covm` (a `NamedArray`).
"""
mutable struct GESDAG <: AbstractDAG
    name::AbstractString
    
    # Assumed DAG
    g::Graphs.SimpleGraphs.SimpleDiGraph{Int64}
    g_tuple_list::Vector{Tuple{Int, Int}}
    g_dot_str::AbstractString
    vars::Vector{Symbol}
    
    #Estimated FCIDAG
    est_g::Graphs.SimpleGraphs.SimpleDiGraph{Int64}
    est_g_dot_str::AbstractString
    
    # Df used for est_g
    df::DataFrame

    method::Symbol
    
    # penalty value
    penalty::Float64
    score::Float64
    elapsed::Tuple{Float64, Float64}

    # Covariance matrix from df
    covm::NamedArray
end

export
    AbstractDAG,
    PCDAG,
    FCIDAG,
    GESDAG,
    Path,
    create_tuple_list
