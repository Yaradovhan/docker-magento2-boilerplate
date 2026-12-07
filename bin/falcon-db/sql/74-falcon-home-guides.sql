-- Falcon DB build, step 74: homepage "Not sure which Falcon brakes to choose?" (client, 2026-12-07,
-- Falcon-Homepage-Guide-Module-v2.zip) instead of the "Difference between Falcon brake kits" cards of step 60.
-- Two cards link to the new CMS pages rotor-guide and brake-pad-guide (step 69). Scoped .fcm styles, Inter from the theme.
-- Images: bin/falcon-db/media/wysiwyg/falcon-rotors-guide-card.jpg and falcon-pads-guide-card.jpg -> pub/media/wysiwyg/
-- (dev: shared/pub/media; at launch launch-media.sh copies them). Edit later in Content > Blocks > cdr_home_collections.
-- After applying: flush the cache. Idempotent.

UPDATE cms_block SET is_active = 1, content =
'<!-- ===== Falcon homepage module: Rotor & Pad guides ===== -->
<style>
.fcm{--red:#d9362e;--ink:#0b0b0b;--mute:#5c5c5c;--line:#ececec;font-family:Inter,system-ui,-apple-system,"Segoe UI",Arial,sans-serif;color:var(--ink);-webkit-font-smoothing:antialiased}
.fcm *{box-sizing:border-box;min-width:0}
.fcm .fcm-wrap{max-width:1200px;margin:0 auto;padding:clamp(48px,6vw,88px) max(4vw,16px)}
.fcm .fcm-head{display:flex;flex-wrap:wrap;justify-content:space-between;align-items:flex-start;gap:16px 32px}
.fcm .fcm-head>div{flex:1 1 420px;max-width:760px}
.fcm h2{font-weight:900;font-size:clamp(32px,4.4vw,52px);line-height:1.04;letter-spacing:-.035em;margin:0;text-wrap:balance}
.fcm h2 span{color:var(--red)}
.fcm .fcm-sub{color:var(--mute);font-size:clamp(16px,1.6vw,18px);margin:14px 0 0;max-width:60ch;line-height:1.5}
.fcm .fcm-all{font-weight:700;font-size:16px;color:var(--ink);text-decoration:none;border-bottom:2px solid var(--red);padding-bottom:4px;margin-top:10px;white-space:nowrap}
.fcm .fcm-grid{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:24px;margin-top:36px}
@media(max-width:820px){.fcm .fcm-grid{grid-template-columns:minmax(0,1fr)}}
.fcm .fcm-card{display:flex;flex-direction:column;background:#fff;border:1px solid var(--line);border-radius:16px;padding:20px 20px 26px;text-decoration:none;color:inherit;box-shadow:0 1px 2px rgba(0,0,0,.03);transition:border-color .2s,box-shadow .2s,transform .2s}
.fcm .fcm-card:hover,.fcm .fcm-card:focus-visible{border-color:var(--red);box-shadow:0 18px 40px rgba(0,0,0,.08);transform:translateY(-2px);outline:none}
.fcm .fcm-img{aspect-ratio:11/3;display:flex;align-items:center;justify-content:center;overflow:hidden}
.fcm .fcm-img img{width:100%;height:100%;object-fit:contain;display:block;transition:transform .35s}
.fcm .fcm-card:hover .fcm-img img{transform:scale(1.03)}
.fcm .fcm-body{padding:18px 12px 0;display:flex;flex-direction:column;flex:1}
.fcm .fcm-tag{display:inline-block;align-self:flex-start;background:#fdecea;color:var(--red);font-weight:800;font-size:12px;letter-spacing:.06em;text-transform:uppercase;padding:5px 10px;border-radius:999px;margin-bottom:12px}
.fcm h3{font-weight:800;font-size:clamp(22px,2.2vw,28px);letter-spacing:-.02em;line-height:1.15;margin:0}
.fcm .fcm-desc{color:var(--mute);font-size:16px;line-height:1.55;margin:10px 0 18px;padding-bottom:18px;border-bottom:1px solid var(--line)}
.fcm ul{list-style:none;margin:0 0 22px;padding:0;display:grid;gap:10px;font-size:15.5px;color:#333}
.fcm li{display:flex;gap:9px;align-items:baseline}
.fcm li::before{content:"✓";color:var(--ink);font-weight:600;flex:none}
.fcm .fcm-cta{margin-top:auto;display:inline-flex;align-items:center;gap:8px;align-self:flex-start;font-weight:800;font-size:16px;color:var(--red)}
.fcm .fcm-cta i{font-style:normal;transition:transform .2s}
.fcm .fcm-card:hover .fcm-cta i{transform:translateX(4px)}
@media (prefers-reduced-motion:reduce){.fcm *{transition:none!important}}
</style>
<section class="fcm" aria-labelledby="fcm-title">
  <div class="fcm-wrap">
    <div class="fcm-head">
      <div>
        <h2 id="fcm-title">Not sure which <span>Falcon</span> brakes to choose?</h2>
        <p class="fcm-sub">Compare every Falcon rotor and brake pad side by side, then pick the one that fits how you drive.</p>
      </div>
      <a class="fcm-all" href="{{store direct_url="collections.html"}}">See all collections →</a>
    </div>

    <div class="fcm-grid">
      <a class="fcm-card" href="{{store direct_url="rotor-guide"}}">
        <div class="fcm-img"><img src="{{media url="wysiwyg/falcon-rotors-guide-card.jpg"}}" alt="Falcon blank, cross-drilled, slotted and drilled & slotted brake rotors" width="1320" height="360" loading="lazy"></div>
        <div class="fcm-body">
          <span class="fcm-tag">Rotor guide</span>
          <h3>Compare brake rotors</h3>
          <p class="fcm-desc">Blank, cross-drilled, slotted or both? See how each design handles heat, noise and wet roads.</p>
          <ul>
            <li>4 designs, side by side</li>
            <li>Silver Geomet, Black Kote &amp; G3000 Grey finishes</li>
            <li>Ratings for heat, quietness &amp; wet bite</li>
          </ul>
          <span class="fcm-cta">Compare rotors <i>→</i></span>
        </div>
      </a>

      <a class="fcm-card" href="{{store direct_url="brake-pad-guide"}}">
        <div class="fcm-img"><img src="{{media url="wysiwyg/falcon-pads-guide-card.jpg"}}" alt="Falcon Evo Carbon, Ceramic, Kevlar HD, OE Formula and Metallic brake pad boxes" width="1320" height="360" loading="lazy"></div>
        <div class="fcm-body">
          <span class="fcm-tag">Brake pad guide</span>
          <h3>Compare brake pads</h3>
          <p class="fcm-desc">Carbon, Ceramic, Kevlar HD, OE Formula or Semi Metallic? Find the pad made for your driving.</p>
          <ul>
            <li>5 formulas, side by side</li>
            <li>Filter by daily, track, towing or off-road</li>
            <li>Ratings for dust, noise, bite &amp; fade</li>
          </ul>
          <span class="fcm-cta">Compare brake pads <i>→</i></span>
        </div>
      </a>
    </div>
  </div>
</section>
<!-- ===== /Falcon homepage module ===== -->'
WHERE identifier = 'cdr_home_collections';

SELECT identifier, is_active, LENGTH(content) len, content LIKE '%rotor-guide%' guides FROM cms_block WHERE identifier = 'cdr_home_collections';
