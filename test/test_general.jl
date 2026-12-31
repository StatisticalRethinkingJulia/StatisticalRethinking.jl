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
    m, l, u = estimparam(DataFrame(a = 1.0:5.0, b = 2.0:2.0:10.0))
    @test m ≈ [3.0, 6.0]
    @test all(l .< m .< u)
    mlu = meanlowerupper([1.0 2.0 3.0; 4.0 5.0 6.0])
    @test mlu.mean ≈ [2.0, 5.0]
    @test keys(mlu) == (:mean, :lower, :upper, :raw)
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
