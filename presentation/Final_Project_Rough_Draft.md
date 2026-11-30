# DATA 201 Group 5 Final Project

## Slide draft

This is transfer-ready slide content for the final presentation. The three peer-query slides are intentionally reserved for each member's selected advanced query. The data summary and Arin's result are preliminary profiles from the EPA source files; replace them with MySQL output after the team imports the tables.

### 1. Fine Particles, Shared Data

**EPA PM2.5 monitoring across U.S. sites**

DATA 201, Group 5

Arin Gadre · Bao Nguyen · Audrey Wu · Yanyu Zhu

**Speaker note:** We built a relational database from EPA Air Quality System records to examine how fine-particle readings vary across places and years.

### 2. What can monitor records tell us?

- PM2.5 is fine particulate matter measured at outdoor monitoring sites.
- We ask how readings vary across monitor-years and locations, and how data coverage affects those comparisons.
- SQL lets us compare consistent standards, time periods, event treatment, and monitor coverage.

**Speaker note:** These are readings from monitoring instruments. They do not directly measure an individual's exposure or explain why a concentration changed.

### 3. Dataset and exact time coverage

- Source: U.S. Environmental Protection Agency Air Quality System (AQS), parameter 88101 (PM2.5).
- Daily summaries: January 1–December 31, 2024.
- Annual monitor summaries: 2019–2024.
- Site and monitor metadata link the measurements to geographic locations and monitoring equipment.
- The two periods are complementary tables from the same AQS system, with distinct grains.

Source: https://aqs.epa.gov/aqsweb/airdata/download_files.html

**Speaker note:** We use a full calendar year of daily summaries for within-year questions and six annual extracts for longer-term comparisons.

### 4. Why this dataset fits the project

- Real operational environmental records, rather than a toy dataset.
- Four related tables with mixed numeric, date, categorical, and text attributes.
- More than 850,000 selected fact and dimension rows across the project tables.
- Multiple linked grains support meaningful joins, aggregation, filtering, ranking, and trend queries.
- Missing fields, event treatment, monitor coverage, and repeated location attributes require deliberate cleaning and normalization.

### 5. Relational design

`site` 1 ─── many `monitor` 1 ─── many `daily_observation`

`monitor` 1 ─── many `annual_monitor_summary`

- `site` primary key: `site_id`; natural key: state + county + site number.
- `monitor` primary key: `monitor_id`; unique natural key: site + parameter + POC.
- Each fact table has its own primary key and a foreign key to `monitor`.
- Daily and annual facts remain separate because their grains differ.

**Speaker note:** Do not join the daily and annual fact tables on monitor alone. That would multiply records and mix unlike time grains.

### 6. Normalization and cleaning choices

- Separated site location and monitor characteristics from measurement facts.
- Used foreign keys to avoid repeating site and monitor attributes on every fact row.
- Kept multi-valued monitor fields out of a single relational column.
- Preserved empty source values as SQL NULL and retained unusual or negative observations for documented analysis decisions.
- Stored original EPA ZIPs and SHA-256 checksums for reproducibility.

### 7. Imported project tables

| Table | Scope | Rows | Attributes |
|---|---|---:|---:|
| `site` | Selected sites | 1,181 | 26 |
| `monitor` | Selected PM2.5 monitors | 2,445 | 15 |
| `daily_observation` | 2024 | 740,924 | 15 |
| `annual_monitor_summary` | 2019–2024 | 108,962 | 38 |
| **Total** | | **853,512** | |

**Speaker note:** These are source-profile counts. Confirm the final imported MySQL counts and update this slide after group loading.

### 8. Our analysis topics

- **Arin:** trends at consistently observed monitors; CTEs and window functions.
- **Bao:** sensitivity to exceptional-event treatment; CTEs.
- **Audrey:** monitor completeness and certification; subqueries.
- **Yanyu:** geographic and site-setting differences; views.

**Status:** Proposed allocation for teammates to confirm. Each member's repo contribution should contain 2 basic and 5 advanced AQS queries. The four presented advanced queries should cover at least four technique categories.

### 9. Arin: Did the same monitors change over time?

