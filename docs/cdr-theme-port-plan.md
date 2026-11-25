> **ЗАСТАРІЛО (2026-11-21).** Напрям змінено: Falcon стає клоном CDR з брендом Falcon. Цей план (перенесення
> теми CDR на Falcon) відкладено, тема деактивована. Актуальний план — `docs/falcon-cdr-engine-plan.md`.

# Falcon — перенесення теми CDR (варіант A: лише вигляд)

Замовник попросив перенести тему CDR на falconbrakes.com зі зміною акцентних кольорів.
Рішення 2026-11-19: переносимо **тільки вигляд**. Каталог, фітмент (Thanking, дерево категорій
make/model/year/trim), PartsFinder і VehicleCatalog Falcon лишаються як є. Модулі CDR
(VirtualCatalogAutomotive, Garage, LayeredNavigation) **не** переносимо.

Репозиторій: `application/` (gitlab `magento.ecommerce.lab/falcon`), гілка `feature/magelab-falcon-theme`
від `gitlab/main` 3686d23b. Upstream знято, щоб випадково не запушити в main.

## Звідки беремо тему

Беремо з **CCP** (`~/www/prj`, canadiancarparts.com), а не з самого CDR. Дизайн там той самий
(CCP — клон CDR, тему лише перейменували й перефарбували), але вже підготовлений під інший бренд:

- семантичний червоний винесено в окремі токени `@cdr-error` / `@cdr-error-strong` / `@cdr-sale`,
  тож зміна акценту не зачіпає помилки, знижки й «немає в наявності»;
- `@pdp-red` батьківської теми перекрито в дочірній (`Magento_Catalog/web/css/source/_extend.less`);
- є стилі листів (`_email-variables.less`, `_email-extend.less`);
- телефон береться з одного місця (view model `StoreContact`), ключ Zendesk передається
  параметром `chat_key` у layout;
- Lighthouse-фікси (без повного jQuery UI на кожній сторінці, слот під смугу авто на PDP).

Батьківська `crossdrilledrotors/theme` у CCP відрізняється від CDR лише двома файлами
(`product/view/addtocart.phtml`: телефон через StoreContact, текст «Free shipping over $100»;
`product/view/attribute.phtml`: прибрано блок «Other Brakes kits» з банерами CDR).

Шлях у Falcon такий самий, як у CDR і CCP:
- `app/design/frontend/crossdrilledrotors/theme`, батьківська (на Magento/blank);
- `app/design/frontend/MageLab/falcon`, дочірня («MageLab Falcon»).

Так виправлення з CDR / CCP можна переносити звичайним `diff -r`. Класи `cdr-*` / `ccp-*` у CSS
і JS не перейменовуємо: ризик без користі.

## Етап 0. Підготовка

| # | Крок | Стан |
|---|---|---|
| 0.1 | Гілка `feature/magelab-falcon-theme` від свіжого `gitlab/main` | ✅ 2026-11-19 |
| 0.2 | Палітра = кольори проду Falcon (рішення 2026-11-19) | ✅ виставлено |
| 0.3 | Логотип і favicon лишаються ті, що на проді; банери й тексти головної по можливості лишаються; решта (PDP-блоки Falcon, умови доставки, контакти) теж лишається | ✅ рішення 2026-11-19 |
| 0.4 | Шрифти: Archivo + IBM Plex з CDR (частина дизайну CDR) | ✅ лишаємо |
| 0.5 | Локальне середовище Falcon: `https://falcon.m2.loc`, база з дампу проду 2026-07-27 (вже імпортована, `falconbrakes_m2.sql` повторно не заливали), `setup:upgrade` пройшов, тема `MageLab/falcon` зареєстрована (theme_id 7, батько `crossdrilledrotors/theme` id 4), не призначена. Локально немає `pub/media/wysiwyg` і `logo/`: картинки CMS і логотип з адмінки показуються заглушками, для етапу 4 їх треба підтягнути з проду | ✅ 2026-11-19 |
| 0.6 | Скріни поточного Falcon (головна, категорія, товар, кошик, checkout, акаунт), десктоп і 375 px: для порівняння і звіту | ⏳ |

## Етап 1. Каркас теми ✅ 2026-11-19 (не закомічено)

- Скопійовано з CCP HEAD ef03e29a (`git archive`, лише файли з git): 271 файл, 5.5 MB.
- `registration.php` → `frontend/MageLab/falcon`, `theme.xml` → «MageLab Falcon»,
  батьківська `crossdrilledrotors/theme`.
- Прибрано: `web/magepack` (на Falcon немає MageSuite_Magepack), логотипи CCP, favicon,
  apple-touch-icon, `logo_email.png`.
- Логотип як на проді: `web/images/falcon-logo.png` зі старої теми (1920×543, 198 KB).
  Посилання в `Magento_Theme/layout/default.xml` оновлено. Favicon у темі не задаємо: лишається
  завантажений в адмінці (`media/favicon/stores/1/favicon-512x512.png`), як на проді.
