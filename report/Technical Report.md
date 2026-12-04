# DATA 201 Group Project Technical Report

**Project title:** Multi-Year Trends, Exceptional Events, and Daily PM2.5 Patterns in EPA AQS Data
**Course:** DATA 201  
**Group:** Group 5  
**Team members:** Arin Gadre, Audrey Wu, Bao Nguyen, Yanyu Zhu  
**Repository:** https://github.com/aringadre76/data201project  
**Dashboard:** Local development URL: `http://127.0.0.1:5002/`


## 1. Abstract

This project analyzes fine particulate matter (PM2.5) measurements from the U.S. Environmental Protection Agency’s Air Quality System (AQS), parameter code 88101. The normalized MySQL database combines 2024 daily observations, annual monitor summaries from 2019 through 2024, and site and monitor metadata. It contains 1,181 sites, 2,445 monitors, 740,924 daily observations, and 108,962 annual summary records. The analysis asks how recorded concentrations vary over time, across locations and site settings, and under different exceptional-event treatments. To compare years with consistent coverage, the annual trend analysis uses the same 248 monitors, each meeting a 75% observation-coverage threshold in all six years. Their equal-monitor average rose from 7.640 µg/m³ in 2019 to 8.666 in 2023, then fell to 7.430 in 2024. In paired event-treatment records, the largest yearly difference between included and excluded averages was 2.370 µg/m³ in 2020, across 53 monitors. For 2024 daily observations, six monthly averages exceeded the annual average of 7.631 µg/m³, and July was highest at 9.445 µg/m³. State code 06 had the largest count above the project-defined extreme threshold, with 1,339 readings across 241 days. These findings come from SQL summaries and eight dashboard visualizations. They describe readings at monitoring locations, not population-weighted exposure. Monitor coverage varies across years and places, event-treatment comparisons include different numbers of monitors, and some site-setting groups are small. The analysis is descriptive and does not identify causes of the observed differences. Follow-up work could add meteorological and emissions data and population-weighted measures to better characterize the conditions represented by the monitors.

## 2. Introduction

### 2.1 Background

PM2.5 is fine particulate matter with a diameter of 2.5 micrometers or smaller. It is an important air-quality indicator because high concentrations may affect human health and environmental conditions (U.S. Environmental Protection Agency [EPA], n.d.-a). Examining daily extremes and seasonal patterns helps identify when and where unusually high readings occur.

EPA AQS provides extensive PM2.5 measurements, but annual summaries can represent different monitor sets and event-treatment categories have different coverage (EPA, n.d.-b). Comparing all available records can therefore mix concentration changes with changes in monitor coverage. This project uses a stable monitor panel and paired event-treatment comparisons, then presents the results in an interactive dashboard.

### 2.2 Research Question

How do PM2.5 levels vary across time, location, site setting, and exceptional-event treatment in EPA AQS data? The project examines annual summaries from 2019–2024 and daily observations from 2024.

### 2.3 Project Goals

- Identify monthly and seasonal patterns in daily PM2.5 readings.
- Identify locations with unusually high PM2.5 readings.
- Compare groups of monitors, states, or sites using SQL-derived measures.
- Present the results in an interactive dashboard.


## 3. Dataset and Data Processing

### 3.1 Dataset source and scope

The project uses EPA AQS AirData for PM2.5 (parameter code `88101`). It combines daily summary data for January 1–December 31, 2024, annual monitor summaries for 2019–2024, and site and monitor metadata. Daily observations and annual summaries have different grains and are stored in separate fact tables.

| Table | Scope | Rows | Columns |
|---|---|---:|---:|
| `site` | Selected monitoring sites | 1,181 | 26 |
| `monitor` | Selected PM2.5 monitors | 2,445 | 15 |
| `daily_observation` | Daily observations in 2024 | 740,924 | 15 |
| `annual_monitor_summary` | Annual summaries, 2019–2024 | 108,962 | 38 |

