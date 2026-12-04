# Bao Nguyen's AQS PM2.5 Query Set

This folder contains two basic and five advanced SQL queries for Bao Nguyen's selected topic:

> **Exceptional-event sensitivity: How do annual PM2.5 summaries compare across exceptional-event treatments?**

All annual queries use PM2.5 parameter `88101`, the `PM25 24-hour 2012` standard, `Daily Mean`, and `24 HOUR` records unless otherwise stated. The event-treatment categories are `Events Included`, `Events Excluded`, `Concurred Events Excluded`, and `No Events`.

| ID | File | Question | Technique |
|---|---|---|---|
| Basic 1 | `basic_1_event_treatment_counts.sql` | How many annual summaries and monitors are available for each event-treatment category by year? | Filtering, `GROUP BY`, `COUNT` |
| Basic 2 | `basic_2_average_by_event_treatment.sql` | What is the average annual PM2.5 concentration under each event-treatment category? | Filtering, grouping, `AVG` |
| Advanced 1 | `Advance_Query_1_event_sensitivity.sql` | How do annual PM2.5 means compare when exceptional events are included versus excluded? | View and conditional aggregation |
| Advanced 2 | `Advance_Query_2_event_impact_by_year.sql` | How large is the average exceptional-event impact in each year? | View, grouping, standard deviation, percentage calculation |
| Advanced 3 | `Advance_Query_3_top_sensitive_monitors.sql` | Which monitors are most sensitive to exceptional-event treatment in each year? | View, joins, `ROW_NUMBER` window function |
| Advanced 4 | `advanced_4_event_impact_metrics.sql` | Does event treatment affect annual means, 95th percentiles, and maximum values? | CTE, conditional aggregation, calculated differences |
| Advanced 5 | `advanced_5_event_sensitivity_by_setting.sql` | Which site settings show the greatest event sensitivity in each year? | CTE, joins, grouping, `DENSE_RANK` window function |

## Query dependency

Advanced 1 creates the reusable `event_sensitivity` view. Advanced 2 and Advanced 3 use that view. Advanced 5 also uses it after joining the results to monitor and site metadata.

```text
annual_monitor_summary
          ↓
Advanced 1: event_sensitivity view
          ↓
Advanced 2: yearly event impact
Advanced 3: top sensitive monitors
Advanced 5: sensitivity by site setting
```

The queries were designed for the normalized `aqs_pm25` MySQL database after loading `site`, `monitor`, `daily_observation`, and `annual_monitor_summary`. The results below are based on the supplied normalized CSV data and exported MySQL query results where available.

## Basic Query 1 result

Basic Query 1 counts annual summaries and distinct monitors by year and event treatment. `No Events` was the largest category in every year:

| Year | No Events records | Events Included records | Events Excluded records |
|---:|---:|---:|---:|
| 2019 | 738 | 21 | 10 |
| 2020 | 629 | 65 | 53 |
| 2021 | 608 | 37 | 25 |
| 2022 | 550 | 46 | 33 |
| 2023 | 473 | 90 | 77 |
| 2024 | 501 | 33 | 22 |

The event-specific categories contain fewer records than `No Events`. This explains why later included-versus-excluded comparisons are based on a smaller and changing set of monitor-years.

## Basic Query 2 result

Basic Query 2 compares average annual PM2.5 under each event-treatment category. For example, in 2020 the averages were:

| Event treatment | Average PM2.5 |
|---|---:|
| Events Included | 10.480 µg/m³ |
| Events Excluded | 8.626 µg/m³ |
| No Events | 7.958 µg/m³ |

In 2024, the corresponding averages were 8.389, 7.809, and 7.366 µg/m³. Events Included was generally higher than Events Excluded and No Events. These are descriptive comparisons, not experimental treatment effects, because the event categories do not contain identical numbers of monitor summaries.

## Advanced 1 result — Monitor-Level Event Sensitivity

Advanced 1 creates the `event_sensitivity` view. Conditional aggregation places event-treatment values into separate columns for each monitor-year, and the query calculates:

```text
mean_events_included - mean_events_excluded
```

The view returned 220 monitor-year comparisons:

| Year | Monitor-year comparisons |
|---:|---:|
| 2019 | 10 |
| 2020 | 53 |
| 2021 | 25 |
| 2022 | 33 |
| 2023 | 77 |
| 2024 | 22 |
| **Total** | **220** |

The largest individual difference occurred for monitor 244 in 2020. Its mean was 32.614 µg/m³ with events included and 13.520 µg/m³ with events excluded, a difference of 19.094 µg/m³.

## Advanced 2 result — Event Impact by Year

