-- Group number: 01
-- Group members: Sarah, Stellios, Theo

BEGIN;
-- Create the tables in our group's schema.
SET LOCAL search_path TO project_g01;

-- Add your CREATE TABLE statements here, referenced tables first.

-- Coordinates are written in longitude, latitude order.
CREATE FUNCTION valid_coordinate_pair(coordinates JSONB)
RETURNS BOOLEAN
LANGUAGE SQL
IMMUTABLE
AS $$
    SELECT CASE WHEN jsonb_typeof(coordinates) = 'array' THEN
        jsonb_array_length(coordinates) = 2
        AND jsonb_typeof(coordinates -> 0) = 'number'
        AND jsonb_typeof(coordinates -> 1) = 'number'
        AND (coordinates -> 0) BETWEEN '-180'::JSONB AND '180'::JSONB
        AND (coordinates -> 1) BETWEEN '-90'::JSONB AND '90'::JSONB
    ELSE FALSE END;
$$;

CREATE FUNCTION valid_feature_geometry(
    kind TEXT, start_point POINT, end_point POINT, coordinates JSONB
)
RETURNS BOOLEAN
LANGUAGE PLPGSQL
IMMUTABLE
AS $$
DECLARE
    first_vertex JSONB;
    last_vertex JSONB;
    polygon_part JSONB;
    ring JSONB;
    vertex JSONB;
BEGIN
    IF jsonb_typeof(coordinates) IS DISTINCT FROM 'array' THEN
        RETURN FALSE;
    END IF;

    CASE kind
        WHEN 'point' THEN
            IF NOT project_g01.valid_coordinate_pair(coordinates) THEN
                RETURN FALSE;
            END IF;
            first_vertex := coordinates;
            last_vertex := coordinates;
        WHEN 'line' THEN
            IF jsonb_array_length(coordinates) = 0 THEN
                RETURN FALSE;
            END IF;
            FOR vertex IN SELECT value FROM jsonb_array_elements(coordinates) LOOP
                IF NOT project_g01.valid_coordinate_pair(vertex) THEN
                    RETURN FALSE;
                END IF;
            END LOOP;
            first_vertex := coordinates -> 0;
            -- Older trail records may contain only their starting vertex.
            IF jsonb_array_length(coordinates) > 1 THEN
                last_vertex := coordinates -> -1;
            END IF;
        WHEN 'polygon' THEN
            IF start_point IS NOT NULL OR end_point IS NOT NULL
               OR jsonb_array_length(coordinates) = 0 THEN
                RETURN FALSE;
            END IF;
            FOR polygon_part IN SELECT value FROM jsonb_array_elements(coordinates) LOOP
                IF jsonb_typeof(polygon_part) IS DISTINCT FROM 'array' THEN
                    RETURN FALSE;
                END IF;
                IF jsonb_array_length(polygon_part) = 0 THEN
                    RETURN FALSE;
                END IF;
                FOR ring IN SELECT value FROM jsonb_array_elements(polygon_part) LOOP
                    IF jsonb_typeof(ring) IS DISTINCT FROM 'array' THEN
                        RETURN FALSE;
                    END IF;
                    IF jsonb_array_length(ring) < 4 OR (ring -> 0) <> (ring -> -1) THEN
                        RETURN FALSE;
                    END IF;
                    FOR vertex IN SELECT value FROM jsonb_array_elements(ring) LOOP
                        IF NOT project_g01.valid_coordinate_pair(vertex) THEN
                            RETURN FALSE;
                        END IF;
                    END LOOP;
                END LOOP;
            END LOOP;
            RETURN TRUE;
        ELSE
            RETURN FALSE;
    END CASE;

    IF (start_point[0], start_point[1]) IS DISTINCT FROM
       ((first_vertex ->> 0)::FLOAT, (first_vertex ->> 1)::FLOAT) THEN
        RETURN FALSE;
    END IF;
    IF last_vertex IS NULL THEN
        RETURN end_point IS NULL;
    END IF;
    RETURN (end_point[0], end_point[1]) IS NOT DISTINCT FROM
           ((last_vertex ->> 0)::FLOAT, (last_vertex ->> 1)::FLOAT);
END;
$$;

CREATE TABLE FeatureGeometry (
    geometry_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    geometry_type TEXT NOT NULL CHECK (geometry_type IN ('point', 'line', 'polygon')),
    startpoint POINT,
    endpoint POINT,
    latlon_points JSONB NOT NULL,
    area_acres REAL,
    distance FLOAT,
    CONSTRAINT geometry_area_acres_check CHECK (area_acres >= 0 AND area_acres < 'Infinity'::REAL),
    CONSTRAINT geometry_distance_check CHECK (distance >= 0 AND distance < 'Infinity'::FLOAT),
    CONSTRAINT geometry_shape_check CHECK (
        valid_feature_geometry(geometry_type, startpoint, endpoint, latlon_points) IS TRUE
    )
);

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
    geometry_id BIGINT REFERENCES FeatureGeometry(geometry_id),
    area_name text,
    area_description text
);

CREATE TABLE Trail (
    trail_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    area_id BIGINT REFERENCES RecreationArea(area_id),
    geometry_id BIGINT REFERENCES FeatureGeometry(geometry_id),
    trail_name text,
    trail_description text,
    trail_season text,
    difficulty text CHECK (difficulty in ('easy', 'moderate', 'difficult'))
);

CREATE TABLE FishingAccess (
    fishing_access_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    area_id BIGINT REFERENCES RecreationArea(area_id),
    geometry_id BIGINT REFERENCES FeatureGeometry(geometry_id),
    name text,
    description text,
    season text,
    difficulty text CHECK (difficulty in ('easy', 'moderate', 'difficult'))
);
-- Creates is a relationship; permit_id BIGINT PRIMARY KEY REFERENCES area(area_id),

CREATE TABLE HuntingAccess (
    hunting_access_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    area_id BIGINT REFERENCES RecreationArea(area_id),
    geometry_id BIGINT REFERENCES FeatureGeometry(geometry_id),
    name text,
    description text,
    season text,
    difficulty text CHECK (difficulty in ('easy', 'moderate', 'difficult'))
);
-- Creaes is a relationship; permit_id BIGINT PRIMARY KEY REFERENCES area(area_id),

CREATE TABLE CampingSite (
    site_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    area_id BIGINT REFERENCES RecreationArea(area_id),
    geometry_id BIGINT REFERENCES FeatureGeometry(geometry_id),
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
    activity_description TEXT
);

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
