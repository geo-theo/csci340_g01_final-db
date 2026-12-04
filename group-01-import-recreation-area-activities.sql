-- Seed all possible area/activity pairs for sample data.
-- Run after importing recreation areas and entering any sample areas or activities.

BEGIN;

-- Serialize the activity lookup and insert because activity names are not unique.
LOCK TABLE project_g01.Activity IN SHARE ROW EXCLUSIVE MODE;

WITH source_activities (activity_name, activity_description) AS (
    VALUES
        ('Camping', 'Camping at designated sites.'),
        ('Fishing', 'Fishing at lakes, rivers, and streams.'),
        ('Hiking', 'Walking or hiking on recreation trails.'),
        ('Hunting', 'Hunting in designated access areas.')
)
INSERT INTO project_g01.Activity (activity_name, activity_description)
SELECT source.activity_name, source.activity_description
FROM source_activities AS source
WHERE NOT EXISTS (
    SELECT 1
    FROM project_g01.Activity AS activity
    WHERE LOWER(TRIM(activity.activity_name)) = LOWER(source.activity_name)
);

-- Leave season NULL for new pairs until area-specific availability is known.
INSERT INTO project_g01.RecreationAreaActivity (area_id, activity_id)
SELECT area.area_id, activity.activity_id
FROM project_g01.RecreationArea AS area
CROSS JOIN project_g01.Activity AS activity
ON CONFLICT (area_id, activity_id) DO NOTHING;

COMMIT;
