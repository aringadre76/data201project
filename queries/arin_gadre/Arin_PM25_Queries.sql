USE aqs_pm25;

-- Basic 1: How many comparable monitor summaries are available each year?
-- This first checks the balanced-trend analysis scope.
SELECT
    a.summary_year,
    COUNT(*) AS monitor_count
FROM annual_monitor_summary AS a
JOIN monitor AS m ON m.monitor_id = a.monitor_id
WHERE m.parameter_code = '88101'
  AND a.pollutant_standard = 'PM25 24-hour 2012'
  AND a.metric_used = 'Daily Mean'
  AND a.sample_duration = '24 HOUR'
  AND a.event_type = 'No Events'
GROUP BY a.summary_year
ORDER BY a.summary_year;

-- Basic 2: What were the mean and 95th-percentile monitor summaries by year?
-- This averages monitor-level summary values and is not a population-weighted estimate.
SELECT
    a.summary_year,
    COUNT(*) AS monitor_count,
    ROUND(AVG(a.arithmetic_mean), 3) AS average_monitor_annual_mean,
    ROUND(AVG(a.percentile_95), 3) AS average_monitor_95th_percentile
FROM annual_monitor_summary AS a
JOIN monitor AS m ON m.monitor_id = a.monitor_id
WHERE m.parameter_code = '88101'
  AND a.pollutant_standard = 'PM25 24-hour 2012'
  AND a.metric_used = 'Daily Mean'
  AND a.sample_duration = '24 HOUR'
  AND a.event_type = 'No Events'
GROUP BY a.summary_year
ORDER BY a.summary_year;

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
       AND MIN(summary_year) = 2019
       AND MAX(summary_year) = 2024
       AND MIN(observation_percent) >= 75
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

-- Advanced 2: Which monitors had the highest annual means within each year?
-- Ranks monitor summaries within year with a window function.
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
)
SELECT *
FROM ranked_monitors
WHERE concentration_rank <= 10
ORDER BY summary_year, concentration_rank, monitor_id;

-- Advanced 3: Which monitor-years exceeded that year's overall monitor mean?
-- Uses a correlated subquery to compare each row against its year-specific baseline.
SELECT
    a.summary_year,
    m.monitor_id,
    s.state_code,
    s.county_code,
    s.site_number,
    m.poc,
    ROUND(a.arithmetic_mean, 3) AS monitor_annual_mean,
    ROUND((
        SELECT AVG(a2.arithmetic_mean)
        FROM annual_monitor_summary AS a2
        JOIN monitor AS m2 ON m2.monitor_id = a2.monitor_id
        WHERE a2.summary_year = a.summary_year
          AND m2.parameter_code = '88101'
          AND a2.pollutant_standard = 'PM25 24-hour 2012'
          AND a2.metric_used = 'Daily Mean'
          AND a2.sample_duration = '24 HOUR'
          AND a2.event_type = 'No Events'
    ), 3) AS year_monitor_average
FROM annual_monitor_summary AS a
JOIN monitor AS m ON m.monitor_id = a.monitor_id
JOIN site AS s ON s.site_id = m.site_id
WHERE m.parameter_code = '88101'
  AND a.pollutant_standard = 'PM25 24-hour 2012'
  AND a.metric_used = 'Daily Mean'
  AND a.sample_duration = '24 HOUR'
  AND a.event_type = 'No Events'
  AND a.arithmetic_mean > (
      SELECT AVG(a2.arithmetic_mean)
      FROM annual_monitor_summary AS a2
      JOIN monitor AS m2 ON m2.monitor_id = a2.monitor_id
      WHERE a2.summary_year = a.summary_year
        AND m2.parameter_code = '88101'
        AND a2.pollutant_standard = 'PM25 24-hour 2012'
        AND a2.metric_used = 'Daily Mean'
        AND a2.sample_duration = '24 HOUR'
        AND a2.event_type = 'No Events'
  )
ORDER BY a.summary_year, a.arithmetic_mean DESC;

-- Advanced 4: Create a reusable, consistently filtered view for trend analysis.
CREATE OR REPLACE VIEW v_pm25_annual_2012_daily_mean AS
SELECT
    a.annual_summary_id,
    a.monitor_id,
    a.summary_year,
    a.arithmetic_mean,
    a.percentile_95,
    a.observation_percent,
    a.completeness_indicator,
    a.certification_indicator
FROM annual_monitor_summary AS a
JOIN monitor AS m ON m.monitor_id = a.monitor_id
WHERE m.parameter_code = '88101'
  AND a.pollutant_standard = 'PM25 24-hour 2012'
  AND a.metric_used = 'Daily Mean'
  AND a.sample_duration = '24 HOUR'
  AND a.event_type = 'No Events';

-- Query the view to see trends while retaining coverage indicators.
SELECT
    summary_year,
    COUNT(*) AS monitor_count,
    ROUND(AVG(arithmetic_mean), 3) AS average_monitor_annual_mean,
    ROUND(AVG(observation_percent), 1) AS average_observation_percent,
    SUM(completeness_indicator = 'Y') AS complete_monitor_count
FROM v_pm25_annual_2012_daily_mean
GROUP BY summary_year
ORDER BY summary_year;

-- Advanced 5: How far above or below its yearly baseline was each stable monitor?
-- Uses a window aggregate over the balanced panel.
WITH eligible_monitor_year AS (
    SELECT
        a.monitor_id,
        a.summary_year,
        a.arithmetic_mean,
        a.observation_percent
    FROM v_pm25_annual_2012_daily_mean AS a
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
