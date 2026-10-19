<div align="center">

# Telomere length and a limit to human lifespan

Andrea Procopio, Lorenzo Battaglia, Lorenzo Caputi

[Article (PDF)](article.pdf): *There is no light at the end of the tunnel of life*

</div>

**TL;DR.** Telomeres, the ends of our chromosomes, get shorter as cells age. In 516 Italians aged 65 to 106, those with shorter telomeres died sooner, and the range of telomere lengths narrowed with age. A study of 64,000 Danes points to a fixed minimum length below which no one is alive. Put together, the range of lengths compatible with life closes in with age, which points to an upper limit to human lifespan. On this reading, the flat yearly probability of death after age 105 does not mean that lifespan is unlimited: it reflects survivorship bias.

## Abstract

Whether human lifespan has an upper limit is disputed. Above about age 105, the yearly probability of dying appears to stop rising and to stay near one half [1], which would mean that there is no fixed limit. We approach the question through leukocyte telomere length, measured as the ratio of telomere repeats to a single-copy gene (T/S), in 516 people aged 65 to 106 from a study of the University of Calabria [2]. People who died during follow-up had shorter telomeres than those who survived (mean T/S 0.79 against 1.15, p < 0.0001), and survival falls with each quarter of telomere length. From the youngest to the oldest quarter of ages, the mean T/S falls from 1.31 to 0.69 and its standard deviation from 1.05 to 0.43. Mean telomere length turns up again after age 90, while in the 36 people measured twice telomeres shortened on average, about four times as much in those who later died; we read the upturn as survivorship bias. Together with a minimum telomere length of about 2,500 base pairs, the same at every age, in 64,637 Danes [4], these results suggest that the range of telomere lengths compatible with life closes with age. In the International Database on Longevity [5], the yearly probability of death between 105 and 113 averages 0.48, which we attribute to the same selection.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="figures/tunnel-of-life-dark.png">
  <img alt="Telomere length (T/S ratio, log scale) against age from 65 to 106. Percentile bars for each 5-year age group sit between two fitted lines: the 95th percentile falls from 3.6 at age 65 to 1.15 at 106, and the 5th percentile from 0.32 to 0.21, so the band between them narrows with age." src="figures/tunnel-of-life.png">
</picture>

**Figure 1.** Telomere length against age in the Calabria study [2]. The bars show the 5th to 95th (thin) and 25th to 75th (thick) percentiles of each 5-year age group, with ages 95 and over pooled, and the dots their medians. The lines are the 5th and 95th percentiles fitted across ages by quantile regression of log T/S on age [8]: the upper one falls by 2.7% a year and the lower one by 1.1%, so the range narrows with age. The lines illustrate the argument and are not in the article.

## 1. Introduction

The usual way to look for a limit to human lifespan is to study how many years people have lived. With the best data on deaths at very old ages, this gives a yearly probability of death that stops increasing at about 105 and stays near 1/2 [1]. If that held at every age, the survivors would keep halving year after year and no age would be out of reach, so lifespan would be unlimited, though short.

The article asks a different question: not how many years a person can live, but how much ageing a body can take before it dies. It measures ageing by telomere length. Telomeres are the protective ends of chromosomes. They shorten each time a cell divides, and people with shorter telomeres in their white blood cells tend to die sooner [2, 4]. If telomeres keep shortening with age while there is a minimum length below which no one is alive, the range of lengths a living person can have must close at some age, and that age would be a limit to lifespan.

## 2. Data and methods

### 2.1 Data

- **Calabria study [2].** 516 people aged 65 to 106, with their telomere length as a T/S ratio measured from a blood sample, their age, and whether they were alive or dead after a follow-up of up to about ten years. For 36 of them, telomere length was measured a second time, six to eight years after the first.
- **International Database on Longevity [5].** Validated records of 18,959 people from several countries who died aged 105 or older (extract of April 2024).
- **Danish general population [4].** Telomere length in base pairs of 64,637 people. We use the published results, not the data.

The Calabria data were shared with us under a confidentiality agreement, and the terms of the longevity database do not allow passing its records on, so this repository contains only plots and summary statistics (see [data/README.md](data/README.md)).

