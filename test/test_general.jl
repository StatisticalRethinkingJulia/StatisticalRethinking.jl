@testset "sr_datadir" begin
    # The files the notebooks of the three projects read
    for f in ("Boxes.csv", "Howell1.csv", "Hurricanes.csv", "Kline.csv", "Kline2.csv",
            "Lynx_Hare.csv", "Moralizing_gods.csv", "Panda_nuts.csv", "Primates301.csv",
            "Primates301_tree.csv", "Trolley.csv", "UCBadmit.csv", "WaffleDivorce.csv",
            "bangladesh.csv", "cars.csv", "cherry_blossoms.csv", "chimpanzees.csv",
            "islandsDistMatrix.csv", "kl_dyads.csv", "kl_households.csv", "milk.csv",
            "nettle.csv", "reedfrogs.csv", "rugged.csv", "tulips.csv")
        @test isfile(sr_datadir(f))
    end
    howell1 = CSV.read(sr_datadir("Howell1.csv"), DataFrame; delim=';')
    @test size(howell1) == (544, 4)
end

@testset "intervals" begin
    @test PI(1:10) ≈ [1.495, 9.505]
    @test PI(1:10; perc_prob=0.1) ≈ [5.05, 5.95]
    x = collect(1.0:100.0)
    @test hpdi(x; alpha=0.1) == [1.0, 91.0]
    m, l, u = estimparam(DataFrame(a = 1.0:5.0, b = 2.0:2.0:10.0))
    @test m ≈ [3.0, 6.0]
    @test all(l .< m .< u)
    mlu = meanlowerupper([1.0 2.0 3.0; 4.0 5.0 6.0])
    @test mlu.mean ≈ [2.0, 5.0]
    @test keys(mlu) == (:mean, :lower, :upper, :raw)
end

@testset "link and simulate" begin
    d = DataFrame(:a => [1, 2], :b => [1, 1])
    @test link(d, (r, x) -> r.a + x * r.b, 1:2) == [[2, 3], [3, 4]]

    d = DataFrame(:mu => [1.0, 2.0], :sigma => [0.0, 0.0])
    # One vector per x value (as `link`), with one value per row
    @test simulate(d, (r, x) -> Normal(r.mu + x, r.sigma), [0, 10]) == [[1.0, 2.0], [11.0, 12.0]]
    dists = simulate(d, (r, x) -> Normal(r.mu + x, r.sigma), [0, 10]; return_dist=true)
    @test dists[2][1] == Normal(11.0, 0.0)

    df = DataFrame(a = [1.0, 1.0], b = [2.0, 2.0], s = [0.0, 0.0])
    @test simulate(df, [:a, :b, :s], [0.0, 1.0]) == [1.0 3.0; 1.0 3.0]

    # X -> M -> D and X -> D: M = 1 + 2X, D = 10 + 3X + 0.5M
    df = DataFrame(aM = [1.0], bXM = [2.0], sM = [0.0], a = [10.0], bX = [3.0], bM = [0.5], s = [0.0])
    m_sim, d_sim = simulate(df, [:aM, :bXM, :sM], [0.0, 1.0], [:a, :bX, :bM, :s])
    @test m_sim == [1.0 3.0]
    @test d_sim == [10.5 14.5]
    @test_throws ArgumentError simulate(df, [:aM, :bXM, :sM], [0.0], [:bM, :s])
end

@testset "model_summary" begin
    Random.seed!(1)
    df = DataFrame(a = randn(10_000) .+ 5, b = 2 .* randn(10_000))
    ms = model_summary(df, [:a, :b])
    @test names(ms) == ["parameters", "median", "mad_sd", "mean", "std"]
    @test ms.parameters == ["a", "b"]
    @test ms.mean[1] ≈ 5 atol=0.05
    @test ms.std[2] ≈ 2 atol=0.05
    @test model_summary(df, ["a"]).parameters == ["a"]
end

@testset "scale_df_cols!" begin
    df = DataFrame(x = [1.0, 2.0, 3.0], y = [2.0, 4.0, 9.0])
    scale_df_cols!(df, :x)
    @test df.x_s ≈ [-1.0, 0.0, 1.0]
    scale_df_cols!(df, [:y], "_z")
    @test mean(df.y_z) ≈ 0 atol=1e-12
    @test std(df.y_z) ≈ 1
end

@testset "logprob" begin
    # StatisticalRethinking form: posterior with a, b.1..b.k, sigma
    post = DataFrame(:a => [0.0, 1.0], Symbol("b.1") => [1.0, 1.0], :sigma => [1.0, 2.0])
    x = reshape([0.0, 1.0, 2.0], 3, 1)
    y = [0.0, 1.0, 2.0]
    lp = logprob(post, x, y, 1)
    @test size(lp) == (2, 3)
    @test lp[1, 2] ≈ logpdf(Normal(1.0, 1.0), 1.0)
    @test lp[2, 3] ≈ logpdf(Normal(3.0, 2.0), 2.0)

    # RegressionAndOtherStories form: nested b column and explicit sigma
    ndf = DataFrame(a = [0.0, 1.0], b = [[1.0], [1.0]])
    @test logprob(ndf, x, y, [1.0, 2.0], 1) ≈ lp
end
