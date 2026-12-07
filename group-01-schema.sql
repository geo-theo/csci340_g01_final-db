-- Group number: 01
-- Group members: Sarah, Stellios, Theo

BEGIN;

CREATE TABLE Geometry (
    geometry_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    geometry_type TEXT NOT NULL,
    marker_point POINT NOT NULL,
    startpoint POINT,
    endpoint POINT,
    area_hectares DOUBLE PRECISION,
    distance DOUBLE PRECISION,
    latlon_points JSONB NOT NULL
);

CREATE TABLE ManagingAgency (
    agency_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    agency_name TEXT NOT NULL,
    agency_type TEXT NOT NULL,
    agency_website TEXT,
    agency_email TEXT,
    agency_phone TEXT NOT NULL
);

CREATE TABLE RecreationArea (
    area_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    area_name TEXT NOT NULL,
    agency_id BIGINT NOT NULL REFERENCES ManagingAgency(agency_id),
    geometry_id BIGINT NOT NULL REFERENCES Geometry(geometry_id)
);

CREATE TABLE Season (
    season_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    season_name TEXT NOT NULL,
    yearlyaccess_binary BOOLEAN NOT NULL,
    startdate DATE NOT NULL,
    enddate DATE NOT NULL
);

CREATE TABLE Activity (
    activity_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    activity_name TEXT NOT NULL
);

CREATE TABLE Permit (
    permit_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    permit_name TEXT NOT NULL,
    permit_description TEXT NOT NULL,
    permit_cost NUMERIC(10, 2) NOT NULL CHECK (permit_cost >= 0)
);

-----
CREATE TABLE Trails (
    trail_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    trails_name TEXT NOT NULL,
    dogsallowed_ordinal SMALLINT CHECK (dogsallowed_ordinal IN (0, 1, 2)),
    difficulty_ordinal SMALLINT CHECK (difficulty_ordinal IN (1, 2, 3)),
    season_id BIGINT NOT NULL REFERENCES Season(season_id),
    area_id BIGINT NOT NULL REFERENCES RecreationArea(area_id),
    geometry_id BIGINT NOT NULL REFERENCES Geometry(geometry_id)
);

CREATE TABLE TrailActivity (
    trail_id BIGINT REFERENCES Trails(trail_id),
    activity_id BIGINT REFERENCES Activity(activity_id),
    PRIMARY KEY (trail_id, activity_id)
);

CREATE TABLE TrailPermit (
    trail_id BIGINT REFERENCES Trails(trail_id),
    permit_id BIGINT REFERENCES Permit(permit_id),
    PRIMARY KEY (trail_id, permit_id)
);
-----
CREATE TABLE FishingAccess (
    fishing_access_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    fishing_access_name TEXT NOT NULL,
    season_id BIGINT NOT NULL REFERENCES Season(season_id),
    area_id BIGINT NOT NULL REFERENCES RecreationArea(area_id),
    geometry_id BIGINT NOT NULL REFERENCES Geometry(geometry_id)
);

CREATE TABLE FishingAccessActivity (
    fishing_access_id BIGINT REFERENCES FishingAccess(fishing_access_id),
    activity_id BIGINT REFERENCES Activity(activity_id),
    PRIMARY KEY (fishing_access_id, activity_id)
);

CREATE TABLE FishingAccessPermit (
    fishing_access_id BIGINT REFERENCES FishingAccess(fishing_access_id),
    permit_id BIGINT REFERENCES Permit(permit_id),
    PRIMARY KEY (fishing_access_id, permit_id)
);

---
CREATE TABLE HuntingAccess (
    hunting_access_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    hunting_access_name TEXT NOT NULL,
    season_id BIGINT NOT NULL REFERENCES Season(season_id),
    area_id BIGINT NOT NULL REFERENCES RecreationArea(area_id),
    geometry_id BIGINT NOT NULL REFERENCES Geometry(geometry_id)
);

CREATE TABLE HuntingAccessActivity (
    hunting_access_id BIGINT REFERENCES HuntingAccess(hunting_access_id),
    activity_id BIGINT REFERENCES Activity(activity_id),
    PRIMARY KEY (hunting_access_id, activity_id)
);

CREATE TABLE HuntingAccessPermit (
    hunting_access_id BIGINT REFERENCES HuntingAccess(hunting_access_id),
    permit_id BIGINT REFERENCES Permit(permit_id),
    PRIMARY KEY (hunting_access_id, permit_id)
);
---
CREATE TABLE CampingSites (
    camping_site_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    camping_site_name TEXT NOT NULL,
    vehicle_limit INTEGER NOT NULL CHECK (vehicle_limit >= 0),
    site_count INTEGER NOT NULL CHECK (site_count >= 0),
    nightly_fee NUMERIC(10, 2) NOT NULL CHECK (nightly_fee >= 0),
    season_id BIGINT NOT NULL REFERENCES Season(season_id),
    area_id BIGINT NOT NULL REFERENCES RecreationArea(area_id),
    geometry_id BIGINT NOT NULL REFERENCES Geometry(geometry_id)
);

CREATE TABLE CampingSiteActivity (
    camping_site_id BIGINT REFERENCES CampingSites(camping_site_id),
    activity_id BIGINT REFERENCES Activity(activity_id),
    PRIMARY KEY (camping_site_id, activity_id)
);

COMMIT;