USE aqs_pm25;

-- Advanced 2: How did each site setting's annual average change over time?
WITH filtered_annual AS (
    SELECT a.summary_year, s.location_setting, a.arithmetic_mean
    FROM annual_monitor_summary AS a
    JOIN monitor AS m ON m.monitor_id = a.monitor_id
    JOIN site AS s ON s.site_id = m.site_id
    WHERE m.parameter_code = '88101'
      AND a.pollutant_standard = 'PM25 24-hour 2012'
      AND a.metric_used = 'Daily Mean'
      AND a.sample_duration = '24 HOUR'
      AND a.event_type = 'No Events'
      AND s.location_setting IS NOT NULL
      AND a.arithmetic_mean IS NOT NULL
), setting_year_averages AS (
    SELECT summary_year, location_setting, AVG(arithmetic_mean) AS setting_average_pm25, COUNT(*) AS summary_row_count
    FROM filtered_annual
    GROUP BY summary_year, location_setting
)
SELECT summary_year, location_setting, summary_row_count, ROUND(setting_average_pm25, 3) AS setting_average_pm25
FROM setting_year_averages
ORDER BY summary_year, setting_average_pm25 DESC;
