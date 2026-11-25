-- Falcon DB build, step 30: Falcon prices on the CDR catalog.
-- Source: falcon_ref.products (Falcon prod prices, see export-falcon-ref.php).
--
-- Facts behind the rule (2026-11-23):
--   * CDR: every fitment child of a configurable carries the same price, the configurable SKU equals
--     the Falcon SKU (190,894 matches); 57 standalone CDR simples match Falcon simples by SKU.
--   * Falcon: shopper price = price x 0.75 (special_price = price x 0.75 and catalog rule "25% Off").
-- So: Falcon `price` goes to the configurable, all its children and the standalone simples, and the
-- CDR rule "Decr 35%" becomes Falcon's "25% Off". Falcon's special_price (~0.751 x price on almost
-- every SKU) only matters where it is BELOW the rounded rule price — 1 SKU on 2026-11-24 (5185:
-- 13.82 vs 14.70); those go onto the children / simples (CDR keeps specials on children too).
-- Products Falcon does not price (no SKU or empty price) are disabled, as they are not sold on Falcon.
-- Idempotent. Needs a reindex of catalogrule / price afterwards.

SET @price_attr  = (SELECT attribute_id FROM eav_attribute WHERE attribute_code = 'price' AND entity_type_id = 4);
SET @status_attr = (SELECT attribute_id FROM eav_attribute WHERE attribute_code = 'status' AND entity_type_id = 4);

DROP TEMPORARY TABLE IF EXISTS tmp_falcon_price;
CREATE TEMPORARY TABLE tmp_falcon_price (sku VARCHAR(64) PRIMARY KEY, price DECIMAL(20,6) NOT NULL)
  CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci
  SELECT sku, MAX(price) AS price FROM falcon_ref.products WHERE price IS NOT NULL AND price > 0 GROUP BY sku;

-- target product -> Falcon price
DROP TEMPORARY TABLE IF EXISTS tmp_price_target;
CREATE TEMPORARY TABLE tmp_price_target (entity_id INT UNSIGNED PRIMARY KEY, price DECIMAL(20,6) NOT NULL);
-- configurables
INSERT INTO tmp_price_target
  SELECT e.entity_id, f.price FROM catalog_product_entity e JOIN tmp_falcon_price f ON f.sku = e.sku
  WHERE e.type_id = 'configurable';
-- their fitment children
INSERT IGNORE INTO tmp_price_target
  SELECT l.product_id, f.price FROM catalog_product_super_link l
  JOIN catalog_product_entity p ON p.entity_id = l.parent_id
  JOIN tmp_falcon_price f ON f.sku = p.sku;
-- standalone simples (not a child of any configurable)
INSERT IGNORE INTO tmp_price_target
  SELECT e.entity_id, f.price FROM catalog_product_entity e JOIN tmp_falcon_price f ON f.sku = e.sku
  LEFT JOIN catalog_product_super_link l ON l.product_id = e.entity_id
  WHERE e.type_id = 'simple' AND l.link_id IS NULL;

-- write: update existing price rows, add missing ones for children / simples (configurables keep
-- "no row" when CDR had none — their price comes from the children)
UPDATE catalog_product_entity_decimal d JOIN tmp_price_target t ON t.entity_id = d.entity_id
SET d.value = t.price
WHERE d.attribute_id = @price_attr AND d.store_id = 0;

INSERT INTO catalog_product_entity_decimal (attribute_id, store_id, entity_id, value)
  SELECT @price_attr, 0, t.entity_id, t.price FROM tmp_price_target t
  JOIN catalog_product_entity e ON e.entity_id = t.entity_id AND e.type_id = 'simple'
  LEFT JOIN catalog_product_entity_decimal d ON d.entity_id = t.entity_id AND d.attribute_id = @price_attr AND d.store_id = 0
  WHERE d.value_id IS NULL;

-- no store-level price overrides (price scope is global)
DELETE FROM catalog_product_entity_decimal WHERE attribute_id = @price_attr AND store_id <> 0;

-- Falcon special prices that beat the 25% rule -> fitment children and standalone simples
-- (parents carry no price in CDR). The CDR dump has no special_price rows at all.
SET @special_attr      = (SELECT attribute_id FROM eav_attribute WHERE attribute_code = 'special_price' AND entity_type_id = 4);
SET @special_from_attr = (SELECT attribute_id FROM eav_attribute WHERE attribute_code = 'special_from_date' AND entity_type_id = 4);
DROP TEMPORARY TABLE IF EXISTS tmp_falcon_special;
CREATE TEMPORARY TABLE tmp_falcon_special (sku VARCHAR(64) PRIMARY KEY, special DECIMAL(20,6) NOT NULL, special_from DATETIME NULL)
  CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci
  SELECT sku, MIN(special_price) AS special, MIN(special_from) AS special_from FROM falcon_ref.products
  WHERE price > 0 AND special_price > 0 AND special_price < ROUND(price * 0.75, 2)
    AND (special_to IS NULL OR special_to >= CURDATE())
  GROUP BY sku;
