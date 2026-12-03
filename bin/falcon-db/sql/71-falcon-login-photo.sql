-- Falcon DB build, step 71: photo panel on the sign-in / create-account pages (Stage 4.4).
-- CDR's cms-customer-login block shows a DBC-branded caliper (Frame_99_1.jpg) and is disabled, so the
-- pages' right half stays empty. Falcon's own photo from falconbrakes.com (wysiwyg/american-brakes.jpg,
-- red caliper on a drilled rotor) instead; the theme crops it to the panel (object-fit: cover).
-- After applying: flush the cache. Idempotent.

UPDATE cms_block SET
    content = REPLACE(REPLACE(content, 'wysiwyg/Frame_99_1.jpg', 'wysiwyg/american-brakes.jpg'),
        'alt=""', 'alt="Falcon brake kit: red caliper on a drilled rotor"'),
    is_active = 1
WHERE identifier = 'cms-customer-login';

SELECT block_id, is_active, content REGEXP 'american-brakes' AS falcon_photo FROM cms_block WHERE identifier = 'cms-customer-login';
