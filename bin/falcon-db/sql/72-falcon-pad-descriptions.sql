-- Falcon DB build, step 72: brake pad descriptions = Falcon's pad modules (Stage 4.4).
-- The PDP description template (crossdrilledrotors theme, product/view/description.phtml) picks the block by SKU
-- prefix: CAR -> carbon-, CER -> ceramic-, KEV -> kevlar-, OEF -> oef-, SM -> semi-met-pads-description.
-- CDR left these as DBC text (kevlar, oef, semi-met), a CDR photo (ceramic) or a rotor module + the ceramic image
-- (carbon). Now each shows the client's module image (wysiwyg/falcon-desc/assets, 2026-12-03 set), desktop and
-- mobile, in the same <picture> markup the rotor description blocks use:
--   BRAKE-PAD-MODULE-1 Evo Track Carbon-Fiber, -2 Evo Ceramic, -3 Towing HD/Offroad Kevlar, -4 Evo Metallic
--   (OE formulation: used for both OE Formula and Semi-Metallic).
-- Block 145 (second carbon-pads-description, store 0) is not shown on the Falcon store (block 12, store 1, wins).
-- After applying: flush the cache. Idempotent.

UPDATE cms_block
JOIN (
    SELECT 12 AS id, '1' AS m, 'Falcon Evo Track Carbon-Fiber Performance Brake Pads' AS alt
    UNION ALL SELECT 13, '2', 'Falcon Evo Ceramic Brake Pads'
    UNION ALL SELECT 15, '3', 'Falcon Towing HD/Offroad Kevlar Brake Pads'
    UNION ALL SELECT 16, '4', 'Falcon Evo Metallic Brake Pads'
    UNION ALL SELECT 22, '4', 'Falcon Evo Metallic Brake Pads'
) AS pads ON cms_block.block_id = pads.id
SET cms_block.is_active = 1, cms_block.content = CONCAT(
    '<div data-content-type="html" data-appearance="default" data-element="main">',
    '&lt;div class="container-fluid"&gt;&lt;div class="text-center"&gt;&lt;div class="container-w"&gt;&lt;div class="rotor-1"&gt;',
    '&lt;picture&gt; &lt;source srcset="/media/wysiwyg/falcon-desc/assets/Mobile-BRAKE-PAD-MODULE-', pads.m, '.jpg" media="(max-width:767px)"&gt; ',
    '&lt;img src="/media/wysiwyg/falcon-desc/assets/BRAKE-PAD-MODULE-', pads.m, '.jpg" alt="', pads.alt, '" /&gt; &lt;/picture&gt;',
    '&lt;/div&gt;&lt;/div&gt;&lt;/div&gt;&lt;/div&gt;',
    '</div>');

SELECT block_id, identifier, REGEXP_SUBSTR(content, 'BRAKE-PAD-MODULE-[0-9]') AS module FROM cms_block WHERE block_id IN (12, 13, 15, 16, 22);
