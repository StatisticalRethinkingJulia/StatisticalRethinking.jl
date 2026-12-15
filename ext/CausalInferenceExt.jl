module CausalInferenceExt

using DocStringExtensions
using StatisticalRethinking
using CausalInference
using MetaGraphs: AbstractMetaGraph

import StatisticalRethinking: AbstractDAG, Path,
    PCDAG, create_pcalg_gauss_dag,
    FCIDAG, create_fci_dag,
    GESDAG, create_ges_dag,
    DAG, ConditionalIndependence, InstrumentalVariable,
    adjustment_sets, implied_independencies, equivalent_dags, instrumental_variables,
    create_tuple_list, skeleton_graph, all_paths,
    to_gv, is_in, get_mark

import CausalInference: dsep, backdoor_criterion, is_collider, list_backdoor_adjustment

# Position of a variable of `d`
function var_index(d::AbstractDAG, v::Symbol)
    i = findfirst(==(v), d.vars)
    isnothing(i) && throw(ArgumentError("`$v` isn't in the DAG; its variables are $(join(d.vars, ", "))"))
    i
end

# GraphViz `dot` string of an estimated graph. Edges without a known direction
# are in both directions in `g`; they are drawn red, without an arrowhead.
function cpdag_dot(name, g, vars)
    dot = "digraph \"$name\" {" * join("\"$v\";" for v in vars)
    for e in edges(g)
        f, l = src(e), dst(e)
        if !has_edge(g, l, f)
            dot *= "\"$(vars[f])\" -> \"$(vars[l])\";"
        elseif f < l
            dot *= "\"$(vars[f])\" -> \"$(vars[l])\" [color=red, arrowhead=none];"
        end
    end
    dot * "}"
end

"""
Create a PCDAG object using gausscitest.

$(SIGNATURES)

## Required arguments
* `name::AbstractString` : A name for the PCDAG
* `df:DataFrame` : DataFrame with data (observations and possibly non observed inputs)
* `g_dot_str::AbstractString` : Represents in most PCDAGs the assumed generational model

## Optional keyword arguments
* `p=0.25` : p-value used in independence tests

## Returns
* `PCDAG` : See ?PCDAG

Part of the API, exported.
"""
function create_pcalg_gauss_dag(name::AbstractString, df::DataFrame, g_dot_str::AbstractString; p=0.25)

    vars = Symbol.(names(df))
    g_tuple_list = create_tuple_list(g_dot_str, vars)
    g = DiGraph(length(vars))
    for (i, j) in g_tuple_list
        add_edge!(g, i, j)
    end
    
    est_g = pcalg(df, p, gausscitest)

    # Create d.est_tuple_list
    est_g_tuple_list = Tuple{Int, Int}[]
    for (f, edge) in enumerate(est_g.fadjlist)
        for l in edge
            push!(est_g_tuple_list, (f, l))
        end
    end
    
    est_g_dot_str = cpdag_dot("est_g_$(name)", est_g, vars)

    # Compute est_g and covariance matrix (as NamedArray)
    covm = NamedArray(cov(Array(df)), (names(df), names(df)), ("Rows", "Cols"))

    return PCDAG(name, g, g_tuple_list, g_dot_str, vars, est_g, est_g_tuple_list,
        est_g_dot_str, p, df, covm)
end

"""
Create a GESDAG object.

$(SIGNATURES)

## Required arguments
* `name::AbstractString` : A name for the FCIDAG
* `df::DataFrame` : DataFrame with observations
* `g_dot_str::AbstractString` : Represents in most FCIDAGs the assumed generational model

## Optional keyword arguments
* `method==:gaussian_bic`
* `penalty=1.0`
* `parallel=true`
* `verbose=false`
* `parallel=true` : Use multiple threads

## Returns
* `GESDAG` : See ?GESDAG

Part of the API, exported.
"""
function create_ges_dag(name::AbstractString, df::DataFrame, g_dot_str::AbstractString;
    method=:gaussian_bic, penalty=1.0, parallel=true, verbose=false)
    
    vars = Symbol.(names(df))
    g_tuple_list = create_tuple_list(g_dot_str, vars)
    g = DiGraph(length(vars))
    for (i, j) in g_tuple_list
        add_edge!(g, i, j)
    end

    (est_g, score, elapsed) = ges(df; method, penalty, parallel, verbose)
    
    # Create d.est_tuple_list
    est_g_tuple_list = Tuple{Int, Int}[]
    for (f, edge) in enumerate(est_g.fadjlist)
        for l in edge
            push!(est_g_tuple_list, (f, l))
        end
    end
    
    est_g_dot_str = cpdag_dot("est_g_$(name)", est_g, vars)

    # Compute est_g and covariance matrix (as NamedArray)
    covm = NamedArray(cov(Array(df)), (names(df), names(df)), ("Rows", "Cols"))

    # Create and return the GESDAG
    return GESDAG(name, g, g_tuple_list, g_dot_str, vars, est_g, est_g_dot_str, df,
        method, penalty, score, elapsed, covm)
