# Bao Nguyen's AQS PM2.5 Query Set

This folder contains three advanced SQL queries for Bao Nguyen's selected topic: exceptional-event sensitivity.

| ID | File | Question | Technique |
|---|---|---|---|
| Advanced 1 | `Advance_Query_1_event_sensitivity.sql` | How do annual PM2.5 means compare when exceptional events are included versus excluded? | View and conditional aggregation |
| Advanced 2 | `Advance_Query_2_event_impact_by_year.sql` | How large is the average exceptional-event impact in each year? | View, grouping, standard deviation, and percentage calculation |
| Advanced 3 | `Advance_Query_3_top_sensitive_monitors.sql` | Which monitors are most sensitive to exceptional-event treatment in each year? | View, joins, and `ROW_NUMBER` window function |

Advanced 1 is the proposed query for Bao Nguyen to present. It creates a reusable view that places the event-treatment results side by side for each monitor-year. The comparison uses the 24-hour PM2.5 2012 standard and the Daily Mean metric. The main sensitivity measure is the difference between the annual mean with events included and the annual mean with events excluded.

The query set compares records labeled `Events Included`, `Events Excluded`, `Concurred Events Excluded`, and `No Events`. Because not every monitor-year contains every treatment, Advanced 1 keeps monitor-years that have valid values for both `Events Included` and `Events Excluded`. The result contains 220 monitor-year comparisons from 2019 through 2024. The `No Events` values are NULL for these selected comparisons, so the primary interpretation uses the included-versus-excluded comparison.

The SQL files were executed against the normalized `aqs_pm25` MySQL database after loading `site.csv`, `monitor.csv`, `daily_observation.csv`, and `annual_monitor_summary.csv`. The CSV files in this folder are exported query results. Re-run the SQL in MySQL 8 after importing the data if the database contents or views change.

## Advanced 1 result

Advanced 1 returned 220 monitor-year comparisons:

| Year | Monitor-year comparisons |
|---:|---:|
| 2019 | 10 |
| 2020 | 53 |
| 2021 | 25 |
| 2022 | 33 |
| 2023 | 77 |
| 2024 | 22 |
| **Total** | **220** |

The largest individual difference in the exported result was in 2020. Monitor 244 had an annual mean of 32.614 µg/m³ when events were included and 13.520 µg/m³ when events were excluded, a difference of 19.094 µg/m³. This monitor had 3 exceptional days included. The result shows that exceptional-event treatment can substantially change individual monitor summaries, but the effect is not uniform across monitors.

## Advanced 2 result

Advanced 2 summarized the average effect by year:

| Year | Comparable monitors | Events included | Events excluded | Difference | Percent change | Standard deviation |
|---:|---:|---:|---:|---:|---:|---:|
| 2019 | 10 | 9.305 | 8.243 | 1.062 | 12.99% | 1.509 |
| 2020 | 53 | 10.996 | 8.626 | 2.370 | 30.41% | 3.363 |
| 2021 | 25 | 10.130 | 8.463 | 1.667 | 25.05% | 1.725 |
| 2022 | 33 | 9.524 | 8.122 | 1.402 | 18.00% | 1.651 |
| 2023 | 77 | 9.446 | 8.413 | 1.033 | 12.50% | 0.586 |
| 2024 | 22 | 8.772 | 7.809 | 0.962 | 14.42% | 1.076 |

The largest average impact occurred in 2020: including exceptional events increased the average annual mean by 2.370 µg/m³, or approximately 30.41% relative to the event-excluded mean. The smallest average difference occurred in 2024 at 0.962 µg/m³. The number of comparable monitors varies considerably by year, so the yearly averages should not be interpreted as a balanced panel trend.

## Advanced 3 result

Advanced 3 returned the ten most sensitive monitors for each year, for 60 rows total. Sensitivity was ranked using the absolute difference between the event-included and event-excluded annual means.

| Year | Most sensitive monitor | State | County | Site | Difference | Exceptional days included |
|---:|---:|---:|---:|---:|---:|---:|
| 2019 | 52 | 02 | 090 | 0035 | 4.402 | 22 |
| 2020 | 244 | 06 | 063 | 1010 | 19.094 | 3 |
| 2021 | 1358 | 32 | 510 | 0020 | 6.702 | 4 |
| 2022 | 51 | 02 | 090 | 0034 | 5.892 | 9 |
| 2023 | 1023 | 24 | 005 | 1007 | 2.913 | 1 |
| 2024 | 649 | 16 | 001 | 0010 | 3.526 | 18 |

The largest ranked difference was again monitor 244 in 2020. The top-ranked monitors vary by year, indicating that exceptional-event sensitivity is concentrated in different locations over time. The number of exceptional days alone does not completely explain the size of the difference: monitor 244 had only 3 exceptional days included, while some 2024 monitors had many more exceptional days but smaller differences.

## Interpretation and limitations

- The concentration values are annual monitor summaries in micrograms per cubic meter, not individual exposure estimates.
- `Events Included` and `Events Excluded` are EPA event-treatment categories. They should not be interpreted as experimental treatment groups.
- The comparisons use only `sample_duration = '24 HOUR'`, `pollutant_standard = 'PM25 24-hour 2012'`, and `metric_used = 'Daily Mean'`.
- The number of comparable monitors differs by year because Advanced 1 requires valid values for both event treatments.
- `No Events` was retained in the view but was NULL for the exported comparison rows; conclusions therefore focus on `Events Included` versus `Events Excluded`.
- The results describe monitor-level summary differences and do not establish that exceptional events caused the observed concentration changes.
- The site and monitor metadata are EPA extraction snapshots and should be interpreted as monitoring context rather than historical exposure records.