- Палітра проду (CSS-змінні `--falcon-*` з `falcon/theme/web/css/falcon-theme.css`, звірено
  з CSS falconbrakes.com 2026-11-19) у `redesign/_tokens.less`:

  | Токен | Значення | Звідки |
  |---|---|---|
  | `@cdr-accent` | `#D9362E` (4.65:1 на білому) | `--falcon-red`, 88 використань |
  | `@cdr-accent-hover` | `#B92D27` | `--falcon-red-dark` |
  | `@cdr-accent-active` | `darken(hover, 6%)` | на проді немає |
  | `@cdr-accent-soft` | `#FBEBEA` | `rgba(217,54,46,.1)` на білому |
  | `@cdr-ink` | `#1B1B1B` | `--falcon-ink` |
  | `@cdr-muted` | `#666666` | `--falcon-muted` |
  | `@cdr-border` | `#E6E6E6` | `--falcon-border` |
  | `@cdr-border-control` | `#D3D3D3` | `--falcon-grey` |
  | `@cdr-surface-subtle` | `#F4F4F4` | `--falcon-surface` |

  Семантичний червоний (`@cdr-error` `#C8102E`, `@cdr-sale`) лишився з CCP. Решта нейтральних
  (body, secondary, placeholder) — з CDR.
- 9 base64 SVG-іконок меню акаунта (`_account.less`) перекодовано в `#D9362E`.
  Якщо палітра колись зміниться, їх треба перекодувати знову: LESS-змінна в base64 не потрапляє.
- Ключ Zendesk у `chat_key` — той самий, що у віджета на проді (спільний акаунт агенції, як у CDR).
- Тема ще **не призначена** магазину. Поки не закрито етап 2, її не можна вмикати: layout
  посилається на класи, яких у Falcon немає (див. таблицю).

## Етап 2. Залежності ✅ 2026-11-19 (не закомічено)

Тема більше не посилається на класи, яких у Falcon немає (перевірено скриптом
по автозавантажувачу Falcon: класи з layout і шаблонів). Батьківську тему
`crossdrilledrotors/theme` не чіпали: усе перекрито в дочірній `MageLab/falcon`.
Локально тему призначено (website base, лише локальна база), головна, категорія,
PDP, пошук, кошик, логін і 404 віддають 200 без помилок від теми.

| Що | Як вирішено |
|---|---|
| `RedesignHeader`, `RedesignNav`, `StoreContact` | перенесено в `MageLab_ThemeExtension` (namespace **MageLab**); меню з `MageLab_AdvancedMainMenu` (той самий модуль, що в CCP) |
| `ProductBrand` | перенесено з перевіркою: у Falcon немає атрибута `brand`, читаємо `manufacturer`; без перевірки `getAttributeText()` падав би fatal error |
| `ListPrice` (картка в категорії й пошуку) | перенесено в `MageLab_ThemeExtension`; чипи атрибутів і кнопка «Select Vehicle» для configurable вимкнені (у Falcon лише прості товари) |
| `Thanking\Catalog\ViewModel\ProductImage` (мої замовлення) | той самий контракт у `MageLab_ThemeExtension\ViewModel\ProductImage` |
| Гараж (`Magelab_Garage`) | прибрано з шапки й sticky bar: у Falcon гаража немає |
| Фіндер (`Magelab\VehicleCatalog\Block\Vehicle\Filter`) | розмітка CDR на даних Falcon: марки з `VehicleData::getMakeOptions()`, каскад `Thanking_Catalog/js/filter` (`carsearch/ajax/category`), гідратація `MageLab_VehicleCatalog/js/preselect`; без «Add to garage», «Your vehicle / Reset» і «View parts» |
| `category/products.phtml` батьківської | стандартний шаблон Magento: у CDR там акордеон ліній CDR за їхніми `brake_type` id |
| PDP `addtocart.phtml` | buy box CDR без банерів посадки й fact grid (атрибути віртуального каталогу) і без «Make an Offer»; повернуто приховані поля Falcon `note` і `carinfo`, які Thanking пише в позицію кошика |
| `layer/filter.phtml` | стандартна навігація: позначений пункт веде на remove URL |
| Оверрайди `Magelab_Garage`, `Magelab_VirtualCatalogAutomotive`, `Magefan_FacebookPixel`, `Magento_ConfigurableProduct` | видалено з дочірньої теми |
| Тексти CCP | «Canadian Car Parts» у футері й 404 → Falcon Performance Brakes; PDP trust cards «Ships across Canada» 🍁 → «Free shipping across the USA» і «30 day returns» |

Не перенесено: `HomeStructuredData` (JSON-LD головної). Модульний layout
діяв би і на поточну тему проду, тому зробимо його на етапі 4.

Помічено для наступних етапів:
- футер, колонка Shop: посилання на категорії CCP (Brake, Suspension, Steering, Driveline) → етап 3;
- PDP: знижка двічі з різними відсотками («Save 24%» біля ціни і «You save … (25%)»),
  переваги дублюються (trust cards, рядок «Free Shipping / 30 Day Returns…», смуга
  «No Duties / No Fee…») → етап 6;
