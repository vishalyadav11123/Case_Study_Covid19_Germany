# Germany COVID-19 Forecasting

A multi-stage academic case study on forecasting daily reported COVID-19 cases and deaths in Germany using classical time-series methods and machine-learning models.

The project covers national daily data from **1 April 2020 to 31 March 2026** and compares how autoregressive structure, external predictors, annual seasonality, regression trees, and random forests contribute to short-term forecast accuracy.

## Project at a Glance

- **Domain:** Public-health forecasting
- **Geography:** Germany
- **Period:** April 2020 to March 2026
- **Frequency:** Daily
- **Main targets:** Reported COVID-19 cases and deaths
- **Methods:** AR, ARX, seasonal autoregressive lags, regression trees, random forests
- **Evaluation:** Chronological holdouts, rolling-origin forecasts, expanding-window forecasts
- **Primary tools:** R, tidyverse, forecast, ranger, rpart, ggplot2, R Markdown, LaTeX

## Study Structure

This repository presents the case study in three connected stages.

### 1. Classical Time-Series Forecasting

The first study compares:

- a baseline autoregressive model;
- an ARX model with temperature, weekday, and age-group predictors; and
- a seasonal autoregressive specification with annual lag information.

The original stage-1 report evaluates 30-day forecasts over **59 rolling-origin windows**.

**Main finding:** the annual seasonal-lag model delivered the lowest reported forecast error for both cases and deaths in the stage-1 comparison.

[View the classical time-series report](reports/01_classical_time_series_report.pdf)

[View the corresponding R Markdown analysis](analysis/01_classical_time_series_forecasting.Rmd)

### 2. Machine-Learning Forecasting

The second study reformulates daily case forecasting as a supervised-learning problem and compares:

- regression trees using lagged cases;
- regression trees using lagged cases and covariates;
- random forests using lagged cases; and
- random forests using lagged cases and covariates.

The final evaluation uses one-step-ahead expanding-window forecasts over a chronological test period.

**Main finding:** the random forest using lagged cases only achieved the best reported test RMSFE of **177.740**. The seventh lag was the dominant predictor, highlighting the strong weekly reporting pattern in German case data.

[View the machine-learning report](reports/02_machine_learning_report.pdf)

[View the corresponding R Markdown analysis](analysis/02_machine_learning_forecasting.Rmd)

### 3. Final Model Comparison

The third study brings the forecasting approaches together in a final comparison.

The final report is currently being completed and will be added as:

```text
reports/03_final_model_comparison_report.pdf
```

The supporting analysis is already organised under:

[View the final-comparison analysis](analysis/03_forecast_model_comparison.Rmd)

## Presentation

[View the project presentation as PDF](presentation/germany_covid19_forecasting_presentation.pdf)

[Download the original PowerPoint presentation](presentation/germany_covid19_forecasting_presentation.pptx)

## Data

The main epidemiological source is the Robert Koch Institute dataset on SARS-CoV-2 infections in Germany. Temperature information was obtained from the Open-Meteo historical weather API and aggregated across seven German cities.

The original reports preserve the source snapshots used when each study was completed. Because the RKI dataset can be revised retrospectively, downloading the source at a later date may produce small differences in total cases and deaths.

### Snapshot transparency

The project records three closely related source states for the same fixed analysis period:

- **Classical report:** 39,118,400 cases and 186,894 deaths
- **Machine-learning report:** 39,124,676 cases
- **Later portfolio snapshot:** 39,124,677 cases and 186,987 deaths

These differences are small and reflect retrospective source corrections rather than changes to the forecasting methodology. The original academic results are preserved as submitted.

## Repository Structure

```text
germany-covid19-forecasting/
├── analysis/
│   ├── 01_classical_time_series_forecasting.Rmd
│   ├── 02_machine_learning_forecasting.Rmd
│   └── 03_forecast_model_comparison.Rmd
├── assets/
│   ├── classical_forecasting/
│   ├── machine_learning/
│   └── final_comparison/
├── data/
│   ├── processed/
│   ├── raw/
│   └── README.md
├── docs/
├── presentation/
│   ├── germany_covid19_forecasting_presentation.pdf
│   └── germany_covid19_forecasting_presentation.pptx
├── reports/
│   ├── 01_classical_time_series_report.pdf
│   ├── 02_machine_learning_report.pdf
│   └── README.md
├── results/
│   ├── figures/
│   └── tables/
├── scripts/
│   └── 01_prepare_data.R
├── .gitignore
└── README.md
```

## Key Skills Demonstrated

- Time-series data preparation
- Chronological train-validation-test design
- Rolling-origin forecast evaluation
- Expanding-window one-step-ahead forecasting
- Autoregressive and ARX modelling
- Annual seasonal-lag modelling
- Regression trees and random forests
- Hyperparameter tuning
- RMSFE and MAE evaluation
- Permutation variable importance
- Public-health data interpretation
- R Markdown and LaTeX reporting
- Research communication and presentation design

## Important Interpretation Notes

- The models forecast **reported administrative counts**, not the true biological spread of the virus.
- Reporting behaviour creates strong weekday and weekly-lag patterns.
- Forecast errors increase during sudden structural changes and volatile periods.
- Results from different project stages should not be compared directly without considering their different forecast horizons and evaluation designs.
- The reports retain the results from the source snapshots used at the time of the academic submissions.

## Team Project Attribution

The original forecasting studies were completed as team projects for the **Case Studies II** course in the MSc Data Science programme at TU Dortmund University.

The original reports retain the appropriate group-member attribution. This public portfolio repository was organised, cleaned, documented, and prepared for GitHub by **Vishal Yadav**.

## Current Status

- [x] Classical time-series study
- [x] Machine-learning forecasting study
- [x] Project presentation
- [x] GitHub project organisation
- [ ] Final combined comparison report

## Author

**Vishal Yadav**  
MSc Data Science, TU Dortmund University

[LinkedIn](https://www.linkedin.com/in/vishal-yadav-51905b201/) · [GitHub](https://github.com/vishalyadav11123)
