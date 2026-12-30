# Helpers that the sampler extensions share: the names of the parameter elements, and the
# summary of the draws.

# Stan-style column names: "mu", "b.1", "S.1.2" (column-major, like CmdStan).
flat_names(θ::NamedTuple) =
    reduce(vcat, [flat_names(string(k), v) for (k, v) in pairs(θ)]; init = String[])
flat_names(name, ::Real) = String[name]
flat_names(name, v::AbstractArray) =
    String[join((name, Tuple(i)...), ".") for i in vec(CartesianIndices(v))]

flat_values(θ::NamedTuple) =
    reduce(vcat, [flat_values(v) for v in values(θ)]; init = Float64[])
flat_values(x::Real) = [x]
flat_values(v::AbstractArray) = vec(collect(v))

function summary_df(A, names, pars)
    if !isnothing(pars)
        i = reduce(vcat, [findall(n -> n == p || startswith(n, p * "."), names)
                          for p in string.(pars)]; init = Int[])
        A, names = A[:, :, i], names[i]
    end
    res = ess_rhat(A)
    DataFrame(parameters = names,
              mean = vec(mean(A; dims = (1, 2))),
              std = [std(vec(A[:, :, p])) for p in axes(A, 3)],
              ess = res.ess, rhat = res.rhat)
end
