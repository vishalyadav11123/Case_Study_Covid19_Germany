# Data

The project uses daily Germany-level COVID-19 data derived from the Robert Koch Institute SARS-CoV-2 dataset and historical temperature data from Open-Meteo.

## Public Repository Policy

The large raw RKI source file is not stored in the repository.

The optional script:

```text
scripts/01_prepare_data.R
```

downloads a later source snapshot and creates a compact Germany-level daily dataset for portfolio inspection.

## Important Snapshot Note

The academic reports preserve the data snapshots used when each analysis was completed. Because the RKI source can be revised retrospectively, later downloads may produce small differences in total cases and deaths.

These revisions do not invalidate the submitted analyses; they document different states of a continuously maintained public dataset.
