@testset "CmdStan.jl" begin
    @test Base.get_extension(StatBookSuiteTools, :CmdStanExt) !== nothing

    if haskey(ENV, "CMDSTAN")
        stan_model = "
        data { int N; vector[N] y; }
        parameters { real mu; real<lower=0> sigma; vector[2] b; }
        model { mu ~ normal(0, 5); sigma ~ exponential(1); b ~ normal(0, 1);
                y ~ normal(mu, sigma); }"
        Random.seed!(1)
        m = StanModel("srsupport", stan_model)
        data = (N = 50, y = randn(50) .+ 3)
        fit = stan(m, Sample(); data, seed = 1)

        post = posterior_df(fit)
        @test names(post) == ["mu", "sigma", "b.1", "b.2"]
        @test nrow(post) == 4000
        @test mean(post.mu) ≈ 3 atol = 0.5

        s, f = plot_model_coef([fit, fit], [:mu, :sigma])
        @test f isa Figure
        @test s[1].mu.mean ≈ mean(post.mu)

        # loglik and compare_models with a StanResult and a QuapResult
        ll_model = "
        data { int N; vector[N] y; real mu0; }
        parameters { real<lower=0> sigma; }
        model { sigma ~ exponential(1); y ~ normal(mu0, sigma); }
        generated quantities { vector[N] log_lik;
            for (i in 1:N) log_lik[i] = normal_lpdf(y[i] | mu0, sigma); }"
        mll = StanModel("srsupport_ll", ll_model)
        fit_good = stan(mll, Sample(); data = (data..., mu0 = 3.0), seed = 1)
        q_poor = quap(mll; data = (data..., mu0 = 0.0), init = (sigma = 3.0,), seed = 1)
        @test size(loglik(fit_good)) == (4000, 50)
        @test size(loglik(q_poor), 2) == 50
        c = compare_models("poor" => q_poor, "good" => fit_good)
        @test c.model == ["good", "poor"]
    else
        @info "CMDSTAN not set: skipping the CmdStan.jl tests"
    end
end

@testset "cmdstan_info" begin
    @test cmdstan_info().statisticalrethinking == pkgversion(StatisticalRethinking)
    @test cmdstan_info().cmdstan_jl >= v"7"
end
