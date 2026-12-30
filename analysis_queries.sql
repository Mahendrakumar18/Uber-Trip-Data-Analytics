-- Setup: python python/load_to_sqlite.py   then open uber.db in DB Browser for SQLite

-- 1. Headline KPIs
SELECT COUNT(*) AS bookings,
       ROUND(SUM(fare_amount), 2) AS fare,
       ROUND(SUM(booking_value), 2) AS booking_value,
       ROUND(AVG(booking_value), 2) AS avg_value,
       ROUND(SUM(distance_mi), 2) AS total_miles,
       ROUND(AVG(distance_mi), 2) AS avg_miles,
       ROUND(AVG(CASE WHEN duration_min BETWEEN 1 AND 180 THEN duration_min END), 2) AS avg_min_filtered,
       ROUND(AVG(duration_min), 2) AS avg_min_all
FROM trips;

-- 2. Vehicle performance and share of booking value (window function)
SELECT vehicle, COUNT(*) AS bookings,
       ROUND(SUM(booking_value), 2) AS booking_value,
       ROUND(100.0 * SUM(booking_value) / SUM(SUM(booking_value)) OVER (), 2) AS share_pct
FROM trips GROUP BY vehicle ORDER BY booking_value DESC;

-- 3. Payment methods
SELECT payment_type, COUNT(*) AS bookings,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS share_pct
FROM trips GROUP BY payment_type ORDER BY bookings DESC;

-- 4. Bookings by hour
SELECT CAST(strftime('%H', pickup_time) AS INTEGER) AS hour, COUNT(*) AS bookings
FROM trips GROUP BY hour ORDER BY bookings DESC;

-- 5. Weekday vs weekend, averaged per day (CTE)
WITH daily AS (
    SELECT date(pickup_time) AS d, COUNT(*) AS bookings, SUM(booking_value) AS value
    FROM trips GROUP BY date(pickup_time)
)
SELECT CASE WHEN strftime('%w', d) IN ('0', '6') THEN 'Weekend' ELSE 'Weekday' END AS day_type,
       COUNT(*) AS days, ROUND(AVG(bookings), 1) AS avg_bookings, ROUND(AVG(value), 2) AS avg_value
FROM daily GROUP BY day_type;

-- 6. Top 5 pickup zones (JOIN)
SELECT l.location, l.location_id, l.borough, COUNT(*) AS bookings
FROM trips t JOIN locations l ON l.location_id = t.pu_location_id
GROUP BY l.location_id, l.location, l.borough ORDER BY bookings DESC LIMIT 5;

-- 7. Top 5 drop-off zones
SELECT l.location, l.location_id, l.borough, COUNT(*) AS bookings
FROM trips t JOIN locations l ON l.location_id = t.do_location_id
GROUP BY l.location_id, l.location, l.borough ORDER BY bookings DESC LIMIT 5;

-- 8. Top 10 routes (location table joined twice)
SELECT p.location AS pickup, d.location AS dropoff, COUNT(*) AS bookings
FROM trips t
JOIN locations p ON p.location_id = t.pu_location_id
JOIN locations d ON d.location_id = t.do_location_id
GROUP BY t.pu_location_id, t.do_location_id ORDER BY bookings DESC LIMIT 10;

-- 9. Borough performance by pickup
SELECT l.borough, COUNT(*) AS bookings, ROUND(SUM(t.booking_value), 2) AS booking_value
FROM trips t JOIN locations l ON l.location_id = t.pu_location_id
GROUP BY l.borough ORDER BY bookings DESC;

-- 10. Daily bookings with running total and change from the previous day
WITH daily AS (
    SELECT date(pickup_time) AS d, COUNT(*) AS bookings FROM trips GROUP BY date(pickup_time)
)
SELECT d, bookings,
       SUM(bookings) OVER (ORDER BY d) AS running_total,
       bookings - LAG(bookings) OVER (ORDER BY d) AS change_from_previous
FROM daily ORDER BY d;

-- 11. Most booked vehicle in each borough
WITH counts AS (
    SELECT l.borough, t.vehicle, COUNT(*) AS bookings,
           RANK() OVER (PARTITION BY l.borough ORDER BY COUNT(*) DESC) AS rnk
    FROM trips t JOIN locations l ON l.location_id = t.pu_location_id
    GROUP BY l.borough, t.vehicle
)
SELECT borough, vehicle, bookings FROM counts WHERE rnk = 1;

-- 12. Distance bands against booking value
SELECT CASE WHEN distance_mi < 2 THEN '1. under 2 mi'
            WHEN distance_mi < 5 THEN '2. 2 to 5 mi'
            WHEN distance_mi < 10 THEN '3. 5 to 10 mi'
            ELSE '4. 10 mi and over' END AS band,
       COUNT(*) AS bookings, ROUND(AVG(booking_value), 2) AS avg_value
FROM trips GROUP BY band ORDER BY band;
