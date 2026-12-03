# Audrey's AQS PM2.5 Query Set

Topic: Geographic and site-setting differences.

Presentation category: Common table expressions (CTEs).

The queries use annual PM2.5 monitor summaries joined to `monitor` and `site`
metadata. Every query uses the same comparison filters:

- parameter `88101`
- pollutant standard `PM25 24-hour 2012`
- metric `Daily Mean`
- sample duration `24 HOUR`
- event treatment `No Events`

These filters keep the annual records comparable. The results describe monitor
readings and are not population exposure estimates or causal evidence.

| ID | File | Question | Technique |
|---|---|---|---|
| Basic 1 | `basic_1_average_by_site_setting.sql` | How does average annual PM2.5 vary by site setting? | Grouping and aggregation |
| Basic 2 | `basic_2_average_by_state.sql` | How does average annual PM2.5 vary by state? | Grouping and aggregation |
| Advanced 1 | `advanced_1_state_vs_national_average.sql` | Which states are above or below the national annual average? | CTEs |
| Advanced 2 | `advanced_2_site_setting_by_year.sql` | How did each site setting's annual average change over time? | CTEs |
| Advanced 3 | `advanced_3_highest_state_each_year.sql` | Which state had the highest average annual PM2.5 each year? | CTEs and grouped comparison |
| Advanced 4 | `advanced_4_site_setting_change.sql` | Which site settings changed the most between 2019 and 2024? | CTEs and conditional aggregation |
| Advanced 5 | `advanced_5_state_setting_comparison.sql` | Across 2019–2024, which site settings are highest within each state? | CTEs and grouped comparison |

Recommended presentation query: Advanced 1, because it demonstrates how CTEs
create reusable intermediate results before comparing states with the national
average.
