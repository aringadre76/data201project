USE aqs_pm25;

WITH setting_sensitivity AS (
    SELECT
        v.summary_year,
        s.location_setting,
        COUNT(DISTINCT v.monitor_id) AS monitor_count,
        ROUND(AVG(v.mean_events_included), 3)
            AS average_included_pm25,
        ROUND(AVG(v.mean_events_excluded), 3)
            AS average_excluded_pm25,
        ROUND(AVG(v.included_minus_excluded), 3)
            AS average_difference

    FROM event_sensitivity AS v
    JOIN monitor AS m
        ON v.monitor_id = m.monitor_id
    JOIN site AS s
        ON m.site_id = s.site_id

    WHERE s.location_setting IS NOT NULL

    GROUP BY
        v.summary_year,
        s.location_setting
)

SELECT
    summary_year,
    location_setting,
    monitor_count,
    average_included_pm25,
    average_excluded_pm25,
    average_difference,

    DENSE_RANK() OVER (
        PARTITION BY summary_year
        ORDER BY average_difference DESC
    ) AS sensitivity_rank

FROM setting_sensitivity
ORDER BY
    summary_year,
    sensitivity_rank,
    location_setting;