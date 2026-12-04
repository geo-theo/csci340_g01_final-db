-- Allow incomplete records in the existing project_g01 tables.
-- Run this whole file once; existing records are preserved.
-- Primary-key columns remain mandatory, including association-table keys.

BEGIN;

ALTER TABLE project_g01.ManagingAgency
    ALTER COLUMN agency_name DROP NOT NULL,
    ALTER COLUMN agency_type DROP NOT NULL,
    ALTER COLUMN agency_website DROP NOT NULL,
    ALTER COLUMN agency_email DROP NOT NULL;


ALTER TABLE project_g01.RecreationArea
    ALTER COLUMN agency_id DROP NOT NULL,
    ALTER COLUMN area_name DROP NOT NULL,
    ALTER COLUMN area_acres DROP NOT NULL,
    ALTER COLUMN latitude DROP NOT NULL,
    ALTER COLUMN longitude DROP NOT NULL;

ALTER TABLE project_g01.Trail
    ALTER COLUMN area_id DROP NOT NULL,
    ALTER COLUMN trail_name DROP NOT NULL,
    ALTER COLUMN distance DROP NOT NULL;

ALTER TABLE project_g01.CampingSite
    ALTER COLUMN area_id DROP NOT NULL,
    ALTER COLUMN site_name DROP NOT NULL,
    ALTER COLUMN start_date DROP NOT NULL,
    ALTER COLUMN end_date DROP NOT NULL;

ALTER TABLE project_g01.Activity
    ALTER COLUMN activity_name DROP NOT NULL;

ALTER TABLE project_g01.Permit
    ALTER COLUMN agency_id DROP NOT NULL,
    ALTER COLUMN starts_at DROP NOT NULL,
    ALTER COLUMN ends_at DROP NOT NULL,
    ALTER COLUMN permit_cost DROP NOT NULL;

ALTER TABLE project_g01.HuntingTag
    ALTER COLUMN animal DROP NOT NULL,
    ALTER COLUMN bag_limit DROP NOT NULL;

ALTER TABLE project_g01.FishingLicense
    ALTER COLUMN catch_limit DROP NOT NULL;

ALTER TABLE project_g01.CampingPermit
    ALTER COLUMN site_id DROP NOT NULL,
    ALTER COLUMN allowed_vehicles DROP NOT NULL;

COMMIT;
