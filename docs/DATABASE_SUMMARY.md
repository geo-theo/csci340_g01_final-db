# Recreation Database

## Build the demo

Use a PostgreSQL database for the exercise. If `project_g01` has yet to be provisioned, run `CREATE SCHEMA project_g01;` once as the database owner. On a course server, use the schema assigned to Group 01.

Run this command from the repository root using your database name in place of `your_database`.

```powershell
psql -X -v ON_ERROR_STOP=1 -d your_database -f group-01-shema.sql.sql -f group-01-data-entry.sql
```

[The schema](../group-01-shema.sql.sql) creates the 15 tables. [The demo script](../group-01-data-entry.sql) replaces all rows in those tables and restarts their IDs in one transaction. To reset the demo on a database with the current tables already installed, run only the demo script. To keep existing records, run the [geometry upgrade script](../group-01-move-coordinates-to-geometry.sql) instead. It moves coordinates, acreage, and distances into `FeatureGeometry` and rolls back if it finds conflicting values.

The fictional dataset has 318 rows across all 15 tables. It includes 5 agencies, 10 recreation areas, 24 trails, 12 fishing access sites, 8 hunting access sites, 12 campsites, 9 activities, 27 permits, and 66 geometry records. Demo acreage is estimated from each boundary and rounded to the nearest acre. Trail mileage is estimated along each route and rounded to the nearest tenth. Access distances are approach distances in miles. The older trail import retains the source `Shape__Length` values.

To remove the old activity permit label from an existing database while preserving its rows, run this statement once.

```sql
ALTER TABLE project_g01.Activity DROP COLUMN IF EXISTS permit_type;
```

## How the tables connect

The [ER diagram](ER-Diagram.png) describes the core recreation and permit relationships. The schema also includes fishing and hunting access points.

| Relationship | Implementation | Demo example |
| --- | --- | --- |
| An agency manages recreation areas and issues permits. | Required `agency_id` on `RecreationArea` and `Permit`. | High Basin Parks District manages Juniper Basin Preserve and Silverfen Reservoir and issues season and day fishing licenses. |
| An area contains trails and access points and hosts campsites. | `area_id` on `Trail`, `FishingAccess`, `HuntingAccess`, and `CampingSite`. | Juniper Basin has three trails, a fishing access point, and two campsites. Alderwash has two hunting access points. |
| A recreation feature can have a mapped shape. | `geometry_id` on each area, trail, access point, and campsite links to `FeatureGeometry`. | Juniper Creek Loop has a line, Juniper Creek Camp has a point, and Willowfen Marsh has a boundary with two pieces. |
| Areas offer activities. | `RecreationAreaActivity` stores one row per area and activity, with a season. | Silverfen offers boat fishing in summer. Juniper Basin offers shore fishing. |
| Permits are valid for areas. | `RecreationAreaPermit` links permits and areas. | The season fishing license covers Juniper Basin and Silverfen. The day license covers Silverfen. |
| Activities require permits. | `ActivityPermit` links activities and permits. | Some fishing licenses cover both shore and boat fishing where offered. Hiking is available without permits. |
| Permits can have subtype details. | `HuntingTag`, `FishingLicense`, and `CampingPermit` each use the parent `permit_id`. | The demo includes six hunting tags, eight fishing licenses, nine camping permits, and four general day-use permits. |
| A campsite may require a camping permit. | `CampingPermit.site_id` references `CampingSite` and is unique. | Juniper Creek Camp has a permit. Silverfen Walk-In Camp has no campsite permit. |

The three association tables use both foreign keys together as their primary key. This keeps each pair unique. Permit and campsite date ranges must run in chronological order. Costs, limits, and allowed vehicle counts must be nonnegative. The general day-use permits use the base `Permit` table. Their activity links identify whether they cover paddling or mountain biking.

## Geometry

The `latlon_points` JSON array stores coordinates in longitude, latitude order.

| Geometry type | Coordinate layout | Endpoints |
| --- | --- | --- |
| `point` | One coordinate pair | Both equal the point |
| `line` | A list of coordinate pairs in trail order | First and last vertices, equal for a loop |
| `polygon` | A list of polygons, each a list of closed rings | Both are `NULL` |

Coordinates, acreage, and distances are stored in `FeatureGeometry`. The [location queries](../group-01-location-questions.sql) read them through `geometry_id`. The older area import supplies a sampled boundary point, and the older trail import supplies one line vertex and leaves the endpoint unknown.

## Try the relationships

This query joins the three association tables to show permit options for the activities each area offers.

```sql
SELECT area.area_name, activity.activity_name, offer.season,
       permit.starts_at, permit.ends_at, permit.permit_cost
FROM project_g01.RecreationAreaActivity AS offer
JOIN project_g01.RecreationArea AS area ON area.area_id = offer.area_id
JOIN project_g01.Activity AS activity ON activity.activity_id = offer.activity_id
JOIN project_g01.ActivityPermit AS requirement ON requirement.activity_id = offer.activity_id
JOIN project_g01.RecreationAreaPermit AS coverage
    ON coverage.permit_id = requirement.permit_id AND coverage.area_id = offer.area_id
JOIN project_g01.Permit AS permit ON permit.permit_id = coverage.permit_id
ORDER BY area.area_name, activity.activity_name, permit.starts_at;
```

The result has 41 rows across all 10 recreation areas, with permits dated from 2026 through 2028.
