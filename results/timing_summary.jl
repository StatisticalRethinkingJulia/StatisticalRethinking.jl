# Summarize the files written by timing.jl in timings/<sampler>/: one line for each model, with
# the medians over the seeds, in timings/summary.csv, and the tables of docs/src/timings.md.
# Models that miss a sampler are reported and left out of the tables, so the totals are over
# the same models.
#
#   julia --project=$HOME/.julia/dev/StatisticalRethinkingDHMCPluto timing_summary.jl

using CSV, DataFrames, Statistics, Printf

const DIR = get(ENV, "SR_TIMINGS", joinpath(@__DIR__, "timings"))
const PAGE = joinpath(@__DIR__, "..", "docs", "src", "timings.md")
const SAMPLERS = ["stan" => "CmdStan", "dhmc" => "DHMC", "turing" => "Turing"]

function read_all(sampler, what)
    dir = joinpath(DIR, sampler)
    files = isdir(dir) ? filter(endswith("_$what.csv"), sort(readdir(dir))) : String[]
    isempty(files) && return DataFrame()
    reduce((a, b) -> vcat(a, b; cols = :union),
        [CSV.read(joinpath(dir, f), DataFrame; types = Dict(:notebook => String, :model => String, :fit => String), validate = false) for f in files])
end

function sampler_summary(sampler)
    runs, models = read_all(sampler, "runs"), read_all(sampler, "models")
    isempty(runs) && return DataFrame()
    runs.ess_per_s = runs.ess_bulk_min ./ runs.total_max_s
    s = combine(groupby(runs, [:notebook, :fit]), nrow => :runs,
        [:total_max_s, :wall_s, :ess_bulk_min, :ess_per_s, :load_before] .=> median .=> identity,
        :rhat_max => maximum => :rhat_max, :divergent => maximum => :divergent_max,
        :max_treedepth => maximum => :max_treedepth_max)
    s = innerjoin(dropmissing(models, :fit), s; on = [:notebook, :fit], order = :left)
    if sampler == "stan"
        s = leftjoin(s, read_all(sampler, "builds"); on = [:notebook, :model], order = :left)
    end
    insertcols!(s, 1, :sampler => sampler)
end

summary = reduce((a, b) -> vcat(a, b; cols = :union), [sampler_summary(s) for (s, _) in SAMPLERS])
CSV.write(joinpath(DIR, "summary.csv"),
    transform(summary, names(summary, Float64) .=> ByRow(x -> round(x; sigdigits = 5)) .=> identity))

const FITS = Dict((r.sampler, r.notebook, r.model) => r for r in eachrow(summary))
order = unique((r.notebook, r.model) for r in eachrow(summary))
complete = filter(k -> all(haskey(FITS, (s, k...)) for (s, _) in SAMPLERS), order)
for k in setdiff(order, complete)
    println("not in the tables, a sampler is missing: ", join(k, " "))
end

chapter(nb) = parse(Int, first(split(nb, '.')))
number(x) = x >= 100 ? string(round(Int, x)) : string(round(x; sigdigits = 3))
value(s, k, col) = FITS[(s, k...)][col]
table(io, head, rows) = (println(io, "| ", join(head, " | "), " |");
    println(io, "|", join([i <= 1 ? ":--" : "--:" for i in eachindex(head)], "|"), "|");
    foreach(r -> println(io, "| ", join(r, " | "), " |"), rows); println(io))

labels = last.(SAMPLERS)
total(s, ks) = sum(value(s, k, :total_max_s) for k in ks; init = 0.0)
totals, loads, fits = IOBuffer(), IOBuffer(), IOBuffer()
of(c) = filter(k -> chapter(k[1]) == c, complete)
chapters = unique(chapter(k[1]) for k in complete)

table(totals, ["Ch."; "Models"; labels .* " (s)"],
    [[[string(c); string(length(of(c))); [number(total(s, of(c))) for (s, _) in SAMPLERS]] for c in chapters];
     [["**All**"; string(length(complete)); [number(total(s, complete)) for (s, _) in SAMPLERS]]]])
table(loads, ["Ch."; labels],
    [[string(c); [@sprintf("%.1f", median(value(s, k, :load_before) for k in of(c))) for (s, _) in SAMPLERS]] for c in chapters])
table(fits, ["Notebook"; "Model"; "Build (s)"; labels .* " (s)"; labels .* " min. ESS"; labels .* " ESS/s"; labels .* " divergent"],
    [[k[1]; "`$(k[2])`"; @sprintf("%.1f", value("stan", k, :build_s));
      [number(value(s, k, :total_max_s)) for (s, _) in SAMPLERS];
      [string(round(Int, value(s, k, :ess_bulk_min))) for (s, _) in SAMPLERS];
      [number(value(s, k, :ess_per_s)) for (s, _) in SAMPLERS];
      [string(value(s, k, :divergent_max)) for (s, _) in SAMPLERS]] for k in complete])

# A table replaces the one under its heading of the page
if isfile(PAGE)
    text = read(PAGE, String)
    for (name, io) in ("Totals per chapter" => totals, "Load of the machine" => loads, "Every model" => fits)
        old = match(Regex("^## $name\\n(?:(?!\\|).*\\n)*\\K(?:\\|.*\\n)+", "m"), text)
        global text = text[1:prevind(text, old.offset)] * strip(String(take!(io))) * "\n" *
            text[old.offset + ncodeunits(old.match):end]
    end
    write(PAGE, text)
else
    foreach(io -> print(String(take!(io))), (totals, loads, fits))
end
@printf("%d models with all three samplers; CmdStan %.1f s, DHMC %.1f s, Turing %.1f s\n",
    length(complete), (total(s, complete) for (s, _) in SAMPLERS)...)
fastest = [argmin([value(s, k, :total_max_s) for (s, _) in SAMPLERS]) for k in complete if
    all(value(s, k, :total_max_s) >= 1 for (s, _) in SAMPLERS)]
println("fastest, of the $(length(fastest)) models that take every sampler 1 s or more: ",
    join(["$l $(count(==(i), fastest))" for (i, l) in enumerate(labels)], ", "))
