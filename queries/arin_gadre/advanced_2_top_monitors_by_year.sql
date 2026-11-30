USE aqs_pm25;

-- Advanced 2: Which monitors had the highest annual means within each year?
-- Ranks monitor summaries within year with a window function.
WITH ranked_monitors AS (
    SELECT
        a.summary_year,
        m.monitor_id,
        s.state_code,
        s.county_code,
        s.site_number,
        m.poc,
        a.arithmetic_mean,
        DENSE_RANK() OVER (
            PARTITION BY a.summary_year
            ORDER BY a.arithmetic_mean DESC
        ) AS concentration_rank
    FROM annual_monitor_summary AS a
    JOIN monitor AS m ON m.monitor_id = a.monitor_id
    JOIN site AS s ON s.site_id = m.site_id
    WHERE m.parameter_code = '88101'
      AND a.pollutant_standard = 'PM25 24-hour 2012'
      AND a.metric_used = 'Daily Mean'
      AND a.sample_duration = '24 HOUR'
      AND a.event_type = 'No Events'
)
SELECT *
FROM ranked_monitors
WHERE concentration_rank <= 10
ORDER BY summary_year, concentration_rank, monitor_id;