DROP TEMPORARY TABLE IF EXISTS tmp_special_target;
CREATE TEMPORARY TABLE tmp_special_target (entity_id INT UNSIGNED PRIMARY KEY, special DECIMAL(20,6) NOT NULL, special_from DATETIME NULL);
INSERT IGNORE INTO tmp_special_target
  SELECT l.product_id, s.special, s.special_from FROM tmp_falcon_special s
  JOIN catalog_product_entity p ON p.sku = s.sku AND p.type_id = 'configurable'
  JOIN catalog_product_super_link l ON l.parent_id = p.entity_id;
INSERT IGNORE INTO tmp_special_target
  SELECT e.entity_id, s.special, s.special_from FROM tmp_falcon_special s
  JOIN catalog_product_entity e ON e.sku = s.sku AND e.type_id = 'simple'
  LEFT JOIN catalog_product_super_link l ON l.product_id = e.entity_id
  WHERE l.link_id IS NULL;
INSERT INTO catalog_product_entity_decimal (attribute_id, store_id, entity_id, value)
  SELECT @special_attr, 0, entity_id, special FROM tmp_special_target
ON DUPLICATE KEY UPDATE value = VALUES(value);
INSERT INTO catalog_product_entity_datetime (attribute_id, store_id, entity_id, value)
  SELECT @special_from_attr, 0, entity_id, special_from FROM tmp_special_target WHERE special_from IS NOT NULL
ON DUPLICATE KEY UPDATE value = VALUES(value);

-- products without a Falcon price: disable the configurable (children are invisible anyway)
DROP TEMPORARY TABLE IF EXISTS tmp_unpriced;
CREATE TEMPORARY TABLE tmp_unpriced (entity_id INT UNSIGNED PRIMARY KEY)
  SELECT e.entity_id FROM catalog_product_entity e
  LEFT JOIN tmp_price_target t ON t.entity_id = e.entity_id
  LEFT JOIN catalog_product_super_link l ON l.product_id = e.entity_id
  WHERE t.entity_id IS NULL AND (e.type_id = 'configurable' OR l.link_id IS NULL);
DELETE d FROM catalog_product_entity_int d JOIN tmp_unpriced u ON u.entity_id = d.entity_id
  WHERE d.attribute_id = @status_attr AND d.store_id <> 0;
INSERT INTO catalog_product_entity_int (attribute_id, store_id, entity_id, value)
  SELECT @status_attr, 0, entity_id, 2 FROM tmp_unpriced
ON DUPLICATE KEY UPDATE value = 2;

-- catalog rule: CDR "Decr 35%" -> Falcon "25% Off" (website 1, all products)
UPDATE catalogrule SET name = '25% Off', description = 'Falcon: 25% off every product',
  discount_amount = 25, from_date = '2019-11-21', to_date = '2027-09-01'
WHERE rule_id = 3;

-- Only NOT LOGGED IN (0) + General (1): every Falcon customer is General, and Wholesale/Retailer
-- are unused. Each group multiplies the rule index: with 4 groups over 4.7M products the rule
-- reindex needs >6 GB of PHP memory and catalogrule_product(_price) is ~4.7 GB of data (CDR dump),
-- rebuilt in full every night by catalogrule_apply_all. Two groups halve all of that.
DELETE FROM catalogrule_customer_group WHERE rule_id = 3 AND customer_group_id NOT IN (0, 1);
INSERT IGNORE INTO catalogrule_customer_group (rule_id, customer_group_id) VALUES (3, 0), (3, 1);

-- report
SELECT 'priced configurables' k, COUNT(*) n FROM tmp_price_target t JOIN catalog_product_entity e ON e.entity_id = t.entity_id AND e.type_id = 'configurable'
UNION ALL SELECT 'priced simples (children + standalone)', COUNT(*) FROM tmp_price_target t JOIN catalog_product_entity e ON e.entity_id = t.entity_id AND e.type_id = 'simple'
UNION ALL SELECT 'disabled: no Falcon price', COUNT(*) FROM tmp_unpriced
UNION ALL SELECT 'special price below rule (children + simples)', COUNT(*) FROM tmp_special_target
UNION ALL SELECT 'children whose price differs from parent', COUNT(*) FROM catalog_product_super_link l
  JOIN catalog_product_entity_decimal dc ON dc.entity_id = l.product_id AND dc.attribute_id = @price_attr AND dc.store_id = 0
  JOIN tmp_price_target tp ON tp.entity_id = l.parent_id
  WHERE dc.value <> tp.price;

DROP TEMPORARY TABLE tmp_falcon_price;
DROP TEMPORARY TABLE tmp_price_target;
DROP TEMPORARY TABLE tmp_unpriced;
DROP TEMPORARY TABLE tmp_falcon_special;
DROP TEMPORARY TABLE tmp_special_target;
