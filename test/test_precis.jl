using DataFrames, Random

Random.seed!(1)
df = DataFrame(a = randn(1000), b = 2 .+ randn(1000))

s = precis(df; io = String)
lines = split(chomp(s), '\n')

# Header row, no column-type subheader
@test occursin("param", s) && occursin("histogram", s)
@test !occursin("Float64", s) && !occursin("String", s)

# Top border, header, separator, one row per column, bottom border
@test length(lines) == 4 + ncol(df)

# Vertical lines only at the edges and after the `param` column
@test count(==('│'), lines[2]) == 3
@test startswith(lines[1], '┌') && occursin('┬', lines[1])

# Values for the first parameter
row_a = split(lines[4])
@test row_a[2] == "a"
@test abs(parse(Float64, row_a[4])) < 0.1     # mean of a
