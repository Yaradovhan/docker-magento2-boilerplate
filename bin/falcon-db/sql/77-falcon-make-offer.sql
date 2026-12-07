-- Falcon DB build, step 77: Make an Offer on every product page (client, 2026-12-07: "Price Match / Offer ... on all
-- pages"). CDR's min_offer_price was 2000, so no Falcon product (about $100-$1,000) showed the button. 0 = every
-- product with a price; offers up to max_offer_percentage (10) below the shown price go to the cart at that price,
-- lower ones are only recorded (Iwmart_MakeAnOffer, admin grid). The price checks are server side (module code,
-- 2026-12-07). After applying: flush the cache. Idempotent.
DELETE FROM core_config_data WHERE path = 'settings/general/min_offer_price' AND scope <> 'default';
INSERT INTO core_config_data (scope, scope_id, path, value) VALUES ('default', 0, 'settings/general/min_offer_price', '0')
ON DUPLICATE KEY UPDATE value = VALUES(value);
SELECT path, value FROM core_config_data WHERE path LIKE 'settings/general/%';
