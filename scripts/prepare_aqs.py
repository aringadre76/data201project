#!/usr/bin/env python3
"""Build four normalized PM2.5 CSV tables from the official EPA AQS ZIP files."""

from __future__ import annotations

import csv
import io
import json
from datetime import date
from decimal import Decimal, ROUND_HALF_UP
from pathlib import Path
from zipfile import ZipFile


ROOT = Path(__file__).resolve().parents[1]
RAW = ROOT / "data" / "raw"
OUT = ROOT / "data" / "normalized" / "generated"
PARAMETER_CODE = "88101"
YEARS = range(2019, 2025)

SITE_COLUMNS = [
    ("site_id", None),
    ("state_code", "State Code"),
    ("county_code", "County Code"),
    ("site_number", "Site Number"),
    ("latitude", "Latitude"),
    ("longitude", "Longitude"),
    ("datum", "Datum"),
    ("elevation_m", "Elevation"),
    ("land_use", "Land Use"),
    ("location_setting", "Location Setting"),
    ("site_established_date", "Site Established Date"),
    ("site_closed_date", "Site Closed Date"),
    ("met_site_state_code", "Met Site State Code"),
    ("met_site_county_code", "Met Site County Code"),
    ("met_site_number", "Met Site Site Number"),
    ("met_site_type", "Met Site Type"),
    ("met_site_distance_m", "Met Site Distance"),
    ("met_site_direction", "Met Site Direction"),
    ("gmt_offset", "GMT Offset"),
    ("owning_agency", "Owning Agency"),
    ("local_site_name", "Local Site Name"),
    ("address", "Address"),
    ("zip_code", "Zip Code"),
    ("city_name", "City Name"),
    ("cbsa_name", "CBSA Name"),
    ("tribe_name", "Tribe Name"),
]

MONITOR_COLUMNS = [
    ("monitor_id", None),
    ("site_id", None),
    ("parameter_code", "Parameter Code"),
    ("poc", "POC"),
    ("first_year_of_data", "First Year of Data"),
    ("last_sample_date", "Last Sample Date"),
    ("monitor_type", "Monitor Type"),
    ("networks", "Networks"),
    ("reporting_agency", "Reporting Agency"),
    ("pqao", "PQAO"),
    ("collecting_agency", "Collecting Agency"),
    ("last_method_code", "Last Method Code"),
    ("measurement_scale", "Measurement Scale"),
    ("naaqs_primary_monitor", "NAAQS Primary Monitor"),
    ("qa_primary_monitor", "QA Primary Monitor"),
]

DAILY_COLUMNS = [
    ("daily_observation_id", None),
    ("monitor_id", None),
    ("date_local", "Date Local"),
    ("sample_duration", "Sample Duration"),
    ("pollutant_standard", "Pollutant Standard"),
    ("units_of_measure", "Units of Measure"),
    ("event_type", "Event Type"),
    ("observation_count", "Observation Count"),
    ("observation_percent", "Observation Percent"),
    ("arithmetic_mean", "Arithmetic Mean"),
    ("first_max_value", "1st Max Value"),
    ("first_max_hour", "1st Max Hour"),
    ("aqi", "AQI"),
    ("method_code", "Method Code"),
    ("date_of_last_change", "Date of Last Change"),
]

ANNUAL_COLUMNS = [
    ("annual_summary_id", None),
    ("monitor_id", None),
    ("sample_duration", "Sample Duration"),
    ("pollutant_standard", "Pollutant Standard"),
    ("metric_used", "Metric Used"),
    ("method_name", "Method Name"),
    ("summary_year", "Year"),
    ("units_of_measure", "Units of Measure"),
    ("event_type", "Event Type"),
    ("observation_count", "Observation Count"),
    ("observation_percent", "Observation Percent"),
    ("completeness_indicator", "Completeness Indicator"),
    ("valid_day_count", "Valid Day Count"),
    ("required_day_count", "Required Day Count"),
    ("exceptional_data_count", "Exceptional Data Count"),
    ("null_data_count", "Null Data Count"),
    ("primary_exceedance_count", "Primary Exceedance Count"),
    ("secondary_exceedance_count", "Secondary Exceedance Count"),
    ("certification_indicator", "Certification Indicator"),
    ("num_obs_below_mdl", "Num Obs Below MDL"),
    ("arithmetic_mean", "Arithmetic Mean"),
    ("arithmetic_standard_dev", "Arithmetic Standard Dev"),
    ("first_max_value", "1st Max Value"),
    ("first_max_datetime", "1st Max DateTime"),
    ("second_max_value", "2nd Max Value"),
    ("second_max_datetime", "2nd Max DateTime"),
    ("third_max_value", "3rd Max Value"),
    ("third_max_datetime", "3rd Max DateTime"),
    ("fourth_max_value", "4th Max Value"),
    ("fourth_max_datetime", "4th Max DateTime"),
    ("percentile_99", "99th Percentile"),
    ("percentile_98", "98th Percentile"),
    ("percentile_95", "95th Percentile"),
    ("percentile_90", "90th Percentile"),
    ("percentile_75", "75th Percentile"),
    ("percentile_50", "50th Percentile"),
    ("percentile_10", "10th Percentile"),
    ("date_of_last_change", "Date of Last Change"),
]

