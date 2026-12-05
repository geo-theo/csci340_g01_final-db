-- Replace all records in the 14 project tables with a fictional dataset.
-- Every column is populated, including columns that allow NULL.
-- Run after the schema file, or rerun to reset an existing project schema.
BEGIN;
SET LOCAL search_path TO project_g01;

-- Restart the generated IDs at 1 so the references below match the seed rows.
TRUNCATE TABLE
    ManagingAgency, RecreationArea, Trail, FishingAccess, HuntingAccess,
    CampingSite, Activity, Permit, HuntingTag, FishingLicense, CampingPermit,
    RecreationAreaActivity, RecreationAreaPermit, ActivityPermit
    RESTART IDENTITY;

-- Agencies 1 through 5.
INSERT INTO ManagingAgency (agency_name, agency_type, agency_website, agency_email)
VALUES
    ('High Basin Parks District', 'Parks district', 'https://highbasin.example', 'info@highbasin.example'),
    ('Alderwash Wildlife Office', 'Wildlife agency', 'https://alderwash.example', 'info@alderwash.example'),
    ('Copperleaf County Recreation', 'County department', 'https://copperleaf.example', 'recreation@copperleaf.example'),
    ('Larkstone State Parks', 'State parks agency', 'https://larkstone.example', 'parks@larkstone.example'),
    ('Frostpine Forest Trust', 'Conservation trust', 'https://frostpine.example', 'access@frostpine.example');

-- Areas 1 through 10.
INSERT INTO RecreationArea (agency_id, area_name, area_acres, area_description, latitude, longitude)
VALUES
    (1, 'Juniper Basin Preserve', 840, 'A creek valley with trails, bank fishing, and a campground.', 46.81, -114.11),
    (1, 'Silverfen Reservoir', 1260, 'A reservoir with shoreline trails and a public boat launch.', 46.93, -114.24),
    (2, 'Alderwash Wildlife Area', 2320, 'Meadows and woodlands with seasonal public access.', 47.08, -113.79),
    (3, 'Copperleaf County Park', 315, 'A riverfront park with a campground and shared-use paths.', 46.77, -113.92),
    (4, 'Larkstone Lake', 1670, 'A mountain lake with two campgrounds and a public ramp.', 47.19, -114.07),
    (4, 'Meadowglass State Park', 580, 'Open meadows, a small pond, and a family campground.', 46.72, -114.35),
    (5, 'Frostpine Forest', 3910, 'An upland forest with a spring-fed creek and winter trails.', 47.27, -114.36),
    (5, 'Willowfen Marsh', 460, 'A wetland with bird blinds, canoe access, and a paddle-in campsite.', 46.97, -113.68),
    (2, 'Brackenridge Wildlife Area', 1870, 'A ridge and grassland managed for seasonal wildlife access.', 47.22, -113.72),
    (3, 'Northglass Canyon', 1140, 'A canyon with river access, multiuse trails, and a small campground.', 46.64, -113.85);

