USE aqs_pm25;

-- Add after loading the source tables. These indexes support the date,
-- monitor-year, and event-treatment filters used by the analysis and dashboard.
CREATE INDEX ix_daily_date
    ON daily_observation (date_local);

CREATE INDEX ix_daily_monitor_date
    ON daily_observation (monitor_id, date_local);

CREATE INDEX ix_daily_event
    ON daily_observation (event_type, date_local);

CREATE INDEX ix_annual_year_standard_metric
    ON annual_monitor_summary (summary_year, pollutant_standard, metric_used);

CREATE INDEX ix_annual_monitor_year
    ON annual_monitor_summary (monitor_id, summary_year);
