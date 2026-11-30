# AQS PM2.5 Data Dictionary

The normalized table definitions and SQL types are in `database/aqs_pm25_schema.sql`. This file explains the grains and source-specific interpretation needed for analysis.

## Relationships and grains

| Table | Grain | Key fields |
|---|---|---|
| `site` | One AQS geographic monitoring site | `site_id`; unique natural key `(state_code, county_code, site_number)` |
| `monitor` | One pollutant occurrence at a site | `monitor_id`; unique `(site_id, parameter_code, poc)` |
| `daily_observation` | One EPA daily summary source row | `daily_observation_id`; `monitor_id`, date, duration, standard, event, and method define source grain |
| `annual_monitor_summary` | One EPA annual summary source row | `annual_summary_id`; `monitor_id`, year, duration, standard, metric, event, and method define source grain |

## Important fields

- `parameter_code`: AQS parameter 88101 is PM2.5.
- `poc`: Parameter Occurrence Code, distinguishing more than one monitor for the same pollutant at one site.
- `date_local`: Daily summary date in the monitor's local standard time.
- `sample_duration`: Keep duration categories consistent when comparing records.
- `pollutant_standard`: EPA's standard-specific aggregation. Blank values are retained as SQL NULL and should not be silently equated with a named standard.
- `metric_used`: The statistic basis for an annual summary. Do not mix `Daily Mean`, `Quarterly Means of Daily Means`, and `Observed Values` in one comparison.
- `event_type`: Exceptional-event handling. Daily and annual files use different labels, so compare only after defining equivalent inclusion/exclusion rules.
- `observation_percent`, `completeness_indicator`, and `certification_indicator`: Coverage and certification context for annual records.
- `arithmetic_mean`, `first_max_value`, and percentile fields: Concentration values in the EPA-provided `units_of_measure`.
- `latitude`, `longitude`, `land_use`, and `location_setting`: Site location and setting for mapping and grouping.
- Monitor `Exclusions` and `Monitoring Objective` are multi-valued in the EPA source metadata and are deliberately retained in the raw ZIP rather than stored as one non-atomic SQL value.
- Extraction dates identify the downloaded metadata snapshot, not an individual site or monitor. Snapshot provenance is recorded by the source archive rather than repeated in every normalized entity row.

## Nulls and unusual values

Blank source values are imported as SQL NULL. The 2024 daily file has blank standard/AQI fields on many records. Annual PM2.5 summaries also have unavailable optional maxima/percentiles and metadata. The raw ZIPs remain available for audit. Negative or unusually high values are retained; analyses must state whether and why they filter them.
