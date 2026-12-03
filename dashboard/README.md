# DATA 201 PM2.5 Dashboard

This Flask dashboard contains 8 planned views:

1. Stable-panel annual trend
2. Year-to-year change
3. Event-treatment comparison
4. Completeness distribution
5. Region or site-setting differences
6. Site-setting trends over time
7. Daily PM2.5 readings by month
8. Daily extremes by location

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
