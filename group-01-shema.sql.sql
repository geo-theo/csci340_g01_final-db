-- Group number: 01
-- Group members: Sarah, Stellios, Theo

BEGIN;
-- Create the tables in our group's schema.
SET LOCAL search_path TO project_g01;

-- Add your CREATE TABLE statements here, referenced tables first.

CREATE TABLE ManagingAgency (
    agency_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    agency_name text NOT NULL, 
    agency_type text NOT NULL,
    agency_website text NOT NULL,
    agency_email text NOT NULL  
);
CREATE TABLE RecreationArea (
    area_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    agency_id BIGINT NOT NULL REFERENCES ManagingAgency(agency_id),
    area_name text NOT NULL,
    area_acres real NOT NULL,
    area_description text,
    latitude real NOT NULL,
    longitude real NOT NULL
);

CREATE TABLE Trail (
    trail_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    area_id BIGINT NOT NULL REFERENCES RecreationArea(area_id),
    trail_name text NOT NULL,
    trail_description text,
    trail_season text,
    difficulty text CHECK (difficulty in ('easy', 'moderate', 'difficult')),
    distance FLOAT NOT NULL
);

CREATE TABLE CampingSite (
    site_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    area_id BIGINT NOT NULL REFERENCES RecreationArea(area_id),
    site_name TEXT NOT NULL,
    site_description TEXT,
    season TEXT,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    CHECK (end_date >= start_date)
);

CREATE TABLE Activity (
    activity_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    activity_name TEXT NOT NULL,
    activity_description TEXT,
    permit_type TEXT
);

CREATE TABLE Permit (
    permit_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    agency_id BIGINT NOT NULL REFERENCES ManagingAgency(agency_id),
    starts_at DATE NOT NULL,
    ends_at DATE NOT NULL,
    permit_cost NUMERIC(10, 2) NOT NULL CHECK (permit_cost >= 0),
    CHECK (ends_at >= starts_at)
);

-- Permit subtypes share their parent's permit_id instead of generating a new ID.
-- These foreign keys do not require an exclusive or mandatory subtype.
CREATE TABLE HuntingTag (
    permit_id BIGINT PRIMARY KEY REFERENCES Permit(permit_id),
    animal TEXT NOT NULL,
    bag_limit INTEGER NOT NULL CHECK (bag_limit >= 0)
);

CREATE TABLE FishingLicense (
    permit_id BIGINT PRIMARY KEY REFERENCES Permit(permit_id),
    catch_limit INTEGER NOT NULL CHECK (catch_limit >= 0)
);

-- Each camping permit references one site; a site may have multiple permits.
CREATE TABLE CampingPermit (
    permit_id BIGINT PRIMARY KEY REFERENCES Permit(permit_id),
    site_id BIGINT NOT NULL REFERENCES CampingSite(site_id),
    allowed_vehicles INTEGER NOT NULL CHECK (allowed_vehicles >= 0)
);

-- Relationship tables: each composite primary key prevents duplicate links.
-- offers: season describes an activity's availability at a particular area.
CREATE TABLE RecreationAreaActivity (
    area_id BIGINT NOT NULL REFERENCES RecreationArea(area_id),
    activity_id BIGINT NOT NULL REFERENCES Activity(activity_id),
    season TEXT,
    PRIMARY KEY (area_id, activity_id)
);

-- valid_for: a permit can cover multiple areas, and an area accepts many permits.
CREATE TABLE RecreationAreaPermit (
    area_id BIGINT NOT NULL REFERENCES RecreationArea(area_id),
    permit_id BIGINT NOT NULL REFERENCES Permit(permit_id),
    PRIMARY KEY (area_id, permit_id)
);

-- requires: activities and permits have a many-to-many relationship.
CREATE TABLE ActivityPermit (
    activity_id BIGINT NOT NULL REFERENCES Activity(activity_id),
    permit_id BIGINT NOT NULL REFERENCES Permit(permit_id),
    PRIMARY KEY (activity_id, permit_id)
);

COMMIT;
