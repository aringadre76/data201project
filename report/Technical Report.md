# DATA 201 Group Project Technical Report

**Project title:** Daily Extremes and Seasonal Patterns in 2024 EPA PM2.5 Data  
**Course:** DATA 201  
**Group:** Group 5  
**Team members:** Arin Gadre, Audrey Wu, Bao Nguyen, Yanyu Zhu  
**Repository:** https://github.com/aringadre76/data201project  
**Dashboard:** Local development URL: `http://127.0.0.1:5002/`


## 1. Abstract

This project analyzes 2024 EPA Air Quality System (AQS) daily PM2.5 observations using a normalized MySQL database. The goal is to investigate monthly seasonal patterns and unusually high daily PM2.5 readings across monitoring locations. We cleaned and filtered the data and used SQL queries involving joins, aggregation, subqueries, CTEs, conditional aggregation, and window functions. The results show that the calculated 2024 annual average was 7.631, six months were above this baseline, and July had the highest monthly average at 9.445. State code 06 recorded the greatest number of extreme readings, with 1,339 readings across 241 days. The results are connected to an interactive Flask dashboard with eight planned visualizations. Overall, the project demonstrates how relational database design and SQL analysis can support the interpretation of environmental monitoring data.

## 2. Introduction

### 2.1 Background

PM2.5 is fine particulate matter with a diameter of 2.5 micrometers or smaller. It is an important air-quality indicator because high concentrations may affect human health and environmental conditions. Examining daily extremes and seasonal patterns helps identify when and where unusually high readings occur.

### 2.2 Research Question

Our project investigates daily PM2.5 extremes and seasonal patterns in 2024 EPA monitoring data.

### 2.3 Project Goals

- Identify monthly and seasonal patterns in daily PM2.5 readings.
- Identify locations with unusually high PM2.5 readings.
- Compare groups of monitors, states, or sites using SQL-derived measures.
- Present the results in a dashboard that is easy to interpret.

## 3. Dataset and Data Processing

### 3.1 Dataset Source

**Source:** EPA Air Quality System (AQS) daily PM2.5 data  
**Dataset link:** https://aqs.epa.gov/aqsweb/airdata/download_files.html  
**Observation period:** January 1, 2024 through December 31, 2024  
**Database:** `aqs_pm25`

The project uses daily PM2.5 observations together with monitor and site information. The raw database contains 740,924 daily observation rows and 2,445 monitors associated with parameter code `88101`.

### 3.2 Important Data Fields

- `date_local`
- `arithmetic_mean`
- `sample_duration`
- `parameter_code`
- `monitor_id`
- `state_code`
- `county_code`
- `site_number`

### 3.3 Cleaning and Filtering

The analysis uses PM2.5 parameter code `88101`, 24-hour observations, non-null PM2.5 averages, and dates from January 1, 2024 through December 31, 2024. After filtering, 59,782 valid 24-hour readings were used in the monthly analyses. Records with null PM2.5 averages were excluded. The loading checks reported zero rows without events.


## 4. Schema and Normalization

### 4.1 ER/EER Diagram

The database contains four main relational tables: `site`, `monitor`, `daily_observation`, and `annual_monitor_summary`.



### 4.2 Primary Keys and Foreign Keys

| Table | Primary Key | Foreign Key | Purpose |
|---|---|---|---|
| `site` | `site_id` | None | Identifies each monitoring site |
| `monitor` | `monitor_id` | `site_id` → `site.site_id` | Connects each monitor to a site |
| `daily_observation` | `daily_observation_id` | `monitor_id` → `monitor.monitor_id` | Stores daily PM2.5 observations |
| `annual_monitor_summary` | `annual_summary_id` | `monitor_id` → `monitor.monitor_id` | Stores annual monitor summaries |

The site and monitor tables also preserve important EPA natural identifiers, including `(state_code, county_code, site_number)` for sites and `(site_id, parameter_code, poc)` for monitors.

### 4.3 Constraints

Primary keys prevent duplicate rows and uniquely identify each site, monitor, daily observation, and annual summary.

Foreign key constraints maintain referential integrity between sites, monitors, and measurement records. Unique constraints preserve the original EPA identifiers for sites and monitors. Required identifiers and measurement fields are defined as `NOT NULL` where appropriate, while optional blank values from the EPA source are stored as SQL `NULL`.

Daily observations and annual summaries are stored in separate tables because they have different time grains and summary definitions. They should not be joined using only `monitor_id` without additional date, year, standard, metric, and event filters.

### 4.4 Normalization

