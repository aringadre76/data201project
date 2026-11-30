# Topic Choices and Presentation Coverage

Dataset: EPA AQS PM2.5, parameter code 88101. Choose from the available topic list below. Topics are not assigned to particular members; each member should claim one available topic in the selection table.

## Available topics

| Topic | Example question | Possible advanced techniques | Status |
|---|---|---|---|
| Multi-year trends at stable monitors | Among monitors consistently observed from 2019–2024, how did annual PM2.5 means change? | CTEs, window functions | Selected by Arin |
| Exceptional-event sensitivity | How do annual summaries differ across exceptional-event treatments for comparable monitors and years? | CTEs, views | Available |
| Monitor completeness and certification | How does coverage or certification affect which monitor-years qualify for comparison? | Subqueries, CTEs | Available |
| Geographic and site-setting differences | How do comparable annual summaries vary by region, urban/rural setting, or land use? | Views, ranking windows | Available |
| Daily extremes and seasonal patterns | When and where do the highest daily PM2.5 readings occur, and how do patterns vary across the year? | Window functions, CTEs | Available |

Arin has selected the multi-year trend topic. The other topics remain available to any teammate. Members may propose a different topic if the selected tables support it.

## Member selections

| Member | Selected topic | Presentation query / primary category | Status |
|---|---|---|---|
| Arin Gadre | Multi-year trends at stable monitors | Advanced 1: window functions (`LAG`); also uses a CTE | Selected |
| Bao Nguyen |  |  | Choose an available topic and category |
| Audrey Wu |  |  | Choose an available topic and category |
| Yanyu Zhu |  |  | Choose an available topic and category |

## How to select a topic

Bao, Audrey, and Yanyu: choose any topic marked `Available` and a primary presentation category not already claimed, then edit your row and change the status to `Selected`. Coordinate so topics and presentation categories stay distinct. If proposing a new topic, confirm that the available tables support it before adding it to the list and claiming it.

## Query expectations

- Canvas requires seven queries per member in total: two basic and five advanced. It explicitly says mid-presentation queries count toward this total. Because the final dataset changed and the midterm files have been removed from the working tree, this repository is targeting seven AQS-specific queries per member.
- Each member should keep their queries within their topic, with a question, runnable SQL, result, and interpretation for each.
- After selecting a topic, create a member folder under `queries/` for individual SQL files and result notes. Each query should include its question, runnable SQL, result, and interpretation.
- For the presentation, select one strong advanced query per member. Arin will present Advanced 1 as the window-function example (`LAG`); that query also uses a CTE. Other presenters should choose different primary categories and record them here. Across the group, the four presented queries should demonstrate at least four categories, for example window functions, CTEs, subqueries, and views.
- The dashboard needs at least eight meaningful visualizations overall, at least two per member.

## Arin's selected panel definition

Use annual summary rows where `Pollutant Standard = 'PM25 24-hour 2012'`, `Metric Used = 'Daily Mean'`, `Sample Duration = '24 HOUR'`, and `Event Type = 'No Events'`. Keep monitor IDs present in all six years with at least 75% observation coverage in every year. This leaves 248 monitors in the profiled EPA files. For sensitivity, using `Completeness Indicator = 'Y'` in every year yields 109 monitors. Keep the exact filter consistent in every trend query and describe the 75% threshold as our analysis rule, not a universal EPA label.

This comparison describes monitor readings, not population exposure or a causal effect. The monitor panel is intentionally balanced across the six years; that changes the population being summarized compared with using all available monitor-years.
