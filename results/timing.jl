# Time the models of the SR2 notebooks with one sampler (see timings/README.md). Run it for
# one notebook, with a thread for each chain. The sampler is stan, dhmc or turing:
#
#   julia -t 4 --project=$HOME/.julia/dev/StatisticalRethinkingDHMCPluto timing.jl stan 05.1
#   julia -t 4 --project=$HOME/.julia/dev/StatisticalRethinkingDHMCPluto timing.jl dhmc 05.1
#   julia -t 4 --project=$HOME/.julia/dev/StatisticalRethinkingTuringPluto timing.jl turing 05.1
#
# `timings.sh` runs all notebooks. The script runs the notebook of the active project with its
# Stan comparison on (SRP_STAN=true) and with its own `dhmc_sample` or `turing_sample` and
# `compare_with_stan`. `compare_with_stan` names every model and is given its Stan program,
# data and draws, so a fit has the same name with the three samplers. Stan is timed in the
# notebooks of the DHMC project, because the CmdStan notebooks use only `quap()` for some models.
#
# Only the runs of the given sampler are timed. They are repeated with the seeds 1, 2, ..., four
# chains at the same time. The first run of a Julia model compiles its code; that is timed
# separately. The notebook file itself is only read.
#
# The files go to timings/<sampler>/, or to the folder in the environment variable SR_TIMINGS.

ENV["SRP_STAN"] = "true"
ENV["GKSwstype"] = "nul"

# In a module, so that the names do not clash with those of the notebook
module Timing

using Dates, Printf, Random, Statistics

const SAMPLER = ARGS[1]
const NB = ARGS[2]
SAMPLER in ("stan", "dhmc", "turing") || error("the sampler is stan, dhmc or turing, not $SAMPLER")
Threads.nthreads() >= 4 || error("start Julia with -t 4")

@static if ARGS[1] == "turing"
    using StatisticalRethinkingTuringPlutoSupport
    import StatisticalRethinkingTuringPlutoSupport as Support
else
    using StatisticalRethinkingDHMCPlutoSupport
    import StatisticalRethinkingDHMCPlutoSupport as Support
end
using CSV, DataFrames
import CmdStan

const FOLDER = joinpath(dirname(Base.active_project()), "notebooks", "SR2")
const NOTEBOOK = joinpath(FOLDER,
    only(filter(f -> startswith(f, NB * "-") && endswith(f, ".jl"), readdir(FOLDER))))
const SOURCE = readlines(NOTEBOOK)
const OUT = joinpath(get(ENV, "SR_TIMINGS", joinpath(@__DIR__, "timings")), SAMPLER)
const SHORT_RUN = 2.0             # seconds; shorter runs are repeated more often
const REPEATS = haskey(ENV, "SR_REPEATS") ?      # for a quick test: the same number for all
    (n = parse(Int, ENV["SR_REPEATS"]); (short = n, long = n)) : (short = 5, long = 3)

const RUNS = NamedTuple[]
const BUILDS = NamedTuple[]
const PAIRS = NamedTuple[]                 # the name in compare_with_stan => the run
const COMPILED = Dict{Any,Float64}()       # types of the model and the sampler => seconds
const LABELS = Dict{String,Int}()
const LAST = Dict{Float64,String}()        # elapsed time of the last repeat => name of the run

# The line of the notebook cell that (indirectly) made the call
function notebook_line()
    frames = filter(f -> string(f.file) == NOTEBOOK, stacktrace())
    isempty(frames) ? 0 : Int(last(frames).line)
end

# "r5_1" for a line `r5_1 = dhmc_sample(...)`; otherwise the line number
function label(line)
    m = line == 0 ? nothing : match(r"^\s*(?:global\s+)?(\w+)\s*=[^=]", SOURCE[line])
    name = m === nothing ? "line$line" : String(m[1])
    k = LABELS[name] = get(LABELS, name, 0) + 1
    k == 1 ? name : "$(name)_$k"
end

# Repeat `run(seed)` and measure each; the last result goes to the notebook
function repeat_runs(run, measure, fit_name, line; extra...)
    local fit
    k, n = 0, REPEATS.short
    while k < n
        k += 1
        load = Sys.loadavg()[1]
        GC.gc()
        wall = @elapsed fit = run(k)
        k == 1 && wall > SHORT_RUN && (n = REPEATS.long)
        r = (; notebook = NB, line, fit = fit_name, seed = k, extra..., wall_s = round(wall; digits = 3),
            measure(fit)..., load_before = round(load; digits = 2))
        push!(RUNS, r)
        @printf("%-16s seed %d  wall %8.2f s  chains %8.2f s  min ESS %6.0f  R_hat %.3f  divergent %d\n",
            fit_name, k, wall, r.total_max_s, r.ess_bulk_min, r.rhat_max, r.divergent)
        flush(stdout)
    end
    fit
