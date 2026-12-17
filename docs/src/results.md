# Results per chapter

How the three projects compare, chapter by chapter:

* **R vs CmdStan**: the result of checking the CmdStan notebooks against the book's R code: items fixed, and items that still differ (from StatisticalRethinkingCmdStanPluto's `docs/Todo.md`).
* **DHMC vs Stan** and **Turing vs Stan**: the number of models compared and the largest |z| over all their parameters, where z = (mean − mean_Stan) / sd_Stan. A translation counts as done when |z| stays below about 0.1.
* **Time**: elapsed seconds of the DynamicHMC and Turing runs (4 chains one after another, including Julia's compilation of each model's first run) and Stan's own time for its 4 chains, summed over the chapter's models.

| Chapter | R vs CmdStan: fixed / open | DHMC vs Stan: models, max \|z\| | Turing vs Stan: models, max \|z\| | DHMC (s) | Turing (s) | Stan chains (s) |
|:--|:-:|:-:|:-:|--:|--:|--:|
| 0. Preface | – | 1, 0.04 | 1, 0.08 | 0.1 | 1.8 | 0.2 |
| 2. Small Worlds and Large Worlds | 1 / 1 | 1, 0.03 | 1, 0.07 | 0.0 | 1.6 | 0.0 |
| 3. Sampling the Imaginary | 5 / 0 | 0, – | 0, – | – | – | – |
| 4. Geocentric Models | 19 / 0 | 9, 0.05 | 9, 0.12 | 57.6 | 102 | 84.5 |
| 5. The Many Variables & The Spurious Waffles | 14 / 2 | 20, 0.06 | 20, 0.06 | 1.4 | 17.6 | 2.9 |
| 6. The Haunted DAG & The Causal Terror | 10 / 0 | 18, 0.07 | 18, 0.07 | 53.2 | 51.1 | 53.3 |
| 7. Ulysses' Compass | 14 / 0 | 17, 0.17 | 17, 0.62 | 8.8 | 22.2 | 15.1 |
| 8. Conditional Manatees | 0 / 0 | 5, 0.06 | 5, 0.05 | 0.6 | 4.8 | 2.9 |
| 9. Markov Chain Monte Carlo | 8 / 0 | 8, 1.42 | 8, 0.31 | 29.8 | 33.4 | 38.8 |
| 10. Big Entropy and the Generalized Linear Model | 0 / 0 | 2, 0.04 | 2, 0.02 | 0.2 | 2.7 | 0.2 |
| 11. God Spiked the Integers | 1 / 1 | 11, 0.07 | 11, 0.11 | 5.5 | 21.7 | 14.6 |
| 12. Monsters and Mixtures | 1 / 0 | 9, 0.07 | 9, 0.12 | 17.4 | 32.8 | 98.8 |
| 13. Models With Memory | 1 / 0 | 10, 0.26 | 10, 0.93 | 40.3 | 46.5 | 26.7 |
| 14. Adventures in Covariance | 3 / 1 | 14, 0.12 | 14, 0.12 | 501 | 818 | 206 |
| 15. Missing Data and Other Opportunities | 2 / 0 | 10, 0.09 | 10, 0.07 | 15.5 | 29.8 | 6.2 |
| 16. Generalized Linear Madness | 1 / 0 | 4, 0.06 | 4, 0.07 | 104 | 93.7 | 70.9 |
| **Total** | | 139 | 139 | 836 | 1279 | 621 |

All 32 notebooks of each project ran without an error, with the Stan comparison on (`SRP_STAN=true`). Of the 139 models, |z| stays below 0.1 for all parameters of 129 models with DynamicHMC and of 128 with Turing. The others are mostly the models the book uses to show sampling going wrong:

* **9.5** m9.4, the non-identified a1 + a2 with very wide priors (|z| 1.42 DHMC, 0.31 Turing): only their sum is identified, so each chain's a1 and a2 wander, with every sampler. The Cauchy target (0.20, 0.13) has no mean to agree on. m5.8s2, the legs with a constrained slope (0.13 DHMC).
* **13** m13.7, the centered Devil's funnel (0.26, 0.93), and the centered multilevel chimpanzees m13.4 (0.19 DHMC) and m13.6 (0.12, 0.12), which have divergent transitions; Turing has more of them than Stan. The non-centered m13.7nc agrees (0.07, 0.05); m13.4nc is at 0.12 (DHMC).
* **7.1b** the 4th to 6th degree polynomials m7.4 - m7.6 on 7 points (0.17, 0.09, 0.13 DHMC; 0.20, 0.17, 0.62 Turing); m7.4 and m7.5 diverge with Stan too.
* Just above the line, about a tenth of a posterior sd: m4.7 (0.12 Turing), m11.11 in chapters 11 and 12 (0.11, 0.12 Turing) and m14.2 (0.12, 0.12).

Timings were measured on one Apple Silicon Mac, with Julia 1.13.4, CmdStan 2.40 and all three projects' current versions, on 14 December 2026. The DHMC and Turing columns are elapsed times of 4 chains run one after another, and include Julia's compilation of each model's first run, which dominates for the small models. The Stan column is Stan's own time for its 4 chains, summed, so it compares with the other two; compiling the Stan programs is not included. Chapter 14's social relations model m14.7 (656 parameters) takes most of that chapter's time: 349 s with Turing (ReverseDiff), against 31 s for Stan. The results of every model, and the scripts that produced them, are in [results/](https://github.com/StatisticalRethinkingJulia/StatisticalRethinking.jl/blob/master/results/README.md).
