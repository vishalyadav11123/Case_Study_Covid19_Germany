# Prepare a reproducible Germany-level COVID-19 forecasting dataset
#
# Run from the repository root:
#   Rscript scripts/01_prepare_data.R
#
# Outputs:
#   data/processed/germany_covid_daily.csv
#   data/processed/source_metadata.json
#   results/tables/data_quality_summary.csv
#
# The large raw RKI file is downloaded to a temporary location and is not
# stored in the Git repository.

required_packages <- c(
  "tidyverse",
  "lubridate",
  "janitor",
  "jsonlite"
)

missing_packages <- required_packages[
  !vapply(
    required_packages,
    requireNamespace,
    logical(1),
    quietly = TRUE
  )
]

if (length(missing_packages) > 0) {
  stop(
    paste0(
      "Missing R packages: ",
      paste(missing_packages, collapse = ", "),
      "\nInstall them with:\n",
      "install.packages(c(",
      paste(sprintf('"%s"', missing_packages), collapse = ", "),
      "))"
    ),
    call. = FALSE
  )
}

suppressPackageStartupMessages({
  library(tidyverse)
  library(lubridate)
  library(janitor)
  library(jsonlite)
})

# -------------------------------------------------------------------------
# 1. Project paths and fixed analysis period
# -------------------------------------------------------------------------

project_root <- normalizePath(
  getwd(),
  winslash = "/",
  mustWork = TRUE
)

if (!dir.exists(file.path(project_root, "analysis"))) {
  stop(
    "Run this script from the repository root. ",
    "The analysis/ directory was not found.",
    call. = FALSE
  )
}

processed_dir <- file.path(project_root, "data", "processed")
tables_dir <- file.path(project_root, "results", "tables")