- секцій головної немає, доки немає CMS-блоків `cdr_home_*` → етап 4;
- телефон і назва магазину в Store Information порожні (локальна база з липня),
  тому help bar на PDP і телефон у футері не показуються → звірити з продом.

Нотатки середовища:
- на macOS регістр в іменах папок не розрізняється: `Magelab_VehicleCatalog` і
  `MageLab_VehicleCatalog` у темі — одна папка;
- з LiteMage локальні сторінки віддаються з `Cache-Control: public, max-age=86400`,
  тому після змін браузер може показувати стару версію: перевіряти в чистому профілі;
- сторінка 404 за довільним URL падає на FishPig (немає бази WordPress локально),
  саму 404 видно на `/cms/noroute/index`.

Зберегти функціонал Falcon, якого немає в CDR:
- MageLab_PartsFinder (`vehicle-bar.phtml`, `partsfinder.phtml`);
- MageLab_Checkout (ціна за одиницю в кошику);
- MageLab_Wishlist;
- спецпропозиції в кошику (`special-offers.phtml`);
- сторінка `/vehiclecatalog`;
- PDP-блоки `falcon-story` / `support` / `related` / `summary-extras` / `more-information`, CMS-блок опису (hotfix 08.2026);
- `locked-details.js`, `pdp-qty.js`;
- сторінка доставки, логін / реєстрація Falcon.

## Етап 3. Шапка, меню, футер ✅ 2026-11-19 (не закомічено)

| Що | Як зроблено |
|---|---|
| Смуга над шапкою | CMS-блок `cdr_home_utility` з перевагами Falcon («Free shipping over $100 · Sales tax included, no hidden fees · 30-day returns · Track an order»), створює патч `MageLab\ThemeExtension\Setup\Patch\Data\CreateRedesignChromeCmsBlocks`. Поточна тема проду блок не показує |
| Меню | з `MageLab_AdvancedMainMenu` (адмінка Falcon); запасний список у шаблоні = ті самі пункти (`shipping-info`, `contact-us`, `vehiclecatalog`) |
| Авто в шапці | гаража немає; обраний автомобіль показує фіндер (гідратація з сесії працює). Окремий бейдж авто в шапці не робили |
| Мобільне меню | `cdr-header.js` (drawer, 7 пунктів), `falcon-mobile-menu.js` не потрібен |
| Футер, колонки | з CMS-блоків проду `cms-footer-quick-links` і `cms-footer-support`: `FooterLinks` розбирає `<nav><strong>…</strong><a>…</a></nav>` у колонки CDR (мобільний акордеон працює), редагування лишається в Content → Blocks; сітка під 2 колонки (`cdr-footer__main--cols-2`) |
| Футер, бренд | слоган Falcon «America's trusted source…» і «Get 10% off your first order» над формою розсилки, як на проді |
| Футер, нижній рядок | «© рік Falcon Performance Brakes. All rights reserved.», Privacy Policy, Terms; «Visa · Mastercard · Amex» з CDR прибрано (на проді немає) |
| Телефон | з Store Information, локально порожній, тому не показується |
| Чат | ключ Zendesk проду, відкладене завантаження CDR |

Перевірено (локально, тема призначена): головна, категорія, PDP, пошук, кошик, логін, 404
віддаються в `MageLab/falcon`; знімки десктоп і 375 px, бургер-меню, мінікошик, без JS-помилок.

Помічено:
- чат Zendesk сам розгортається з привітанням «Welcome to DBC brakes!» (тригер спільного
  акаунта агенції, на проді те саме), на телефоні закриває пів екрана → питання до замовника;
- попап знижки «DBC ROTORS & PADS … Made in Canada / Ships from Canada» — це налаштування
  `MageLab_ThemeExtension` DiscountPopup в адмінці Falcon (не Klaviyo), правиться там;
- пошук показує всі результати на одній сторінці («Items 1 - 3969 of 3969», ~30 с), категорії
  ж по 21 → етап 5; на проді той самий пошук віддав 500 через 37 с (один запит);
- на картці в категорії «NOTES» двічі (зелений Thanking з авто і наш) та чипи
  «Driver Profile / Precision» з `getProductDetailsHtml`; порожня секція «Special offers» під
  лістингом → етап 5.

Локальне середовище: двигун пошуку перемкнуто на `opensearch` (префікс `falcon_local`, лише
локальна база); у nginx (`images/application/nginx/config/https-application.conf.template`,
зовнішнє репо, не закомічено) збільшено FastCGI-буфери, інакше пошук давав 502.

## Етап 4. Головна ✅ 2026-11-19 (не закомічено)

Блоки головної створює патч `MageLab\ThemeExtension\Setup\Patch\Data\CreateRedesignCmsBlocks`
(у ньому ж смуга переваг з етапу 3), фікстури в `modules/module-theme-extension/src/fixtures/cms/redesign/`.
Наявні блоки патч не перезаписує, адмін редагує їх у Content → Blocks. Поточна тема проду ці
блоки не показує. Тексти й картинки з поточної головної проду, розмітка CDR:

| Блок | Вміст |
|---|---|
| `cdr_home_hero` | `wysiwyg/hero-bg.png`, «Brake Earlier. Drive Safer.», підзаголовок проду; над ним мітка «Falcon Performance Brakes» |
| фіндер (код) | заголовок проду «Select your vehicle for a perfect fit», Make / Model / Year / Trim |
| `cdr_home_trust` | No duties / No fee, Lowest price in the US, Free shipping over $100, 30 day returns; іконки CDR перефарбовані в `#D9362E`, патч кладе їх у `pub/media/wysiwyg/falcon/trust/` |
| `cdr_home_collections` | «Difference between Falcon brake kits»: XDB, Black Kote, SS з фото проду; посилання на `/vehiclecatalog` (на проді там `#`) |
| `cdr_home_offers` | 4 промо-плитки проду з фонами `offroad-kits` / `budget-cars` / `installation-kit` / `promo-discount` і підзаголовками (додано стиль `cdr-offer__text`); ведуть на `/vehiclecatalog` (на проді `/catalog/`, локально такого маршруту немає) |
| `cdr_home_about` | «Your American brake specialist», текст і 4 пункти проду, `american-brakes.jpg` + маскот `falcon-mascot.png` у куті (стиль `cdr-about__mascot`) |
| `cdr_home_reviews` | «Customer reviews», 6 відгуків проду (бігучий рядок: набір двічі, другий `aria-hidden`); без «4.8 from 1,240…» і без посилання на сторінку відгуків, бо її немає |
| JSON-LD | `HomeStructuredData` (Organization + WebSite) підключено в layout теми, не модуля: країна з Store Information (US), логотип Falcon, телефон, якщо заданий |

З теми прибрано картинки CCP: hero з Ford Bronco, `about-ontario.jpg`, `collection-*.jpg`, кленовий лист.

Перевірено з фото проду (10 файлів `wysiwyg/*` скопійовано локально в `pub/media`, у git не
йдуть), десктоп і 390 px. На промо-плитках білий текст губився на світлих фото, тому додано
темний градієнт знизу, як на проді (`.falcon-promo:before`). Стара CMS-сторінка `home-page-falcon` не
змінювалась, з новою темою вона лише не рендериться (`cms_page display=false`), тож відкат =
повернути тему.

Помічено: фото комплектів на проді важкі: `xdb-brake-kit.jpg` 1.5 МБ (насправді PNG 1920×1920
з розширенням .jpg), `ss-brake-kit.jpg` 0.9 МБ, `black-kote-kit.jpg` 0.65 МБ; `hero-bg.png`
насправді JPEG. Для швидкості головної варто стиснути (WebP / до ~150 КБ).

Локальне середовище: після змін LESS треба чистити не лише `pub/static/frontend/MageLab`, а й
`var/view_preprocessed`, інакше CSS збирається зі старих файлів.

## Етап 5. Категорії і пошук ✅ 2026-11-19 (не закомічено)

| Що | Як зроблено |
|---|---|
| **Пошук показував усі результати** (3969 на сторінці, 30–50 с; на проді 500 через 37 с) | баг модуля Falcon `MageLab_Ga4`, не теми (у старій темі те саме): блок GTM `view_item_list` для пошуку стояв у `head.additional`, рендерився до лістингу і вантажив колекцію шару без ліміту toolbar. Перенесено в `before.body.end` (як у категорії) + запобіжник у `ViewItemList::getLayerDataLayer()` (не вантажить колекцію сам). Тепер «Items 1 - 21 of 3969», ~7 с на холодну, подія GA4 з товарами сторінки. **Це виправлення варто випустити на прод окремо, не чекаючи теми** |
| Картка: подвійні «NOTES» | нотатку CDR прибрано з `list.phtml`; лишилась нотатка Falcon з авто категорії (плагін `MageLab_Catalog` на `getReviewsSummaryHtml`) |
| Чипи «Driver Profile: Spirited driver / Precision: Precise fit» | теж із `MageLab_Catalog` (`driver-profile.phtml`), однакові для всіх товарів — так і на проді; лишено → питання до замовника, чи це потрібно |
| Порожня секція «Special offers» під лістингом | `special-offers.phtml` у дочірній темі не рендерить секцію без товарів (категорія 87083 локально порожня) |
| Фільтри | стандартна layered navigation + `plp-ajax.js` CDR (AJAX, працює). Застосована група зникає зі списку (так у стандартній навігації), тому додано чипи активних фільтрів «Brake Type: Black Coat ×» з remove URL (AJAX), десктоп і мобільна панель |
| Пошук, макет | `1column`, як категорія (раніше `2columns-left` з порожньою колонкою); без блоку фільтрів лістинг на всю ширину (`:has()`): у Falcon жоден атрибут не позначений «Use in Search Results Layered Navigation» |
| `/vehiclecatalog` | картка фіндера CDR (`cdr-finder--inline`) замість старого фіндера Thanking, заголовок «Shop by vehicle» (раніше `<title>` порожній); CMS-блок `vehiclecatalog_landing` нижче не змінювався |
| Toolbar, пейджер, сортування | CDR, працюють (21 на сторінку, 9/15/21/All) |

