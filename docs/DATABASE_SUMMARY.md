# Recreation Database Summary

## Overview

This PostgreSQL database describes recreation areas, their managing agencies, trails, fishing and hunting access sites, campsites, activities, and permits. It follows the updated ER diagram, which removes the Customer entity and the purchases relationship.

The schema contains **14 tables, including eleven entity tables and three association tables**. The DDL runs inside a transaction using `BEGIN` and `COMMIT`.

## Entity Tables

| Table | Purpose and main attributes | Connections |
| --- | --- | --- |
| ManagingAgency | Agency ID, name, type, website, and email. | Manages recreation areas and issues permits. |
| RecreationArea | Area ID, name, acreage, description, latitude, and longitude. | Optionally references one managing agency. |
| Trail | Trail ID, name, description, season, difficulty, distance, and start point. | Optionally references one recreation area. |
| FishingAccess | Fishing access ID, name, boat facility description, season, difficulty, distance, and start point. | Optionally references one recreation area. |
| HuntingAccess | Hunting access ID, name, access class description, season, difficulty, distance, and start point. | Optionally references one recreation area. |
| CampingSite | Site ID, name, description, season, start date, and end date. | Optionally references one recreation area. |
| Activity | Activity ID, name, description, and permit type text. | Connects to areas and permits through association tables. |
| Permit | Permit ID, issuing agency, start date, end date, and cost. | Optionally references one managing agency; connects to areas and activities. |
| HuntingTag | Permit ID, animal, and bag limit. | Extends an existing Permit. |
| FishingLicense | Permit ID and catch limit. | Extends an existing Permit. |
| CampingPermit | Permit ID, campsite ID, and allowed vehicle count. | Extends an existing Permit and optionally references one campsite. |

The eight main entity tables generate their own `BIGINT` primary keys. The three permit subtype tables reuse their parent permit's ID as both a primary key and a foreign key; they do not generate separate IDs.

## Relationships

| Relationship | Implementation | Cardinality supported |
| --- | --- | --- |
| RecreationArea managed_by ManagingAgency | `RecreationArea.agency_id` | One agency can manage many areas; each area may reference one agency. |
| RecreationArea contains Trail | `Trail.area_id` | One area can contain many trails; each trail may reference one area. |
| RecreationArea contains FishingAccess | `FishingAccess.area_id` | One area can contain many fishing access sites. Each site may reference one area. |
| RecreationArea contains HuntingAccess | `HuntingAccess.area_id` | One area can contain many hunting access sites. Each site may reference one area. |
| RecreationArea hosts CampingSite | `CampingSite.area_id` | One area can host many sites; each site may reference one area. |
| ManagingAgency issues Permit | `Permit.agency_id` | One agency can issue many permits; each permit may reference one agency. |
| RecreationArea offers Activity | `RecreationAreaActivity` | Many-to-many; `season` describes availability for an area–activity pair. |
| Permit valid_for RecreationArea | `RecreationAreaPermit` | Many-to-many. |
| Activity requires Permit | `ActivityPermit` | Many-to-many. |
| CampingPermit associated with CampingSite | `CampingPermit.site_id` | One site can have many permits; each camping permit may reference one site. |

Each association table has a composite primary key made from its two foreign keys. This prevents duplicate links. `RecreationAreaActivity` stores one row per area–activity pair, with an optional season text value.

## Recent Edits

- Extended the corrected three-table schema with CampingSite, Activity, Permit, HuntingTag, FishingLicense, and CampingPermit.
- Added the three association tables for offers, valid_for, and activity permit requirements.
- Added the issuing agency foreign key to Permit.
- Replaced the starter's campsite name text in CampingPermit with a campsite foreign key.
- Used `BIGINT` consistently for permit subtype IDs.
- Included campsite season and activity permit type from the diagram, plus season on the offers relationship.
- Added checks for campsite dates, permit dates and cost, hunting and fishing limits, and allowed vehicle counts.
- Retained the earlier corrections: ManagingAgency is created before RecreationArea, trailing commas are removed, and Trail has a `BIGINT` recreation-area foreign key.

## Constraints and Design Decisions

