# Recreation Database

The recreation database describes recreation areas, trails, fishing and hunting access sites, and campgrounds around Missoula and across western Montana. It connects each location to information about who manages it, where it is, when it is open, which activities it supports, and which permits or fees apply. The submitted PostgreSQL schema has 10 entity tables and 7 junction tables.

## From the prototype to the submitted design

We used a fictional dataset to work through the first design, then rebuilt the schema table by table using our western Montana GeoJSON data that we converted to Excel. The earlier design described activities and permits at the recreation-area level and used separate tables for hunting tags, fishing licenses, and camping permits. The submitted design puts activities, permit requirements, geometry, and operating seasons at the level of the trail, access site, or campground a visitor looks up. The recreation area supplies the shared boundary and managing agency. [Earlier ER diagram](ER-Diagram_draft1.png) · [Final ER diagram](ER-Diagram-draft3.png)

## How the GeoJSON data became database records

The GeoJSON layers contain recreation area boundaries, trail routes, and fishing, hunting, and campground points. Converting the GeoJSON data to Excel gave us a table for preparing the records and assigning the IDs that connect them. A cell could hold a list of activities or permits during data entry. Separate reference workbooks supplied agency contacts, season dates, activity names, and permit costs.

The SQL import preserves the Excel IDs for geometry, agencies, areas, seasons, activities, and permits so the references assigned in Excel still point to the intended records. PostgreSQL generates IDs for the four feature tables. The import retrieves them with `RETURNING` and expands the lists of activities and permits into individual junction rows where needed. The imported database contains 1,013 rows. Of these, 455 are entity records, including 39 recreation areas, 53 trails, 72 fishing access sites, 26 hunting access sites, and 19 campgrounds. The other 558 are junction rows.

## How the tables connect

| Parent table | Where the foreign key lives | What the relationship means |
| --- | --- | --- |
| `ManagingAgency` | `RecreationArea.agency_id` | Each area has one managing agency. An agency can manage any number of areas. |
| `RecreationArea` | `area_id` on `Trails`, `FishingAccess`, `HuntingAccess`, and `CampingSites` | Each feature belongs to one area. An area can contain any number of features of each type. |
| `Geometry` | `geometry_id` on `RecreationArea` and all four feature tables | Each area or feature has one geometry. The schema allows multiple records to reference the same geometry. The imported GeoJSON data has a separate geometry for each area and feature. |
| `Season` | `season_id` on the four feature tables | Each feature has one operating season. A season can be shared across features and feature types. |

These foreign keys are required on the child side. Each entity table has a generated `BIGINT` primary key, which gives each record an identity independent of its name.

## Why recreation areas and managing agencies are separate

A recreation area is a mapped place that can contain several kinds of features. A managing agency is the organization responsible for one or more of those places. Keeping `agency_id` on `RecreationArea` gives every trail, access site, and campground in the area the same route to the managing agency. The agency's name, type, and phone are required. Website and email are optional. Phone numbers are stored as text because they are contact identifiers. Updating an agency's phone in one place gives every associated feature the updated contact.

The maintenance query follows `Trails → RecreationArea → ManagingAgency`. It uses McCormick Park's trail record to find Clark Fork Downtown and then City of Missoula P&R's contact. The same relationship lets us summarize records across an agency's areas. City of Missoula P&R's trails average **1.31** in difficulty. The campground query follows `CampingSites → RecreationArea → ManagingAgency` and counts each campground once in its agency's average. The US Forest Service has four campgrounds in Bitterroot National Forest and one in Lolo National Forest, with a combined average of **$36.60 per night**. Montana FWP has the lowest average at **$18.85**.

## Why fishing and hunting access have separate tables

`FishingAccess` and `HuntingAccess` describe two uses of a place that can have different schedules, mapped points, and requirements. Kelly Island has a record in both tables under Clark Fork North. Its fishing access uses the Yearly season and links to a fishing license and an aquatic invasive species pass alongside its conservation license. Its hunting access uses the Fall season and links to a hunting license and a Game Birds tag alongside the same conservation license. A search for one use can follow the appropriate links and still get the same area and agency information.

