-- Falcon DB build, step 60: Falcon homepage content on the CDR homepage layout (stage 3 "look").
-- CDR's homepage is built from CMS blocks (Magelab/cdr Magento_Cms/layout/cms_index_index.xml);
-- this step fills them with Falcon content from falconbrakes.com (2026-11-26):
--   cdr_home_utility - top bar: Falcon offers instead of CDR's Black Week code (BF2026 is a CDR coupon)
--   cdr_home_hero    - Falcon hero photo, "Your American brake specialist" pill, headline
--   cdr_home_trust   - US wording; icons from the theme (CDR put them in media, Falcon's media has none)
--   cdr_home_promo   - Black Week banner off; magelab_discount/black_week/enabled = 0 (dark-on-scroll off)
--   cdr_home_collections / offers / about / reviews - the approved mockup (docs/FALCON_THEME_HANDOFF.md):
--                      headings, kit cards, promo mosaic, black about section, review cards
--   header menu      - Catalog + Wholesale as in the mockup nav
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
        <div class="cdr-eyebrow">&#9650; YOUR AMERICAN BRAKE SPECIALIST</div>
        <h1 class="cdr-hero__title">Brake Earlier.<br>Drive Safer.</h1>
        <p class="cdr-hero__text">America&rsquo;s most reliable brake kits &mdash; designed for both daily drivers and enthusiasts. Pick your car once &mdash; we only show parts that fit it.</p>
    </div>
</div>'
WHERE identifier = 'cdr_home_hero';

-- trust row: same Page Builder markup as CDR, US wording, theme icons
UPDATE cms_block SET is_active = 1, content = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(content,
    '<span>Lowest</span> Price in CA', '<span>Lowest</span> Price in US'),
    '<span>Free</span> Shipping</', '<span>Free</span> Shipping over $100</'),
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

