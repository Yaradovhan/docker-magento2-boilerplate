-- Falcon DB build, step 67: vehicle finder order Year -> Make -> Model -> Engine (client request 2026-11-30).
-- The order is a setting of Magelab_VehicleCatalog (Stores > Configuration > MageLab > Vehicle Catalog > Finder);
-- CDR keeps the default Make -> Model -> Year -> Engine. Vehicle data, landing URLs and garages do not change.
-- Also drops CDR's placeholder vehicle "MAKE / MODEL / YEAR / ENGINE" (a test category with no products): it is
-- the "MAKE" entry of the make list, and with year first its "YEAR" would top the year list. Its landing pages
-- make.html / make/model.html are switched off.
-- After applying: flush the cache. Idempotent.

INSERT INTO core_config_data (scope, scope_id, path, value) VALUES
  ('default', 0, 'magelab_vehiclecatalog/finder/level_order', 'year,make,model,trim')
ON DUPLICATE KEY UPDATE value = VALUES(value);

UPDATE magelab_automotive_virtual_page p
JOIN magelab_automotive_vehicle_category_map m
    ON m.vehicle_make_option_id = p.vehicle_make_option_id
   AND m.vehicle_make = 'MAKE' AND m.vehicle_model = 'MODEL' AND m.vehicle_year = 'YEAR'
SET p.is_active = 0, p.is_indexable = 0;

DELETE FROM magelab_automotive_vehicle_category_map
WHERE vehicle_make = 'MAKE' AND vehicle_model = 'MODEL' AND vehicle_year = 'YEAR';

-- check: years must all be 4 digits, no placeholder make
SELECT SUM(vehicle_year NOT REGEXP '^[0-9]{4}$') bad_years, SUM(vehicle_make = 'MAKE') placeholder
FROM magelab_automotive_vehicle_category_map;
