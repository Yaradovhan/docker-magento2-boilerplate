-- Falcon DB build, step 60: Falcon homepage content on the CDR homepage layout (stage 3 "look").
-- CDR's homepage is built from CMS blocks (Magelab/cdr Magento_Cms/layout/cms_index_index.xml);
-- this step fills them with Falcon content from falconbrakes.com (2026-11-26):
--   cdr_home_utility - top bar: Falcon offers instead of CDR's Black Week code (BF2026 is a CDR coupon)
--   cdr_home_hero    - Falcon hero photo + headline, no "Canadian-made" eyebrow
--   cdr_home_trust   - US wording; icons from the theme (CDR put them in media, Falcon's media has none)
--   cdr_home_promo   - Black Week banner off; magelab_discount/black_week/enabled = 0 (dark-on-scroll off)
--   cdr_home_collections / offers / about / reviews - Falcon headings, photos, cards, quotes
-- Images live in the Magelab/falcon theme (web/images), referenced with {{view url}}.
-- Edit later in Content > Blocks; re-running this step overwrites these blocks.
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

-- Lower sections (Falcon content from falconbrakes.com; product-line specs stay CDR's: same kits)
-- collections: Falcon heading, kit photos and one-line descriptions
UPDATE cms_block SET is_active = 1, content = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(content,
    'Many kits. One decision.', 'Difference between Falcon brake kits'),
    'Same fitment data, different surface. Pick by how you drive, not by part number.', 'Same fitment data, different surface. Choose the perfect kit for your driving style.'),
    'images/collection-rotors.jpg', 'images/home/xdb-brake-kit.jpg'),
    'images/collection-pads.jpg', 'images/home/black-kote-kit.jpg'),
    'images/collection-kits.jpg', 'images/home/ss-brake-kit.jpg'),
    'Cross-drilled and slotted. Sheds heat fastest &mdash; the enthusiast default.', 'Cross-drilled rotors help release heat and improve braking confidence.'),
    'Full anti-corrosion coating. Built for salted winter roads.', 'Anti-corrosion coated rotors with ceramic pads for quiet daily performance.'),
    'Slotted only. Quietest of the three, near-OEM feel with more bite.', 'Slotted surface design channels gas and debris away under heavier use.')
WHERE identifier = 'cdr_home_collections';

-- offers: Falcon's four promo cards (photos are dark, so no --light variant)
UPDATE cms_block SET is_active = 1, content =
'<div data-content-type="row" data-appearance="full-width" data-enable-parallax="0" data-parallax-speed="0.5" data-background-images="{}" data-background-type="image" data-video-loop="true" data-video-play-only-visible="true" data-video-lazy-load="true" data-video-fallback-src="" data-element="main">
    <div class="cdr-offers" data-element="inner">
    <div class="cdr-offer cdr-offer--tall" data-content-type="banner" data-appearance="poster" data-show-button="always" data-show-overlay="never" data-element="main">
        <a href="{{store direct_url=''collections/brake-kits.html''}}" target="" data-link-type="default" data-element="link">
            <div class="pagebuilder-banner-wrapper cdr-offer__wrap" data-background-images="{}" data-background-type="image" data-element="wrapper" style="background-image: url(''{{view url=''images/home/offroad-kits.jpg''}}''); background-size: cover; background-position: center;">
                <div class="pagebuilder-overlay pagebuilder-poster-overlay" data-element="overlay">
                    <div class="pagebuilder-poster-content">
                        <div class="cdr-offer__title" data-element="content">Free shipping over $100 &mdash; fast delivery across the USA</div>
                        <span class="pagebuilder-banner-button cdr-offer__cta" data-element="button">Shop brake kits</span>
                    </div>
                </div>
            </div>
        </a>
    </div>
    <div class="cdr-offer cdr-offer--wide" data-content-type="banner" data-appearance="poster" data-show-button="always" data-show-overlay="never" data-element="main">
        <a href="{{store direct_url=''collections.html''}}" target="" data-link-type="default" data-element="link">
            <div class="pagebuilder-banner-wrapper cdr-offer__wrap" data-background-images="{}" data-background-type="image" data-element="wrapper" style="background-image: url(''{{view url=''images/home/budget-cars.jpg''}}''); background-size: cover; background-position: center;">
                <div class="pagebuilder-overlay pagebuilder-poster-overlay" data-element="overlay">
                    <div class="pagebuilder-poster-content">
                        <div class="cdr-offer__title" data-element="content">Biggest selection: the largest brake parts catalog, built domestically</div>
                        <span class="pagebuilder-banner-button cdr-offer__cta" data-element="button">Shop all collections</span>
                    </div>
                </div>
            </div>
        </a>
    </div>
    <div class="cdr-offer " data-content-type="banner" data-appearance="poster" data-show-button="always" data-show-overlay="never" data-element="main">
        <a href="{{store direct_url=''collections/brake-kits.html''}}" target="" data-link-type="default" data-element="link">
            <div class="pagebuilder-banner-wrapper cdr-offer__wrap" data-background-images="{}" data-background-type="image" data-element="wrapper" style="background-image: url(''{{view url=''images/home/installation-kit.jpg''}}''); background-size: cover; background-position: center;">
                <div class="pagebuilder-overlay pagebuilder-poster-overlay" data-element="overlay">
                    <div class="pagebuilder-poster-content">
                        <div class="cdr-offer__title" data-element="content">Price match + best-in-class warranty</div>
                        <span class="pagebuilder-banner-button cdr-offer__cta" data-element="button">Shop now</span>
                    </div>
                </div>
            </div>
        </a>
    </div>
    <div class="cdr-offer " data-content-type="banner" data-appearance="poster" data-show-button="always" data-show-overlay="never" data-element="main">
        <a href="#cdr-newsletter" target="" data-link-type="default" data-element="link">
            <div class="pagebuilder-banner-wrapper cdr-offer__wrap" data-background-images="{}" data-background-type="image" data-element="wrapper" style="background-image: url(''{{view url=''images/home/promo-discount.jpg''}}''); background-size: cover; background-position: center;">
                <div class="pagebuilder-overlay pagebuilder-poster-overlay" data-element="overlay">
                    <div class="pagebuilder-poster-content">
                        <div class="cdr-offer__title" data-element="content">Easy returns, 10% off your first order</div>
                        <span class="pagebuilder-banner-button cdr-offer__cta" data-element="button">Join the list</span>
                    </div>
                </div>
            </div>
        </a>
    </div>
    </div>
