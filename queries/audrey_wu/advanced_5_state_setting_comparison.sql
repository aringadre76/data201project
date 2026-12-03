USE aqs_pm25;

-- Advanced 5: Across 2019–2024, which site settings are highest within each state?
WITH filtered_annual AS (
    SELECT s.state_code, s.location_setting, a.arithmetic_mean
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
), state_setting_averages AS (
    SELECT state_code, location_setting, AVG(arithmetic_mean) AS setting_average_pm25
    FROM filtered_annual
    GROUP BY state_code, location_setting
), state_maximums AS (
    SELECT state_code, MAX(setting_average_pm25) AS maximum_setting_average_pm25
    FROM state_setting_averages
    GROUP BY state_code
)
SELECT ssa.state_code, ssa.location_setting, ROUND(ssa.setting_average_pm25, 3) AS average_annual_pm25
FROM state_setting_averages AS ssa
JOIN state_maximums AS sm
  ON sm.state_code = ssa.state_code
 AND sm.maximum_setting_average_pm25 = ssa.setting_average_pm25
ORDER BY ssa.state_code;