**First Normal Form (1NF):**  
Each row represents one record and each column contains an individual value. Repeating site and monitor information is not stored in every observation row.

**Second Normal Form (2NF):**  
Site characteristics are stored in the `site` table, monitor characteristics are stored in the `monitor` table, and measurement values are stored in separate fact tables. This prevents partial dependencies and repeated descriptive data.

**Third Normal Form (3NF):**  
Each non-key attribute depends only on the key of its own table. Geographic attributes such as city, coordinates, land use, and location setting are stored at the site level, while monitor attributes are stored at the monitor level. Daily and annual measurement attributes remain in their respective fact tables.

This normalized design reduces data redundancy, supports consistent updates, preserves referential integrity, and keeps daily and annual EPA data at their correct levels of detail.

The complete schema is available in [`database/aqs_pm25_schema.sql`](../database/aqs_pm25_schema.sql), and the separate ERD file is available in [`database/AQS_PM25_ERD.md`](../database/AQS_PM25_ERD.md).


## 5. Database Setup and Loading

The database was created as `aqs_pm25` in MySQL 8. The team executed the schema, loaded the prepared CSV files, and checked row counts and relationships. The dashboard connects to MySQL through PyMySQL and presents the results through a Flask application.

The setup included:

1. MySQL database creation.
2. Schema execution.
3. CSV preparation and import.
4. Data validation and row-count checks.
5. Troubleshooting loading and connection issues.

## 6. SQL Analysis and Results

Each query is summarized by its question, approach, result, insight, and visualization. Full SQL files and result screenshots are stored in each member's query folder.

### 6.1 Multi-year Trends at Stable Monitors — Arin Gadre

