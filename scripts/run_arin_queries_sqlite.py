#!/usr/bin/env python3
"""Run Arin's seven MySQL 8 query files against the same rows in SQLite.

This is a local fallback for analysis when MySQL is unavailable. The only SQL
dialect edits are removing `USE aqs_pm25` and adapting CREATE OR REPLACE VIEW to
SQLite's CREATE VIEW syntax. Query predicates, joins, grouping, subqueries,
CTEs, and window functions are otherwise executed as written.
"""

from __future__ import annotations

import csv
import json
import re
import sqlite3
import tempfile
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
GENERATED = ROOT / "data" / "normalized" / "generated"
QUERY_DIR = ROOT / "queries" / "arin_gadre"
OUTPUT = QUERY_DIR / "results_sqlite"
TABLES = ("site", "monitor", "daily_observation", "annual_monitor_summary")
QUERY_SPECS = (
    ("basic_1", "basic_1_eligible_monitors.sql"),
    ("basic_2", "basic_2_annual_summary_by_year.sql"),
    ("advanced_1_stable_panel_trend", "advanced_1_stable_panel_trend.sql"),
    ("advanced_2_top_monitors_by_year", "advanced_2_top_monitors_by_year.sql"),
    ("advanced_3_above_year_average", "advanced_3_above_year_average.sql"),
    ("advanced_4_filtered_view_summary", "advanced_4_filtered_view_summary.sql"),
    ("advanced_5_monitor_vs_panel_average", "advanced_5_monitor_vs_panel_average.sql"),
)


def sqlite_column_definitions(table: str) -> list[tuple[str, str]]:
    schema = (ROOT / "database" / "aqs_pm25_schema.sql").read_text(encoding="utf-8")
    match = re.search(
        rf"CREATE TABLE IF NOT EXISTS {re.escape(table)}\s*\((.*?)\) ENGINE=InnoDB;",
        schema,
        re.S | re.I,
    )
    if not match:
        raise ValueError(f"Could not read MySQL schema for {table}")
    definitions: list[tuple[str, str]] = []
    type_pattern = re.compile(
        r"^([A-Za-z_][A-Za-z_0-9]*)\s+(BIGINT|INT|SMALLINT|TINYINT|DECIMAL(?:\(\d+(?:,\s*\d+)?\))?|CHAR(?:\(\d+\))?|VARCHAR\(\d+\)|DATE)(?=\s|$)",
        re.I,
    )
    for line in match.group(1).splitlines():
        column = type_pattern.match(line.strip().rstrip(","))
        if not column:
            continue
        name, mysql_type = column.groups()
        if mysql_type.upper().startswith(("BIGINT", "INT", "SMALLINT", "TINYINT")):
            sqlite_type = "INTEGER"
        elif mysql_type.upper().startswith("DECIMAL"):
            sqlite_type = "NUMERIC"
        else:
            sqlite_type = "TEXT"
        definitions.append((name, sqlite_type))
    if not definitions:
        raise ValueError(f"No columns parsed for {table}")
    return definitions


def load_csv(connection: sqlite3.Connection, table: str) -> int:
    path = GENERATED / f"{table}.csv"
    if not path.exists():
        raise SystemExit(f"Missing {path}. Run `python3 scripts/prepare_aqs.py` first.")
    with path.open("r", encoding="utf-8", newline="") as handle:
        reader = csv.reader(handle)
        columns = next(reader)
        definitions = sqlite_column_definitions(table)
        if columns != [name for name, _ in definitions]:
            raise ValueError(f"CSV columns do not match MySQL schema for {table}")
        quoted_columns = ", ".join(f'"{column}"' for column in columns)
        typed_columns = ", ".join(
            f'"{name}" {sqlite_type}' for name, sqlite_type in definitions
        )
        connection.execute(
            f'CREATE TABLE "{table}" ({typed_columns})'
        )
        placeholders = ", ".join("?" for _ in columns)
        insert = f'INSERT INTO "{table}" ({quoted_columns}) VALUES ({placeholders})'
        batch: list[list[str | None]] = []
        count = 0
        for row in reader:
            batch.append([None if value == r"\N" else value for value in row])
            if len(batch) == 10_000:
                connection.executemany(insert, batch)
                count += len(batch)
                batch.clear()
        if batch:
            connection.executemany(insert, batch)
            count += len(batch)
    return count


