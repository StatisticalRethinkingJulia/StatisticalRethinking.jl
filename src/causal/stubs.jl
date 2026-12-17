# Implemented in the CausalInference extension (needs CausalInference and MetaGraphs)
"""
    create_pcalg_gauss_dag(name, df, g_dot_str; p = 0.25)

Estimate a DAG from the data `df` with the PC algorithm, next to the assumed
DAG `g_dot_str`; returns a [`PCDAG`](@ref).

Implemented in the CausalInference extension.
"""
function create_pcalg_gauss_dag end
"""
    create_fci_dag(name, df, g_dot_str; ...)

Estimate a graph from the data `df` with the FCI algorithm, next to the assumed
DAG `g_dot_str`; returns an [`FCIDAG`](@ref).

Implemented in the CausalInference extension.
"""
function create_fci_dag end
"""
    create_ges_dag(name, df, g_dot_str; method = :gaussian_bic, penalty = 1.0, ...)

Estimate a DAG from the data `df` with the GES algorithm, next to the assumed
DAG `g_dot_str`; returns a [`GESDAG`](@ref).

Implemented in the CausalInference extension.
"""
function create_ges_dag end
"""
# skeleton_graph

The skeleton of the assumed DAG of `d`: the undirected `Graphs.Graph` with
an edge wherever `d.g` has an edge in either direction.

$(SIGNATURES)

Implemented in the CausalInference extension.
"""
function skeleton_graph end
"""
    all_paths(d, f, l)

All paths between the nodes `f` and `l` of the DAG `d`, ignoring the direction
of the edges, as vectors of variable names.

Implemented in the CausalInference extension.
"""
function all_paths end
"""
# to_gv

GraphViz `dot` string of a graph estimated by the FCI algorithm.

$(SIGNATURES)

`g` is the `MetaDiGraph` returned by `CausalInference.fcialg`; `vars`
gives the node names, in column order. Edge marks become arrowheads
(arrow → `normal`, circle → `odot`, tail → `dot`). Used for
`FCIDAG.est_g_dot_str`; pass the result to `gvplot` to draw it.

Implemented in the CausalInference extension.
"""
function to_gv end
"""
    is_in(v, f, l)

`true` when `l` is in `v[f]`, e.g. when `l` is a neighbour of node `f` in an
adjacency list `v`. A helper of the causal functions.

Implemented in the CausalInference extension.
"""
function is_in end
"""
    get_mark(g, f, l)

The edge mark (`:arrow`, `:circle` or `:tail`) of the edge from `f` to `l` in
the `MetaDiGraph` `g` returned by `CausalInference.fcialg`, or `nothing`. Used
by [`to_gv`](@ref).

Implemented in the CausalInference extension.
"""
function get_mark end

"""
    adjustment_sets(d, x, y; type=:minimal)

The sets of observed variables to condition on, to estimate the total causal
effect of `x` on `y`, as R's `dagitty::adjustmentSets()`. `type=:all` also
lists the sets that aren't minimal.

The empty set means that no adjustment is needed. No sets at all means that
the effect can't be estimated by adjustment.

Implemented in the CausalInference extension.
"""
function adjustment_sets end

"""
    implied_independencies(d)

The conditional independencies of the observed variables that the DAG `d`
implies, as R's `dagitty::impliedConditionalIndependencies()`. Only minimal
conditioning sets are listed.

Implemented in the CausalInference extension.
"""
function implied_independencies end

"""
    equivalent_dags(d)

All DAGs that imply the same conditional independencies as `d` (its Markov
equivalence class, `d` included), as R's `dagitty::equivalentDAGs()`.

Implemented in the CausalInference extension.
"""
function equivalent_dags end

"""
    instrumental_variables(d, x, y)

The observed variables that can be used as an instrument for the effect of `x`
on `y`, as R's `dagitty::instrumentalVariables()`. Some are only an instrument
after conditioning on other variables.

Implemented in the CausalInference extension.
"""
function instrumental_variables end

# Implemented in the GraphViz extension (needs GraphViz and CairoMakie)
"""
# create_png_image

Render a `GraphViz.Graph` to a PNG and load it as an image matrix.

$(SIGNATURES)

The result can be shown in a Makie axis, e.g.
`image!(ax, rotr90(create_png_image(g)))`. `gvplot` uses it to draw DAGs
side by side.

Implemented in the GraphViz extension.
"""
function create_png_image end
"""
    gvplot(dot_str)
    gvplot(d::DAG)
    gvplot(d::PCDAG; ...)

Draw a DAG with GraphViz: a `dot` string or a [`DAG`](@ref) as one graph, and
a [`PCDAG`](@ref), [`FCIDAG`](@ref) or [`GESDAG`](@ref) as the assumed and the
estimated graph side by side.

Implemented in the GraphViz extension (needs GraphViz and CairoMakie).
"""
function gvplot end

export
    create_pcalg_gauss_dag,
    create_fci_dag,
    create_ges_dag,
    adjustment_sets,
    implied_independencies,
    equivalent_dags,
    instrumental_variables,
    skeleton_graph,
    all_paths,
    to_gv,
    is_in,
    get_mark,
    create_png_image,
    gvplot