DAILY_KEY_FIELDS = [
    "State Code", "County Code", "Site Num", "Parameter Code", "POC",
    "Date Local", "Sample Duration", "Pollutant Standard", "Event Type", "Method Code",
]
ANNUAL_KEY_FIELDS = [
    "State Code", "County Code", "Site Num", "Parameter Code", "POC", "Year",
    "Sample Duration", "Pollutant Standard", "Metric Used", "Event Type", "Method Name",
]


def clean(value: str | None) -> str:
    return (value or "").strip()


def site_key(row: dict[str, str], site_field: str) -> tuple[str, str, str]:
    return clean(row["State Code"]), clean(row["County Code"]), clean(row[site_field])


def monitor_key(row: dict[str, str], site_field: str = "Site Num") -> tuple[str, str, str, str, str]:
    return site_key(row, site_field) + (clean(row["Parameter Code"]), clean(row["POC"]))


def source_rows(path: Path):
    with ZipFile(path) as archive:
        names = [name for name in archive.namelist() if name.lower().endswith(".csv")]
        if len(names) != 1:
            raise ValueError(f"Expected one CSV in {path.name}, found {names}")
        with archive.open(names[0]) as raw:
            text = io.TextIOWrapper(raw, encoding="utf-8-sig", newline="")
            yield from csv.DictReader(text)


def source_value(row: dict[str, str], column: str | None, generated: str | int | None = None) -> str:
    value = str(generated) if column is None and generated is not None else (row.get(column, "") if column else "")
    value = clean(value)
    return value if value else r"\N"


def write_csv(path: Path, columns: list[tuple[str, str | None]], records) -> int:
    path.parent.mkdir(parents=True, exist_ok=True)
    count = 0
    with path.open("w", encoding="utf-8", newline="") as handle:
        writer = csv.writer(handle, lineterminator="\n")
        writer.writerow([name for name, _ in columns])
        for values in records:
            writer.writerow(values)
            count += 1
    return count


