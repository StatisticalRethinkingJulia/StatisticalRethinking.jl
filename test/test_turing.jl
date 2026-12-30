# The Turing extension, loaded as in a Turing notebook
module TuringTests

using StatisticalRethinking, Turing, MCMCChains, Test
using Turing.Bijectors: ordered
using CmdStan: CmdStan, StanModel     # for compare_with_stan

@test Base.get_extension(StatisticalRethinking, :TuringExt) !== nothing

# The same model as in test_cmdstan.jl, written for Turing.jl
@model function test_model(y)
    mu ~ Normal(0, 5)
    sigma ~ Exponential(1)
    b ~ filldist(Normal(0, 1), 2)
    for i in eachindex(y)
        y[i] ~ Normal(mu, sigma)
    end
end

@testset "Turing.jl helpers" begin
    Random.seed!(1)
    y = randn(50) .+ 3
    m = test_model(y)
    chn = turing_sample(m; ndraws = 500, nchains = 2, rng = Xoshiro(1))

    post = posterior_df(chn)
    @test names(post) == ["mu", "sigma", "b.1", "b.2"]
    @test nrow(post) == 1000
    @test mean(post.mu) ≈ 3 atol = 0.5
    @test all(post.sigma .> 0)
    # chains stacked, in order
    @test post.mu[501:1000] == vec(chn[:mu].data[:, 2])

    # elapsed time, kept with the draws
    @test turing_elapsed(chn) > 0
    @test turing_elapsed(post) == turing_elapsed(chn)
    @test turing_elapsed(post[:, ["mu", "sigma"]]) == turing_elapsed(chn)
    @test ismissing(turing_elapsed(DataFrame(mu = [1.0])))

    s = turing_summary(chn)
    @test s.parameters == names(post)
    @test all(s.rhat .< 1.05)
    ss = sampler_summary(chn)
    @test nrow(ss) == 2 && all(0 .< ss.acceptance_rate .<= 1)
    @test size(draws_array(chn)) == (500, 2, 4)

    # Stan-style names, matrices column-major as in CmdStan
    sn = Base.get_extension(StatisticalRethinking, :TuringExt).stan_name
    @test sn(Symbol("b[2]")) == "b.2"
    @test sn("S[1, 2]") == "S.1.2"
    @test sn(:sigma) == "sigma"
    @test sn("L.L[2, 1]") == "L.2.1"

    @testset "init" begin
        ci = turing_sample(m; ndraws = 50, nchains = 2, rng = Xoshiro(3),
            init = (mu = 3.0, sigma = 1.0, b = [0.0, 0.0]))
        @test size(ci, 3) == 2
    end

    @testset "pointwise_loglik" begin
        ll = pointwise_loglik(m, chn)
        @test size(ll) == (1000, 50)
        @test ll[:, 7] ≈ logpdf.(Normal.(post.mu, post.sigma), y[7])
        @test size(compare_models("m" => ll; criterion = :PSIS)) == (1, 7)
    end

    @testset "turing_summary of a DataFrame" begin
        ps = copy(post)
        @test Matrix(turing_summary(ps; nchains = 2)[:, 2:end]) ≈ Matrix(s[:, 2:end])
        ps.two_mu = 2 .* ps.mu
        @test turing_summary(ps; nchains = 2).mean[5] ≈ 2 * s.mean[1]
    end

    @testset "ReverseDiff" begin
        yr = [1.2, 0.3, -0.4, 2.1, 0.9]
        @model function mr(y)
            mu ~ Normal(0, 2)
            sigma ~ Exponential(1)
            for i in eachindex(y)
                y[i] ~ Normal(mu, sigma)
            end
        end
        rf = turing_summary(turing_sample(mr(yr); rng = Xoshiro(3)))
        rr = turing_summary(turing_sample(mr(yr); rng = Xoshiro(3),
            sampler = NUTS(; adtype = AutoReverseDiff(; compile = true))))
        @test rr.mean ≈ rf.mean rtol = 0.1
    end

    @testset "ordered" begin
        @model function mo()
            c ~ ordered(MvNormal(zeros(3), 2.0 * I))
        end
        co = turing_sample(mo(); ndraws = 200, nchains = 1, rng = Xoshiro(2))
        po = posterior_df(co)
        @test names(po) == ["c.1", "c.2", "c.3"]
        @test all(po[!, "c.1"] .< po[!, "c.2"] .< po[!, "c.3"])
    end

    @testset "turing_quap" begin
        # Globe tossing (chapter 2): mode 6/9, sd 0.157 as in the book
        @model function globe(k)
            p ~ Uniform(0, 1)
            k ~ Binomial(9, p)
        end
        q = turing_quap(globe(6))
        @test q.converged
        @test q.mode[1] ≈ 2 / 3 atol = 1e-4
        @test sqrt(q.vcov[1, 1]) ≈ 0.157 atol = 0.001
        @test distr(q) isa Normal
        @test size(posterior_df(q; draws = 10)) == (10, 1)

        # m4.1 (chapter 4): book: mu 154.61 (sd 0.41), sigma 7.73 (sd 0.29)
        howell = CSV.read(sr_datadir("Howell1.csv"), DataFrame)
        h = howell[howell.age .>= 18, :height]
        @model function m4_1(h)
            mu ~ Normal(178, 20)
            sigma ~ Uniform(0, 50)
            for i in eachindex(h)
                h[i] ~ Normal(mu, sigma)
            end
        end
        q = turing_quap(m4_1(h); init = (mu = 170.0, sigma = 10.0))
        @test q.names == ["mu", "sigma"]
        @test q.mode ≈ [154.61, 7.73] atol = 0.01
        @test sqrt.([q.vcov[1, 1], q.vcov[2, 2]]) ≈ [0.41, 0.29] atol = 0.01
        @test distr(q) isa MvNormal
        @test StatisticalRethinking.quap_summary(q).parameters == ["mu", "sigma"]
        # m4.3 from this init: the optimizer stops at the bound sigma = 50
        w = howell[howell.age .>= 18, :weight]; x̄ = mean(w)
        @model function m4_3(h, w)
            a ~ Normal(178, 20)
            b ~ LogNormal(0, 1)
            sigma ~ Uniform(0, 50)
            for i in eachindex(h)
                h[i] ~ Normal(a + b * (w[i] - x̄), sigma)
            end
        end
        q3 = turing_quap(m4_3(h, w); init = (a = mean(h), b = 1.0, sigma = std(h)))
        @test q3.converged
        @test q3.mode ≈ [154.60, 0.90, 5.07] atol = 0.01
        @test occursin("Quadratic approximation", sprint(show, MIME"text/plain"(), q))

        # pointwise log likelihood of quap draws, with a vector parameter
        yq = [0.1, 0.5, 2.1, 1.9]; gq = [1, 1, 2, 2]
        @model function mq(y, g)
            a ~ filldist(Normal(0, 5), 2)
            sigma ~ Exponential(1)
            for i in eachindex(y)
                y[i] ~ Normal(a[g[i]], sigma)
            end
        end
        qq = turing_quap(mq(yq, gq))
        @test qq.names == ["a.1", "a.2", "sigma"]
        # an empty vector parameter (no slopes) has no names, and the names stay Strings
        @model function m0(y)
            a ~ Normal(0, 5)
            b ~ filldist(Normal(0, 1), 0)
            y ~ Normal(a, 1)
        end
        q0 = turing_quap(m0(0.5))
        @test q0.names == ["a"] && q0.names isa Vector{String}
        @test q0.mode[1] ≈ 0.5 / (1 + 1 / 25) atol = 1e-4
        llq = pointwise_loglik(mq(yq, gq), qq; draws = 100, rng = Xoshiro(3))
        pq = posterior_df(qq; draws = 100, rng = Xoshiro(3))
        @test size(llq) == (100, 4)
        @test llq[7, 3] ≈ logpdf(Normal(pq[7, "a.2"], pq[7, "sigma"]), yq[3])
    end

    @testset "Regression" begin
        Random.seed!(5)
        x1, x2 = randn(200), randn(200)
        yreg = 0.3 .+ 0.8 .* x1 .- 0.5 .* x2 .+ 0.4 .* randn(200)
        mreg = Regression(yreg, (b1 = x1, b2 = x2), 1.0, 1.0)
        creg = turing_sample(mreg; ndraws = 500, rng = Xoshiro(5))
        preg = posterior_df(creg)
        @test names(preg) == ["a", "b1", "b2", "sigma"]
        @test turing_summary(creg).mean ≈ [0.3, 0.8, -0.5, 0.4] atol = 0.1
        qreg = turing_quap(mreg)
        @test qreg.names == ["a", "b1", "b2", "sigma"]
        @test qreg.mode ≈ [0.3, 0.8, -0.5, 0.4] atol = 0.1
        @test size(pointwise_loglik(mreg, creg)) == (2000, 200)
        @test size(pointwise_loglik(mreg, qreg; draws = 50)) == (50, 200)
        # The log density by hand
        θ = (a = 0.1, b = [0.2, 0.3], sigma = 0.5)
        lp = logpdf(Normal(0, 1), 0.1) + logpdf(Normal(0, 1), 0.2) + logpdf(Normal(0, 1), 0.3) +
            logpdf(Exponential(1), 0.5) + sum(logpdf.(Normal.(0.1 .+ 0.2 .* x1 .+ 0.3 .* x2, 0.5), yreg))
        @test logjoint(turing_model(mreg), θ) ≈ lp
        # No outcome: the priors
        pr = posterior_df(turing_sample(Regression(Float64[], (b = x1,), 0.2, 0.5); ndraws = 500,
            rng = Xoshiro(1)))
        @test std(pr.a) ≈ 0.2 rtol = 0.2
    end

    if haskey(ENV, "CMDSTAN")
        @testset "Same posterior as Stan" begin
            stan_model = "
            data { int N; vector[N] y; }
            parameters { real mu; real<lower=0> sigma; vector[2] b; }
            model { mu ~ normal(0, 5); sigma ~ exponential(1); b ~ normal(0, 1);
                    y ~ normal(mu, sigma); }"
            post2 = posterior_df(turing_sample(m; rng = Xoshiro(2)))
            res = compare_with_stan("m.test", stan_model, (N = 50, y = y), post2; seed = 1)
            @test res.comparison.model == fill("m.test", 4)
            @test all(abs.(res.comparison.z) .< 0.15)
            @test res.timing.model == "m.test"
            @test res.model isa StanModel
            @test res.timing.turing_s == turing_elapsed(post2)
            @test res.timing.stan_s > 0 && res.timing.stan_chains_s > 0 && res.timing.stan_compile_s >= 0
        end
    end
end

end # module