The nearby fishing query ranks fishing access markers and returns Kelly Island among the five closest to campus. The turkey query filters hunting access records by their linked tag before ranking their markers. Both use the same `Geometry` table and distance calculation. The area, season, geometry, and permit tables can serve both access types.

## Why trails have their own table and share an activity catalog

A trail has attributes specific to a route, including difficulty and dog access. `difficulty_ordinal` is ordered from 1 (easiest) to 3 (hardest). UM Oval is rated 1 and Lolo Peak is rated 3. `dogsallowed_ordinal` accepts 0, 1, and 2, with 2 indicating off-leash access. Both fields accept `NULL` for an unspecified value. The citywide average uses trails with recorded difficulty ratings, and the off-leash query counts five trail records directly.

`Activity` holds the reusable activity names. The junction row is the fact that a particular feature supports one of them. UM Oval and M Trail both belong to University Campus and share the Yearly season. UM Oval offers Hiking and Biking, while M Trail offers Hiking. Keeping activity links on individual trails lets the horseback query check for a single Horseback link at Pattee Canyon Loop and lets the McClay Flat query list both Biking and Hiking. The nearby ski query uses the same links to select skiing trails before comparing their start points.

### Why activity and permit links use composite keys

| Feature table | Activity junction | Permit junction |
| --- | --- | --- |
| `Trails` | `TrailActivity (trail_id, activity_id)` | `TrailPermit (trail_id, permit_id)` |
| `FishingAccess` | `FishingAccessActivity (fishing_access_id, activity_id)` | `FishingAccessPermit (fishing_access_id, permit_id)` |
| `HuntingAccess` | `HuntingAccessActivity (hunting_access_id, activity_id)` | `HuntingAccessPermit (hunting_access_id, permit_id)` |
| `CampingSites` | `CampingSiteActivity (camping_site_id, activity_id)` | — |

The two IDs form the primary key of each junction table. The pair identifies one fact, such as Hiking at UM Oval. PostgreSQL rejects a second copy of that pair, and each ID is a foreign key checked against its own table. UM Oval can also link to Biking, and Hiking can also link to M Trail. The same design lets Fish Creek South have three permit links while sharing its State Conservation License with other sites. Converting the lists from Excel into rows gives each link its own checks. A query can collect the individual links back into a list for display. Both kinds of junction rows describe the feature as a whole.

## Why geometry has its own table

The same geometry table serves area boundaries, trail routes, and access or campground markers. It gives all five mapped tables a common set of spatial fields and gives queries one way to retrieve them through `geometry_id`. A required `marker_point` gives every geometry a representative location. `startpoint` and `endpoint` describe trail termini, and `latlon_points` preserves the vertices and their nesting in `JSONB`.

All the stored coordinate pairs, including those in `latlon_points`, are projected X/Y values in EPSG:6514 (NAD83(2011) / Montana), the Montana State Plane coordinate system in meters. X is easting and Y is northing. We chose this projection so point distances, trail lengths, and boundary areas share a linear scale. PostgreSQL's built-in `POINT` stores the pair. The GeoJSON data, the table, and the query inputs all use the same coordinate system. [EPSG:6514 CRS page](https://opengeospatial.github.io/ontology-crs/data/def/crs/EPSG/0/6514/index.html)

| Stored type | Rows | How the GeoJSON data is stored |
| --- | ---: | --- |
| `point` | 117 | One `[x, y]` pair for a fishing site, hunting site, or campground. Only the marker is populated among the point and measurement columns. |
| `line` | 50 | An open trail with a start and end point and length in kilometers. A single route part is a list of pairs. The two multipart routes store a list of parts. |
| `Loop` | 3 | A trail that returns to its start. Its endpoints coincide, and its length covers the full loop. |
| `polygon` | 39 | A recreation area boundary stored as a list of ring vertices, with the first vertex as the marker and area in hectares. |

The campus proximity queries use PostgreSQL's `<->` operator for straight-line distance in meters to a trail's **start point** or an access site's **marker**. UM Oval is the closest trail start, Marshall Mountain is the closest ski trail start, and Sha-Ron is the closest fishing access. These queries rank proximity across the recorded seasons.

