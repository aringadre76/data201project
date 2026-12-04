# DATA 201 Group Project Technical Report

**Project title:** Multi-Year Trends, Exceptional Events, and Daily PM2.5 Patterns in EPA AQS Data
**Course:** DATA 201  
**Group:** Group 5  
**Team members:** Arin Gadre, Audrey Wu, Bao Nguyen, Yanyu Zhu  
**Repository:** https://github.com/aringadre76/data201project  
**Dashboard:** Local development URL: `http://127.0.0.1:5002/`


## 1. Abstract

This project analyzes U.S. Environmental Protection Agency Air Quality System (EPA AQS) PM2.5 data (parameter code 88101) using a normalized MySQL database and an interactive Flask dashboard. The dataset combines 2024 daily observations with annual monitor summaries from 2019 through 2024, linked to site and monitor metadata. The database contains 1,181 sites, 2,445 monitors, 740,924 daily observations, and 108,962 annual summary records. The team examined four topics: multi-year trends at stable monitors, exceptional-event sensitivity, geographic and site-setting differences, and daily extremes and seasonal patterns. SQL techniques include multi-table joins, aggregation, subqueries, CTEs, views, and window functions. For the daily analysis, 59,782 valid 24-hour observations were used; six months were above the 2024 annual average of 7.631 µg/m³, and July had the highest monthly average at 9.445 µg/m³. State code 06 had the largest count of readings above the project’s extreme threshold, with 1,339 readings across 241 days. The dashboard presents eight SQL-driven visualizations, two for each member. Monitor readings describe conditions at monitoring locations; they are not population-weighted exposure estimates and do not establish causation.

## 2. Introduction

### 2.1 Background

PM2.5 is fine particulate matter with a diameter of 2.5 micrometers or smaller. It is an important air-quality indicator because high concentrations may affect human health and environmental conditions. Examining daily extremes and seasonal patterns helps identify when and where unusually high readings occur.

Although EPA AQS provides extensive PM2.5 measurements, comparing trends, event treatment, geographic differences, and daily extremes requires combining multiple related tables and applying consistent filters. This project addresses that challenge by organizing the data in a normalized database and connecting the SQL analysis to an interactive dashboard.

### 2.2 Research Question

How do PM2.5 levels vary across time, location, site setting, and exceptional-event treatment in EPA AQS data? The project examines annual summaries from 2019–2024 and daily observations from 2024.

### 2.3 Project Goals

- Identify monthly and seasonal patterns in daily PM2.5 readings.
- Identify locations with unusually high PM2.5 readings.
- Compare groups of monitors, states, or sites using SQL-derived measures.
- Present the results in a dashboard that is easy to interpret.


## 3. Dataset and Data Processing

### 3.1 Dataset source and scope

The project uses EPA AQS AirData for PM2.5 (parameter code `88101`). It combines daily summary data for January 1–December 31, 2024, annual monitor summaries for 2019–2024, and site and monitor metadata. Daily observations and annual summaries have different grains and are stored in separate fact tables.

| Table | Scope | Rows | Columns |
|---|---|---:|---:|
| `site` | Selected monitoring sites | 1,181 | 26 |
| `monitor` | Selected PM2.5 monitors | 2,445 | 15 |
| `daily_observation` | Daily observations in 2024 | 740,924 | 15 |
| `annual_monitor_summary` | Annual summaries, 2019–2024 | 108,962 | 38 |