</div>'
WHERE identifier = 'cdr_home_offers';

-- about: Falcon "American brake specialist" instead of DBC / Ontario
UPDATE cms_block SET is_active = 1, content =
'<section class="cdr-about">
    <div class="cdr-about__col cdr-about__col--text">
        <div class="cdr-eyebrow">&#9650; FALCON PERFORMANCE BRAKES</div>
        <h2 class="cdr-h2 cdr-about__title">Your American brake specialist.</h2>
        <p class="cdr-about__text cdr-about__text--full">Falcon Performance Brakes is an American company that makes high-quality brake parts for all types of vehicles &mdash; from sports cars to trucks. We include sales tax, so there are no hidden fees, and shipping across the USA is fast and reliable.</p>
        <p class="cdr-about__text cdr-about__text--short">High-quality brake parts for every vehicle, from sports cars to trucks. Sales tax included, fast shipping across the USA.</p>
        <div class="cdr-about__proofs">
            <div>Made in the USA</div>
            <div>OEM-compatible, easy to install</div>
            <div>Expert support, no bots</div>
            <div>Free shipping from $100</div>
        </div>
        <a class="cdr-link-accent" href="{{store direct_url=''about-us''}}">About Falcon &rarr;</a>
    </div>
    <div class="cdr-about__col cdr-about__col--media">
        <div class="cdr-about__image" style="background-image: url(''{{view url=''images/home/american-brakes.jpg''}}'');"></div>
    </div>
</section>'
WHERE identifier = 'cdr_home_about';

