-- Falcon DB build, step 20: Falcon store identity on top of the CDR engine.
-- Values come from Falcon prod (dev copy 2026-11-19): US store in Bay Harbor Islands, FL, USD.
-- Session variables (set by build.sh):
--   @falcon_email  - sender / contact address of Falcon (client to confirm)
-- Idempotent.

-- Website / store names
UPDATE store_website SET name = 'Falcon' WHERE website_id = 1;

-- Helper: drop website/store overrides so the default scope rules everywhere
DELETE FROM core_config_data WHERE scope <> 'default' AND (
     path LIKE 'currency/options/%'
  OR path LIKE 'general/country/%'
  OR path LIKE 'general/store_information/%'
  OR path LIKE 'shipping/origin/%'
  OR path LIKE 'trans_email/%'
  OR path IN ('design/head/default_description', 'design/header/logo_alt')
);

INSERT INTO core_config_data (scope, scope_id, path, value) VALUES
  -- currency: Falcon sells in USD
  ('default', 0, 'currency/options/base', 'USD'),
  ('default', 0, 'currency/options/default', 'USD'),
  ('default', 0, 'currency/options/allow', 'USD'),
  -- countries: US only
  ('default', 0, 'general/country/default', 'US'),
  ('default', 0, 'general/country/allow', 'US'),
  ('default', 0, 'general/locale/code', 'en_US'),
  ('default', 0, 'general/locale/timezone', 'America/New_York'),
  ('default', 0, 'tax/defaults/country', 'US'),
  -- store information (phone: client to provide)
  ('default', 0, 'general/store_information/name', 'Falcon Performance Brakes'),
  ('default', 0, 'general/store_information/phone', NULL),
  ('default', 0, 'general/store_information/country_id', 'US'),
  ('default', 0, 'general/store_information/region_id', '18'),
  ('default', 0, 'general/store_information/postcode', '33154'),
  ('default', 0, 'general/store_information/city', 'Bay Harbor Islands'),
  ('default', 0, 'general/store_information/street_line1', '1170 101st Street'),
  ('default', 0, 'general/store_information/street_line2', NULL),
  -- shipping origin (carrier rates are calculated from it)
  ('default', 0, 'shipping/origin/country_id', 'US'),
  ('default', 0, 'shipping/origin/region_id', '18'),
  ('default', 0, 'shipping/origin/postcode', '33154'),
  ('default', 0, 'shipping/origin/city', 'Bay Harbor Islands'),
  ('default', 0, 'shipping/origin/street_line1', '1170 101st Street'),
  ('default', 0, 'shipping/origin/street_line2', NULL),
  -- mail identities: no CDR / DBC addresses, no copies to CDR
  ('default', 0, 'trans_email/ident_general/email', @falcon_email),
  ('default', 0, 'trans_email/ident_general/name', 'Falcon Performance Brakes'),
  ('default', 0, 'trans_email/ident_sales/email', @falcon_email),
  ('default', 0, 'trans_email/ident_sales/name', 'Falcon Sales'),
  ('default', 0, 'trans_email/ident_support/email', @falcon_email),
  ('default', 0, 'trans_email/ident_support/name', 'Falcon Support'),
  ('default', 0, 'trans_email/ident_custom1/email', @falcon_email),
  ('default', 0, 'trans_email/ident_custom1/name', 'Falcon Performance Brakes'),
  ('default', 0, 'trans_email/ident_custom2/email', @falcon_email),
  ('default', 0, 'trans_email/ident_custom2/name', 'Falcon Performance Brakes'),
  ('default', 0, 'contact/email/recipient_email', @falcon_email),
  ('default', 0, 'orderemail/email/recipient_email', @falcon_email),
  -- head / footer basics (full texts are stage 4)
  ('default', 0, 'design/head/default_title', 'FalconBrakes.com'),
  ('default', 0, 'design/head/default_keywords', NULL),
  ('default', 0, 'design/head/default_description', 'Falcon Performance Brakes: brake rotors, brake pads and complete brake kits matched to your vehicle, shipped across the USA.'),
  ('default', 0, 'design/header/logo_alt', 'Falcon Performance Brakes'),
  ('default', 0, 'design/footer/copyright', '© 2026 Falcon Performance Brakes. All rights reserved.')
ON DUPLICATE KEY UPDATE value = VALUES(value);

UPDATE core_config_data SET value = 'Falcon'
WHERE path = 'design/head/default_title' AND scope = 'stores' AND scope_id = 1;
UPDATE core_config_data SET value = '© 2026 Falcon Performance Brakes. All rights reserved.'
WHERE path = 'design/footer/copyright' AND scope <> 'default';

-- No order / invoice / shipment copies to CDR or DBC inboxes
UPDATE core_config_data SET value = NULL
WHERE path LIKE 'sales_email/%/copy_to' OR path = 'checkout/payment_failed/copy_to';

-- Order confirmation: the full Magento template (addresses, payment, shipping, prices, totals) as on Falcon
-- prod. CDR points it at DB template 22 (Thanking_Catalog "cross_email_template": items and qty only).
DELETE FROM core_config_data
WHERE path IN ('sales_email/order/template', 'sales_email/order/guest_template');

-- Orders, emails, invoices: one grand total line, like the cart; no "Tax $0.00" row in the cart
-- (US store, no tax charged)
INSERT INTO core_config_data (scope, scope_id, path, value) VALUES
  ('default', 0, 'tax/sales_display/grandtotal', '0'),
  ('default', 0, 'tax/cart_display/zero_tax', '0')
ON DUPLICATE KEY UPDATE value = VALUES(value);
