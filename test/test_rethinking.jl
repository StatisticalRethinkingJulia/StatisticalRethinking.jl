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
