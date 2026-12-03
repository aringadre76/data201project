USE aqs_pm25;

-- Basic 2: How does average annual PM2.5 vary by state?
SELECT
    s.state_code,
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
  AND a.arithmetic_mean IS NOT NULL
GROUP BY s.state_code
ORDER BY average_annual_pm25 DESC;
