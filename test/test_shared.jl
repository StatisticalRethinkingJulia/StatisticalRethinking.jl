# What the notebooks use is exported here, and is the function of StatBookSuiteTools.jl, which
# has the tests of these functions.
@testset "shared functions" begin
    for f in (:posterior_df, :fit_summary, :distr, :model_summary, :hpdi, :link, :simulate,
            :lppd, :psisloo, :waic, :loglik, :pointwise_loglik, :Regression, :dhmc_sample,
            :dhmc_quap, :turing_sample, :turing_quap, :compare_with_stan, :trankplot,
            :getellipsepoints, :notebook_layout)
        @test Base.isexported(StatisticalRethinking, f)
        @test getproperty(StatisticalRethinking, f) === getproperty(StatBookSuiteTools, f)
    end
end
