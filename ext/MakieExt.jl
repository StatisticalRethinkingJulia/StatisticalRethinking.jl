module MakieExt

using StatisticalRethinking
import StatisticalRethinking: plot_model_coef, trankplot, plot_chains, pairplot,
    getellipsepoints, _getellipsepoints
using StatisticalRethinking.CategoricalArrays: categorical, cut, levelcode
using StatisticalRethinking.Statistics: mean, cor
using Makie

function plot_model_coef(s::Vector{NamedTuple},
    pars::Vector{Symbol}; mnames=String[], fig="", title="", labels=nothing)
    labels === nothing || length(labels) == length(pars) || throw(ArgumentError(
        "labels needs one label per parameter ($(length(pars))), got $(length(labels))"))

    levels = length(s) * (length(pars) + 1) + 1
    colors = [:blue, :red, :green, :darkred, :black, :grey, :darkblue, :cyan, :darkred]
    
    xmin = 0; xmax = 0.0
    for i in 1:length(s)
        for par in pars
            syms = Symbol.(keys(s[i]))
            if Symbol(par) in syms
                mp = s[i][par].mean
                xmin = min(xmin, s[i][par].lower)
                xmax = max(xmax, s[i][par].upper)
            end
        end
    end

    ylabs = String[]
    for j in 1:length(s)
        for i in 1:length(pars)
            lab = labels === nothing ? String(pars[i]) : string(labels[i])
            str = repeat(" ", max(0, levels-length(lab))) * lab
            append!(ylabs, [str])
        end
        l = length(mnames[j])
        str = mnames[j] * repeat(" ", max(0, levels-l))
        append!(ylabs, [str])
    end
    
    ys = [string(ylabs[i]) for i = 1:length(ylabs)]
    yran = range(1, stop=length(ylabs), length=length(ys))
    yticks = (yran, ys)
    
    f = Figure(;size =  default_figure_resolution)
    ax = Axis(f[1, 1]; title, yticks)
    xlims!(xmin-0.1(xmax-xmin), xmax+0.1(xmax-xmin))
    ylims!(0, levels)
    
    line = 0
    for mindx in 1:length(s)
        line += 1
        #hlines!([line] .+ length(pars), color=:darkgrey, line=(2, :dash))
        hlines!([line + length(pars)], color=:darkgrey, linewidth=2, linestyle=:dot)
        
        for (pindx, par) in enumerate(pars)
            line += 1
            syms = Symbol.(keys(s[mindx]))
            if Symbol(par) in syms
                ypos = (line - 1)
                mp = s[mindx][Symbol(par)].mean
                lower = s[mindx][Symbol(par)].lower
                upper = s[mindx][Symbol(par)].upper
                lines!( [lower, upper], [ypos, ypos]; color=colors[pindx])
                scatter!([mp], [ypos], color=colors[pindx])
                vlines!([0.0]; color=:grey, linewidth=2, linestyle=:dash)
            end
        end
    end
    (s, f)
end

function trankplot(df::DataFrame, param::AbstractString;
        bins=40, n_draws=1000, n_chains=4, n_eff=0, kwargs...)

    nt_args = (n_draws=n_draws, n_chains=n_chains)
    ranks = StatisticalRethinking.rank_vector(df[:, param], nt_args)
    
    f = Figure(;size =  default_figure_resolution)
    if n_eff > 0
        ax = Axis(f[1, 1]; 
            title="Trankplot of parameter $(param) (n_eff = $(n_eff))")
    else
        ax = Axis(f[1, 1])
    end
    
    Makie.xlims!(ax, 1, 41)
    colors = [:black, :green, :blue, :red]

    for j in 1:4
        bv = StatisticalRethinking.bin_vector(ranks[:, j], 40)
        # Quantile bin index of the first 40 values (was parsed from the "Qn: ..." label,
        # which CategoricalArrays 1 no longer produces)
        s = levelcode.(cut(bv, 40))[1:40]
        for i in 1:40
            lines!([Float64(i), Float64(i+1)], [s[i], s[i]]; color=colors[j])
            if i == 1
                lines!([Float64(i), Float64(i)], [20, s[i]]; color=colors[j])
                lines!([Float64(i+1), Float64(i+1)], [s[i], s[i+1]]; color=colors[j])
            elseif i < 40
                lines!([Float64(i+1), Float64(i+1)], [s[i], s[i+1]]; color=colors[j])
            elseif i == 40
                lines!([Float64(i+1), Float64(i+1)], [s[i], 20]; color=colors[j])
            end
        end
    end
    f
end

function plot_chains(df::DataFrame, pars::Vector{Symbol};
    no_of_chains=4, no_of_draws=1000, kwargs...)

    dft = deepcopy(df)

    dft[!, :chain] = repeat(collect(1:no_of_chains); inner=no_of_draws)
    dft[!, :chain] = categorical(dft.chain)

    fig = Figure(;size =  default_figure_resolution)
    for i in 1:length(pars)
        ax = Axis(fig[i, 1]; ylabel="$(pars[i])", xlabel="Iteration", title="Traces")
        for j in 1:no_of_chains
            plt = lines!(dft[dft.chain .== j, pars[i]])
        end
        ax = Axis(fig[i, 2]; ylabel="pdf", xlabel="$(pars[i])", title="Density $(pars[i])")
        for j in 1:no_of_chains
            U = kde(dft[dft.chain .== j, pars[i]]; kwargs...)
            den = lines!(U.x, U.density)
            xs = LinRange(minimum(U.x), maximum(U.x), length(U.density))
            ys_low = zeros(length(U.density))
            ys_high = U.density
            band!(xs, ys_low, ys_high; color=:lightgrey)
        end
    end
    return fig
