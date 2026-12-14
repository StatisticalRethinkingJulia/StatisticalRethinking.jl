# julia --project=<proj> collect.jl <notebook> <outprefix>
ENV["GKSwstype"] = "nul"; ENV["SRP_STAN"] = "true"
using REPL, DataFrames, CSV
path = abspath(ARGS[1]); out = ARGS[2]
mod = Module(:Notebook)
t = @elapsed Base.include(REPL.softscope, mod, path)
tables = DataFrame[]
has_c(x) = x isa NamedTuple && haskey(x, :comparison) && x.comparison isa DataFrame
if isdefined(mod, :stan_comparison)
    push!(tables, getfield(mod, :stan_comparison))
else
    for n in names(mod; all = true)
        v = getfield(mod, n)
        if has_c(v); push!(tables, v.comparison)
        elseif v isa AbstractVector && !isempty(v) && all(has_c, v); append!(tables, [x.comparison for x in v]); end
    end
end
isempty(tables) || CSV.write(out * "_cmp.csv", reduce((a, b) -> vcat(a, b; cols = :union), tables))
isdefined(mod, :stan_timing) && CSV.write(out * "_time.csv", DataFrame(getfield(mod, :stan_timing)))
open(out * "_nb.txt", "w") do io; println(io, "notebook_s=", t); end
