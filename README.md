# Germany COVID-19 Forecasting

## From classical time-series models to machine-learning forecasts

A three-stage academic case study on forecasting daily reported COVID-19 cases and deaths in Germany. The project progresses from interpretable autoregressive models to nonlinear tree-based methods and ends with a common one-step-ahead comparison supported by Diebold-Mariano tests.

<p align="center">
  <img src="assets/figures/10_final_overall_rmsfe_ranking.png" width="850" alt="Final RMSFE ranking of COVID-19 forecasting models">
</p>

## Executive Summary

This project studies how much short-term forecasting accuracy can be obtained from:

- recent reported case and death counts;
- annual seasonal information;
- temperature, weekday, and age-group variables;
- static versus continuously updated models; and
- nonlinear regression trees and random forests.

The analysis uses daily Germany-level observations from **1 April 2020 to 31 March 2026**. The original Robert Koch Institute records were aggregated to one national observation per calendar day and combined with an Open-Meteo temperature proxy based on seven German cities.

### Final result

The final common one-step-ahead comparison evaluated **14 forecasting specifications across 437 test days**.

The strongest model was:

> **Random Forest using the ten most recent case lags**  
> RMSFE: **177.406**  
> MAE: **75.651**

It improved RMSFE by approximately:

- **18.7%** compared with the expanding AR(7) benchmark;
- **13.9%** compared with the best expanding linear model.

The Diebold-Mariano tests showed that the lag-only random forest had significantly lower squared forecast loss than:

- the expanding AR(7) benchmark (`p = 0.009`);
- the expanding linear model with all covariates (`p = 0.038`).

The difference between the two random forests was not statistically significant (`p = 0.435`), making the smaller lag-only predictor set especially attractive.

---

## Project Progression

| Stage | Main question | Forecast design | Main result |
|---|---|---|---|
| **1. Classical time series** | Do external predictors or annual seasonality improve AR forecasts? | 59 rolling-origin windows, 30-day horizon, cases and deaths | Annual seasonal AR lags performed best |
| **2. Machine learning** | Can trees and forests improve one-step case forecasts? | Chronological train-validation-test split and expanding-window test forecasts | Lag-only random forest achieved RMSFE 177.740 |
| **3. Final comparison** | Do updating, covariates, and machine learning improve a common benchmark? | 14 models, 437 one-step-ahead test forecasts, DM tests | Lag-only random forest ranked first at RMSFE 177.406 |

The error values from Stage 1 should not be compared directly with Stages 2 and 3 because Stage 1 evaluates **30-day forecast windows**, while the later studies evaluate **one-day-ahead forecasts**.

---

## Data and Feature Engineering

### Data sources

- **Robert Koch Institute:** detailed SARS-CoV-2 infection records for Germany
- **Open-Meteo Historical Weather API:** daily mean temperatures for Berlin, Hamburg, Munich, Cologne, Frankfurt, Leipzig, and Stuttgart

### Analysis period

```text
1 April 2020 - 31 March 2026
```

### Core dataset

- **2,191 calendar days**
- no missing dates
- no negative case or death values
- log transformations: `log(1 + cases)` and `log(1 + deaths)`

### Final supervised-learning dataset

- **2,181 usable days** after creating ten lags
- **10 lagged case predictors**
- **70 lagged covariate predictors**
- **80 predictors** in the full feature set

Covariates include:

- lagged Germany-level temperature;
- lagged Monday/start-of-week indicators;
- lagged daily shares for age groups 5-14, 15-34, 35-59, 60-79, and 80+.

All predictors are lagged so that each forecast uses only information available before the predicted day.

<p align="center">
  <img src="assets/figures/08_final_train_validation_test_split.png" width="800" alt="Chronological train validation and test split">
</p>

---

# Stage 1 - Classical Time-Series Forecasting

## Objective

The first study evaluates whether a baseline autoregressive model can be improved by:

1. adding temperature, weekday, and age-share predictors;
2. adding an annual seasonal lag structure.

The study forecasts both daily cases and daily deaths.

## Models

### Model 1 - Autoregressive benchmark

The target is predicted from its own recent values.

Selected orders:

- cases: AR(35)
- deaths: AR(29)

### Model 2 - ARX

The autoregressive model is extended with:

- one-day-lagged temperature;
- one-day-lagged age-group shares;
- weekday indicators.

Selected order:

- ARX(28) for cases and deaths

### Model 3 - Seasonal autoregressive lag model

The model combines:

- 21 short-run lags;
- an annual lag at 365 days;
- surrounding annual interaction lags.

This structure allows the forecast to use both recent momentum and behaviour around the same date in the previous year.

## Forecast evaluation

