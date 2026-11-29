-- Falcon DB build, step 62: CMS blocks without DBC / CDR images and without images hotlinked from CDR.
-- The product description templates pull series blocks by SKU prefix (black-coat-description-k,
-- slotted-black-description-r, ceramic-pads-description, ...). 111 blocks load their pictures straight from
-- https://www.crossdrilledrotors.ca/media/...; the pictures themselves are Falcon's (Falcon Evo pads, EVO rotor
-- modules, break-in guide) and are copied to pub/media/wysiwyg/falcon-desc/ (same sub-paths; the folder must go
-- to prod media at launch).
-- Idempotent.

-- 1. Two pictures are broken on CDR too (Magento placeholder): the ceramic pad module (desktop) and the mobile
--    slotted-rotor module 3 -> the working siblings
UPDATE cms_block SET content = REPLACE(content, 'assets/BRAKE-PAD-MODULE-2.jpg', 'assets/desktop_ceramic.jpg')
WHERE content LIKE '%assets/BRAKE-PAD-MODULE-2.jpg%';
UPDATE cms_block SET content = REPLACE(content, 'assets/Mobile-brake-rotor-module-3.jpg.jpg', 'assets/brake-rotor-module-3.jpg')
WHERE content LIKE '%assets/Mobile-brake-rotor-module-3.jpg.jpg%';

-- 2. DBC pictures in the pad descriptions that are shown: "DBC New Track Series" banner (dbc-1) and DBC
--    rotors + pads boxes (dbc-4); the rest of each description stays
UPDATE cms_block
SET content = REGEXP_REPLACE(content, '<img[^>]*imgdesc/dbc-[14]\\.jpg[^>]*>', '')
WHERE identifier IN ('ceramic-pads-description', 'kevlar-pads-description', 'g3000-description');

-- 3. Category "Premium X-Coated Brake Kits" (landing page block): DBC-logo rotor picture -> the plain rotor one
UPDATE cms_block SET content = REPLACE(content, 'wysiwyg/page_108.png', 'wysiwyg/page_115.png')
WHERE identifier = 'Premium-X-Coated-Brake-Kits';

-- 4. Hotlinks to CDR -> Falcon's own media (root-relative: works on dev and prod, inside srcset and escaped HTML)
UPDATE cms_block
SET content = REGEXP_REPLACE(content, 'https?://www\\.crossdrilledrotors\\.ca/media/(\\.renditions/)?wysiwyg/',
                             '/media/wysiwyg/falcon-desc/')
WHERE content LIKE '%crossdrilledrotors.ca/media/%';

-- 5. Off: blocks no template renders on Falcon that still carry DBC / "Made in Canada" pictures, and the login
--    page block (a single DBC caliper photo, Frame_99_1.jpg)
--    - base series blocks: the templates always append a SKU suffix (-k, -r, -cal, ...)
--    - product-details-page (DBC rotor banners), product_pageright_block (maple leaf "proud"), cms-footer (DBC logo)
UPDATE cms_block SET is_active = 0
WHERE identifier IN (
    'black-coat-description', 'black-xd-description', 'drill-slotted-black-description',
    'silver-series-description', 'stainless-coat-description', 'slotted-black-description',
    'product-details-page', 'product_pageright_block', 'cms-footer', 'cms-customer-login'
);
