USE aqs_pm25;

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
    SUM(CASE WHEN completeness_indicator = 'Y' THEN 1 ELSE 0 END) AS complete_monitor_count
FROM v_pm25_annual_2012_daily_mean
GROUP BY summary_year
ORDER BY summary_year;
