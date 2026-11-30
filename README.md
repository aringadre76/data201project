# DATA 201 Group 5: EPA PM2.5 Air Quality

## Project

This project analyzes U.S. EPA Air Quality System (AQS) PM2.5 data, parameter 88101. Daily summaries cover 2024; annual monitor summaries cover 2019–2024. Both link to EPA site and monitor metadata. The daily and annual facts have different grains and should not be joined directly by monitor alone.

Official source: [EPA AQS AirData](https://aqs.epa.gov/aqsweb/airdata/download_files.html)

## Dataset and schema

| Table | Scope | Rows | Attributes |
|---|---|---:|---:|
| `site` | Selected locations | 1,181 | 26 |
| `monitor` | Selected PM2.5 monitors | 2,445 | 15 |
| `daily_observation` | 2024 | 740,924 | 15 |
| `annual_monitor_summary` | 2019–2024 | 108,962 | 38 |
| **Total** | | **853,512** | |

The normalized model is `site` → `monitor` → two separate fact tables. See the [schema](database/aqs_pm25_schema.sql), [ERD](database/AQS_PM25_ERD.md), [data dictionary](docs/data_dictionary.md), and [normalization notes](docs/normalization.md). Original EPA ZIPs and checksums are in `data/raw/`.

## Build and load

Requires Python 3 and MySQL 8. From the repo root:

1. `python3 scripts/prepare_aqs.py`
2. `mysql --local-infile=1 -u YOUR_MYSQL_USER -p < database/aqs_pm25_schema.sql`
3. `mysql --local-infile=1 -u YOUR_MYSQL_USER -p < data/normalized/generated/load_aqs.sql`
4. `mysql -u YOUR_MYSQL_USER -p aqs_pm25 < database/validate_aqs.sql`

Preparation checks keys and metadata joins, then writes normalized CSVs and a validation report. Generated files are ignored and can be recreated from the tracked ZIPs. Keep credentials out of the repo.

## Query topics and contributions

| Topic | Example analysis question | Possible SQL techniques | Selection |
|---|---|---|---|
| Multi-year trends at stable monitors | How did annual PM2.5 means change among monitors observed in every year from 2019–2024? | CTEs, window functions | Selected by Arin Gadre; window functions (`LAG`) reserved for presentation |
| Exceptional-event sensitivity | How do annual summaries compare across exceptional-event treatments? | CTEs, views | Available |
| Monitor completeness and certification | How do coverage and certification rules change monitor-year eligibility? | Subqueries, CTEs | Available |
| Geographic and site-setting differences | How do comparable annual summaries vary by region or site setting? | Views, ranking windows | Available |
| Daily extremes and seasonal patterns | When and where do the highest daily readings occur? | Window functions, CTEs | Available |

Bao Nguyen, Audrey Wu, and Yanyu Zhu can claim any available topic. Update its selection with the member's name and primary presentation category. Presentation queries should use distinct primary categories; the group must cover at least four categories. Arin's presentation query also uses a CTE, but its primary category is window functions.

After a topic is selected, query files and result notes belong in that member's folder under `queries/`.

Each member needs 2 basic and 5 advanced queries. The dashboard needs 2 meaningful visualizations per member, 8 total. SQLite fallback results are in `queries/arin_gadre/results_sqlite/`; they are not MySQL executions.

The [presentation draft](presentation/Final_Project_Rough_Draft.md) and [agent routing guide](AGENTS.md) cover the remaining deliverables and repository workflow.

## Interpretation

AQS values are ambient monitor readings, not individual exposure estimates or causal evidence. State standards, metric, duration, event treatment, completeness, and certification in comparisons. See the data dictionary for field details.
