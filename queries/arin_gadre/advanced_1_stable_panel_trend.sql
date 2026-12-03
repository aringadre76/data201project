USE aqs_pm25;

-- Advanced 1: Did the average annual mean change across a fixed six-year monitor panel?
-- Presentation candidate. Uses CTEs plus LAG so the yearly changes compare the same monitors.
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
