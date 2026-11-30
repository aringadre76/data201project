# Arin's AQS PM2.5 Query Set

This folder contains one SQL file for each of Arin's two basic and five advanced queries.

| ID | File | Question | Technique |
|---|---|---|---|
| Basic 1 | `basic_1_eligible_monitors.sql` | How many eligible monitor summaries are available per year? | Filter and aggregation |
| Basic 2 | `basic_2_annual_summary_by_year.sql` | How do average monitor means and 95th percentiles change by year? | Grouping and aggregation |
| Advanced 1 | `advanced_1_stable_panel_trend.sql` | How did average annual PM2.5 change across a fixed six-year monitor panel? | CTEs and `LAG` window function |
| Advanced 2 | `advanced_2_top_monitors_by_year.sql` | Which monitors had the highest annual mean in each year? | `DENSE_RANK` window function |
| Advanced 3 | `advanced_3_above_year_average.sql` | Which monitor-years exceeded their year's monitor average? | Correlated subquery |
| Advanced 4 | `advanced_4_filtered_view_summary.sql` | Can a reusable standard/metric/event-filtered annual view simplify trends? | View |
| Advanced 5 | `advanced_5_monitor_vs_panel_average.sql` | How did each stable monitor compare with its panel's annual mean? | Window aggregate |

Advanced 1 is the proposed query for Arin to present. It uses the same-standard, same-metric, same-duration, no-event records and keeps only monitors with at least 75% observation coverage in every year from 2019 through 2024. The current EPA files contain 248 monitors in this balanced panel. The project-defined 75% threshold and the equal weighting of monitors should be explained with the result.

The seven query files were executed with Python's built-in SQLite 3.37.2 against the same normalized CSV rows. The fallback removes the MySQL `USE` statement and changes `CREATE OR REPLACE VIEW` to SQLite `CREATE VIEW`; query logic is otherwise unchanged. It is not a MySQL execution. To reproduce the results, first run `python3 scripts/prepare_aqs.py`, then `python3 scripts/run_arin_queries_sqlite.py`. The CSV outputs and engine/row-count summary are in `results_sqlite/`.

SQLite output for Advanced 1:

| Year | Stable monitors | Equal-monitor average annual mean (µg/m³) | Change from prior year (µg/m³) |
|---:|---:|---:|---:|
| 2019 | 248 | 7.640 | N/A |
| 2020 | 248 | 7.714 | 0.074 |
| 2021 | 248 | 8.219 | 0.505 |
| 2022 | 248 | 7.494 | -0.725 |
| 2023 | 248 | 8.666 | 1.172 |
| 2024 | 248 | 7.430 | -1.237 |

The panel average rose in 2021 and 2023, then fell in 2024. Year-over-year changes use unrounded averages before rounding the change to three decimals. The result describes the equally weighted average of these monitors and does not establish a cause or represent population-weighted exposure. Re-run Advanced 1 in MySQL after import and compare its output before treating SQLite as cross-engine confirmation.

The individual SQL files remain written for MySQL 8. Their execution in SQLite does not establish MySQL import or execution status.
