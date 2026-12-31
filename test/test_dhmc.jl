# The DynamicHMC extension, loaded as in a DynamicHMC notebook
module DHMCTests

using StatisticalRethinking, DynamicHMC, TransformVariables, Test
using StatisticalRethinking: StatBookSuiteTools
using CmdStan     # for compare_with_stan

@test Base.get_extension(StatBookSuiteTools, :DynamicHMCExt) !== nothing

@testset "Chapter 4 with DynamicHMC.jl" begin
    howell = CSV.read(sr_datadir("Howell1.csv"), DataFrame)
    h = howell[howell.age .>= 18, :height]
    w = howell[howell.age .>= 18, :weight]; x̄ = mean(w)

    # m4.1: book: mu 154.61 (sd 0.41), sigma 7.73 (sd 0.29)
    m4_1(θ) = logpdf(Normal(178, 20), θ.mu) + logpdf(Uniform(0, 50), θ.sigma) +
        loglikelihood(Normal(θ.mu, θ.sigma), h)
    t4_1 = as((mu = asℝ, sigma = as(Real, 0, 50)))
    q = dhmc_quap(m4_1, t4_1; init = (mu = 170.0, sigma = 10.0))
    @test q.names == ["mu", "sigma"]
    @test q.mode ≈ [154.61, 7.73] atol = 0.01
    @test sqrt.([q.vcov[1, 1], q.vcov[2, 2]]) ≈ [0.41, 0.29] atol = 0.01
    @test distr(q) isa MvNormal

    # m4.3: from this init, optimizing without the Jacobian alone stops at the bound
    # sigma = 50. Book: a 154.60 (0.27), b 0.90 (0.04), sigma 5.07 (0.19)
    m4_3(θ) = logpdf(Normal(178, 20), θ.a) + logpdf(LogNormal(0, 1), θ.b) +
        logpdf(Uniform(0, 50), θ.sigma) +
        sum(logpdf(Normal(θ.a + θ.b * (w[i] - x̄), θ.sigma), h[i]) for i in eachindex(h))
    q3 = dhmc_quap(m4_3, as((a = asℝ, b = asℝ₊, sigma = as(Real, 0, 50)));
        init = (a = 178.0, b = 1.0, sigma = 10.0))
    @test q3.mode ≈ [154.60, 0.90, 5.07] atol = 0.01
    @test sqrt.([q3.vcov[i, i] for i in 1:3]) ≈ [0.27, 0.04, 0.19] atol = 0.005

    r = dhmc_sample(m4_1, t4_1; rng = Xoshiro(1), init = (mu = 170.0, sigma = 10.0))
    post = posterior_df(r)
    @test names(post) == ["mu", "sigma"]
    @test all(dhmc_summary(r).rhat .< 1.02)
    @test mean(post.mu) ≈ 154.61 atol = 0.1

    # compare_models with the pointwise log likelihoods: the weight explains the height
    ll1 = pointwise_loglik(θ -> logpdf.(Normal(θ.mu, θ.sigma), h), r)
    ll3 = pointwise_loglik(θ -> logpdf.(Normal.(θ.a .+ θ.b .* (w .- x̄), θ.sigma), h), q3)
    @test size(ll1) == (4000, 352)
    @test compare_models("m4.1" => ll1, "m4.3" => ll3; criterion = :PSIS).model == ["m4.3", "m4.1"]

    if haskey(ENV, "CMDSTAN")
        # m4.1, as in the notebooks
        prog = "
            data { int N; vector[N] h; }
            parameters { real mu; real<lower=0, upper=50> sigma; }
            model { mu ~ normal(178, 20); h ~ normal(mu, sigma); }"
        res = compare_with_stan("m4.1", prog, (N = length(h), h = h), post; seed = 1)
        @test res.comparison.model == ["m4.1", "m4.1"]
        @test all(abs.(res.comparison.z) .< 0.15)
        @test res.model isa StanModel
        @test res.timing.dhmc_s == dhmc_elapsed(post)
        @test res.timing.stan_s > 0
    else
        @info "CMDSTAN not set: skipping the comparison with Stan"
    end
end

end # module
