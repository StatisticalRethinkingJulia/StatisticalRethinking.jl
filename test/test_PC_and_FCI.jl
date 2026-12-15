begin
    # Graphics related packages
    using CairoMakie
    using GraphViz
    using Graphs
    using MetaGraphs
    using Test

    # DAG support
    using CausalInference

    # Project support functions
    using StatisticalRethinking
end

let
    Random.seed!(1)
    N = 1000
    global p = 0.01
    x = rand(N)
    v = x + rand(N) * 0.25
    w = x + rand(N) * 0.25
    z = v + w + rand(N) * 0.25
    s = z + rand(N) * 0.25

    #global nt = (x=x, v=v, w=w, z=z, s=s)
    global df = DataFrame(x=x, v=v, w=w, z=z, s=s)
    global covm = NamedArray(cov(Array(df)), (names(df), names(df)), ("Rows", "Cols"))
    df
end

g_dot_str="DiGraph dag_1 {x->v; v->z; x->w; w->z; z->s;}";

vars = Symbol.(names(df))

g = pcalg(df, 0.25, gausscitest)
g |> display

g = pcalg(df, 0.25, cmitest)
g |> display

dag_1 = create_pcalg_gauss_dag("dag_1", df, g_dot_str)
dag_1.est_g |> display

g_oracle = fcialg(5, dseporacle, dag_1.g)
g_oracle |> display

g_gauss = fcialg(df, 0.05, gausscitest)
g_gauss |> display

@testset "extensions loaded" begin
    @test Base.get_extension(StatisticalRethinking, :CausalInferenceExt) !== nothing
    @test Base.get_extension(StatisticalRethinking, :GraphVizExt) !== nothing
end

fig_dags = let
    fci_oracle_dot_str = to_gv(g_oracle, dag_1.vars)
    fci_gauss_dot_str = to_gv(g_gauss, dag_1.vars)
    g1 = GraphViz.Graph(dag_1.g_dot_str)
    g2 = GraphViz.Graph(dag_1.est_g_dot_str)
    g3 = GraphViz.Graph(fci_oracle_dot_str)
    g4 = GraphViz.Graph(fci_gauss_dot_str)
    f = Figure(;size = default_figure_resolution)
    ax = Axis(f[1, 1]; aspect=DataAspect(), title="True (generational) DAG")
    CairoMakie.image!(rotr90(create_png_image(g1)))
    hidedecorations!(ax)
    hidespines!(ax)
    ax = Axis(f[1, 2]; aspect=DataAspect(), title="PC estimated DAG")
    CairoMakie.image!(rotr90(create_png_image(g2)))
    hidedecorations!(ax)
    hidespines!(ax)
    ax = Axis(f[2, 1]; aspect=DataAspect(), title="FCI oracle estimated DAG")
    CairoMakie.image!(rotr90(create_png_image(g3)))
    hidedecorations!(ax)
    hidespines!(ax)
    ax = Axis(f[2, 2]; aspect=DataAspect(), title="FCI gauss estimated DAG")
    CairoMakie.image!(rotr90(create_png_image(g4)))
    hidedecorations!(ax)
    hidespines!(ax)
    f
end

@testset "gvplot and DAG constructors" begin
    @test fig_dags isa Figure
    @test gvplot(dag_1) isa Figure
end

println("Dag_ges")
@time dag_4 = create_ges_dag("ges", df, g_dot_str; penalty=1.0);

println("Dag_fci")
@time dag_5 = create_fci_dag("fci", df, g_dot_str);

println("Dag_pcalg_gauss")
@time dag_3 = create_pcalg_gauss_dag("pc", df, g_dot_str);

@testset "PC & FCI" begin

    @test dag_5 isa FCIDAG
    @test dag_5.est_g isa MetaGraphs.MetaDiGraph
    @test occursin("--", dag_5.est_g_dot_str)
    @test dag_4 isa GESDAG
    @test gvplot(dag_4) isa Figure
    @test gvplot(dag_5) isa Figure
    @test dag_3 isa PCDAG

    @test dsep(dag_1, :x, :v) == false

    @test dsep(dag_1, :x, :s, [:w]) == false

    @test dsep(dag_1, :x, :s, [:z]) == true

    @test dsep(dag_1, :x, :z, [:v, :w]) == true

    @test backdoor_criterion(dag_1, :x, :v) == true

    @test backdoor_criterion(dag_1, :x, :w) == true

    @test backdoor_criterion(dag_1, dag_1.g, :x, :w) == true

    @test backdoor_criterion(dag_1, dag_1.est_g, :x, :w) == false

    @test backdoor_criterion(dag_1, g_oracle, :x, :v) == false

    @test backdoor_criterion(dag_1, g_gauss, :x, :v) == false

    @test dsep(dag_1, g_oracle, :x, :z, [:v, :w]) == false

    @test dsep(dag_1, dag_1.g, :x, :z, [:v, :w]) == true

end
@testset "all_paths" begin
    fadj = deepcopy(dag_1.g.fadjlist)
    n_edges = ne(dag_1.g)
    bd = backdoor_criterion(dag_1, :x, :v)

    paths = all_paths(dag_1, :x, :z)
    @test Set(paths) == Set([[:x, :v, :z], [:x, :w, :z]])

    # skeleton_graph (used by all_paths) must not modify the DAG's own graph
    @test dag_1.g.fadjlist == fadj
    @test ne(dag_1.g) == n_edges
    @test backdoor_criterion(dag_1, :x, :v) == bd
    @test Set(all_paths(dag_1, :x, :z)) == Set(paths)
end