- initial training share: 80%
- test share: 20%
- 30-day forecast horizon
- origin moved forward every seven days
- **59 rolling-origin windows**
- primary metric: RMSFE

<p align="center">
  <img src="assets/figures/01_classical_log_transformed_series.png" width="850" alt="Log transformed COVID-19 cases and deaths">
</p>

The log transformation reduces the dominance of the very large pandemic waves. ACF and PACF diagnostics show strong persistence and weekly structure, while long-lag diagnostics support the use of annual information.

<p align="center">
  <img src="assets/figures/02_classical_acf_pacf.png" width="850" alt="ACF and PACF diagnostics">
</p>

## Stage 1 results

| Target | Model | Average 30-day RMSFE | Improvement over AR |
|---|---|---:|---:|
| Cases | **Seasonal AR lags** | **206.019** | **22.5%** |
| Cases | ARX | 232.378 | 12.6% |
| Cases | AR baseline | 265.976 | - |
| Deaths | **Seasonal AR lags** | **3.854** | **18.2%** |
| Deaths | ARX | 4.369 | 7.3% |
| Deaths | AR baseline | 4.712 | - |

Annual seasonal information was more useful than the selected external predictors for the 30-day forecasting task.

<p align="center">
  <img src="assets/figures/03_classical_rolling_origin_rmsfe.png" width="850" alt="Rolling origin RMSFE for classical models">
</p>

Forecast difficulty changed substantially over time. Errors remained small in calmer periods and increased sharply around volatile movements in late 2025 and early 2026.

<p align="center">
  <img src="assets/figures/04_classical_rolling_forecasts.png" width="900" alt="Rolling origin forecasts from classical models">
</p>

### Stage 1 conclusion

For medium short-term forecasting over 30-day windows, a simple linear model with annual lag structure outperformed both the nonseasonal AR benchmark and the ARX model.

[Read the full classical time-series report](reports/01_classical_time_series_report.pdf)

---

# Stage 2 - Machine-Learning Forecasting

## Objective

The second study reformulates case forecasting as a supervised-learning problem and compares:

- regression trees;
- random forests;
- case lags only;
- case lags plus 70 lagged covariates.

## Chronological design

| Sample | Days | Period |
|---|---:|---|
| Training | 1,395 | 11 Apr 2020 - 4 Feb 2024 |
| Validation | 349 | 5 Feb 2024 - 18 Jan 2025 |
| Test | 437 | 19 Jan 2025 - 31 Mar 2026 |

The validation set is used for hyperparameter tuning. The test set remains untouched until the final expanding-window evaluation.

## Models and tuning

### Regression trees

Tuned parameters:

- complexity parameter;
- maximum depth;
- minimum split size.

### Random forests

Tuned parameters:

- `mtry`;
- minimum node size;
- sample fraction;
- 300 trees.

## Stage 2 results

| Rank | Model | Predictor set | RMSFE | MAE |
|---:|---|---|---:|---:|
| 1 | **Random Forest** | **Case lags only** | **177.740** | **75.755** |
| 2 | Random Forest | Case lags + covariates | 181.954 | 77.868 |
| 3 | Regression Tree | Case lags only | 209.285 | 100.824 |
| 4 | Regression Tree | Case lags + covariates | 220.943 | 109.750 |

Averaging many trees produced more stable forecasts than relying on one regression tree.

<p align="center">
  <img src="assets/figures/05_ml_one_step_forecasts.png" width="900" alt="One-step-ahead machine-learning forecasts">
</p>

<p align="center">
  <img src="assets/figures/06_ml_test_rmsfe_comparison.png" width="760" alt="Machine-learning RMSFE comparison">
</p>

## Variable importance

Permutation importance showed one dominant predictor:

> `log_cases_lag_7`

The reported number of cases exactly one week earlier carried the strongest forecasting signal by a wide margin. This confirms that the administrative reporting process contains a strong weekly rhythm.

<p align="center">
  <img src="assets/figures/07_ml_permutation_importance.png" width="900" alt="Permutation variable importance">
</p>

The random forest also used:

- lag 6;
- lag 1;
- selected age-share lags;
- the lagged start-of-week indicator.

However, these variables contributed much less than lag 7.

### Stage 2 conclusion

For one-step-ahead prediction, the compact lag-only random forest performed better than the larger covariate model. More predictors did not automatically improve accuracy.

[Read the full machine-learning report](reports/02_machine_learning_report.pdf)

---

# Stage 3 - Final Unified Forecast Comparison

## Objective

The final study places static linear models, expanding linear models, regression trees, and random forests on:

- the same feature dataset;
- the same 437-day test period;
- the same one-day forecast horizon;
- the same back transformation;
- the same accuracy measures.

It evaluates **14 forecasts**.

