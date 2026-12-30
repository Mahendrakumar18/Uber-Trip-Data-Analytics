# Uber Trip Data Analytics: Revenue, Booking Trends and Trip Efficiency

> Practice project on **synthetic data**. Not affiliated with Uber, and not real Uber results.

## Business problem
A ride-booking operator wants to know when and where demand is highest, which vehicle types bring in most value, and how long and far trips are.

## Objectives
Track bookings, booking value, distance and trip time; compare time periods, vehicles, payment methods and locations.

## Dataset
June 2024, 100,000 generated trips and 265 zones with invented names. See `data/README.md`.

## Tools
Excel, Python (pandas, NumPy), SQL (SQLite), Power BI (Power Query, DAX).

## Workflow
1. Validate with `python/data_validation.py`.
2. Clean in Power Query (`powerquery/`, `documentation/data_cleaning.md`).
3. Model as a star schema (`documentation/data_model.md`).
4. Measures (`documentation/dax_measures.md`).
5. Five pages: Overview, Time, Vehicle and Revenue, Location, Trip Details (`documentation/dashboard_guide.md`).

## Headline results (synthetic)
| Bookings | Booking value | Distance | Avg trip time (1 to 180 min) |
|---|---|---|---|
| 100,000 | 1,184,665.12 USD | 304,003.51 mi | 18.19 min |

Key findings and recommendations: `documentation/business_insights.md`.

## Screenshots
To be added from `powerbi/dashboard_screenshots/`.

## How to use
```
pip install -r requirements.txt
python python/data_validation.py data/Uber_Trip_Details_Synthetic.xlsx data/Location_Table_Synthetic.xlsx
python python/load_to_sqlite.py
```
Open `uber.db` in DB Browser for SQLite and run `sql/analysis_queries.sql`. For Power BI, set the `pTripFile` and `pLocationFile` parameters to the files in `data/`.
