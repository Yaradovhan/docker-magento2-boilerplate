-- Falcon DB build, step 60: Falcon first screen on the CDR homepage (stage 3 "look").
-- CDR's homepage is built from CMS blocks (Magelab/cdr Magento_Cms/layout/cms_index_index.xml);
-- this step fills the first-screen ones with Falcon content from falconbrakes.com (2026-11-26):
--   cdr_home_utility - top bar: Falcon offers instead of CDR's Black Week code (BF2026 is a CDR coupon)
--   cdr_home_hero    - Falcon hero photo + headline, no "Canadian-made" eyebrow
--   cdr_home_trust   - US wording; icons from the theme (CDR put them in media, Falcon's media has none)
--   cdr_home_promo   - Black Week banner off; magelab_discount/black_week/enabled = 0 (dark-on-scroll off)
-- Images live in the Magelab/falcon theme (web/images), referenced with {{view url}}.
-- Edit later in Content > Blocks; re-running this step overwrites those four blocks.
-- After applying: flush the cache.
-- Idempotent.

UPDATE cms_block SET is_active = 1, content =
'<div class="cdr-utility cdr-utility--promo">
    <p class="cdr-utility__promo">
        <strong class="cdr-utility__promo-label">Free shipping</strong>
        <span>on orders over $100</span>
        <span class="cdr-utility__promo-until">&middot; 10% off your first order</span>
    </p>
</div>'
WHERE identifier = 'cdr_home_utility';

UPDATE cms_block SET is_active = 1, content =
'<picture class="cdr-hero__media">
    <source media="(max-width: 767px)" srcset="{{view url=''images/falcon-hero-834.jpg''}}">
    <source media="(max-width: 1023px)" srcset="{{view url=''images/falcon-hero-1440.jpg''}}">
    <img src="{{view url=''images/falcon-hero-1440.jpg''}}" srcset="{{view url=''images/falcon-hero-1440.jpg''}} 1440w, {{view url=''images/falcon-hero-1920.jpg''}} 1920w" sizes="100vw" alt="Red sports car next to cross-drilled and slotted Falcon brake rotors with calipers" fetchpriority="high">
</picture>
<div class="cdr-hero__content">
    <div class="cdr-hero__inner">
        <h1 class="cdr-hero__title">Brake earlier.<br>Drive safer.</h1>
        <p class="cdr-hero__text">America&rsquo;s most reliable brake kits &mdash; designed for both daily drivers and enthusiasts. Pick your car once &mdash; we only show parts that fit it.</p>
    </div>
</div>'
WHERE identifier = 'cdr_home_hero';

-- trust row: same Page Builder markup as CDR, US wording, theme icons
UPDATE cms_block SET is_active = 1, content = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(content,
    '<span>Lowest</span> Price in CA', '<span>Lowest</span> Price in US'),
    '{{media url=wysiwyg/cdr/trust/no-fee.svg}}', '{{view url=''images/trust/no-fee.svg''}}'),
    '{{media url=wysiwyg/cdr/trust/price-tag.svg}}', '{{view url=''images/trust/price-tag.svg''}}'),
    '{{media url=wysiwyg/cdr/trust/free-shipping.svg}}', '{{view url=''images/trust/free-shipping.svg''}}'),
    '{{media url=wysiwyg/cdr/trust/returns.svg}}', '{{view url=''images/trust/returns.svg''}}')
WHERE identifier = 'cdr_home_trust';

UPDATE cms_block SET is_active = 0 WHERE identifier = 'cdr_home_promo';

INSERT INTO core_config_data (scope, scope_id, path, value)
VALUES ('default', 0, 'magelab_discount/black_week/enabled', '0')
ON DUPLICATE KEY UPDATE value = VALUES(value);
DELETE FROM core_config_data WHERE path = 'magelab_discount/black_week/enabled' AND scope <> 'default';

SELECT identifier, is_active, LENGTH(content) len,
       (content LIKE '%Canad%' OR content LIKE '%BF2026%' OR content LIKE '% CA<%') AS cdr_left
FROM cms_block WHERE identifier IN ('cdr_home_utility', 'cdr_home_hero', 'cdr_home_trust', 'cdr_home_promo');