-- Distances are miles. Points are (longitude, latitude).
INSERT INTO Trail (area_id, trail_name, trail_description, trail_season, difficulty, distance, startpoint)
VALUES
    (1, 'Juniper Creek Loop', 'A short loop along the creek.', 'Spring through fall', 'easy', 1.4, POINT(-114.113, 46.809)),
    (1, 'Switchgrass Overlook', 'A climb from the valley floor to an overlook.', 'Spring through fall', 'difficult', 3.2, POINT(-114.107, 46.812)),
    (1, 'Juniper Winter Spur', 'A marked snowshoe route through open woodland.', 'Winter', 'moderate', 2.1, POINT(-114.105, 46.815)),
    (2, 'Silverfen Shore Walk', 'A path between the campground and the launch.', 'Spring through fall', 'easy', 2.0, POINT(-114.243, 46.929)),
    (2, 'Heron Point Trail', 'A shoreline path ending at a bird blind.', 'Year-round', 'easy', 0.8, POINT(-114.231, 46.933)),
    (3, 'Alderwash Meadow Path', 'A footpath along the edge of the meadow.', 'Spring and summer', 'moderate', 2.6, POINT(-113.792, 47.078)),
    (3, 'Aspen Gate Loop', 'A loop through young aspens and a meadow overlook.', 'Spring and summer', 'easy', 1.7, POINT(-113.795, 47.083)),
    (4, 'Copperleaf River Walk', 'A level riverside path with two benches.', 'Year-round', 'easy', 1.3, POINT(-113.923, 46.768)),
    (4, 'Foundry Ridge Trail', 'A multiuse climb to the ridge above the park.', 'Spring through fall', 'moderate', 4.1, POINT(-113.916, 46.772)),
    (5, 'Larkstone High Loop', 'A rocky ridge loop overlooking the lake.', 'Summer and fall', 'difficult', 6.5, POINT(-114.074, 47.193)),
    (5, 'Larkstone Pine Walk', 'A gentle path between picnic areas and the east shore.', 'Year-round', 'easy', 1.1, POINT(-114.064, 47.187)),
    (5, 'Snowberry Winter Loop', 'A signed snowshoe loop above the shore.', 'Winter', 'moderate', 3.4, POINT(-114.067, 47.196)),
    (6, 'Meadowglass Pond Loop', 'A mostly level loop around the pond.', 'Year-round', 'easy', 1.5, POINT(-114.353, 46.718)),
    (6, 'Glasswort Hill Trail', 'A winding multiuse route above the campground.', 'Spring through fall', 'moderate', 3.0, POINT(-114.347, 46.724)),
    (7, 'Frostpine Summit Trail', 'A steep trail through mature pine forest.', 'Summer and fall', 'difficult', 7.8, POINT(-114.364, 47.271)),
    (7, 'Frostpine Snow Loop', 'A long marked snowshoe loop with sheltered sections.', 'Winter', 'moderate', 4.7, POINT(-114.357, 47.273)),
    (7, 'Coldwater Singletrack', 'A shared-use trail following an old logging road.', 'Summer and fall', 'moderate', 5.3, POINT(-114.369, 47.267)),
    (8, 'Willowfen Boardwalk', 'A short boardwalk to a bird observation platform.', 'Spring through fall', 'easy', 0.6, POINT(-113.683, 46.971)),
    (8, 'Sedge Island Path', 'A narrow footpath connecting two observation blinds.', 'Summer and fall', 'easy', 0.9, POINT(-113.676, 46.968)),
    (9, 'Brackenridge Grassland Walk', 'An exposed footpath with two marked overlooks.', 'Spring and summer', 'moderate', 3.5, POINT(-113.724, 47.219)),
    (9, 'Bracken Snow Spur', 'A short winter spur from the south parking area.', 'Winter', 'easy', 1.2, POINT(-113.717, 47.216)),
    (10, 'Northglass Rim Trail', 'A rocky multiuse trail along the upper canyon.', 'Spring through fall', 'difficult', 5.9, POINT(-113.854, 46.642)),
    (10, 'Slate Ford Path', 'A footpath along the river below the canyon rim.', 'Spring through fall', 'moderate', 2.3, POINT(-113.847, 46.637)),
    (10, 'Stonewheel Connector', 'A short forest connector between the rim and campground.', 'Spring through fall', 'easy', 0.7, POINT(-113.851, 46.638));

INSERT INTO FishingAccess (area_id, name, description, season, difficulty, distance, startpoint)
VALUES
    (1, 'Juniper Creek Bank', 'Shore fishing access reached by a short footpath.', 'Spring through fall', 'easy', 0.2, POINT(-114.116, 46.808)),
    (2, 'Silverfen Public Launch', 'A boat ramp and adjacent fishing dock.', 'Summer', 'easy', 0.1, POINT(-114.238, 46.932)),
    (2, 'Silverfen East Bank', 'A gravel shoreline reached from the east parking area.', 'Spring through fall', 'easy', 0.4, POINT(-114.229, 46.937)),
    (4, 'Copperleaf Bend', 'A firm gravel bank beside the riverside path.', 'Spring through fall', 'easy', 0.3, POINT(-113.925, 46.767)),
    (5, 'Larkstone West Ramp', 'A paved ramp with unloading beside the water.', 'Summer and fall', 'easy', 0.0, POINT(-114.077, 47.191)),
    (5, 'Larkstone Stone Pier', 'A shore-fishing pier at the end of a paved walk.', 'Spring through fall', 'easy', 0.2, POINT(-114.062, 47.184)),
    (6, 'Meadowglass Fishing Platform', 'A railed platform overlooking the pond.', 'Spring through fall', 'easy', 0.1, POINT(-114.351, 46.72)),
    (7, 'Frostpine Lower Ford', 'A rocky creek bank reached by an unpaved trail.', 'Summer and fall', 'moderate', 0.9, POINT(-114.373, 47.268)),
    (8, 'Willowfen Bank Steps', 'Shore access at the end of the marsh boardwalk.', 'Spring through fall', 'easy', 0.3, POINT(-113.68, 46.975)),
    (8, 'Sedge Channel Bank', 'A narrow bank reached from the island footpath.', 'Summer and fall', 'moderate', 0.6, POINT(-113.673, 46.966)),
    (10, 'Northglass Gravel Bar', 'A gravel bar reached by a steep descent.', 'Spring through fall', 'difficult', 1.1, POINT(-113.844, 46.635)),
    (10, 'Slate Ford Landing', 'A broad riverbank near the campground.', 'Spring through fall', 'easy', 0.3, POINT(-113.846, 46.639));

