USE aqs_pm25;

-- Yanyu Zhu
-- Daily extremes and seasonal patterns


-- =========================================================
-- Basic Query 1: Monthly reading coverage
-- Question: How many valid daily PM2.5 readings and monitors
-- were recorded in each month of 2024?
-- =========================================================

SELECT
    MONTH(d.date_local) AS month_number,
    MONTHNAME(d.date_local) AS month_name,
    COUNT(*) AS reading_count,
    COUNT(DISTINCT d.monitor_id) AS monitor_count
FROM daily_observation AS d
JOIN monitor AS m
    ON m.monitor_id = d.monitor_id
WHERE m.parameter_code = '88101'
  AND d.sample_duration = '24 HOUR'
  AND d.arithmetic_mean IS NOT NULL
  AND d.date_local >= '2024-01-01'
  AND d.date_local < '2025-01-01'
GROUP BY MONTH(d.date_local), MONTHNAME(d.date_local)
ORDER BY month_number;


-- =========================================================
-- Basic Query 2: Highest daily PM2.5 readings
-- Question: Which monitor-days had the highest daily PM2.5
-- readings in 2024?
-- =========================================================

SELECT
    d.date_local,
    s.state_code,
    s.county_code,
    s.site_number,
    s.city_name,
    m.monitor_id,
    ROUND(d.arithmetic_mean, 3) AS daily_pm25
FROM daily_observation AS d
JOIN monitor AS m
    ON m.monitor_id = d.monitor_id
JOIN site AS s
    ON s.site_id = m.site_id
WHERE m.parameter_code = '88101'
  AND d.sample_duration = '24 HOUR'
  AND d.arithmetic_mean IS NOT NULL
  AND d.date_local >= '2024-01-01'
  AND d.date_local < '2025-01-01'
ORDER BY
    d.arithmetic_mean DESC,
    d.date_local ASC
LIMIT 20;


-- =========================================================
-- Advanced Query 1: Top states by monthly average
-- Question: Which states had the highest average daily PM2.5
-- in each month of 2024?
-- =========================================================

WITH state_monthly AS (
    SELECT
        MONTH(d.date_local) AS month_number,
        MONTHNAME(d.date_local) AS month_name,
        s.state_code,
        COUNT(*) AS reading_count,
        ROUND(AVG(d.arithmetic_mean), 3)
            AS monthly_state_average_pm25
    FROM daily_observation AS d
    JOIN monitor AS m
        ON m.monitor_id = d.monitor_id
    JOIN site AS s
        ON s.site_id = m.site_id
    WHERE m.parameter_code = '88101'
      AND d.sample_duration = '24 HOUR'
      AND d.arithmetic_mean IS NOT NULL
      AND d.date_local >= '2024-01-01'
      AND d.date_local < '2025-01-01'
    GROUP BY
        MONTH(d.date_local),
        MONTHNAME(d.date_local),
        s.state_code
    HAVING COUNT(*) >= 30),
ranked_states AS (
    SELECT
        month_number,
        month_name,
        state_code,
        reading_count,
        monthly_state_average_pm25,
        ROW_NUMBER() OVER (
            PARTITION BY month_number
            ORDER BY monthly_state_average_pm25 DESC, state_code
        ) AS state_rank
    FROM state_monthly)
SELECT
    month_number,
    month_name,
    state_rank,
    state_code,
    reading_count,
    monthly_state_average_pm25
FROM ranked_states
WHERE state_rank <= 3
ORDER BY
    month_number,
    state_rank;


-- =========================================================
-- Advanced Query 2: Extreme-reading share by state
-- Question: Which states had the highest percentage of daily
-- readings above the calculated extreme threshold?
-- =========================================================

WITH extreme_threshold AS (
    SELECT
        AVG(d2.arithmetic_mean)
        + STDDEV_POP(d2.arithmetic_mean) AS threshold
    FROM daily_observation AS d2
    JOIN monitor AS m2
        ON m2.monitor_id = d2.monitor_id
    WHERE m2.parameter_code = '88101'
      AND d2.sample_duration = '24 HOUR'
      AND d2.arithmetic_mean IS NOT NULL
      AND d2.date_local >= '2024-01-01'
      AND d2.date_local < '2025-01-01'
),
state_totals AS (
    SELECT
        s.state_code,
        COUNT(*) AS total_readings,
        SUM(
            CASE
                WHEN d.arithmetic_mean > t.threshold THEN 1
                ELSE 0
            END
        ) AS extreme_readings,
        COUNT(DISTINCT d.monitor_id) AS monitor_count
    FROM daily_observation AS d
    JOIN monitor AS m
        ON m.monitor_id = d.monitor_id
    JOIN site AS s
        ON s.site_id = m.site_id
    CROSS JOIN extreme_threshold AS t
    WHERE m.parameter_code = '88101'
      AND d.sample_duration = '24 HOUR'
      AND d.arithmetic_mean IS NOT NULL
      AND d.date_local >= '2024-01-01'
      AND d.date_local < '2025-01-01'
    GROUP BY
        s.state_code
)
SELECT
    state_code,
    monitor_count,
    total_readings,
    extreme_readings,
    ROUND(
        extreme_readings * 100.0
        / NULLIF(total_readings, 0),
        2
    ) AS extreme_reading_percentage
FROM state_totals
WHERE total_readings >= 100
ORDER BY
    extreme_reading_percentage DESC,
    extreme_readings DESC;


-- =========================================================
-- Advanced Query 3: Daily extremes by state
-- Question: Which states recorded unusually high daily PM2.5
-- readings in 2024?
-- =========================================================