end

# The columns that all samplers have; `s` has the columns name, ess and rhat
function ess_columns(s)
    # Constants, such as the first element of a Cholesky factor, have no ESS
    s = filter(row -> isfinite(row.ess), s)
    (; n_parameters = nrow(s),
        ess_bulk_min = round(minimum(s.ess); digits = 1),
        ess_bulk_median = round(median(s.ess); digits = 1),
        slowest_parameter = s.name[argmin(s.ess)],
        rhat_max = round(maximum(filter(isfinite, s.rhat)); digits = 5))
end
time_columns(seconds) = (; total_max_s = round(maximum(seconds); digits = 3),
    total_sum_s = round(sum(seconds); digits = 3))

# --- DynamicHMC and Turing

@static if ARGS[1] == "turing"
    # The chains run at the same time. Turing.jl gives each its own copy of the model
    sample(model, seed; kwargs...) =
        Support.turing_sample(model; kwargs..., rng = Xoshiro(100seed), ensemble = MCMCThreads())

    # The same sampler with a short warmup, for the runs that only compile the code
    short_warmup(s::NUTS{AD,M}) where {AD,M} =
        NUTS(min(s.n_adapts, 20), s.δ, s.max_depth, s.Δ_max, s.ϵ, M; adtype = s.adtype)

    function turing_sample(model; sampler = NUTS(1000, 0.8), nchains = 4, rng = nothing, ensemble = nothing, kwargs...)
        quick = (; kwargs..., sampler = short_warmup(sampler), ndraws = 10)
        time_runs((typeof(model), typeof(sampler)),
            () -> Support.turing_sample(model; quick..., nchains = 1, rng = Xoshiro(0)),
            () -> sample(model, 0; quick..., nchains),
            seed -> sample(model, seed; kwargs..., sampler, nchains))
    end

    function measure(chn)
        s = turing_summary(chn)
        s = DataFrame(name = s.parameters, ess = ifelse.(s.std .> 1e-12, s.ess, NaN), rhat = s.rhat)
        seconds = vec(collect(Float64, chn.info.stop_time .- chn.info.start_time))
        length(seconds) == size(chn, 3) || error("no time for each chain")
        internal(name) = skipmissing(vec(chn[name].data))
        (; chains = size(chn, 3), num_samples = size(chn, 1), time_columns(seconds)..., ess_columns(s)...,
            divergent = Int(sum(internal(:numerical_error))),
            max_treedepth = count(>=(10), internal(:tree_depth)),
            leapfrog_steps = Int(sum(internal(:n_steps))))
    end
    elapsed(x) = Support.turing_elapsed(x)
    const LABEL = "turing"
else
    # Four chains at the same time, joined into one result
    function sample(model, t, seed; nchains, kwargs...)
        tasks = map(1:nchains) do c
            Threads.@spawn Support.dhmc_sample(model, t; kwargs..., nchains = 1, rng = Xoshiro(100seed + c))
        end
        rs = fetch.(tasks)
        DHMCResult(t, first(rs).names, reduce(vcat, [r.chains for r in rs]), reduce(vcat, [r.elapsed for r in rs]))
    end

    function dhmc_sample(model, t; nchains = 4, rng = nothing, kwargs...)
        time_runs((typeof(model), typeof(t)),
            () -> sample(model, t, 0; kwargs..., nchains = 1, ndraws = 10),
            () -> sample(model, t, 0; kwargs..., nchains, ndraws = 10),
            seed -> sample(model, t, seed; kwargs..., nchains))
    end

    function measure(r)
        s = dhmc_summary(r)
        s = DataFrame(name = s.parameters, ess = s.ess, rhat = s.rhat)
        trees = tree_summary(r)
        (; chains = length(r.chains), num_samples = size(first(r.chains).posterior_matrix, 2),
            time_columns(r.elapsed)..., ess_columns(s)...,
            divergent = trees.termination_counts.divergence,
            max_treedepth = trees.termination_counts.max_depth,
            leapfrog_steps = sum(x -> x.steps, reduce(vcat, [ch.tree_statistics for ch in r.chains])))
    end
    elapsed(x) = Support.dhmc_elapsed(x)
    const LABEL = "dhmc"
end

