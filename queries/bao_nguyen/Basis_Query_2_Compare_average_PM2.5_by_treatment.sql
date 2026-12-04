USE aqs_pm25;

SELECT
    summary_year,
    event_type,
    COUNT(DISTINCT monitor_id) AS monitor_count,
    ROUND(AVG(arithmetic_mean), 3) AS average_pm25,
    ROUND(AVG(exceptional_data_count), 2)
        AS average_exceptional_data_count
FROM annual_monitor_summary
WHERE sample_duration = '24 HOUR'
  AND pollutant_standard = 'PM25 24-hour 2012'
  AND metric_used = 'Daily Mean'
  AND arithmetic_mean IS NOT NULL
GROUP BY
    summary_year,
    event_type
ORDER BY
    summary_year,
    average_pm25 DESC;