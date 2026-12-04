import os

import pymysql
from flask import Flask, render_template
from decimal import Decimal

app = Flask(__name__)


def get_connection():
    """Open a connection using environment variables or local defaults."""
    return pymysql.connect(
        host=os.getenv("MYSQL_HOST", "127.0.0.1"),
        port=int(os.getenv("MYSQL_PORT", "3306")),
        user=os.getenv("MYSQL_USER", "root"),
        password=os.getenv("MYSQL_PASSWORD", ""),
        database=os.getenv("MYSQL_DATABASE", "aqs_pm25"),
        cursorclass=pymysql.cursors.DictCursor,
        autocommit=True,)


MONTHLY_QUERY = """
SELECT
    MONTH(d.date_local) AS month_number,
    MONTHNAME(d.date_local) AS month_name,
    COUNT(*) AS reading_count,
    COUNT(DISTINCT d.monitor_id) AS monitor_count,
    ROUND(AVG(d.arithmetic_mean), 3) AS monthly_average_pm25,
    ROUND(t.annual_average_pm25, 3) AS annual_average_pm25,
    ROUND(AVG(d.arithmetic_mean) - t.annual_average_pm25, 3)
        AS difference_from_annual_average,
    CASE
        WHEN AVG(d.arithmetic_mean) > t.annual_average_pm25
            THEN 'Above annual average'
        ELSE 'At or below annual average'
    END AS comparison
FROM daily_observation AS d
JOIN monitor AS m
    ON m.monitor_id = d.monitor_id
CROSS JOIN (
    SELECT AVG(d2.arithmetic_mean) AS annual_average_pm25
    FROM daily_observation AS d2
    JOIN monitor AS m2
        ON m2.monitor_id = d2.monitor_id
    WHERE m2.parameter_code = '88101'
      AND d2.sample_duration = '24 HOUR'
      AND d2.arithmetic_mean IS NOT NULL
      AND d2.date_local >= '2024-01-01'
      AND d2.date_local < '2025-01-01'
) AS t
WHERE m.parameter_code = '88101'
  AND d.sample_duration = '24 HOUR'
  AND d.arithmetic_mean IS NOT NULL
  AND d.date_local >= '2024-01-01'
  AND d.date_local < '2025-01-01'
GROUP BY
    MONTH(d.date_local),
    MONTHNAME(d.date_local),
    t.annual_average_pm25
ORDER BY month_number;
"""


EXTREMES_QUERY = """
SELECT
    s.state_code,
    COUNT(*) AS extreme_reading_count,
    COUNT(DISTINCT d.date_local) AS extreme_days,
    COUNT(DISTINCT d.monitor_id) AS monitors_with_extremes,
    ROUND(AVG(d.arithmetic_mean), 3) AS average_extreme_pm25,
    ROUND(MAX(d.arithmetic_mean), 3) AS maximum_pm25,
    ROUND(t.extreme_threshold, 3) AS national_extreme_threshold
FROM daily_observation AS d
JOIN monitor AS m
    ON m.monitor_id = d.monitor_id
JOIN site AS s
    ON s.site_id = m.site_id
CROSS JOIN (
    SELECT
        AVG(d2.arithmetic_mean)
        + STDDEV_POP(d2.arithmetic_mean) AS extreme_threshold
    FROM daily_observation AS d2
    JOIN monitor AS m2
        ON m2.monitor_id = d2.monitor_id
    WHERE m2.parameter_code = '88101'
      AND d2.sample_duration = '24 HOUR'
      AND d2.arithmetic_mean IS NOT NULL
      AND d2.date_local >= '2024-01-01'
      AND d2.date_local < '2025-01-01'
) AS t
WHERE m.parameter_code = '88101'
  AND d.sample_duration = '24 HOUR'
  AND d.arithmetic_mean IS NOT NULL
  AND d.date_local >= '2024-01-01'
  AND d.date_local < '2025-01-01'
  AND d.arithmetic_mean > t.extreme_threshold
GROUP BY
    s.state_code,
    t.extreme_threshold
ORDER BY extreme_reading_count DESC, maximum_pm25 DESC
LIMIT 15;
"""

