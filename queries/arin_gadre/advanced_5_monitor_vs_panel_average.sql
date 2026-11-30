USE aqs_pm25;

-- Advanced 5: How far above or below its yearly baseline was each stable monitor?
-- Uses a window aggregate over the balanced panel.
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
       AND MIN(summary_year) = 2019
       AND MAX(summary_year) = 2024
       AND MIN(observation_percent) >= 75
)
SELECT
    e.summary_year,
    e.monitor_id,
    ROUND(e.arithmetic_mean, 3) AS monitor_annual_mean,
    ROUND(AVG(e.arithmetic_mean) OVER (PARTITION BY e.summary_year), 3) AS panel_year_average,
    ROUND(
        e.arithmetic_mean - AVG(e.arithmetic_mean) OVER (PARTITION BY e.summary_year),
        3
    ) AS difference_from_panel_average
FROM eligible_monitor_year AS e
JOIN stable_monitors AS s ON s.monitor_id = e.monitor_id
ORDER BY e.summary_year, difference_from_panel_average DESC;
