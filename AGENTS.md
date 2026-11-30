# Repository Agent Guide

Use this file to route DATA 201 Group 5 work. The active project is the EPA AQS PM2.5 analysis described in the root `README.md`. Do not restore or use the superseded airline midterm project files from Git history.

## Start here

1. Read `README.md` for the dataset scope, table profile, setup, and current deliverables.
2. Read the **Query topics and contributions** section of `README.md` before proposing or changing a member's topic.
3. Check `git status` before editing and preserve existing member work.

## Route by task

| Task | Read/use |
|---|---|
| Source files and provenance | `data/raw/README.md` and `data/raw/SHA256SUMS.txt` |
| Data preparation and source-level validation | `scripts/prepare_aqs.py`; generated report at `data/normalized/generated/validation_report.json` |
| Schema, keys, and relationships | `database/aqs_pm25_schema.sql` and `database/AQS_PM25_ERD.md` |
| Field meanings and source interpretation | `docs/data_dictionary.md` |
| Normalization rationale | `docs/normalization.md` |
| Topic selection | `README.md`, under **Query topics and contributions** |
| Member query work | Create/use `queries/<member>/` after a topic is selected; consult the schema and data dictionary |
| Arin's SQL and SQLite outputs | `queries/arin_gadre/README.md`, the seven individual `queries/arin_gadre/*.sql` files, and `queries/arin_gadre/results_sqlite/` |
| Presentation content | `presentation/Final_Project_Rough_Draft.md` and the relevant verified query outputs |

## Project constraints

- The selected source is U.S. EPA AQS PM2.5, parameter code `88101`: daily summaries for 2024 and annual monitor summaries for 2019–2024, joined to site and monitor metadata.
- Keep daily observations and annual summaries at their separate grains. Do not join the two fact tables on `monitor_id` alone.
- Keep query filters explicit for standard, metric, sample duration, and exceptional-event treatment. Distinguish monitor readings from population exposure and correlation from causation.
- Each member contributes at least 2 basic and 5 advanced queries. The group's presented queries should cover at least 4 advanced technique categories. The dashboard requirement is at least 2 meaningful visualizations per member.
- The query runner `scripts/run_arin_queries_sqlite.py` executes Arin's seven files only. Label its outputs as SQLite results; do not describe them as MySQL results. Use MySQL 8 for the project's MySQL deliverable and report only executions actually performed.
- Preserve the raw EPA ZIPs. Regenerate normalized CSVs with `python3 scripts/prepare_aqs.py`; the CSVs and machine-specific loader are ignored by Git.
- Never add passwords, tokens, or personal credentials to the repository.
- Keep commits focused by deliverable. Do not rewrite published Git history or force-push.
