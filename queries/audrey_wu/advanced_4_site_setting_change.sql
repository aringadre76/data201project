USE aqs_pm25;

-- Advanced 4: Which site settings changed the most between 2019 and 2024?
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
      AND a.summary_year IN (2019, 2024)
), setting_changes AS (
    SELECT
        location_setting,
        AVG(CASE WHEN summary_year = 2019 THEN arithmetic_mean END)
            AS pm25_2019,
        AVG(CASE WHEN summary_year = 2024 THEN arithmetic_mean END)
            AS pm25_2024
    FROM filtered_annual
    GROUP BY location_setting
)
SELECT
    location_setting,
    ROUND(pm25_2019, 3) AS pm25_2019,
    ROUND(pm25_2024, 3) AS pm25_2024,
    ROUND(pm25_2024 - pm25_2019, 3) AS absolute_change,
    ROUND(100 * (pm25_2024 - pm25_2019) / NULLIF(pm25_2019, 0), 2)
        AS percent_change
FROM setting_changes
WHERE pm25_2019 IS NOT NULL
  AND pm25_2024 IS NOT NULL
ORDER BY percent_change;