dir.create(processed_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(tables_dir, recursive = TRUE, showWarnings = FALSE)

start_date <- as.Date("2020-04-01")
end_date <- as.Date("2026-03-31")

rki_url <- paste0(
  "https://media.githubusercontent.com/media/",
  "robert-koch-institut/",
  "SARS-CoV-2-Infektionen_in_Deutschland/",
  "main/",
  "Aktuell_Deutschland_SarsCov2_Infektionen.csv"
)

open_meteo_base_url <- "https://archive-api.open-meteo.com/v1/archive"

message("Project root: ", project_root)
message("Analysis period: ", start_date, " to ", end_date)

# -------------------------------------------------------------------------
# 2. Download the large RKI file to a temporary location
# -------------------------------------------------------------------------

temporary_rki_file <- tempfile(
  pattern = "rki_sars_cov2_",
  fileext = ".csv"
)

on.exit(
  unlink(temporary_rki_file, force = TRUE),
  add = TRUE
)

message("Downloading the RKI source file...")
message("This file is large and may take several minutes.")

download.file(
  url = rki_url,
  destfile = temporary_rki_file,
  mode = "wb",
  method = "libcurl",
  quiet = FALSE
)

if (!file.exists(temporary_rki_file)) {
  stop("RKI download failed: temporary file was not created.", call. = FALSE)
}

download_size_bytes <- file.info(temporary_rki_file)$size

if (is.na(download_size_bytes) || download_size_bytes < 1e6) {
  stop(
    "The downloaded RKI file is unexpectedly small. ",
    "Check the source URL and internet connection.",
    call. = FALSE
  )
}

message(
  "Downloaded RKI file size: ",
  round(download_size_bytes / 1024^2, 2),
  " MB"
)

# -------------------------------------------------------------------------
# 3. Read, validate, filter, and aggregate the RKI data
# -------------------------------------------------------------------------

message("Reading and cleaning the RKI data...")

covid_raw <- readr::read_csv(
  temporary_rki_file,
  locale = locale(encoding = "UTF-8"),
  show_col_types = FALSE,
  progress = TRUE
) |>
  janitor::clean_names()

required_rki_columns <- c(
  "meldedatum",
  "anzahl_fall",
  "anzahl_todesfall",
  "altersgruppe"
)

missing_rki_columns <- setdiff(
  required_rki_columns,
  names(covid_raw)
)

if (length(missing_rki_columns) > 0) {
  stop(
    paste0(
      "The RKI schema is missing required columns: ",
      paste(missing_rki_columns, collapse = ", ")
    ),
    call. = FALSE
  )
}

raw_row_count <- nrow(covid_raw)
raw_first_date <- min(as.Date(covid_raw$meldedatum), na.rm = TRUE)
raw_last_date <- max(as.Date(covid_raw$meldedatum), na.rm = TRUE)

covid_filtered <- covid_raw |>
  mutate(
    meldedatum = as.Date(meldedatum)
  ) |>
  filter(
    meldedatum >= start_date,
    meldedatum <= end_date
  )

filtered_row_count <- nrow(covid_filtered)

date_calendar <- tibble(
  date = seq.Date(
    start_date,
    end_date,
    by = "day"
  )
)

daily_totals <- covid_filtered |>
  group_by(
    date = meldedatum
  ) |>
  summarise(
    cases = sum(anzahl_fall, na.rm = TRUE),
    deaths = sum(anzahl_todesfall, na.rm = TRUE),
    .groups = "drop"
  ) |>
  right_join(
    date_calendar,
    by = "date"
  ) |>
  arrange(date) |>
  mutate(
    cases = replace_na(cases, 0),
    deaths = replace_na(deaths, 0)
  )

# -------------------------------------------------------------------------
# 4. Build daily age-group counts and shares
# -------------------------------------------------------------------------

message("Creating daily age-group predictors...")

daily_age_counts <- covid_filtered |>
  mutate(
    age_group = case_when(
      altersgruppe == "A00-A04" ~ "age_a00_a04",
      altersgruppe == "A05-A14" ~ "age_a05_a14",
      altersgruppe == "A15-A34" ~ "age_a15_a34",
      altersgruppe == "A35-A59" ~ "age_a35_a59",
      altersgruppe == "A60-A79" ~ "age_a60_a79",
      altersgruppe == "A80+" ~ "age_a80_plus",
      TRUE ~ "age_unknown"
    )
  ) |>
  group_by(
    date = meldedatum,
    age_group
  ) |>
  summarise(
    age_cases = sum(anzahl_fall, na.rm = TRUE),
    .groups = "drop"
  ) |>
  pivot_wider(
    names_from = age_group,
    values_from = age_cases,
    values_fill = 0
  ) |>
  right_join(
    date_calendar,
    by = "date"
  ) |>
  arrange(date) |>
  mutate(
    across(
      starts_with("age_"),
      ~ replace_na(.x, 0)
    )
  )

daily_age_shares <- daily_age_counts |>
  left_join(
    daily_totals |>
      select(date, cases),
    by = "date"
  ) |>
  mutate(
    across(
      starts_with("age_"),
      ~ if_else(
        cases > 0,
        .x / cases,
        0
      ),
      .names = "share_{.col}"
    )
  ) |>
  select(
    date,
    starts_with("share_age_")
  )

# -------------------------------------------------------------------------
# 5. Download and aggregate temperature data
# -------------------------------------------------------------------------

message("Downloading Open-Meteo temperature data...")

weather_locations <- tribble(
  ~city, ~latitude, ~longitude,
  "Berlin", 52.52, 13.41,
  "Hamburg", 53.55, 10.00,
  "Munich", 48.14, 11.58,
  "Cologne", 50.94, 6.96,
  "Frankfurt", 50.11, 8.68,
  "Leipzig", 51.34, 12.37,
  "Stuttgart", 48.78, 9.18
)

get_temperature_data <- function(
  city,
  latitude,
  longitude
) {
  weather_url <- paste0(
    open_meteo_base_url,
    "?latitude=", latitude,
    "&longitude=", longitude,
    "&start_date=", start_date,
    "&end_date=", end_date,
    "&daily=temperature_2m_mean",
    "&timezone=Europe%2FBerlin",
    "&temperature_unit=celsius"
  )

  raw_weather <- jsonlite::fromJSON(weather_url)

  if (
    is.null(raw_weather$daily$time) ||
    is.null(raw_weather$daily$temperature_2m_mean)
  ) {
    stop(
      "Open-Meteo returned an incomplete response for ",
      city,
      ".",
      call. = FALSE
    )
  }

  tibble(
    date = as.Date(raw_weather$daily$time),
    city = city,
    temp_mean_c = as.numeric(
      raw_weather$daily$temperature_2m_mean
    )
  )
}

temperature_city_daily <- purrr::pmap_dfr(
  weather_locations,
  get_temperature_data
)

temperature_daily <- temperature_city_daily |>
  group_by(date) |>
  summarise(
    temp_germany = mean(
      temp_mean_c,
      na.rm = TRUE
    ),
    .groups = "drop"
  )

# -------------------------------------------------------------------------
# 6. Create the final daily modelling dataset
# -------------------------------------------------------------------------

message("Creating the final daily dataset...")

covid_daily <- daily_totals |>
  left_join(
    daily_age_shares,
    by = "date"
  ) |>
  left_join(
    temperature_daily,
    by = "date"
  ) |>
  arrange(date) |>
  mutate(
    log_cases = log1p(cases),
    log_deaths = log1p(deaths),
    d_log_cases = log_cases - lag(log_cases),
    d_log_deaths = log_deaths - lag(log_deaths),
    weekday = as.character(
      wday(
        date,
        label = TRUE,
        abbr = FALSE,
        week_start = 1
      )
    ),
    start_week = if_else(
      weekday == "Monday",
      1L,
      0L
    ),
    day_of_year = yday(date)
  )

# -------------------------------------------------------------------------
# 7. Data-quality checks
# -------------------------------------------------------------------------

expected_days <- as.integer(
  end_date - start_date
) + 1L

age_share_columns <- names(covid_daily)[
  startsWith(
    names(covid_daily),
    "share_age_"
  )
]

age_share_sum <- if (length(age_share_columns) > 0) {
  rowSums(
    covid_daily[
      age_share_columns
    ],
    na.rm = TRUE
  )
} else {
  rep(NA_real_, nrow(covid_daily))
}

quality_summary <- tibble(
  metric = c(
    "raw_first_date",
    "raw_last_date",
    "raw_rows",
    "filtered_rows",
    "analysis_first_date",
    "analysis_last_date",
    "daily_observations",
    "total_cases",
    "total_deaths",
    "missing_cases",
    "missing_deaths",
    "negative_cases",
    "negative_deaths",
    "missing_temperature",
    "mean_temperature_c",
    "sd_temperature_c",
    "minimum_age_share_sum",
    "maximum_age_share_sum",
    "mean_age_share_sum"
  ),
  value = c(
    as.character(raw_first_date),
    as.character(raw_last_date),
    as.character(raw_row_count),
    as.character(filtered_row_count),
    as.character(min(covid_daily$date)),
    as.character(max(covid_daily$date)),
    as.character(nrow(covid_daily)),
    as.character(sum(covid_daily$cases)),
    as.character(sum(covid_daily$deaths)),
    as.character(sum(is.na(covid_daily$cases))),
    as.character(sum(is.na(covid_daily$deaths))),
    as.character(sum(covid_daily$cases < 0)),
    as.character(sum(covid_daily$deaths < 0)),
    as.character(sum(is.na(covid_daily$temp_germany))),
    format(mean(covid_daily$temp_germany), digits = 10),
    format(sd(covid_daily$temp_germany), digits = 10),
    format(min(age_share_sum), digits = 10),
    format(max(age_share_sum), digits = 10),
    format(mean(age_share_sum), digits = 10)
  )
)

if (nrow(covid_daily) != expected_days) {
  stop(
    "Unexpected daily row count: ",
    nrow(covid_daily),
    ". Expected: ",
    expected_days,
    ".",
    call. = FALSE
  )
}

if (
  min(covid_daily$date) != start_date ||
  max(covid_daily$date) != end_date
) {
  stop(
    "The final date range does not match the configured analysis period.",
    call. = FALSE
  )
}

if (
  anyNA(covid_daily$cases) ||
  anyNA(covid_daily$deaths) ||
  anyNA(covid_daily$temp_germany)
) {
  stop(
    "The final dataset contains unexpected missing target or temperature values.",
    call. = FALSE
  )
}

if (
  any(covid_daily$cases < 0) ||
  any(covid_daily$deaths < 0)
) {
  stop(
    "The final dataset contains negative case or death values.",
    call. = FALSE
  )
}

# -------------------------------------------------------------------------
# 8. Write reproducible outputs
# -------------------------------------------------------------------------

processed_data_path <- file.path(
  processed_dir,
  "germany_covid_daily.csv"
)

quality_summary_path <- file.path(
  tables_dir,
  "data_quality_summary.csv"
)

metadata_path <- file.path(
  processed_dir,
  "source_metadata.json"
)

readr::write_csv(
  covid_daily,
  processed_data_path,
  na = ""
)

readr::write_csv(
  quality_summary,
  quality_summary_path,
  na = ""
)

metadata <- list(
  project = "Germany COVID-19 Forecasting",
  generated_at_utc = format(
    Sys.time(),
    tz = "UTC",
    usetz = TRUE
  ),
  analysis_period = list(
    start_date = as.character(start_date),
    end_date = as.character(end_date)
  ),
  sources = list(
    rki = list(
      name = "Robert Koch Institute SARS-CoV-2 infections in Germany",
      url = rki_url,
      downloaded_file_size_bytes = unname(download_size_bytes),
      raw_first_date = as.character(raw_first_date),
      raw_last_date = as.character(raw_last_date),
      raw_rows = raw_row_count,
      filtered_rows = filtered_row_count
    ),
    weather = list(
      name = "Open-Meteo Historical Weather API",
      base_url = open_meteo_base_url,
      cities = weather_locations$city,
      daily_variable = "temperature_2m_mean",
      timezone = "Europe/Berlin"
    )
  ),
  output = list(
    file = "data/processed/germany_covid_daily.csv",
    rows = nrow(covid_daily),
    columns = ncol(covid_daily),
    total_cases = sum(covid_daily$cases),
    total_deaths = sum(covid_daily$deaths)
  ),
  reproducibility_note = paste(
    "The upstream RKI dataset may receive retrospective revisions.",
    "The generated metadata records the source state used for this snapshot."
  )
)

jsonlite::write_json(
  metadata,
  metadata_path,
  pretty = TRUE,
  auto_unbox = TRUE
)

message("")
message("Data preparation completed successfully.")
message("Created:")
message("  - ", processed_data_path)
message("  - ", metadata_path)
message("  - ", quality_summary_path)
message("")
message("Final observations: ", nrow(covid_daily))
message("Total cases: ", format(sum(covid_daily$cases), big.mark = ","))
message("Total deaths: ", format(sum(covid_daily$deaths), big.mark = ","))
message(
  "Temperature missing values: ",
  sum(is.na(covid_daily$temp_germany))
)
