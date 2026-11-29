-- Falcon DB build, step 22: US shipping methods as promised on the Falcon shipping page
-- (/shipping-info: "Rates apply to the contiguous United States"):
--   Standard   3-7 business days   free over $100, $8.99 under $100   -> tablerate (order subtotal after discounts)
--   Expedited  2-3 business days   $14.99 per order                   -> magelab_expedited (Magelab_ShippingRates)
--   Overnight  1 business day      $29.99 per order                   -> flatrate
-- CDR's Canadian / international carriers are switched off: Canada Post Next Day (tablerate by qty, CA),
-- Expedited Shipping CA/VN $59.99 (flatrate), International Flat Rate $250 (flatrate2), Free Shipping
-- (replaced by the Standard table), Iwmart "Regular Shipping Fee" $229.99 (remote Canadian provinces).
-- flatrate3..5 rows are leftovers of an old multi-flat-rate extension that is not in the CDR code: removed.
-- Idempotent.

DELETE FROM core_config_data WHERE scope <> 'default' AND path LIKE 'carriers/%';
DELETE FROM core_config_data WHERE path REGEXP '^carriers/flatrate[3-5]/';

INSERT INTO core_config_data (scope, scope_id, path, value) VALUES
  -- Standard
  ('default', 0, 'carriers/tablerate/active', '1'),
  ('default', 0, 'carriers/tablerate/title', 'Standard'),
  ('default', 0, 'carriers/tablerate/name', '3-7 business days'),
  ('default', 0, 'carriers/tablerate/condition_name', 'package_value_with_discount'),
  ('default', 0, 'carriers/tablerate/handling_type', 'F'),
  ('default', 0, 'carriers/tablerate/handling_fee', NULL),
  ('default', 0, 'carriers/tablerate/sallowspecific', '1'),
  ('default', 0, 'carriers/tablerate/specificcountry', 'US'),
  ('default', 0, 'carriers/tablerate/showmethod', '0'),
  ('default', 0, 'carriers/tablerate/sort_order', '1'),
  -- Expedited
  ('default', 0, 'carriers/magelab_expedited/active', '1'),
  ('default', 0, 'carriers/magelab_expedited/title', 'Expedited'),
  ('default', 0, 'carriers/magelab_expedited/name', '2-3 business days'),
  ('default', 0, 'carriers/magelab_expedited/type', 'O'),
  ('default', 0, 'carriers/magelab_expedited/price', '14.99'),
  ('default', 0, 'carriers/magelab_expedited/sallowspecific', '1'),
  ('default', 0, 'carriers/magelab_expedited/specificcountry', 'US'),
  ('default', 0, 'carriers/magelab_expedited/showmethod', '0'),
  ('default', 0, 'carriers/magelab_expedited/sort_order', '2'),
  -- Overnight
  ('default', 0, 'carriers/flatrate/active', '1'),
  ('default', 0, 'carriers/flatrate/title', 'Overnight'),
  ('default', 0, 'carriers/flatrate/name', '1 business day'),
  ('default', 0, 'carriers/flatrate/type', 'O'),
  ('default', 0, 'carriers/flatrate/price', '29.99'),
  ('default', 0, 'carriers/flatrate/handling_fee', NULL),
  ('default', 0, 'carriers/flatrate/sallowspecific', '1'),
  ('default', 0, 'carriers/flatrate/specificcountry', 'US'),
  ('default', 0, 'carriers/flatrate/showmethod', '0'),
  ('default', 0, 'carriers/flatrate/sort_order', '3'),
  -- off
  ('default', 0, 'carriers/freeshipping/active', '0'),
  ('default', 0, 'carriers/flatrate2/active', '0'),
  ('default', 0, 'carriers/iwmart_custom_flat_rate/active', '0'),
  ('default', 0, 'carriers/chcanpost2module/active', '0'),
  ('default', 0, 'carriers/ups/active', '0'),
  ('default', 0, 'carriers/usps/active', '0'),
  ('default', 0, 'carriers/fedex/active', '0'),
  ('default', 0, 'carriers/dhl/active', '0'),
  ('default', 0, 'carriers/shipstation/active', '0')
ON DUPLICATE KEY UPDATE value = VALUES(value);

-- Standard rate table (website 1, whole US): $8.99 from $0, free from $100
DELETE FROM shipping_tablerate WHERE website_id = 1;
INSERT INTO shipping_tablerate
  (website_id, dest_country_id, dest_region_id, dest_zip, condition_name, condition_value, price, cost)
VALUES
  (1, 'US', 0, '*', 'package_value_with_discount', 0.0000, 8.99, 0.0000),
  (1, 'US', 0, '*', 'package_value_with_discount', 100.0000, 0.00, 0.0000);
