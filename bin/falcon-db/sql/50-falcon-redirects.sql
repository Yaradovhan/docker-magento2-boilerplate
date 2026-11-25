-- Falcon DB build, step 50: 301s for the old Falcon URLs that the CDR database does not cover.
-- Source: falcon_ref.url_rewrite = every Falcon URL (282,616 on 2026-11-23, store 1). Falcon had no custom
-- 301s of its own, so this list is complete.
--
-- Most of them already work in CDR (2026-11-24): make / model pages are live virtual pages on the same
-- paths, year / trim pages have CDR 301s to the model page, products have CDR 301s to the product with the
-- same SKU. A Falcon URL is "dead" when it resolves to nothing, or its CDR 301 lands on a page that 404s:
--   * 20 CMS shortcut pages of the abandoned 2026 Falcon theme (login, account/*, returns, ...) -> fixed map;
--   * products: SKUs Falcon does not price (disabled by step 30, or missing in CDR) and the standalone
--     pads / bearings that CDR keeps "Not Visible Individually" -> the collection category of the same
--     product line (categories of CDR products with the same SKU prefix and suffix, e.g. G-...-KCAL ->
--     g3000-brake-kits), like CDR's own 301s for the generic pads SM / OEF / CARB / KEV;
--   * vehicle pages (none today) -> the model page, else the make page.
-- Dead CDR 301 rows are retargeted, missing ones are added as custom 301s (description 'Falcon 301').
-- Idempotent (own rows are dropped first). Run after step 30 (product status). Check: build.sh check.

SET @status_attr = (SELECT attribute_id FROM eav_attribute WHERE attribute_code = 'status' AND entity_type_id = 4);
SET @vis_attr    = (SELECT attribute_id FROM eav_attribute WHERE attribute_code = 'visibility' AND entity_type_id = 4);
SET @cat_active  = (SELECT attribute_id FROM eav_attribute WHERE attribute_code = 'is_active' AND entity_type_id = 3);

DELETE FROM url_rewrite WHERE description = 'Falcon 301' AND store_id = 1;

-- old Falcon URLs
DROP TEMPORARY TABLE IF EXISTS tmp_old;
CREATE TEMPORARY TABLE tmp_old (request_path VARCHAR(255) PRIMARY KEY, entity_type VARCHAR(32) NOT NULL, sku VARCHAR(64) NULL)
  CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci;
INSERT IGNORE INTO tmp_old
  SELECT f.request_path, f.entity_type, p.sku FROM falcon_ref.url_rewrite f
  LEFT JOIN falcon_ref.products p ON f.entity_type = 'product' AND p.entity_id = f.entity_id
  WHERE f.store_id = 1;

-- how each resolves in this database: own row (r0), one CDR 301 hop (r1), virtual page
DROP TEMPORARY TABLE IF EXISTS tmp_resolved;
CREATE TEMPORARY TABLE tmp_resolved (
  request_path VARCHAR(255) PRIMARY KEY, entity_type VARCHAR(32) NOT NULL, sku VARCHAR(64) NULL,
  row_id INT UNSIGNED NULL, row_custom TINYINT NULL, final_type VARCHAR(32) NULL, final_id INT UNSIGNED NULL,
  vpage_active SMALLINT NULL, chain TINYINT NOT NULL DEFAULT 0, alive TINYINT NOT NULL DEFAULT 0
) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci;
INSERT INTO tmp_resolved (request_path, entity_type, sku, row_id, row_custom, final_type, final_id, vpage_active, chain)
  SELECT o.request_path, o.entity_type, o.sku, r0.url_rewrite_id, r0.entity_type = 'custom',
         IF(r0.redirect_type = 0, r0.entity_type, r1.entity_type),
         IF(r0.redirect_type = 0, r0.entity_id, r1.entity_id),
         COALESCE(vp0.is_active, vp1.is_active),
         COALESCE(r1.redirect_type > 0, 0)
  FROM tmp_old o
  LEFT JOIN url_rewrite r0 ON r0.request_path = o.request_path AND r0.store_id = 1
  LEFT JOIN url_rewrite r1 ON r0.redirect_type > 0 AND r1.request_path = r0.target_path AND r1.store_id = 1
  LEFT JOIN magelab_automotive_virtual_page vp0 ON r0.url_rewrite_id IS NULL AND vp0.request_path = o.request_path
  LEFT JOIN magelab_automotive_virtual_page vp1 ON r0.redirect_type > 0 AND r1.url_rewrite_id IS NULL AND vp1.request_path = r0.target_path;

UPDATE tmp_resolved t SET t.alive = CASE
  WHEN t.chain = 1 THEN 1                                   -- CDR's own 301 -> 301: reported, not ours to fix
  WHEN t.final_type IS NULL THEN COALESCE(t.vpage_active = 1, 0) OR t.request_path IN ('garage')   -- native route
  WHEN t.final_type = 'product' THEN EXISTS (
         SELECT 1 FROM catalog_product_entity_int s
         LEFT JOIN catalog_product_entity_int s1 ON s1.entity_id = s.entity_id AND s1.attribute_id = @status_attr AND s1.store_id = 1
         JOIN catalog_product_entity_int v ON v.entity_id = s.entity_id AND v.attribute_id = @vis_attr AND v.store_id = 0
         LEFT JOIN catalog_product_entity_int v1 ON v1.entity_id = s.entity_id AND v1.attribute_id = @vis_attr AND v1.store_id = 1
         WHERE s.entity_id = t.final_id AND s.attribute_id = @status_attr AND s.store_id = 0
           AND COALESCE(s1.value, s.value) = 1 AND COALESCE(v1.value, v.value) <> 1)
  WHEN t.final_type = 'category' THEN EXISTS (
         SELECT 1 FROM catalog_category_entity_int a WHERE a.entity_id = t.final_id AND a.attribute_id = @cat_active
           AND a.store_id = 0 AND a.value = 1)
  -- 2 = CDR's own rewrite of an inactive CMS page (the '*-back' copies, inactive on Falcon too): 404 stays
  WHEN t.final_type = 'cms-page' THEN IF(EXISTS (SELECT 1 FROM cms_page c WHERE c.page_id = t.final_id AND c.is_active = 1), 1,
                                         IF(t.row_custom = 0, 2, 0))
  ELSE 1 END;

-- targets for dead URLs
DROP TEMPORARY TABLE IF EXISTS tmp_dead;
CREATE TEMPORARY TABLE tmp_dead (
  request_path VARCHAR(255) PRIMARY KEY, entity_type VARCHAR(32) NOT NULL, sku VARCHAR(64) NULL,
  row_id INT UNSIGNED NULL, row_custom TINYINT NULL, target VARCHAR(255) NULL
) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci
  SELECT request_path, entity_type, sku, row_id, row_custom, CAST(NULL AS CHAR(255)) target FROM tmp_resolved WHERE alive = 0;

-- CMS shortcut pages of the abandoned Falcon theme -> native Magento routes / CDR pages
DROP TEMPORARY TABLE IF EXISTS tmp_cms_map;
CREATE TEMPORARY TABLE tmp_cms_map (old_path VARCHAR(255) PRIMARY KEY, target VARCHAR(255) NOT NULL) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci;
INSERT INTO tmp_cms_map VALUES
  ('login', 'customer/account/login'), ('register', 'customer/account/create'),
  ('forgot-password', 'customer/account/forgotpassword'), ('account', 'customer/account'),
  ('account/orders', 'sales/order/history'), ('account/wishlist', 'wishlist'),
  ('account/address-book', 'customer/address'), ('account/password', 'customer/account/edit'),
  ('account/reviews', 'review/customer'), ('account/subscriptions', 'newsletter/manage'),
  ('cart', 'checkout/cart'),
  ('returns', 'return-exchange-warranty-policy'), ('warranty', 'return-exchange-warranty-policy'),
  ('terms', 'terms-and-conditions'), ('shipping-info', 'shipping-information'), ('faq', 'customer-service'),
  ('performance-brakes', 'collections.html'),
  ('performance-brakes/xdb', 'collections/brake-rotors/cross-drilled-rotors.html'),
  ('performance-brakes/black-kote', 'collections/brake-rotors/coated-rotors.html');
UPDATE tmp_dead d JOIN tmp_cms_map m ON m.old_path = d.request_path SET d.target = m.target;
-- Falcon home page duplicates (home-page-<hash>) -> home
UPDATE tmp_dead SET target = '' WHERE target IS NULL AND entity_type = 'cms-page' AND request_path LIKE 'home-page%';

-- products -> collection category of the same product line
DROP TEMPORARY TABLE IF EXISTS tmp_cat;
CREATE TEMPORARY TABLE tmp_cat (category_id INT UNSIGNED PRIMARY KEY, level INT NOT NULL, size INT NOT NULL, path VARCHAR(255) NOT NULL)
  CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci
  SELECT ce.entity_id category_id, ce.level, COUNT(cp.product_id) size, u.request_path path
  FROM catalog_category_entity ce
  JOIN catalog_category_entity_int a ON a.entity_id = ce.entity_id AND a.attribute_id = @cat_active AND a.store_id = 0 AND a.value = 1
  JOIN url_rewrite u ON u.entity_type = 'category' AND u.entity_id = ce.entity_id AND u.redirect_type = 0 AND u.store_id = 1
  LEFT JOIN catalog_category_product cp ON cp.category_id = ce.entity_id
  WHERE ce.level >= 3
  GROUP BY ce.entity_id, ce.level, u.request_path;

DROP TEMPORARY TABLE IF EXISTS tmp_pat;
CREATE TEMPORARY TABLE tmp_pat (pre VARCHAR(64) NOT NULL, suf VARCHAR(64) NOT NULL, PRIMARY KEY (pre, suf)) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci
  SELECT DISTINCT SUBSTRING_INDEX(sku, '-', 1) pre, SUBSTRING_INDEX(sku, '-', -1) suf FROM tmp_dead
  WHERE entity_type = 'product' AND target IS NULL AND sku IS NOT NULL;

-- CDR parents and standalone products (fitment children are '-FIT-' SKUs) with the same prefix + suffix
DROP TEMPORARY TABLE IF EXISTS tmp_pat_cat;
CREATE TEMPORARY TABLE tmp_pat_cat (pre VARCHAR(64) NOT NULL, suf VARCHAR(64) NOT NULL, path VARCHAR(255) NOT NULL, rn INT NOT NULL, KEY (pre, suf, rn))
  CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci
  SELECT pre, suf, path, ROW_NUMBER() OVER (PARTITION BY pre, suf ORDER BY siblings DESC, level DESC, size ASC) rn
  FROM (
    SELECT p.pre, p.suf, c.path, c.level, c.size, COUNT(*) siblings
    FROM tmp_pat p
    JOIN catalog_product_entity e ON e.sku LIKE CONCAT(p.pre, '%') AND e.sku NOT LIKE '%-FIT-%'
      AND SUBSTRING_INDEX(e.sku, '-', 1) = p.pre AND SUBSTRING_INDEX(e.sku, '-', -1) = p.suf
    JOIN catalog_category_product cp ON cp.product_id = e.entity_id
    JOIN tmp_cat c ON c.category_id = cp.category_id
    GROUP BY p.pre, p.suf, c.path, c.level, c.size
  ) x;

UPDATE tmp_dead d JOIN tmp_pat_cat pc ON pc.pre = SUBSTRING_INDEX(d.sku, '-', 1) AND pc.suf = SUBSTRING_INDEX(d.sku, '-', -1) AND pc.rn = 1
SET d.target = pc.path WHERE d.entity_type = 'product' AND d.target IS NULL;
UPDATE tmp_dead SET target = 'collections.html' WHERE entity_type = 'product' AND target IS NULL;

-- vehicle pages -> model page, else make page
UPDATE tmp_dead d
LEFT JOIN magelab_automotive_virtual_page m ON d.request_path LIKE '%/%/%' AND m.is_active = 1
  AND m.request_path = CONCAT(SUBSTRING_INDEX(d.request_path, '/', 2), '.html')
LEFT JOIN magelab_automotive_virtual_page k ON d.request_path LIKE '%/%' AND k.is_active = 1
  AND k.request_path = CONCAT(SUBSTRING_INDEX(d.request_path, '/', 1), '.html')
SET d.target = COALESCE(m.request_path, k.request_path)
WHERE d.entity_type = 'category' AND d.target IS NULL;

-- write: retarget dead CDR 301s, add the missing ones. Other system rewrites (product / category rows that
-- Magento regenerates) are left alone and counted as NOT FIXED in the report.
UPDATE url_rewrite u JOIN tmp_dead d ON d.row_id = u.url_rewrite_id
SET u.target_path = d.target, u.redirect_type = 301, u.description = 'Falcon 301'
WHERE d.row_custom = 1 AND d.target IS NOT NULL;
INSERT INTO url_rewrite (entity_type, entity_id, request_path, target_path, redirect_type, store_id, description, is_autogenerated, metadata)
  SELECT 'custom', 0, request_path, target, 301, 1, 'Falcon 301', 0, NULL FROM tmp_dead WHERE row_id IS NULL AND target IS NOT NULL;

-- report
SELECT 'old Falcon URLs' k, COUNT(*) n FROM tmp_resolved
UNION ALL SELECT 'work as they are', SUM(alive = 1) FROM tmp_resolved
UNION ALL SELECT 'inactive CMS page, 404 as on Falcon', SUM(alive = 2) FROM tmp_resolved
UNION ALL SELECT 'CDR 301 -> 301 chains (not ours)', SUM(chain) FROM tmp_resolved
UNION ALL SELECT 'dead: CDR 301 retargeted', COALESCE(SUM(row_custom = 1 AND target IS NOT NULL), 0) FROM tmp_dead
UNION ALL SELECT 'dead: 301 added', COALESCE(SUM(row_id IS NULL AND target IS NOT NULL), 0) FROM tmp_dead
UNION ALL SELECT 'dead: NOT FIXED', COALESCE(SUM(target IS NULL OR row_custom = 0), 0) FROM tmp_dead;
SELECT entity_type, IF(target = '', '(home)', target) target, COUNT(*) n FROM tmp_dead GROUP BY 1, 2 ORDER BY 1, 3 DESC, 2;

DROP TEMPORARY TABLE tmp_old;
DROP TEMPORARY TABLE tmp_resolved;
DROP TEMPORARY TABLE tmp_dead;
DROP TEMPORARY TABLE tmp_cms_map;
DROP TEMPORARY TABLE tmp_cat;
DROP TEMPORARY TABLE tmp_pat;
DROP TEMPORARY TABLE tmp_pat_cat;
