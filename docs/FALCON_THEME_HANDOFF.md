# Falcon theme — implementation handoff (CDR theme × Falcon brand)

**Status:** design approved (homepage, desktop + responsive).
**Goal:** falconbrakes.com gets the crossdrilledrotors.ca (CDR) frontend theme, meaning the same layout, components and JS behaviour, restyled in Falcon's brand. **This is a reskin, not a redesign.** Reuse CDR markup and components wherever possible, and change tokens, logo and content.

Reference mockup: `reference-homepage-mockup.html`, the approved artboard. It's a design-canvas file, so read its inline styles as the spec. Don't ship it. Image areas are labelled placeholders (`[PHOTO — …]`).

---

## 0. Before writing code (do this first, report back)

1. Locate the CDR theme in the CDR codebase: vendor/name, parent (Luma / Blank / custom), LESS structure, custom modules it depends on (vehicle selector / My Garage, header icons, homepage widgets).
2. Inspect the current Falcon theme (`app/design/frontend/falcon/theme`, Luma-based, Open Sans + Inter, Luma-Icons). List what is customised there and must survive: FishPig blog templates, checkout tweaks, tracking.
3. Propose the theme strategy and **wait for my OK**. The default proposal:
   - bring the CDR theme into the Falcon repo as-is (parent),
   - create a child theme `Magelab/falcon` (`parent` = CDR theme) holding **only** overrides: `_theme.less` variables, logo, `_extend.less`, minimal template overrides,
   - keep the module dependencies of the CDR theme (vehicle selector, garage) installed and configured on Falcon.
   If the CDR theme can't be a parent cleanly (hard-coded CDR strings or colours in templates), list those spots and propose making them configurable in the CDR theme rather than forking.
4. Follow Magelab conventions for any PHP (strict types, constructor promotion, plugins over preferences, `src/` layout).

---

## 1. Design tokens (override in child `_theme.less`)

| Token | CDR (current) | Falcon (new) |
|---|---|---|
| Font family (all text) | Archivo + IBM Plex Mono labels | **Inter** 400/500/600/700/800/900 (self-host woff2, no Google CDN) |
| Heading weight | 700–800 | **900**, letter-spacing −0.02…−0.03em |
| H1 | 68px / 700 | **72px / 900**, line-height 1.02 |
| H2 section | 42–44px / 800 | **44px / 900** |
| Primary / accent | #C8102E | **#D9362E** |
| Accent hover / text-on-light accent (AA) | — | **#B8241D** |
| Ink (headings) | #15171B | **#1B1B1B** / #222222 |
| Body text | #33383F / #5C6270 | **#5D5D5D** (muted #666666) |
| Light section bg | #F4F5F6 | **#F7F7F7** |
| Dark sections | #111214 | **#000000** |
| Borders | #E6E7EA | **#EEEEEE** / #E5E5E5 |
| Card radius | 10px | **12px** (buttons/inputs stay 6px) |
| Card shadow | border only | border #EEE + `0 4px 16px rgba(0,0,0,.05)` |
| Review stars | accent red | **#F8B92A** |
| Eyebrow labels | IBM Plex Mono 11px | **Inter 800, 11px, uppercase, letter-spacing .14em** |
| Primary button text | 600 | **800**, uppercase allowed on CTAs (`SEARCH →`) |

The IBM Plex Mono label style is dropped. Every place that used it switches to the Inter eyebrow style.

---

## 2. Homepage, block by block (top → bottom)

The CDR homepage order stays, with one exception: **the CDR promo banner block (Black Week) is NOT used on Falcon.** It was explicitly removed. Don't port it to the Falcon homepage.

1. **Top bar** (CDR component). Black #000. Content goes in a CMS block (`falcon_top_bar`). The mockup text is temporary, so keep it editable.
2. **Header** (CDR layout). White, 1px #EEE bottom border. Falcon logo (skewed "FALCON" + red wing + "PERFORMANCE BRAKES" tag; use the real `falcon-logo.png`/SVG from `media/logo`). Nav: Home, About us, Catalog, Wholesale, Shipping, Blog, Contact Us. The active item is accent and 800. Then search ("Search part or vehicle", #F2F2F2), icon buttons for Account / Wishlist / My Garage (40px, 1px #E5E5E5, r6), and the cart button with accent background.
3. **Hero** (CDR layout, Falcon dark look):
   - background is black with the Falcon hero photo (red Porsche + drilled rotors, from the current Falcon site);
   - eyebrow pill uses the accent background: "▲ YOUR AMERICAN BRAKE SPECIALIST";
   - H1 "Brake Earlier. / Drive Safer.";
   - subcopy: "America's most reliable brake kits - designed for both daily drivers and enthusiasts. Pick your car once — we only show parts that fit it.";
   - **vehicle selector**: CDR functionality (Make → Model → Year → Trim, garage, "Or search by part number →"), in Falcon's dark-glass box: `rgba(43,34,34,.78)`, 1px `rgba(255,255,255,.1)`, r12. Title "Select Your Vehicle *for Perfect Fit*". The first select is white, inactive selects are #8C8C8C, and the button is accent "SEARCH →";
   - 4 trust chips (CDR component), restyled: `rgba(255,255,255,.08)` bg, 1px `rgba(255,255,255,.14)`, white text 16/800, with the keyword in accent. The chips: Free Shipping over $100 · 30 Day Returns · No Duties / No Fee · Lowest Price in US.
