-- Falcon DB build, step 25: Falcon theme (Magelab/falcon, child of Magelab/cdr) on the storefront.
-- The theme row is registered here, not left to setup:upgrade: the deploy builds static content
-- BEFORE setup:upgrade, and with a DB Magento builds only themes already in the `theme` table, so a
-- theme shipped for the first time would deploy without CSS.
-- After applying: reindex design_config_grid and flush the cache.
-- Idempotent.

INSERT INTO theme (parent_id, theme_path, theme_title, preview_image, is_featured, area, type, code)
SELECT p.theme_id, 'Magelab/falcon', 'Magelab Falcon', NULL, 0, 'frontend', 0, 'Magelab/falcon'
FROM theme p
WHERE p.area = 'frontend' AND p.theme_path = 'Magelab/cdr'
  AND NOT EXISTS (SELECT 1 FROM theme t WHERE t.area = 'frontend' AND t.theme_path = 'Magelab/falcon');

SET @falcon_theme = (SELECT theme_id FROM theme WHERE area = 'frontend' AND theme_path = 'Magelab/falcon');

-- one assignment for the whole store: default scope only
DELETE FROM core_config_data WHERE path = 'design/theme/theme_id' AND scope <> 'default';
INSERT INTO core_config_data (scope, scope_id, path, value)
VALUES ('default', 0, 'design/theme/theme_id', @falcon_theme)
ON DUPLICATE KEY UPDATE value = VALUES(value);

-- CDR's uploaded favicon / header logo / email logo: removed, so the Falcon theme files apply
-- (Magento_Theme/web/favicon.ico, web/images/logo-falcon.png, Magento_Email/web/logo_email.png)
DELETE FROM core_config_data
WHERE path IN ('design/head/shortcut_icon', 'design/header/logo_src', 'design/email/logo');

SELECT @falcon_theme AS falcon_theme_id,
       (SELECT GROUP_CONCAT(CONCAT(scope, '/', scope_id, '=', value)) FROM core_config_data
        WHERE path = 'design/theme/theme_id') AS assigned;
