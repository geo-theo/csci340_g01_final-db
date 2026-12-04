-- Seed four recreation areas and their managing agencies by name.
-- Acreage comes from dissolved WGS 84 geometries in recreation-area-boundaries.geojson.
-- Coordinates are sampled exterior boundary vertices. Federal Land is the fallback.

DO $import$
DECLARE
    source_area record;
    matched_agency_id bigint;
    matched_area_id bigint;
BEGIN
    LOCK TABLE project_g01.ManagingAgency, project_g01.RecreationArea IN SHARE ROW EXCLUSIVE MODE;

    FOR source_area IN
        SELECT *
        FROM (VALUES
            ('Missoula Parks & Recreation', 'City of Missoula', 22722.946884085995, 46.844376631543945, -113.97262663021309),
            ('County Parks', 'Missoula County', 1675550.904162836, 46.6485808999901, -114.453702567036),
            ('State Parks', 'Montana State Parks', 577641.1440940368, 47.580869911549485, -104.22466955895436),
            ('Federal Land', 'Federal Government', NULL, NULL, NULL)
        ) AS areas (area_name, agency_name, area_acres, latitude, longitude)
    LOOP
        matched_agency_id := (
            SELECT agency_id FROM project_g01.ManagingAgency WHERE agency_name = source_area.agency_name
        );
        IF matched_agency_id IS NULL THEN
            INSERT INTO project_g01.ManagingAgency (agency_name)
            VALUES (source_area.agency_name)
            RETURNING agency_id INTO matched_agency_id;
        END IF;

        matched_area_id := (
            SELECT area_id FROM project_g01.RecreationArea WHERE area_name = source_area.area_name
        );
        IF matched_area_id IS NULL THEN
            INSERT INTO project_g01.RecreationArea (agency_id, area_name, area_acres, latitude, longitude)
            VALUES (matched_agency_id, source_area.area_name, source_area.area_acres,
                    source_area.latitude, source_area.longitude);
        ELSE
            UPDATE project_g01.RecreationArea
            SET agency_id = matched_agency_id,
                area_acres = source_area.area_acres,
                latitude = source_area.latitude,
                longitude = source_area.longitude
            WHERE area_id = matched_area_id;
        END IF;
    END LOOP;
END;
$import$;
