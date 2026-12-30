# Timings of the samplers

How long CmdStan, DynamicHMC.jl and Turing.jl take for the models that the three SR projects share. All fits were timed on the same machine, one at a time, in the way of the [timing rerun of ARMModeling.jl](https://armmodelingjulia.github.io/ARMModeling.jl/dev/timing_rerun/), so the numbers can be compared with that page. The times in [Results per chapter](@ref) are from earlier runs, with the chains of DHMC and Turing one after another.

## Summary

TODO

## Remarks

TODO

## How it was run

* One sampler at a time and one notebook at a time: CmdStan, then DHMC, then Turing. Before each notebook the script waited 30 seconds, and then up to 10 minutes for a load below 3.
* Four chains at the same time, each with 1000 warmup iterations and 1000 draws, unless the notebook asks for something else. DHMC uses DynamicHMC's own default warmup.
* Each model ran with the seeds 1 to 5, or 1 to 3 if the first run took more than 2 seconds. The tables have the medians.
* The models, data and Stan programs are those of the Stan comparison at the end of the DHMC and Turing notebooks. Models that a notebook fits only with `quap()`, or that are not compared, are not in the tables.
* The first run of a Julia model compiles its code, and CmdStan builds an executable for each program. Neither is part of the times.
* TODO machine and versions

The scripts and the time of every run are in [results/timings](https://github.com/StatisticalRethinkingJulia/StatisticalRethinking.jl/tree/master/results/timings).

## Totals per chapter

The sum over the models of the time of the slowest chain, warmup and sampling together.

<!-- totals -->
<!-- end totals -->

## Load of the machine

The median over the models of the load just before a run. It includes what the previous run left behind.

<!-- loads -->
<!-- end loads -->

## Every model

The time of the slowest chain, the smallest bulk ESS over the parameters, that ESS divided by the time, and the largest number of divergent transitions in a run. Many models take less than 0.1 seconds, where small differences are noise. A model that several notebooks use has a line for each.

<!-- fits -->
<!-- end fits -->
