-- Falcon DB build, step 76: OE Formula brake pads show the Falcon box (client, 2026-12-07).
-- OEF products (92k, one shared picture /o/e/oef.jpg = the bare pad) get the client's box picture as their main
-- image: image / small_image / thumbnail -> /o/e/oef-box.jpg, plus a gallery entry in first place. The pad photo stays
-- as the second gallery picture. A new file name, so no browser or Cloudflare copy of the old picture is shown.
-- File: bin/falcon-db/media/catalog/product/o/e/oef-box.jpg -> pub/media/catalog/product/o/e/ (the client's box,
-- front view, 1000 px). Attribute codes are looked up, not hard-coded ids.
-- After applying: flush the cache. Idempotent (products that already have the box are skipped).

SET @gallery = (SELECT attribute_id FROM eav_attribute WHERE entity_type_id = 4 AND attribute_code = 'media_gallery');

DROP TEMPORARY TABLE IF EXISTS falcon_oef_box;
CREATE TEMPORARY TABLE falcon_oef_box (
    n INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    entity_id INT UNSIGNED NOT NULL UNIQUE
);
INSERT INTO falcon_oef_box (entity_id)
SELECT DISTINCT e.entity_id
FROM catalog_product_entity_media_gallery g
JOIN catalog_product_entity_media_gallery_value_to_entity e ON e.value_id = g.value_id
WHERE g.value = '/o/e/oef.jpg'
  AND NOT EXISTS (
      SELECT 1 FROM catalog_product_entity_media_gallery g2
      JOIN catalog_product_entity_media_gallery_value_to_entity e2 ON e2.value_id = g2.value_id
      WHERE e2.entity_id = e.entity_id AND g2.value = '/o/e/oef-box.jpg'
  )
ORDER BY e.entity_id;

SET @base = (SELECT MAX(value_id) FROM catalog_product_entity_media_gallery);

INSERT INTO catalog_product_entity_media_gallery (value_id, attribute_id, value, media_type, disabled)
SELECT @base + n, @gallery, '/o/e/oef-box.jpg', 'image', 0 FROM falcon_oef_box;

INSERT INTO catalog_product_entity_media_gallery_value_to_entity (value_id, entity_id)
SELECT @base + n, entity_id FROM falcon_oef_box;

-- the pad photo moves to second place, the box takes the first
UPDATE catalog_product_entity_media_gallery_value v
JOIN catalog_product_entity_media_gallery g ON g.value_id = v.value_id
SET v.position = 2
WHERE g.value = '/o/e/oef.jpg';

INSERT INTO catalog_product_entity_media_gallery_value (value_id, store_id, entity_id, label, position, disabled)
SELECT @base + n, 0, entity_id, 'Falcon OE Formula brake pads', 1, 0 FROM falcon_oef_box;

UPDATE catalog_product_entity_varchar v
JOIN eav_attribute a ON a.attribute_id = v.attribute_id
SET v.value = '/o/e/oef-box.jpg'
WHERE a.entity_type_id = 4 AND a.attribute_code IN ('image', 'small_image', 'thumbnail') AND v.value = '/o/e/oef.jpg';

DROP TEMPORARY TABLE falcon_oef_box;

-- check: no OEF main image left on the bare pad
SELECT a.attribute_code, COUNT(*) AS left_on_pad
FROM catalog_product_entity_varchar v JOIN eav_attribute a ON a.attribute_id = v.attribute_id
WHERE a.entity_type_id = 4 AND a.attribute_code IN ('image', 'small_image', 'thumbnail') AND v.value = '/o/e/oef.jpg'
GROUP BY a.attribute_code;
