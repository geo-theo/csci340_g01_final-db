-- Group number: 01
-- Group members: Sarah, Stellios, Theo

BEGIN;
-- Create the tables in our group's schema.
SET LOCAL search_path TO project_g01;

-- Add your CREATE TABLE statements here, referenced tables first.

CREATE TABLE ManagingAgency (
    agency_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    agency_name text, 
    agency_type text,
    agency_website text,
    agency_email text  
);
--

CREATE TABLE RecreationArea (
    area_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    agency_id BIGINT NOT NULL REFERENCES ManagingAgency(agency_id),
    area_name text,
    area_acres real,
    area_description text,
    latitude real,
    longitude real
);
-- no need for lat/lon, no need for acres... basically any geographic measurement can be calculated
-- ID, name, description, season, startpoint



CREATE TABLE Trail (
    trail_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    area_id BIGINT REFERENCES RecreationArea(area_id),
    trail_name text,
    trail_description text,
    trail_season text,
    difficulty text CHECK (difficulty in ('easy', 'moderate', 'difficult')),
    distance FLOAT,
    startpoint POINT
);

CREATE TABLE FishingAccess (
    fishing_access_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    area_id BIGINT REFERENCES RecreationArea(area_id),
    name text,
    description text,
    season text,
    difficulty text CHECK (difficulty in ('easy', 'moderate', 'difficult')),
    distance FLOAT,
    startpoint POINT
);
-- Creates is a relationship; permit_id BIGINT PRIMARY KEY REFERENCES area(area_id),

CREATE TABLE HuntingAccess (
    hunting_access_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    area_id BIGINT REFERENCES RecreationArea(area_id),
    name text,
    description text,
    season text,
    difficulty text CHECK (difficulty in ('easy', 'moderate', 'difficult')),
    distance FLOAT,
    startpoint POINT
);
-- Creaes is a relationship; permit_id BIGINT PRIMARY KEY REFERENCES area(area_id),

CREATE TABLE CampingSite (
    site_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    area_id BIGINT REFERENCES RecreationArea(area_id),
    site_name TEXT,
    site_description TEXT,
    season TEXT,
    start_date DATE,
    end_date DATE,
    CHECK (end_date >= start_date)
);
-- make season ordinal 1-4; 

CREATE TABLE Activity (
    activity_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    activity_name TEXT,
    activity_description TEXT,
    permit_type TEXT
);
-- make permit type binary

CREATE TABLE Permit (
    permit_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    agency_id BIGINT NOT NULL REFERENCES ManagingAgency(agency_id),
    starts_at DATE,
    ends_at DATE,
    permit_cost NUMERIC(10, 2) CHECK (permit_cost >= 0),
    CHECK (ends_at >= starts_at)
);
-- 

-- Permit subtypes share their parent's permit_id instead of generating a new ID.
-- These foreign keys do not require an exclusive or mandatory subtype.
CREATE TABLE HuntingTag (
    permit_id BIGINT PRIMARY KEY REFERENCES Permit(permit_id),
    animal TEXT,
    bag_limit INTEGER CHECK (bag_limit >= 0)
);
--

CREATE TABLE FishingLicense (
    permit_id BIGINT PRIMARY KEY REFERENCES Permit(permit_id),
    catch_limit INTEGER CHECK (catch_limit >= 0)
);

-- A camping permit can reference one site, and a site can have at most one permit.
CREATE TABLE CampingPermit (
    permit_id BIGINT PRIMARY KEY REFERENCES Permit(permit_id),
    site_id BIGINT UNIQUE REFERENCES CampingSite(site_id),
    allowed_vehicles INTEGER CHECK (allowed_vehicles >= 0)
);

-- Relationship tables: each composite primary key prevents duplicate links.
-- offers: season describes an activity's availability at a particular area.
CREATE TABLE RecreationAreaActivity (
    area_id BIGINT REFERENCES RecreationArea(area_id),
    activity_id BIGINT REFERENCES Activity(activity_id),
    season TEXT,
    PRIMARY KEY (area_id, activity_id)
);

-- valid_for: a permit can cover multiple areas, and an area accepts many permits.
CREATE TABLE RecreationAreaPermit (
    area_id BIGINT REFERENCES RecreationArea(area_id),
    permit_id BIGINT REFERENCES Permit(permit_id),
    PRIMARY KEY (area_id, permit_id)
);

-- requires: activities and permits have a many-to-many relationship.
CREATE TABLE ActivityPermit (
    activity_id BIGINT REFERENCES Activity(activity_id),
    permit_id BIGINT REFERENCES Permit(permit_id),
    PRIMARY KEY (activity_id, permit_id)
);

COMMIT;
