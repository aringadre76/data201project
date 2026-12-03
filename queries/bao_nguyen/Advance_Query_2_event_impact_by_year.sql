USE aqs_pm25;

DROP VIEW IF EXISTS event_impact_by_year;

CREATE VIEW event_impact_by_year AS
SELECT
    summary_year,
    COUNT(*) AS comparable_monitor_count,

    ROUND(AVG(mean_events_included), 3)
        AS avg_mean_events_included,

    ROUND(AVG(mean_events_excluded), 3)
        AS avg_mean_events_excluded,

    ROUND(AVG(mean_concurred_excluded), 3)
        AS avg_mean_concurred_excluded,

    ROUND(AVG(mean_no_events), 3)
        AS avg_mean_no_events,

    ROUND(AVG(included_minus_excluded), 3)
        AS avg_difference_included_excluded,

    ROUND(STDDEV_SAMP(included_minus_excluded), 3)
        AS stddev_difference_included_excluded,

    ROUND(
        100 * AVG(
            CASE
                WHEN mean_events_excluded <> 0
                THEN included_minus_excluded / mean_events_excluded
            END
        ),
        2
    ) AS avg_percent_change

FROM event_sensitivity
GROUP BY summary_year;

SELECT *
FROM event_impact_by_year
ORDER BY summary_year;