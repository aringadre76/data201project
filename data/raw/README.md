# EPA AQS Source Archives

These files are the original EPA AirData ZIP downloads used for the Group 5 PM2.5 project. They are retained unchanged. `SHA256SUMS.txt` records checksums for the downloaded archives.

- `aqs_sites.zip`: current site metadata used to locate selected historical and 2024 observations.
- `aqs_monitors.zip`: current monitor metadata used to identify the PM2.5 monitor at each site.
- `daily_88101_2024.zip`: daily PM2.5 summaries for 2024.
- `annual_conc_by_monitor_2019.zip` through `annual_conc_by_monitor_2024.zip`: annual monitor summaries, filtered to parameter 88101 during preparation.

Official source: https://aqs.epa.gov/aqsweb/airdata/download_files.html

The site/monitor metadata are current extraction snapshots, not archived snapshots from each historical year. The preparation script limits them to records that join to the selected PM2.5 facts.
