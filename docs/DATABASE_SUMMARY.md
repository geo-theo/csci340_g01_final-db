# Recreation Database Summary

## Overview

This PostgreSQL database describes recreation areas, their managing agencies, trails, campsites, activities, and permits. It follows the updated ER diagram, which removes the Customer entity and the purchases relationship.

The schema contains **12 tables: nine entity tables and three association tables**. The DDL runs inside a transaction using `BEGIN` and `COMMIT`.

## Entity Tables

| Table | Purpose and main attributes | Connections |
| --- | --- | --- |
| ManagingAgency | Agency ID, name, type, website, and email. | Manages recreation areas and issues permits. |
| RecreationArea | Area ID, name, acreage, description, latitude, and longitude. | References one managing agency. |
| Trail | Trail ID, name, description, season, difficulty, and distance. | References one recreation area. |
| CampingSite | Site ID, name, description, season, start date, and end date. | References one recreation area. |
| Activity | Activity ID, name, description, and permit type text. | Connects to areas and permits through association tables. |
| Permit | Permit ID, issuing agency, start date, end date, and cost. | References one managing agency; connects to areas and activities. |
| HuntingTag | Permit ID, animal, and bag limit. | Extends an existing Permit. |
| FishingLicense | Permit ID and catch limit. | Extends an existing Permit. |
| CampingPermit | Permit ID, campsite ID, and allowed vehicle count. | Extends an existing Permit and references one campsite. |

The six main entity tables generate their own `BIGINT` primary keys. The three permit subtype tables reuse their parent permit's ID as both a primary key and a foreign key; they do not generate separate IDs.

## Relationships

| Relationship | Implementation | Cardinality supported |
| --- | --- | --- |
| RecreationArea managed_by ManagingAgency | `RecreationArea.agency_id` | One agency can manage many areas; each area must reference one agency. |
| RecreationArea contains Trail | `Trail.area_id` | One area can contain many trails; each trail must reference one area. |
| RecreationArea hosts CampingSite | `CampingSite.area_id` | One area can host many sites; each site must reference one area. |
| ManagingAgency issues Permit | `Permit.agency_id` | One agency can issue many permits; each permit must reference one agency. |
| RecreationArea offers Activity | `RecreationAreaActivity` | Many-to-many; `season` describes availability for an area–activity pair. |
| Permit valid_for RecreationArea | `RecreationAreaPermit` | Many-to-many. |
| Activity requires Permit | `ActivityPermit` | Many-to-many. |
| CampingPermit associated with CampingSite | `CampingPermit.site_id` | One site can have many permits; each camping permit must reference one site. |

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

- Foreign keys require referenced records to exist.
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
