-- Falcon DB build, step 70: DBC brand left in CDR's CMS blocks (Stage 4.1).
-- Product description blocks (pads, rotors, bearings, drums) still say "DBC ..." -> "Falcon ...";
-- the footer block shows DBC's logo (a rendition that no longer exists) -> Falcon logo.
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

-- check: no active block keeps DBC
SELECT block_id, identifier FROM cms_block WHERE is_active = 1 AND content REGEXP BINARY 'DBC';