[Add Arin's seven query summaries here.]

### 6.2 Exceptional-event Sensitivity — Bao Nguyen

[Add Bao's seven query summaries here.]

### 6.3 Geographic and Site-setting Differences — Audrey Wu

[Add Audrey's seven query summaries here.]

### 6.4 Daily Extremes and Seasonal Patterns — Yanyu Zhu

#### Basic Query 1 — Monthly Reading Coverage

- **Question:** How many valid PM2.5 readings and monitors were recorded in each month of 2024?
- **Approach:** Filter 2024 24-hour readings, join monitor data, and group by month.
- **Result:** There were 59,782 valid readings. March had the most readings with 5,372, while February had the fewest with 4,575.
- **Insight:** Monthly reading coverage and monitor counts were relatively stable throughout the year.
- **Visualization:** [Result screenshot](../queries/yanyu_zhu/final_queries/yanyu_query_results/basic1_monthly_reading_coverage.png)

#### Basic Query 2 — Highest Daily PM2.5 Readings

- **Question:** Which monitor-days had the highest daily PM2.5 readings?
- **Approach:** Filter valid daily readings, join location information, and sort by PM2.5 in descending order.
- **Result:** The highest reading was 237.300 on June 30, 2024, at monitor 50 in Fairbanks, Alaska.
- **Insight:** The highest daily values were concentrated in a small number of monitor-days and locations.
- **Visualization:** [Result screenshot](../queries/yanyu_zhu/final_queries/yanyu_query_results/basic2_highest_daily_pm25.png)

#### Advanced Query 3 — Daily Extremes by State

- **Question:** Which states recorded the greatest number of unusually high daily PM2.5 readings?
- **Approach:** Compare daily readings with the extreme threshold of 13.251 and aggregate the results by state.
- **Result:** State 06 had the most extreme readings, with 1,339 readings across 241 days. Its maximum PM2.5 was 127.600.
- **Insight:** Extreme readings were concentrated in a small number of states, although monitoring coverage differs by state.
- **Visualization:** [Result screenshot](../queries/yanyu_zhu/final_queries/yanyu_query_results/advanced3_daily_extremes_by_state.png) and Dashboard View 08.

#### Advanced Query 4 — Monthly Seasonal Pattern

- **Question:** Which months had average daily PM2.5 above the 2024 annual average?
- **Approach:** Calculate the annual average in a subquery, group readings by month, and compare monthly averages using `CASE`.
- **Result:** The annual average was 7.631. January, June, July, August, October, and December were above average. July was highest at 9.445.
- **Insight:** PM2.5 levels varied across months, showing a clear seasonal pattern.
- **Visualization:** [Result screenshot](../queries/yanyu_zhu/final_queries/yanyu_query_results/advanced4_monthly_seasonal_pattern.png) and Dashboard View 07.

#### Advanced Query 5 — Monitor-specific Daily Outliers

- **Question:** Which monitor-days were most unusual compared with each monitor's typical readings?
- **Approach:** Calculate each monitor's average and standard deviation, then rank daily observations using an outlier score.
- **Result:** The highest outlier was 76.900 in Albuquerque at monitor 1423, with a score of approximately 15.11. The next highest was 237.300 in Fairbanks, with a score of approximately 14.92.
- **Insight:** Standardized scores identify unusually high readings relative to each monitor's normal behavior.
- **Visualization:** [Result screenshot](../queries/yanyu_zhu/final_queries/yanyu_query_results/advanced5_monitor_daily_outliers.png)

#### Advanced Query 6 — Top States by Monthly Average

- **Question:** Which states had the highest average daily PM2.5 in each month?
- **Approach:** Calculate monthly state averages, rank states within each month using `ROW_NUMBER()`, and return the top three states.
- **Result:** State 02 ranked first in January with an average of 18.722 and in June with 20.745. State 16 ranked first in July with 15.503.
- **Insight:** The state with the highest monthly average changed across the year.
- **Visualization:** [Result screenshot](../queries/yanyu_zhu/final_queries/yanyu_query_results/advanced6_top_states_by_month.png)

#### Advanced Query 7 — Extreme-reading Share by State

- **Question:** Which states had the highest percentage of readings above the extreme threshold?
- **Approach:** Use conditional aggregation to compare extreme readings with each state's total readings.
- **Result:** State 06 had the highest extreme-reading share at 23.54%, followed by state 02 at 19.97% and state 16 at 19.88%.
- **Insight:** Percentages provide a relative comparison that is different from ranking states by raw extreme-reading counts.
- **Visualization:** [Result screenshot](../queries/yanyu_zhu/final_queries/yanyu_query_results/advanced7_extreme_share_by_state.png)



## 7. Interactive Dashboard

### 7.1 Dashboard Purpose

The dashboard connects the SQL results to the project questions by presenting monthly averages, annual comparisons, extreme-reading counts, and location rankings in interactive charts. The application retrieves current results from MySQL when the dashboard is requested.

### 7.2 Technical Architecture

MySQL database → PyMySQL connection → Flask application → Chart visualizations

### 7.3 Dashboard Views

| View | Title | Query Source | Main Insight |
|---|---|---|---|
| 01 | Stable-panel annual trend | [Member/query] | [Insight] |
| 02 | Year-to-year change | [Member/query] | [Insight] |
| 03 | Event-treatment comparison | [Member/query] | [Insight] |
| 04 | Completeness distribution | [Member/query] | [Insight] |
| 05 | Region or site-setting differences | [Member/query] | [Insight] |
| 06 | Certification-filter comparison | [Member/query] | [Insight] |
| 07 | Daily PM2.5 Readings by Month | Advanced Query 4 | Six months were above the annual average. |
| 08 | Daily Extremes by Location | Advanced Query 3 | State 06 had the most extreme readings. |

### 7.4 Dashboard Screenshots

Insert screenshots of the final dashboard views here. The two completed views for this topic are View 07, Daily PM2.5 Readings by Month, and View 08, Daily Extremes by Location.

## 8. Conclusion and Future Work

### 8.1 Main Findings

The analysis found a clear difference between months and locations. Six months were above the 2024 annual average of 7.631, with July having the highest monthly average. State 06 recorded the largest number of extreme readings, while several individual monitor-days had values far above their monitor-specific averages. These findings show how SQL aggregation and comparison methods can reveal both broad seasonal patterns and local extremes.

### 8.2 Limitations

The analysis is affected by missing data, unequal monitoring coverage, different numbers of observations between states, and the use of state codes. Daily averages also do not necessarily represent individual exposure or population-weighted air quality. Finally, the results describe associations and do not establish causation.

### 8.3 Future Work

Possible extensions include adding multiple years, using population-weighted measures, mapping monitor locations, comparing seasons across years, and adding more robust statistical or spatial analysis.

## 9. References and AI Use

### 9.1 References

- EPA/AQS dataset: https://aqs.epa.gov/aqsweb/airdata/download_files.html
- MySQL documentation
- Flask documentation
- PyMySQL documentation
- Other sources used by the team

### 9.2 AI Use Acknowledgement

The team used AI tools for brainstorming, SQL explanation, debugging support, and editing assistance. The team reviewed, tested, and interpreted the final SQL code and results.

## 10. Appendix

Include:

- Full SQL files
- Query result screenshots
- Database schema and ER/EER diagram
- Data-loading commands
- Validation results
- Dashboard code or selected code snippets
- GitHub contribution evidence
- Additional charts and tables
