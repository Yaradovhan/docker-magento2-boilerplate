-- Falcon DB build, step 78: OE Formula brake pads description = the client's OE Formula sheet (2026-12-07,
-- Falcon-OE-Formula-Brake-Pads-Sheet-JPG-PSD.zip). Step 72 gave oef-pads-description (OEF-... SKUs, PDP template
-- crossdrilledrotors theme product/view/description.phtml) the Evo Metallic module; now it is the OE Formula sheet,
-- desktop and mobile, in the same <picture> markup as the other pad and rotor blocks.
-- Files: bin/falcon-db/media/wysiwyg/falcon-desc/assets/Falcon-OE-Formula-Brake-Pads-Sheet-{Desktop,Mobile}.jpg
-- -> pub/media/wysiwyg/falcon-desc/assets/. After applying: flush the cache. Idempotent.

UPDATE cms_block SET is_active = 1, content = CONCAT(
    '<div data-content-type="html" data-appearance="default" data-element="main">',
    '&lt;div class="container-fluid"&gt;&lt;div class="text-center"&gt;&lt;div class="container-w"&gt;&lt;div class="rotor-1"&gt;&lt;picture&gt; ',
    '&lt;source srcset="/media/wysiwyg/falcon-desc/assets/Falcon-OE-Formula-Brake-Pads-Sheet-Mobile.jpg" media="(max-width:767px)"&gt; ',
    '&lt;img src="/media/wysiwyg/falcon-desc/assets/Falcon-OE-Formula-Brake-Pads-Sheet-Desktop.jpg" alt="Falcon OE Formula Brake Pads: OEM-grade formulation for passenger vehicles and light-duty trucks, rubber-steel-rubber shim, positive mold, scorched, slotted and chamfered" /&gt; ',
    '&lt;/picture&gt;&lt;/div&gt;&lt;/div&gt;&lt;/div&gt;&lt;/div&gt;',
    '</div>')
WHERE identifier = 'oef-pads-description';
