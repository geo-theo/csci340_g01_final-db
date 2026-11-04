CREATE TABLE RecreationArea (
    area_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    agency_id BIGINT NOT NULL REFERENCES ManagingAgency(agency_id),
    area_name text NOT NULL,
    area_acres real NOT NULL,
    area_description text,
    latitude real NOT NULL,
    longitude real NOT NULL,
);

CREATE TABLE ManagingAgency (
    agency_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    agency_name text NOT NULL, 
    agency_type text NOT NULL,
    agency_website text NOT NULL,
    agency_email text NOT NULL,  
);

CREATE TABLE Trail (
    trail_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    trail_name text NOT NULL,
    trail_description text,
    trail_season text,
    difficulty text CHECK (difficulty in ('easy', 'moderate', 'difficult')),
    distance FLOAT NOT NULL
);

CREATE TABLE CampingSite (
    site_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    area_id BIGINT NOT NULL REFERENCES RecreationArea(area_id),
    site_name text NOT NULL,
    site_description text,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL
);

CREATE TABLE Permit(
    permit_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    agency_id BIGINT NOT NULL REFERENCES ManagingAgency(agency_id),
    starts_at DATE NOT NULL,
    ends_at DATE NOT NULL,
    permit_cost FLOAT NOT NULL,
    CHECK (ends_at >= starts_at)
);

CREATE TABLE HuntingTag (
    permit_id   INTEGER PRIMARY KEY REFERENCES Permit(permit_id),
    animal      VARCHAR(100) NOT NULL,
    bag_limit   INTEGER NOT NULL
);

CREATE TABLE FishingLicense (
    permit_id   INTEGER PRIMARY KEY REFERENCES Permit(permit_id),
    catch_limit INTEGER NOT NULL
);

CREATE TABLE CampingPermit (
    permit_id        INTEGER PRIMARY KEY REFERENCES Permit(permit_id),
    site             VARCHAR(100) NOT NULL,
    allowed_vehicles INTEGER NOT NULL
);


#---- RELATIONSHIP TABLES ----