INSERT INTO HuntingAccess (area_id, name, description, season, difficulty, distance, startpoint)
VALUES
    (3, 'Alderwash North Gate', 'A walk-in access point at the north boundary.', 'Fall', 'moderate', 0.5, POINT(-113.786, 47.083)),
    (3, 'Alderwash East Kiosk', 'An east-side entrance with a visitor information board.', 'Fall', 'easy', 0.2, POINT(-113.78, 47.079)),
    (7, 'Frostpine Main Gate', 'A signed pedestrian entrance from the forest road.', 'Fall', 'moderate', 1.0, POINT(-114.366, 47.265)),
    (7, 'Coldwater Ridge Gate', 'A steep walk-in access point above the creek.', 'Fall', 'difficult', 1.6, POINT(-114.376, 47.275)),
    (9, 'Brackenridge South Gate', 'A walk-in entrance along the southern boundary.', 'Fall', 'easy', 0.4, POINT(-113.719, 47.212)),
    (9, 'Brackenridge West Kiosk', 'A trailhead and information kiosk west of the ridge.', 'Fall', 'moderate', 0.8, POINT(-113.729, 47.221)),
    (10, 'Northglass Upper Gate', 'A foot entrance off the upper canyon road.', 'Spring', 'moderate', 0.7, POINT(-113.853, 46.644)),
    (10, 'Slate Hollow Gate', 'An access point by the lower canyon parking area.', 'Spring', 'easy', 0.2, POINT(-113.843, 46.638));

-- Campsites 1 through 12. Permit links below identify which sites require one.
INSERT INTO CampingSite (area_id, site_name, site_description, season, start_date, end_date)
VALUES
    (1, 'Juniper Creek Camp', 'A reservable campsite by the creek.', 'Summer', DATE '2027-06-01', DATE '2027-08-31'),
    (2, 'Silverfen Walk-In Camp', 'A small walk-in campsite by the shore.', 'Summer', DATE '2027-06-01', DATE '2027-08-31'),
    (1, 'Juniper Basin Group Camp', 'A group campsite with picnic tables and a parking area.', 'Summer', DATE '2027-06-15', DATE '2027-08-31'),
    (4, 'Copperleaf River Camp', 'A drive-in campsite near the river path.', 'Spring through fall', DATE '2027-05-01', DATE '2027-10-10'),
    (5, 'Larkstone West Camp', 'A lakeside drive-in campsite near the boat ramp.', 'Summer and fall', DATE '2027-06-01', DATE '2027-10-15'),
    (5, 'Larkstone East Tent Site', 'An accessible tent pad near the east picnic area.', 'Summer', DATE '2027-06-01', DATE '2027-08-31'),
    (6, 'Meadowglass Tent Site', 'A tent campsite near the pond loop.', 'Spring through fall', DATE '2027-05-01', DATE '2027-10-15'),
    (6, 'Meadowglass Upper Camp', 'A drive-in campsite with room for a small trailer.', 'Spring through fall', DATE '2027-05-01', DATE '2027-10-15'),
    (7, 'Frostpine Walk-In Camp', 'A primitive campsite a mile from the parking area.', 'Summer and fall', DATE '2027-06-15', DATE '2027-10-01'),
    (8, 'Willowfen Paddle Camp', 'A tent platform reached by canoe or kayak.', 'Summer and fall', DATE '2027-06-15', DATE '2027-09-30'),
    (10, 'Northglass Creek Camp', 'A drive-in site below the canyon rim.', 'Spring through fall', DATE '2027-05-15', DATE '2027-10-01'),
    (3, 'Alderwash Meadow Camp', 'A small summer-only campsite off the meadow path.', 'Summer', DATE '2027-06-01', DATE '2027-08-15');

