-- Falcon DB build, step 68: checkout Terms and Conditions and the invoice PDF address are Falcon's, not CDR's.
-- CDR's checkout disclaimer (agreement 1, required checkbox) talked about provinces, free shipping "before tax",
-- coating time and no refunds except damaged parts. Falcon text: US shipping as on the Shipping page (rates of 2026-12-04),
-- 30-day returns (client, 2026-11-27). Final wording is the client's call: edit it in Stores > Terms and Conditions.
-- The invoice PDF header had no address (sales/identity/address empty); the PDF logo is uploaded in the admin
-- (Stores > Configuration > Sales > Invoice and Packing Slip Design), it is a media file.
-- After applying: flush the cache. Idempotent.

UPDATE checkout_agreement
SET content = CONCAT_WS('\n',
        '1) Standard shipping is free within the US on orders over $100; under $100 it is $19.99.',
        '2) Orders ship within 5-7 business days with Standard and 3-5 business days with Expedited ($39.99; order before 1 PM EST). Overnight shipping is not offered.',
        '3) The order confirmation and invoice are emailed right after your purchase (please check your spam folder).',
        '4) A tracking number is emailed once your order ships.',
        '5) Please check that the vehicle shown with each item matches your vehicle. If you need help with fitment, contact us before ordering.',
        '6) Unused parts in their original packaging can be returned within 30 days of delivery.',
        '7) Our full Terms and Conditions, Returns & Warranty and Privacy Policy are linked at the bottom of every page.'),
    checkbox_text = 'I agree to the Terms and Conditions',
    is_html = 0
WHERE agreement_id = 1 AND name = 'checkout_disclaimer';

INSERT INTO core_config_data (scope, scope_id, path, value) VALUES
  ('default', 0, 'sales/identity/address',
   'Falcon Performance Brakes\n1170 101st Street\nBay Harbor Islands, FL 33154\nUnited States')
ON DUPLICATE KEY UPDATE value = VALUES(value);

-- check: no CDR wording left in the agreement
SELECT agreement_id, content REGEXP 'province|before tax|REFUDED' AS cdr_text, LEFT(content, 80) AS starts
FROM checkout_agreement;