Помічено (дані, не тема): у категоріях є «осиротілі» зв'язки з видаленими товарами
(напр. `mazda/2/2017/1-5l-l4`: 110 зв'язків, товарів немає) — така категорія порожня.

## Етап 6. Сторінка товару ✅ 2026-11-19 (не закомічено)

Порівняно з PDP проду (той самий товар): на проді є список «Store guarantees» (Free Shipping /
30 Day Returns / Guaranteed Fit / Expert Support), «Save N%» у ціні, профіль водія, нотатка
посадки, «Guaranteed fit» для авто категорії і опис у Details. Усе це дають модулі Falcon
(`MageLab_Catalog`), у новій темі воно вже є. Шаблони `falcon-summary-extras` / `falcon-related` /
`falcon-support` / `falcon-more-information` старої теми на проді не використовуються.

| Що | Як зроблено |
|---|---|
| Знижка двічі («Save 25%» + «You save $164.50 (25%)», раніше ще й 24 vs 25%) | бейдж CDR прибрано з `addtocart.phtml`; лишилось «Save N%» з ціни Falcon (`MageLab_Catalog` `final_price.phtml`), як на проді |
| Переваги тричі | прибрано trust cards CDR під фото і CMS-смугу `product_content` («No Duties / Lowest Price…», залишок клону CDR у базі, на проді не показується); лишився список Falcon «Store guarantees». Блок `custom` (неактивний CMS `product_page`) теж прибрано |
| Чипи профілю водія над назвою | контейнер `product-info-stock-sku` стояв першим (flex order 0); тепер під ціною |
| Нотатки двічі на PDP з категорії авто | у картці «Fitment notes» CDR тепер нотатка Falcon для авто категорії (логіка `notes.phtml`) + рядок «For TOYOTA CELICA 1986…»; блок нотаток модуля на PDP прибрано. Приховане поле `note` для кошика без змін (як у Falcon: нотатка товару) |
| «Підходить до авто» | блок Falcon «Guaranteed Fit: <авто>» з `MageLab_Catalog` (через Thanking `VehicleData`), працює на PDP з категорії |
| Кошик | «Add to cart» працює (повідомлення, бейдж мінікошика) |
| Help bar з телефоном | показується, коли телефон заданий у Store Information (локально порожній) |

Не змінювалось: галерея (стандартна), «back to results» CDR, вкладки Details / More Information /
Reviews, опис Falcon у Details (`story.phtml`). На `gitlab/develop` є 3 коміти про галерею
(перенесення старих зображень DBC у стандартну галерею) — врахувати при злитті.

## Етап 7. Кошик, мінікошик, checkout ✅ 2026-11-19 (не закомічено; success не перевірено)

Перевірено живим проходом: товар у кошик → кошик → мінікошик → checkout (крок доставки, тестова
адреса, Free Shipping) → крок оплати. Без JS-помилок.

| Що | Як зроблено |
|---|---|
| Кошик | шаблони CDR: рядок товару з ціною й старою ціною (`MageLab_Checkout` unit price), нотатка, «−/+», видалення, промокод у підсумку, «Proceed to Checkout» |
| Дії рядка | як у Falcon: прибрано «edit» і «move to wishlist» (`checkout_cart_item_renderers.xml`) |
| Спецпропозиції в кошику | версія CDR (таймер не скидається при перезавантаженні); без товарів секція не рендериться (раніше заголовок + таймер над порожньою каруселлю) |
| Мінікошик | drawer CDR, десктоп і телефон: товар, кількість, видалення, підсумок, Checkout / Edit cart. Червона смуга над назвою — стиль карток CDR (`.product-item-details`), лишено |
| Checkout | Webkul OneStepCheckout у хромі CDR, кроки, способи доставки (Free Shipping / US Expedited $14.99), коментар до замовлення, preconnect до Stripe / PayPal |
| Промокод | у підсумку справа, як на проді (`jsLayout` Falcon перенесено в тему); копію на кроці оплати вимкнено (`componentDisabled`): старий layout Falcon її не вимикав, тож на проді поле, ймовірно, двічі; стилі під CDR |
| Порожній кошик | CDR, «Shop now» → continue shopping URL |

Не перевірено: сторінка успішного замовлення. Замовлення локально не оформлювали: база — копія проду
з ключами Klaviyo і SMTP, тестове замовлення могло б піти подією в Klaviyo замовника і листом через
його SMTP. Перевірити на dev-сервері з вимкненими інтеграціями або після підміни ключів локально.
Локально увімкнений лише «Check / Money order» (Stripe / PayPal не налаштовані в локальній базі).

Конфіг проду (не тема), для замовника:
- `general/country/default = CA`: американський магазин за замовчуванням пропонує Canada в адресі;
- Klaviyo SMS consent: шаблонний текст з `[company name]`, `Privacy Policy [link]`.

## Етап 8. Решта ✅ 2026-11-20 (не закомічено)

| Що | Як зроблено |
|---|---|
| 404 | розмітка CCP «parts-box label», тексти Falcon («This part is not on the shelf.», приклад SKU XDB); чипи CCP-категорій (`collections/*.html`, у Falcon таких немає) → пошуки по лінійках Falcon (XDB, Black Kote, SS, rotors, pads, calipers; усі повертають товари) + «Shop by vehicle» |
| Логін / реєстрація | шаблони CDR; картинка з CMS-блоку `cms-customer-login` була фото суппорта **DBC** (`Frame_99_1.jpg`, залишок клону CDR). Патч `UseFalconLoginVisual` кладе фото Falcon з проду (`auth-brake-bg.jpg`) у `pub/media/wysiwyg/falcon/` і міняє картинку в блоці, лише якщо там досі DBC; блок лишається редагованим |
| About / Contact / Shipping / Wholesale | CMS-сторінки Falcon (`MageLab_FalconContent`) у розмітці `falcon-*`; вміст не змінювався (його рендерить і поточна тема). Їхні стилі перенесено: `web/css/falcon-cms-pages.css` (правила `falcon-theme.css` для цих класів + змінні `--falcon-*`, згенеровано вибіркою) і `falcon-shipping-page.css` як є; підключені на `cms_page_view` |
| Форма контактів | шаблон Falcon (`falcon-contact-page__form`), почищений від атрибутів менеджера паролів у розмітці, з порожнім полем повідомлення і слотом `form.additional.info` (капча) |
| Фіндер у CMS (Wholesale) | `Thanking_Catalog::html/search.phtml` у темі рендерить картку фіндера CDR (inline) через блок `MageLab\VehicleCatalog\Block\Finder` (VehicleData через DI) |
| Листи | у темі логотип Falcon `Magento_Email/web/logo_email.png` (360 px для показу 180 px); шапка листа світла з лінією (у CCP була темна під білий логотип). `invoice_new*.html` — стандартні Magento (умови CDR прибрано ще в CCP), інші листи CDR без канадського вмісту |
| Інлайн-стилі конфігів | `absolute_footer` (default) містить старі стилі CDR `#d82731`, але на рівні магазину його перекриває інше значення — на вітрину не потрапляє |

Не перевірено: кабінет покупця після входу (дашборд, історія замовлень з `ProductImage`), відновлення
пароля до кінця, блог FishPig (локально немає бази WordPress). Тестового покупця не створювали:
база — копія проду з ключами Klaviyo, профіль міг би піти в Klaviyo замовника.

Вміст / конфіг проду (не тема), для замовника:
- FAQ, Returns, Warranty, Terms, Privacy Policy — порожні сторінки (на проді теж), а посилання на них у футері;
- на Contact Us телефон-заглушка **1-800-555-0199**;
- «канадське» в конфігу: meta description / keywords («Canada's first choice to all canadian brake
  rotors…»), пункти попапу знижки «Made in Canada / Ships from Canada», назва тарифу «Canada Post Next
  Day», заголовки CMS-сторінок About / Wholesale («…Specialist in Canada», «Canadian Brake Specialist»);
- заголовок 404 з одруківкою «falconbraces.com»;
- в адмінці не завантажено логотип для листів: на проді (тема на Luma) листи, ймовірно, з логотипом Luma.

Знахідка про середовище: на `falcon.m2.loc` вантажаться GTM (`GTM-WLLX6499`, а також CDR-ові
`GTM-P4LQC89D`, `GTM-MJLN3X6D`) і Klaviyo з ключами проду. Під час headless-перевірок відкладений GTM
спрацьовував, тож у GA4 замовника могли потрапити перегляди з хоста `falcon.m2.loc`. Варто
вимкнути ці теги в локальній базі (етап 9).

## Етап 9. Скрипти в темі ✅ 2026-11-20 (не закомічено)

Спершу вимкнено зовнішню аналітику **в локальній базі** (прод не зачеплено), щоб перевірки з
`falcon.m2.loc` не потрапляли в GA4 / Klaviyo замовника:
- `mfgoogletagmanager/general/enabled = 0` (Magefan GTM `GTM-WLLX6499` + датлейер `MageLab_Ga4`),
  `klaviyo_reclaim_general/general/enable = 0`;
- з `design/head/includes` і `design/footer/absolute_footer` (default і store 1) вирізано блоки
  `<script>` / `<noscript>` з googletagmanager / gtag / facebook; meta-теги лишились.
- Оригінальні значення: `data/share/restore-analytics-tags.local.sql` (зовнішнє репо, `data/` у
  `.gitignore`); повернути: `docker exec -i falcon_mariadb mariadb -ufalcon -pfalcon falcon < data/share/restore-analytics-tags.local.sql`.
- Перевірено Network-логом після взаємодії (головна, PDP): GTM / GA4 / Klaviyo / Facebook не
  запитуються. Лишаються Cloudflare Turnstile, Stripe (PDP), картинки опису з `falconbrakes.com` і чат.

Скрипти теми:

| Що | Стан |
|---|---|
| `cdr-chat-loader` (відкладений Zendesk) | ключ чату з layout (той самий, що на проді). Ранній Zopim-фрагмент у `absolute_footer` магазину вимикав відкладення (чат вантажився одразу): тема вирізає його при рендері (`Magento_Theme::html/absolute_footer.phtml`), конфіг не змінюється, бо поточна тема проду вантажить чат саме ним. Після запуску теми фрагмент можна видалити в адмінці |
| `cdr-klaviyo-loader` | ключ Klaviyo з конфігу (`Klaviyo_Reclaim` override теми), нічого не захардкоджено |
| `cdr-deferred-tags` | штовхає подію `cdr_deferred` (перша взаємодія або 8 с); у GTM CDR на ній висів Clarity. Для Falcon потрібен тригер «Custom Event = cdr_deferred» у його контейнері, якщо захочуть відкладені теги |
| `Magefan_FacebookPixel` override | видалено ще на етапі 2 (модуля у Falcon немає) |
| Preload шрифтів | Archivo 400/700/800 + іконки, сайтово; на PLP / пошуку свій набір |
| «Мої відгуки» в кабінеті | у CDR кожен рядок показував ту саму картинку з `crossdrilledrotors.ca`; тепер фото товару (`ProductImage`) |
| Інші ID / домени CDR у скриптах і шаблонах | немає (`custom-style.css` з фоном з `mag2.crossdrilledrotors.ca` у батьківській темі не підключається) |

Для замовника (прод, не тема):
- ключ чату Falcon належить Zendesk-акаунту CDR (`crossdrilledrotors.zendesk.com`), тому привітання
  «Welcome to DBC brakes!» і чати Falcon падають у Zendesk CDR;
- у `design/head/includes` магазину: GTM CDR `GTM-P4LQC89D`, GA4 CDR `G-QC7F3RFW14`, Facebook Pixel, а
  також meta DBC (`DC.title` «Dbc Brake, Performance Rotors…», `geo.region` CA); у футері ще
  `GTM-PHBP4XR3`, у default-значенні `GTM-MJLN3X6D`. Треба розібратися, які з них справді Falcon.

## Етап 10. Перевірка і випуск ✅ перевірку зроблено 2026-11-20; закомічено й запушено в gitlab (`feature/magelab-falcon-theme`), MR ще немає

### Перевірено локально
- `setup:di:compile` — без помилок (нові класи, DI); `generated/metadata` після перевірки прибрано.
- `setup:static-content:deploy -f en_US --theme MageLab/falcon --theme crossdrilledrotors/theme` —
  обидві теми збираються без помилок LESS (як у CI); styles-m 816 КБ, styles-l 138 КБ, email CSS.
- Старі акценти: у зібраному CSS лишились правила батьківської теми з `#FF0000` / `#d82731`, але вони
  перекриті `_accent-normalize.less`; скан обчислених кольорів усіх видимих елементів на 9 сторінках
  (головна, категорія, PDP, кошик, checkout, логін, контакти, 404, пошук) — жодного `#FF0000` /
  `#d82731` / `#EC1C24` / синього CCP.
- phpcs Magento2: 0 помилок по новому коду (виправлено 3 «unescaped output», успадковані з CCP);
  попередження лише в коді CCP (`RedesignNav`) і наявному коді Falcon.
- JS-помилок немає на 11 сторінках; десктоп / 768 / 390 px.
- **Тестове замовлення** №100036148 (Check / Money order, Free Shipping) з локальними тестовими даними:
  сторінка успіху, лист «order confirmation» (логотип Falcon, світла шапка, нотатка посадки в позиції).
  Листи перехоплено локальним Mailpit: Mageplaza SMTP у локальній базі направлено на `mail:1025`
  (оригінал — у `data/share/restore-analytics-tags.local.sql`), GTM і Klaviyo вимкнені.

### Не перевірено
- кабінет покупця після входу (дашборд, історія замовлень, мої відгуки), відновлення пароля;
- Stripe / PayPal на checkout (у локальній базі не налаштовані) — перевірити на dev;
- блог FishPig (локально немає бази WordPress);
- Lighthouse — не запускали (немає інструмента локально); Magepack не переносили.

### Перемикання теми
Патч `MageLab\ThemeExtension\Setup\Patch\Data\AssignRedesignTheme` (залежить від
`CreateRedesignCmsBlocks` і `UseFalconLoginVisual`): реєструє теми, ставить `MageLab/falcon` на всі
вебсайти (`design/theme/theme_id`, scope websites), переіндексовує `design_config_grid`, інвалідує кеші.
Стара `falcon/theme` лишається. Відкат: Content → Design → Configuration → вебсайт → Applied Theme
«Falcon Performance Brakes», потім очистити кеш (LiteMage). CMS-блоки `cdr_home_*` старій темі не заважають.

### Чек-лист випуску
1. ✅ Закомічено 2026-11-20 у `feature/magelab-falcon-theme` комітом `9d45b584` (301 файл; поверх
   хотфікса `e36a0fac`), запушено в gitlab 2026-11-20. До коміту увійшли:
   - теми `app/design/frontend/crossdrilledrotors/theme` і `app/design/frontend/MageLab/falcon`;
   - `modules/module-theme-extension`: Block, ViewModel (RedesignNav, StoreContact, ProductBrand,
     ListPrice, ProductImage, FooterLinks, HomeStructuredData), Setup/Patch (CreateRedesignCmsBlocks,
     UseFalconLoginVisual, AssignRedesignTheme), fixtures, `home/structured-data.phtml`, `module.xml`;
   - `modules/module-magelab-vehicle-catalog`: `ViewModel/VehicleData.php`, `Block/Finder.php`;
   - не комітити `.php-cs-fixer.cache`.
2. **Окремо і раніше — хотфікс пошуку**: закомічено 2026-11-20 окремим комітом `e36a0fac` у
   `feature/magelab-falcon-theme` (лише `modules/module-magelab-ga4`: `ViewItemList.php`,
   `catalogsearch_result_index.xml`; поверх `gitlab/main` 3686d23b, не запушено). Незалежний від теми:
   його можна cherry-pick у гілку хотфікса від `main` і випустити до теми.
3. `develop` ← гілка → `deploy_development` (manual). setup:upgrade застосує 3 патчі, тема ввімкнеться
   на falcon.magelab.dev (там медіа проду, тож фото головної є). Перевірити Stripe / PayPal, кабінет.
4. Показ замовнику, правки.
5. До проду — рішення замовника по знахідках (`docs/falcon-site-findings.md`), насамперед листи
   (відправник і копії на адреси CDR/DBC), країна за замовчуванням, теги в head, акаунт чату.
6. `main` → `deploy_production`. Після: очистити LiteMage, пройти сторінки, за бажанням видалити в адмінці
   ранній Zopim-фрагмент з `absolute_footer` (тема його й так вирізає), тригер `cdr_deferred` у GTM Falcon.

### Перший деплой на dev (2026-11-20): тема зібралась порожньою
`develop` (злиття `feature/magelab-falcon-theme`) → `deploy_development`, реліз `20261119_231221`.
`setup:static-content:deploy` (крок 5) зібрав `MageLab/falcon` порожньою: «LESS file is empty …
styles-m.less», «Unable to resolve the source file» для `theme.js`, шрифтів Inter батьківської теми.
Причина: з доступною БД `ThemeProvider::getThemeByFullPath()` бере тему лише з таблиці `theme`, а нова
тема реєструється в `setup:upgrade` (крок 6), тобто після збірки. Далі той самий деплой виконав
`setup:upgrade`, і `AssignRedesignTheme` призначив тему без статики (на dev
`pub/static/frontend/MageLab/falcon` немає). На проді перший деплой зламав би вітрину так само.

Виправлення (коміт `21d4eda1`, запушено в `feature/magelab-falcon-theme` 2026-11-20; гілку на GitLab
створено заново — після MR у `develop` її було видалено): команда `bin/magento magelab:theme:register`
(`MageLab\ThemeExtension\Console\Command\RegisterThemes`, реєструє теми з диска) і її виклик у
`.gitlab-ci.yml` (шаблон `.deploy`, крок 5) перед `setup:static-content:deploy`. Відтворено локально на
тимчасовій незареєстрованій темі: до реєстрації 64 помилки й немає `styles-m.css`, після — 0 помилок,
`styles-m.css` 816 КБ. Для правки CI у гілку влито `gitlab/main` (злиття `3b12d6a6`).

Dev зараз: тема вже в базі, тож повторний `deploy_development` збере її нормально; або в поточному
релізі `php bin/magento setup:static-content:deploy -f en_US --area frontend --theme MageLab/falcon`
і `cache:flush`.

### Локальне середовище після етапу 10
Тема `MageLab/falcon` призначена локально; GTM, Klaviyo і теги в head / footer вимкнені; SMTP → Mailpit;
у базі тестове замовлення №100036148. Усе це лише локально; повернути теги й SMTP —
`data/share/restore-analytics-tags.local.sql`.

## Рішення замовника (2026-11-19)

- Палітра — кольори проду. Логотип і favicon — ті, що зараз.
- Банери й тексти головної — по можливості ті самі.
- Усе інше теж лишається як на проді: PDP-блоки Falcon, «Free Shipping Over $100», контакти,
  інтеграції.

## Знахідка по ходу (не тема)

На falconbrakes.com (2026-11-19) вантажаться два GTM-контейнери: `GTM-WLLX6499` і
`GTM-P4LQC89D`. Другий — контейнер **CDR**. Ще є закоментований `gtag` з GA4 CDR `G-QC7F3RFW14`
і noscript `GTM-PHBP4XR3`. Схоже на спадок клонування з CDR (`design/head/includes` в адмінці):
трафік Falcon може потрапляти в аналітику CDR. Варто перевірити окремо.