def query_statements(sql: str) -> list[str]:
    sql = re.sub(r"(?im)^\s*USE\s+aqs_pm25\s*;\s*", "", sql)
    sql = re.sub(
        r"(?i)CREATE\s+OR\s+REPLACE\s+VIEW",
        "CREATE VIEW",
        sql,
    )
    statements: list[str] = []
    buffer = ""
    for line in sql.splitlines(keepends=True):
        buffer += line
        if sqlite3.complete_statement(buffer):
            if buffer.strip() and re.search(r"\b(SELECT|WITH|CREATE\s+VIEW)\b", buffer, re.I):
                statements.append(buffer)
            buffer = ""
    if buffer.strip():
        raise ValueError("Query file ends with an incomplete SQL statement")
    return statements


def main() -> None:
    OUTPUT.mkdir(parents=True, exist_ok=True)
    row_counts: dict[str, int] = {}
    result_counts: dict[str, int] = {}

    with tempfile.TemporaryDirectory(prefix="data201-aqs-sqlite-") as temp_dir:
        db_path = Path(temp_dir) / "aqs_pm25.sqlite"
        connection = sqlite3.connect(db_path)
        try:
            connection.execute("PRAGMA journal_mode = OFF")
            connection.execute("PRAGMA synchronous = OFF")
            connection.execute("PRAGMA temp_store = MEMORY")
            for table in TABLES:
                row_counts[table] = load_csv(connection, table)
            connection.commit()
            # Match the important lookup patterns in the MySQL schema and
            # avoid quadratic scans in the correlated-subquery query.
            connection.execute(
                "CREATE INDEX ix_sqlite_monitor_parameter "
                "ON monitor (parameter_code, monitor_id)"
            )
            connection.execute(
                "CREATE INDEX ix_sqlite_annual_filter "
                "ON annual_monitor_summary "
                "(summary_year, pollutant_standard, metric_used, "
                "sample_duration, event_type, monitor_id)"
            )
            connection.execute(
                "CREATE INDEX ix_sqlite_annual_monitor_year "
                "ON annual_monitor_summary (monitor_id, summary_year)"
            )

            for name, filename in QUERY_SPECS:
                statements = query_statements((QUERY_DIR / filename).read_text(encoding="utf-8"))
                result_path = OUTPUT / f"{name}.csv"
                count = 0
                found_result = False
                for statement in statements:
                    cursor = connection.execute(statement)
                    if cursor.description is None:
                        continue
                    if found_result:
                        raise ValueError(f"Found multiple result queries in {filename}")
                    columns = [field[0] for field in cursor.description]
                    with result_path.open("w", encoding="utf-8", newline="") as handle:
                        writer = csv.writer(handle, lineterminator="\n")
                        writer.writerow(columns)
                        while rows := cursor.fetchmany(10_000):
                            writer.writerows(rows)
                            count += len(rows)
                    found_result = True
                if not found_result:
                    raise ValueError(f"No result query found in {filename}")
                result_counts[name] = count
            connection.commit()
        finally:
            connection.close()

    if len(result_counts) != len(QUERY_SPECS):
        raise ValueError(
            f"Expected {len(QUERY_SPECS)} query results, found {len(result_counts)}"
        )

    summary = {
        "engine": "SQLite " + sqlite3.sqlite_version,
        "source_query_files": [f"queries/arin_gadre/{filename}" for _, filename in QUERY_SPECS],
        "dialect_adaptations": [
            "Removed MySQL USE aqs_pm25 statement",
            "Changed CREATE OR REPLACE VIEW to CREATE VIEW",
        ],
        "source_table_rows_loaded": row_counts,
        "query_result_rows": result_counts,
        "presentation_result": {
            "query": "advanced_1_stable_panel_trend",
            "csv": "advanced_1_stable_panel_trend.csv",
            "interpretation": "Equal-monitor average for the 248-monitor balanced panel; not population-weighted and not causal.",
        },
    }
    (OUTPUT / "run_summary.json").write_text(
        json.dumps(summary, indent=2) + "\n", encoding="utf-8"
    )
    print(json.dumps(summary, indent=2))


if __name__ == "__main__":
    main()
