# Data

Only `synthetic/` is committed. None of the real inputs may be redistributed, so `make figures` and `make reproduce` need you to place them yourself in `data/` (or in the folder named by `LTL_DATA_DIR`). Each file can be `.xlsx` or `.csv` (comma- or semicolon-separated).

| File | Contents | Source | In this repo |
|---|---|---|---|
| `crocco2021_ltl` | 516 people aged 65 to 106: telomere length as a T/S ratio, age, sex, vital status at the end of follow-up, months of follow-up | Crocco et al. (2021), University of Calabria | No: covered by a confidentiality agreement (below) |
| `crocco2021_followup` | 36 people whose telomeres were measured twice, about seven years apart | same study | No: same agreement |
| `idl_deaths_105plus` | International Database on Longevity, deaths at 105 or older, all countries (18,959 records, downloaded April 2024) | Ined | No: the terms of use forbid passing the data on |

The readers in `R/data.R` check for these columns:

- `crocco2021_ltl`: `ID_cod`, `Age`, `Sex (1=male, 2=female)`, `TL`, `event (0=alive, 1=dead)`, `months`
- `crocco2021_followup`: `ID_cod`, `Age_at_baseline`, `Age`, `LTL1`, `LTL2`, `event (0=alive, 1=dead)`
- `idl_deaths_105plus`: `AGEYEARS`, `DEATH_YEAR`, `VALIDATION` (the IDL export has more; they are ignored)

`synthetic/` holds files with exactly these layouts, written by `analysis/make_synthetic.R` from simple made-up models. `make check` runs everything on them; their figures and numbers mean nothing.

## Telomere data: confidentiality agreement

The two `crocco2021_*` tables come from the study behind Crocco P, De Rango F, Dato S, Rose G, Passarino G (2021), "Telomere length as a function of age at population level parallels human survival curves", *Aging* 13(1), 204–218, https://doi.org/10.18632/aging.202498. The three authors of the article signed a confidentiality agreement with the Department of Biology, Ecology and Earth Sciences of the University of Calabria in 2024. Under it the data stay the property of the University of Calabria and may not be published or presented without the consent of G. Passarino, G. Rose and P. Crocco.

So in this repository:

- the files themselves are never committed (`.gitignore` blocks everything in `data/` except this README and `synthetic/`);
- committed figures and `results/*.csv` contain summaries only: Kaplan–Meier curves, a LOESS curve, density curves, group means and percentiles of 5-year age groups (ages 95 and over pooled, so every group has at least 20 people). No figure shows an individual subject;
- `LTL_SHOW_POINTS=1 make figures` also draws every subject, for local inspection, into `figures/local/`, which is git-ignored.

To rerun the analysis, ask the Calabria group (corresponding author of Crocco et al. 2021) for access.

## International Database on Longevity (IDL)

Hosted by the French Institute for Demographic Studies (Ined) at https://www.supercentenarians.org. Register as a user, accept the terms of use, and download the deaths at age 105+ for all countries. The terms ask users to credit the database in publications, not to share the data with third parties, and not to try to identify individuals. Suggested citation: International Database on Longevity (2024). French Institute for Demographic Studies (Ined) (host). Extract from https://www.supercentenarians.org (April 2024).

`results/idl_hazard.csv` and `figures/idl-hazard.png` contain only counts and death probabilities per year of age.

## Files from the same project that the article does not use

These are not needed by any script here and are not committed.

- **Telomere length and type 2 diabetes** (1,185 people, 568 of them with type 2 diabetes, follow-up up to 16.8 years). It appears to be the cohort of Bonfigli et al. (2016), reference [5] of the article. No public release or licence for redistribution was found.
- **ISTAT semi-supercentenarians**: Italians aged 105+ on 1 January and deaths at 105+, by region, sex and year of birth (1896–1917), years 2009–2022, exported from ISTAT's data warehouse. ISTAT publishes its data under CC BY 4.0, so this one could be shared, but nothing here uses it.
- **Oldest living people**: a 25-row list (name, birth date, age, country) as of April 2024, apparently copied from Wikipedia's "List of the oldest living people". Not used.