4. **Kits / collections** (CDR "Many kits" component). Heading "Difference between **Falcon** brake kits", sub "Choose the perfect kit for your driving style", link "See all collections →" with a 2px accent underline. 3 cards (XDB / Black Kote / SS) with the Falcon descriptions, CDR feature bullets prefixed ✓, and an accent CTA "Shop … →". Card: r12, border plus soft shadow.
5. **Promo mosaic** (CDR tile grid: 1 tall + 1 wide + 2 small). Falcon copy:
   - tall dark: "Free Shipping Over $100" / "Fast delivery across the USA" / "Shop now →"
   - wide dark: "Biggest Selection, Made in USA" / "The largest brake parts catalog, built domestically" / "Browse catalog"
   - small light (#F7F7F7): "Price Match + Best-in-Class Warranty" / "Top value, fully backed" / dark btn "Learn more"
   - small accent: "Easy Returns, 10% Off Your First Order" / "Shop risk-free, save right away" / "Join the list"
   Tiles should be a widget or CMS block so images and copy are admin-editable.
6. **About split** (CDR "We ship from Ontario" component, in a **black** section). Eyebrow "▲ THE AMERICAN BRAKE SPECIALIST", H2 "Your **American** Brake Specialist". It keeps the Falcon about paragraph, 3 bordered rows (Made in the USA, OEM-compatible and easy to install, Expert support, without robots) and the link "About Falcon →". Photo: Falcon's red caliper image.
7. **Reviews** (CDR row component, Falcon card style, #F7F7F7 section). H2 "Customer **reviews**", "Read all reviews →". White cards, r12, soft shadow, amber stars, initial avatar (accent at 12% bg, #B8241D letter), name and city. Source: whatever Falcon uses now. If the reviews are hard-coded, move them to a CMS block or widget.
8. **Footer** (CDR structure, black). Logo, "Get **10% off** your first order when you join the list.", email + accent Subscribe (Klaviyo/newsletter, same integration as CDR), "Questions? Call our brake techs" + phone (**TBD**). Columns: SHOP (Catalog, Brake kits, Rotors, Pads), SUPPORT (Shipping, Returns, Warranty, FAQ, Contact Us), COMPANY (About us, Wholesale, Blog, Privacy Policy, Terms). Bottom row: © Falcon Performance Brakes, payment methods.

Everything else (PLP, PDP, cart, checkout, account, blog) takes the CDR theme as-is with the Falcon tokens. No per-page design was made, so apply the tokens and flag anything that looks off.

---

## 3. Content & config

- All homepage copy goes in CMS blocks or widgets, never hard-coded in phtml.
- Store config to check: logo, favicon, default title "FalconBrakes.com", store phone, newsletter or Klaviyo list IDs (Falcon's own, **not** CDR's), GTM container (Falcon's).
- Make sure no CDR strings leak: "DBC", "Canadian", "Ontario", the CDR phone 1-877-251-4372, "BF2026".

## 4. Open questions (don't guess, ask)

1. **Brand messaging conflict:** the Falcon page title and popup say "Canadian… Made in Canada, ships from Canada", but the site copy says "American… Made in the USA". The mockup uses the American version (as on the current site). Confirm with the client before launch.
2. Falcon support phone number.
3. Should the current Falcon "save up to 23%" popup stay?

## 5. Acceptance criteria

- The child theme contains only overrides. The diff against the CDR theme is tokens, logo, a small `_extend.less` and minimal templates.
- The homepage matches the reference mockup at 1440px. At ≤768px menus stack, the mosaic collapses to a single column and the selector fields wrap.
- Text contrast meets WCAG AA. Accent text on white uses #B8241D for small text, and #D9362E is fine for large or bold text and backgrounds.
- `setup:static-content:deploy` and LESS compile are clean. Lighthouse performance is no worse than the current Falcon homepage.
- The existing GitLab CI/CD pipeline (zero-downtime deploy) works unchanged. Theme registration goes through a data patch or `config.php`.
- No CDR branding or content is visible anywhere on Falcon.