**Question:** Among consistently observed PM2.5 monitors, how did the annual mean change from 2019 through 2024?

**Method:** Filter to the 2012 24-hour PM2.5 standard, Daily Mean metric, 24-hour duration, and No Events rows. Keep monitors present in all six years with at least 75% observation coverage each year. Use a CTE to create the balanced panel and `LAG()` to calculate year-over-year change.

**SQL:** See `queries/arin_gadre/advanced_1_stable_panel_trend.sql`.

### 10. Arin: Query result (SQLite run)

| Year | Monitors | Equal-monitor average (µg/m³) | Change (µg/m³) |
|---:|---:|---:|---:|
| 2019 | 248 | 7.640 | N/A |
| 2020 | 248 | 7.714 | +0.074 |
| 2021 | 248 | 8.219 | +0.505 |
| 2022 | 248 | 7.494 | −0.725 |
| 2023 | 248 | 8.666 | +1.172 |
| 2024 | 248 | 7.430 | −1.237 |

**Takeaway:** The panel average rose in 2021 and 2023 and fell in 2024. This is an equally weighted average of 248 monitors, not a population-weighted estimate.

**Calculation note:** Year-over-year changes use unrounded averages and are rounded afterward, so the 2024 change may not equal the subtraction of the displayed rounded means.

**Verification label:** Executed in SQLite 3.37.2 from the normalized EPA source rows. Re-run and compare in MySQL after the group import.

### 11. Bao: Advanced query and result

**Reserved for Bao's selected advanced query.** Add the question, SQL technique, result snapshot, and one-sentence insight after Bao confirms the query and runs it against the final schema.

### 12. Audrey: Advanced query and result

**Reserved for Audrey's selected advanced query.** Add the question, SQL technique, result snapshot, and one-sentence insight after Audrey confirms the query and runs it against the final schema.

### 13. Yanyu: Advanced query and result

**Reserved for Yanyu's selected advanced query.** Add the question, SQL technique, result snapshot, and one-sentence insight after Yanyu confirms the query and runs it against the final schema.

### 14. Interactive dashboard

**Draft walkthrough:** Demonstrate filters for year, state/site setting, event treatment, and coverage; show the SQL results behind each visual.

**Visual inventory target (at least two per member):**

1. Arin: stable-panel annual trend.
2. Arin: monitor-level deviation from the annual panel mean.
3. Bao: event-included versus no-event comparison.
4. Bao: event-related records by state/year.
5. Audrey: observation coverage distribution.
6. Audrey: completeness/certification comparison.
7. Yanyu: annual means by site setting.
8. Yanyu: geographic site comparison/map.

**Status:** Planned inventory, not a completed dashboard. Replace this slide with an app screenshot and short live walkthrough after implementation.

### 15. Limits and takeaways

- Monitor coverage changes by year; a balanced panel improves comparability but excludes many monitors.
- Equal monitor weighting is not population weighting.
- Annual summaries vary by standard, metric, duration, and event treatment; our filters must be explicit.
- Site readings are not individual exposure measurements, and descriptive trends do not establish causes.
- The relational model preserves these distinctions so later queries can be checked and reproduced.

### 16. Questions

**Questions?**

We can discuss the dataset scope, normalization choices, stable-monitor rule, query methods, and dashboard filters.

## Rehearsal guide

Target 8–9 minutes, with all four members speaking. Suggested pacing: slides 1–4 (1.5 min), slides 5–8 (2 min), slides 9–10 (1.5 min), slides 11–13 (2 min), slides 14–16 (1.5 min). Keep each SQL slide focused on question → method → result → insight.

## Remaining edits before the actual final presentation

1. Confirm the proposed query-topic allocation with all teammates.
2. Add each peer's selected advanced query and verified MySQL result.
3. Build the interactive app/dashboard and replace slide 14's plan with the working demo.
4. Load the schema in MySQL, run the validation SQL and all presented queries, and replace source-profile values with captured database output.
5. Move this content into the group's Google Slides deck after access to the connected Slides account is restored; this file is a content draft, not the final submitted slide deck.
