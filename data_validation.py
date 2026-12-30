"""Phase 1 audit of the Uber trip data. Reads the source files and never modifies them.

Usage:  pip install pandas openpyxl
        python data_validation.py "path to trip file.xlsx" "path to location file.xlsx"
"""
import sys
import pandas as pd

if len(sys.argv) != 3:
    sys.exit(__doc__)
trip_file, location_file = sys.argv[1], sys.argv[2]
trips = pd.read_excel(trip_file)
# Keep the text "NA" / "N/A" as written, instead of letting pandas turn it into a blank
loc = pd.read_excel(location_file, keep_default_na=False, na_values=[""])

def section(title):
    print(f"\n=== {title} ===")

for name, df in [("Trips", trips), ("Locations", loc)]:
    section(f"{name}: structure")
    print("Rows, columns:", df.shape)
    print(df.dtypes)
    print("Missing values:\n", df.isna().sum(), sep="")
    print("Fully duplicated rows:", df.duplicated().sum())

section("Keys")
print("Duplicate Trip ID:", trips["Trip ID"].duplicated().sum())
print("Duplicate trips ignoring Trip ID:", trips.drop(columns="Trip ID").duplicated().sum())
print("Duplicate LocationID:", loc["LocationID"].duplicated().sum())
for col in ["PULocationID", "DOLocationID"]:
    print(f"Unmatched {col}:", (~trips[col].isin(loc["LocationID"])).sum())
    print(f"{col} with unknown location (264, 265):", trips[col].isin([264, 265]).sum())

duration = (trips["Drop Off Time"] - trips["Pickup Time"]).dt.total_seconds() / 60
section("Validity checks (row counts)")
checks = {
    "Drop-off before pickup": duration < 0,
    "Zero duration": duration == 0,
    "Duration under 1 minute (includes zero)": duration < 1,
    "Duration over 180 minutes": duration > 180,
    "Duration 23 to 24 hours": duration > 1380,
    "Distance <= 0": trips["trip_distance"] <= 0,
    "Fare <= 0": trips["fare_amount"] <= 0,
    "Negative surge": trips["Surge Fee"] < 0,
    "Surge larger than fare": trips["Surge Fee"] > trips["fare_amount"],
    "Passenger count <= 0": trips["passenger_count"] <= 0,
    "Same pickup and drop-off ID": trips["PULocationID"] == trips["DOLocationID"],
}
for label, mask in checks.items():
    print(f"{label}: {mask.sum()}")

section("Outliers (above Q3 + 1.5 * IQR)")
numeric = {"trip_distance": trips["trip_distance"], "fare_amount": trips["fare_amount"],
           "Surge Fee": trips["Surge Fee"], "duration_min": duration}
for label, s in numeric.items():
    q1, q3 = s.quantile([0.25, 0.75])
    limit = q3 + 1.5 * (q3 - q1)
    print(f"{label}: limit {limit:.2f}, rows {(s > limit).sum()}, min {s.min():.2f}, max {s.max():.2f}")

section("Categories")
for col in ["Vehicle", "Payment_type"]:
    print(trips[col].value_counts(dropna=False), "\n")
print(loc["City"].value_counts(dropna=False))

section("Surge Fee by payment type")
surge = trips.groupby("Payment_type")["Surge Fee"]
print(pd.DataFrame({"trips": surge.size(), "trips_with_surge": surge.apply(lambda s: (s > 0).sum()),
                    "total_surge": surge.sum().round(2)}))

# ---------------------------------------------------------------------------
# Phase 2: independent copy of the Power Query rules, used to verify Power BI
# ---------------------------------------------------------------------------
clean = trips.copy()
seconds = (clean["Drop Off Time"] - clean["Pickup Time"]).dt.total_seconds().round()
clean["duration_min"] = seconds / 60
clean["valid_duration"] = clean["duration_min"].between(1, 180)   # 1 and 180 are kept
clean["booking_value"] = (clean["fare_amount"] + clean["Surge Fee"]).round(2)
clean["day_night"] = clean["Pickup Time"].dt.hour.between(6, 17).map({True: "Day", False: "Night"})
borough = loc["City"].replace({"Bronx": "The Bronx", "N/A": "Unknown"})

section("Phase 2: expected Power BI results")
expected = {
    "Trip rows": len(clean),
    "Location rows": len(loc),
    "Total fare amount": round(clean["fare_amount"].sum(), 2),
    "Total surge fee": round(clean["Surge Fee"].sum(), 2),
    "Total booking value": round(clean["booking_value"].sum(), 2),
    "Total trip distance": round(clean["trip_distance"].sum(), 2),
    "Under 1 minute": int((clean["duration_min"] < 1).sum()),
    "Over 180 minutes": int((clean["duration_min"] > 180).sum()),
    "Valid duration rows": int(clean["valid_duration"].sum()),
    "Avg duration, all trips": round(clean["duration_min"].mean(), 2),
    "Avg duration, 1 to 180 min": round(clean.loc[clean["valid_duration"], "duration_min"].mean(), 2),
    "Day trips": int((clean["day_night"] == "Day").sum()),
    "Night trips": int((clean["day_night"] == "Night").sum()),
    "Surge above fare": int((clean["Surge Fee"] > clean["fare_amount"]).sum()),
    "Zones in The Bronx": int((borough == "The Bronx").sum()),
}
for name, value in expected.items():
    print(f"{name}: {value}")