def main() -> None:
    required = [RAW / "aqs_sites.zip", RAW / "aqs_monitors.zip", RAW / "daily_88101_2024.zip"]
    required.extend(RAW / f"annual_conc_by_monitor_{year}.zip" for year in YEARS)
    missing = [path.name for path in required if not path.exists()]
    if missing:
        raise SystemExit(f"Missing source ZIP files in {RAW}: {', '.join(missing)}")

    fact_sites: set[tuple[str, str, str]] = set()
    fact_monitors: set[tuple[str, str, str, str, str]] = set()
    annual_counts: dict[int, int] = {}
    annual_candidate_duplicates: dict[int, int] = {}
    trend_rows: dict[int, dict[tuple[str, str, str, str, str], tuple[Decimal, Decimal]]] = {}

    daily_candidates: set[tuple[str, ...]] = set()
    daily_count = 0
    for row in source_rows(RAW / "daily_88101_2024.zip"):
        if clean(row["Parameter Code"]) != PARAMETER_CODE:
            continue
        daily_count += 1
        fact_sites.add(site_key(row, "Site Num"))
        fact_monitors.add(monitor_key(row))
        daily_candidates.add(tuple(clean(row.get(field)) for field in DAILY_KEY_FIELDS))

    for year in YEARS:
        seen: set[tuple[str, ...]] = set()
        count = 0
        trend_rows[year] = {}
        for row in source_rows(RAW / f"annual_conc_by_monitor_{year}.zip"):
            if clean(row["Parameter Code"]) != PARAMETER_CODE:
                continue
            count += 1
            fact_sites.add(site_key(row, "Site Num"))
            fact_monitors.add(monitor_key(row))
            seen.add(tuple(clean(row.get(field)) for field in ANNUAL_KEY_FIELDS))
            if (
                clean(row["Pollutant Standard"]) == "PM25 24-hour 2012"
                and clean(row["Metric Used"]) == "Daily Mean"
                and clean(row["Sample Duration"]) == "24 HOUR"
                and clean(row["Event Type"]) == "No Events"
            ):
                trend_rows[year][monitor_key(row)] = (
                    Decimal(row["Arithmetic Mean"]),
                    Decimal(row["Observation Percent"]),
                )
        annual_counts[year] = count
        annual_candidate_duplicates[year] = count - len(seen)

    site_rows: dict[tuple[str, str, str], dict[str, str]] = {}
    for row in source_rows(RAW / "aqs_sites.zip"):
        key = site_key(row, "Site Number")
        if key in fact_sites:
            if key in site_rows:
                raise ValueError(f"Duplicate site metadata key: {key}")
            site_rows[key] = row

    monitor_rows: dict[tuple[str, str, str, str, str], dict[str, str]] = {}
    for row in source_rows(RAW / "aqs_monitors.zip"):
        key = monitor_key(row, "Site Number")
        if key in fact_monitors:
            if key in monitor_rows:
                raise ValueError(f"Duplicate monitor metadata key: {key}")
            monitor_rows[key] = row

    missing_sites = fact_sites - site_rows.keys()
    missing_monitors = fact_monitors - monitor_rows.keys()
    if missing_sites or missing_monitors:
        raise ValueError(f"Metadata join misses: sites={len(missing_sites)}, monitors={len(missing_monitors)}")
    if daily_count != len(daily_candidates):
        raise ValueError(f"Daily candidate-key duplicates found: {daily_count - len(daily_candidates)}")
    if any(annual_candidate_duplicates.values()):
        raise ValueError(f"Annual candidate-key duplicates found: {annual_candidate_duplicates}")

    site_ids = {key: number for number, key in enumerate(sorted(fact_sites), start=1)}
    monitor_ids = {key: number for number, key in enumerate(sorted(fact_monitors), start=1)}
    common_trend_monitors = set.intersection(*(set(trend_rows[year]) for year in YEARS))
    stable_75_monitors = {
        key for key in common_trend_monitors
        if min(trend_rows[year][key][1] for year in YEARS) >= 75
    }
    stable_panel_mean_raw = {
        year: sum(
            (trend_rows[year][key][0] for key in stable_75_monitors),
            Decimal(0),
        ) / len(stable_75_monitors)
        for year in YEARS
    }
    stable_panel_means = {
        str(year): float(value.quantize(Decimal("0.001"), rounding=ROUND_HALF_UP))
        for year, value in stable_panel_mean_raw.items()
    }
    stable_panel_changes = {
        str(year): None if year == min(YEARS) else round(
            float((stable_panel_mean_raw[year] - stable_panel_mean_raw[year - 1]).quantize(
                Decimal("0.001"), rounding=ROUND_HALF_UP
            )), 3
        )
        for year in YEARS
    }

    def site_records():
        for key, row in sorted(site_rows.items()):
            yield [source_value(row, source) if source else str(site_ids[key]) for _, source in SITE_COLUMNS]

    def monitor_records():
        for key, row in sorted(monitor_rows.items()):
            vals = []
            for name, source in MONITOR_COLUMNS:
                if name == "monitor_id":
                    vals.append(str(monitor_ids[key]))
                elif name == "site_id":
                    vals.append(str(site_ids[key[:3]]))
                else:
                    vals.append(source_value(row, source))
            yield vals

    site_path = OUT / "site.csv"
    monitor_path = OUT / "monitor.csv"
    daily_path = OUT / "daily_observation.csv"
    annual_path = OUT / "annual_monitor_summary.csv"
    table_counts = {
        "site": write_csv(site_path, SITE_COLUMNS, site_records()),
        "monitor": write_csv(monitor_path, MONITOR_COLUMNS, monitor_records()),
    }

    def daily_records():
        observation_id = 0
        for row in source_rows(RAW / "daily_88101_2024.zip"):
            if clean(row["Parameter Code"]) != PARAMETER_CODE:
                continue
            observation_id += 1
            key = monitor_key(row)
            values = []
            for name, source in DAILY_COLUMNS:
                if name == "daily_observation_id":
                    values.append(str(observation_id))
                elif name == "monitor_id":
                    values.append(str(monitor_ids[key]))
                else:
                    values.append(source_value(row, source))
            yield values

    table_counts["daily_observation"] = write_csv(daily_path, DAILY_COLUMNS, daily_records())

    def annual_records():
        summary_id = 0
        for year in YEARS:
            for row in source_rows(RAW / f"annual_conc_by_monitor_{year}.zip"):
                if clean(row["Parameter Code"]) != PARAMETER_CODE:
                    continue
                summary_id += 1
                key = monitor_key(row)
                values = []
                for name, source in ANNUAL_COLUMNS:
                    if name == "annual_summary_id":
                        values.append(str(summary_id))
                    elif name == "monitor_id":
                        values.append(str(monitor_ids[key]))
                    else:
                        values.append(source_value(row, source))
                yield values

    table_counts["annual_monitor_summary"] = write_csv(annual_path, ANNUAL_COLUMNS, annual_records())

    load_path = OUT / "load_aqs.sql"
    load_statements = ["USE aqs_pm25;"]
    for table, path, columns in [
        ("site", site_path, SITE_COLUMNS),
        ("monitor", monitor_path, MONITOR_COLUMNS),
        ("daily_observation", daily_path, DAILY_COLUMNS),
        ("annual_monitor_summary", annual_path, ANNUAL_COLUMNS),
    ]:
        escaped = str(path.resolve()).replace("\\", "\\\\").replace("'", "\\'")
        field_list = ", ".join(f"`{name}`" for name, _ in columns)
        load_statements.append(
            "LOAD DATA LOCAL INFILE '" + escaped + "' INTO TABLE `" + table + "` "
            "CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' ENCLOSED BY '\"' ESCAPED BY '\"' "
            "LINES TERMINATED BY '\\n' IGNORE 1 LINES (" + field_list + ");"
        )
    load_path.write_text("\n\n".join(load_statements) + "\n", encoding="utf-8")

    report = {
        "source": "EPA Air Quality System (AQS), parameter 88101 (PM2.5)",
        "profiled_on": date.today().isoformat(),
        "scope": {"daily": "2024-01-01 through 2024-12-31", "annual": "2019 through 2024"},
        "table_rows": table_counts,
        "table_columns": {"site": len(SITE_COLUMNS), "monitor": len(MONITOR_COLUMNS), "daily_observation": len(DAILY_COLUMNS), "annual_monitor_summary": len(ANNUAL_COLUMNS)},
        "annual_pm25_rows_by_year": annual_counts,
        "trend_panel": {
            "filters": {
                "pollutant_standard": "PM25 24-hour 2012",
                "metric_used": "Daily Mean",
                "sample_duration": "24 HOUR",
                "event_type": "No Events",
                "all_years": "2019-2024",
                "minimum_observation_percent_each_year": 75,
            },
            "qualifying_monitor_rows_by_year": {str(y): len(trend_rows[y]) for y in YEARS},
            "common_monitor_ids_without_coverage_filter": len(common_trend_monitors),
            "stable_monitor_ids_at_75_percent": len(stable_75_monitors),
            "equal_monitor_weighted_average_by_year": stable_panel_means,
            "change_from_prior_year": stable_panel_changes,
        },
        "daily_candidate_key_duplicates": daily_count - len(daily_candidates),
        "annual_candidate_key_duplicates_by_year": annual_candidate_duplicates,
        "site_metadata_join_misses": len(missing_sites),
        "monitor_metadata_join_misses": len(missing_monitors),
        "source_natural_keys": {
            "site": ["State Code", "County Code", "Site Number"],
            "monitor": ["State Code", "County Code", "Site Number", "Parameter Code", "POC"],
        },
        "fact_grains": {
            "daily_observation": "one EPA daily summary record at a monitor and source-defined date/duration/standard/event/method grain",
            "annual_monitor_summary": "one EPA annual summary record at a monitor and source-defined year/duration/standard/metric/event/method grain",
        },
        "notes": [
            "Empty source fields are written as \\N for MySQL NULL import.",
            "Daily and annual facts are separate grains; do not join them directly on monitor_id without matching period and aggregation definitions.",
            "State and county names are omitted from site to avoid repeating names functionally determined by their codes; coordinates and locality remain available.",
            "Method names repeated with method codes are omitted from monitor and daily tables; annual method name is retained because the annual source has no method code.",
        ],
    }
    (OUT / "validation_report.json").write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(report, indent=2))


if __name__ == "__main__":
    main()
