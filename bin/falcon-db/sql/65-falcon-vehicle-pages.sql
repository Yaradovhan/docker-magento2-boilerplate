-- Falcon DB build, step 65: US / Falcon wording on the vehicle landing pages (stage 3, 3.2).
-- CDR's registry (magelab_automotive_virtual_page, ~23,363 rows: make, make_model, cross_link, deal) keeps
-- meta titles " | CrossDrilledRotors.ca" and descriptions "... with free shipping across Canada".
-- The templates now live in Falcon's RowFactory (module-magelab-virtual-catalog-automotive); this step rewrites
-- the rows already in the DB the same way, without rebuilding the registry (indexable / canonical flags stay):
--   title: brand suffix " | Falcon Performance Brakes" only while the title still fits 60 characters
--          (RowFactory::metaTitle rule); titles already without the CDR suffix are left as they are;
--   description: the three fixed CDR tails -> Falcon tails, the vehicle / landing name in front is kept.
-- After applying: flush the cache. Idempotent.

UPDATE magelab_automotive_virtual_page
SET meta_title = IF(
        CHAR_LENGTH(LEFT(meta_title, CHAR_LENGTH(meta_title) - CHAR_LENGTH(' | CrossDrilledRotors.ca')))
            + CHAR_LENGTH(' | Falcon Performance Brakes') <= 60,
        CONCAT(LEFT(meta_title, CHAR_LENGTH(meta_title) - CHAR_LENGTH(' | CrossDrilledRotors.ca')),
               ' | Falcon Performance Brakes'),
        LEFT(meta_title, CHAR_LENGTH(meta_title) - CHAR_LENGTH(' | CrossDrilledRotors.ca')))
WHERE meta_title LIKE '% | CrossDrilledRotors.ca';

UPDATE magelab_automotive_virtual_page
SET meta_description = REPLACE(REPLACE(REPLACE(meta_description,
    ' brake rotors, brake pads and brake kits at CrossDrilledRotors.ca. Find performance parts for your vehicle with free shipping across Canada.',
    ' brake rotors, brake pads and brake kits at Falcon Performance Brakes. Performance parts for your vehicle, free US shipping over $100.'),
    ' at CrossDrilledRotors.ca. Performance brake parts matched to your exact vehicle, with free shipping across Canada.',
    ' at Falcon Performance Brakes. Performance brake parts matched to your exact vehicle, with free US shipping over $100.'),
    ' brake parts at CrossDrilledRotors.ca: performance rotors, pads and kits for your exact vehicle, with free shipping across Canada.',
    ' brake parts at Falcon Performance Brakes: performance rotors, pads and kits for your exact vehicle, free US shipping over $100.')
WHERE meta_description LIKE '%CrossDrilledRotors.ca%';

-- check: every count must be 0
SELECT SUM(meta_title LIKE '%CrossDrilled%') title_cdr,
       SUM(meta_description LIKE '%CrossDrilled%' OR meta_description LIKE '%Canada%') description_cdr,
       SUM(CHAR_LENGTH(meta_title) > 60 AND meta_title LIKE '% | Falcon Performance Brakes') title_too_long
FROM magelab_automotive_virtual_page;