end

"""
Create a FCIDAG object.

$(SIGNATURES)

## Required arguments
* `name::AbstractString` : A name for the FCIDAG
* `df::DataFrame` : DataFrame with observations
* `g_dot_str::AbstractString` : Represents in most FCIDAGs the assumed generational model

## Optional keyword arguments
* `est_func=dseporacle` : Where the estimated graph comes from. The default shows what the FCI
  algorithm could at best find out about the assumed DAG: it does NOT use the data in `df`.
  Use `est_func=gausscitest` or `est_func=cmitest` to estimate the graph from `df`.
* `p=0.25` : p-value used in the independence tests of the data

## Returns
* `PCDAG` : See ?PCDAG

Part of the API, exported.
"""
function create_fci_dag(name::AbstractString, df::DataFrame, g_dot_str::AbstractString;
    p=0.25, est_func=dseporacle)
    
    vars = Symbol.(names(df))
    g_tuple_list = create_tuple_list(g_dot_str, vars)
    g = DiGraph(length(vars))
    for (i, j) in g_tuple_list
        add_edge!(g, i, j)
    end

    # `dseporacle` uses the assumed DAG, the other tests use the data
    est_g = est_func === dseporacle ? fcialg(nv(g), dseporacle, g) : fcialg(df, p, est_func)
    est_g_dot_str = to_gv(est_g, vars)

    # Compute est_g and covariance matrix (as NamedArray)
    covm = NamedArray(cov(Array(df)), (names(df), names(df)), ("Rows", "Cols"))

    # Create and return the FCIDAG
    return FCIDAG(name, g, g_tuple_list, g_dot_str, vars, est_g, est_g_dot_str, p, df, covm, est_func)
end

"""
Test for d-separation, Returns true or false.

$(SIGNATURES)

## Required arguments
* `d::AbstractDAG` : AbstractDAG object
* `f::Symbol` : First symbol of path in graph
* `l::Symbol` : Last symbol of path in graph

## Optional arguments
* `s:Vector{Symbol}` : Conditioning set of nodes
* `kwargs` : Passed on to `dsep()`

## Returns
* `true or false`

Exported
"""
function dsep(d::AbstractDAG, f::Symbol, l::Symbol, s::Vector{Symbol}=Symbol[]; kwargs...)
    cond = Int[]
    for sym in s
        push!(cond, var_index(d, sym))
    end
    dsep(d.g, var_index(d, f), var_index(d, l), cond; kwargs...)
end

function dsep(d::AbstractDAG, g::AbstractGraph, f::Symbol, l::Symbol, s::Vector{Symbol}=Symbol[]; kwargs...)
    cond = Int[]
    for sym in s
        push!(cond, var_index(d, sym))
    end
    dsep(g, var_index(d, f), var_index(d, l), cond; kwargs...)
end

"""
Test for a backdoor, Returns true or false.

$(SIGNATURES)

## Required arguments
* `d::DAG` : DAG object
* `f::Symbol` : First symbol of path in graph
* `l::Symbol` : Last symbol of path in graph

## Optional arguments
* `s:Vector{Symbol}` : Conditioning set of nodes
* `kwargs` : Passed on to `dsep()`

## Returns
* `true or false`

Exported
"""
function backdoor_criterion(d::AbstractDAG, from::Symbol, to::Symbol, s::Vector{Symbol}=Symbol[];
    verbose=false)

    f = var_index(d, from)
    l = var_index(d, to)
    cond = Int[]
    for sym in s
        push!(cond, var_index(d, sym))
    end

    backdoor_criterion(d.g, f, l, cond; verbose)
end

function backdoor_criterion(d::AbstractDAG, g::AbstractGraph, from::Symbol, to::Symbol,
    s::Vector{Symbol}=Symbol[]; verbose=false)

    f = var_index(d, from)
    l = var_index(d, to)
    cond = Int[]
    for sym in s
        push!(cond, var_index(d, sym))
    end

    backdoor_criterion(g, f, l, cond; verbose)
end

function is_collider(d::AbstractDAG, f::Symbol, m::Symbol, l::Symbol; verbose=false)

    f = var_index(d, f)
    m = var_index(d, m)
    l = var_index(d, l)
    is_collider(d.est_g, f, m, l)
end

function is_collider(d::DAG, f::Symbol, m::Symbol, l::Symbol)
    m = var_index(d, m)
    has_edge(d.g, var_index(d, f), m) && has_edge(d.g, var_index(d, l), m)
end
   
