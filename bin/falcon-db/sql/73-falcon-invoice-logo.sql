-- Falcon DB build, step 73: Falcon logo on the invoice / packing slip PDF and on printed orders (HTML).
-- CDR had no logo set (sales/identity/logo empty), so the PDF header was address-only.
-- The file is bin/falcon-db/media/sales/store/logo/default/falcon-invoice-logo.png (the theme's logo-falcon.png
-- flattened on white, RGB without alpha: Zend_Pdf draws it reliably); copy it to
-- pub/media/sales/store/logo/default/ before applying (dev: shared/pub/media; at launch: prod media).
-- Same value format as Stores > Configuration > Sales > Invoice and Packing Slip Design. Idempotent.

INSERT INTO core_config_data (scope, scope_id, path, value) VALUES
  ('default', 0, 'sales/identity/logo', 'default/falcon-invoice-logo.png'),
  ('default', 0, 'sales/identity/logo_html', 'default/falcon-invoice-logo.png')
ON DUPLICATE KEY UPDATE value = VALUES(value);

SELECT path, value FROM core_config_data WHERE path LIKE 'sales/identity/%';