## Static versus expanding estimation

A static model is estimated once and kept unchanged throughout the test period.

An expanding model is re-estimated before every forecast using all observations available up to that point.

All five linear specifications improved when updated:

| Model | Static RMSFE | Expanding RMSFE |
|---|---:|---:|
| AR(7) | 224.175 | **218.189** |
| All covariates | 221.876 | **206.086** |
| Start of week | 222.178 | **208.910** |
| Temperature | 223.815 | **217.769** |
| Age shares | 227.582 | **217.643** |

The largest improvement occurred for the model containing all covariates.

<p align="center">
  <img src="assets/figures/09_final_static_vs_expanding_ar.png" width="800" alt="Static versus expanding AR forecasts">
</p>

## Final ranking

| Rank | Model | RMSFE | MAE |
|---:|---|---:|---:|
| 1 | **Random Forest, case lags** | **177.406** | **75.651** |
| 2 | Random Forest, all predictors | 182.644 | 78.002 |
| 3 | Linear expanding, all covariates | 206.086 | 103.132 |
| 4 | Linear expanding, start of week | 208.910 | 98.198 |
| 5 | Regression Tree, case lags | 209.277 | 100.813 |
| 6 | Linear expanding, age shares | 217.643 | 112.529 |
| 7 | Linear expanding, temperature | 217.769 | 103.690 |
| 8 | AR(7) expanding | 218.189 | 104.352 |

The full 14-model ranking is available at:

[results/tables/final_model_ranking.csv](results/tables/final_model_ranking.csv)

<p align="center">
  <img src="assets/figures/10_final_overall_rmsfe_ranking.png" width="850" alt="RMSFE ranking of all final forecasts">
</p>

## Diebold-Mariano tests

The numerical ranking was supported with pairwise tests of squared forecast loss.

### Main significant comparisons

| Comparison | p-value | Interpretation |
|---|---:|---|
| Expanding AR(7) vs lag-only Random Forest | **0.009** | Random Forest significantly better |
| Expanding AR(7) vs full Random Forest | **0.008** | Random Forest significantly better |
| Expanding all-covariate linear vs lag-only Random Forest | **0.038** | Random Forest significantly better |
| Case-lag tree vs full-predictor tree | **0.026** | Smaller tree significantly better |
| Full-predictor tree vs full Random Forest | **0.006** | Random Forest significantly better |
| Static AR(7) vs expanding AR(7) | **0.010** | Updating significantly better |
| Static all-covariate linear vs expanding version | **0.025** | Updating significantly better |

The two random forests were not significantly different (`p = 0.435`). Therefore, the lag-only random forest offers the strongest combination of accuracy and simplicity.

<p align="center">
  <img src="assets/figures/12_final_diebold_mariano_matrix.png" width="780" alt="Diebold Mariano test matrix">
</p>

## Forecast-error behaviour

All models had positive mean forecast errors, where error was defined as:

```text
actual cases - forecast cases
```

This indicates average underprediction, especially during the winter increase when cases rose more quickly than lag-based models could adapt.

<p align="center">
  <img src="assets/figures/11_final_forecast_errors.png" width="900" alt="Forecast errors across final models">
</p>

The leading random forests tracked the overall test-period movement well, but residual diagnostics still show heavy tails and larger errors during abrupt changes.

<p align="center">
  <img src="assets/figures/13_final_leading_model_diagnostics.png" width="900" alt="Diagnostics for leading random forest forecasts">
</p>

[Read the final model-comparison report](reports/03_final_model_comparison_report.pdf)

---

# Main Findings

## 1. Recent case history is the strongest short-horizon signal

Across the machine-learning studies, lagged case counts carried most of the useful information. Lag 7 was especially important because reporting follows a strong weekly cycle.

## 2. Annual seasonality helps at the 30-day horizon

In Stage 1, the seasonal AR lag model was best for both cases and deaths. Information from approximately one year earlier improved the longer 30-day forecasting exercise.

## 3. Updating models improves linear forecasts

Every linear model achieved a lower RMSFE under expanding estimation. The improvement was statistically significant for the central AR(7) and all-covariate specifications.

## 4. Covariates help linear models more than tree models

The combined covariates produced the strongest linear forecast. In contrast, both regression trees and random forests performed better with case lags alone.

## 5. Ensemble averaging matters

The random forests clearly outperformed individual regression trees. Their advantage came from averaging 300 varied trees, which reduced sensitivity to individual splits.

## 6. More complexity is not always better

The best final model used only ten case lags. It outperformed larger models containing 80 predictors.

---

# Why the Reports Contain Slightly Different Case Totals

The Robert Koch Institute dataset is revised retrospectively as records are corrected, consolidated, or added.

