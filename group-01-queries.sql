-- Use the campus coordinates in EPSG:6514, the same units as Geometry.

-- Q1. Proximity to a fictional “current location” on the University of Montana Campus (using EPSG:6514-converted XY coordinates: 258100.5105, 300045.4334):
-- 1.1. What is the closest trail to me?
SELECT t.trails_name, g.startpoint
FROM Trails AS t
JOIN Geometry AS g ON t.geometry_id = g.geometry_id
WHERE g.startpoint IS NOT NULL
ORDER BY g.startpoint <-> point(258100.5105, 300045.4334483435)
LIMIT 1;

-- 1.2. What is the closest ski trail?
SELECT t.trails_name, g.startpoint
FROM Trails AS t
JOIN Geometry AS g ON t.geometry_id = g.geometry_id
JOIN TrailActivity AS ta ON t.trail_id = ta.trail_id
JOIN Activity AS a ON ta.activity_id = a.activity_id
WHERE a.activity_name = 'Skiing'
  AND g.startpoint IS NOT NULL
ORDER BY g.startpoint <-> point(258100.5105, 300045.4334483435)
LIMIT 1;

-- 1.3. What are the 5 closest fishing access sites?
SELECT f.fishing_access_name, g.marker_point
FROM FishingAccess AS f
JOIN Geometry AS g ON f.geometry_id = g.geometry_id
ORDER BY g.marker_point <-> point(258100.5105, 300045.4334483435)
LIMIT 5;

-- 1.4. Where is the closest place where I can hunt turkey?
SELECT h.hunting_access_name, g.marker_point
FROM HuntingAccess AS h
JOIN Geometry AS g ON h.geometry_id = g.geometry_id
JOIN HuntingAccessPermit AS hp ON h.hunting_access_id = hp.hunting_access_id
JOIN Permit AS p ON hp.permit_id = p.permit_id
WHERE p.permit_name = 'Turkey'
ORDER BY g.marker_point <-> point(258100.5105, 300045.4334483435)
LIMIT 1;

-- Q2. Seasonal queries based on the submission date (December 2026):
-- 2.1. Am I able to ski the “Point Six” trail today?
SELECT CASE
    WHEN DATE '2026-12-07' BETWEEN s.startdate AND s.enddate THEN 'Yes'
    ELSE 'No'
END AS can_ski
FROM Trails AS t
JOIN Season AS s ON t.season_id = s.season_id
JOIN TrailActivity AS ta ON t.trail_id = ta.trail_id
JOIN Activity AS a ON ta.activity_id = a.activity_id
WHERE t.trails_name = 'Point Six' AND a.activity_name = 'Skiing';

-- 2.2. When will “Point Six” be available to ski?
SELECT CASE
    WHEN DATE '2026-12-07' < s.startdate THEN s.season_name
    WHEN DATE '2026-12-07' > s.enddate THEN
        to_char(s.startdate + INTERVAL '1 year', 'YYYY-MM-DD')
    ELSE 'Currently in-season.'
END AS ski_availability, s.startdate
FROM Trails AS t
JOIN Season AS s ON t.season_id = s.season_id
JOIN TrailActivity AS ta ON t.trail_id = ta.trail_id
JOIN Activity AS a ON ta.activity_id = a.activity_id
WHERE t.trails_name = 'Point Six' AND a.activity_name = 'Skiing';

-- 2.3. Which hunting area(s) has the shortest season for hunting, and for which animal?
SELECT h.hunting_access_name, r.area_name, p.permit_name AS animal,
       s.season_name, s.enddate - s.startdate + 1 AS season_days
FROM HuntingAccess AS h
JOIN RecreationArea AS r ON h.area_id = r.area_id
JOIN Season AS s ON h.season_id = s.season_id
JOIN HuntingAccessPermit AS hp ON h.hunting_access_id = hp.hunting_access_id
JOIN Permit AS p ON hp.permit_id = p.permit_id
WHERE p.permit_description LIKE 'Hunting % Tag'
ORDER BY season_days ASC
FETCH FIRST 1 ROW WITH TIES;

-- Q3. Activity Queries
-- 3.1. Can I ride my horse at "Pattee Canyon Trail"?
SELECT CASE WHEN EXISTS (
    SELECT 1
    FROM Trails AS t
    JOIN TrailActivity AS ta ON t.trail_id = ta.trail_id
    JOIN Activity AS a ON ta.activity_id = a.activity_id
    WHERE t.trails_name = 'Pattee Canyon Loop' AND a.activity_name = 'Horseback'
) THEN 'Yes' ELSE 'No' END AS can_ride_horse;

