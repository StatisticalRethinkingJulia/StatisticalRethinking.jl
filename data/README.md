# Datasets

The datasets of the Statistical Rethinking (2nd edition) notebook projects. All but
two (`cars.csv` and `LoC_population.csv`) come from the
[`rethinking`](https://github.com/rmcelreath/rethinking) R package. Read them with `sr_datadir`:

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

The notebooks don't read these, but they are available, e.g. for the practice
problems:

AMTL, Achehunting, AustinCats, Crofoot, Dinosaurs, Dissertations, Fieldgoals,
Fish, Hoogland, Howell2, KosterLeckie (also `.rda`), LoC_population, NWOGrants,
Oxboys, Primates301_distance_matrix (`.rda`), Primates301_vcov_matrix (`.rda`),
PrussianHorses, Rinder, UFClefties, Wines2012, Wolfdice, elephants, foxes,
galapagos, islands, islandsDistMatrix (`.rda`), salamanders, willowtitn.
`homeworkch3.R` holds the data of the chapter 3 practice problems.

In `AMTL.csv`, the columns `age` and `stdev.age` hold codes instead of years: 279 and
309 in the first row, where the current file of the `rethinking` package has 37.56 and
6.90. Use the package's file for an analysis with age.

## Sources

The original sources, as given in the help pages of the `rethinking` package.

| File | Contents | Source |
|---|---|---|
| AMTL | Tooth loss in humans and other primates | Gilmore (2013), American Journal of Physical Anthropology, [doi:10.1002/ajpa.22275](https://doi.org/10.1002/ajpa.22275) |
| Achehunting | Hunting returns of Ache men, 1981-2007 | Hill and Kintigh (2009), Current Anthropology 50:369-377 |
| Boxes | Development of social learning in children | van Leeuwen et al. (2018), [doi:10.1038/s41467-018-04468-2](https://doi.org/10.1038/s41467-018-04468-2) |
| Crofoot | Contests between groups of capuchin monkeys | Crofoot, Gilby, Wikelski and Kays (2008), PNAS 105:577-581 |
| Dinosaurs | Mass by age of dinosaur species | Erickson, Rogers and Yerby (2001), Nature 412:429-433 |
| Dissertations | Page lengths of 3037 dissertations, 2006-2014 | University of Minnesota |
| Hoogland | Dispersal and kin of prairie dogs, 1976-2004 | Hoogland (2013), Science 339:1205-1207 |
| Howell1, Howell2 | Demographic data of Kalahari !Kung San people | Nancy Howell, [University of Toronto](https://tspace.library.utoronto.ca/handle/1807/10395) |
| Hurricanes | Fatalities and gender of hurricane names | Jung et al. (2014), PNAS |
| Kline, Kline2, islands, islandsDistMatrix | Tool complexity in Oceanic island societies | Kline and Boyd (2010), Proceedings of the Royal Society B 277:2559-2564 |
| KosterLeckie, kl_dyads, kl_households | Gift exchange between households in Nicaragua | Koster and Leckie (2014), Social Networks |
| Moralizing_gods | Population and moralizing gods of historical societies | Whitehouse et al. (2019), [doi:10.1038/s41586-019-1043-4](https://doi.org/10.1038/s41586-019-1043-4) |
| Panda_nuts | Chimpanzees cracking Panda nuts | Boesch, Bombjakova, Meier and Mundry (2019), [doi:10.1038/s41598-018-38392-8](https://doi.org/10.1038/s41598-018-38392-8) |
| Primates301 and its matrices and tree | Life history and phylogeny of 301 primate species | Street, Navarrete, Reader and Laland (2017), [doi:10.1073/pnas.1620734114](https://doi.org/10.1073/pnas.1620734114); tree: Arnold, Matthews and Nunn (2010), Evolutionary Anthropology 19:114-118 |
| PrussianHorses | Deaths by horse kicks in the Prussian army | von Bortkiewicz (1898), Das Gesetz der kleinen Zahlen |
| Trolley | Judgments of ethical dilemmas | Cushman et al. (2006), Psychological Science 17:1082-1089 |
| UFClefties | Handedness and outcomes of UFC fights | Pollet et al. (2013), Animal Behaviour 86:839-843 |
| WaffleDivorce | Waffle Houses, marriage and divorce in the U.S. states | American Community Survey (2009), the 1860 census and wafflehouse.com (January 2012) |
| Wines2012 | Scores of 20 wines by 9 judges | [liquidasset.com](http://www.liquidasset.com/report161.html) |
| bangladesh | Contraceptive use of 1934 women | Bangladesh Fertility Survey (1989) |
| cherry_blossoms | Flowering of cherry trees in Kyoto | Aono and Saito (2010), Aono and Kazui (2008), Aono (2012) |
| chimpanzees | Prosocial choices of chimpanzees | Silk et al. (2005), Nature 437:1357-1359 |
| foxes | Urban fox groups in England | modified from an example in Grafen and Hails |
| milk | Composition of primate milk | Hinde and Milligan (2011), Evolutionary Anthropology 20:9-23 |
| reedfrogs | Predation on reed frog tadpoles | Vonesh and Bolker (2005), Ecology 86:1580-1591 |

Not from the `rethinking` package:

* `cars.csv`: the `cars` dataset of R; speed and stopping distance, from Ezekiel (1930),
  Methods of Correlation Analysis.
* `LoC_population.csv`: population and number of Mormons of the U.S. states. Source unknown.

The help pages of the package give no source for AustinCats, Fieldgoals, Fish, Lynx_Hare,
NWOGrants, Oxboys, Rinder, UCBadmit, Wolfdice, elephants, galapagos, nettle, rugged,
salamanders, tulips, willowtitn and `homeworkch3.R`. The book may name one.

Some files are the package's data in another format: `KosterLeckie.csv`, `kl_dyads.csv`,
`kl_households.csv`, `islandsDistMatrix.csv` and `Primates301_tree.csv` were made from its
R files, and the files read by the notebooks follow the convention above.

## License

The [MIT License](../LICENSE.md) of this package covers its code, not these datasets. The
datasets remain under the terms of their original sources. The `rethinking` package, through
which most of them came, is released under GPL (>= 3); whether that extends to the data is not
stated there. Richard McElreath gave permission to use the datasets in this package. Check the
source before using the data elsewhere.
