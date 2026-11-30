# Arin's AQS PM2.5 Query Set

`Arin_PM25_Queries.sql` contains two basic and five advanced queries for the selected AQS PM2.5 dataset.

| ID | Type | Question | Technique |
|---|---|---|---|
| Basic 1 | Basic | How many eligible monitor summaries are available per year? | Filter and aggregation |
| Basic 2 | Basic | How do average monitor means and 95th percentiles change by year? | Grouping and aggregation |
| Advanced 1 | Advanced | How did average annual PM2.5 change across a fixed six-year monitor panel? | CTEs and `LAG` window function |
| Advanced 2 | Advanced | Which monitors had the highest annual mean in each year? | `DENSE_RANK` window function |
| Advanced 3 | Advanced | Which monitor-years exceeded their year's monitor average? | Correlated subquery |
| Advanced 4 | Advanced | Can a reusable standard/metric/event-filtered annual view simplify trends? | View |
| Advanced 5 | Advanced | How did each stable monitor compare with its panel's annual mean? | Window aggregate |

Advanced 1 is the proposed query for Arin to present. It uses the same-standard, same-metric, same-duration, no-event records and keeps only monitors with at least 75% observation coverage in every year from 2019 through 2024. The current EPA files contain 248 monitors in this balanced panel. The project-defined 75% threshold and the equal weighting of monitors should be explained with the result.

Preliminary result from an independent calculation over the EPA source files, not yet a MySQL query result:

| Year | Stable monitors | Equal-monitor average annual mean (µg/m³) | Change from prior year (µg/m³) |
|---:|---:|---:|---:|
| 2019 | 248 | 7.640 | N/A |
| 2020 | 248 | 7.714 | 0.074 |
| 2021 | 248 | 8.219 | 0.505 |
| 2022 | 248 | 7.494 | -0.725 |
| 2023 | 248 | 8.666 | 1.172 |
| 2024 | 248 | 7.430 | -1.236 |

The panel average rose in 2021 and 2023, then fell in 2024. It describes the equally weighted average of these monitors and does not establish a cause or represent population-weighted exposure. Re-run Advanced 1 in MySQL after import and confirm the SQL output before placing these values in the presentation.

The SQL is written for MySQL 8. It has not yet been executed against the group MySQL database. Capture actual query results after loading `aqs_pm25` and update the interpretation before using the queries in slides.
