# Code shared by the DynamicHMC and Turing projects (moved here from their
# support packages in v6 and v7).

@testset "Stan-style lpmfs" begin
    for (k, n, eta) in [(0, 5, -1.3), (3, 10, 0.4), (7, 7, 2.0)]
        @test binomial_logit_lpmf(k, n, eta) ≈ logpdf(Binomial(n, logistic(eta)), k)
    end
    @test isfinite(binomial_logit_lpmf(3, 10, 40.0))   # logistic(40.0) rounds to 1
    for (k, eta) in [(0, -0.5), (4, 1.2), (30, 3.3)]
        @test poisson_log_lpmf(k, eta) ≈ logpdf(Poisson(exp(eta)), k)
    end
    @test categorical_logit_lpmf(2, (0.3, -1.1, 0.0)) ≈ log(softmax([0.3, -1.1, 0.0])[2])
    for (k, eta, phi) in [(0, 0.5, 2.0), (7, 2.1, 0.7), (40, 3.0, 15.0)]
        mu = exp(eta)
        @test neg_binomial_2_log_lpmf(k, eta, phi) ≈ logpdf(NegativeBinomial(phi, phi / (mu + phi)), k)
    end
    c = [-1.9, -1.2, -0.7, 0.3, 0.9, 1.8]
    for eta in [-0.8, 0.0, 1.3]
        p = diff([0.0; 1 .- logistic.(eta .- c); 1.0])
        @test [ordered_logistic_lpmf(k, eta, c) for k in 1:7] ≈ log.(p)
    end
    @test isfinite(ordered_logistic_lpmf(4, 50.0, c))
end

@testset "compare_posteriors" begin
    p1 = DataFrame("a.1" => [1.0, 2.0, 3.0], "a.2" => [0.0, 0.0, 3.0], "b" => [1.0, 1.0, 4.0])
    p2 = DataFrame("a.1" => [2.0, 3.0, 4.0], "b" => [1.0, 2.0, 3.0])
    c = compare_posteriors(p1, p2; labels = ("dhmc", "stan"))
    @test c.parameters == ["a.1", "b"]
    @test c.z ≈ [-1.0, 0.0]
    @test names(c) == ["parameters", "mean_dhmc", "mean_stan", "sd_dhmc", "sd_stan", "z"]
    @test compare_posteriors(p1, p2, [:a]; labels = ("turing", "stan")).parameters == ["a.1"]
end

@testset "generic functions" begin
    # Declared here; the methods are in the extensions
    for f in (posterior_df, fit_summary, distr, pointwise_loglik)
        @test f isa Function
        @test parentmodule(f) === StatisticalRethinking
    end
end

@testset "Regression" begin
    x1, x2 = randn(20), randn(20)
    y = x1 .- x2
    # The log density by hand
    θ = (a = 0.1, b1 = 0.2, b2 = 0.3, sigma = 0.5)
    @test Regression(y, (b1 = x1, b2 = x2), 1.0, 2.0)(θ) ≈ logpdf(Normal(0, 1), 0.1) +
        logpdf(Normal(0, 2), 0.2) + logpdf(Normal(0, 2), 0.3) + logpdf(Exponential(1), 0.5) +
        sum(logpdf.(Normal.(0.1 .+ 0.2 .* x1 .+ 0.3 .* x2, 0.5), y))
end
