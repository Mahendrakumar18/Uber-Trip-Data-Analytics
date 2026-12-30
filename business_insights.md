# Business insights

**Synthetic data.** These patterns come from the rules used to generate the data. They show how analysis is done and say nothing about real Uber operations. Figures were computed with Python/SQL.

| Finding | Numbers | Why it matters | Recommendation (if real) |
|---|---|---|---|
| Evening peak | 18:00 has 8,955 bookings; 17:00 7,975; 19:00 7,135 | Driver supply must match demand | Schedule more drivers for 17:00 to 19:00 |
| Weekends busier per day | 3,501.6 a day against 3,249.2 on weekdays (7.8% more) | Staffing differs by day | Plan weekend shifts separately |
| UberX leads | 39,982 trips; 474,906 USD; 40.09% of booking value | Main revenue source | Protect UberX availability |
| Uber Pay most used | 61.87% of trips; Cash 30.04% | Payment reliability affects most trips | Monitor Uber Pay failures |
| Top pickup zone | Brooklyn Zone 012: 9,347 | Concentrated demand | Position drivers nearby |
| Top drop-off zone | Queens Zone 254: 9,184 | Drivers end up there | Offer return trips from there |
| Distance drives value | Correlation 0.94; average 7.06 USD under 2 mi, 39.67 USD at 10 mi and over | Distance is central to pricing | Track value per mile (3.90 USD) |
| Surge is a small share | 94,559 USD, 7.98% of booking value; on 55.0% of peak-hour trips and 10.0% of others | Shows reliance on peak pricing | Watch cancellations alongside surge (not in this data) |
