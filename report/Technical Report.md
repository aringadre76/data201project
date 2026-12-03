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

### 4.1 Database Structure

[Insert the ER/EER diagram here.]

The main tables are `daily_observation`, `monitor`, and `site`. The `daily_observation` table stores measurements, `monitor` stores monitor and parameter information, and `site` stores geographic information. `daily_observation` connects to `monitor` through `monitor_id`, and `monitor` connects to `site` through `site_id`.

### 4.2 Keys and Constraints

Document the primary keys, foreign keys, and important constraints for each table.

### 4.3 Normalization

Explain how the schema avoids repeated data and supports 1NF, 2NF, and 3NF. Mention any design decisions made to separate observations, monitors, sites, and lookup information.

## 5. Database Setup and Loading

The database was created as `aqs_pm25` in MySQL 8. The team executed the schema, loaded the prepared CSV files, and checked row counts and relationships. The dashboard connects to MySQL through PyMySQL and presents the results through a Flask application.

The setup included:

1. MySQL database creation.
2. Schema execution.
3. CSV preparation and import.
4. Data validation and row-count checks.
5. Troubleshooting loading and connection issues.

## 6. SQL Analysis and Results

Each query includes the question, SQL approach, result, insight, and visualization.

### 6.1 Basic Query 1 — Monthly Reading Coverage

**Question:**  
How many valid daily PM2.5 readings and monitors were recorded in each month of 2024?

**SQL Approach:**  
The query filters the observations to PM2.5 24-hour readings in 2024, joins the observation and monitor tables, and groups the records by month. `COUNT(*)` calculates the number of readings, while `COUNT(DISTINCT monitor_id)` calculates the number of monitors.

**Result:**  
The monthly reading counts were January 5,268; February 4,575; March 5,372; April 4,886; May 4,934; June 4,788; July 4,906; August 5,143; September 4,915; October 4,935; November 5,116; and December 4,944. The total was 59,782 readings. Monthly monitor counts ranged from 494 to 510.

**Insight:**  
Reading coverage was relatively stable across the year. March had the most readings, while February had the fewest. The number of monitors was also fairly consistent across months.

**Visualization:**  
[Insert chart or screenshot here.]

### 6.2 Basic Query 2 — Highest Daily PM2.5 Readings

**Question:**  
Which monitor-days had the highest daily PM2.5 readings in 2024?

**SQL Approach:**  
The query filters valid 24-hour PM2.5 observations, joins the monitor and site tables, sorts by daily PM2.5 in descending order, and returns the top 20 records.

**Result:**  
The highest daily PM2.5 reading was 237.300 on June 30, 2024, at monitor 50 in Fairbanks, Alaska. Other high readings included 144.400 and 144.200 at monitors in Fairbanks and 127.600 in Ontario, California.

**Insight:**  
The highest individual readings were concentrated in a small number of monitor-days and locations. These observations identify potential extreme events but do not represent the average conditions of an entire state or city.

**Visualization:**  
[Insert table, bar chart, or dashboard screenshot.]

### 6.3 Advanced Query 3 — Daily Extremes by State

**Question:**  
Which states recorded the greatest number of unusually high daily PM2.5 readings?

**SQL Approach:**  
The query compares daily readings with the national extreme threshold of 13.251, joins observations with monitor and site information, groups the results by state, and calculates extreme-reading counts, extreme days, monitors with extremes, average extreme PM2.5, and maximum PM2.5.

**Result:**  
State code 06 recorded the highest number of extreme readings, with 1,339 readings across 241 days. Its maximum PM2.5 value was 127.600.

**Insight:**  
The extreme readings were concentrated in a small number of states. However, monitoring coverage and the number of monitors can affect the counts, so the result should not be interpreted as a population-weighted air-quality ranking.

**Visualization:**  
A horizontal bar chart ranks states by extreme-reading count. State 06 was the leading state, followed by state codes 49, 13, 16, and 39.

### 6.4 Advanced Query 4 — Monthly Seasonal Pattern

**Question:**  
Which months had average daily PM2.5 above the 2024 annual average?

**SQL Approach:**  
The query filters 2024 PM2.5 24-hour observations, joins the monitor table, calculates the annual average in a subquery, groups the observations by month, and compares each monthly average with the annual average using `CASE`.

**Result:**  
The 2024 annual average was 7.631. Six months were above it: January, June, July, August, October, and December. July had the highest monthly average at 9.445.

**Insight:**  
The results show a seasonal pattern, with several summer months and December above the annual baseline. The pattern describes an association in the observed data and does not establish causation.

**Visualization:**  
A bar chart compares monthly averages with the annual-average reference line.

### 6.5 Advanced Query 5 — Monitor-Specific Daily Outliers

**Question:**  
Which monitor-days were most unusual relative to each monitor’s typical PM2.5 level?

**SQL Approach:**  
The query calculates each monitor’s average and standard deviation, joins those values back to daily observations, and ranks observations using a standardized deviation or outlier score.

**Result:**  
The largest standardized outlier was November 24, 2024, in Albuquerque, state 35, at monitor 1423. The daily PM2.5 value was 76.900, compared with a monitor average of 4.864, producing an outlier score of approximately 15.11. The next row was June 30, 2024, at monitor 50 in Fairbanks, with a daily value of 237.300 and an outlier score of approximately 14.92.

**Insight:**  
Monitor-level standardization identifies observations that are unusual relative to each monitor’s normal behavior. This is useful because a single absolute PM2.5 value may have different meanings at monitors with different typical averages and variability.

**Visualization:**  
A ranked table shows monitor-days with daily PM2.5, monitor average, monitor standard deviation, and outlier score.

### 6.6 Advanced Query 6 — Top States by Monthly Average

**Question:**  
Which states had the highest average daily PM2.5 in each month of 2024?

**SQL Approach:**  
The query uses a CTE to calculate state-level monthly averages, applies a minimum reading-count condition, and uses `ROW_NUMBER()` to rank states within each month. The query returns the top three states per month.

**Result:**  
The query returned the top three states for each month. For example, state 02 had the highest monthly average in January at 18.722 and in June at 20.745, while state 16 ranked first in July at 15.503.

**Insight:**  
The leading state changed across months, showing that the highest monthly averages were not concentrated in one state throughout the year. The minimum reading-count condition helps reduce the influence of states with very small samples.

**Visualization:**  
[Insert grouped bar chart, heat map, or dashboard screenshot.]

### 6.7 Advanced Query 7 — Extreme-Reading Share by State

**Question:**  
Which states had the highest percentage of daily readings above the calculated extreme threshold?

**SQL Approach:**  
The query uses a CTE to calculate the threshold, uses conditional aggregation to count extreme readings by state, divides by total readings, and filters out states with too few observations.

**Result:**  
State 06 had the highest extreme-reading share at 23.54%, followed by state 02 at 19.97% and state 16 at 19.88%. State 48 had a share of 16.56%.

**Insight:**  
The percentage provides a relative comparison that is different from a raw extreme-reading count. A state can have a high count because it has more observations, while the percentage measures the share of its own readings above the threshold. Monitoring coverage and sample size still affect interpretation.

**Visualization:**  
[Insert sorted bar chart or dashboard screenshot.]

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