Advanced 2 reuses `event_sensitivity`, groups the monitor-level comparisons by year, and calculates yearly averages, standard deviation, monitor counts, and percentage change.

| Year | Comparable monitors | Events included | Events excluded | Difference | Percent change | Standard deviation |
|---:|---:|---:|---:|---:|---:|---:|
| 2019 | 10 | 9.305 | 8.243 | 1.062 | 12.99% | 1.509 |
| 2020 | 53 | 10.996 | 8.626 | 2.370 | 30.41% | 3.363 |
| 2021 | 25 | 10.130 | 8.463 | 1.667 | 25.05% | 1.725 |
| 2022 | 33 | 9.524 | 8.122 | 1.402 | 18.00% | 1.651 |
| 2023 | 77 | 9.446 | 8.413 | 1.033 | 12.50% | 0.586 |
| 2024 | 22 | 8.772 | 7.809 | 0.962 | 14.42% | 1.076 |

The largest average impact occurred in 2020. Including events increased the average annual mean by 2.370 µg/m³, or approximately 30.41%. The standard deviation was also highest in 2020, showing that the effect varied substantially between monitors.

## Advanced 3 result — Top Event-Sensitive Monitors

Advanced 3 joins the event-sensitivity view to monitor and site metadata. It uses `ROW_NUMBER()` with `PARTITION BY summary_year` to rank monitors separately within each year. The query returns the top ten monitors per year, or 60 rows total.

| Year | Top monitor | State | County | Site | Difference | Exceptional days included |
|---:|---:|---:|---:|---:|---:|---:|
| 2019 | 52 | 02 | 090 | 0035 | 4.402 | 22 |
| 2020 | 244 | 06 | 063 | 1010 | 19.094 | 3 |
| 2021 | 1358 | 32 | 510 | 0020 | 6.702 | 4 |
| 2022 | 51 | 02 | 090 | 0034 | 5.892 | 9 |
| 2023 | 1023 | 24 | 005 | 1007 | 2.913 | 1 |
| 2024 | 649 | 16 | 001 | 0010 | 3.526 | 18 |

The most sensitive monitor changed across years. The number of exceptional days alone did not determine the size of the difference; monitor 244 had only three exceptional days included but produced the largest difference in the results.

## Advanced 4 result — Event Impact on Multiple Metrics

Advanced 4 uses a CTE and conditional aggregation to compare three measures between Events Included and Events Excluded:

- `arithmetic_mean`
- `percentile_95`
- `first_max_value`

The query produced 220 complete monitor-year comparisons. The largest differences were:

| Measure | Largest difference | Monitor-year |
|---|---:|---|
| Annual mean | 19.094 µg/m³ | Monitor 244, 2020 |
| 95th percentile | 120.000 µg/m³ | Monitor 220, 2020 |
| First maximum value | 417.100 µg/m³ | Monitor 244, 2020 |

This shows that event treatment can affect more than the annual average. It can have an especially large effect on high-end statistics such as the 95th percentile and maximum reading.

## Advanced 5 result — Event Sensitivity by Site Setting

Advanced 5 joins the event-sensitivity view to site metadata, groups the differences by year and `location_setting`, and uses `DENSE_RANK()` to rank site settings within each year.

| Year | Highest-sensitivity setting | Average difference | Comparable monitors |
|---:|---|---:|---:|
| 2019 | Suburban | 1.493 µg/m³ | 4 |
| 2020 | Urban and center city | 3.069 µg/m³ | 18 |
| 2021 | Rural | 2.116 µg/m³ | 3 |
| 2022 | Rural | 2.540 µg/m³ | 2 |
| 2023 | Urban and center city | 1.113 µg/m³ | 37 |
| 2024 | Rural | 2.287 µg/m³ | 3 |

The highest-sensitivity site setting changed by year. Small groups, especially rural sites in 2022 and 2024, should be interpreted cautiously because a few monitors can strongly affect the average.

## Interpretation and limitations

- Concentrations are annual monitor summaries in micrograms per cubic meter, not individual exposure estimates.
- `Events Included` and `Events Excluded` are EPA event-treatment categories, not experimental treatment groups.
- The comparisons use the same PM2.5 standard, metric, duration, and parameter code for consistency.
- The number of comparable monitors changes by year, so the yearly results are not a balanced-panel trend.
- The `No Events` category contains many more records than the event-specific categories.
- Small site-setting groups can produce unstable averages.
- The results describe monitor-level summary differences and do not establish that exceptional events caused the observed concentration changes.
- Site and monitor metadata are EPA extraction snapshots and provide monitoring context rather than historical population exposure.
