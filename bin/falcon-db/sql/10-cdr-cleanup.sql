-- Falcon DB build, step 10: remove what belongs to CDR (keys, tracking, integrations, identity leaks).
-- Runs on a fresh copy of the CDR catalog produced by bin/falcon-db/cdr-dump-filter.py. Idempotent.
-- Session variables are not needed here.

-- ---------------------------------------------------------------------------
-- 1. Payment keys and accounts of CDR (Stripe live keys + automatic webhooks are the
--    dangerous ones: in Sep 2026 a copy with live keys re-pointed CDR's webhook).
-- ---------------------------------------------------------------------------
DELETE FROM core_config_data WHERE
     path LIKE 'payment/stripe%'
  OR path LIKE 'payment/radweb_stripe/%'
  OR path LIKE 'payment/hitpay/%'
  OR path LIKE 'payment/braintree%'
  OR path LIKE 'payment/vm/%'
  OR path LIKE 'payment_services/%'
  OR path LIKE 'payment/payment_services%'
  OR path LIKE 'payment/payment_methods/%'
  OR path LIKE 'services_connector/%'
  OR path LIKE 'paypal/%';

-- Explicitly off (module defaults are not trusted). Falcon's own payment comes in stage 3.
INSERT INTO core_config_data (scope, scope_id, path, value) VALUES
  ('default', 0, 'payment/stripe_payments/active', '0'),
  ('default', 0, 'payment/stripe_payments_advanced_configuration/automatic_webhooks_configuration', '0'),
  ('default', 0, 'payment/stripe_payments_subscriptions/active', '0'),
  ('default', 0, 'payment/stripe_payments_bank_transfers/active', '0'),
  ('default', 0, 'payment/payment_services/active', '0'),
  ('default', 0, 'payment/cashondelivery/active', '0'),
  ('default', 0, 'payment/hitpay/active', '0'),
  ('default', 0, 'payment/braintree/active', '0')
ON DUPLICATE KEY UPDATE value = VALUES(value);

-- ---------------------------------------------------------------------------
-- 2. Tracking and marketing integrations of CDR (GTM/GA4/Ads/Meta/Reddit/Klaviyo, feeds).
--    Falcon runs without tracking until the client sends its own IDs.
-- ---------------------------------------------------------------------------
DELETE FROM core_config_data WHERE
     path LIKE 'am_ga4/%'
  OR path LIKE 'google/analytics%'
  OR path LIKE 'google/adwords/%'
  OR path LIKE 'google/gtag/%'
  OR path LIKE 'google/googleshopping/%'
  OR path LIKE 'googleshopping/%'
  OR path LIKE 'cgoogleshopping/%'
  OR path LIKE 'mfgoogletagmanager/%'
  OR path LIKE 'md_redditpixel/%'
  OR path LIKE 'facebook_ads_toolbox/%'
  OR path LIKE 'facebook_adstoolbox/%'
  OR path LIKE 'mffacebookpixel/%'
  OR path LIKE 'klaviyo_reclaim_%'
  OR path LIKE 'analytics/%'
  OR path LIKE 'crontab/default/jobs/md_redditpixel/%';

INSERT INTO core_config_data (scope, scope_id, path, value) VALUES
  ('default', 0, 'am_ga4/general/enable', '0'),
  ('default', 0, 'am_ga4/adwords_conversion/enable', '0'),
  ('default', 0, 'am_ga4/adwords_remarketing/enable', '0'),
  ('default', 0, 'google/analytics/active', '0'),
  ('default', 0, 'google/adwords/active', '0'),
  ('default', 0, 'mfgoogletagmanager/general/enabled', '0'),
  ('default', 0, 'mfgoogletagmanager/web_container/enabled', '0'),
  ('default', 0, 'md_redditpixel/general/enabled', '0'),
  ('default', 0, 'mffacebookpixel/general/enabled', '0'),
  ('default', 0, 'klaviyo_reclaim_general/general/enable', '0'),
  ('default', 0, 'klaviyo_reclaim_consent_at_checkout/email_consent/is_active', '0'),
  ('default', 0, 'klaviyo_reclaim_consent_at_checkout/sms_consent/is_active', '0')
ON DUPLICATE KEY UPDATE value = VALUES(value);

TRUNCATE magedelight_redditpixel_pixel;
UPDATE amasty_feed_entity SET is_active = 0;

-- ---------------------------------------------------------------------------
-- 3. Mail transports, captcha and service keys bound to CDR's accounts/domain.
-- ---------------------------------------------------------------------------
DELETE FROM core_config_data WHERE
     path LIKE 'smtp/%'
  OR path LIKE 'smtppro/%'
  OR path LIKE 'free/module/%'
  OR path LIKE 'pixel_open_cloudflare_turnstile/%'
  OR path LIKE 'grecaptcha/%'
  OR path LIKE 'msp_securitysuite_recaptcha/%'
  OR path LIKE 'shipstation_general/%'
  OR path LIKE 'auctaneapi/%'
  OR path LIKE 'amasty_base/instance_registration/%'
  OR path LIKE 'twofactorauth/duo/%'
  OR path LIKE 'adobe_ims/%'
  OR path LIKE 'adobe_stock/%'
  OR path = 'onestepcheckout/general/api_key';

INSERT INTO core_config_data (scope, scope_id, path, value) VALUES
  ('default', 0, 'smtp/general/enabled', '0'),
  ('default', 0, 'pixel_open_cloudflare_turnstile/frontend/enabled', '0'),
  ('default', 0, 'pixel_open_cloudflare_turnstile/adminhtml/enabled', '0')
ON DUPLICATE KEY UPDATE value = VALUES(value);

-- ---------------------------------------------------------------------------
-- 4. Head / footer: strip CDR / DBC meta tags, verification tags and tracking scripts.
--    The CSS blocks (incl. the temporary PLP configurator styles) stay.
-- ---------------------------------------------------------------------------
UPDATE core_config_data SET value = TRIM(
    REGEXP_REPLACE(
      REGEXP_REPLACE(
        REGEXP_REPLACE(
          REGEXP_REPLACE(value, '(?s)<script\\b.*?</script>\\s*', ''),
        '(?s)<noscript\\b.*?</noscript>\\s*', ''),
      '<!--\\s*(End )?Google [^>]*-->\\s*', ''),
    '<meta\\b[^>]*>\\s*', ''))
WHERE path IN ('design/head/includes', 'design/footer/absolute_footer');
UPDATE core_config_data SET value = NULL
WHERE path IN ('design/head/includes', 'design/footer/absolute_footer') AND value = '';

-- ---------------------------------------------------------------------------
-- 5. Admin side: CDR admins are not copied (admin_user is empty); drop their
--    per-user roles and grid bookmarks. A new Falcon admin is created via CLI.
-- ---------------------------------------------------------------------------
DELETE FROM authorization_role WHERE role_type = 'U';
-- The built copy has no admin group and no ACL rules: a user created via admin:user:create gets
-- parent role 1 and the first login fails ("Parent Role id 1 does not exist"). Core "Administrators", full access.
INSERT INTO authorization_role (role_id, parent_id, tree_level, sort_order, role_type, user_id, user_type, role_name)
VALUES (1, 0, 1, 1, 'G', 0, '2', 'Administrators')
ON DUPLICATE KEY UPDATE parent_id = 0, tree_level = 1, role_type = 'G', user_id = 0, role_name = 'Administrators';
DELETE FROM authorization_rule WHERE role_id = 1;
INSERT INTO authorization_rule (role_id, resource_id, privileges, permission)
VALUES (1, 'Magento_Backend::all', NULL, 'allow');

-- ---------------------------------------------------------------------------
-- 6. Test products on CDR prod (parent + its fitment children) and their URLs.
-- ---------------------------------------------------------------------------
DROP TEMPORARY TABLE IF EXISTS tmp_test_products;
CREATE TEMPORARY TABLE tmp_test_products (entity_id INT UNSIGNED PRIMARY KEY)
  SELECT entity_id FROM catalog_product_entity WHERE sku LIKE 'test-sku%' OR sku LIKE 'test\\_sku%';
DELETE u FROM url_rewrite u JOIN tmp_test_products t ON u.entity_type = 'product' AND u.entity_id = t.entity_id;
DELETE e FROM catalog_product_entity e JOIN tmp_test_products t ON t.entity_id = e.entity_id;
DROP TEMPORARY TABLE tmp_test_products;
