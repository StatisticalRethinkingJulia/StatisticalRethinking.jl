@testset "sim_happiness" begin
    d = sim_happiness(; seed=1, n_years=4, n_births=10)
    @test size(d) == (40, 3)
    @test names(d) == ["age", "happiness", "married"]
    @test sort(unique(d.age)) == 1:4
    @test all(d.married .== 0)    # nobody reaches the age of marriage in 4 years
    d = sim_happiness(; seed=1977, n_years=1000)
    @test size(d) == (1300, 3)
    @test any(d.married .== 1)
end

@testset "create_observation_matrix" begin
    @test create_observation_matrix([1.0, 2.0], 3) == [1.0 1.0 1.0; 2.0 4.0 8.0]
    @test create_observation_matrix([1.0, 2.0], 1) == reshape([1.0, 2.0], 2, 1)
end

@testset "sim_train_test" begin
    Random.seed!(1)
    y, x_train, x_test = sim_train_test(; N=20, K=3, rho=[0.15, -0.4])
    @test length(y) == 20
    @test size(x_train) == (20, 3)
    @test size(x_test) == (20, 3)
end

@testset "lppd" begin
    df = DataFrame(:mu => [0.0, 1.0])
    @test lppd(df, (r, x) -> Normal(r.mu + x, 1.0), 0:3, 3:-1:0) ≈
        [-3.5331959794720684, -1.1380087295845114, -1.9106724357818656, -6.082335295491998]
end

@testset "sample rows of a DataFrame" begin
    df = DataFrame(a = 1:10, b = 11:20)
    s = sample(df, 25)
    @test s isa DataFrame
    @test nrow(s) == 25
    @test all(s.b .== s.a .+ 10)          # rows stay intact
    s = sample(Random.Xoshiro(1), df, 10; replace=false, ordered=true)
    @test s.a == 1:10
    @test sample(Random.Xoshiro(2), df, 5) == sample(Random.Xoshiro(2), df, 5)
end

@testset "logistic and summary_value" begin
    @test logistic(0.0) == 0.5
    ms = DataFrame(parameters = ["a", "b"], mean = [1.0, 2.0], std = [0.1, 0.2])
    @test summary_value(ms, :b, :mean) == 2.0
    @test summary_value(ms, "a", "std") == 0.1
    fs = DataFrame(name = ["a", "b[1]"], Mean = [1.0, 3.0])
    @test summary_value(fs, "b[1]", :Mean) == 3.0
    @test_throws ArgumentError summary_value(ms, :c, :mean)
end

@testset "psisloo and waic" begin
    # Normal model with known sd: compare with exact leave-one-out
    rng = Random.Xoshiro(7)
    y = randn(rng, 20)
    n = length(y)
    mu = mean(y) .+ randn(rng, 4000) ./ sqrt(n)
    ll = [logpdf(Normal(m, 1), yi) for m in mu, yi in y]
    exact = [logpdf(Normal((sum(y) - yi) / (n - 1), sqrt(1 + 1 / (n - 1))), yi) for yi in y]

    loo, loos, ks = psisloo(ll)
    @test loos ≈ exact atol = 0.03
    @test loo ≈ sum(loos)
    @test length(ks) == n
    @test psisloo(collect(ll')')[2] ≈ loos     # also accepts an adjoint

    w = waic(ll)
    @test w.WAIC ≈ -2loo atol = 0.1
    @test w.WAIC ≈ -2 * (w.lppd - w.penalty)
    @test sum(waic(ll; pointwise = true).WAIC) ≈ w.WAIC

    @test var2([1, 2, 3]) ≈ 2 / 3
    @test pk_qualify([0.1, 0.5, 0.6, 0.7, 0.9, 1.0, 1.1, Inf, NaN]) ==
        (good = 2, ok = 2, bad = 2, very_bad = 3)
end

@testset "compare_models" begin
    Random.seed!(1)
    y = randn(30)
    # Log likelihoods of two models for the same observations: a good and a poor one
    good = [logpdf(Normal(0.0 + 0.05randn(), 1.0), yi) for _ in 1:500, yi in y]
    poor = [logpdf(Normal(2.0 + 0.05randn(), 1.0), yi) for _ in 1:500, yi in y]
    for criterion in (:WAIC, :PSIS)
        c = compare_models("poor" => poor, "good" => good; criterion)
        @test c.model == ["good", "poor"]
        @test names(c) == ["model", string(criterion), "SE", "d$(criterion)", "dSE", "p$(criterion)", "weight"]
        @test ismissing(c.dSE[1]) && c.dSE[2] > 0
        @test c[1, "d$(criterion)"] == 0
        @test c.weight[1] > 0.99
    end
    c = compare_models("good" => good; digits = nothing)
    @test c.WAIC[1] ≈ waic(good).WAIC
    @test loglik(good) === good
    @test_throws ArgumentError compare_models("good" => good; criterion = :LOO)
end