-- Activities 1 through 9.
INSERT INTO Activity (activity_name, activity_description, permit_type)
VALUES
    ('Hiking', 'Walking on designated trails.', 'None'),
    ('Camping', 'Overnight stays at designated campsites.', 'Camping permit at designated sites'),
    ('Shore Fishing', 'Fishing from the bank or a dock.', 'Fishing license'),
    ('Boat Fishing', 'Fishing from a boat on designated waters.', 'Fishing license'),
    ('Hunting', 'Seasonal access to designated hunting areas.', 'Hunting tag'),
    ('Birdwatching', 'Watching birds from trails and observation blinds.', 'None'),
    ('Mountain Biking', 'Riding bicycles on designated multiuse trails.', 'Day-use permit at designated areas'),
    ('Snowshoeing', 'Traveling on marked winter routes.', 'None'),
    ('Paddling', 'Using a canoe or kayak on designated waters.', 'Day-use permit at designated areas');

-- Permit IDs: 1–8 fishing licenses, 9–14 hunting tags, 15–23 campsite
-- permits, and 24–27 general day-use permits.
INSERT INTO Permit (agency_id, starts_at, ends_at, permit_cost)
VALUES
    (1, DATE '2027-04-01', DATE '2027-10-31', 24.00),
    (1, DATE '2027-07-10', DATE '2027-07-10', 6.00),
    (3, DATE '2027-04-15', DATE '2027-10-15', 15.00),
    (4, DATE '2027-05-01', DATE '2027-10-31', 28.50),
    (5, DATE '2027-06-01', DATE '2027-09-30', 12.75),
    (1, DATE '2026-04-01', DATE '2026-10-31', 22.00),
    (4, DATE '2028-05-01', DATE '2028-10-31', 30.00),
    (5, DATE '2027-08-14', DATE '2027-08-14', 0.00),
    (2, DATE '2027-09-01', DATE '2027-11-30', 18.00),
    (2, DATE '2026-09-15', DATE '2026-11-15', 34.00),
    (5, DATE '2027-09-15', DATE '2027-11-30', 20.00),
    (3, DATE '2027-04-01', DATE '2027-05-31', 16.50),
    (2, DATE '2027-09-15', DATE '2027-11-15', 36.00),
    (2, DATE '2028-09-01', DATE '2028-11-30', 19.00),
    (1, DATE '2027-06-01', DATE '2027-08-31', 12.00),
    (1, DATE '2027-06-15', DATE '2027-08-31', 20.00),
    (3, DATE '2027-05-01', DATE '2027-10-10', 10.00),
    (4, DATE '2027-06-01', DATE '2027-10-15', 18.50),
    (4, DATE '2027-06-01', DATE '2027-08-31', 14.00),
    (4, DATE '2027-05-01', DATE '2027-10-15', 11.00),
    (4, DATE '2027-05-01', DATE '2027-10-15', 19.00),
    (5, DATE '2027-06-15', DATE '2027-09-30', 8.25),
    (3, DATE '2027-05-15', DATE '2027-10-01', 13.00),
    (1, DATE '2027-07-10', DATE '2027-07-10', 5.00),
    (4, DATE '2027-06-01', DATE '2027-09-30', 10.00),
    (5, DATE '2027-06-15', DATE '2027-09-30', 0.00),
    (3, DATE '2027-04-01', DATE '2027-10-31', 7.50);

INSERT INTO FishingLicense (permit_id, catch_limit)
VALUES (1, 4), (2, 2), (3, 3), (4, 5), (5, 2), (6, 4), (7, 4), (8, 1);

INSERT INTO HuntingTag (permit_id, animal, bag_limit)
VALUES
    (9, 'Deer', 1),
    (10, 'Elk', 1),
    (11, 'Deer', 1),
    (12, 'Turkey', 2),
    (13, 'Elk', 1),
    (14, 'Deer', 1);

