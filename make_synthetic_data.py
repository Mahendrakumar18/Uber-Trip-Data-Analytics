"""Creates SYNTHETIC trip and location files. Every record is randomly generated.
Usage: python make_synthetic_data.py [output folder]
"""
import sys
from pathlib import Path
import numpy as np
import pandas as pd
from openpyxl import Workbook
from openpyxl.worksheet.table import Table

out = Path(sys.argv[1] if len(sys.argv) > 1 else "data")
out.mkdir(exist_ok=True)
rng = np.random.default_rng(2027)
N = 100_000

def pick(values, weights, size=N):
    w = np.array(weights, dtype=float)
    return rng.choice(values, size=size, p=w / w.sum())

# Locations: invented zone names
boroughs = ["Manhattan", "Brooklyn", "Queens", "The Bronx", "Staten Island"]
city = list(pick(boroughs, [69, 61, 69, 43, 20], 263))
bronx = [i for i, c in enumerate(city) if c == "The Bronx"]
for i in bronx[::2]:
    city[i] = "Bronx"          # deliberate spelling issue to practise cleaning
names = [f"{c.replace('The ', '')} Zone {i:03d}" for i, c in enumerate(city, 1)]
loc = pd.DataFrame({"LocationID": range(1, 266),
                    "Location": names + ["NV", "NA"],
                    "City": city + ["N/A", "N/A"]})

# Zone popularity: a few busy zones, many quiet ones
popularity = 1 / rng.permutation(np.arange(1, 264)) ** 0.8
popularity = np.append(popularity / popularity.sum() * 0.99, [0.007, 0.003])

# Pickup times: June 2024, more demand at commute hours and on Friday and Saturday
days = pd.date_range("2024-06-01", "2024-06-30")
day = pick(np.arange(30), [1.25 if d.dayofweek in (4, 5) else 1.0 for d in days])
hour = pick(np.arange(24), [2,1,1,1,1,2,3,6,8,6,4,4,5,5,5,6,7,9,10,8,6,5,4,3])
pickup = days[day] + pd.to_timedelta(hour * 3600 + rng.integers(0, 3600, N), unit="s")

distance = np.round(np.clip(rng.lognormal(0.9, 0.65, N), 0.5, 45), 2)
peak = np.isin(hour, [7, 8, 9, 17, 18, 19])
speed = np.where(peak, 10, 14) * rng.lognormal(0, 0.25, N)    # miles per hour
minutes = np.clip(distance / speed * 60 + rng.uniform(1, 4, N), 1.5, 170)
odd = rng.choice(N, 150, replace=False)                       # deliberate bad durations
minutes[odd[:50]] = rng.uniform(0, 0.9, 50)
minutes[odd[50:]] = rng.uniform(200, 1430, 100)
dropoff = pickup + pd.to_timedelta(np.round(minutes * 60), unit="s")

fare = np.round(np.maximum(3 + 2.6 * distance + rng.normal(0, 1.2, N), 2.5) * 2) / 2
surged = rng.random(N) < np.where(peak, 0.55, 0.10)
surge = np.round(np.where(surged, fare * rng.uniform(0.1, 0.5, N), 0), 2)

trips = pd.DataFrame({
    "Trip ID": np.arange(1, N + 1),
    "Pickup Time": pickup,
    "Drop Off Time": dropoff,
    "passenger_count": pick([1, 2, 3, 4, 5, 6], [76, 13, 4, 2, 3, 2]),
    "trip_distance": distance,
    "PULocationID": pick(np.arange(1, 266), popularity),
    "DOLocationID": pick(np.arange(1, 266), rng.permutation(popularity)),
    "fare_amount": fare,
    "Surge Fee": surge,
    "Vehicle": pick(["UberX", "Uber Comfort", "UberXL", "Uber Black", "Uber Green"],
                    [40, 18, 16, 14, 12]),
    "Payment_type": pick(["Uber Pay", "Cash", "Google Pay", "Amazon Pay"], [62, 30, 5, 3]),
})

def save(df, filename, sheet, table=None):
    wb = Workbook()
    ws = wb.active
    ws.title = sheet
    ws.append(list(df.columns))
    for row in df.itertuples(index=False):
        ws.append([v.to_pydatetime() if isinstance(v, pd.Timestamp) else
                   v.item() if isinstance(v, np.generic) else v for v in row])
    for i, col in enumerate(df.columns, 1):
        letter = ws.cell(1, i).column_letter
        ws.column_dimensions[letter].width = 45 if col == "Location" else 18
        if col.endswith("Time"):
            for cell in ws[letter][1:]:
                cell.number_format = "yyyy-mm-dd hh:mm:ss"
    if table:
        ws.add_table(Table(displayName=table, ref=ws.dimensions))
    ws.freeze_panes = "A2"
    wb.save(out / filename)

save(trips, "Uber_Trip_Details_Synthetic.xlsx", "Trip Details", "Table1")
save(loc, "Location_Table_Synthetic.xlsx", "Location Table")
print("Created", len(trips), "trips and", len(loc), "locations in", out)