Source: [EPA AQS AirData](https://aqs.epa.gov/aqsweb/airdata/download_files.html) (EPA, n.d.-b). The original source ZIP files and checksums are preserved in `data/raw/`.

### 3.2 Cleaning and analysis filters

The preparation script filters the source files to PM2.5 parameter code `88101`, retains records that join to the selected site and monitor metadata, and writes blank source values as SQL `NULL` for import. Daily analyses use 24-hour observations with non-null arithmetic means in 2024. The monthly analysis uses 59,782 valid observations after those filters. Annual comparisons apply the stated standard, metric, duration, and event-treatment filters for each query; the specific filters are documented in the query files.

### 3.3 Data validation

The generated validation report records zero duplicate rows at the checked daily and annual source grains and zero misses when joining selected source records to site and monitor metadata. It also records the balanced-panel set used for the trend analysis: 248 monitors meet the 75% observation-coverage threshold in every year from 2019 through 2024. After loading, MySQL 8.4.8 returned the same four table counts shown above; checks for orphaned daily-to-monitor, annual-to-monitor, and monitor-to-site references each returned zero. The preparation checks are available in `data/normalized/generated/validation_report.json`, and the database checks are reproducible with `database/validate_aqs.sql`.


## 4. Schema and Normalization

### 4.1 ER Diagram

The ER diagram shows the relationships among the four main tables in the normalized database. Each site can have multiple monitors, and each monitor can have multiple daily observations and annual summary records.

![AQS PM2.5 ER Diagram](../database/mermaid-ER-diagram.png)


### 4.2 Primary Keys and Foreign Keys

| Table | Primary Key | Foreign Key | Purpose |
|---|---|---|---|
| `site` | `site_id` | None | Identifies each monitoring site |
| `monitor` | `monitor_id` | `site_id` → `site.site_id` | Connects each monitor to a site |
| `daily_observation` | `daily_observation_id` | `monitor_id` → `monitor.monitor_id` | Stores daily PM2.5 observations |
| `annual_monitor_summary` | `annual_summary_id` | `monitor_id` → `monitor.monitor_id` | Stores annual monitor summaries |

The site table preserves the EPA natural key `(state_code, county_code, site_number)`. The monitor table has a unique key `(site_id, parameter_code, poc)`; `site_id` links to that source-identified site, so this key maps to the monitor's EPA identity at that location.

The full column-level relational schema is defined in `database/aqs_pm25_schema.sql`.

### 4.3 Constraints

Primary keys uniquely identify each site, monitor, daily observation, and annual summary row. They do not by themselves prevent duplicate fact records with different surrogate IDs. The preparation validation checks duplicate daily and annual records at their source-defined grains; the current data has zero duplicates at those grains.

Foreign key constraints maintain referential integrity between sites, monitors, and measurement records. Unique constraints preserve the original EPA identifiers for sites and monitors. Required identifiers and measurement fields are defined as `NOT NULL` where appropriate, while optional blank values from the EPA source are stored as SQL `NULL`.

Daily observations and annual summaries are stored in separate tables because they have different time grains and summary definitions. They should not be joined using only `monitor_id` without additional date, year, standard, metric, and event filters.


### 4.4 Normalization

First Normal Form (1NF):
Each row has a primary key, and each imported column stores one value for that row.

Second Normal Form (2NF):
The site table retains the complete source natural key (state_code, county_code, site_number). Monitor uniqueness is enforced by (site_id, parameter_code, poc), where site_id identifies the source site. Descriptive attributes are associated with those complete identifiers, rather than with only part of a composite identifier. The fact tables use single-column surrogate primary keys; their source-defined grains are monitor + date + duration + standard + event + method for daily rows, and monitor + year + duration + standard + metric + event + method for annual rows. The current data passes duplicate checks at those grains, but the fact-table grain combinations are not declared as unique constraints in the schema.

Third Normal Form (3NF):
Descriptive attributes are stored with the entity they describe: site locality and setting with site, monitor characteristics with monitor, and measurement statistics with their daily or annual fact row. The fact tables remain separate because their time grains and summary definitions differ. State and county names are not stored as repeated attributes; the state and county codes on the site identify the geographic area. These choices reduce repeated data and update anomalies while retaining source identifiers for traceability.

## 5. Database Setup and Loading

The project database is `aqs_pm25` and uses MySQL 8 (MySQL, n.d.). To reproduce the setup from the repository root, run:

```bash
python3 scripts/prepare_aqs.py
mysql --local-infile=1 -u YOUR_MYSQL_USER -p < database/aqs_pm25_schema.sql
mysql --local-infile=1 -u YOUR_MYSQL_USER -p < database/load_aqs.sql
mysql -u YOUR_MYSQL_USER -p aqs_pm25 < database/indexes.sql
mysql -u YOUR_MYSQL_USER -p aqs_pm25 < database/validate_aqs.sql
```

The preparation step generates normalized CSV files from the preserved EPA ZIP files. The tracked `database/load_aqs.sql` loads those files from the repository root. Set `MYSQL_HOST`, `MYSQL_PORT`, `MYSQL_USER`, `MYSQL_PASSWORD`, and `MYSQL_DATABASE` for the dashboard; do not commit credentials. The dashboard uses Flask 3.1.0 and PyMySQL 1.1.1 to run SQL against MySQL when a page is requested (Pallets Projects, 2024; PyMySQL, 2024).

### 5.1 Indexes and query-plan check

Secondary indexes are defined in `database/indexes.sql` and are applied after loading. For a seven-day date filter, MySQL `EXPLAIN` selected a range scan using `ix_daily_date` and estimated 26,086 rows. Ignoring the three daily-observation indexes changed the plan to a full table scan estimated at 737,665 rows. The indexed plan therefore estimates about 96.5% fewer rows to examine for this query. These are optimizer estimates, not measured execution times.

| Plan | Access type | Key | Estimated rows |
|---|---|---|---:|
| Indexed date filter | range | `ix_daily_date` | 26,086 |
| Same filter with daily indexes ignored | ALL | none | 737,665 |

The indexed plan counts daily observations dated January 1–7, 2024. The comparison plan uses `IGNORE INDEX (ix_daily_date, ix_daily_monitor_date, ix_daily_event)` to show the optimizer estimate without those access paths.


## 6. SQL Analysis and Results

Complete SQL listings appear in Appendix A; query results and interpretations appear below.

### 6.1 Multi-year Trends at Stable Monitors — Arin Gadre

#### Basic Query 1 — Eligible Annual Summaries by Year

- **Question:** How many comparable monitor summaries are available each year?
- **SQL:** [basic_1_eligible_monitors.sql](../queries/arin_gadre/basic_1_eligible_monitors.sql)
- **Approach:** Join annual summaries to monitor metadata and filter to PM2.5, the 2012 24-hour standard, Daily Mean, 24-hour duration, and No Events.
- **Result:**

  | Year | Matching monitor summaries |
  |---:|---:|
  | 2019 | 738 |
  | 2020 | 629 |
  | 2021 | 608 |
  | 2022 | 550 |
  | 2023 | 473 |
  | 2024 | 501 |

- **Insight:** The number of matching summaries varies by year, so a year-to-year comparison of all available monitors can also reflect changes in which monitors have eligible records.

#### Basic Query 2 — Annual Mean and 95th-percentile Summary by Year

- **Question:** How do average monitor means and 95th percentiles change by year?
- **SQL:** [basic_2_annual_summary_by_year.sql](../queries/arin_gadre/basic_2_annual_summary_by_year.sql)
- **Approach:** Apply the same standard, metric, duration, and event filters, then average the monitor-level annual mean and 95th-percentile values by year.
- **Result:**

  | Year | Summaries | Average annual mean (µg/m³) | Average 95th percentile (µg/m³) |
  |---:|---:|---:|---:|
  | 2019 | 738 | 7.547 | 16.148 |
  | 2020 | 629 | 7.958 | 16.533 |
  | 2021 | 608 | 8.320 | 18.116 |
  | 2022 | 550 | 7.504 | 15.452 |
  | 2023 | 473 | 8.468 | 18.632 |
  | 2024 | 501 | 7.366 | 15.086 |

- **Insight:** Both annual measures reached their highest averages in 2023 and declined in 2024. These are averages of available monitor summaries, not population-weighted exposure estimates, and the number of summaries differs by year.

#### Advanced Query 1 — Stable-panel Annual Trend

- **Question:** How did average annual PM2.5 change across the same monitor panel from 2019 through 2024?
- **SQL:** [advanced_1_stable_panel_trend.sql](../queries/arin_gadre/advanced_1_stable_panel_trend.sql)
- **Approach:** Use CTEs to select monitors present in all six years with at least 75% observation coverage each year, calculate their equal-monitor annual average, and use `LAG` to calculate the change from the prior year.
- **Result:**

  | Year | Stable monitors | Panel average (µg/m³) | Change from prior year (µg/m³) |
  |---:|---:|---:|---:|
  | 2019 | 248 | 7.640 | — |
  | 2020 | 248 | 7.714 | 0.074 |
  | 2021 | 248 | 8.219 | 0.505 |
  | 2022 | 248 | 7.494 | -0.725 |
  | 2023 | 248 | 8.666 | 1.172 |
  | 2024 | 248 | 7.430 | -1.237 |

- **Insight:** Across the same 248 monitors, the average rose and fell over the period, peaking in 2023 before dropping in 2024 to slightly below its 2019 level. This describes the recorded trend but does not explain its cause.
- **Result evidence:** [MariaDB result screenshot](../queries/arin_gadre/results_mariadb/advanced_1_stable_panel_trend.png)

#### Advanced Query 2 — Highest Annual Monitor Means

- **Question:** Which monitors had the highest annual mean in each year?
- **SQL:** [advanced_2_top_monitors_by_year.sql](../queries/arin_gadre/advanced_2_top_monitors_by_year.sql)
- **Approach:** Join annual summaries to monitor and site metadata, then use `DENSE_RANK` to rank each year's monitor means and return the top ten.
- **Result:**

  | Year | Top monitor ID | State code | Highest annual mean (µg/m³) |
  |---:|---:|:---:|---:|
  | 2019 | 54 | 02 | 14.807 |
  | 2020 | 1764 | 41 | 24.373 |
  | 2021 | 179 | 06 | 20.496 |
  | 2022 | 178 | 06 | 17.091 |
  | 2023 | 243 | 06 | 23.650 |
  | 2024 | 179 | 06 | 15.670 |
- **Insight:** The monitor with the highest annual mean is not the same every year, and the top value fluctuates rather than following a steady trend.

#### Advanced Query 3 — Monitor-years Above Their Year's Average

- **Question:** Which monitor-years exceeded that year's average annual mean?
- **SQL:** [advanced_3_above_year_average.sql](../queries/arin_gadre/advanced_3_above_year_average.sql)
- **Approach:** Use a correlated subquery to compare each eligible monitor's annual mean with the average across eligible monitors in that same year.
- **Result:** The query returned 1,657 monitor-year rows above their respective annual averages.

  | Year | Eligible summaries | Above annual average | Annual average (µg/m³) |
  |---:|---:|---:|---:|
  | 2019 | 738 | 385 | 7.547 |
  | 2020 | 629 | 249 | 7.958 |
  | 2021 | 608 | 291 | 8.320 |
  | 2022 | 550 | 255 | 7.504 |
  | 2023 | 473 | 258 | 8.468 |
  | 2024 | 501 | 219 | 7.366 |
- **Insight:** Because the arithmetic mean is sensitive to high readings, the number of monitors above it need not equal the number below it.

#### Advanced Query 4 — Reusable Filtered Annual View

- **Question:** Can a reusable, consistently filtered view simplify annual trend summaries?
- **SQL:** [advanced_4_filtered_view_summary.sql](../queries/arin_gadre/advanced_4_filtered_view_summary.sql)
- **Approach:** Create or replace a view containing annual rows that match the chosen PM2.5 standard, metric, duration, and event treatment, then summarize means, observation coverage, and completeness by year.
- **Result:**

  | Year | Summaries | Average annual mean (µg/m³) | Average observation coverage (%) | Rows marked complete |
  |---:|---:|---:|---:|---:|
  | 2019 | 738 | 7.547 | 89.6 | 567 |
  | 2020 | 629 | 7.958 | 84.0 | 384 |
  | 2021 | 608 | 8.320 | 85.5 | 411 |
  | 2022 | 550 | 7.504 | 89.9 | 430 |
  | 2023 | 473 | 8.468 | 87.8 | 338 |
  | 2024 | 501 | 7.366 | 87.4 | 365 |

- **Insight:** The view keeps the comparison filters in one reusable place and makes coverage and completeness visible alongside concentration summaries. The changing row counts still matter when interpreting differences between years.

#### Advanced Query 5 — Stable-monitor Difference from Panel Average

- **Question:** How did each stable monitor compare with its panel's annual mean?
- **SQL:** [advanced_5_monitor_vs_panel_average.sql](../queries/arin_gadre/advanced_5_monitor_vs_panel_average.sql)
- **Approach:** Select the stable 248-monitor panel and use a window average partitioned by year to calculate each monitor's difference from that year's panel average.
- **Result:** The query returned 1,488 monitor-year rows, 248 for each year. The monitor-to-panel differences ranged as follows:

  | Year | Stable monitors | Panel average (µg/m³) | Difference range (µg/m³) |
  |---:|---:|---:|---:|
  | 2019 | 248 | 7.640 | -4.794 to +4.522 |
  | 2020 | 248 | 7.714 | -4.509 to +9.499 |
  | 2021 | 248 | 8.219 | -4.642 to +5.214 |
  | 2022 | 248 | 7.494 | -4.013 to +4.609 |
  | 2023 | 248 | 8.666 | -5.005 to +5.674 |
  | 2024 | 248 | 7.430 | -4.210 to +6.169 |
- **Insight:** Monitors did not all move with the panel average. The spread shows substantial site-to-site variation, so the panel average summarizes the shared trend but not every monitor's local pattern.

### 6.2 Exceptional-event Sensitivity — Bao Nguyen

#### Basic Query 1 — Annual Records by Event Treatment

- **Question:** How many annual PM2.5 summaries and monitors are available for each event-treatment category by year?
- **Approach:** Filter annual summaries to comparable PM2.5 records, group by `summary_year` and `event_type`, and count rows and distinct monitors.
- **Result:** `No Events` was the largest category in every year. The table summarizes all 24 year-category output rows from the query.

  | Year | No Events | Events Included | Events Excluded | Concurred Events Excluded |
  |---:|---:|---:|---:|---:|
  | 2019 | 738 | 21 | 10 | 18 |
  | 2020 | 629 | 65 | 53 | 61 |
  | 2021 | 608 | 37 | 25 | 33 |
  | 2022 | 550 | 46 | 33 | 42 |
  | 2023 | 473 | 90 | 77 | 86 |
  | 2024 | 501 | 33 | 22 | 30 |

  Each value is the summary-row count; the distinct-monitor count matched it in every year-category group. Result data: [CSV export](../queries/bao_nguyen/Basis_Query_1_Count_records_by_event_treatment_result.csv).
- **Insight:** Most selected annual summaries use the `No Events` treatment, while event-included and event-excluded comparisons are available for a smaller set of monitor-years. This difference in coverage is important when interpreting later comparisons.
- **SQL:** [Basis_Query_1_Count_records_by_event_treatment.sql](../queries/bao_nguyen/Basis_Query_1_Count_records_by_event_treatment.sql)

#### Basic Query 2 — Average PM2.5 by Event Treatment

- **Question:** What was the average annual PM2.5 concentration under each event-treatment category?
- **Approach:** Filter comparable annual summaries, group by year and event treatment, and calculate the average arithmetic mean and average exceptional-data count.
- **Result:** The first table gives average PM2.5 concentration (µg/m³). The second reports distinct monitor counts and average exceptional-data counts for the same year-category groups.

  | Year | Events Included (µg/m³) | Events Excluded (µg/m³) | Concurred Events Excluded (µg/m³) | No Events (µg/m³) |
  |---:|---:|---:|---:|---:|
  | 2019 | 8.858 | 8.243 | 9.781 | 7.547 |
  | 2020 | 10.480 | 8.626 | 10.757 | 7.958 |
  | 2021 | 9.726 | 8.463 | 10.285 | 8.320 |
  | 2022 | 9.204 | 8.122 | 9.568 | 7.504 |
  | 2023 | 9.398 | 8.413 | 9.548 | 8.468 |
  | 2024 | 8.389 | 7.809 | 8.762 | 7.366 |

  Each cell below shows distinct monitor count / average exceptional-data count.

  | Year | Events Included | Events Excluded | Concurred Events Excluded | No Events |
  |---:|---:|---:|---:|---:|
  | 2019 | 21 / 45.52 | 10 / 0.00 | 18 / 45.50 | 738 / 0.00 |
  | 2020 | 65 / 18.26 | 53 / 0.00 | 61 / 17.26 | 629 / 0.00 |
  | 2021 | 37 / 32.54 | 25 / 0.00 | 33 / 31.52 | 608 / 0.00 |
  | 2022 | 46 / 30.41 | 33 / 0.00 | 42 / 27.64 | 550 / 0.00 |
  | 2023 | 90 / 17.08 | 77 / 0.00 | 86 / 15.21 | 473 / 0.00 |
  | 2024 | 33 / 35.30 | 22 / 0.00 | 30 / 34.87 | 501 / 0.00 |

  Result data: [CSV export](../queries/bao_nguyen/Basis_Query_2_Compare_average_PM2.5_by_treatment_result.csv).
- **Insight:** Event-included averages were generally higher than event-excluded and no-event averages. However, the categories do not contain the same number of monitor summaries, so the results should be treated as descriptive comparisons rather than a balanced experiment.
- **SQL:** [Basis_Query_2_Compare_average_PM2.5_by_treatment.sql](../queries/bao_nguyen/Basis_Query_2_Compare_average_PM2.5_by_treatment.sql)

#### Advanced Query 1 — Monitor-Level Event Sensitivity

- **Question:** How do annual PM2.5 means compare when exceptional events are included versus excluded for the same monitor and year?
- **Approach:** Create the `event_sensitivity` view using conditional aggregation. `CASE` expressions place event-treatment values into separate columns, and the query calculates `mean_events_included - mean_events_excluded` for each monitor-year. The `HAVING` clause keeps only comparisons with valid values for both treatments.
- **Result:** The view returned 220 monitor-year comparisons from 2019 through 2024.

  | Year | Paired monitor-year comparisons |
  |---:|---:|
  | 2019 | 10 |
  | 2020 | 53 |
  | 2021 | 25 |
  | 2022 | 33 |
  | 2023 | 77 |
  | 2024 | 22 |
  | **Total** | **220** |

  The largest difference was monitor 244 in 2020: 32.614 µg/m³ with events included versus 13.520 µg/m³ with events excluded, a difference of 19.094 µg/m³.
- **Insight:** Exceptional-event treatment affected monitors differently. Most differences were positive, but the size of the difference varied substantially across monitor locations and years.
- **SQL:** [Advance_Query_1_event_sensitivity.sql](../queries/bao_nguyen/Advance_Query_1_event_sensitivity.sql)
- **Result:** [Advance_Query_1_event_sensitivity_result.csv](../queries/bao_nguyen/Advance_Query_1_event_sensitivity_result.csv)
- **Dashboard:** Source view for Views 07 and 08.

#### Advanced Query 2 — Event Impact by Year

- **Question:** How large was the average exceptional-event impact in each year?
- **Approach:** Reuse the `event_sensitivity` view, group monitor-level differences by year, and calculate the average difference, standard deviation, comparable-monitor count, and average percentage change.
- **Result:** The summary table shows the average included/excluded means and their difference by year.

  | Year | Comparable monitors | Included mean (µg/m³) | Excluded mean (µg/m³) | Difference (µg/m³) |
  |---:|---:|---:|---:|---:|
  | 2019 | 10 | 9.305 | 8.243 | 1.062 |
  | 2020 | 53 | 10.996 | 8.626 | 2.370 |
  | 2021 | 25 | 10.130 | 8.463 | 1.667 |
  | 2022 | 33 | 9.524 | 8.122 | 1.402 |
  | 2023 | 77 | 9.446 | 8.413 | 1.033 |
  | 2024 | 22 | 8.772 | 7.809 | 0.962 |

  The largest average percentage change occurred in 2020 at 30.41%.
- **Insight:** 2020 had the strongest overall event-treatment sensitivity. Its standard deviation was also the highest at 3.363, showing that the effect varied widely across monitors. The number of comparable monitors differed by year, so this is not a balanced-panel comparison.
- **SQL:** [Advance_Query_2_event_impact_by_year.sql](../queries/bao_nguyen/Advance_Query_2_event_impact_by_year.sql)
- **Result:** [Advance_Query_2_event_impact_by_year_result.csv](../queries/bao_nguyen/Advance_Query_2_event_impact_by_year_result.csv)
- **Dashboard:** View 07 — Exceptional-Event Impact by Year.

#### Advanced Query 3 — Top Event-Sensitive Monitors

- **Question:** Which monitors were most sensitive to exceptional-event treatment in each year?
- **Approach:** Join the `event_sensitivity` view to `monitor` and `site`, then use `ROW_NUMBER()` with `PARTITION BY summary_year` to rank monitors by the absolute included-versus-excluded difference. The query returns the top ten monitors per year.
- **Result:** The query returned 60 rows, with ten monitors ranked for each year. This table shows the highest-ranked monitor in each year.

  | Year | Top monitor | State | Difference (µg/m³) | Exceptional days included |
  |---:|---:|:---:|---:|---:|
  | 2019 | 52 | 02 | 4.402 | 22 |
  | 2020 | 244 | 06 | 19.094 | 3 |
  | 2021 | 1358 | 32 | 6.702 | 4 |
  | 2022 | 51 | 02 | 5.892 | 9 |
  | 2023 | 1023 | 24 | 2.913 | 1 |
  | 2024 | 649 | 16 | 3.526 | 18 |
- **Insight:** The most sensitive monitor changed across years. Exceptional-event sensitivity was concentrated in particular monitor-years rather than being uniform across all locations.
- **SQL:** [Advance_Query_3_top_sensitive_monitors.sql](../queries/bao_nguyen/Advance_Query_3_top_sensitive_monitors.sql)
- **Result:** [Advance_Query_3_top_sensitive_monitors_result.csv](../queries/bao_nguyen/Advance_Query_3_top_sensitive_monitors_result.csv)
- **Dashboard:** View 08 — Most Event-Sensitive Monitors.

#### Advanced Query 4 — Event Impact on Means, Percentiles, and Maximums

- **Question:** Does exceptional-event treatment affect only the annual mean, or does it also affect high-end measures such as the 95th percentile and maximum value?
- **Approach:** Use a CTE and conditional aggregation to place included and excluded values for `arithmetic_mean`, `percentile_95`, and `first_max_value` into separate columns. The final query calculates the difference for each measure.
- **Result:** The query produced 220 complete monitor-year comparisons.

  | Measure | Largest included-minus-excluded difference | Monitor-year |
  |---|---:|---|
  | Annual mean | 19.094 µg/m³ | Monitor 244, 2020 |
  | 95th percentile | 120.000 µg/m³ | Monitor 220, 2020 |
  | First maximum value | 417.100 µg/m³ | Monitor 244, 2020 |

  Result data: [CSV export](../queries/bao_nguyen/Advance_Query_4_Compare_means_percentiles_and_maximums_result.csv).
- **Insight:** Exceptional-event treatment can affect multiple parts of the annual distribution, not only the arithmetic mean. The large percentile and maximum differences show that event treatment can have an especially strong effect on high-end readings.
- **SQL:** [Advance_Query_4_Compare_means_percentiles_and_maximums.sql](../queries/bao_nguyen/Advance_Query_4_Compare_means_percentiles_and_maximums.sql)

#### Advanced Query 5 — Event Sensitivity by Site Setting

- **Question:** Which site settings showed the greatest average sensitivity to exceptional-event treatment in each year?
- **Approach:** Join the `event_sensitivity` view to the monitor and site tables, group the differences by year and `location_setting`, and use `DENSE_RANK()` to rank site settings within each year.
- **Result:** The highest-sensitivity site setting changed by year.

  | Year | Highest-sensitivity setting | Average difference (µg/m³) | Comparable monitors |
  |---:|---|---:|---:|
  | 2019 | Suburban | 1.493 | 4 |
  | 2020 | Urban and center city | 3.069 | 18 |
  | 2021 | Rural | 2.116 | 3 |
  | 2022 | Rural | 2.540 | 2 |
  | 2023 | Urban and center city | 1.113 | 37 |
  | 2024 | Rural | 2.287 | 3 |

  Result data: [CSV export](../queries/bao_nguyen/Advance_Query_5_Compare_sensitivity_by_site_setting_result.csv).
- **Insight:** The site setting with the greatest event sensitivity changed across years. Results based on very small groups, such as the 2024 rural comparison, should be interpreted cautiously because a few monitors can strongly affect the average.
- **SQL:** [Advance_Query_5_Compare_sensitivity_by_site_setting.sql](../queries/bao_nguyen/Advance_Query_5_Compare_sensitivity_by_site_setting.sql)


### 6.3 Geographic and Site-setting Differences — Audrey Wu

#### Basic Query 1 — Average PM2.5 by Site Setting

- **Question:** How do annual PM2.5 averages differ between urban, suburban, and rural monitoring sites?
- **Approach:** Join `annual_monitor_summary` to `monitor` and `site`, filter comparable PM2.5 records, group by `location_setting`, and calculate the average PM2.5.
- **Result:** Urban and center-city sites averaged 8.022 µg/m³, suburban sites averaged 7.966 µg/m³, and rural sites averaged 6.895 µg/m³.
- **Insight:** These are averages for monitored locations; they do not represent population-weighted exposure.
- **SQL:** [`basic_1_average_by_site_setting.sql`](../queries/audrey_wu/basic_1_average_by_site_setting.sql)
- **Result:** [`basic_1_average_by_site_setting.png`](../queries/audrey_wu/audrey_query_results/basic_1_average_by_site_setting.png)
- **Dashboard:** View 03 — Average PM2.5 by Site Setting.

#### Basic Query 2 — Average PM2.5 by State

- **Question:** Which states or areas had the highest and lowest average annual PM2.5?
- **Approach:** Join annual summaries to monitor and site tables, group the filtered records by state code, and calculate the average annual PM2.5.
- **Result:** State 06 had the highest average at 10.013 µg/m³. State 15 had the lowest average at 3.425 µg/m³.
- **Insight:** State 06 had the highest average and state 15 the lowest; monitor counts and locations varied across states.
- **SQL:** [`basic_2_average_by_state.sql`](../queries/audrey_wu/basic_2_average_by_state.sql)
- **Results:** [`basic_2_average_by_state_1.png`](../queries/audrey_wu/audrey_query_results/basic_2_average_by_state_1.png), [`basic_2_average_by_state_2.png`](../queries/audrey_wu/audrey_query_results/basic_2_average_by_state_2.png)

#### Advanced Query 1 — State versus National Average

- **Question:** Which states were above or below the national annual average each year?
- **Approach:** Use CTEs to calculate state-year averages and national yearly averages, then calculate each state’s difference from the national average.
- **Result:** The largest positive difference occurred in Oregon in 2020, which was 6.230 µg/m³ above the national average. Other high state averages included Alaska in 2019, California in 2021 and 2022, Washington, DC in 2023, and Texas in 2024.
- **Insight:** The largest gap was 6.230 µg/m³ above the national average in Oregon in 2020; the leading state or area changed across years.
- **SQL:** [`advanced_1_state_vs_national_average.sql`](../queries/audrey_wu/advanced_1_state_vs_national_average.sql)
- **Results:** [`advanced_1_state_vs_national_average_1.png`](../queries/audrey_wu/audrey_query_results/advanced_1_state_vs_national_average_1.png), [`advanced_1_state_vs_national_average_2.png`](../queries/audrey_wu/audrey_query_results/advanced_1_state_vs_national_average_2.png), [`advanced_1_state_vs_national_average_3.png`](../queries/audrey_wu/audrey_query_results/advanced_1_state_vs_national_average_3.png), [`advanced_1_state_vs_national_average_4.png`](../queries/audrey_wu/audrey_query_results/advanced_1_state_vs_national_average_4.png), [`advanced_1_state_vs_national_average_5.png`](../queries/audrey_wu/audrey_query_results/advanced_1_state_vs_national_average_5.png), [`advanced_1_state_vs_national_average_6.png`](../queries/audrey_wu/audrey_query_results/advanced_1_state_vs_national_average_6.png), [`advanced_1_state_vs_national_average_7.png`](../queries/audrey_wu/audrey_query_results/advanced_1_state_vs_national_average_7.png)

#### Advanced Query 2 — Site-setting Averages by Year

- **Question:** How did annual PM2.5 averages change over time for urban, suburban, and rural sites?
- **Approach:** Filter comparable annual PM2.5 records, group them by year and site setting, and calculate the average for each group.
- **Result:** Rural sites remained lowest in every year. Urban and center-city sites reached 8.678 µg/m³ in 2023, suburban sites reached 8.599 µg/m³ in 2023, and rural sites reached their highest value in 2023 at 7.382 µg/m³.
- **Insight:** Site-setting differences persisted throughout 2019–2024, with rural monitoring locations generally reporting lower averages than urban and suburban locations.
- **SQL:** [`advanced_2_site_setting_by_year.sql`](../queries/audrey_wu/advanced_2_site_setting_by_year.sql)
- **Result:** [`advanced_2_site_setting_by_year.png`](../queries/audrey_wu/audrey_query_results/advanced_2_site_setting_by_year.png)
- **Dashboard:** View 04 — Site-setting Trends Over Time.

#### Advanced Query 3 — Highest State or Area Each Year

- **Question:** Which state or area had the highest average annual PM2.5 each year from 2019 through 2024?
- **Approach:** Use three CTEs: `filtered_annual` selects comparable records, `state_year_averages` calculates state-year averages, and `yearly_maximums` identifies the maximum average for each year.
- **Result:** Alaska ranked highest in 2019 at 10.700 µg/m³, Oregon in 2020 at 14.188, California in 2021 and 2022 at 10.942 and 9.609, Washington, DC in 2023 at 10.092, and Texas in 2024 at 9.862.
- **Insight:** The highest-average state or area changed across years. These are monitor averages, not population-weighted exposure estimates.
- **SQL:** [`advanced_3_highest_state_each_year.sql`](../queries/audrey_wu/advanced_3_highest_state_each_year.sql)
- **Result:** [`advanced_3_highest_state_each_year.png`](../queries/audrey_wu/audrey_query_results/advanced_3_highest_state_each_year.png)

#### Advanced Query 4 — Site-setting Change from 2019 to 2024

- **Question:** Which site setting changed the most between 2019 and 2024?
- **Approach:** Use CTEs to calculate separate 2019 and 2024 averages for each site setting, then calculate absolute and percentage changes.
- **Result:** Rural sites had the largest decrease, falling by 0.305 µg/m³, or 4.50%. Urban and center-city sites decreased by 0.196 µg/m³, while suburban sites decreased by 0.125 µg/m³.
- **Insight:** Rural sites had the largest percentage decrease, while all three categories ended below their 2019 averages.
- **SQL:** [`advanced_4_site_setting_change.sql`](../queries/audrey_wu/advanced_4_site_setting_change.sql)
- **Result:** [`advanced_4_site_setting_change.png`](../queries/audrey_wu/audrey_query_results/advanced_4_site_setting_change.png)

#### Advanced Query 5 — Highest Site Setting within Each State

- **Question:** Which site setting had the highest average PM2.5 within each state or area?
- **Approach:** Use CTEs to calculate averages by state and site setting, find the maximum setting average within each state, and return the setting with the highest value.
- **Result:** Urban and center-city sites were the highest setting in most states and areas. The highest state-setting combination was urban and center-city sites in Oregon, with an average of 10.766 µg/m³.
- **Insight:** Urban and center-city sites most often led within a state, though the leading setting varied by state.
- **SQL:** [`advanced_5_state_setting_comparison.sql`](../queries/audrey_wu/advanced_5_state_setting_comparison.sql)
- **Results:** [`advanced_5_state_setting_comparison_1.png`](../queries/audrey_wu/audrey_query_results/advanced_5_state_setting_comparison_1.png), [`advanced_5_state_setting_comparison_2.png`](../queries/audrey_wu/audrey_query_results/advanced_5_state_setting_comparison_2.png)

### 6.4 Daily Extremes and Seasonal Patterns — Yanyu Zhu

The seven queries analyze 2024 daily PM2.5 observations using the stated filters. Their SQL is listed in Appendix A and in [`Yanyu_PM25_Queries.sql`](../queries/yanyu_zhu/final_queries/Yanyu_PM25_Queries.sql).

#### Basic Query 1 — Monthly Reading Coverage

- **Question:** How many valid PM2.5 readings and monitors were recorded in each month of 2024?
- **Approach:** Join daily observations to monitor data, filter for PM2.5 24-hour readings with non-null arithmetic means in 2024, and group by month.
- **SQL:** [Yanyu_PM25_Queries.sql, Basic Query 1](../queries/yanyu_zhu/final_queries/Yanyu_PM25_Queries.sql)
- **Result:** There were 59,782 valid readings. March had the most readings, with 5,372; February had the fewest, with 4,575.
- **Insight:** March had 797 more valid readings than February, so the monthly averages are based on unequal sample sizes.
- **Result screenshot:** [`basic1_monthly_reading_coverage.png`](../queries/yanyu_zhu/final_queries/yanyu_query_results/basic1_monthly_reading_coverage.png)

#### Basic Query 2 — Highest Daily PM2.5 Readings

- **Question:** Which monitor-days had the highest daily PM2.5 readings in 2024?
- **Approach:** Join daily observations to monitor and site data, apply the 2024 PM2.5 24-hour filters, and sort readings from highest to lowest.
- **SQL:** [Yanyu_PM25_Queries.sql, Basic Query 2](../queries/yanyu_zhu/final_queries/Yanyu_PM25_Queries.sql)
- **Result:** The highest reading was 237.300 µg/m³ on June 30, 2024, at monitor 50 in Fairbanks, Alaska.
- **Insight:** The maximum is a single monitor-day extreme; it should not be read as a typical value for Fairbanks or Alaska.
- **Result screenshot:** [`basic2_highest_daily_pm25.png`](../queries/yanyu_zhu/final_queries/yanyu_query_results/basic2_highest_daily_pm25.png)

#### Advanced Query 1 — Top States by Monthly Average

- **Question:** Which states had the highest average daily PM2.5 in each month of 2024?
- **Approach:** Use CTEs to calculate monthly state averages and rank states within each month, returning the top three.
- **SQL:** [Yanyu_PM25_Queries.sql, Advanced Query 1](../queries/yanyu_zhu/final_queries/Yanyu_PM25_Queries.sql)
- **Result:** State 02 ranked first in January, with an average of 18.722 µg/m³, and in June, with 20.745 µg/m³. State 16 ranked first in July, with 15.503 µg/m³. The table gives the top-ranked state for every month.

  | Month | Leading state code | Readings | Average PM2.5 (µg/m³) |
  |---|:---:|---:|---:|
  | January | 02 | 108 | 18.722 |
  | February | 02 | 96 | 16.380 |
  | March | 31 | 48 | 8.723 |
  | April | 48 | 73 | 9.521 |
  | May | 48 | 76 | 15.118 |
  | June | 02 | 102 | 20.745 |
  | July | 16 | 145 | 15.503 |
  | August | 16 | 148 | 13.528 |
  | September | 06 | 473 | 11.457 |
  | October | 06 | 452 | 12.034 |
  | November | 06 | 467 | 10.749 |
  | December | 06 | 458 | 20.170 |
- **Insight:** The state with the highest monthly average varied across the year. The saved screenshot shows the first eight months; this table includes the leading state for all 12 months.

- **Result screenshot:** [`advanced6_top_states_by_month.png`](../queries/yanyu_zhu/final_queries/yanyu_query_results/advanced6_top_states_by_month.png)

#### Advanced Query 2 — Extreme-reading Share by State

- **Question:** Which states had the highest percentage of readings above the calculated extreme threshold?
- **Approach:** Calculate a national threshold using the mean plus population standard deviation, then use conditional aggregation to find each state’s share of readings above it.
- **SQL:** [Yanyu_PM25_Queries.sql, Advanced Query 2](../queries/yanyu_zhu/final_queries/Yanyu_PM25_Queries.sql)
- **Result:** State 06 had the highest extreme-reading share at 23.54%, followed by state 02 at 19.97% and state 16 at 19.88%.
- **Insight:** State 06 led by share, which adjusts for the total number of readings; raw counts answer a different question and also reflect monitoring coverage.
- **Result screenshot:** [`advanced7_extreme_share_by_state.png`](../queries/yanyu_zhu/final_queries/yanyu_query_results/advanced7_extreme_share_by_state.png)

#### Advanced Query 3 — Daily Extremes by State

- **Question:** Which states recorded the most unusually high daily PM2.5 readings in 2024?
- **Approach:** Calculate the national extreme threshold as the mean plus population standard deviation, then count readings above that threshold by state.
- **SQL:** [Yanyu_PM25_Queries.sql, Advanced Query 3](../queries/yanyu_zhu/final_queries/Yanyu_PM25_Queries.sql)
- **Result:** State 06 had the most extreme readings, with 1,339 readings across 241 days. Its maximum PM2.5 reading was 127.600 µg/m³.
- **Insight:** State 06 had the highest raw count of readings above the threshold. Raw counts can be affected by differences in monitoring coverage.
- **Result screenshot:** [`advanced3_daily_extremes_by_state.png`](../queries/yanyu_zhu/final_queries/yanyu_query_results/advanced3_daily_extremes_by_state.png). This query also informs Dashboard View 06.

#### Advanced Query 4 — Monthly Seasonal Pattern

- **Question:** Which months had average daily PM2.5 above the 2024 annual average?
- **Approach:** Calculate the 2024 annual average in a subquery, group valid daily readings by month, and compare each monthly average with the annual average using `CASE`.
- **SQL:** [Yanyu_PM25_Queries.sql, Advanced Query 4](../queries/yanyu_zhu/final_queries/Yanyu_PM25_Queries.sql)
- **Result:** The annual average was 7.631 µg/m³. January, June, July, August, October, and December were above it. July had the highest monthly average, at 9.445 µg/m³.
- **Insight:** Above-average months included both summer (June–August) and winter (January, October, December), rather than one continuous season.
- **Result screenshot:** [`advanced4_monthly_seasonal_pattern.png`](../queries/yanyu_zhu/final_queries/yanyu_query_results/advanced4_monthly_seasonal_pattern.png). This query also informs Dashboard View 05.

#### Advanced Query 5 — Monitor-specific Daily Outliers

- **Question:** Which monitor-days were unusually high compared with each monitor’s own 2024 average?
- **Approach:** Use a derived table to calculate each monitor’s 2024 average and population standard deviation, then identify readings more than two standard deviations above that monitor’s average.
- **SQL:** [Yanyu_PM25_Queries.sql, Advanced Query 5](../queries/yanyu_zhu/final_queries/Yanyu_PM25_Queries.sql)
- **Result:** The highest standardized outlier was 76.900 µg/m³ in Albuquerque at monitor 1423, with a score of approximately 15.11. The next highest was 237.300 µg/m³ in Fairbanks, with a score of approximately 14.92.
- **Insight:** The two highest standardized outliers came from different monitors, showing that the largest concentration and the most unusual monitor-relative reading are not the same measure.
- **Result screenshot:** [`advanced5_monitor_daily_outliers.png`](../queries/yanyu_zhu/final_queries/yanyu_query_results/advanced5_monitor_daily_outliers.png)


## 7. Interactive Dashboard

### 7.1 Dashboard Purpose

The dashboard connects the SQL results to the project questions by presenting monthly averages, annual comparisons, extreme-reading counts, and location rankings in interactive charts. The application retrieves current results from MySQL when the dashboard is requested.

### 7.2 Technical Architecture

MySQL database → PyMySQL connection → Flask application → Chart visualizations

### 7.3 Dashboard Views

| View | Title | Query Source | Main Insight |
|---|---|---|---|
| 01 | Stable-Panel Annual PM2.5 Trend | Arin, Advanced Query 1: stable-panel trend | The 248-monitor panel average peaked at 8.666 µg/m³ in 2023, then fell to 7.430 µg/m³ in 2024. |
| 02 | Highest Annual Monitor Readings | Arin, Advanced Query 2: top monitors by year | The highest-reading monitor varies by year; the selector compares the top 10 monitor-level annual means for each year. |
| 03 | Average PM2.5 by Site Setting | Audrey, Basic Query 1: average by site setting | Urban and center-city sites had the highest overall averages, while rural sites had the lowest. |
| 04 | Site-Setting Trends Over Time | Audrey, Advanced Query 2: site setting by year | Rural sites remained lower than urban and suburban sites across the six-year period. |
| 05 | Daily PM2.5 Readings by Month | Yanyu, Advanced Query 4: monthly seasonal pattern | Six months were above the 2024 annual average of 7.631 µg/m³; July was highest at 9.445 µg/m³. |
| 06 | Daily Extremes by Location | Yanyu, Advanced Query 3: daily extremes by state | State 06 had the most readings above the extreme threshold: 1,339 readings across 241 days. |
| 07 | Exceptional-Event Impact by Year | Bao, Advanced Query 2: event impact by year; uses the view created by Advanced Query 1 | The largest average included-versus-excluded difference was 2.370 µg/m³ in 2020. |
| 08 | Most Event-Sensitive Monitors | Bao, Advanced Query 3: top sensitive monitors; uses the view created by Advanced Query 1 | Monitor 244 had the largest saved monitor-level difference in 2020: 19.094 µg/m³. |

### 7.4 Dashboard Screenshots

#### View 01 — Stable-Panel Annual PM2.5 Trend
![View 01 dashboard screenshot](../dashboard/dashboard_screenshots/view1.png)

#### View 02 — Highest Annual Monitor Readings/switch years
![View 02 dashboard screenshot](../dashboard/dashboard_screenshots/view2.png)

![View 02 with 2022 selected](../dashboard/dashboard_screenshots/view2-2.png)


#### View 03 — Average PM2.5 by Site Setting
![View 03 dashboard screenshot](../dashboard/dashboard_screenshots/view3.png)

#### View 04 — Site-Setting Trends Over Time
![View 04 dashboard screenshot](../dashboard/dashboard_screenshots/view4.png)

#### View 05 — Daily PM2.5 Readings by Month
![View 05 dashboard screenshot](../dashboard/dashboard_screenshots/view5.png)

#### View 06 — Daily Extremes by Location
![View 06 dashboard screenshot](../dashboard/dashboard_screenshots/view6.png)

#### View 07 — Exceptional-Event Impact by Year
![View 07 dashboard screenshot](../dashboard/dashboard_screenshots/view7.png)

#### View 08 — Most Event-Sensitive Monitors/switch years
![View 08 dashboard screenshot](../dashboard/dashboard_screenshots/view8.png)
![View 08 with 2020 selected](../dashboard/dashboard_screenshots/view8-2.png)

## 8. Conclusion and Future Work

### 8.1 Main Findings

The stable-panel analysis tracks the same 248 monitors that meet the project’s 75% observation-coverage threshold in every year from 2019 through 2024. Their equal-monitor annual average was 7.640 µg/m³ in 2019, peaked at 8.666 in 2023, and was 7.430 in 2024. In the exceptional-event comparison, the largest yearly average difference between included and excluded event treatments was 2.370 µg/m³ in 2020; the largest monitor-level difference in the saved results was 19.094 µg/m³ for monitor 244 in 2020. For 2024 daily observations, six months were above the annual average of 7.631 µg/m³, with July highest at 9.445 µg/m³. State 06 had the largest raw count of readings above the project-defined extreme threshold. These results describe monitor summaries and observed readings; unequal monitoring coverage means raw state counts are not a direct comparison of population exposure or overall state air quality.

### 8.2 Limitations

Monitor coverage and observation counts vary across states and years, and state-level results are reported by code. Daily averages do not represent individual exposure or population-weighted air quality. The analysis is descriptive and does not identify causes.

### 8.3 Future Work

Extend the daily records beyond 2024 to test whether seasonal patterns persist, pair monitor results with meteorology and emissions context, and use population-weighted measures to account for uneven monitor placement.

## 9. References and AI Use

### 9.1 References

- MySQL. (n.d.). *MySQL 8.0 reference manual*. Retrieved December 3, 2026, from https://dev.mysql.com/doc/refman/8.0/en/
- Pallets Projects. (2024). *Flask* (Version 3.1.0) [Computer software]. PyPI. https://pypi.org/project/Flask/3.1.0/
- PyMySQL. (2024). *PyMySQL* (Version 1.1.1) [Computer software]. PyPI. https://pypi.org/project/PyMySQL/1.1.1/
- U.S. Environmental Protection Agency. (n.d.-a). *Particulate matter (PM) basics*. Retrieved December 3, 2026, from https://www.epa.gov/pm-pollution/particulate-matter-pm-basics
- U.S. Environmental Protection Agency. (n.d.-b). *AirData website file download page*. Retrieved December 3, 2026, from https://aqs.epa.gov/aqsweb/airdata/download_files.html
### 9.2 AI Use Acknowledgement

The team used AI tools for brainstorming, clarifying SQL concepts, troubleshooting code, and editing documentation. Team members reviewed AI-generated suggestions and verified the final queries and reported results using the project files and query outputs.

## 10. Appendices

Appendix A contains the SQL listings referenced in Section 6. Appendix B contains the required collaboration evidence.

### Appendix A. Complete SQL listings

The compiled report reproduces all 28 member queries. Editable source files are organized by member in the four `queries/` folders.

### Appendix B. Team contribution history

The screenshots below are from the [public GitHub commit history](https://github.com/aringadre76/data201project/commits/main/). They show commits from Arin (`aringadre76`), Bao (`baonguyen-sjsu`), Yanyu (`yanyuzhu01`), and Audrey. Audrey’s Git author field appears as `your name` on query-related commits and as `aaudreywu` on another commit; the commit subjects identify her query and report work. Author labels, subjects, dates, and commit IDs show the sequence of edits.

![Screenshot of recent commits in the public GitHub repository](collaboration-commit-history.png)

![Screenshot of project commits showing Arin and Bao contributions](collaboration-commit-history-earlier.png)

![Screenshot showing Audrey's account and query-related commits labeled “your name”](collaboration-commit-history-audrey.png)
