"""
# create_observation_matrix

Create a polynomial observation matrix with columns `x, x^2, ..., x^k`.

$(SIGNATURES)

"""
function create_observation_matrix(x::Vector, k::Int)
    n = length(x)
    m = reshape(x, n, 1)
    for i in 2:k
        m = hcat(m, x.^i)
    end
    m
end

export
    create_observation_matrix
