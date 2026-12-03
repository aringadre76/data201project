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
