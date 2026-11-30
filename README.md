# DATA 201 Group 5: EPA PM2.5 Air Quality

## Project scope

We use U.S. EPA Air Quality System (AQS) data for fine particulate matter (PM2.5, parameter code 88101). Daily observations cover January 1 through December 31, 2024. Annual monitor summaries cover 2019 through 2024. Both are linked to EPA site and monitor metadata.

The project treats this as one AQS data source with two fact tables at different time grains. Daily and annual fact records are analyzed separately. Do not join the two fact tables directly on monitor alone, because that multiplies rows and mixes observation and summary grains.

Official download page: https://aqs.epa.gov/aqsweb/airdata/download_files.html

## Dataset profile

Counts below are from the selected PM2.5 rows and the site/monitor metadata needed to join them.

| Table | Period | Rows | Attributes |
|---|---|---:|---:|
| `site` | Current EPA metadata snapshot | 1,181 | 26 |
| `monitor` | Current EPA metadata snapshot | 2,445 | 15 |
| `daily_observation` | 2024 | 740,924 | 15 |
| `annual_monitor_summary` | 2019–2024 | 108,962 | 38 |
| **Total** | | **853,512** | |

The EPA source files contain 20,994 site records and 370,090 monitor records across all parameters. The normalized tables retain only sites and PM2.5 monitors referenced by the selected fact records. The source annual files contain 15,374 (2019), 17,072 (2020), 16,975 (2021), 17,881 (2022), 26,562 (2023), and 15,098 (2024) PM2.5 summary records.

All four tables exceed 10 attributes and contain at least hundreds of rows. The 2024 daily observations and all six annual extracts had unique candidate source-record keys in the profile. Every selected fact record joined to the downloaded site and monitor metadata. See `data/normalized/generated/validation_report.json` after running the preparation script.

## Relational model

- `site`: location, setting, coordinates, agency, and locality details. Natural key: state code + county code + site number.
- `monitor`: PM2.5 monitor characteristics and agencies. Natural key: site + parameter code + POC. References `site`.
- `daily_observation`: EPA daily summary records for 2024. References `monitor`.
- `annual_monitor_summary`: EPA annual summaries for 2019–2024, including mean, percentiles, event treatment, completeness, and certification. References `monitor`.

The fact tables use surrogate primary keys because some source fields used in their natural record grain are blank. Monitor and site source identifiers remain available as unique natural keys. State/county names and repeated location fields are omitted from the normalized monitor table; display fields live in `site`. State/county names are omitted from `site` because they are determined by their codes. Multi-valued monitor `Exclusions` and `Monitoring Objective` fields, redundant method/scale descriptions, and file extraction dates stay in the unchanged source ZIPs rather than being copied into entity tables.

The normalization choices and functional dependencies are documented in `docs/normalization.md`; the entity relationships are shown in `database/AQS_PM25_ERD.md`.

## Downloaded source files

`data/raw/` contains the original EPA ZIPs: site and monitor descriptions, the 2024 daily PM2.5 file, and annual concentration-by-monitor files for 2019–2024. The compressed source files are tracked so all group members can build the same tables. They are not manually edited.

## Build and load the database

Requirements: Python 3 and MySQL 8. Python preparation uses only the standard library.

1. From the repository root, run `python3 scripts/prepare_aqs.py`. It reads the ZIPs directly, checks candidate key uniqueness and join coverage, writes normalized CSVs under `data/normalized/generated/`, creates a local MySQL load script there, and writes a validation report.
2. Create the schema: `mysql --local-infile=1 -u YOUR_MYSQL_USER -p < database/aqs_pm25_schema.sql`
3. Load the generated tables: `mysql --local-infile=1 -u YOUR_MYSQL_USER -p < data/normalized/generated/load_aqs.sql`
4. Check counts and foreign-key coverage: `mysql -u YOUR_MYSQL_USER -p aqs_pm25 < database/validate_aqs.sql`

If MySQL reports that local file loading is disabled, enable `local_infile` in the local MySQL server configuration and reconnect with the `--local-infile=1` client option. Do not put passwords in SQL files or the repository. Generated CSVs and the machine-specific loader are ignored by Git and can be recreated from the tracked ZIPs.

## Analysis and team work

- [`docs/query_topics.md`](docs/query_topics.md) is the source of truth for topic choices and query coverage.
- [`queries/arin/`](queries/arin/README.md) contains Arin's seven AQS queries. One advanced query is the proposed presentation query; it uses a six-year stable-monitor panel and a window function.
- Bao, Audrey, and Yanyu: choose one of these topic suggestions or propose another AQS topic. Record your choice in [`docs/query_topics.md`](docs/query_topics.md) before starting so the group can avoid overlap. Arin's trend topic is already selected.

| Member | Suggested topic | Status |
|---|---|---|
| Arin Gadre | Multi-year trends at stable monitors | Selected |
| Bao Nguyen | Exceptional-event sensitivity | Available to claim or replace |
| Audrey Wu | Monitor completeness and certification | Available to claim or replace |
| Yanyu Zhu | Site setting and geographic differences | Available to claim or replace |

- Your starter folders are [Bao's](queries/bao_nguyen/README.md), [Audrey's](queries/audrey_wu/README.md), and [Yanyu's](queries/yanyu_zhu/README.md). Each folder has a short contribution guide. Put your 2 basic and 5 advanced queries there, with the question, SQL, result, and interpretation for each.
- The app/dashboard needs at least two meaningful visualizations per member, at least eight total. Slides should show selected queries and their results, not one visualization for every query. The presented SQL should cover four advanced categories.
- The final technical report, interactive app/dashboard, and evidence of collaborative contributions are separate deliverables and should be tracked alongside the slide deck.

For AI coding agents working in this repository, start with [`AGENTS.md`](AGENTS.md) for task-specific file routing and project constraints.

## Data interpretation notes

- AQS daily summaries use a local standard day at each monitor, not a UTC day.
- Annual summaries include different standards, durations, metrics, and exceptional-event treatments. Filter these consistently before comparisons.
- `Completeness Indicator` and `Certification Indicator` should be considered when selecting monitor-years. A missing/uncertified record does not mean clean air.
- Negative and unusually high reported values exist. Preserve the EPA source values and document any analysis filters rather than silently deleting them.
- These are ambient monitor readings. They do not by themselves measure individual exposure or establish causes of air-quality changes.
