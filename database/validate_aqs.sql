USE aqs_pm25;

SELECT 'site' AS table_name, COUNT(*) AS row_count FROM site
UNION ALL
SELECT 'monitor', COUNT(*) FROM monitor
UNION ALL
SELECT 'daily_observation', COUNT(*) FROM daily_observation
UNION ALL
SELECT 'annual_monitor_summary', COUNT(*) FROM annual_monitor_summary;

SELECT summary_year, COUNT(*) AS pm25_summary_rows
FROM annual_monitor_summary
GROUP BY summary_year
ORDER BY summary_year;

SELECT COUNT(*) AS daily_orphan_monitors
FROM daily_observation d
LEFT JOIN monitor m ON m.monitor_id = d.monitor_id
WHERE m.monitor_id IS NULL;

SELECT COUNT(*) AS annual_orphan_monitors
FROM annual_monitor_summary a
LEFT JOIN monitor m ON m.monitor_id = a.monitor_id
WHERE m.monitor_id IS NULL;

SELECT COUNT(*) AS monitor_orphan_sites
FROM monitor m
LEFT JOIN site s ON s.site_id = m.site_id
WHERE s.site_id IS NULL;
