USE aqs_pm25;

-- Advanced 1: Which states are above or below the national annual average?
-- Presentation candidate: CTEs and comparative analysis.
WITH filtered_annual AS (
    SELECT a.summary_year, s.state_code, a.arithmetic_mean
    FROM annual_monitor_summary AS a
    JOIN monitor AS m ON m.monitor_id = a.monitor_id
    JOIN site AS s ON s.site_id = m.site_id
    WHERE m.parameter_code = '88101'
      AND a.pollutant_standard = 'PM25 24-hour 2012'
      AND a.metric_used = 'Daily Mean'
      AND a.sample_duration = '24 HOUR'
      AND a.event_type = 'No Events'
      AND a.arithmetic_mean IS NOT NULL
), state_year_averages AS (
    SELECT summary_year, state_code, AVG(arithmetic_mean) AS state_average_pm25
    FROM filtered_annual
    GROUP BY summary_year, state_code
), national_year_averages AS (
    SELECT summary_year, AVG(arithmetic_mean) AS national_average_pm25
    FROM filtered_annual
    GROUP BY summary_year
)
SELECT sya.summary_year, sya.state_code,
    ROUND(sya.state_average_pm25, 3) AS state_average_pm25,
    ROUND(nya.national_average_pm25, 3) AS national_average_pm25,
    ROUND(sya.state_average_pm25 - nya.national_average_pm25, 3)
        AS difference_from_national
FROM state_year_averages AS sya
JOIN national_year_averages AS nya
  ON nya.summary_year = sya.summary_year
ORDER BY sya.summary_year, difference_from_national DESC;
