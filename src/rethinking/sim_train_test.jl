"""
# sim_train_test

Simulate a training and a test sample for the overfitting examples of
chapter 7.

$(SIGNATURES)

Draws `N` rows twice from a multivariate normal with unit variances. The
first column is the outcome `y`; `rho[i]` is its correlation with
predictor `i`. All other correlations are zero.

## Keyword arguments
* `N = 20` : rows in each sample.
* `K = 2` : number of predictor columns. `max(K, length(rho))` are returned;
  predictors beyond `length(rho)` are uncorrelated with `y`.
* `rho = [0.15, -0.4]` : correlations of `y` with the first predictors.

## Returns
* `(y, x_train, x_test)` : the training outcomes and the training and test
  predictor matrices. The test outcomes are not returned.
"""
function sim_train_test(;
    N = 20,
    K = 2,
    rho = [0.15, -0.4]) 
    
    K += 1 # Add observations column
    n_dim = 1 + length(rho)
    n_dim = n_dim < K ? K : n_dim
    
    Rho = Matrix{Float64}(I, n_dim, n_dim)
    for i in 1:length(rho)
        Rho[i+1, 1] = Rho[1, i + 1] = rho[i]
    end
    
    x_train = Matrix(rand(MvNormal(zeros(n_dim), Rho), N)')
    x_test = Matrix(rand(MvNormal(zeros(n_dim), Rho), N)')
    y = x_train[:, 1]
    x_train = x_train[:, 2:n_dim]
    (y, x_train, x_test[:, 2:n_dim])
end

export
    sim_train_test