SITE_SETTING_QUERY = """
SELECT
    s.location_setting,
    COUNT(*) AS summary_row_count,
    COUNT(DISTINCT a.monitor_id) AS monitor_count,
    ROUND(AVG(a.arithmetic_mean), 3) AS average_annual_pm25
FROM annual_monitor_summary AS a
JOIN monitor AS m ON m.monitor_id = a.monitor_id
JOIN site AS s ON s.site_id = m.site_id
WHERE m.parameter_code = '88101'
  AND a.pollutant_standard = 'PM25 24-hour 2012'
  AND a.metric_used = 'Daily Mean'
  AND a.sample_duration = '24 HOUR'
  AND a.event_type = 'No Events'
  AND s.location_setting IS NOT NULL
  AND a.arithmetic_mean IS NOT NULL
GROUP BY s.location_setting
ORDER BY average_annual_pm25 DESC;
"""

SETTING_TREND_QUERY = """
SELECT
    a.summary_year,
    s.location_setting,
    COUNT(*) AS summary_row_count,
    ROUND(AVG(a.arithmetic_mean), 3) AS setting_average_pm25
FROM annual_monitor_summary AS a
JOIN monitor AS m ON m.monitor_id = a.monitor_id
JOIN site AS s ON s.site_id = m.site_id
WHERE m.parameter_code = '88101'
  AND a.pollutant_standard = 'PM25 24-hour 2012'
  AND a.metric_used = 'Daily Mean'
  AND a.sample_duration = '24 HOUR'
  AND a.event_type = 'No Events'
  AND s.location_setting IS NOT NULL
  AND a.arithmetic_mean IS NOT NULL
GROUP BY a.summary_year, s.location_setting
ORDER BY a.summary_year, setting_average_pm25 DESC;
"""

STABLE_PANEL_QUERY = """
WITH eligible_monitor_year AS (
    SELECT
        a.monitor_id,
        a.summary_year,
        a.arithmetic_mean,
        a.observation_percent
    FROM annual_monitor_summary AS a
    JOIN monitor AS m ON m.monitor_id = a.monitor_id
    WHERE m.parameter_code = '88101'
      AND a.pollutant_standard = 'PM25 24-hour 2012'
      AND a.metric_used = 'Daily Mean'
      AND a.sample_duration = '24 HOUR'
      AND a.event_type = 'No Events'
), stable_monitors AS (
    SELECT monitor_id
    FROM eligible_monitor_year
    GROUP BY monitor_id
    HAVING COUNT(*) = 6
       AND COUNT(DISTINCT summary_year) = 6
       AND MIN(summary_year) = 2019
       AND MAX(summary_year) = 2024
       AND COUNT(observation_percent) = 6
       AND MIN(observation_percent) >= 75
       AND COUNT(arithmetic_mean) = 6
), stable_panel_by_year AS (
    SELECT
        e.summary_year,
        AVG(e.arithmetic_mean) AS panel_average_annual_mean,
        COUNT(*) AS stable_monitor_count
    FROM eligible_monitor_year AS e
    JOIN stable_monitors AS s ON s.monitor_id = e.monitor_id
    GROUP BY e.summary_year
)
SELECT
    summary_year,
    stable_monitor_count,
    ROUND(panel_average_annual_mean, 3) AS panel_average_annual_mean,
    ROUND(
        panel_average_annual_mean
        - LAG(panel_average_annual_mean) OVER (ORDER BY summary_year),
        3
    ) AS change_from_prior_year
FROM stable_panel_by_year
ORDER BY summary_year;
"""

