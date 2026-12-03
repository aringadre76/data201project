USE aqs_pm25;

DROP VIEW IF EXISTS top_sensitive_monitors;

CREATE VIEW top_sensitive_monitors AS
SELECT
    ranked.summary_year,
    ranked.sensitivity_rank,
    ranked.monitor_id,
    ranked.site_id,
    ranked.state_code,
    ranked.county_code,
    ranked.site_number,
    ranked.location_setting,
    ranked.land_use,
    ranked.mean_events_included,
    ranked.mean_events_excluded,
    ranked.mean_no_events,
    ranked.included_minus_excluded,
    ranked.exceptional_days_included

FROM (
    SELECT
        v.summary_year,
        v.monitor_id,
        m.site_id,
        s.state_code,
        s.county_code,
        s.site_number,
        s.location_setting,
        s.land_use,
        v.mean_events_included,
        v.mean_events_excluded,
        v.mean_no_events,
        v.included_minus_excluded,
        v.exceptional_days_included,

        ROW_NUMBER() OVER (
            PARTITION BY v.summary_year
            ORDER BY ABS(v.included_minus_excluded) DESC
        ) AS sensitivity_rank

    FROM event_sensitivity AS v
    INNER JOIN monitor AS m
        ON v.monitor_id = m.monitor_id
    INNER JOIN site AS s
        ON m.site_id = s.site_id
) AS ranked

WHERE ranked.sensitivity_rank <= 10;

SELECT *
FROM top_sensitive_monitors
ORDER BY summary_year, sensitivity_rank;