The reports preserve the source snapshots used at the time of each academic submission:

| Report | Recorded total |
|---|---:|
| Classical time-series report | 39,118,400 cases and 186,894 deaths |
| Machine-learning report | 39,124,676 cases |
| Final comparison report | 39,124,678 cases |

These small differences reflect source revisions, not changes to the fixed study period or an error in the forecasting methodology.

---

# Technical Stack

## Data and analysis

- R
- tidyverse
- lubridate
- janitor
- jsonlite

## Forecasting

- forecast
- autoregressive regression
- ARX models
- manual seasonal autoregressive lags
- rolling-origin evaluation
- expanding-window forecasting
- Diebold-Mariano tests

## Machine learning

- rpart
- rpart.plot
- ranger
- regression trees
- random forests
- grid-search tuning
- permutation variable importance

## Reporting

- R Markdown
- knitr
- LaTeX
- ggplot2

---

# Repository Structure

```text
germany-covid19-forecasting/
├── README.md
├── analysis/
│   ├── 01_classical_time_series_forecasting.Rmd
│   ├── 02_machine_learning_forecasting.Rmd
│   └── 03_forecast_model_comparison.Rmd
├── assets/
│   └── figures/
│       ├── 01_classical_log_transformed_series.png
│       ├── 02_classical_acf_pacf.png
│       ├── 03_classical_rolling_origin_rmsfe.png
│       ├── 04_classical_rolling_forecasts.png
│       ├── 05_ml_one_step_forecasts.png
│       ├── 06_ml_test_rmsfe_comparison.png
│       ├── 07_ml_permutation_importance.png
│       ├── 08_final_train_validation_test_split.png
│       ├── 09_final_static_vs_expanding_ar.png
│       ├── 10_final_overall_rmsfe_ranking.png
│       ├── 11_final_forecast_errors.png
│       ├── 12_final_diebold_mariano_matrix.png
│       └── 13_final_leading_model_diagnostics.png
├── data/
│   └── README.md
├── presentation/
│   └── germany_covid19_forecasting_presentation.pdf
├── reports/
│   ├── 01_classical_time_series_report.pdf
│   ├── 02_machine_learning_report.pdf
│   ├── 03_final_model_comparison_report.pdf
│   └── README.md
├── results/
│   └── tables/
│       ├── stage1_classical_rolling_origin_results.csv
│       ├── stage2_machine_learning_results.csv
│       ├── final_model_ranking.csv
│       └── key_diebold_mariano_tests.csv
└── scripts/
    └── 01_prepare_data.R
```

---

# Reports and Analysis Files

## Stage 1

- [Classical time-series report](reports/01_classical_time_series_report.pdf)
- [Classical R Markdown analysis](analysis/01_classical_time_series_forecasting.Rmd)

## Stage 2

- [Machine-learning report](reports/02_machine_learning_report.pdf)
- [Machine-learning R Markdown analysis](analysis/02_machine_learning_forecasting.Rmd)

## Stage 3

- [Final model-comparison report](reports/03_final_model_comparison_report.pdf)
- [Final comparison R Markdown analysis](analysis/03_forecast_model_comparison.Rmd)

## Presentation

- [Project presentation](presentation/germany_covid19_forecasting_presentation.pdf)

---

# Interpretation and Limitations

- The models forecast **reported administrative case counts**, not true infection prevalence.
- Testing, processing, and reporting behaviour influence the target series.
- The analysis is predictive, not causal.
- External-variable coefficients should not be interpreted as causal effects.
- Sudden variants, policy interventions, and reporting changes are difficult to anticipate from historical lags.
- Performance may change for longer horizons, regional data, or future reporting regimes.
- The final ranking applies specifically to the common 437-day one-step-ahead test period.

---

# Potential Extensions

- Gradient boosting and XGBoost
- Regularised regression
- Regime-switching models
- Regional forecasts by federal state
- Multi-step forecasts
- Probabilistic prediction intervals
- Time-varying ensemble weights
- Forecast reconciliation from regional to national totals
- Evaluation under structural breaks

---

# Team Project Attribution

The original studies were completed as team projects for the **Case Studies II** course in the MSc Data Science programme at TU Dortmund University.

Contributors across the three stages included:

- Vishal Yadav
- Tobias Rumpe
- Paritosh Sharma
- Huong Vo

The original reports retain the appropriate stage-specific attribution. This public portfolio repository was reorganised, documented, and prepared for GitHub by **Vishal Yadav**.

---

# Author

**Vishal Yadav**  
MSc Data Science, TU Dortmund University

[LinkedIn](https://www.linkedin.com/in/vishal-yadav-51905b201/) ·
[GitHub](https://github.com/vishalyadav11123)