# `one` compiles the model with one chain, so that the compilation is not counted more than
# once; `all` compiles what is left for the four chains
function time_runs(types, one, all, run)
    SAMPLER == "stan" && return run(1)      # only for the comparison
    line = notebook_line()
    name = label(line)
    compile_s = get!(() -> (@timed one()).compile_time, COMPILED, types)
    all()
    fit = repeat_runs(run, measure, name, line; compile_s = round(compile_s; digits = 2))
    LAST[elapsed(fit)] = name
    fit
end

# --- Stan

function measure_stan(fit)
    t = CmdStan.stan_metadata(fit).timing
    warmup = [x["Warm-up"] for x in t]
    sampling = [x["Sampling"] for x in t]
    s = DataFrame(CmdStan.stan_summary(fit))
    # Only the variables of the `parameters` block, which every sampler has
    pars = CmdStan.parameter_names(fit.model)
    s = s[[any(p -> n == p || startswith(n, p * "["), pars) for n in s.name], :]
    hmc = CmdStan.method_variables(fit)
    depth = something(fit.method.max_depth, 10)
    (; chains = length(t), num_samples = something(fit.method.num_samples, 1000),
        time_columns(warmup .+ sampling)...,
        warmup_max_s = maximum(warmup), sampling_max_s = maximum(sampling),
        ess_columns(DataFrame(name = s.name, ess = s.ESS_bulk, rhat = s.R_hat))...,
        divergent = Int(sum(hmc.divergent__)),
        max_treedepth = count(>=(depth), hmc.treedepth__),
        leapfrog_steps = Int(sum(hmc.n_leapfrog__)))
end

# Called by the notebook for every model that is compared
function compare_with_stan(name, prog, data, post; method = CmdStan.Sample(),
        params = Symbol.(names(post)), seed = nothing, kwargs...)
    if SAMPLER != "stan"
        run = get(LAST, elapsed(post), missing)
        ismissing(run) && @warn "no timed run for the draws of $name"
        push!(PAIRS, (; notebook = NB, model = name, fit = run))
        extra = seed === nothing ? (;) : (; seed)
        return Support.compare_with_stan(name, prog, data, post; method, params, extra..., kwargs...)
    end
    line = notebook_line()
    stan_name = replace(name, r"[^A-Za-z0-9_]" => "_") * "s"
    build_s = @elapsed sm = CmdStan.StanModel(stan_name, prog; cache = false)
    push!(BUILDS, (; notebook = NB, model = name, build_s = round(build_s; digits = 2)))
    push!(PAIRS, (; notebook = NB, model = name, fit = name))
    fit = repeat_runs(k -> CmdStan.stan(sm, method; data, kwargs..., seed = k), measure_stan, name, line)
    comparison = insertcols!(compare_posteriors(post, posterior_df(fit), params;
        labels = (LABEL, "stan")), 1, :model => name)
    r = last(RUNS)
    timing = (model = String(name), dhmc_s = elapsed(post), stan_s = r.wall_s,
        stan_chains_s = r.total_sum_s, stan_compile_s = build_s)
    (; comparison, timing, fit, model = sm)
end

# --- the notebook

# The notebooks activate their project in ~/.julia/dev; keep the one given by --project
is_activate(ex) = ex isa Expr && ex.head === :call && ex.args[1] == :(Pkg.activate)
strip_activate(ex) = is_activate(ex) ? nothing :
    ex isa Expr ? Expr(ex.head, map(strip_activate, ex.args)...) : ex

function save()
    mkpath(OUT)
    for (what, rows) in ("runs" => RUNS, "builds" => BUILDS, "models" => PAIRS)
        isempty(rows) || CSV.write(joinpath(OUT, "$(NB)_$what.csv"), DataFrame(rows))
    end
    println("===== done: $(length(PAIRS)) models, $(length(RUNS)) runs  ", now())
end

end # module

using REPL

# The notebook finds these before the ones exported by the support package
const compare_with_stan = Timing.compare_with_stan
@static if ARGS[1] == "turing"
    const turing_sample = Timing.turing_sample
else
    const dhmc_sample = Timing.dhmc_sample
end

# Build and run a small model first, so that the first one of the notebook is like the others
if Timing.SAMPLER == "stan"
    let m = Timing.CmdStan.StanModel("first_build", "parameters { real x; } model { x ~ std_normal(); }"; cache = false)
        Timing.measure_stan(Timing.CmdStan.stan(m, Timing.CmdStan.Sample(); data = (N = 1,), seed = 1))
    end
end

println("===== ", Timing.SAMPLER, "  ", basename(Timing.NOTEBOOK), "  ", Timing.now())
include(ex -> REPL.softscope(Timing.strip_activate(ex)), Timing.NOTEBOOK)
Timing.save()
