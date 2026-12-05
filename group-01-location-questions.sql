SET search_path TO project_g01;

-- Points use (longitude, latitude). <-> measures the distance between points.

-- Q1. What is the closest trail to me?
SELECT trail_name, startpoint FROM trail
WHERE startpoint IS NOT NULL
ORDER BY startpoint <-> point(-113.9976, 46.8689)
LIMIT 1;

-- Q2. What fishing access areas are there nearby?
SELECT name, startpoint FROM fishingaccess
WHERE startpoint IS NOT NULL
ORDER BY startpoint <-> point(-113.9976, 46.8689)
LIMIT 5;

-- Q3. What permit do I need to hunt in my area?
SELECT permit_id, animal, starts_at, ends_at, permit_cost
FROM huntingtag
JOIN permit USING (permit_id)
JOIN recreationareapermit USING (permit_id)
WHERE area_id = (
    SELECT area_id FROM huntingaccess
    WHERE startpoint IS NOT NULL
    ORDER BY startpoint <-> point(-113.9976, 46.8689)
    LIMIT 1
);

-- Q4. If a trail needs maintenance, who do I call?
SELECT agency_name, agency_email, agency_website
FROM trail
LEFT JOIN recreationarea USING (area_id)
LEFT JOIN managingagency USING (agency_id)
WHERE startpoint IS NOT NULL
ORDER BY startpoint <-> point(-113.9976, 46.8689)
LIMIT 1;