TOP_MONITORS_QUERY = """
WITH ranked_monitors AS (
    SELECT
        a.summary_year,
        m.monitor_id,
        s.state_code,
        s.county_code,
        s.site_number,
        m.poc,
        a.arithmetic_mean,
        DENSE_RANK() OVER (
            PARTITION BY a.summary_year
            ORDER BY a.arithmetic_mean DESC
        ) AS concentration_rank
    FROM annual_monitor_summary AS a
    JOIN monitor AS m ON m.monitor_id = a.monitor_id
    JOIN site AS s ON s.site_id = m.site_id
    WHERE m.parameter_code = '88101'
      AND a.pollutant_standard = 'PM25 24-hour 2012'
      AND a.metric_used = 'Daily Mean'
      AND a.sample_duration = '24 HOUR'
      AND a.event_type = 'No Events'
      AND a.arithmetic_mean IS NOT NULL
)
SELECT
    summary_year,
    monitor_id,
    state_code,
    county_code,
    site_number,
    poc,
    ROUND(arithmetic_mean, 3) AS arithmetic_mean,
    concentration_rank
FROM ranked_monitors
WHERE concentration_rank <= 10
ORDER BY summary_year, concentration_rank, monitor_id;
"""

EVENT_SENSITIVITY_QUERY = """
SELECT *
FROM event_sensitivity
ORDER BY summary_year, included_minus_excluded DESC;
"""

EVENT_IMPACT_BY_YEAR_QUERY = """
SELECT *
FROM event_impact_by_year
ORDER BY summary_year;
"""

TOP_SENSITIVITY_MONITORS_QUERY = """
SELECT *
FROM top_sensitive_monitors
ORDER BY summary_year, sensitivity_rank;
"""

def run_query(sql):
    connection = get_connection()
    try:
        with connection.cursor() as cursor:
            cursor.execute(sql)
            rows = cursor.fetchall()
        return [
    {
        key: float(value) if isinstance(value, Decimal) else value
        for key, value in row.items()
    }
    for row in rows
]
    finally:
        connection.close()


@app.route("/")
def dashboard():
    try:
        monthly_rows = run_query(MONTHLY_QUERY)
        extreme_rows = run_query(EXTREMES_QUERY)
        site_setting_rows = run_query(SITE_SETTING_QUERY)
        setting_trend_rows = run_query(SETTING_TREND_QUERY)
        stable_panel_rows = run_query(STABLE_PANEL_QUERY)
        top_monitor_rows = run_query(TOP_MONITORS_QUERY)
        top_monitor_years = sorted(
            {row["summary_year"] for row in top_monitor_rows},
            reverse=True,
        )
        event_sensitivity_rows = run_query(EVENT_SENSITIVITY_QUERY)
        event_impact_rows = run_query(EVENT_IMPACT_BY_YEAR_QUERY)
        top_sensitive_monitors_rows = run_query(TOP_SENSITIVITY_MONITORS_QUERY)

        return render_template(
            "dashboard.html",
            monthly_rows=monthly_rows,
            extreme_rows=extreme_rows,
            site_setting_rows=site_setting_rows,
            setting_trend_rows=setting_trend_rows,
            stable_panel_rows=stable_panel_rows,
            top_monitor_rows=top_monitor_rows,
            top_monitor_years=top_monitor_years,
            event_sensitivity_rows=event_sensitivity_rows,
            event_impact_rows=event_impact_rows,
            top_sensitive_monitors_rows=top_sensitive_monitors_rows,
            error=None,
        )
    except Exception as exc:
        return render_template(
            "dashboard.html",
            monthly_rows=[],
            extreme_rows=[],
            site_setting_rows=[],
            setting_trend_rows=[],
            stable_panel_rows=[],
            top_monitor_rows=[],
            top_monitor_years=[],
            event_sensitivity_rows=[],
            event_impact_rows=[],
            top_sensitive_monitors_rows=[],
            error=str(exc),
        ), 500


if __name__ == "__main__":
    app.run(debug=True, host="127.0.0.1", port=5002)