SELECT
    s.state_code,
    COUNT(*) AS extreme_reading_count,
    COUNT(DISTINCT d.date_local) AS extreme_days,
    COUNT(DISTINCT d.monitor_id) AS monitors_with_extremes,
    ROUND(AVG(d.arithmetic_mean), 3) AS average_extreme_pm25,
    ROUND(MAX(d.arithmetic_mean), 3) AS maximum_pm25,
    ROUND(t.extreme_threshold, 3) AS national_extreme_threshold
FROM daily_observation AS d
JOIN monitor AS m
    ON m.monitor_id = d.monitor_id
JOIN site AS s
    ON s.site_id = m.site_id
CROSS JOIN (
    SELECT
        AVG(d2.arithmetic_mean)
        + STDDEV_POP(d2.arithmetic_mean) AS extreme_threshold
    FROM daily_observation AS d2
    JOIN monitor AS m2
        ON m2.monitor_id = d2.monitor_id
    WHERE m2.parameter_code = '88101'
      AND d2.sample_duration = '24 HOUR'
      AND d2.arithmetic_mean IS NOT NULL
      AND d2.date_local >= '2024-01-01'
      AND d2.date_local < '2025-01-01'
) AS t
WHERE m.parameter_code = '88101'
  AND d.sample_duration = '24 HOUR'
  AND d.arithmetic_mean IS NOT NULL
  AND d.date_local >= '2024-01-01'
  AND d.date_local < '2025-01-01'
  AND d.arithmetic_mean > t.extreme_threshold
GROUP BY
    s.state_code,
    t.extreme_threshold
ORDER BY
    extreme_reading_count DESC,
    maximum_pm25 DESC;


-- =========================================================
-- Advanced Query 4: Monthly seasonal pattern
-- Question: Which months had average daily PM2.5 above the 2024 annual average?
-- =========================================================

SELECT
    MONTH(d.date_local) AS month_number,
    MONTHNAME(d.date_local) AS month_name,
    COUNT(*) AS reading_count,
    COUNT(DISTINCT d.monitor_id) AS monitor_count,
    ROUND(AVG(d.arithmetic_mean), 3) AS monthly_average_pm25,
    ROUND(t.annual_average_pm25, 3) AS annual_average_pm25,
    ROUND(AVG(d.arithmetic_mean) - t.annual_average_pm25,3) AS difference_from_annual_average,
    CASE WHEN AVG(d.arithmetic_mean) > t.annual_average_pm25
            THEN 'Above annual average'
         ELSE 'At or below annual average'
    END AS comparison
FROM daily_observation AS d
JOIN monitor AS m ON m.monitor_id = d.monitor_id
CROSS JOIN (SELECT AVG(d2.arithmetic_mean) AS annual_average_pm25
			FROM daily_observation AS d2
			JOIN monitor AS m2 ON m2.monitor_id = d2.monitor_id
			WHERE m2.parameter_code = '88101'
			  AND d2.sample_duration = '24 HOUR'
			  AND d2.arithmetic_mean IS NOT NULL
			  AND d2.date_local >= '2024-01-01'
			  AND d2.date_local < '2025-01-01') AS t
WHERE m.parameter_code = '88101'
  AND d.sample_duration = '24 HOUR'
  AND d.arithmetic_mean IS NOT NULL
  AND d.date_local >= '2024-01-01'
  AND d.date_local < '2025-01-01'
GROUP BY MONTH(d.date_local), MONTHNAME(d.date_local),t.annual_average_pm25
ORDER BY month_number;


-- =========================================================
-- Advanced Query 5: Monitor-specific daily outliers
-- Question: Which monitor-days were unusually high compared
-- with the monitor's own 2024 average?
-- =========================================================

SELECT
    d.date_local,
    s.state_code,
    s.county_code,
    s.site_number,
    s.city_name,
    m.monitor_id,
    ROUND(d.arithmetic_mean, 3) AS daily_pm25,
    ROUND(b.monitor_average_pm25, 3) AS monitor_average_pm25,
    ROUND(b.monitor_stddev_pm25, 3) AS monitor_stddev_pm25,
    ROUND(
        (d.arithmetic_mean - b.monitor_average_pm25)
        / NULLIF(b.monitor_stddev_pm25, 0),
        2
    ) AS standard_deviations_above_mean
FROM daily_observation AS d
JOIN monitor AS m
    ON m.monitor_id = d.monitor_id
JOIN site AS s
    ON s.site_id = m.site_id
JOIN (
    SELECT
        d2.monitor_id,
        AVG(d2.arithmetic_mean) AS monitor_average_pm25,
        STDDEV_POP(d2.arithmetic_mean) AS monitor_stddev_pm25
    FROM daily_observation AS d2
    JOIN monitor AS m2
        ON m2.monitor_id = d2.monitor_id
    WHERE m2.parameter_code = '88101'
      AND d2.sample_duration = '24 HOUR'
      AND d2.arithmetic_mean IS NOT NULL
      AND d2.date_local >= '2024-01-01'
      AND d2.date_local < '2025-01-01'
    GROUP BY
        d2.monitor_id
    HAVING COUNT(*) >= 30
       AND STDDEV_POP(d2.arithmetic_mean) > 0
) AS b
    ON b.monitor_id = d.monitor_id
WHERE m.parameter_code = '88101'
  AND d.sample_duration = '24 HOUR'
  AND d.arithmetic_mean IS NOT NULL
  AND d.date_local >= '2024-01-01'
  AND d.date_local < '2025-01-01'
  AND d.arithmetic_mean >
      b.monitor_average_pm25 + 2 * b.monitor_stddev_pm25
ORDER BY
    standard_deviations_above_mean DESC,
    d.arithmetic_mean DESC
LIMIT 100;