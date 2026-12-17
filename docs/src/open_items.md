# Open items per chapter

The R comparison of the CmdStan notebooks left these differences from the book (StatisticalRethinkingCmdStanPluto's `docs/Todo.md` gives all items, with the R values). The DynamicHMC and Turing translations have no open items: every chapter is translated (their `docs/Todo.md`).

* **Chapter 2.** CmdStan.jl's `quap()` gives an sd of 0.15 for the globe tossing model, R 0.157: its Laplace approximation is Normal on the logit scale. So in Figure 2.8 the quadratic approximation lies closer to the exact posterior than in the book. (DynamicHMC's and Turing's quadratic approximations give the book's 0.16.)
* **Chapter 5.** m5.7 (05.2) is sampled where the book uses `quap()`. With 17 rows the posterior is not Gaussian, and the means of the correlated bN and bM are pulled toward 0 compared with the mode; CmdStan's `quap()` on the same data gives R's values. The 5.15 prediction intervals (05.1) come from the MCMC draws of m5.3, so they are about 0.1 wider than R's `sim()` of the `quap()` fit.
* **Chapter 11.** The data of 11.35, of the monasteries (11.50 - 11.54) and of the family incomes (11.59) are simulated in the book without a seed, so m11.12 and m11.14 differ from the book's numbers; the conclusions carry over.
* **Chapter 14.** The phylogenetic regressions m14.10 and m14.11 (14.47 - 14.54) were not checked against R: they need the R package ape.

Throughout, many CmdStan notebooks sample where the book uses `quap()`: coefficients agree within a fraction of their sd, and `sigma` comes out a little larger. Where the book seeds a simulation, the notebooks use R's data; unseeded simulations differ from the book's, and only the conclusions carry over. The R packages dagitty, gtools, ellipse and ape were not installed, so a few boxes (5.7 - 5.9, 5.44, 6.18 - 6.19, 6.29 - 6.31, 12.32 - 12.33, 14.9, 14.15, 14.17, 14.29, 14.34 and 14.47 - 14.54) were not run in R.
