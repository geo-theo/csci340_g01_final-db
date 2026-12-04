INSERT INTO project_g01.Activity (activity_name, activity_description, permit_type)
VALUES (
    'Camping',
    'Camping at designated sites.',
    NULL
)
RETURNING *;

INSERT INTO project_g01.ManagingAgency (agency_name, agency_type, agency_website, agency_email)
VALUES (
    'University of Montana',
    'University',
    'https://www.umt.edu/',
    'info@umt.edu'
)
RETURNING *;

INSERT INTO project_g01.RecreationArea (agency_id,area_name,area_acres,area_description,latitude,longitude)
VALUES (
    (
        SELECT agency_id
        FROM project_g01.ManagingAgency
        WHERE agency_name = 'University of Montana'
    ),
    'University of Montana Campus',220,'Main Campus.',46.8543,-113.9761
)
RETURNING *;

INSERT INTO project_g01.Trail (area_id, trail_name, distance)
VALUES (
    1, 'Trail to the M', 0.8
)
RETURNING *;