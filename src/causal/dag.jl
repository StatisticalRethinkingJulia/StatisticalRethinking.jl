# Parse the text of a DAG, as used by R's dagitty or by GraphViz. Returns the
# variables in order of appearance, the edges and the unobserved variables.
function parse_dag(str::AbstractString)
    body = str
    i = findfirst('{', str)
    if !isnothing(i)
        j = findlast('}', str)
        isnothing(j) && throw(ArgumentError("missing `}` in the DAG: $str"))
        body = str[nextind(str, i):prevind(str, j)]
    end
    body = String(rstrip(body))

    vars, edges, unobserved = Symbol[], Tuple{Symbol,Symbol}[], Symbol[]
    node!(v) = (v in vars || push!(vars, v); v)
    edge!(a, b) = (a, b) in edges || push!(edges, (a, b))
    last = arrow = nothing
    token = r"\G\s*(?:(<->|->|<-)|(\[[^\]]*\])|(;)|\"([^\"]+)\"|([\p{L}_][\p{L}\p{N}_.]*))"
    pos = 1
    while pos <= ncodeunits(body)
        m = match(token, body, pos)
        isnothing(m) && throw(ArgumentError("can't read this part of the DAG: $(body[pos:end])"))
        pos = m.offset + ncodeunits(m.match)
        if !isnothing(m[1])
            (isnothing(last) || !isnothing(arrow)) &&
                throw(ArgumentError("`$(m[1])` needs a variable on both sides in the DAG: $str"))
            arrow = m[1]
        elseif !isnothing(m[2])                         # attributes, e.g. [unobserved]
            if occursin(r"\b(unobserved|latent)\b", m[2]) && !isnothing(last)
                last in unobserved || push!(unobserved, last)
            end
        elseif !isnothing(m[3])                         # end of a statement
            isnothing(arrow) || break
            last = nothing
        else
            v = node!(Symbol(something(m[4], m[5])))
            if arrow == "->"
                edge!(last, v)
            elseif arrow == "<-"
                edge!(v, last)
            elseif arrow == "<->"                       # an unobserved common cause
                u = node!(Symbol("U_", last, "_", v))
                u in unobserved || push!(unobserved, u)
                edge!(u, last)
                edge!(u, v)
            end
            last, arrow = v, nothing
        end
    end
    isnothing(arrow) || throw(ArgumentError("`$arrow` needs a variable on both sides in the DAG: $str"))
    (; vars, edges, unobserved)
end

# GraphViz `dot` string
function dag_dot(name, vars, edges, unobserved=Symbol[])
    q(v) = "\"$v\""
    nodes = [q(v) * (v in unobserved ? " [style=dashed]" : "") for v in vars]
    "digraph $(q(name)) {" * join([nodes; ["$(q(a)) -> $(q(b))" for (a, b) in edges]], "; ") * ";}"
end

"""
    DAG(str; name="dag", unobserved=Symbol[])

A directed acyclic graph, without data. `str` is written as for R's `dagitty`
or for GraphViz:

```julia
DAG("dag{ D <- A -> M -> D }")
DAG("X -> Y; X <- U <- A -> C -> Y; U -> B <- C; U [unobserved]")
```

`->`, `<-` and chains of them are allowed. `A <-> B` adds an unobserved common
cause `U_A_B`. Unobserved variables can also be given as `unobserved = [:U]`.

With CausalInference loaded, use it with [`adjustment_sets`](@ref),
[`implied_independencies`](@ref), [`equivalent_dags`](@ref),
[`instrumental_variables`](@ref), `dsep`, `backdoor_criterion` and `all_paths`;
with GraphViz and CairoMakie loaded, `gvplot` draws it.

Fields: `name`, `g` (a `DiGraph`), `vars`, `unobserved` and `g_dot_str`.
"""
struct DAG <: AbstractDAG
    name::String
    g::Graphs.SimpleGraphs.SimpleDiGraph{Int64}
    vars::Vector{Symbol}
    unobserved::Vector{Symbol}
    g_dot_str::String

    function DAG(name::AbstractString, g::Graphs.SimpleGraphs.SimpleDiGraph{Int64}, vars, unobserved)
        is_cyclic(g) && throw(ArgumentError("the graph has a cycle, so it isn't a DAG"))
        unknown = setdiff(unobserved, vars)
        isempty(unknown) || throw(ArgumentError("unobserved variables that aren't in the DAG: $(join(unknown, ", "))"))
        es = [(vars[src(e)], vars[dst(e)]) for e in edges(g)]
        new(name, g, vars, unobserved, dag_dot(name, vars, es, unobserved))
    end
end

function DAG(str::AbstractString; name::AbstractString="dag", unobserved=Symbol[])
    p = parse_dag(str)
    g = DiGraph(length(p.vars))
    for (a, b) in p.edges
        a == b && throw(ArgumentError("`$a` has an arrow to itself"))
        add_edge!(g, findfirst(==(a), p.vars), findfirst(==(b), p.vars))
    end
    DAG(name, g, p.vars, union(p.unobserved, Symbol.(unobserved)))
end

function Base.show(io::IO, d::DAG)
    es = ["$(d.vars[src(e)]) -> $(d.vars[dst(e)])" for e in edges(d.g)]
    alone = [string(v) for (i, v) in enumerate(d.vars) if degree(d.g, i) == 0]
    print(io, "DAG(\"", join([es; alone], "; "), "\")")
    isempty(d.unobserved) || print(io, " with unobserved ", join(d.unobserved, ", "))
end

"""
Conditional independence of `x` and `y`, given the variables `given`.
"""
struct ConditionalIndependence
    x::Symbol
    y::Symbol
    given::Vector{Symbol}
end

"""
Instrumental variable, given the variables `given`.
"""
struct InstrumentalVariable
    variable::Symbol
    given::Vector{Symbol}
end

show_given(io, given) = isempty(given) || print(io, " | ", join(given, ", "))
Base.show(io::IO, c::ConditionalIndependence) = (print(io, c.x, " _||_ ", c.y); show_given(io, c.given))
Base.show(io::IO, i::InstrumentalVariable) = (print(io, i.variable); show_given(io, i.given))

export
    DAG,
    ConditionalIndependence,
    InstrumentalVariable