end

function StatisticalRethinking._getellipsepoints(cx, cy, rx, ry, θ)
    t = range(0, 2*pi, length=100)
    ellipse_x_r = @. rx * cos(t)
    ellipse_y_r = @. ry * sin(t)
    R = [cos(θ) sin(θ); -sin(θ) cos(θ)]
    r_ellipse = [ellipse_x_r ellipse_y_r] * R
    x = @. cx + r_ellipse[:,1]
    y = @. cy + r_ellipse[:,2]
    (x,y)
end

function StatisticalRethinking.getellipsepoints(μ, Σ, confidence=0.95)
    quant = quantile(Chisq(2), confidence) |> sqrt
    cx = μ[1]
    cy =  μ[2]
    
    egvs = eigvals(Σ)
    if egvs[1] > egvs[2]
        idxmax = 1
        largestegv = egvs[1]
        smallesttegv = egvs[2]
    else
        idxmax = 2
        largestegv = egvs[2]
        smallesttegv = egvs[1]
    end

    rx = quant*sqrt(largestegv)
    ry = quant*sqrt(smallesttegv)
    
    eigvecmax = eigvecs(Σ)[:,idxmax]
    θ = atan(eigvecmax[2]/eigvecmax[1])
    if θ < 0
        θ += 2*π
    end

    _getellipsepoints(cx, cy, rx, ry, θ)
end

function StatisticalRethinking.pairplot(df; diag=:density, lower=:cor,
    n=200, stride=1, color=(:darkblue, 0.5), markersize=6, fsize=default_figure_resolution)

    diag in (:density, :name) || throw(ArgumentError("diag must be :density or :name, got $diag"))
    lower in (:cor, :scatter) || throw(ArgumentError("lower must be :cor or :scatter, got $lower"))

    tv = names(df)
    dim = length(tv)
    cols = [Float64.(collect(df[!, c])) for c in tv]
    # The same limits for a variable in every panel, 4% wider than its range, as R's `pairs()`
    lims = map(cols) do x
        lo, hi = extrema(x)
        pad = hi > lo ? 0.04 * (hi - lo) : 0.5
        (lo - pad, hi + pad)
    end

    # As rethinking's `pairs()`: at most `n` draws in the scatter plots
    idxs = collect(1:stride:size(df, 1))
    length(idxs) > n && (idxs = sort(idxs[round.(Int, range(1, length(idxs), length = n))]))

    # A gray line at 0, as rethinking's `pairs()` (not base R's), if 0 is in the range of x
    zeroline!(ax, x; vertical = true) = diag == :density && minimum(x) < 0 < maximum(x) &&
        (vertical ? vlines!(ax, 0; color = :gray, linewidth = 0.5) :
            hlines!(ax, 0; color = :gray, linewidth = 0.5))

    f = Figure(; size = fsize)
    for i in 1:dim, j in 1:dim
        ax = Axis(f[i, j]; xticklabelsize = 10, yticklabelsize = 10,
            xticksvisible = i == dim, xticklabelsvisible = i == dim,
            yticksvisible = j == 1 && i != 1, yticklabelsvisible = j == 1 && i != 1,
            xgridvisible = false, ygridvisible = false)
        x, y = cols[j], cols[i]
        xlims!(ax, lims[j]...)
        if i == j
            # The density (scaled to a maximum of 1), or just the name
            if diag == :density
                U = kde(x)
                zeroline!(ax, x)
                lines!(ax, U.x, U.density ./ maximum(U.density); color = :black)
                text!(ax, mean(lims[j]), 1.3; text = tv[i], align = (:center, :center),
                    fontsize = 16)
                ylims!(ax, 0, 1.5)
                ax.yticksvisible = false; ax.yticklabelsvisible = false
            else
                text!(ax, 0.5, 0.5; text = tv[i], align = (:center, :center), fontsize = 16,
                    space = :relative)
                ylims!(ax, lims[i]...)
            end
        elseif i < j || lower == :scatter
            zeroline!(ax, x); zeroline!(ax, y; vertical = false)
            scatter!(ax, x[idxs], y[idxs]; color, markersize)
            ylims!(ax, lims[i]...)
        else
            # As rethinking's `pairs()`: the correlation, larger if stronger
            r = cor(x, y)
            text!(ax, 0.5, 0.5; text = string(round(r; digits = 2) + 0.0), space = :relative,
                align = (:center, :center), fontsize = 24 * exp(abs(r)) / exp(1))
            ylims!(ax, lims[i]...)
        end
        j == 1 && i != 1 && (ax.ylabel = tv[i])
        i == dim && (ax.xlabel = tv[j])
    end
    rowgap!(f.layout, 5); colgap!(f.layout, 5)
    f
end

end