Source: [EPA AQS AirData](https://aqs.epa.gov/aqsweb/airdata/download_files.html). The original source ZIP files and checksums are preserved in `data/raw/`.

### 3.2 Cleaning and analysis filters

The preparation script filters the source files to PM2.5 parameter code `88101`, retains records that join to the selected site and monitor metadata, and writes blank source values as SQL `NULL` for import. Daily analyses use 24-hour observations with non-null arithmetic means in 2024. The monthly analysis uses 59,782 valid observations after those filters. Annual comparisons apply the stated standard, metric, duration, and event-treatment filters for each query; the specific filters are documented in the query files.

### 3.3 Data validation

The generated validation report records zero duplicate rows at the checked daily and annual source grains and zero misses when joining selected source records to site and monitor metadata. The report also records the balanced-panel comparison set used for the trend analysis: 248 monitors meet the 75% observation-coverage threshold in every year from 2019 through 2024. These checks are available in `data/normalized/generated/validation_report.json`.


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

### 4.3 Constraints

Primary keys uniquely identify each site, monitor, daily observation, and annual summary row. They do not by themselves prevent duplicate fact records with different surrogate IDs. The preparation validation checks duplicate daily and annual records at their source-defined grains; the current data has zero duplicates at those grains.

Foreign key constraints maintain referential integrity between sites, monitors, and measurement records. Unique constraints preserve the original EPA identifiers for sites and monitors. Required identifiers and measurement fields are defined as `NOT NULL` where appropriate, while optional blank values from the EPA source are stored as SQL `NULL`.

Daily observations and annual summaries are stored in separate tables because they have different time grains and summary definitions. They should not be joined using only `monitor_id` without additional date, year, standard, metric, and event filters.


### 4.4: Normalization

First Normal Form (1NF):
Each column stores one value per row. Rows have a primary key, and semicolon-separated source fields that are outside this project's scope are not stored as multi-value lists in the relational tables.

Second Normal Form (2NF):
The site table retains the complete source natural key (state_code, county_code, site_number). Monitor uniqueness is enforced by (site_id, parameter_code, poc), where site_id identifies the source site. Descriptive attributes are associated with those complete identifiers, rather than with only part of a composite identifier. The fact tables use single-column surrogate primary keys; their source-defined grains are monitor + date + duration + standard + event + method for daily rows, and monitor + year + duration + standard + metric + event + method for annual rows. The current data passes duplicate checks at those grains, but the fact-table grain combinations are not declared as unique constraints in the schema.

Third Normal Form (3NF):
Descriptive attributes are stored with the entity they describe: site locality and setting with site, monitor characteristics with monitor, and measurement statistics with their daily or annual fact row. The fact tables remain separate because their time grains and summary definitions differ. State and county names are not stored as repeated attributes; the state and county codes on the site identify the geographic area. These choices reduce repeated data and update anomalies while retaining source identifiers for traceability.

## 5. Database Setup and Loading

The project database is `aqs_pm25` and uses MySQL 8. To reproduce the setup from the repository root, run:

```bash
python3 scripts/prepare_aqs.py
mysql --local-infile=1 -u YOUR_MYSQL_USER -p < database/aqs_pm25_schema.sql
mysql --local-infile=1 -u YOUR_MYSQL_USER -p < data/normalized/generated/load_aqs.sql
mysql -u YOUR_MYSQL_USER -p aqs_pm25 < database/validate_aqs.sql
```

The preparation step creates the normalized CSV files and loader script from the preserved EPA ZIP files. The validation report records row counts, source-grain duplicate checks, metadata join checks, and the stable-monitor panel calculation. The dashboard uses Flask and PyMySQL to run SQL against MySQL when a page is requested. Local connection settings are supplied through `MYSQL_HOST`, `MYSQL_PORT`, `MYSQL_USER`, `MYSQL_PASSWORD`, and `MYSQL_DATABASE`; credentials should not be committed to the repository.

## 6. SQL Analysis and Results

Each query is summarized by its question, approach, result, insight, and visualization. Full SQL files and result screenshots are stored in each member's query folder.

### 6.1 Multi-year Trends at Stable Monitors — Arin Gadre

[Add Arin's seven query summaries here.]

### 6.2 Exceptional-event Sensitivity — Bao Nguyen

#### Basic Query 1 — Annual Records by Event Treatment

- **Question:** How many annual PM2.5 summaries and monitors are available for each event-treatment category by year?
- **Approach:** Filter the annual summaries to comparable PM2.5 records, group by `summary_year` and `event_type`, and count rows and distinct monitors.
- **Result:** `No Events` was the largest category in every year, with 738 records in 2019, 629 in 2020, 608 in 2021, 550 in 2022, 473 in 2023, and 501 in 2024. The event-specific categories contained substantially fewer records.
- **Insight:** Most selected annual summaries use the `No Events` treatment, while event-included and event-excluded comparisons are available for a smaller set of monitor-years. This difference in coverage is important when interpreting later comparisons.
- **SQL:** `basic_1_event_treatment_counts.sql`

#### Basic Query 2 — Average PM2.5 by Event Treatment

- **Question:** What was the average annual PM2.5 concentration under each event-treatment category?
- **Approach:** Filter comparable annual summaries, group by year and event treatment, and calculate the average arithmetic mean and average exceptional-data count.
- **Result:** In 2020, the average was 10.480 µg/m³ for `Events Included`, 8.626 µg/m³ for `Events Excluded`, and 7.958 µg/m³ for `No Events`. In 2024, the corresponding averages were 8.389, 7.809, and 7.366 µg/m³.
- **Insight:** Event-included averages were generally higher than event-excluded and no-event averages. However, the categories do not contain the same number of monitor summaries, so the results should be treated as descriptive comparisons rather than a balanced experiment.
- **SQL:** `basic_2_average_by_event_treatment.sql`

#### Advanced Query 1 — Monitor-Level Event Sensitivity

- **Question:** How do annual PM2.5 means compare when exceptional events are included versus excluded for the same monitor and year?
- **Approach:** Create the `event_sensitivity` view using conditional aggregation. `CASE` expressions place event-treatment values into separate columns, and the query calculates `mean_events_included - mean_events_excluded` for each monitor-year. The `HAVING` clause keeps only comparisons with valid values for both treatments.
- **Result:** The view returned 220 monitor-year comparisons from 2019 through 2024. The largest difference was monitor 244 in 2020: 32.614 µg/m³ with events included versus 13.520 µg/m³ with events excluded, a difference of 19.094 µg/m³.
- **Insight:** Exceptional-event treatment affected monitors differently. Most differences were positive, but the size of the difference varied substantially across monitor locations and years.
- **SQL:** `Advance_Query_1_event_sensitivity.sql`
- **Result:** `Advance_Query_1_event_sensitivity_result.csv`
- **Dashboard:** Source view for Views 07 and 08.

#### Advanced Query 2 — Event Impact by Year

- **Question:** How large was the average exceptional-event impact in each year?
- **Approach:** Reuse the `event_sensitivity` view, group monitor-level differences by year, and calculate the average difference, standard deviation, comparable-monitor count, and average percentage change.
- **Result:** The average included-versus-excluded difference was 1.062 µg/m³ in 2019, 2.370 in 2020, 1.667 in 2021, 1.402 in 2022, 1.033 in 2023, and 0.962 in 2024. The largest average percentage change occurred in 2020 at 30.41%.
- **Insight:** 2020 had the strongest overall event-treatment sensitivity. Its standard deviation was also the highest at 3.363, showing that the effect varied widely across monitors. The number of comparable monitors differed by year, so this is not a balanced-panel comparison.
- **SQL:** `Advance_Query_2_event_impact_by_year.sql`
- **Result:** `Advance_Query_2_event_impact_by_year_result.csv`
- **Dashboard:** View 07 — Exceptional-Event Impact by Year.

#### Advanced Query 3 — Top Event-Sensitive Monitors

- **Question:** Which monitors were most sensitive to exceptional-event treatment in each year?
- **Approach:** Join the `event_sensitivity` view to `monitor` and `site`, then use `ROW_NUMBER()` with `PARTITION BY summary_year` to rank monitors by the absolute included-versus-excluded difference. The query returns the top ten monitors per year.
- **Result:** The query returned 60 rows: ten monitors for each year. The largest ranked difference was monitor 244 in 2020 at 19.094 µg/m³. The top-ranked differences were 4.402 in 2019, 19.094 in 2020, 6.702 in 2021, 5.892 in 2022, 2.913 in 2023, and 3.526 in 2024.
- **Insight:** The most sensitive monitor changed across years. Exceptional-event sensitivity was concentrated in particular monitor-years rather than being uniform across all locations.
- **SQL:** `Advance_Query_3_top_sensitive_monitors.sql`
- **Result:** `Advance_Query_3_top_sensitive_monitors_result.csv`
- **Dashboard:** View 08 — Most Event-Sensitive Monitors.

#### Advanced Query 4 — Event Impact on Means, Percentiles, and Maximums

- **Question:** Does exceptional-event treatment affect only the annual mean, or does it also affect high-end measures such as the 95th percentile and maximum value?
- **Approach:** Use a CTE and conditional aggregation to place included and excluded values for `arithmetic_mean`, `percentile_95`, and `first_max_value` into separate columns. The final query calculates the difference for each measure.
- **Result:** The query produced 220 complete monitor-year comparisons. The largest mean difference was 19.094 µg/m³ for monitor 244 in 2020. The largest 95th-percentile difference was 120.000 µg/m³ for monitor 220 in 2020, and the largest first-maximum difference was 417.100 µg/m³ for monitor 244 in 2020.
- **Insight:** Exceptional-event treatment can affect multiple parts of the annual distribution, not only the arithmetic mean. The large percentile and maximum differences show that event treatment can have an especially strong effect on high-end readings.
- **SQL:** `advanced_4_event_impact_metrics.sql`

#### Advanced Query 5 — Event Sensitivity by Site Setting

- **Question:** Which site settings showed the greatest average sensitivity to exceptional-event treatment in each year?
- **Approach:** Join the `event_sensitivity` view to the monitor and site tables, group the differences by year and `location_setting`, and use `DENSE_RANK()` to rank site settings within each year.
- **Result:** In 2020, urban and center-city sites had the largest average difference at 3.069 µg/m³. In 2024, rural sites had the largest average difference at 2.287 µg/m³, but this result was based on only three comparable monitors. In 2023, urban and center-city sites ranked highest at 1.113 µg/m³.
- **Insight:** The site setting with the greatest event sensitivity changed across years. Results based on very small groups, such as the 2024 rural comparison, should be interpreted cautiously because a few monitors can strongly affect the average.
- **SQL:** `advanced_5_event_sensitivity_by_setting.sql`


### 6.3 Geographic and Site-setting Differences — Audrey Wu

#### Basic Query 1 — Average PM2.5 by Site Setting

- **Question:** How do annual PM2.5 averages differ between urban, suburban, and rural monitoring sites?
- **Approach:** Join `annual_monitor_summary` to `monitor` and `site`, filter comparable PM2.5 records, group by `location_setting`, and calculate the average PM2.5.
- **Result:** Urban and center-city sites averaged 8.022 µg/m³, suburban sites averaged 7.966 µg/m³, and rural sites averaged 6.895 µg/m³.
- **Insight:** Urban and center-city sites had the highest overall average, while rural sites had the lowest. These results describe monitoring locations and are not population-weighted exposure estimates.
- **SQL:** [`basic_1_average_by_site_setting.sql`](../queries/audrey_wu/basic_1_average_by_site_setting.sql)
- **Result:** [`basic_1_average_by_site_setting.png`](../queries/audrey_wu/audrey_query_results/basic_1_average_by_site_setting.png)
- **Dashboard:** View 03 — Average PM2.5 by Site Setting.

#### Basic Query 2 — Average PM2.5 by State

- **Question:** Which states or areas had the highest and lowest average annual PM2.5?
- **Approach:** Join annual summaries to monitor and site tables, group the filtered records by state code, and calculate the average annual PM2.5.
- **Result:** State 06 had the highest average at 10.013 µg/m³. State 15 had the lowest average at 3.425 µg/m³.
- **Insight:** Average PM2.5 differed across states and areas, although the number and location of monitors varied.
- **SQL:** [`basic_2_average_by_state.sql`](../queries/audrey_wu/basic_2_average_by_state.sql)
- **Results:** [`basic_2_average_by_state_1.png`](../queries/audrey_wu/audrey_query_results/basic_2_average_by_state_1.png), [`basic_2_average_by_state_2.png`](../queries/audrey_wu/audrey_query_results/basic_2_average_by_state_2.png)

#### Advanced Query 1 — State versus National Average

- **Question:** Which states were above or below the national annual average each year?
- **Approach:** Use CTEs to calculate state-year averages and national yearly averages, then calculate each state’s difference from the national average.
- **Result:** The largest positive difference occurred in Oregon in 2020, which was 6.230 µg/m³ above the national average. Other high state averages included Alaska in 2019, California in 2021 and 2022, Washington, DC in 2023, and Texas in 2024.
- **Insight:** State-level averages varied considerably from the national average across years. These differences show geographic variation but do not establish causation.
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
- **Insight:** The highest-average state or area changed across years. These are averages from monitoring locations, not population-weighted exposure estimates or evidence of causation.
- **SQL:** [`advanced_3_highest_state_each_year.sql`](../queries/audrey_wu/advanced_3_highest_state_each_year.sql)
- **Result:** [`advanced_3_highest_state_each_year.png`](../queries/audrey_wu/audrey_query_results/advanced_3_highest_state_each_year.png)

#### Advanced Query 4 — Site-setting Change from 2019 to 2024

- **Question:** Which site setting changed the most between 2019 and 2024?
- **Approach:** Use CTEs to calculate separate 2019 and 2024 averages for each site setting, then calculate absolute and percentage changes.
- **Result:** Rural sites had the largest decrease, falling by 0.305 µg/m³, or 4.50%. Urban and center-city sites decreased by 0.196 µg/m³, while suburban sites decreased by 0.125 µg/m³.
- **Insight:** All three site-setting categories decreased between 2019 and 2024, with the largest percentage decrease occurring among rural sites.
- **SQL:** [`advanced_4_site_setting_change.sql`](../queries/audrey_wu/advanced_4_site_setting_change.sql)
- **Result:** [`advanced_4_site_setting_change.png`](../queries/audrey_wu/audrey_query_results/advanced_4_site_setting_change.png)

#### Advanced Query 5 — Highest Site Setting within Each State

- **Question:** Which site setting had the highest average PM2.5 within each state or area?
- **Approach:** Use CTEs to calculate averages by state and site setting, find the maximum setting average within each state, and return the setting with the highest value.
- **Result:** Urban and center-city sites were the highest setting in most states and areas. The highest state-setting combination was urban and center-city sites in Oregon, with an average of 10.766 µg/m³.
- **Insight:** The site setting associated with the highest average differed across states, but urban and center-city locations were most frequently the highest category.
- **SQL:** [`advanced_5_state_setting_comparison.sql`](../queries/audrey_wu/advanced_5_state_setting_comparison.sql)
- **Results:** [`advanced_5_state_setting_comparison_1.png`](../queries/audrey_wu/audrey_query_results/advanced_5_state_setting_comparison_1.png), [`advanced_5_state_setting_comparison_2.png`](../queries/audrey_wu/audrey_query_results/advanced_5_state_setting_comparison_2.png)

### 6.4 Daily Extremes and Seasonal Patterns — Yanyu Zhu

The SQL for all seven queries is available in [`Yanyu_PM25_Queries.sql`](../queries/yanyu_zhu/final_queries/Yanyu_PM25_Queries.sql). The queries analyze 2024 daily PM2.5 observations using the project’s stated filters.

#### Basic Query 1 — Monthly Reading Coverage

- **Question:** How many valid PM2.5 readings and monitors were recorded in each month of 2024?
- **Approach:** Join daily observations to monitor data, filter for PM2.5 24-hour readings with non-null arithmetic means in 2024, and group by month.
- **Result:** There were 59,782 valid readings. March had the most readings, with 5,372; February had the fewest, with 4,575.
- **Insight:** Reading counts and monitor coverage varied by month.
- **Result screenshot:** [`basic1_monthly_reading_coverage.png`](../queries/yanyu_zhu/final_queries/yanyu_query_results/basic1_monthly_reading_coverage.png)

#### Basic Query 2 — Highest Daily PM2.5 Readings

- **Question:** Which monitor-days had the highest daily PM2.5 readings in 2024?
- **Approach:** Join daily observations to monitor and site data, apply the 2024 PM2.5 24-hour filters, and sort readings from highest to lowest.
- **Result:** The highest reading was 237.300 µg/m³ on June 30, 2024, at monitor 50 in Fairbanks, Alaska.
- **Insight:** The highest daily values occurred at particular monitor-days and locations.
- **Result screenshot:** [`basic2_highest_daily_pm25.png`](../queries/yanyu_zhu/final_queries/yanyu_query_results/basic2_highest_daily_pm25.png)

#### Advanced Query 1 — Top States by Monthly Average

- **Question:** Which states had the highest average daily PM2.5 in each month of 2024?
- **Approach:** Use CTEs to calculate monthly state averages and rank states within each month, returning the top three.
- **Result:** State 02 ranked first in January, with an average of 18.722 µg/m³, and in June, with 20.745 µg/m³. State 16 ranked first in July, with 15.503 µg/m³.
- **Insight:** The state with the highest monthly average varied across the year.
- **Result screenshot:** [`advanced6_top_states_by_month.png`](../queries/yanyu_zhu/final_queries/yanyu_query_results/advanced6_top_states_by_month.png)

#### Advanced Query 2 — Extreme-reading Share by State

- **Question:** Which states had the highest percentage of readings above the calculated extreme threshold?
- **Approach:** Calculate a national threshold using the mean plus population standard deviation, then use conditional aggregation to find each state’s share of readings above it.
- **Result:** State 06 had the highest extreme-reading share at 23.54%, followed by state 02 at 19.97% and state 16 at 19.88%.
- **Insight:** Ranking states by the percentage of extreme readings can differ from ranking them by the raw number of extremes.
- **Result screenshot:** [`advanced7_extreme_share_by_state.png`](../queries/yanyu_zhu/final_queries/yanyu_query_results/advanced7_extreme_share_by_state.png)

#### Advanced Query 3 — Daily Extremes by State

- **Question:** Which states recorded the most unusually high daily PM2.5 readings in 2024?
- **Approach:** Calculate the national extreme threshold as the mean plus population standard deviation, then count readings above that threshold by state.
- **Result:** State 06 had the most extreme readings, with 1,339 readings across 241 days. Its maximum PM2.5 reading was 127.600 µg/m³.
- **Insight:** State 06 had the highest raw count of readings above the threshold. Raw counts can be affected by differences in monitoring coverage.
- **Result screenshot:** [`advanced3_daily_extremes_by_state.png`](../queries/yanyu_zhu/final_queries/yanyu_query_results/advanced3_daily_extremes_by_state.png). This query also informs Dashboard View 06.

#### Advanced Query 4 — Monthly Seasonal Pattern

- **Question:** Which months had average daily PM2.5 above the 2024 annual average?
- **Approach:** Calculate the 2024 annual average in a subquery, group valid daily readings by month, and compare each monthly average with the annual average using `CASE`.
- **Result:** The annual average was 7.631 µg/m³. January, June, July, August, October, and December were above it. July had the highest monthly average, at 9.445 µg/m³.
- **Insight:** Monthly average PM2.5 varied across 2024, with six months above the annual average.
- **Result screenshot:** [`advanced4_monthly_seasonal_pattern.png`](../queries/yanyu_zhu/final_queries/yanyu_query_results/advanced4_monthly_seasonal_pattern.png). This query also informs Dashboard View 05.

#### Advanced Query 5 — Monitor-specific Daily Outliers

- **Question:** Which monitor-days were unusually high compared with each monitor’s own 2024 average?
- **Approach:** Use a derived table to calculate each monitor’s 2024 average and population standard deviation, then identify readings more than two standard deviations above that monitor’s average.
- **Result:** The highest standardized outlier was 76.900 µg/m³ in Albuquerque at monitor 1423, with a score of approximately 15.11. The next highest was 237.300 µg/m³ in Fairbanks, with a score of approximately 14.92.
- **Insight:** Comparing readings with each monitor’s own distribution identifies unusual values relative to that monitor’s typical readings.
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

The following screenshots show the eight interactive dashboard views.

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

The analysis is affected by missing data, unequal monitoring coverage, different numbers of observations between states, and the use of state codes. Daily averages also do not necessarily represent individual exposure or population-weighted air quality. Finally, the results describe associations and do not establish causation.

### 8.3 Future Work

Possible extensions include adding multiple years, using population-weighted measures, mapping monitor locations, comparing seasons across years, and adding more robust statistical or spatial analysis.

## 9. References and AI Use

### 9.1 References

- U.S. Environmental Protection Agency. “AirData: Pre-Generated Data Files.” https://aqs.epa.gov/aqsweb/airdata/download_files.html
- U.S. Environmental Protection Agency. “AirData Download Files Documentation.” https://aqs.epa.gov/aqsweb/airdata/FileFormats.html
- Oracle. “MySQL 8.0 Reference Manual.” https://dev.mysql.com/doc/refman/8.0/en/
- Pallets Projects. “Flask Documentation.” https://flask.palletsprojects.com/en/stable/
- PyMySQL Contributors. “PyMySQL Documentation.” https://pymysql.readthedocs.io/en/latest/
- Chart.js Contributors. “Chart.js Documentation.” https://www.chartjs.org/docs/latest/
- Mermaid Contributors. “Entity Relationship Diagram Documentation.” https://mermaid.js.org/syntax/entityRelationshipDiagram.html


### 9.2 AI Use Acknowledgement

The team used AI tools for brainstorming, clarifying SQL concepts, troubleshooting code, and editing documentation. Team members reviewed AI-generated suggestions and verified the final queries and reported results using the project files and query outputs.

## 10. Appendix

The following project materials are available in the repository:

- **Appendix A. SQL queries:** Query files are organized by member in `queries/arin_gadre/`, `queries/audrey_wu/`, `queries/bao_nguyen/`, and `queries/yanyu_zhu/`.
- **Appendix B. Database schema and ER diagram:** `database/aqs_pm25_schema.sql`, `database/AQS_PM25_ERD.md`, and `database/mermaid-ER-diagram.png`.
- **Appendix C. Data preparation and validation:** `scripts/prepare_aqs.py`, `database/validate_aqs.sql`, and the generated validation report at `data/normalized/generated/validation_report.json`.
- **Appendix D. Query result evidence:** Query result screenshots and CSV files are stored in the relevant member query folders. Arin’s SQLite fallback results are identified separately from MySQL results.
- **Appendix E. Dashboard source and screenshots:** Dashboard code is in `dashboard/app.py`, `dashboard/templates/dashboard.html`, and `dashboard/static/style.css`. Screenshots of the eight views are in `dashboard/dashboard_screenshots/`.
- **Appendix F. Team contribution history:** GitHub commit history is available at https://github.com/aringadre76/data201project/commits/main/.
