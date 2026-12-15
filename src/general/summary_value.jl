"""
    summary_value(ms::DataFrame, par, stat)

The `stat` column of the row for parameter `par` in a summary table:
`model_summary(...)` (rows named in its `parameters` column) or
`fit_summary(...)` (rows named in its `name` column). Replaces v10's
`ms[:a, :mean]` indexing of summary DataFrames.

### Example
```julia
ms = model_summary(post, [:a, :b, :sigma])
summary_value(ms, :a, :mean) .+ summary_value(ms, :b, :mean) .* x
```
"""
function summary_value(ms::DataFrame, par, stat)
    col = "parameters" in names(ms) ? ms.parameters : ms.name
    i = findfirst(==(string(par)), string.(col))
    isnothing(i) && throw(ArgumentError("no row for parameter $(par)"))
    ms[i, Symbol(stat)]
end
