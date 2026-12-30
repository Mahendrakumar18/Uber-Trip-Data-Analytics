# Interview questions
1. **Business problem?** Understand demand, value and trip efficiency by time, vehicle and place.
2. **Is the data real?** No, it is synthetic, so findings are practice only.
3. **Size?** 100,000 trips, 265 zones, June 2024.
4. **Cleaning done?** Types, Bronx spelling, unknown zones, duration flags, new columns.
5. **Bad durations?** Kept the trips; excluded under 1 or over 180 minutes from average time only.
6. **Why not delete them?** Their bookings and value still count.
7. **Effect?** Average time 18.97 all, 18.19 filtered.
8. **How did you validate?** Python and Power Query results compared check by check.
9. **WHERE vs HAVING?** WHERE filters rows before grouping; HAVING filters groups.
10. **Why join locations twice?** Once for pickup, once for drop-off.
11. **What is a CTE?** A named temporary result used in one query.
12. **Window function example?** Running total of daily bookings with SUM OVER.
13. **RANK vs ROW_NUMBER?** RANK gives ties the same number; ROW_NUMBER does not.
14. **What is Power Query?** Power BI's tool for loading and cleaning data.
15. **What is a star schema?** A central fact table linked to dimension tables.
16. **Your fact table?** FactTrips, one row per trip.
17. **Why two location tables?** Pickup and drop-off filter independently with active relationships.
18. **Alternative?** An inactive relationship with USERELATIONSHIP.
19. **Cardinality?** One-to-many, dimension to fact, single direction.
20. **Measure vs calculated column?** A measure is computed for the current filters; a column is stored per row.
21. **What does CALCULATE do?** Changes the filter context of an expression.
22. **Why DIVIDE?** It handles division by zero safely.
23. **Measure selector?** A disconnected table read with SELECTEDVALUE and SWITCH.
24. **Why no month-over-month?** Only one month, so I used week blocks.
25. **Drill-through?** Right-click a data point to see its trips.
26. **Busiest hour?** 18:00 with 8,955 bookings.
27. **Top vehicle?** UberX, 40.09% of booking value.
28. **Surge share?** 7.98% of booking value.
29. **One improvement?** Real data over several months, with cancellations and driver supply.

# 2-minute explanation
I built a ride-booking analytics project on 100,000 synthetic trips. I cleaned the data in Power Query, built a star schema with date, pickup and drop-off tables, wrote DAX measures and designed five pages. I cross-checked results in Python and used SQL for analysis. In this data, demand peaks at 18:00 and UberX brings the most value.

# 5-minute explanation and demo script
1. Problem and data, saying clearly it is synthetic (30 sec).
2. Cleaning: Bronx spelling, unknown zones, duration rule (1 min).
3. Model: show Model view and explain two location tables (1 min).
4. Demo: Overview, change the measure selector; Time heatmap; Vehicle matrix; Location Top 5; right-click drill-through; Reset button (2 min).
5. Findings, limits and next steps (30 sec).

**Follow-ups:** What was hardest? What would you check with real data? Why that chart? Answer from your own build experience.