The stored `distance` column measures the mapped route in kilometers. We sum consecutive segment lengths within each part of the full-precision projected trail, then divide by 1,000. UM Oval measures about 545.15 meters along the loop, or 0.54515 kilometers. Calculating from the rounded coordinates in the database can give a slightly different result. For polygons, we divide the projected area in square meters by 10,000 and round up to a whole hectare. Bancroft Park's boundary covers about 4.11 hectares, so its stored value is 5 hectares. Blank measurements are `NULL`, as with route length for a point or polygon.

## Why seasons have their own table

A single `Season` row can supply dates to many trails, access sites, and campgrounds. Updating a common schedule changes the dates for all features that reference it. A feature with a different window can use a separate season, including an irregular window with specific opening and closing dates. `yearlyaccess_binary` records year-round access. Pattee Canyon Loop and all 72 fishing access sites use the Yearly row.

We chose actual `DATE` columns so that SQL can compare dates and calculate durations directly. The workbook supplied month and day. We anchored those dates to 2027 and carried dates that cross New Year into 2028. For example, Summer-Fall-Winter runs from June 1, 2027 through March 1, 2028. The Point Six queries use December 7, 2026 as the reference date and return **No**, followed by **Winter** and its recorded opening date of **January 1, 2027**. Both endpoints count in availability and duration queries, so March 1 through May 31 is 92 days. Five hunting access sites share that spring window and a Turkey tag.

Each feature has one contiguous window shared by its activity and permit links. The stored dates describe the project calendar, and the flag records year-round status separately. The Point Six query's next-year response is calculated by shifting the stored opening date one year.

## Why permits share one catalog

A state license, a pass, and an animal tag each have a name, a description, and a cost. One `Permit` row stores those values even when many places share the requirement. The location-specific junction rows determine which requirements apply. UM Oval links to the zero-cost `No Permit Required` entry, Lolo Riverside Park Trail links to the State Conservation License, and Mission Falls links to the CSKT Conservation License. A feature with an empty set of links has unspecified permit status. The shortest hunting season query combines the linked tags, identified by their descriptions, with the dates from `Season`. That gives it the animal and the length of the access window from the same hunting access record.

Costs use `NUMERIC(10, 2)` to store exact dollar and cent values. The comparison query sums the linked costs **per access site**, then averages those totals so each site with permit links contributes once. Fish Creek South totals **$25** for the $8 State Conservation License, $10 State Hunting License, and $7 Turkey tag. The hunting average is **$28.19**, and all 72 fishing access sites have the same **$31** bundle. The $100 tribal license mentioned in the query comment is linked to Mission Falls in `Trails`, so it falls outside the fishing average.

## Why campground capacity and price live together

One `CampingSites` row describes a whole campground. Its `site_count` is the number of individual campsites, `vehicle_limit` is the number of vehicles per reservation, and `nightly_fee` is the price per reservation for one night. All three values describe the campground's capacity or rate. Having them on the same row lets the convoy query compute how many reservations each campground would need for 16 vehicles, check that the campground has enough sites, and compare the eligible nightly totals.

| Campground | Vehicles per reservation | Reservations for 16 vehicles | Nightly total or capacity result |
| --- | ---: | ---: | --- |
| Charles Waters Campground | 4 | 4 | **$60 per night**, at $15 each. |
| Quartz Flat Campground | 3 | 6 | **$90 per night**, at $15 each. |
| Larry Creek Group Camp | 10 | 2 | Excluded because it has one campsite. |

Charles Waters wins even though Quartz Flat has the same nightly rate per reservation. The query excludes zero vehicle limits and uses total site count to estimate capacity. The area and agency links let the same nightly fee support the agency comparison without changing how the campground is recorded.

## What PostgreSQL checks

PostgreSQL enforces required links, unique activity and permit pairs within each junction table, valid trail codes, and nonnegative permit costs, campground fees, site counts, and vehicle limits. Chronological season dates, geometry types and shapes, and the measurements that belong to each shape are conventions maintained in the source data. Area membership follows the recorded `area_id`. The foreign key verifies that the area exists, and its geometry represents the mapped boundary.
