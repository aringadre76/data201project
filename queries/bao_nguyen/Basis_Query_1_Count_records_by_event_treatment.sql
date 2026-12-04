USE aqs_pm25;

SELECT
    summary_year,
    event_type,
    COUNT(*) AS summary_count,
    COUNT(DISTINCT monitor_id) AS monitor_count
FROM annual_monitor_summary
WHERE sample_duration = '24 HOUR'
  AND pollutant_standard = 'PM25 24-hour 2012'
  AND metric_used = 'Daily Mean'
GROUP BY
    summary_year,
    event_type
ORDER BY
    summary_year,
    event_type;