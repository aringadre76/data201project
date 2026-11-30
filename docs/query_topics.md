# Proposed Query Topics and Presentation Coverage

Dataset: EPA AQS PM2.5, parameter code 88101. Arin's topic is selected. The other three topics below are suggestions for their members to claim or replace.

| Member | Topic | Main question | Suggested advanced method | Selection status |
|---|---|---|---|---|
| Arin Gadre | Multi-year trends at stable monitors | Among consistently monitored sites from 2019–2024, how did annual PM2.5 means change? | Window function (`LAG`) | Selected |
| Bao Nguyen | Exceptional-event sensitivity (suggested) | How do annual/daily summaries differ when exceptional-event data is included or excluded? | CTEs | Available to claim or replace |
| Audrey Wu | Monitor completeness and certification (suggested) | How does monitoring completeness affect which monitors qualify for comparison? | Subqueries | Available to claim or replace |
| Yanyu Zhu | Site setting and geographic differences (suggested) | How do PM2.5 summaries vary by urban/rural setting and site location? | View-based analysis | Available to claim or replace |

## How to select a topic

Bao, Audrey, and Yanyu should edit their row in this document after agreeing on a topic. Replace the suggested topic if needed and change the status to `Selected`. Keep topics distinct enough to produce different questions and useful SQL. If proposing a different topic, confirm that the available tables support it before claiming it.

## Query expectations

- Canvas requires seven queries per member in total: two basic and five advanced. It explicitly says mid-presentation queries count toward this total. Because the final dataset changed and the midterm files have been removed from the working tree, this repository is targeting seven AQS-specific queries per member.
- Each member should keep their queries within their topic, with a question, runnable SQL, result, and interpretation for each.
- Put each member's work in their starter folder under `queries/`. The folder guide names the expected query file and result notes.
- For the presentation, select one strong advanced query per member. The four presented queries should demonstrate at least four categories across the group, for example window functions, CTEs, subqueries, and views.
- The dashboard needs at least eight meaningful visualizations overall, at least two per member.

## Arin's selected panel definition

Use annual summary rows where `Pollutant Standard = 'PM25 24-hour 2012'`, `Metric Used = 'Daily Mean'`, `Sample Duration = '24 HOUR'`, and `Event Type = 'No Events'`. Keep monitor IDs present in all six years with at least 75% observation coverage in every year. This leaves 248 monitors in the profiled EPA files. For sensitivity, using `Completeness Indicator = 'Y'` in every year yields 109 monitors. Keep the exact filter consistent in every trend query and describe the 75% threshold as our analysis rule, not a universal EPA label.

This comparison describes monitor readings, not population exposure or a causal effect. The monitor panel is intentionally balanced across the six years; that changes the population being summarized compared with using all available monitor-years.
