USE aqs_pm25;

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
