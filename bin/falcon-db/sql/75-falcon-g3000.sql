-- Falcon DB build, step 75: G3000 product description and kit images (client, 2026-12-07).
-- Description: the PDP template (crossdrilledrotors theme, product/view/description.phtml) shows block g3000-description
-- for every G-... SKU. CDR left it as CDR text ("G3000 Brake Kit", features list, DBC images); now it is the client's
-- G3000 rotor module (G3000-Rotor-Description-JPG-PSD.zip), desktop and mobile, plus the blank-rotor break-in module,
-- in the same <picture> markup as the other series' rotor blocks (steps 62, 72). One block serves rotors and kits.
-- Files: bin/falcon-db/media/wysiwyg/falcon-desc/assets/G3000-Rotor-Description-{Desktop,Mobile}.jpg -> pub/media/...
-- Kit images: bin/falcon-db/media/catalog/product/g/3/g3000-{dk,k,cal,k-cal}.jpg replace the old-format files under the
-- same names (no DB change): -dk is the client's picture; -k, -cal, -k-cal are composed in the format of the other
-- series (STST layout, Falcon Evo Metallic boxes = the kits' Premium Semi-Metallic pads). Copy them over
-- pub/media/catalog/product/g/3/ (keep the old ones) and drop their resized copies in catalog/product/cache.
-- After applying: flush the cache. Idempotent.

UPDATE cms_block SET is_active = 1, content = CONCAT(
    '<div data-content-type="html" data-appearance="default" data-element="main">',
    '&lt;div class="container-fluid"&gt;&lt;div class="text-center"&gt;',
    '&lt;div class="container-w"&gt;&lt;div class="rotor-1"&gt;&lt;picture&gt; ',
    '&lt;source srcset="/media/wysiwyg/falcon-desc/assets/G3000-Rotor-Description-Mobile.jpg" media="(max-width:767px)"&gt; ',
    '&lt;img src="/media/wysiwyg/falcon-desc/assets/G3000-Rotor-Description-Desktop.jpg" alt="Falcon G3000 Certified Disc Brake Rotors: G3000-qualified material, original equipment design, double disc ground, USA-made, mill balanced edges" /&gt; ',
    '&lt;/picture&gt;&lt;/div&gt;&lt;/div&gt;',
    '&lt;div class="container-w"&gt;&lt;div class="rotor-1"&gt;&lt;picture&gt; ',
    '&lt;source srcset="/media/wysiwyg/falcon-desc/assets/5-Break-in-procedure-blank-rotor-description-mobile.jpg" media="(max-width:767px)"&gt; ',
    '&lt;img src="/media/wysiwyg/falcon-desc/assets/5-Break-in-procedure-blank-rotor-description-desktop.jpg" alt="Brake rotor break-in procedure" /&gt; ',
    '&lt;/picture&gt;&lt;/div&gt;&lt;/div&gt;',
    '&lt;/div&gt;&lt;/div&gt;',
    '</div>')
WHERE identifier = 'g3000-description';

SELECT block_id, identifier, is_active, content LIKE '%G3000-Rotor-Description%' AS client_module FROM cms_block WHERE identifier = 'g3000-description';
