USE aqs_pm25;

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
