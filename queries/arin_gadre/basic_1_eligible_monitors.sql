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
