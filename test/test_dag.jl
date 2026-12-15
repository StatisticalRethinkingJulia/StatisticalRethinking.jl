using CausalInference, GraphViz, CairoMakie

@testset "DAG" begin
    d = DAG("dag{ D <- A -> M -> D }")
    @test d.vars == [:D, :A, :M]
    @test sort(collect(zip(src.(edges(d.g)), dst.(edges(d.g))))) == [(2, 1), (2, 3), (3, 1)]

    # Separators, newlines, names and attributes
    for s in ("DiGraph d {A->M; M -> D; A->D;}", "A -> M -> D\n D <- A", "A->M [color=red]; M->D; A->D",
            "dag {\n A -> M\n M -> D\n A -> D\n}", "\"A\" -> \"M\" -> \"D\" <- \"A\"")
        e = DAG(s)
        @test Set((e.vars[src(x)], e.vars[dst(x)]) for x in edges(e.g)) == Set([(:A, :M), (:M, :D), (:A, :D)])
    end
    @test DAG("X -> Y; Z").vars == [:X, :Y, :Z]

    # Unobserved variables
    @test DAG("U [unobserved] X <- U -> Y").unobserved == [:U]
    @test DAG("X <- U -> Y"; unobserved = [:U]).unobserved == [:U]
    e = DAG("E <-> W")
    @test e.unobserved == [:U_E_W] && ne(e.g) == 2

    for s in ("X -> ", "-> X", "X -> -> Y", "X -> Y; Y -> X", "X -> X", "X -- Y", "dag{ X -> Y")
        @test_throws ArgumentError DAG(s)
    end
    @test_throws ArgumentError DAG("X -> Y"; unobserved = [:U])

    @test create_tuple_list("DiGraph d {X -> Y -> U}", [:X, :Y, :U]) == [(1, 2), (2, 3)]
    @test create_tuple_list("DiGraph d {U <- X; Y->U;\n}", [:X, :Y, :U]) == [(1, 3), (2, 3)]
    @test_throws ArgumentError create_tuple_list("X -> Z;", [:X, :Y])
    @test gvplot(d) isa GraphViz.Graph
end

# The examples of the book that use R's dagitty
@testset "dagitty examples" begin
    str(x) = string.(x)

    @test str(implied_independencies(DAG("dag{ D <- A -> M }"))) == ["D _||_ M | A"]
    @test isempty(implied_independencies(DAG("dag{ D <- A -> M -> D }")))
    @test length(equivalent_dags(DAG("dag{ M -> K <- N; M -> N }"))) == 6
    @test length(equivalent_dags(DAG("X -> Z <- Y"))) == 1
    @test length(equivalent_dags(DAG("X -> Z -> Y"))) == 3

    plant = DAG("dag{ H_0 -> H_1; F -> H_1; T -> F }")
    @test str(implied_independencies(plant)) == ["F _||_ H_0", "H_0 _||_ T", "H_1 _||_ T | F"]

    dag_6_1 = DAG("dag{ U [unobserved]; X -> Y; X <- U <- A -> C -> Y; U -> B <- C }")
    @test Set(adjustment_sets(dag_6_1, :X, :Y)) == Set([[:A], [:C]])
    @test length(adjustment_sets(dag_6_1, :X, :Y; type = :all)) == 5
    @test backdoor_criterion(dag_6_1, :X, :Y, [:C])
    @test !backdoor_criterion(dag_6_1, :X, :Y, [:B])
    @test is_collider(dag_6_1, :U, :B, :C) && !is_collider(dag_6_1, :A, :C, :Y)
    @test length(all_paths(dag_6_1, :X, :Y)) == 2

    dag_6_2 = DAG("dag{ A -> D; A -> M -> D; A <- S -> M; S -> W -> D }")
    @test Set(Set.(adjustment_sets(dag_6_2, :W, :D))) == Set([Set([:S]), Set([:A, :M])])
    @test str(implied_independencies(dag_6_2)) == ["A _||_ W | S", "D _||_ S | A, M, W", "M _||_ W | S"]

    @test adjustment_sets(DAG("X -> Y"), :X, :Y) == [Symbol[]]
    @test isempty(adjustment_sets(DAG("X -> Y; X <-> Y"), :X, :Y))

    @test str(instrumental_variables(DAG("dag{ Q -> E <- U -> W <- E }"), :E, :W)) == ["Q"]
    @test str(instrumental_variables(DAG("Q -> E -> W; E <-> W; Z -> Q; Z -> W"), :E, :W)) == ["Q | Z"]
    @test isempty(instrumental_variables(DAG("Q -> E -> W; E <-> W; Q -> W"), :E, :W))
    @test str(instrumental_variables(DAG("Q -> E -> K -> W; E <-> W"), :E, :W)) == ["Q"]

    @test_throws ArgumentError adjustment_sets(dag_6_1, :X, :ZZ)
    @test_throws ArgumentError dsep(dag_6_1, :X, :Y, [:ZZ])
end

@testset "estimated graphs" begin
    rng = Random.Xoshiro(1)
    df = DataFrame(X = randn(rng, 1000), Y = randn(rng, 1000))
    df.Z = df.X + df.Y + 0.3randn(rng, 1000)
    wrong = "DiGraph t {X->Y; Z->X;}"

    # The drawing shows what was estimated, not the assumed DAG
    for d in (create_pcalg_gauss_dag("t", df, wrong; p = 0.01), create_ges_dag("t", df, wrong; parallel = false))
        @test occursin("\"X\" -> \"Z\"", d.est_g_dot_str)
        @test occursin("\"Y\" -> \"Z\"", d.est_g_dot_str)
        @test !occursin("\"X\" -> \"Y\"", d.est_g_dot_str)
    end

    # FCI: the default doesn't use the data, gausscitest does
    oracle = create_fci_dag("t", df, wrong)
    data = create_fci_dag("t", df, wrong; p = 0.01, est_func = gausscitest)
    @test oracle.est_func === dseporacle && data.est_func === gausscitest
    has(g, a, b) = has_edge(g.graph, a, b) || has_edge(g.graph, b, a)
    @test has(oracle.est_g, 1, 2) && !has(oracle.est_g, 2, 3)
    @test !has(data.est_g, 1, 2) && has(data.est_g, 2, 3)
    @test gvplot(oracle) isa Figure && gvplot(data) isa Figure
end
