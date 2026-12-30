# The DynamicHMC extension, loaded as in a DynamicHMC notebook
module DHMCTests

using StatisticalRethinking, DynamicHMC, TransformVariables, Test
using CmdStan     # for compare_with_stan

@test Base.get_extension(StatisticalRethinking, :DynamicHMCExt) !== nothing

# The same model as in test_cmdstan.jl, written for DynamicHMC.jl
struct TestModel
    y::Vector{Float64}
end

loglik_terms(m::TestModel, θ) = [logpdf(Normal(θ.mu, θ.sigma), y) for y in m.y]
(m::TestModel)(θ) = logpdf(Normal(0, 5), θ.mu) + logpdf(Exponential(1), θ.sigma) +
    sum(x -> logpdf(Normal(0, 1), x), θ.b) + sum(loglik_terms(m, θ))

@testset "DynamicHMC.jl helpers" begin
    Random.seed!(1)
    m = TestModel(randn(50) .+ 3)
    t = as((mu = asℝ, sigma = asℝ₊, b = as(Vector, 2)))
    r = dhmc_sample(m, t; ndraws = 500, nchains = 2, rng = Xoshiro(1))

    post = posterior_df(r)
    @test names(post) == ["mu", "sigma", "b.1", "b.2"]
    @test nrow(post) == 1000
    @test mean(post.mu) ≈ 3 atol = 0.5
    @test all(post.sigma .> 0)

    # elapsed time per chain, kept with the draws
    @test length(r.elapsed) == 2 && all(r.elapsed .> 0)
    @test dhmc_elapsed(r) == sum(r.elapsed)
    @test dhmc_elapsed(post) == dhmc_elapsed(r)
    @test dhmc_elapsed(post[:, ["mu", "sigma"]]) == dhmc_elapsed(r)
    @test ismissing(dhmc_elapsed(DataFrame(mu = [1.0])))

    s = dhmc_summary(r)
    @test s.parameters == names(post)
    @test all(s.rhat .< 1.05)
    @test occursin("acceptance rate", sprint(show, tree_summary(r)))

    # Stan-style names for matrices: column-major, as in CmdStan
    θ = TransformVariables.transform(as((S = as(Array, 2, 2),)), zeros(4))
    @test StatisticalRethinking.flat_names(θ) == ["S.1.1", "S.2.1", "S.1.2", "S.2.2"]
    # an empty vector parameter (e.g. no slopes) has no names, and the names stay Strings
    θ0 = TransformVariables.transform(as((a = asℝ, b = as(Vector, 0))), zeros(1))
    @test StatisticalRethinking.flat_names(θ0) == ["a"]
    @test StatisticalRethinking.flat_names(θ0) isa Vector{String}
    q0 = dhmc_quap(θ -> logpdf(Normal(θ.a, 1), 0.5), as((a = asℝ, b = as(Vector, 0))))
    @test q0.names == ["a"]

    # pointwise log likelihood of quap draws, with a vector parameter
    yq = [0.1, 0.5, 2.1, 1.9]; gq = [1, 1, 2, 2]
    mq(θ) = sum(logpdf.(Normal.(θ.a[gq], θ.sigma), yq)) + sum(logpdf.(Normal(0, 5), θ.a)) + logpdf(Exponential(1), θ.sigma)
    qq = dhmc_quap(mq, as((a = as(Vector, 2), sigma = asℝ₊)))
    llq = pointwise_loglik(θ -> logpdf.(Normal.(θ.a[gq], θ.sigma), yq), qq; draws = 100, rng = Xoshiro(3))
    pq = posterior_df(qq; draws = 100, rng = Xoshiro(3))
    @test size(llq) == (100, 4)
    @test llq[7, 3] ≈ logpdf(Normal(pq[7, "a.2"], pq[7, "sigma"]), yq[3])
    @test q0.mode[1] ≈ 0.5 atol = 1e-6

    @testset "pointwise_loglik" begin
        ll = pointwise_loglik(θ -> loglik_terms(m, θ), r)
        @test size(ll) == (1000, 50)
        @test ll[:, 7] ≈ logpdf.(Normal.(post.mu, post.sigma), m.y[7])
        @test size(compare_models("m" => ll; criterion = :PSIS)) == (1, 7)
    end

    @testset "ReverseDiff" begin
        y = [1.2, 0.3, -0.4, 2.1, 0.9]
        mf(θ) = logpdf(Normal(0, 2), θ.mu) + logpdf(Exponential(1), θ.sigma) + sum(logpdf.(Normal(θ.mu, θ.sigma), y))
        tf = as((mu = asℝ, sigma = asℝ₊))
        rf = dhmc_summary(dhmc_sample(mf, tf; rng = Xoshiro(3)))
        rr = dhmc_summary(dhmc_sample(mf, tf; rng = Xoshiro(3), ad = :ReverseDiff))
        @test rr.mean ≈ rf.mean rtol = 0.05
    end

    @testset "dhmc_summary of a DataFrame" begin
        rs = dhmc_sample(θ -> logpdf(Normal(1, 2), θ.mu), as((mu = asℝ,)); rng = Xoshiro(5))
        ps = posterior_df(rs)
        @test Matrix(dhmc_summary(ps)[:, 2:end]) ≈ Matrix(dhmc_summary(rs)[:, 2:end])
        ps.two_mu = 2 .* ps.mu
        @test dhmc_summary(ps).mean[2] ≈ 2 * dhmc_summary(rs).mean[1]
    end

    @testset "OrderedVector" begin
        tord = as((c = OrderedVector(4),))
        xord = [0.3, -1.0, 0.2, 0.5]
        yord = TransformVariables.transform(tord, xord).c
        @test yord ≈ cumsum([0.3, exp(-1.0), exp(0.2), exp(0.5)])
        @test TransformVariables.inverse(tord, (c = yord,)) ≈ xord
        @test TransformVariables.transform_and_logjac(tord, xord)[2] ≈ -1.0 + 0.2 + 0.5
        @test TransformVariables.dimension(tord) == 4
    end

    @testset "dhmc_quap" begin
        # Globe tossing (chapter 2): mode 6/9, sd 0.157 as in the book
        globe(θ) = logpdf(Uniform(0, 1), θ.p) + logpdf(Binomial(9, θ.p; check_args = false), 6)
        q = dhmc_quap(globe, as((p = as𝕀,)))
        @test q.converged
        @test q.mode[1] ≈ 2 / 3 atol = 1e-5
        @test sqrt(q.vcov[1, 1]) ≈ 0.157 atol = 0.001
        @test distr(q) isa Normal
        @test size(posterior_df(q; draws = 10)) == (10, 1)

        # m4.1 (chapter 4): book: mu 154.61 (sd 0.41), sigma 7.73 (sd 0.29)
        howell = CSV.read(sr_datadir("Howell1.csv"), DataFrame)
        h = howell[howell.age .>= 18, :height]
        m4_1(θ) = logpdf(Normal(178, 20), θ.mu) + logpdf(Uniform(0, 50), θ.sigma) +
            loglikelihood(Normal(θ.mu, θ.sigma), h)
        q = dhmc_quap(m4_1, as((mu = asℝ, sigma = as(Real, 0, 50))); init = (mu = 170.0, sigma = 10.0))
        @test q.names == ["mu", "sigma"]
        @test q.mode ≈ [154.61, 7.73] atol = 0.01
        @test sqrt.([q.vcov[1, 1], q.vcov[2, 2]]) ≈ [0.41, 0.29] atol = 0.01
        @test distr(q) isa MvNormal

        # m4.3 (chapter 4): from this init, optimizing without the Jacobian
        # alone stops at the bound sigma = 50. Book: a 154.60 (0.27),
        # b 0.90 (0.04), sigma 5.07 (0.19)
        w = howell[howell.age .>= 18, :weight]; x̄ = mean(w)
        m4_3(θ) = logpdf(Normal(178, 20), θ.a) + logpdf(LogNormal(0, 1), θ.b) +
            logpdf(Uniform(0, 50), θ.sigma) +
            sum(logpdf(Normal(θ.a + θ.b * (w[i] - x̄), θ.sigma), h[i]) for i in eachindex(h))
        q3 = dhmc_quap(m4_3, as((a = asℝ, b = asℝ₊, sigma = as(Real, 0, 50)));
            init = (a = 178.0, b = 1.0, sigma = 10.0))
        @test q3.mode ≈ [154.60, 0.90, 5.07] atol = 0.01
        @test sqrt.([q3.vcov[i, i] for i in 1:3]) ≈ [0.27, 0.04, 0.19] atol = 0.005
        @test StatisticalRethinking.quap_summary(q).parameters == ["mu", "sigma"]
        @test occursin("Quadratic approximation", sprint(show, MIME"text/plain"(), q))

        r_init = dhmc_sample(m, t; ndraws = 200, nchains = 1, rng = Xoshiro(3),
            init = (mu = 3.0, sigma = 1.0, b = [0.0, 0.0]))
        @test mean(posterior_df(r_init).mu) ≈ 3 atol = 0.5

        A = draws_array(r)
        @test size(A) == (500, 2, 4)
    end

    @testset "Regression" begin
        Random.seed!(5)
        x1, x2 = randn(200), randn(200)
        y = 0.3 .+ 0.8 .* x1 .- 0.5 .* x2 .+ 0.4 .* randn(200)
        mreg = Regression(y, (b1 = x1, b2 = x2), 1.0, 1.0)
        treg = transformation(mreg)
        @test TransformVariables.dimension(treg) == 4
        rreg = dhmc_sample(mreg, treg; ndraws = 500, rng = Xoshiro(5))
        @test rreg.names == ["a", "b1", "b2", "sigma"]
        sreg = dhmc_summary(rreg)
        @test sreg.mean ≈ [0.3, 0.8, -0.5, 0.4] atol = 0.1
        # The log density by hand
        θ = (a = 0.1, b1 = 0.2, b2 = 0.3, sigma = 0.5)
        lp = logpdf(Normal(0, 1), 0.1) + logpdf(Normal(0, 1), 0.2) + logpdf(Normal(0, 1), 0.3) +
            logpdf(Exponential(1), 0.5) + sum(logpdf.(Normal.(0.1 .+ 0.2 .* x1 .+ 0.3 .* x2, 0.5), y))
        @test mreg(θ) ≈ lp
        # Prior distributions instead of standard deviations
        mreg2 = Regression(y, (b1 = x1, b2 = x2), Normal(10, 100), Normal(2, 10))
        @test mreg2(θ) - mreg(θ) ≈ logpdf(Normal(10, 100), 0.1) - logpdf(Normal(0, 1), 0.1) +
            logpdf(Normal(2, 10), 0.2) + logpdf(Normal(2, 10), 0.3) -
            logpdf(Normal(0, 1), 0.2) - logpdf(Normal(0, 1), 0.3)
        # No outcome: the priors
        preg = Regression(Float64[], (b = x1,), 0.2, 0.5)
        @test preg((a = 0.0, b = 0.0, sigma = 1.0)) ≈ logpdf(Normal(0, 0.2), 0) + logpdf(Normal(0, 0.5), 0) + logpdf(Exponential(1), 1)
    end

    if haskey(ENV, "CMDSTAN")
        @testset "Same posterior as Stan" begin
            stan_model = "
            data { int N; vector[N] y; }
            parameters { real mu; real<lower=0> sigma; vector[2] b; }
            model { mu ~ normal(0, 5); sigma ~ exponential(1); b ~ normal(0, 1);
                    y ~ normal(mu, sigma); }"
            fit = stan(StanModel("srsupport_dhmc", stan_model), Sample();
                data = (N = 50, y = m.y), seed = 1)
            c = compare_posteriors(posterior_df(dhmc_sample(m, t; rng = Xoshiro(2))), posterior_df(fit);
                labels = ("dhmc", "stan"))
            @test all(abs.(c.z) .< 0.15)

            post2 = posterior_df(dhmc_sample(m, t; rng = Xoshiro(2)))
            res = compare_with_stan("m.test", stan_model, (N = 50, y = m.y), post2; seed = 1)
            @test res.comparison.model == fill("m.test", 4)
            @test all(abs.(res.comparison.z) .< 0.15)
            @test res.timing.model == "m.test"
            @test res.model isa StanModel
            @test res.timing.dhmc_s == dhmc_elapsed(post2)
            @test res.timing.stan_s > 0 && res.timing.stan_chains_s > 0 && res.timing.stan_compile_s >= 0
        end
    end
end

end # module
