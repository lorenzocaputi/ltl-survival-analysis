# Statistical Analysis of Human Longevity and Telomere Length

This repository contains statistical analyses examining human longevity patterns, telomere length as a biomarker for aging, and mortality dynamics in extreme age populations.

## Research Overview

This project investigates several key aspects of human longevity:

- **Telomere Length Analysis**: Examination of leukocyte telomere length (LTL) as a predictor of mortality and its relationship with age and diabetes
- **Supercentenarian Demographics**: Analysis of mortality patterns in populations aged 105+ years using Italian (ISTAT) and French (IDL) demographic data
- **Survival Analysis**: Application of Kaplan-Meier estimation and hazard modeling to extreme age mortality
- **Bayesian Modeling**: Implementation of Gompertz-Makeham and exponential models for mortality prediction

## Data Sources

### Primary Datasets

- **LTL-diabetes-dataset.xlsx**: Longitudinal study of 1,184 subjects examining telomere length, diabetes status, and mortality outcomes over 16.8 years of follow-up
- **ISTAT supercentenarians.csv**: Italian National Institute of Statistics data on individuals aged 105+
- **idl_complete_death_105.xlsx**: International Database on Longevity mortality records for French population aged 105+
- **alive-supercentenarians.csv**: Records of living supercentenarians for demographic analysis

### Key Variables

**Telomere Study Variables:**
- Death indicator (binary outcome)
- Follow-up time (days)
- Type 2 diabetes mellitus status
- Sex and age demographics
- Disease duration and severity
- Complication count
- Leukocyte telomere length (LTL)

## Methodology

### Statistical Approaches

1. **Survival Analysis**: Kaplan-Meier survival curves and Cox proportional hazards modeling
2. **Bayesian Inference**: Prior specification and posterior estimation for mortality parameters
3. **Demographic Analysis**: Age-specific mortality rates and cohort effects
4. **Correlation Analysis**: Relationship between telomere length and chronological age

### Key Findings

- Telomere length shows significant association with mortality risk in elderly populations
- Diabetes status modifies the relationship between telomeres and survival
- Mortality patterns in supercentenarians follow exponential rather than Gompertz trajectories
- French and Italian populations show similar extreme-age mortality characteristics

## Repository Structure

```
.
├── article.pdf                    # Main research publication
├── data/                          # Raw datasets
│   ├── LTL-diabetes-dataset.xlsx
│   ├── ISTAT supercentenarians.csv
│   ├── idl_complete_death_105.xlsx
│   ├── idl_fra_death_105.csv
│   └── alive-supercentenarians.csv
├── R scripts/                     # Analysis code
│   ├── longevity.R               # Main longevity analysis
│   ├── telomeres-simulation.R    # Telomere modeling
│   ├── exp-vs-gp.R              # Model comparison
│   ├── IDL-test.R               # French data analysis
│   └── datafo.R                 # Data preprocessing
├── R scripts/useful plots/       # Generated visualizations
│   ├── KM survival.png          # Kaplan-Meier curves
│   ├── KM hazard.png           # Hazard functions
│   ├── age at death.png        # Mortality distributions
│   └── ltl vs age/             # Telomere-age relationships
└── readings/                     # Reference literature
```

## Key Visualizations

The analysis produces several important visualizations:

- **Kaplan-Meier Survival Curves**: Showing survival probabilities by diabetes status and telomere length quartiles
- **Hazard Functions**: Demonstrating mortality risk patterns across age groups
- **Telomere-Age Correlations**: Scatter plots showing LTL decline with age, stratified by diabetes status
- **Demographic Trends**: Birth cohort effects and temporal mortality patterns

## Technical Requirements

**R Environment:**
- R version 4.0+
- Required packages: survival, ggplot2, dplyr, readxl, bayesplot

**Data Processing:**
- Excel file handling for demographic datasets
- CSV parsing for mortality records
- Missing data imputation methods

## Research Applications

This work contributes to several fields:

- **Gerontology**: Understanding biological aging mechanisms
- **Epidemiology**: Population-level mortality prediction
- **Biomarker Research**: Validating telomeres as aging indicators
- **Public Health**: Informing longevity interventions and healthcare planning

## Statistical Models

### Mortality Models
- **Gompertz Model**: μ(x) = α·exp(β·x)
- **Makeham Model**: μ(x) = λ + α·exp(β·x)
- **Exponential Model**: μ(x) = λ (for extreme ages)

### Survival Analysis
- Cox proportional hazards regression
- Kaplan-Meier non-parametric estimation
- Log-rank tests for group comparisons

## Limitations and Considerations

- Sample size constraints for extreme age populations
- Potential survivor bias in supercentenarian cohorts
- Measurement error in telomere length assays
- Cohort effects and temporal confounding

## Ethics and Data Usage

All demographic data used in this analysis comes from publicly available sources or has been appropriately anonymized. The research follows standard practices for mortality and aging studies.

## References

See `readings/` directory for comprehensive literature review including seminal works on:
- Telomere biology and aging (Nature publications)
- Bayesian demographic forecasting
- Human mortality beyond age 110
- Survival analysis methodologies

## Contact and Collaboration

This project represents ongoing research in statistical demography and biogerontology. For questions about methodology or data access, please refer to the original publications listed in the references.
