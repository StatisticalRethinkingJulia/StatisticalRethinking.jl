using CSV, DataFrames, Printf
S = @__DIR__
nbs = [replace(f, ".jl" => "") for f in readdir(expanduser("~/.julia/dev/StatisticalRethinkingCmdStanPluto/notebooks/SR2"))]
ch(nb) = parse(Int, split(split(nb, '-')[1], '.')[1])
titles = Dict(0=>"Preface",2=>"Small Worlds and Large Worlds",3=>"Sampling the Imaginary",4=>"Geocentric Models",
  5=>"The Many Variables & The Spurious Waffles",6=>"The Haunted DAG & The Causal Terror",7=>"Ulysses' Compass",
  8=>"Conditional Manatees",9=>"Markov Chain Monte Carlo",10=>"Big Entropy and the Generalized Linear Model",
  11=>"God Spiked the Integers",12=>"Monsters and Mixtures",13=>"Models With Memory",14=>"Adventures in Covariance",
  15=>"Missing Data and Other Opportunities",16=>"Generalized Linear Madness")
# R vs CmdStan counts from Todo.md
todo = Dict{Int,Tuple{Int,Int}}(); h = -1
for l in eachline(expanduser("~/.julia/dev/StatisticalRethinkingCmdStanPluto/docs/Todo.md"))
    m = match(r"^## Chapter (\d+)", l); m !== nothing && (global h = parse(Int, m[1]); continue)
    startswith(l, "## ") && (global h = -1)
    h < 0 && continue
    x, o = get(todo, h, (0, 0))
    startswith(l, "- [x]") && (todo[h] = (x + 1, o)); startswith(l, "- [ ]") && (todo[h] = (x, o + 1))
end
function agg(p, col)
    d = Dict{Int,Any}()
    for nb in nbs
        k = split(nb, '-')[1]; c = ch(nb)
        nm, mz, ts, st = get(d, c, (0, 0.0, 0.0, 0.0))
        f = joinpath(S, p, k * "_cmp.csv")
        if isfile(f)
            df = CSV.read(f, DataFrame); nm += length(unique(df.model))
            z = filter(isfinite, collect(skipmissing(abs.(df.z)))); isempty(z) || (mz = max(mz, maximum(z)))
        end
        t = joinpath(S, p, k * "_time.csv")
        if isfile(t); tdf = CSV.read(t, DataFrame); ts += sum(tdf[!, col]); st += sum(tdf.stan_chains_s); end
        d[c] = (nm, mz, ts, st)
    end
    d
end
D = agg("dhmc", :dhmc_s); T = agg("turing", :turing_s)
fz(n, z) = n == 0 ? "–" : @sprintf("%.2f", z)
ft(n, x) = n == 0 ? "–" : x >= 100 ? @sprintf("%.0f", x) : @sprintf("%.1f", x)
println("| Chapter | R vs CmdStan: fixed / open | DHMC vs Stan: models, max \\|z\\| | Turing vs Stan: models, max \\|z\\| | DHMC (s) | Turing (s) | Stan chains (s) |")
println("|:--|:-:|:-:|:-:|--:|--:|--:|")
tot = zeros(5)
for c in sort(collect(keys(D)))
    d = D[c]; t = T[c]; x, o = get(todo, c, (0, 0))
    r = c == 0 ? "–" : "$x / $o"
    println("| $c. $(titles[c]) | $r | $(d[1]), $(fz(d[1], d[2])) | $(t[1]), $(fz(t[1], t[2])) | $(ft(d[1], d[3])) | $(ft(t[1], t[3])) | $(ft(d[1], d[4])) |")
    tot .+= [d[1], t[1], d[3], t[3], d[4]]
end
@printf("| **Total** | | %d | %d | %.0f | %.0f | %.0f |\n", tot...)
