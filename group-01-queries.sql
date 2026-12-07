-- Use the campus coordinates in EPSG:6514, the same units as Geometry.

-- 1. Closest trail start
SELECT t.trails_name, g.startpoint
FROM Trails AS t
JOIN Geometry AS g ON t.geometry_id = g.geometry_id
WHERE g.startpoint IS NOT NULL
ORDER BY g.startpoint <-> point(258100.5105, 300045.4334483435)
LIMIT 1;

-- 2. Closest trail start for skiing
SELECT t.trails_name, g.startpoint
FROM Trails AS t
JOIN Geometry AS g ON t.geometry_id = g.geometry_id
JOIN TrailActivity AS ta ON t.trail_id = ta.trail_id
JOIN Activity AS a ON ta.activity_id = a.activity_id
WHERE a.activity_name = 'Skiing'
  AND g.startpoint IS NOT NULL
ORDER BY g.startpoint <-> point(258100.5105, 300045.4334483435)
LIMIT 1;

-- 3. Five closest fishing access sites
SELECT f.fishing_access_name, g.marker_point
FROM FishingAccess AS f
JOIN Geometry AS g ON f.geometry_id = g.geometry_id
ORDER BY g.marker_point <-> point(258100.5105, 300045.4334483435)
LIMIT 5;

-- 4. Closest hunting access site with a turkey tag
SELECT h.hunting_access_name, g.marker_point
FROM HuntingAccess AS h
JOIN Geometry AS g ON h.geometry_id = g.geometry_id
JOIN HuntingAccessPermit AS hp ON h.hunting_access_id = hp.hunting_access_id
JOIN Permit AS p ON hp.permit_id = p.permit_id
WHERE p.permit_name = 'Turkey'
ORDER BY g.marker_point <-> point(258100.5105, 300045.4334483435)
LIMIT 1;

-- 5. Can I ski Point Six on December 7, 2026?
SELECT CASE
    WHEN DATE '2026-12-07' BETWEEN s.startdate AND s.enddate THEN 'Yes'
    ELSE 'No'
END AS can_ski
FROM Trails AS t
JOIN Season AS s ON t.season_id = s.season_id
JOIN TrailActivity AS ta ON t.trail_id = ta.trail_id
JOIN Activity AS a ON ta.activity_id = a.activity_id
WHERE t.trails_name = 'Point Six' AND a.activity_name = 'Skiing';

-- 6. When will Point Six be available to ski?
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

-- 7. Which hunting areas and animals have the shortest season?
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

-- 8. Can I ride a horse on Pattee Canyon Loop?
SELECT CASE WHEN EXISTS (
    SELECT 1
    FROM Trails AS t
    JOIN TrailActivity AS ta ON t.trail_id = ta.trail_id
    JOIN Activity AS a ON ta.activity_id = a.activity_id
    WHERE t.trails_name = 'Pattee Canyon Loop' AND a.activity_name = 'Horseback'
) THEN 'Yes' ELSE 'No' END AS can_ride_horse;

-- 9. What activities are available on McClay Flat Trail?
SELECT a.activity_name
FROM Trails AS t
JOIN TrailActivity AS ta ON t.trail_id = ta.trail_id
JOIN Activity AS a ON ta.activity_id = a.activity_id
WHERE t.trails_name = 'McClay Flat'
ORDER BY a.activity_name;

-- 10. What is the average difficulty of trails managed by City of Missoula P&R?
SELECT ROUND(AVG(t.difficulty_ordinal), 2) AS average_difficulty
FROM Trails AS t
JOIN RecreationArea AS r ON t.area_id = r.area_id
JOIN ManagingAgency AS ma ON r.agency_id = ma.agency_id
WHERE ma.agency_name = 'City of Missoula P&R';

-- 11. How many trails allow dogs off-leash?
SELECT COUNT(*) AS off_leash_trail_count
FROM Trails
WHERE dogsallowed_ordinal = 2;

-- 12. Who handles maintenance at McCormick Park?
SELECT ma.agency_name, ma.agency_phone
FROM Trails AS t
JOIN RecreationArea AS r ON t.area_id = r.area_id
JOIN ManagingAgency AS ma ON r.agency_id = ma.agency_id
WHERE t.trails_name = 'McCormick Park';

-- 13. Which managing agencies have the lowest and highest average campsite fees?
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

-- 14. How do average combined hunting and fishing permit costs compare?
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

-- 15. Which campground can take 16 vehicles for the lowest nightly cost?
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
