module GraphVizExt

using CairoMakie, StatisticalRethinking, DocStringExtensions
using GraphViz

import StatisticalRethinking: create_png_image, gvplot

"""
Show GraphViz representation of a dot_str.

$(SIGNATURES)

## Required arguments
* `d::AbstractString` : Dot representation of the DAG graph

Exported
"""
StatisticalRethinking.gvplot(d::AbstractString) = GraphViz.load(IOBuffer(d))

StatisticalRethinking.gvplot(d::DAG) = gvplot(d.g_dot_str)

function create_png_image(g::T) where {T <: GraphViz.Graph}
    tmpdir = mktempdir()
    tb_g = open(joinpath(tmpdir, "dot_g.png"), "w")
    show(tb_g, MIME"image/png"(), g)
    close(tb_g)
    img_g = CairoMakie.load(joinpath(tmpdir, "dot_g.png"))
    img_g
end

function StatisticalRethinking.gvplot(d::PCDAG; 
    title_g = "Generational causal graph",
    title_est_g = "PC estimated causal graph")

    g1 = GraphViz.Graph(d.g_dot_str)
    g2 = GraphViz.Graph(d.est_g_dot_str)

    f = Figure(;size =  default_figure_resolution)

    # g
    ax = Axis(f[1, 1]; aspect=DataAspect(), title=title_g)
    CairoMakie.image!(rotr90(create_png_image(g1)))
    hidedecorations!(ax)
    hidespines!(ax)

    # Est_g
    title = isnothing(d.p) ? title_est_g : title_est_g * " (p = $(round(d.p, digits=3)))"
    ax = Axis(f[1, 2]; aspect=DataAspect(), title)
    Makie.image!(rotr90(create_png_image(g2)))
    hidedecorations!(ax)
    hidespines!(ax)

    f
end

function StatisticalRethinking.gvplot(d::GESDAG; 
    title_g = "Generational causal graph",
    title_est_g = "GES estimated causal graph")

    g1 = GraphViz.Graph(d.g_dot_str)
    g2 = GraphViz.Graph(d.est_g_dot_str)

    f = Figure(;size =  default_figure_resolution)

    # g
    ax = Axis(f[1, 1]; aspect=DataAspect(), title=title_g)
    CairoMakie.image!(rotr90(create_png_image(g1)))
    hidedecorations!(ax)
    hidespines!(ax)

    # Est_g
    title = isnothing(d.penalty) ? title_est_g : title_est_g * " (penalty = $(round(d.penalty, digits=1)))"
    ax = Axis(f[1, 2]; aspect=DataAspect(), title)
    Makie.image!(rotr90(create_png_image(g2)))
    hidedecorations!(ax)
    hidespines!(ax)

    f
end

function gvplot(d::FCIDAG;
    title_g = "Generational causal graph",
    title_est_g = nameof(d.est_func) == :dseporacle ? "What FCI can find out about this graph" :
        "FCI estimated causal graph (p = $(round(d.p, digits=3)))")

    g1 = GraphViz.Graph(d.g_dot_str)
    g2 = GraphViz.Graph(d.est_g_dot_str)
    
    f = Figure(;size =  default_figure_resolution)

    # g
    ax = Axis(f[1, 1]; aspect=DataAspect(), title=title_g)
    CairoMakie.image!(rotr90(create_png_image(g1)))
    hidedecorations!(ax)
    hidespines!(ax)

    # est_g
    ax = Axis(f[1, 2]; aspect=DataAspect(), title=title_est_g)
    CairoMakie.image!(rotr90(create_png_image(g2)))
    hidedecorations!(ax)
    hidespines!(ax)
    
    f
end

end