### 2.2 Methods

Survival is compared across the four quarters of telomere length with Kaplan–Meier curves [6]. If $d_j$ of the $n_j$ people still followed at time $t_j$ die at that time, the estimated share still alive at time $t$ is

$$\hat S(t) = \prod_{t_j \le t} \left(1 - \frac{d_j}{n_j}\right),$$

which also makes use of the people whose follow-up ended while they were alive. The curves are compared with the log-rank test [7], and the mean T/S of those who died and those who survived with a two-sample z-test.

Telomere length is related to age by a local regression (LOESS) with span 1 [9], and its spread is summarised by its mean and standard deviation within each quarter of ages. In the longevity database, the probability that a person aged $x$ dies before turning $x + 1$ is estimated as

$$q_x = \frac{\text{deaths at age } x}{\text{people who reached age } x},$$

which is possible because everyone in the database has already died.

## 3. Results

### 3.1 Shorter telomeres, shorter survival

Of the 506 people whose status at the end of follow-up is known, the 227 who died had a mean T/S of 0.79 and the 279 who survived a mean of 1.15 (z = 5.3, p < 0.0001). Survival falls with each quarter of telomere length (Figure 2): nine years after the measurement, 18% of the people with the shortest telomeres are still alive, against 58% of those with the longest (log-rank p < 0.0001).

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="figures/km-survival-by-ts-dark.png">
  <img alt="Kaplan-Meier survival curves over 125 months for the four quartiles of T/S, with 95% bands. The lowest quartile (T/S 0.16 to 0.49) falls fastest, to about 18% after 110 months; the highest (1.19 to 5.50) stays highest, near 53%; the middle two end near 40%." src="figures/km-survival-by-ts.png">
</picture>

**Figure 2.** Share of people still alive against months since the telomere measurement, for each quarter of telomere length, with 95% bands (Kaplan–Meier).

### 3.2 The oldest people are a selected group

Mean telomere length falls with age until about 90 and then rises again (Figure 3): the people measured at 95 or older have longer telomeres on average (mean T/S 0.80) than those measured between 90 and 94 (0.56). Yet in the 36 people measured twice, aged 85 on average at the second measurement, telomeres shortened on average: by 0.23 in the 13 who later died and by 0.06 in the 23 who survived, although 13 of the 36 measured longer the second time. We therefore read the rise after 90 as survivorship bias: only people with unusually long telomeres for their age live that long, so the oldest groups are increasingly made of them. The same selection would explain the flat probability of death above 105 [1].

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="figures/loess-ts-by-age-dark.png">
  <img alt="LOESS fit of T/S on age, with a 95% band, falling from 1.32 at 65 to a minimum of about 0.64 near 92 and rising to 1.1 at 106, with a band that widens after 95. The means of 5-year age groups follow it: 1.27 at 65 to 69, 0.56 at 90 to 94, and 0.80 at 95 and over." src="figures/loess-ts-by-age.png">
</picture>

**Figure 3.** Mean telomere length against age: a LOESS fit with its 95% band, and the mean of each 5-year age group (ages 95 and over pooled) with its 95% interval.

### 3.3 The range of telomere length narrows with age

**Table 1.** Telomere length (T/S) in each quarter of ages.

| Ages | People | Mean | Standard deviation |
|---|---:|---:|---:|
| 65–71 | 149 | 1.31 | 1.05 |
| 72–79 | 120 | 1.13 | 0.87 |
| 80–90 | 121 | 0.75 | 0.52 |
| 91–106 | 126 | 0.69 | 0.43 |

Both the mean and the spread of telomere length fall with age (Table 1). The upper end of the distribution comes down much faster than the lower end (Figure 4), which is the narrowing shown in Figure 1.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="figures/density-ts-by-age-dark.png">
  <img alt="Density curves of T/S on a log scale for the four age quartiles. The youngest (65 to 71) is the widest and is centred near 1; each older quartile is narrower and further left, and the oldest (91 to 106) peaks sharply near 0.5." src="figures/density-ts-by-age.png">
</picture>

**Figure 4.** Distribution of telomere length in each quarter of ages, on a log scale.

