-- Falcon DB build, step 70: DBC brand left in CDR's CMS blocks (Stage 4.1).
-- Product description blocks (pads, rotors, bearings, drums) still say "DBC ..." -> "Falcon ...";
-- the footer block shows DBC's logo (a rendition that no longer exists) -> Falcon logo;
-- the trust row's Canadian "No Duties / No Fee" -> "No Hidden Fees".
-- After applying: flush the cache. Idempotent.

-- bearings: "... O.E. configurations. DBC DBC" (stray words)
UPDATE cms_block SET content = REPLACE(content, ' DBC DBC</p>', '</p>') WHERE block_id = 39;

-- footer logo
UPDATE cms_block SET content = REPLACE(REPLACE(content,
    '{{media url=.renditions/wysiwyg/images/logo.png}}', '{{media url=wysiwyg/falcon-logo.png}}'),
    'alt="DBC Logo"', 'alt="Falcon Performance Brakes"')
WHERE identifier = 'footer';

-- brand name in description blocks
UPDATE cms_block SET content = REPLACE(content, 'DBC ', 'Falcon ')
WHERE block_id IN (13, 15, 16, 20, 22, 39, 40);

-- trust row (PDP block product_content, home cdr_home_trust): "No Duties / No Fee" was CDR's cross-border promise
-- (duties included when shipping from Canada); a US store shipping within the US -> "No Hidden Fees" (2026-12-06).
-- The PDP icons stay CDR's media PNGs (wysiwyg/Box_return_svg_3.png, free-delivery-truck-svgrepo-com_4.png,
-- no_FEE_2.png, price-tag-svgrepo-com_1__3.png): copy them to prod media at launch.
UPDATE cms_block SET content = REPLACE(content, 'No Duties / No Fee', 'No Hidden Fees')
WHERE identifier = 'product_content';
UPDATE cms_block SET content = REPLACE(content, 'No <span>Duties</span> / No <span>Fee</span>', 'No <span>Hidden</span> Fees')
WHERE identifier = 'cdr_home_trust';

-- check: no active block keeps DBC
SELECT block_id, identifier FROM cms_block WHERE is_active = 1 AND content REGEXP BINARY 'DBC|No Duties|No <span>Duties';
