USE aqs_pm25;

WITH treatment_metrics AS (
    SELECT
        monitor_id,
        summary_year,

        MAX(CASE
            WHEN event_type = 'Events Included'
            THEN arithmetic_mean
        END) AS mean_events_included,

        MAX(CASE
            WHEN event_type = 'Events Excluded'
            THEN arithmetic_mean
        END) AS mean_events_excluded,

        MAX(CASE
            WHEN event_type = 'Events Included'
            THEN percentile_95
        END) AS percentile95_events_included,

        MAX(CASE
            WHEN event_type = 'Events Excluded'
            THEN percentile_95
        END) AS percentile95_events_excluded,

        MAX(CASE
            WHEN event_type = 'Events Included'
            THEN first_max_value
        END) AS maximum_events_included,

        MAX(CASE
            WHEN event_type = 'Events Excluded'
            THEN first_max_value
        END) AS maximum_events_excluded

    FROM annual_monitor_summary
    WHERE sample_duration = '24 HOUR'
      AND pollutant_standard = 'PM25 24-hour 2012'
      AND metric_used = 'Daily Mean'

    GROUP BY
        monitor_id,
        summary_year

    HAVING COUNT(CASE
               WHEN event_type = 'Events Included'
                AND arithmetic_mean IS NOT NULL
               THEN 1
           END) > 0
       AND COUNT(CASE
               WHEN event_type = 'Events Excluded'
                AND arithmetic_mean IS NOT NULL
               THEN 1
           END) > 0
)

SELECT
    monitor_id,
    summary_year,

    ROUND(mean_events_included, 3)
        AS mean_events_included,

    ROUND(mean_events_excluded, 3)
        AS mean_events_excluded,

    ROUND(mean_events_included - mean_events_excluded, 3)
        AS mean_difference,

    ROUND(percentile95_events_included, 3)
        AS percentile95_events_included,

    ROUND(percentile95_events_excluded, 3)
        AS percentile95_events_excluded,

    ROUND(
        percentile95_events_included
        - percentile95_events_excluded,
        3
    ) AS percentile95_difference,

    ROUND(maximum_events_included, 3)
        AS maximum_events_included,

    ROUND(maximum_events_excluded, 3)
        AS maximum_events_excluded,

    ROUND(
        maximum_events_included
        - maximum_events_excluded,
        3
    ) AS maximum_difference

FROM treatment_metrics
ORDER BY
    summary_year,
    mean_difference DESC;