### 3.4 The probability of death above 105

In the longevity database, the yearly probability of death stays between 0.35 and 0.55 from age 105 to 113, with a mean of 0.48 (Figure 5). Only at 114, where 52 people are left, does it rise clearly, to 0.73.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="figures/idl-hazard-dark.png">
  <img alt="Yearly probability of death by completed age from 105 to 114, with 95% intervals: 0.46, 0.46, 0.43, 0.43, 0.35, 0.53, 0.55, 0.55, 0.53 and 0.73." src="figures/idl-hazard.png">
</picture>

**Figure 5.** Share of the people alive at each age from 105 to 114 who die before their next birthday, with 95% intervals, from the 18,959 deaths at 105 or older in the International Database on Longevity [5].

## 4. Discussion

The article reads the data of 64,637 Danes [4] as showing a minimum telomere length of about 2,500 base pairs that is the same at every age. The Calabria data show the upper end of the range coming down with age, and the article cites longitudinal evidence that each person's telomeres shorten in the long run [3]. A range with a fixed floor and a falling ceiling closes at some age, and beyond it no one could be alive. This is the "tunnel of life" of the article's title, and the reason we argue that lifespan is limited even though the probability of death above 105 looks flat.

The argument has clear limits. The telomere data come from one study in one region, and almost everyone was measured only once, so the narrowing across ages mixes ageing with selection, and a third of the people measured twice had a longer telomere the second time, so these data do not settle how a single person's telomeres change. The minimum length comes from a different study that measures length in base pairs rather than as a T/S ratio, so the two bounds cannot be drawn on the same scale, and no maximum age is actually estimated.

## Reproducing the results

The study data cannot be redistributed, so a fresh clone runs on synthetic files with the same columns; [data/README.md](data/README.md) explains where each data set comes from and how to get access.

```sh
git clone https://github.com/lorenzocaputi/telomere-longevity.git
cd telomere-longevity
Rscript -e 'install.packages(c("ggplot2", "quantreg", "ragg", "readxl", "survival", "systemfonts", "testthat"), repos = "https://cloud.r-project.org")'
make check
LTL_DATA_DIR=/path/to/data make reproduce
```

`make check` runs the tests and the whole analysis on the synthetic files. With the real data, `make reproduce` redraws the figures, writes the summaries in `results/`, and checks the 15 numbers reported in the article. `renv.lock` records the package versions used for the figures.

## References

1. H. Rootzén and D. Zholud. Human life is unlimited – but short. *Extremes* 20, 713–728, 2017. https://doi.org/10.1007/s10687-017-0305-5
2. P. Crocco, F. De Rango, S. Dato, G. Rose and G. Passarino. Telomere length as a function of age at population level parallels human survival curves. *Aging* 13(1), 204–218, 2021. https://doi.org/10.18632/aging.202498
3. S. Pavanello et al. Longer leukocytes telomere length predicts a significant survival advantage in the elderly TRELONG cohort, with short physical performance battery score and years of education as main determinants for telomere elongation. *Journal of Clinical Medicine* 10(16), 3700, 2021. https://doi.org/10.3390/jcm10163700
4. L. Rode, B. G. Nordestgaard and S. E. Bojesen. Peripheral blood leukocyte telomere length and mortality among 64,637 individuals from the general population. *Journal of the National Cancer Institute* 107(6), djv074, 2015. https://doi.org/10.1093/jnci/djv074
5. International Database on Longevity, French Institute for Demographic Studies (Ined), extract of April 2024. https://www.supercentenarians.org
6. E. L. Kaplan and P. Meier. Nonparametric estimation from incomplete observations. *Journal of the American Statistical Association* 53(282), 457–481, 1958.
7. N. Mantel. Evaluation of survival data and two new rank order statistics arising in its consideration. *Cancer Chemotherapy Reports* 50(3), 163–170, 1966.
8. R. Koenker and G. Bassett. Regression quantiles. *Econometrica* 46(1), 33–50, 1978.
9. W. S. Cleveland. Robust locally weighted regression and smoothing scatterplots. *Journal of the American Statistical Association* 74(368), 829–836, 1979.
