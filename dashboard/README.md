# DATA 201 PM2.5 Dashboard

This Flask dashboard currently implements 6 visualizations:

1. Stable-panel annual trend (same eligible monitors, 2019–2024)
2. Top 10 monitor readings by selectable year
3. Average annual PM2.5 by site setting
4. Site-setting trends over time
5. Daily PM2.5 readings by month
6. Daily extremes by location

The four-member group needs at least 8 meaningful visualizations, so two more
should be selected to fit the remaining members' queries. Initial candidates
include year-to-year change, event-treatment comparison, and completeness
distribution.

The chart data is retrieved from MySQL through PyMySQL when the page is requested. Aggregation and filtering remain in SQL.

## Run locally

From this `dashboard` folder:

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
export MYSQL_PASSWORD='YOUR_MYSQL_PASSWORD'
python3 app.py
```

Then open <http://127.0.0.1:5002/>

If your MySQL server uses a different port, host, user, or database name, set the corresponding `MYSQL_*` environment variables before running the app.
