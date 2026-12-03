USE aqs_pm25;

-- Advanced 3: Which state had the highest average annual PM2.5 each year?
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
), yearly_maximums AS (
    SELECT summary_year, MAX(state_average_pm25) AS maximum_state_average_pm25
    FROM state_year_averages
    GROUP BY summary_year
)
SELECT sya.summary_year, sya.state_code, ROUND(sya.state_average_pm25, 3) AS average_annual_pm25
FROM state_year_averages AS sya
JOIN yearly_maximums AS ym
  ON ym.summary_year = sya.summary_year
 AND ym.maximum_state_average_pm25 = sya.state_average_pm25
ORDER BY sya.summary_year;




