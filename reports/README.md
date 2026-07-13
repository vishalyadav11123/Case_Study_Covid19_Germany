# Reports

This folder contains the main academic reports for the Germany COVID-19 forecasting case study.

## 01 — Classical Time-Series Forecasting

**File:** `01_classical_time_series_report.pdf`

Main methods:

- baseline autoregressive models;
- ARX models with external predictors;
- annual seasonal-lag models; and
- 30-day rolling-origin forecasting.

The report studies both daily cases and deaths.

## 02 — Machine-Learning Forecasting

**File:** `02_machine_learning_report.pdf`

Main methods:

- regression trees;
- random forests;
- lagged-case predictors;
- lagged calendar, temperature, and age-group predictors;
- validation-based tuning; and
- one-step-ahead expanding-window forecasts.

## 03 — Final Model Comparison

The final report is currently being completed and will be added as:

```text
03_final_model_comparison_report.pdf
```

## Comparison Warning

The reports use different forecast horizons and evaluation designs. Their RMSFE values should therefore not be interpreted as directly comparable without considering the methodological differences.

## Data-Snapshot Note

The Robert Koch Institute source can be revised retrospectively. Small differences in total cases and deaths across reports reflect the source snapshot available when each analysis was completed.
