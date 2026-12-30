@testset "CmdStan.jl helpers" begin
    @test notebook_layout() isa HTML
    @test occursin("38%", repr("text/html", notebook_layout(right = "max(200px, 38%)")))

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

        nested = posterior_df(fit; nested = true)
        @test names(nested) == ["mu", "sigma", "b"]
        @test nrow(nested) == 4000
        @test nested.b[1] isa Vector && length(nested.b[1]) == 2
        @test nested.mu == post.mu
        @test [b[2] for b in nested.b] == post[:, "b.2"]

        fs = fit_summary(fit, [:mu, :b, :nothere])
        @test fs.name == ["mu", "b[1]", "b[2]"]
        @test nrow(fit_summary(fit)) > 4

        q = quap(m; data, init = (mu = 3.0, sigma = 1.0, b = [0.0, 0.0]), seed = 1)
        @test distr(q) isa MvNormal && length(distr(q)) == 4
        @test names(posterior_df(q)) == ["mu", "sigma", "b.1", "b.2"]

        q1 = quap(StanModel("srsupport1",
            "data { int W; int L; } parameters { real<lower=0, upper=1> p; }
             model { W ~ binomial(W + L, p); }"); data = (W = 6, L = 3), init = (p = 0.5,))
        @test distr(q1) isa Normal
        @test mean(distr(q1)) ≈ 2 / 3 atol = 0.01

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
    info = cmdstan_info()
    @test info.statisticalrethinking >= v"7"
    @test info.cmdstan_jl >= v"7"
    if haskey(ENV, "CMDSTAN")
        @test info.cmdstan_home == ENV["CMDSTAN"]
        @test info.cmdstan_version isa VersionNumber
    end
    # Without any CmdStan location set
    withenv("CMDSTAN" => nothing, "JULIA_CMDSTAN_HOME" => nothing, "CMDSTAN_HOME" => nothing) do
        if CmdStan._CMDSTAN_HOME[] == ""
            @test cmdstan_info().cmdstan_home === nothing
            @test cmdstan_info().cmdstan_version === nothing
        end
    end
end
