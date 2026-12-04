# DATA 201 PM2.5 Dashboard

This Flask dashboard presents eight SQL-driven visualizations of EPA AQS PM2.5 data. It uses MySQL through PyMySQL and displays results from the project database.

## Dashboard views

1. **Stable-panel annual PM2.5 trend** — compares the same eligible monitors from 2019 through 2024.
2. **Highest annual monitor readings** — ranks monitor-level annual means for the selected year.
3. **Average PM2.5 by site setting** — compares annual averages across site-setting categories.
4. **Site-setting trends over time** — compares annual averages by site setting from 2019 through 2024.
5. **Daily PM2.5 readings by month** — compares monthly averages in 2024 with the 2024 annual average.
6. **Daily extremes by location** — ranks states by daily readings above the project-defined extreme threshold.
7. **Exceptional-event impact by year** — compares annual means under event-included and event-excluded treatments.
8. **Most event-sensitive monitors** — ranks monitors by the difference between event-included and event-excluded annual means.

## Run locally

The dashboard requires Python 3, MySQL 8, and a loaded `aqs_pm25` database. See the repository root `README.md` for database preparation and loading instructions.

From this `dashboard` folder:

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
export MYSQL_PASSWORD='YOUR_MYSQL_PASSWORD'
python3 app.py
```

Then open <http://127.0.0.1:5002/>.

The app reads connection settings from `MYSQL_HOST`, `MYSQL_PORT`, `MYSQL_USER`, `MYSQL_PASSWORD`, and `MYSQL_DATABASE`. If these are not set, it uses the defaults in `app.py`.

Dashboard screenshots are stored in `dashboard_screenshots/`.
