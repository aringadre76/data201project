USE aqs_pm25;

DROP VIEW IF EXISTS event_sensitivity;

CREATE VIEW event_sensitivity AS
SELECT
    a.monitor_id,
    a.summary_year,
    a.sample_duration,
    a.pollutant_standard,
    a.metric_used,

    MAX(CASE
        WHEN a.event_type = 'Events Included'
        THEN a.arithmetic_mean
    END) AS mean_events_included,

    MAX(CASE
        WHEN a.event_type = 'Events Excluded'
        THEN a.arithmetic_mean
    END) AS mean_events_excluded,

    MAX(CASE
        WHEN a.event_type = 'Concurred Events Excluded'
        THEN a.arithmetic_mean
    END) AS mean_concurred_excluded,

    MAX(CASE
        WHEN a.event_type = 'No Events'
        THEN a.arithmetic_mean
    END) AS mean_no_events,

    MAX(CASE
        WHEN a.event_type = 'Events Included'
        THEN a.arithmetic_mean
    END)
    -
    MAX(CASE
        WHEN a.event_type = 'Events Excluded'
        THEN a.arithmetic_mean
    END) AS included_minus_excluded,

    MAX(CASE
        WHEN a.event_type = 'Events Included'
        THEN a.exceptional_data_count
    END) AS exceptional_days_included

FROM annual_monitor_summary AS a
WHERE a.sample_duration = '24 HOUR'
  AND a.pollutant_standard = 'PM25 24-hour 2012'
  AND a.metric_used = 'Daily Mean'

GROUP BY
    a.monitor_id,
    a.summary_year,
    a.sample_duration,
    a.pollutant_standard,
    a.metric_used

HAVING COUNT(CASE
           WHEN a.event_type = 'Events Included'
            AND a.arithmetic_mean IS NOT NULL
           THEN 1
       END) > 0
   AND COUNT(CASE
           WHEN a.event_type = 'Events Excluded'
            AND a.arithmetic_mean IS NOT NULL
           THEN 1
       END) > 0;
   
SELECT *
FROM event_sensitivity
ORDER BY summary_year, included_minus_excluded DESC;
