"""Builds uber.db (SQLite) from the two Excel files so sql/analysis_queries.sql can run.
Run from the project folder:  python python/load_to_sqlite.py
"""
import sqlite3
import pandas as pd

trips = pd.read_excel("data/Uber_Trip_Details_Synthetic.xlsx")
loc = pd.read_excel("data/Location_Table_Synthetic.xlsx", keep_default_na=False)

trips.columns = ["trip_id", "pickup_time", "dropoff_time", "passenger_count", "distance_mi",
                 "pu_location_id", "do_location_id", "fare_amount", "surge_fee",
                 "vehicle", "payment_type"]
seconds = (trips["dropoff_time"] - trips["pickup_time"]).dt.total_seconds().round()
trips["duration_min"] = seconds / 60
trips["booking_value"] = (trips["fare_amount"] + trips["surge_fee"]).round(2)

loc.columns = ["location_id", "location", "borough"]
loc["borough"] = loc["borough"].replace({"Bronx": "The Bronx", "N/A": "Unknown"})
loc.loc[loc["location_id"].isin([264, 265]), "location"] = "Unknown"

with sqlite3.connect("uber.db") as con:
    trips.to_sql("trips", con, if_exists="replace", index=False)
    loc.to_sql("locations", con, if_exists="replace", index=False)
print("Created uber.db")