INSERT INTO CampingPermit (permit_id, site_id, allowed_vehicles)
VALUES
    (15, 1, 1),
    (16, 3, 3),
    (17, 4, 2),
    (18, 5, 2),
    (19, 6, 1),
    (20, 7, 1),
    (21, 8, 2),
    (22, 10, 0),
    (23, 11, 1);

-- Offers: each area lists only the activities it supports.
INSERT INTO RecreationAreaActivity (area_id, activity_id, season)
VALUES
    (1, 1, 'Spring through fall'),
    (1, 2, 'Summer'),
    (1, 3, 'Spring through fall'),
    (1, 6, 'Spring through fall'),
    (1, 8, 'Winter'),
    (2, 1, 'Spring through fall'),
    (2, 2, 'Summer'),
    (2, 3, 'Spring through fall'),
    (2, 4, 'Summer'),
    (2, 6, 'Year-round'),
    (2, 9, 'Summer'),
    (3, 1, 'Spring and summer'),
    (3, 2, 'Summer'),
    (3, 5, 'Fall'),
    (3, 6, 'Spring and summer'),
    (4, 1, 'Year-round'),
    (4, 2, 'Spring through fall'),
    (4, 3, 'Spring through fall'),
    (4, 6, 'Year-round'),
    (4, 7, 'Spring through fall'),
    (5, 1, 'Year-round'),
    (5, 2, 'Summer and fall'),
    (5, 3, 'Spring through fall'),
    (5, 4, 'Summer and fall'),
    (5, 6, 'Spring through fall'),
    (5, 8, 'Winter'),
    (5, 9, 'Summer and fall'),
    (6, 1, 'Year-round'),
    (6, 2, 'Spring through fall'),
    (6, 3, 'Spring through fall'),
    (6, 6, 'Year-round'),
    (6, 7, 'Spring through fall'),
    (6, 8, 'Winter'),
    (6, 9, 'Summer'),
    (7, 1, 'Summer and fall'),
    (7, 2, 'Summer and fall'),
    (7, 3, 'Summer and fall'),
    (7, 5, 'Fall'),
    (7, 7, 'Summer and fall'),
    (7, 8, 'Winter'),
    (8, 1, 'Spring through fall'),
    (8, 2, 'Summer and fall'),
    (8, 3, 'Spring through fall'),
    (8, 6, 'Year-round'),
    (8, 9, 'Summer and fall'),
    (9, 1, 'Spring and summer'),
    (9, 5, 'Fall'),
    (9, 6, 'Spring and summer'),
    (9, 8, 'Winter'),
    (10, 1, 'Spring through fall'),
    (10, 2, 'Spring through fall'),
    (10, 3, 'Spring through fall'),
    (10, 5, 'Spring'),
    (10, 7, 'Spring through fall');

-- Valid for: permit coverage varies by area and some permits cover two areas.
INSERT INTO RecreationAreaPermit (area_id, permit_id)
VALUES
    (1, 1), (2, 1), (2, 2), (4, 3), (10, 3), (5, 4), (6, 4),
    (7, 5), (8, 5), (1, 6), (2, 6), (5, 7), (8, 8),
    (3, 9), (3, 10), (9, 10), (7, 11), (10, 12), (9, 13), (3, 14), (9, 14),
    (1, 15), (1, 16), (4, 17), (5, 18), (5, 19), (6, 20), (6, 21), (8, 22), (10, 23),
    (2, 24), (5, 25), (6, 25), (8, 26), (4, 27), (10, 27);

-- Requires: an activity can have several permit options, and one permit
-- can cover more than one activity where the area offers them.
INSERT INTO ActivityPermit (activity_id, permit_id)
VALUES
    (3, 1), (4, 1), (3, 2), (4, 2), (3, 3), (3, 4), (4, 4), (3, 5),
    (3, 6), (4, 6), (3, 7), (4, 7), (3, 8),
    (5, 9), (5, 10), (5, 11), (5, 12), (5, 13), (5, 14),
    (2, 15), (2, 16), (2, 17), (2, 18), (2, 19), (2, 20), (2, 21), (2, 22), (2, 23),
    (9, 24), (9, 25), (9, 26), (7, 27);

COMMIT;