-- 3.2. What activities are available on the "McClay Flat Trail?"
SELECT a.activity_name
FROM Trails AS t
JOIN TrailActivity AS ta ON t.trail_id = ta.trail_id
JOIN Activity AS a ON ta.activity_id = a.activity_id
WHERE t.trails_name = 'McClay Flat'
ORDER BY a.activity_name;

-- 3.3. What is the mean average difficulty of trails managed by "City of Missoula P&R" (on a scale of 1-3)?
SELECT ROUND(AVG(t.difficulty_ordinal), 2) AS average_difficulty
FROM Trails AS t
JOIN RecreationArea AS r ON t.area_id = r.area_id
JOIN ManagingAgency AS ma ON r.agency_id = ma.agency_id
WHERE ma.agency_name = 'City of Missoula P&R';

-- 3.4. How many trails allow dogs off-leash (dogsallowed_ordinal=2)?
SELECT COUNT(*) AS off_leash_trail_count
FROM Trails
WHERE dogsallowed_ordinal = 2;

-- Q4. Drawing Business-related Insights
-- 4.1. If there is a recreation facility at McCormick Park that needs maintenance, who do I call and what is the number?
SELECT ma.agency_name, ma.agency_phone
FROM Trails AS t
JOIN RecreationArea AS r ON t.area_id = r.area_id
JOIN ManagingAgency AS ma ON r.agency_id = ma.agency_id
WHERE t.trails_name = 'McCormick Park';

-- 4.2. Which managing agency offers the lowest average campsite price, and which agency offers the highest average campsite price?
WITH agency_prices AS (
    SELECT ma.agency_name, AVG(c.nightly_fee) AS average_fee
    FROM CampingSites AS c
    JOIN RecreationArea AS r ON c.area_id = r.area_id
    JOIN ManagingAgency AS ma ON r.agency_id = ma.agency_id
    GROUP BY ma.agency_id, ma.agency_name
)
SELECT 'Lowest' AS price_rank, agency_name, ROUND(average_fee, 2) AS average_nightly_fee
FROM agency_prices
WHERE average_fee = (SELECT MIN(average_fee) FROM agency_prices)
UNION ALL
SELECT 'Highest', agency_name, ROUND(average_fee, 2)
FROM agency_prices
WHERE average_fee = (SELECT MAX(average_fee) FROM agency_prices);

-- 4.3. On average, do the combined hunting licenses/tags tend to cost more than the combined fishing licenses/tags? Remember there is a very high outlier for the Confederated Salish & Kootenai Tribal Conservation Permit that is required to recreate on the Flathead Reservation.
WITH access_costs AS (
    SELECT 'Hunting' AS activity, SUM(p.permit_cost) AS total_cost
    FROM HuntingAccessPermit AS hp
    JOIN Permit AS p ON hp.permit_id = p.permit_id
    GROUP BY hp.hunting_access_id

    UNION ALL

    SELECT 'Fishing', SUM(p.permit_cost)
    FROM FishingAccessPermit AS fp
    JOIN Permit AS p ON fp.permit_id = p.permit_id
    GROUP BY fp.fishing_access_id
)
SELECT activity, ROUND(AVG(total_cost), 2) AS average_permit_cost
FROM access_costs
GROUP BY activity
ORDER BY activity;

-- 4.4. My family and friends are driving around Missoula in a convoy of 16 vehicles, which campsite will give us the best price with how many vehicles are included in each campsite reservation? (in other words, which campground can take 16 vehicles for the lowest nightly cost?)
WITH convoy_reservations AS (
    SELECT camping_site_name, vehicle_limit, site_count, nightly_fee,
           CEIL(16.0 / NULLIF(vehicle_limit, 0)) AS reservations_needed
    FROM CampingSites
)
SELECT camping_site_name, vehicle_limit AS vehicles_per_reservation,
       reservations_needed, nightly_fee,
       reservations_needed * nightly_fee AS total_nightly_cost
FROM convoy_reservations
WHERE reservations_needed <= site_count
ORDER BY total_nightly_cost
FETCH FIRST 1 ROW WITH TIES;