- All explicit `NOT NULL` constraints have been removed so incomplete records can be entered and completed later. Primary-key columns, including association-table keys, still require values.
- Foreign keys require referenced records to exist when a non-null ID is supplied; optional foreign keys may be null.
- For an existing database, execute `group-01-allow-incomplete-records.sql`. Editing the CREATE TABLE file alone does not change existing tables. The migration preserves records, foreign keys, primary keys, and checks.
- Permit and campsite end dates must be on or after their start dates.
- Permit costs, bag limits, catch limits, and vehicle counts must be nonnegative.
- Trail difficulty accepts `easy`, `moderate`, or `difficult`; it can also be null because it is not marked `NOT NULL`.
- Permit subtype records must reference an existing Permit. The schema does not require every permit to have a subtype or prevent a permit from appearing in multiple subtype tables.
- `Activity.permit_type` is descriptive text; actual links to Permit records are stored in ActivityPermit.
- A campsite may have multiple camping permits. The diagram's arrow should be revised to match this implementation. The schema does not prevent overlapping permit dates at a campsite.
- Customer records and purchases are outside the updated design.

## Validation Performed

The completed DDL was executed successfully using PGlite, an embedded PostgreSQL runtime, in a temporary test environment.

- All 12 tables were created.
- Valid sample records were inserted into every table.
- Relationship joins returned the expected result.
- Multiple camping permits could reference the same campsite.
- All 17 invalid-data checks passed: eight invalid foreign-key references, three duplicate association links, negative permit cost, reversed permit and campsite dates, and negative bag limits, catch limits, and vehicle counts were rejected.

The sample records were used only for validation; they were not added to the schema file. This validation did not deploy the schema to a separate PostgreSQL server.

## Nullability Update

Removed all explicit `NOT NULL` declarations from the schema and added an ALTER TABLE migration for the existing database. Date, cost, limit, and difficulty checks remain in place and permit null values. Existing records are preserved. Earlier validation results above describe the original schema; the updated nullability was checked separately.

## Trail Import

Run `group-01-import-trails.sql` against `project_g01` to import the features from `Trail.geojson`. The script adds `Trail.startpoint` to an existing table and leaves `area_id` null for the later polygon match.

The start point is stored as a PostgreSQL `POINT(longitude, latitude)` from the first coordinate of the line or the first part of a multipart line. `distance` stores the raw `Shape__Length` value. Blank text fields become null, and difficulty values are lowercased with `strenuous` mapped to `difficult`.

## Fishing Access Import

Run `group-01-import-fishing-access.sql` to create `project_g01.FishingAccess` and import the 337 fishing access sites. The script maps `NAME` to `name`, `BOAT_FAC` to `description`, and `LONGITUDE` and `LATITUDE` to `startpoint` as `POINT(longitude, latitude)`. Gold Creek uses its GeoJSON point geometry because its coordinate attributes are outside the valid degree ranges. The import leaves `area_id`, `season`, `difficulty`, and `distance` null.

## Hunting Access Import

Run `group-01-import-hunting-access.sql` to create `project_g01.HuntingAccess` and import all 66 features. The script maps `LABEL` to `name`, `CLASS` to `description`, and `ENDDATE` to `season`, preserving date strings and `Year-long` as text. The GeoJSON point geometry supplies `startpoint` as `POINT(longitude, latitude)`. The import leaves `area_id`, `difficulty`, and `distance` null.

## Recreation Area Import

Run `group-01-import-recreation-areas.sql` to seed four recreation areas and their managing agencies. The three supplied boundary files were dissolved separately with all polygon features included. `recreation-area-boundaries.geojson` contains one geometry per mapped area and preserves holes and disconnected parts. Acreage uses the WGS 84 ellipsoid, and each representative latitude and longitude comes from a randomly selected exterior boundary vertex.

Federal Land is linked to the Federal Government agency as the fallback record. Its acreage and coordinates are null because it has no supplied boundary.

## Trail Area Assignment

Run `group-01-assign-trail-areas.sql` after importing the trails and recreation areas. It fills missing `Trail.area_id` values by matching imported start points to the dissolved boundaries. Where boundaries overlap, the assignment uses State Parks first, Missoula Parks & Recreation second, and County Parks third. Starts outside all three boundaries go to Federal Land. The script looks up the IDs by recreation area and agency name.

## Recreation Area Activity Import

Run `group-01-import-recreation-area-activities.sql` after `group-01-import-recreation-areas.sql`. To include the optional campus sample on a fresh database, run `group-01-data-entry.sql` before the two imports. The activity import adds Camping, Fishing, Hiking, and Hunting to `Activity` where missing, then fills `RecreationAreaActivity` with every possible pair of existing areas and activities as sample data. The four imported areas produce 16 pairs with these activities. Including the campus sample produces 20.

New links have `NULL` seasons. Rerunning the script adds missing pairs and preserves existing links and their seasons. The links represent possible combinations for testing.