function skeleton_graph(d::AbstractDAG)
    if !isnothing(d.g)
        # deepcopy: the inner vectors are appended to below and must not be d.g's own
        fadjlist = deepcopy(d.g.fadjlist)
        for (f, edge) in enumerate(fadjlist)
            for l in edge
                if !(f in fadjlist[l])
                    append!(fadjlist[l], f)
                end
            end
        end
    end
    g = Graph(length(fadjlist))
    for (f, entry) in enumerate(fadjlist)
        for l in entry
            add_edge!(g, f, l)
        end
    end
    g
end

"""
List all paths between nodes f and l.

$(SIGNATURES)

## Required arguments
* `d::DAG` : DAG object
* `f::Symbol` : First symbol of path in graph
* `l::Symbol` : Last symbol of path in graph

## Optional keyword arguments
* `debug = false` : Show intermediate results

## Returns
* `Vector{Vector{Symbol}}`

Exported
"""
function all_paths(d::AbstractDAG, f::Symbol, l::Symbol; debug=false)
    df = DataFrame()
    paths = Vector{Int}[]
    gs = skeleton_graph(d)
    nb_dict = Dict()
    for i in 1:nv(d.g)
        # Graphs >= 1.14 returns a read-only FrozenVector; setdiff! below needs a Vector
        nb_dict[i] = collect(neighbors(gs, i))
    end
    debug && println(nb_dict)
    debug && println(gs.fadjlist)
    fn = var_index(d, f)
    ln = var_index(d, l)
    stack = Path[]
    nb = deepcopy(nb_dict[fn])
    setdiff!(nb, [ln])
    debug && println(nb)
    for n in nb
        p = Path(fn, ln, [], [fn], fn)
        nn = p.next_node
        p_tmp = deepcopy(p)
        push!(p_tmp.path, nn)
        p_tmp.next_node = n
        if n == ln
            push!(p_tmp.path, ln)
            append!(paths, [p_tmp.path])
        else
            push!(stack, p_tmp)
        end
    end
    
    while !isempty(stack)
        debug && println()
        debug && println("$stack\n")
        p = pop!(stack)
        debug && println(p)
        nn = p.next_node
        push!(p.visited, nn)
        debug && println("has_a_path([$nn], [$(p.l)], $(p.visited)) = $(has_a_path(gs, [nn], [p.l], p.visited))")
        if has_a_path(gs, [nn], [p.l], p.visited)
            nb = deepcopy(nb_dict[nn])
            debug && println("\nNext = $nn, visited=$(p.visited), nb=$(nb))")
            setdiff!(nb, p.visited)
            debug && println(nb)
            for n in nb
                p_tmp = deepcopy(p)
                push!(p_tmp.path, nn)
                p_tmp.next_node = n
                if n == ln
                    push!(p_tmp.path, ln)
                    append!(paths, [p_tmp.path])
                else
                    push!(stack, p_tmp)
                end
            end
        end
    end
    sym_paths = Vector{Symbol}[]
    for p in paths
        sp = [d.vars[i] for i in p]
        append!(sym_paths, [sp])
    end
    sym_paths
end

"""
List backdoor adjustments.

$(SIGNATURES)

## Required arguments
* `d::DAG` : DAG object
* `f::Symbol` : First symbol of path in graph
* `l::Symbol` : Last symbol of path in graph

## Optional keyword arguments
* `include = Symbol[]` : Adjustments sets containing these nodes
* `exclude = Symbol[]` : Nodes that can't be part of adjustment sets, e.g. unobserved.
* `debug = true` : Show intermediate results (show call to CausalInference method)

## Returns
* `Vector{Vector{Symbol}}`

Exported
"""
function list_backdoor_adjustment(d::AbstractDAG, from::Symbol, to::Symbol;
    include=Symbol[], exclude=Symbol[], debug=false)

    f = var_index(d, from)
    l = var_index(d, to)
    incl = Int[var_index(d, j) for j in include]
    excl = Int[var_index(d, j) for j in setdiff(d.vars, exclude)]
    debug && println("list_backdoor_adjustment(g, $Set($f), $Set($l), $Set($incl), $Set($excl)")
    res =  Set(list_backdoor_adjustment(d.g, Set(f), Set(l), Set(incl), Set(excl)))
    return [Symbol[d.vars[i] for i in j] for j in res]
end

unobserved(d::AbstractDAG) = d isa DAG ? d.unobserved : Symbol[]
observed_indices(d) = [i for (i, v) in enumerate(d.vars) if !(v in unobserved(d))]

# Sets of positions -> sorted vectors of variables; smallest sets first
function var_sets(d, sets)
    sets = sort!([sort!(collect(Int, s)) for s in sets]; by = s -> (length(s), s))
    [d.vars[s] for s in sets]
end

minimal_sets(sets) = [s for s in sets if !any(t -> t ⊊ s, sets)]

