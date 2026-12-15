using CairoMakie

@testset "Makie extension" begin
    @test Base.get_extension(StatisticalRethinking, :MakieExt) !== nothing

    Random.seed!(1)
    df = DataFrame(a = randn(4000), b = randn(4000))   # 4 chains of 1000 draws

    f = trankplot(df, "a")
    @test f isa Figure
    ax = only(filter(x -> x isa Axis, f.content))
    @test length(ax.scene.plots) == 4 * 81

    @test plot_chains(df, [:a, :b]) isa Figure
    f = pairplot(df)
    @test f isa Figure
    @test length(filter(x -> x isa Axis, f.content)) == 4
    @test pairplot(df[1:200, :]; diag = :name, lower = :scatter) isa Figure
    @test_throws ArgumentError pairplot(df; diag = :hist)

    s, f = plot_model_coef(df, [:a, :b]; mname="m")
    @test f isa Figure
    @test s[1].a.lower < s[1].a.mean < s[1].a.upper
    s, f = plot_model_coef("m" => df, [:a])
    @test f isa Figure
end

@testset "plot_model_coef with a long model name" begin
    # label padding used to be negative here (ArgumentError from repeat)
    df = DataFrame(a = randn(100))
    s, f = plot_model_coef(df, [:a]; mname="a_long_model_name")
    @test f isa Figure
end

@testset "plot_model_coef with labels" begin
    df = DataFrame(a = randn(100), b = randn(100))
    s, f = plot_model_coef(df, [:a, :b]; mname = "m", labels = ["a: first", "b: second"])
    ax = only(filter(x -> x isa Axis, f.content))
    ticks = ax.yticks[][2]
    @test any(endswith("a: first"), ticks) && any(endswith("b: second"), ticks)
    @test_throws ArgumentError plot_model_coef(df, [:a, :b]; labels = ["only one"])
end
