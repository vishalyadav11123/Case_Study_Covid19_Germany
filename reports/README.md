# Academic Reports

## 01 - Classical Time-Series Forecasting

**File:** `01_classical_time_series_report.pdf`

Forecasts daily cases and deaths using:

- autoregressive models;
- ARX models with temperature, weekday, and age-group predictors;
- annual seasonal autoregressive lags;
- 59 rolling-origin windows with a 30-day horizon.

The annual seasonal-lag model performed best for both targets.

## 02 - Machine-Learning Forecasting

**File:** `02_machine_learning_report.pdf`

Compares:

- regression trees;
- random forests;
- lagged cases only;
- lagged cases plus lagged covariates.

The lag-only random forest achieved the lowest test RMSFE.

## 03 - Final Model Comparison and Diebold-Mariano Tests

**File:** `03_final_model_comparison_report.pdf`

Places 14 one-step-ahead forecasts on a common 437-day test period and evaluates:

- static versus expanding estimation;
- linear models with individual and combined covariates;
- regression trees;
- random forests;
- pairwise Diebold-Mariano tests.

The lag-only random forest ranked first, while expanding estimation significantly improved the central linear benchmarks.

## Important Comparison Note

The first report uses 30-day rolling forecast windows for cases and deaths. The second and third reports use one-step-ahead forecasts for cases. RMSFE values should only be compared within a common evaluation design.