-- Lower sections: the approved Falcon mockup (docs/reference-homepage-mockup.html), CDR components.
-- collections: Falcon heading with the accent word, kit cards with feature bullets and a "Shop ..." CTA
-- (replaced by step 74: the client's rotor / brake pad guide cards, 2026-12-07)
UPDATE cms_block SET is_active = 1, content =
'<section class="cdr-collections">
    <div class="cdr-collections__head">
        <div class="cdr-collections__intro">
            <h2 class="cdr-h2">Difference between <span class="cdr-h2__accent">Falcon</span> brake kits</h2>
            <p>Choose the perfect kit for your driving style</p>
        </div>
        <a class="cdr-link-accent cdr-collections__all" href="{{store direct_url=''collections.html''}}">See all collections &rarr;</a>
    </div>
    <div class="cdr-collections__grid">
        <a class="cdr-collection-card" href="{{store direct_url=''collections/brake-kits.html''}}">
            <span class="cdr-collection-card__media" style="background-image: url(''{{view url=''images/home/xdb-brake-kit.jpg''}}'');"></span>
            <span class="cdr-collection-card__body">
                <span class="cdr-collection-card__title">Performance XDB Brake Kit</span>
                <span class="cdr-collection-card__text">Cross-drilled rotors help release heat and improve braking confidence.</span>
                <span class="cdr-collection-card__link">Shop XDB &rarr;</span>
                <span class="cdr-collection-card__specs">
                    <span>Daily + spirited driving</span>
                    <span>Zinc-plated hub &amp; vanes</span>
                    <span>Ceramic pads included</span>
                </span>
            </span>
        </a>
        <a class="cdr-collection-card" href="{{store direct_url=''collections/brake-kits.html''}}">
            <span class="cdr-collection-card__media" style="background-image: url(''{{view url=''images/home/black-kote-kit.jpg''}}'');"></span>
            <span class="cdr-collection-card__body">
                <span class="cdr-collection-card__title">Premium Black Kote</span>
                <span class="cdr-collection-card__text">Anti-corrosion coated rotors with ceramic pads for quiet daily performance.</span>
                <span class="cdr-collection-card__link">Shop Black Kote &rarr;</span>
                <span class="cdr-collection-card__specs">
                    <span>Winter &amp; coastal climates</span>
                    <span>Geomet-style black coating</span>
                    <span>Stays clean behind open wheels</span>
                </span>
            </span>
        </a>
        <a class="cdr-collection-card" href="{{store direct_url=''collections/brake-kits.html''}}">
            <span class="cdr-collection-card__media" style="background-image: url(''{{view url=''images/home/ss-brake-kit.jpg''}}'');"></span>
            <span class="cdr-collection-card__body">
                <span class="cdr-collection-card__title">Performance SS</span>
                <span class="cdr-collection-card__text">Slotted surface design channels gas and debris away under heavier use.</span>
                <span class="cdr-collection-card__link">Shop SS &rarr;</span>
                <span class="cdr-collection-card__specs">
                    <span>Trucks, SUVs, towing</span>
                    <span>Low dust, low noise</span>
                    <span>OEM-compatible fitment</span>
                </span>
            </span>
        </a>
    </div>
    <a class="cdr-link-accent cdr-collections__all-mobile" href="{{store direct_url=''collections.html''}}">See all collections &rarr;</a>
</section>'
WHERE identifier = 'cdr_home_collections';

-- offers: mosaic of the mockup - two photo tiles (tall, wide), a light tile and an accent tile;
-- cdr-offer--light is CDR's dark-text variant, cdr-offer--accent and cdr-offer__text are Falcon's (theme _extend.less)
UPDATE cms_block SET is_active = 1, content =
'<div data-content-type="row" data-appearance="full-width" data-enable-parallax="0" data-parallax-speed="0.5" data-background-images="{}" data-background-type="image" data-video-loop="true" data-video-play-only-visible="true" data-video-lazy-load="true" data-video-fallback-src="" data-element="main">
    <div class="cdr-offers" data-element="inner">
    <div class="cdr-offer cdr-offer--tall" data-content-type="banner" data-appearance="poster" data-show-button="always" data-show-overlay="never" data-element="main">
        <a href="{{store direct_url=''collections/brake-kits.html''}}" target="" data-link-type="default" data-element="link">
            <div class="pagebuilder-banner-wrapper cdr-offer__wrap" data-background-images="{}" data-background-type="image" data-element="wrapper" style="background-image: url(''{{view url=''images/home/offroad-kits.jpg''}}''); background-size: cover; background-position: center;">
                <div class="pagebuilder-overlay pagebuilder-poster-overlay" data-element="overlay">
                    <div class="pagebuilder-poster-content">
                        <div class="cdr-offer__title" data-element="content">Free Shipping Over $100</div>
                        <div class="cdr-offer__text">Fast delivery across the USA</div>
                        <span class="pagebuilder-banner-button cdr-offer__cta" data-element="button">Shop now &rarr;</span>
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
                        <div class="cdr-offer__title" data-element="content">Biggest Selection, Made in USA</div>
                        <div class="cdr-offer__text">The largest brake parts catalog, built domestically</div>
                        <span class="pagebuilder-banner-button cdr-offer__cta" data-element="button">Browse catalog</span>
                    </div>
                </div>
            </div>
        </a>
    </div>
    <div class="cdr-offer cdr-offer--light" data-content-type="banner" data-appearance="poster" data-show-button="always" data-show-overlay="never" data-element="main">
        <a href="{{store direct_url=''return-exchange-warranty-policy''}}" target="" data-link-type="default" data-element="link">
            <div class="pagebuilder-banner-wrapper cdr-offer__wrap" data-background-images="{}" data-background-type="image" data-element="wrapper">
                <div class="pagebuilder-overlay pagebuilder-poster-overlay" data-element="overlay">
                    <div class="pagebuilder-poster-content">
                        <div class="cdr-offer__title" data-element="content">Price Match + Best-in-Class Warranty</div>
                        <div class="cdr-offer__text">Top value, fully backed</div>
                        <span class="pagebuilder-banner-button cdr-offer__cta" data-element="button">Learn more</span>
                    </div>
                </div>
            </div>
        </a>
    </div>
    <div class="cdr-offer cdr-offer--accent" data-content-type="banner" data-appearance="poster" data-show-button="always" data-show-overlay="never" data-element="main">
        <a href="#cdr-newsletter" target="" data-link-type="default" data-element="link">
            <div class="pagebuilder-banner-wrapper cdr-offer__wrap" data-background-images="{}" data-background-type="image" data-element="wrapper">
                <div class="pagebuilder-overlay pagebuilder-poster-overlay" data-element="overlay">
                    <div class="pagebuilder-poster-content">
                        <div class="cdr-offer__title" data-element="content">Easy Returns, 10% Off Your First Order</div>
                        <div class="cdr-offer__text">Shop risk-free, save right away</div>
                        <span class="pagebuilder-banner-button cdr-offer__cta" data-element="button">Join the list</span>
                    </div>
                </div>
            </div>
        </a>
    </div>
    </div>
</div>'
WHERE identifier = 'cdr_home_offers';

-- about: black section of the mockup (theme _extend.less), "American brake specialist"
UPDATE cms_block SET is_active = 1, content =
'<section class="cdr-about">
    <div class="cdr-about__col cdr-about__col--text">
        <div class="cdr-eyebrow">&#9650; THE AMERICAN BRAKE SPECIALIST</div>
        <h2 class="cdr-h2 cdr-about__title">Your <span class="cdr-h2__accent">American</span> Brake Specialist</h2>
        <p class="cdr-about__text cdr-about__text--full">Falcon Performance Brakes is an American company that makes high-quality brake parts for all types of vehicles &mdash; from sports cars to trucks. We include sales tax, so there are no hidden fees, and shipping across the USA is fast and reliable.</p>
        <p class="cdr-about__text cdr-about__text--short">High-quality brake parts for every vehicle, from sports cars to trucks. Sales tax included, fast shipping across the USA.</p>
        <div class="cdr-about__proofs">
            <div>Made in the USA</div>
            <div>OEM-compatible and easy to install</div>
            <div>Expert support, without robots</div>
        </div>
        <a class="cdr-link-accent" href="{{store direct_url=''about-us''}}">About Falcon &rarr;</a>
    </div>
    <div class="cdr-about__col cdr-about__col--media">
        <div class="cdr-about__image" style="background-image: url(''{{view url=''images/home/american-brakes.jpg''}}'');"></div>
    </div>
</section>'
WHERE identifier = 'cdr_home_about';

-- reviews: Falcon's six customer quotes from falconbrakes.com in the mockup card style (5 stars, initial avatar);
-- the set is rendered twice, the copy aria-hidden, for CDR's seamless -50% marquee.
-- No "Read all reviews" link: Falcon has no reviews page yet.
UPDATE cms_block SET is_active = 1, content =
'<section class="cdr-reviews">
    <div class="cdr-reviews__head">
        <h2 class="cdr-h2">Customer <span class="cdr-h2__accent">reviews</span></h2>
    </div>
    <div class="cdr-reviews__slider">
        <div class="cdr-reviews__track">
        <div class="cdr-review-card">
            <div class="cdr-review-card__stars" role="img" aria-label="5 out of 5 stars">&#9733;&#9733;&#9733;&#9733;&#9733;</div>
            <p class="cdr-review-card__quote">&ldquo;Finally found the drilled and slotted rotors for my &rsquo;04 Land Cruiser that nobody else carries. Falcon Brakes had them in stock and shipped fast.&rdquo;</p>
            <div class="cdr-review-card__author">
                <span class="cdr-review-card__avatar" aria-hidden="true">J</span>
                <div>
                    <div class="cdr-review-card__name">James M.</div>
                    <div class="cdr-review-card__meta">Houston, TX</div>
                </div>
            </div>
        </div>
        <div class="cdr-review-card">
            <div class="cdr-review-card__stars" role="img" aria-label="5 out of 5 stars">&#9733;&#9733;&#9733;&#9733;&#9733;</div>
            <p class="cdr-review-card__quote">&ldquo;I drive a modified Subaru WRX and needed performance brake kits that could handle track days. Great price and fast shipping.&rdquo;</p>
            <div class="cdr-review-card__author">
                <span class="cdr-review-card__avatar" aria-hidden="true">S</span>
                <div>
                    <div class="cdr-review-card__name">Sofia R.</div>
                    <div class="cdr-review-card__meta">Miami, FL</div>
                </div>
            </div>
        </div>
        <div class="cdr-review-card">
            <div class="cdr-review-card__stars" role="img" aria-label="5 out of 5 stars">&#9733;&#9733;&#9733;&#9733;&#9733;</div>
            <p class="cdr-review-card__quote">&ldquo;Ordered entry-level rotors for my wife&rsquo;s Corolla. Super affordable, arrived within 5 days, and fit perfectly.&rdquo;</p>
            <div class="cdr-review-card__author">
                <span class="cdr-review-card__avatar" aria-hidden="true">D</span>
                <div>
                    <div class="cdr-review-card__name">Derek K.</div>
                    <div class="cdr-review-card__meta">Chicago, IL</div>
                </div>
            </div>
        </div>
        <div class="cdr-review-card">
            <div class="cdr-review-card__stars" role="img" aria-label="5 out of 5 stars">&#9733;&#9733;&#9733;&#9733;&#9733;</div>
            <p class="cdr-review-card__quote">&ldquo;I run a small shop and we stock rotors from Falcon Brakes for our rare and import jobs. They&rsquo;ve never let us down.&rdquo;</p>
            <div class="cdr-review-card__author">
                <span class="cdr-review-card__avatar" aria-hidden="true">T</span>
                <div>
                    <div class="cdr-review-card__name">Tony C.</div>
                    <div class="cdr-review-card__meta">Phoenix, AZ</div>
                </div>
            </div>
        </div>
        <div class="cdr-review-card">
            <div class="cdr-review-card__stars" role="img" aria-label="5 out of 5 stars">&#9733;&#9733;&#9733;&#9733;&#9733;</div>
            <p class="cdr-review-card__quote">&ldquo;Bought a full brake kit for my F-350. The rotors and pads arrived well-packaged and ahead of schedule.&rdquo;</p>
            <div class="cdr-review-card__author">
                <span class="cdr-review-card__avatar" aria-hidden="true">M</span>
                <div>
                    <div class="cdr-review-card__name">Marcus N.</div>
                    <div class="cdr-review-card__meta">Atlanta, GA</div>
                </div>
            </div>
        </div>
        <div class="cdr-review-card">
            <div class="cdr-review-card__stars" role="img" aria-label="5 out of 5 stars">&#9733;&#9733;&#9733;&#9733;&#9733;</div>
            <p class="cdr-review-card__quote">&ldquo;I was skeptical ordering brakes online but Falcon Brakes made it seamless. Easy fitment and fast shipping.&rdquo;</p>
            <div class="cdr-review-card__author">
                <span class="cdr-review-card__avatar" aria-hidden="true">L</span>
                <div>
                    <div class="cdr-review-card__name">Laura P.</div>
                    <div class="cdr-review-card__meta">Seattle, WA</div>
                </div>
            </div>
        </div>
        <div class="cdr-review-card" aria-hidden="true">
            <div class="cdr-review-card__stars" role="img" aria-label="5 out of 5 stars">&#9733;&#9733;&#9733;&#9733;&#9733;</div>
            <p class="cdr-review-card__quote">&ldquo;Finally found the drilled and slotted rotors for my &rsquo;04 Land Cruiser that nobody else carries. Falcon Brakes had them in stock and shipped fast.&rdquo;</p>
            <div class="cdr-review-card__author">
                <span class="cdr-review-card__avatar" aria-hidden="true">J</span>
                <div>
                    <div class="cdr-review-card__name">James M.</div>
                    <div class="cdr-review-card__meta">Houston, TX</div>
                </div>
            </div>
        </div>
        <div class="cdr-review-card" aria-hidden="true">
            <div class="cdr-review-card__stars" role="img" aria-label="5 out of 5 stars">&#9733;&#9733;&#9733;&#9733;&#9733;</div>
            <p class="cdr-review-card__quote">&ldquo;I drive a modified Subaru WRX and needed performance brake kits that could handle track days. Great price and fast shipping.&rdquo;</p>
            <div class="cdr-review-card__author">
                <span class="cdr-review-card__avatar" aria-hidden="true">S</span>
                <div>
                    <div class="cdr-review-card__name">Sofia R.</div>
                    <div class="cdr-review-card__meta">Miami, FL</div>
                </div>
            </div>
        </div>
        <div class="cdr-review-card" aria-hidden="true">
            <div class="cdr-review-card__stars" role="img" aria-label="5 out of 5 stars">&#9733;&#9733;&#9733;&#9733;&#9733;</div>
            <p class="cdr-review-card__quote">&ldquo;Ordered entry-level rotors for my wife&rsquo;s Corolla. Super affordable, arrived within 5 days, and fit perfectly.&rdquo;</p>
            <div class="cdr-review-card__author">
                <span class="cdr-review-card__avatar" aria-hidden="true">D</span>
                <div>
                    <div class="cdr-review-card__name">Derek K.</div>
                    <div class="cdr-review-card__meta">Chicago, IL</div>
                </div>
            </div>
        </div>
        <div class="cdr-review-card" aria-hidden="true">
            <div class="cdr-review-card__stars" role="img" aria-label="5 out of 5 stars">&#9733;&#9733;&#9733;&#9733;&#9733;</div>
            <p class="cdr-review-card__quote">&ldquo;I run a small shop and we stock rotors from Falcon Brakes for our rare and import jobs. They&rsquo;ve never let us down.&rdquo;</p>
            <div class="cdr-review-card__author">
                <span class="cdr-review-card__avatar" aria-hidden="true">T</span>
                <div>
                    <div class="cdr-review-card__name">Tony C.</div>
                    <div class="cdr-review-card__meta">Phoenix, AZ</div>
                </div>
            </div>
        </div>
        <div class="cdr-review-card" aria-hidden="true">
            <div class="cdr-review-card__stars" role="img" aria-label="5 out of 5 stars">&#9733;&#9733;&#9733;&#9733;&#9733;</div>
            <p class="cdr-review-card__quote">&ldquo;Bought a full brake kit for my F-350. The rotors and pads arrived well-packaged and ahead of schedule.&rdquo;</p>
            <div class="cdr-review-card__author">
                <span class="cdr-review-card__avatar" aria-hidden="true">M</span>
                <div>
                    <div class="cdr-review-card__name">Marcus N.</div>
                    <div class="cdr-review-card__meta">Atlanta, GA</div>
                </div>
            </div>
        </div>
        <div class="cdr-review-card" aria-hidden="true">
            <div class="cdr-review-card__stars" role="img" aria-label="5 out of 5 stars">&#9733;&#9733;&#9733;&#9733;&#9733;</div>
            <p class="cdr-review-card__quote">&ldquo;I was skeptical ordering brakes online but Falcon Brakes made it seamless. Easy fitment and fast shipping.&rdquo;</p>
            <div class="cdr-review-card__author">
                <span class="cdr-review-card__avatar" aria-hidden="true">L</span>
                <div>
                    <div class="cdr-review-card__name">Laura P.</div>
                    <div class="cdr-review-card__meta">Seattle, WA</div>
                </div>
            </div>
        </div>
        </div>
    </div>
</section>'
WHERE identifier = 'cdr_home_reviews';

-- header menu (Magelab_AdvancedMainMenu, admin: Content > Advanced Main Menu): the mockup nav is
-- Home, About us, Catalog, Wholesale, Shipping, Blog, Contact Us. CDR's "Products" (collections.html)
-- becomes "Catalog"; CDR's own inactive "Catalog" (/vehiclecatalog) stays off; Wholesale on.
UPDATE advanced_mainmenu_item_entity_varchar v
JOIN eav_attribute a ON a.attribute_id = v.attribute_id AND a.attribute_code = 'name'
SET v.value = 'Catalog'
WHERE v.value = 'Products'
  AND v.entity_id IN (SELECT entity_id FROM advanced_mainmenu_item_entity WHERE level = 1);
UPDATE advanced_mainmenu_item_entity_int i
JOIN eav_attribute a ON a.attribute_id = i.attribute_id AND a.attribute_code = 'is_active'
JOIN advanced_mainmenu_item_entity_varchar v ON v.entity_id = i.entity_id AND v.store_id = 0 AND v.value = 'Wholesale'
JOIN eav_attribute an ON an.attribute_id = v.attribute_id AND an.attribute_code = 'name'
SET i.value = 1
WHERE i.entity_id IN (SELECT entity_id FROM advanced_mainmenu_item_entity WHERE level = 1);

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