function adjustment_sets(d::AbstractDAG, x::Symbol, y::Symbol; type::Symbol=:minimal)
    type in (:minimal, :all) || throw(ArgumentError("`type` must be :minimal or :all"))
    x == y && throw(ArgumentError("`x` and `y` are the same variable"))
    i, j = var_index(d, x), var_index(d, y)
    allowed = Set(setdiff(observed_indices(d), (i, j)))
    sets = Set{Int}.(collect(list_covariate_adjustment(d.g, Set(i), Set(j), Set{Int}(), allowed)))
    var_sets(d, type == :minimal ? minimal_sets(sets) : sets)
end

function implied_independencies(d::AbstractDAG)
    obs = sort(observed_indices(d); by = i -> string(d.vars[i]))
    res = ConditionalIndependence[]
    for (n, i) in enumerate(obs), j in obs[n+1:end]
        (has_edge(d.g, i, j) || has_edge(d.g, j, i)) && continue
        sets = Set{Int}.(collect(list_dseps(d.g, Set(i), Set(j), Set{Int}(), Set(setdiff(obs, (i, j))))))
        for s in var_sets(d, minimal_sets(sets))
            push!(res, ConditionalIndependence(d.vars[i], d.vars[j], s))
        end
    end
    res
end

function equivalent_dags(d::AbstractDAG)
    class = cpdag(d.g)
    # Only these edges can be reversed
    free = [e for e in edges(d.g) if has_edge(class, dst(e), src(e))]
    length(free) > 20 && throw(ArgumentError("too many equivalent DAGs: $(length(free)) edges can be reversed"))
    res = DAG[]
    for bits in 0:2^length(free)-1
        g = copy(d.g)
        for (k, e) in enumerate(free)
            if isodd(bits >> (k - 1))
                rem_edge!(g, src(e), dst(e))
                add_edge!(g, dst(e), src(e))
            end
        end
        if !is_cyclic(g) && cpdag(g) == class
            push!(res, DAG(string(d.name, "_", length(res) + 1), g, d.vars, unobserved(d)))
        end
    end
    res
end

# z is an instrument for x -> y, given W, if
# - z and x are dependent, given W;
# - z and y are independent, given W, once the causal paths from x to y are cut;
# - z and W aren't effects of x or y.
function instrumental_variables(d::AbstractDAG, x::Symbol, y::Symbol)
    x == y && throw(ArgumentError("`x` and `y` are the same variable"))
    i, j = var_index(d, x), var_index(d, y)
    cut = copy(d.g)
    for k in copy(outneighbors(d.g, i))
        (k == j || has_path(d.g, k, j)) && rem_edge!(cut, i, k)
    end
    candidates = [k for k in observed_indices(d)
        if k != i && k != j && !has_path(d.g, i, k) && !has_path(d.g, j, k)]
    res = InstrumentalVariable[]
    for z in candidates
        others = setdiff(candidates, z)
        valid = Set{Int}[]
        for bits in sort(0:2^length(others)-1; by = count_ones)
            W = [others[k] for k in eachindex(others) if isodd(bits >> (k - 1))]
            any(s -> s ⊆ W, valid) && continue
            if !dsep(d.g, z, i, W) && dsep(cut, z, j, W)
                push!(valid, Set(W))
            end
        end
        append!(res, [InstrumentalVariable(d.vars[z], s) for s in var_sets(d, valid)])
    end
    res
end

function StatisticalRethinking.is_in(v, f, l)
    l in v[f]
end

function StatisticalRethinking.get_mark(g, f, l)
    arrowtail = nothing
    for key in keys(g.eprops)
        if key.src == f && key.dst == l
            arrowtail = g.eprops[key][:mark]
            return arrowtail
        end
    end
    return nothing
end

function StatisticalRethinking.to_gv(g::T, vars::Vector{Symbol}) where {T <: AbstractMetaGraph}
    dct = Dict(:arrow => :normal, :circle => :odot, :tail => :dot)
    dot_str = "graph {\n"
    for (f, edge) in enumerate(g.graph.fadjlist)
        for l in edge
            if f < l
                head = get_mark(g, f, l)
                tail = get_mark(g, l, f)
                dot_str *= " $(vars[f]) -- $(vars[l]) [dir="
                if (!isnothing(tail) && tail !== :tail) && !isnothing(head)
                    dot_str *= "both arrowhead=$(dct[head]) arrowtail=$(dct[tail])]\n"
                else
                    if !isnothing(head) && (isnothing(tail) || tail == :tail)
                        dot_str *= "forward arrowhead=$(dct[head])"
                    elseif !isnothing(tail) && isnothing(head)
                        dot_str *= "back arrowtail=$(dct[tail])"
                    else
                        dot_str *= "none"
                    end
                    dot_str *= "]\n"
                end
            end
        end
    end
    dot_str *= "}"
    dot_str
end

end
