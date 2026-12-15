# Datasets

The datasets of the `rethinking` R package, for the Statistical Rethinking
(2nd edition) notebook projects. Read them with `sr_datadir`:

```julia
using StatisticalRethinking
df = CSV.read(sr_datadir("Howell1.csv"), DataFrame; delim = ';')
```

## Read by the notebooks

The notebooks of all three projects (StatisticalRethinkingCmdStanPluto,
StatisticalRethinkingDHMCPluto and StatisticalRethinkingTuringPluto) read these
files. The column shows the notebooks, by chapter number.

| File | Notebooks |
|---|---|
| Boxes.csv | 16 |
| Howell1.csv | 04.3, 04.4, 04.5, 05.3, 16 |
| Hurricanes.csv | 12 |
| Kline.csv | 11, 12 |
| Kline2.csv | 14 |
| Lynx_Hare.csv | 16 |
| Moralizing_gods.csv | 15 |
| Panda_nuts.csv | 16 |
| Primates301.csv | 14 |
| Primates301_tree.csv | 14 |
| Trolley.csv | 12 |
| UCBadmit.csv | 11, 12 |
| WaffleDivorce.csv | 05.1, 06.4, 07.4, 15 |
| bangladesh.csv | 13 |
| cars.csv | 00, 07.4 |
| cherry_blossoms.csv | 04.5 |
| chimpanzees.csv | 11, 13, 14 |
| islandsDistMatrix.csv | 14 |
| kl_dyads.csv | 14 |
| kl_households.csv | 14 |
| milk.csv | 05.2, 05.3, 06.1, 15 |
| nettle.csv | 08 |
| reedfrogs.csv | 13 |
| rugged.csv | 08, 09.4 |
| tulips.csv | 08 |

These files follow one convention:

* `;` separates the fields;
* strings are not quoted;
* a missing value is an empty field.

Some of the older files below still quote strings or write missing values as
`NA`. Read those with `missingstring = "NA"`.

## Other datasets

These come from the `rethinking` package as well, for the practice problems:

AMTL, Achehunting, AustinCats, Crofoot, Dinosaurs, Dissertations, Fieldgoals,
Fish, Hoogland, Howell2, KosterLeckie (also `.rda`), LoC_population, NWOGrants,
Oxboys, Primates301_distance_matrix (`.rda`), Primates301_vcov_matrix (`.rda`),
PrussianHorses, Rinder, UFClefties, Wines2012, Wolfdice, elephants, foxes,
galapagos, islands, islandsDistMatrix (`.rda`), salamanders, willowtitn.
`homeworkch3.R` holds the data of the chapter 3 practice problems.
