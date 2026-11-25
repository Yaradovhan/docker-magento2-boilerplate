# falconbrakes.com — current site findings

Found while reviewing the current Falcon store (November 2026). Most are settings or content
inherited from the CDR / DBC store the Falcon database was cloned from. Checked against a
copy of the production database from 2026-07-27 and, where marked, against the live site.

## High priority

1. **Search results crash (HTTP 500).** Live: `/catalogsearch/result/?q=rotor` fails after
   ~37 s with a PHP memory fatal. Cause: the GA4 `view_item_list` data layer block for search
   (module MageLab_Ga4) renders in the page head and loads every matching product before the
   list applies its page size (3,969 products for "rotor"). The CDR codebase does not use this
   module, so the move to the CDR engine removes the problem; a separate hotfix is possible if
   the live site needs it earlier.
2. **Order emails go out as CDR and are copied to CDR / DBC addresses.** Sender is
   "Sales Dept." `crossdrilledrotors@gmail.com`; every order confirmation is also copied to
   `hansellauto@gmail.com`, `crossdrilledrotors@gmail.com`, `mike@crossdrilledrotors.ca`,
   `salesdbcbrakes@gmail.com` (Sales Emails → Order → Send Order Email Copy To). Customer
   data of Falcon orders reaches another store's staff. Store name is empty, so emails read
   "Thank you for your order from store".
3. **Analytics of another store on Falcon.** HTML Head → Scripts and Style Sheets (store view)
   loads CDR's GTM `GTM-P4LQC89D`, CDR's GA4 `G-QC7F3RFW14` and a Facebook Pixel next to
   Falcon's `GTM-WLLX6499`; the footer adds `GTM-PHBP4XR3`. Falcon traffic may be counted in
   CDR's analytics. Please confirm which tags belong to Falcon.
4. **Live chat belongs to CDR's Zendesk** (`crossdrilledrotors.zendesk.com`): visitors see
   "Welcome to DBC brakes!" and Falcon chats land in CDR's Zendesk.

## Store settings

5. Default country in the checkout address is **Canada** (`general/country/default = CA`)
   for a US store (store address: Bay Harbor Islands, FL).
6. Discount popup (MageLab discount popup settings): "DBC ROTORS & PADS", "Made in Canada",
   "Ships from Canada".
7. Head meta from DBC: `DC.title` "Dbc Brake, Performance Rotors, Disc Brake Rotor",
   `geo.region` CA; default meta description / keywords "Canada's first choice to all
   canadian brake rotors…"; page titles "Canadian Brake Specialist".
8. Shipping method name "Canada Post Next Day" (table rates).
9. Klaviyo SMS consent text at checkout still has placeholders: "[company name]",
   "Privacy Policy [link] & Terms of Service [link]".
10. No email logo uploaded (Content → Design → Configuration → Transactional Emails); the
    current theme falls back to the Luma logo in emails.

## Content

11. FAQ, Returns, Warranty, Terms, Privacy Policy pages are empty (live too) but linked in
    the footer.
12. Contact Us shows a placeholder phone number, **1-800-555-0199**; Store Information has
    no phone, so the phone is missing from the header help bar and footer.
13. CMS page titles: About Us "… Specialist in Canada", Wholesale "Canadian Brake
    Specialist", 404 "falconbraces.com" (typo).
14. Some vehicle categories show no products: their product links point to deleted
    products (e.g. Mazda 2 2017 1.5L L4: 110 links, no existing products).

## Performance

15. Homepage kit photos are heavy: `xdb-brake-kit.jpg` 1.5 MB (a 1920×1920 PNG with a
    .jpg name), `ss-brake-kit.jpg` 0.9 MB, `black-kote-kit.jpg` 0.65 MB. Recommended: WebP
    or JPEG around 150 KB.
