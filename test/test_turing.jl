# The Turing extension, loaded as in a Turing notebook
module TuringTests

using StatisticalRethinking, Turing, MCMCChains, Test
using StatisticalRethinking: StatBookSuiteTools
using CmdStan: CmdStan, StanModel     # for compare_with_stan

@test Base.get_extension(StatBookSuiteTools, :TuringExt) !== nothing

@model function m4_1(h)
    mu ~ Normal(178, 20)
    sigma ~ Uniform(0, 50)
    for i in eachindex(h)
        h[i] ~ Normal(mu, sigma)
    end
end

@model function m4_3(h, w, x̄)
    a ~ Normal(178, 20)
    b ~ LogNormal(0, 1)
    sigma ~ Uniform(0, 50)
    for i in eachindex(h)
        h[i] ~ Normal(a + b * (w[i] - x̄), sigma)
    end
end

@testset "Chapter 4 with Turing.jl" begin
    howell = CSV.read(sr_datadir("Howell1.csv"), DataFrame)
    h = howell[howell.age .>= 18, :height]
    w = howell[howell.age .>= 18, :weight]; x̄ = mean(w)

    # m4.1: book: mu 154.61 (sd 0.41), sigma 7.73 (sd 0.29)
    q = turing_quap(m4_1(h); init = (mu = 170.0, sigma = 10.0))
    @test q.names == ["mu", "sigma"]
    @test q.mode ≈ [154.61, 7.73] atol = 0.01
    @test sqrt.([q.vcov[1, 1], q.vcov[2, 2]]) ≈ [0.41, 0.29] atol = 0.01
    @test distr(q) isa MvNormal

    # m4.3 from this init: the optimizer stops at the bound sigma = 50
    q3 = turing_quap(m4_3(h, w, x̄); init = (a = mean(h), b = 1.0, sigma = std(h)))
    @test q3.converged
    @test q3.mode ≈ [154.60, 0.90, 5.07] atol = 0.01

    chn = turing_sample(m4_1(h); rng = Xoshiro(1), init = (mu = 170.0, sigma = 10.0))
    post = posterior_df(chn)
    @test names(post) == ["mu", "sigma"]
    @test all(turing_summary(chn).rhat .< 1.02)
    @test mean(post.mu) ≈ 154.61 atol = 0.1

    # compare_models with the pointwise log likelihoods: the weight explains the height
    ll1 = pointwise_loglik(m4_1(h), chn)
    ll3 = pointwise_loglik(m4_3(h, w, x̄), q3)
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
        @test res.timing.turing_s == turing_elapsed(post)
        @test res.timing.stan_s > 0
    else
        @info "CMDSTAN not set: skipping the comparison with Stan"
    end
end

end # module