-- reviews: Falcon's six customer quotes (no CDR rating claim, no invented stars or "verified" labels);
-- the set is rendered twice, the copy aria-hidden, for the seamless -50% marquee
UPDATE cms_block SET is_active = 1, content =
'<section class="cdr-reviews">
    <div class="cdr-reviews__head">
        <h2 class="cdr-h2">What our customers say</h2>
    </div>
    <div class="cdr-reviews__slider">
        <div class="cdr-reviews__track">
        <div class="cdr-review-card">
            <p class="cdr-review-card__quote">&ldquo;Finally found the drilled and slotted rotors for my &rsquo;04 Land Cruiser that nobody else carries. Falcon Brakes had them in stock and shipped fast.&rdquo;</p>
            <div class="cdr-review-card__author">
                <div class="cdr-review-card__name">James M.</div>
                <div class="cdr-review-card__meta">Houston, TX</div>
            </div>
        </div>
        <div class="cdr-review-card">
            <p class="cdr-review-card__quote">&ldquo;I drive a modified Subaru WRX and needed performance brake kits that could handle track days. Great price and fast shipping.&rdquo;</p>
            <div class="cdr-review-card__author">
                <div class="cdr-review-card__name">Sofia R.</div>
                <div class="cdr-review-card__meta">Miami, FL</div>
            </div>
        </div>
        <div class="cdr-review-card">
            <p class="cdr-review-card__quote">&ldquo;Ordered entry-level rotors for my wife&rsquo;s Corolla. Super affordable, arrived within 5 days, and fit perfectly.&rdquo;</p>
            <div class="cdr-review-card__author">
                <div class="cdr-review-card__name">Derek K.</div>
                <div class="cdr-review-card__meta">Chicago, IL</div>
            </div>
        </div>
        <div class="cdr-review-card">
            <p class="cdr-review-card__quote">&ldquo;I run a small shop and we stock rotors from Falcon Brakes for our rare and import jobs. They&rsquo;ve never let us down.&rdquo;</p>
            <div class="cdr-review-card__author">
                <div class="cdr-review-card__name">Tony C.</div>
                <div class="cdr-review-card__meta">Phoenix, AZ</div>
            </div>
        </div>
        <div class="cdr-review-card">
            <p class="cdr-review-card__quote">&ldquo;Bought a full brake kit for my F-350. The rotors and pads arrived well-packaged and ahead of schedule.&rdquo;</p>
            <div class="cdr-review-card__author">
                <div class="cdr-review-card__name">Marcus N.</div>
                <div class="cdr-review-card__meta">Atlanta, GA</div>
            </div>
        </div>
        <div class="cdr-review-card">
            <p class="cdr-review-card__quote">&ldquo;I was skeptical ordering brakes online but Falcon Brakes made it seamless. Easy fitment and fast shipping.&rdquo;</p>
            <div class="cdr-review-card__author">
                <div class="cdr-review-card__name">Laura P.</div>
                <div class="cdr-review-card__meta">Seattle, WA</div>
            </div>
        </div>
        <div class="cdr-review-card" aria-hidden="true">
            <p class="cdr-review-card__quote">&ldquo;Finally found the drilled and slotted rotors for my &rsquo;04 Land Cruiser that nobody else carries. Falcon Brakes had them in stock and shipped fast.&rdquo;</p>
            <div class="cdr-review-card__author">
                <div class="cdr-review-card__name">James M.</div>
                <div class="cdr-review-card__meta">Houston, TX</div>
            </div>
        </div>
        <div class="cdr-review-card" aria-hidden="true">
            <p class="cdr-review-card__quote">&ldquo;I drive a modified Subaru WRX and needed performance brake kits that could handle track days. Great price and fast shipping.&rdquo;</p>
            <div class="cdr-review-card__author">
                <div class="cdr-review-card__name">Sofia R.</div>
                <div class="cdr-review-card__meta">Miami, FL</div>
            </div>
        </div>
        <div class="cdr-review-card" aria-hidden="true">
            <p class="cdr-review-card__quote">&ldquo;Ordered entry-level rotors for my wife&rsquo;s Corolla. Super affordable, arrived within 5 days, and fit perfectly.&rdquo;</p>
            <div class="cdr-review-card__author">
                <div class="cdr-review-card__name">Derek K.</div>
                <div class="cdr-review-card__meta">Chicago, IL</div>
            </div>
        </div>
        <div class="cdr-review-card" aria-hidden="true">
            <p class="cdr-review-card__quote">&ldquo;I run a small shop and we stock rotors from Falcon Brakes for our rare and import jobs. They&rsquo;ve never let us down.&rdquo;</p>
            <div class="cdr-review-card__author">
                <div class="cdr-review-card__name">Tony C.</div>
                <div class="cdr-review-card__meta">Phoenix, AZ</div>
            </div>
        </div>
        <div class="cdr-review-card" aria-hidden="true">
            <p class="cdr-review-card__quote">&ldquo;Bought a full brake kit for my F-350. The rotors and pads arrived well-packaged and ahead of schedule.&rdquo;</p>
            <div class="cdr-review-card__author">
                <div class="cdr-review-card__name">Marcus N.</div>
                <div class="cdr-review-card__meta">Atlanta, GA</div>
            </div>
        </div>
        <div class="cdr-review-card" aria-hidden="true">
            <p class="cdr-review-card__quote">&ldquo;I was skeptical ordering brakes online but Falcon Brakes made it seamless. Easy fitment and fast shipping.&rdquo;</p>
            <div class="cdr-review-card__author">
                <div class="cdr-review-card__name">Laura P.</div>
                <div class="cdr-review-card__meta">Seattle, WA</div>
            </div>
        </div>
        </div>
    </div>
</section>'
WHERE identifier = 'cdr_home_reviews';

-- homepage meta (CMS page of web/default/cms_home_page): CDR's and old Falcon's were both "Canadian"
UPDATE cms_page p
JOIN core_config_data c ON c.path = 'web/default/cms_home_page' AND c.scope = 'default' AND c.value = p.identifier
SET p.meta_title = 'Performance Brake Rotors, Pads & Kits | Falcon Performance Brakes',
    p.meta_keywords = NULL,
    p.meta_description = 'Cross-drilled and slotted brake rotors, brake pads and complete brake kits matched to your vehicle. Free shipping across the USA on orders over $100.';

SELECT identifier, is_active, LENGTH(content) len,
       (content LIKE '%Canad%' OR content LIKE '%BF2026%' OR content LIKE '% CA<%' OR content LIKE '%DBC%' OR content LIKE '%Ontario%' OR content LIKE '%wysiwyg/cdr%') AS cdr_left
FROM cms_block WHERE identifier LIKE 'cdr_home%';

SELECT identifier, meta_title, meta_keywords FROM cms_page p
JOIN core_config_data c ON c.path = 'web/default/cms_home_page' AND c.scope = 'default' AND c.value = p.identifier;
