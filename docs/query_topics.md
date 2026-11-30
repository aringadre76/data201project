# Proposed Query Topics and Presentation Coverage

Dataset: EPA AQS PM2.5, parameter code 88101. Topic assignments are proposals for the team to confirm.

| Member | Proposed topic | Main question | Suggested advanced method | Presentation status |
|---|---|---|---|---|
| Arin Gadre | Multi-year trends at stable monitors | Among consistently monitored sites from 2019–2024, how did annual PM2.5 means change? | Window function (`LAG`) | Planned: one advanced query |
| Bao Nguyen | Exceptional-event sensitivity | How do annual/daily summaries differ when exceptional-event data is included or excluded? | CTEs | Placeholder until member confirms |
| Audrey Wu | Monitor completeness and certification | How does monitoring completeness affect which monitors qualify for comparison? | Subqueries | Placeholder until member confirms |
| Yanyu Zhu | Site setting and geographic differences | How do PM2.5 summaries vary by urban/rural setting and site location? | View-based analysis | Placeholder until member confirms |

## Query expectations

- Canvas requires seven queries per member in total: two basic and five advanced. It explicitly says mid-presentation queries count toward this total. Because the final dataset changed and the midterm files have been removed from the working tree, this repository is targeting seven AQS-specific queries per member.
- Each member should keep their queries within their topic, with a question, runnable SQL, result, and interpretation for each.
- For the presentation, select one strong advanced query per member. The four presented queries should demonstrate at least four categories across the group, for example window functions, CTEs, subqueries, and views.
- The dashboard needs at least eight meaningful visualizations overall, at least two per member.

## Arin's selected panel definition

Use annual summary rows where `Pollutant Standard = 'PM25 24-hour 2012'`, `Metric Used = 'Daily Mean'`, `Sample Duration = '24 HOUR'`, and `Event Type = 'No Events'`. Keep monitor IDs present in all six years with at least 75% observation coverage in every year. This leaves 248 monitors in the profiled EPA files. For sensitivity, using `Completeness Indicator = 'Y'` in every year yields 109 monitors. Keep the exact filter consistent in every trend query and describe the 75% threshold as our analysis rule, not a universal EPA label.

This comparison describes monitor readings, not population exposure or a causal effect. The monitor panel is intentionally balanced across the six years; that changes the population being summarized compared with using all available monitor-years.
