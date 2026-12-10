# falconbrakes.com — CDR-движок, бренд Falcon: робочий план

Складено 2026-11-21. Основа — клієнтський план «Falcon: CDR engine, Falcon brand»
(`~/Downloads/Falcon_Plan_and_Estimate_2026-11-21.html`, 67 год × $24.30 = $1,628.10).
Його 5 етапів і години — рамка, з якою звіряємось; тут технічні кроки, рішення й ризики.

## Що змінилось

Починаємо з нуля (2026-11-21): попередню роботу з перенесення теми відкладено, тема `MageLab/falcon`
деактивована локально й на dev (знову `falcon/theme`), локальний код — свіжий `main` (`711f0ec8`).

Falcon стає клоном CDR, як Canadian Car Parts (`~/www/prj/docs/launch-plan.md` — прецедент,
кроки беремо звідти):
- код CDR + каталог CDR: 190 887 товарів з варіантами під авто всередині, 36 категорій, 23 363 сторінки
  авто, 4,5 млн фітментів, 3,7 млн нотаток, фіндер, гараж, сторінка товару, checkout;
- з бази прибираємо все CDR-івське: замовлення, покупців, відгуки, купони, трекінг, адмінів;
- лишаємо своє Falcon: ціни, налаштування, PayPal, власні замовлення, покупців, підписників;
- поверх — бренд Falcon: кольори, шрифт, логотип, meta, усі тексти Falcon / USA.

Позначки: **[є]** зроблено · **[змінити]** є, але не так · **[немає]** · **[замовник]** без його даних
не закрити (ставимо заглушку) · **Е1–Е5** — етап клієнтського плану.

## Факти, на які спирається план

- **Що в базі Falcon зараз — це майже вся історія CDR.** Falcon склонували з CDR у травні 2026. До
  кінця травня 2026 замовлення, покупці й підписники спільні з CDR: останнє «склоноване» замовлення
  `100036147` від 20.05.2026; у дампі від 27.07 після клону лише 4 покупці, 2 підписники й 0 справжніх
  замовлень. Тобто «власні дані Falcon» — невеликий набір після травня 2026, а не 22 868 замовлень.
  Точний набір беремо зі **свіжого** дампу проду (липневий застарів).
- **Валюта.** Falcon продає в USD, база CDR — у CAD. Базова валюта, ціни й налаштування цін у зібраній
  базі мають стати USD; ціни CDR не конвертуємо, їх замінюють ціни Falcon (Е2).
- **Шрифт Falcon** — Inter (`falcon-theme.css`); у батьківській темі CDR файли Inter уже є. Редизайн CDR
  на Archivo / IBM Plex, отже в темі Falcon міняємо токени шрифтів.
- **URL-и Falcon:** 282 616 адрес у `url_rewrite` (store 1) — дерево make / model / year / trim і
  товари. Усім потрібен 301 на нові сторінки CDR-структури.
- **Безпека проду Falcon:** у `shared/pub/media/custom_options/quote` 923 php-подібні файли
  (`.php` / `.php7` / `.php8` / `.phar`, липень → листопад), `.htaccess` media не закриває `.php8` / `.phar`
  (див. пам'ять dev-сервера). Не чіпали, у Е2 закриваємо.
- **CI CDR** збирає статику до `setup:upgrade`, а з доступною БД Magento шукає тему лише в таблиці
  `theme`: нова тема на першому деплої збирається порожньою (так сталося на dev Falcon 20.11). Потрібна
  реєстрація тем перед `static-content:deploy`.
- **Пошук на проді Falcon падає** (500, усі результати на одній сторінці) через модуль Falcon
  `MageLab_Ga4`. У коді CDR цього модуля немає, тож після переходу проблема зникне сама.

### Заміри 2026-11-23 (read-only, база dev = копія проду Falcon від 19.11)

- **Власні дані Falcon після клону:** 3 замовлення (27.07 ×2 — схоже на тести того дня, 26.10 — справжнє),
  28 покупців, 21 підписник. У базі разом з історією CDR: 22 870 замовлень, 5 279 покупців, 19 484 відгуки,
  31 правило кошика / 397 купонів, 14 адмінів.
- **Каталог Falcon:** 191 059 простих товарів (конфігурейблів немає), 41 219 «основ» SKU (`XDS-60048073`) ×
  суфікси `CAL` / `R` / `D` / `KCAL` / `K` / `DK`. 91 588 категорій, 282 616 URL. Розмір бази 5,5 ГБ.
- **Ціни Falcon:** `price` (store 0) + `special_price` на 190 821 товарі + активне правило каталогу
  «25% Off» (до 01.09.2027). Ціна для покупця = мінімум зі special і price × 0,75. Валюта USD
  (`currency/options/allow = USD`, base за замовчуванням), країна за замовчуванням US, Нью-Йорк, en_US.
  **У CDR інакше:** лише `price` на 4,53 млн дітей + правило «Decr 35%», CAD.
- **Місце.** Локально вільно 39 ГБ, а база CDR займає 34,5 ГБ (з них ~13 ГБ журнали `*_cl` і ~10 ГБ індексні
  таблиці, які перебудовуються). Сервер: 116 ГБ вільно, диск заповнений на 88%. Watermarks Elasticsearch: 85 / 90 / 95%.
  На 95% усі індекси на сервері, зокрема пошук CDR, стають read-only (так було 22.09). Тому базу збираємо на
  сервері **без** `*_cl`, індексних таблиць і логів, а стару базу dev Falcon видаляємо після перевірки.
- **Модулі Falcon, яких немає в CDR:** `AdvancedMainMenu`, `AmastyFeed`, `Base`, `Catalog`, `Checkout`, `FalconContent`,
  `Ga4`, `Klaviyo`, `PartsFinder`, `ThemeExtension`, `VehicleCatalog`, `Wishlist` (усі `MageLab_`). Більшість має
  аналог у CDR під `Magelab_`. Справді свої лише `Checkout` (ціна за одиницю), `Wishlist`, `FalconContent`
  (сторінки About / Contact / Shipping — їхній вміст у базі Falcon) і заглушки `PartsFinder` / `AmastyFeed`.
- **CI CDR** вимагає `shared/.origin_token` (Cloudflare origin lock, крок 4b). Dev Falcon стоїть за Cloudflare,
  а прод поки ні, тож для проду крок треба зробити необов'язковим.

## Етап 0. Розчистити й вирішити (до Е1, не в годинах клієнта)

| # | Крок | Стан |
|---|---|---|
| 0.1 | **`develop` = `main`** — ✅ 2026-11-23: force push `develop` `e39633c9` → `711f0ec8`, різниця 0 комітів / 0 файлів. Force push у GitLab знову закрити | ✅ |
| 0.2 | **Пошук на проді** до перемикання: окремий хотфікс `MageLab_Ga4` або чекати запуску (у коді CDR бага немає) | [замовник] |
| 0.3 | **Стратегія репозиторію** (рішення): (а) у репо Falcon один коміт «код CDR замість коду Falcon» поверх `main`, історія лишається; (б) нова історія від `main` CDR у тому ж репо (force) — чистіше для злиття оновлень CDR, але переписує `main`; (в) новий репозиторій, як CCP. Пропоную (а) | [замовник] |
| 0.4 | **Модулі Falcon, яких немає в CDR** — що лишити: `MageLab_Checkout` (ціна за одиницю в кошику), `MageLab_Wishlist`, `MageLab_FalconContent` (CMS-сторінки), `MageLab_PartsFinder` (заглушка — прибрати), `MageLab_Ga4` (у CDR свій — прибрати), `magelab/module-magelab-amasty-feed` (фід — Е-пізніше). Namespace CDR — `Magelab`, Falcon — `MageLab`: те, що лишаємо, переносимо під `Magelab` | [немає] |
| 0.5 | **Де збираємо базу.** Заміряно 23.11: локально вільно 39 ГБ, база CDR — 34,5 ГБ → збираємо на сервері, акаунт `devfalcon`, нова база `devfalcon_cdr` (див. Е2 2.0-г, 2.3) | пропозиція |
| 0.6 | **Свіжі дампи:** прод Falcon (власні дані після клону, ціни, конфіг) і CDR (каталог) | [немає] |

## Е1. Cloudflare — 5 год

**Відкладено (2026-11-23):** налаштувати можна будь-коли, спершу кістяк продукту (Е2). Як CDR / CCP (`prj/docs/launch-plan.md` крок 9.6). Dev `falcon.magelab.dev` уже за Cloudflare.

| # | Крок |
|---|---|
| 1.1 | Зона falconbrakes.com у Cloudflare: імпорт усіх DNS-записів з GoDaddy (пошта MX / SPF / DKIM, верифікації) і звірка до перемикання NS **[замовник: доступ GoDaddy]** |
| 1.2 | SSL Full (strict), origin certificate на сервер; origin lock: Transform Rule `origin-token` + перевірка `shared/.origin_token` на сервері, як у CDR |
| 1.3 | WAF / бот-правила CDR (bots 67 % трафіку CDR у серпні), rate limit на логін / checkout / upload endpoints |
| 1.4 | Cache rules: bypass для cart / checkout / customer / admin / API; статика й медіа — кеш |
| 1.5 | Справжній IP покупця: `CF-Connecting-IP` у LiteSpeed і Magento (замовлення, fraud-перевірки, логи) |
| 1.6 | Перемкнути NS у GoDaddy у вікно з мінімальним трафіком; перевірити сайт, пошту, SSL |

**Стан 1.1 (2026-11-27): ✅.** Домен у GoDaddy акаунта MageLab (DNSSEC вимкнено, переспрямувань немає, пошти немає —
MX / SPF / DKIM відсутні). Зона `falconbrakes.com` додана в Cloudflare акаунт `c1568219…` (поруч CDR / CCP / CBP /
magelab.dev), план Free, статус pending до зміни NS. Записи (звірено `dig @corey.ns.cloudflare.com`):
A `@` і A `dev` → 148.113.220.215 (proxied), CNAME `www` → `falconbrakes.com` (proxied),
TXT `@` google-site-verification (DNS only). `_domainconnect` (службовий GoDaddy) не перенесено.
NS Cloudflare: `corey.ns.cloudflare.com`, `susan.ns.cloudflare.com` — у GoDaddy ще **не** міняли (крок 1.6, після 1.2–1.5).
`dev.falconbrakes.com` proxied: перед Full (strict) перевірити, чи потрібен і чи є на сервері сертифікат.
Налаштування онбордингу Cloudflare за замовчуванням: AI-боти Allow, Bot Preference Sync увімкнено (дописує robots.txt) —
переглянути в 1.3 разом із правилами CDR.

**Стан 1.2 (2026-11-27): ✅ у Cloudflare, сервер — на запуску.**
- SSL **Full (strict)**; Always Use HTTPS — on; Minimum TLS 1.2. HSTS не вмикали.
- Origin certificate не потрібен: на проді валідний Let's Encrypt (cPanel AutoSSL) `falconbrakes.com` + `www`
  до 16.02.2027; AutoSSL продовжує його й за Cloudflare (HTTP-01 іде через проксі).
- Transform Rule **`origin-token`** (Request Header, усі запити, Set static `X-Origin-Token`) — Active. Токен 48 символів
  лише в `docs/local-access.local.md` (вставлено в правило вручну, значення звірено).
- **На запуску (Е5, робить власник проду):** той самий токен у `~/www/shared/.origin_token` (600) на проді, потім
  деплой — CI (крок 4b) впише його в `pub/.htaccess`. Раніше не ставити: поки NS не на Cloudflare, лок віддав би 403.
  Старий код Falcon на проді заголовок ігнорує.
- `dev.falconbrakes.com` (A, proxied) — на сервері лише заглушка cPanel і сертифікат dbcbrakes → після NS буде 526.
  Запис треба видалити (не видалено: чекає підтвердження).

**Стан 1.3 (2026-11-27): ✅.** Перенесено з зони CDR (Free: 5 custom + 1 rate limit):
1. **Block scrapers** — UA `meta-externalagent`, IP 161.153.113.113, UA `AionBot` (у CDR — два правила) → Block.
2. **Challenge multi-filter crawls** — вираз CDR 1:1 (`.html` + `year=` + ще один фільтр, не known bot, без cookie
   сесії Magento), referer `falconbrakes.com` → Managed Challenge.
3. **Block AI crawlers on query URLs** — непорожній query + GPTBot / ClaudeBot / Bytespider / Amazonbot / CCBot /
   PerplexityBot → Block.
4. **Rate limit** (нове, у CDR немає): POST на `loginPost` / `createpost` / `forgotpasswordpost` / `payment-information` /
   `newsletter/subscriber/new` — 5 за 10 с з IP → Block 10 с (на Free інших періодів немає).
- Skip для Klaviyo (правило 2 CDR) не перенесено: на Falcon Klaviyo вимкнено, IP Klaviyo пропускає origin lock у
  `.htaccess`, під правила 1–3 Klaviyo не потрапляє. Вільних слотів: 2.
- Security settings як у CDR: Bot Fight Mode off, Browser Integrity Check on, Continuous script monitoring і Leaked
  credentials detection увімкнено (було off за замовчуванням).
- Перевірити після NS (1.6): Security → Events — чи не ловить правило 4 checkout (кілька спроб оплати поспіль).

**Стан 1.4 (2026-11-27): ✅.** У CDR кеш-правил немає — працює стандарт Cloudflare: кешується лише статика за
розширенням (CSS / JS / картинки / шрифти, з урахуванням Cache-Control сервера), HTML і JSON — ні; сторінки кешує
LiteMage на сервері (браузеру `no-cache`). Зона Falcon налаштована так само:
- Caching: Level Standard, Browser Cache TTL 4 год, Always Online off, Crawler Hints off — як у CDR.
- Speed: Rocket Loader **off** (ламає RequireJS Magento), Early Hints / Speed Brain / Cloudflare Fonts off,
  HTTP/2, HTTP/2 to Origin, HTTP/3 on — як у CDR.
- Додано (у CDR немає) Cache Rule **Bypass cache for dynamic Magento paths**: `/checkout`, `/customer`, `/sales`,
  `/wishlist`, `/rest/`, `/graphql`, `/paypal`, `/stripe`, `/newsletter`, `/review`, `/contact`, `/page_cache` →
  Bypass. Сьогодні це страховка (їх і так не кешують), але захищає, якщо колись увімкнуть Cache Everything для HTML.
  Умову за cookie сесії свідомо не додавали — вона вимкнула б кеш статики для всіх із сесією.
- Після NS: заміна фото товару з тим самим URL → Cloudflare може віддавати старе до max-age; тоді Purge by URL.

**Стан 1.5 (2026-11-27): ✅ без змін коду.** LiteSpeed на сервері вже підставляє IP клієнта із заголовка Cloudflare
(серверне налаштування WHM): dev `falcon.magelab.dev` за Cloudflare пише в access log і в `quote.remote_ip` справжні
адреси (не діапазони Cloudflare). Для falconbrakes.com спрацює так само після NS. Підміну заголовка напряму на сервер
після запуску закриває origin lock (1.2). Запасний варіант, якщо знадобиться: `alternativeHeaders`
(`HTTP_CF_CONNECTING_IP`) для `Magento\Framework\HTTP\PhpEnvironment\RemoteAddress` у di.xml — тільки разом з origin lock.
Перевірити після 1.6: `remote_ip` першого замовлення / кошика і access log falconbrakes.com.

**Стан 1.6 (2026-11-27): ✅ NS перемкнено** (раніше, ніж планували, — до запуску нового коду: старий код прода origin
lock не має, тож без токена нічого не ламається). Запис `dev` видалено. GoDaddy → NS `corey` / `susan` (власник
зробив сам), реєстр .com оновився 19:37, зона Active 19:39.
- **Урок:** edge-сертифікат Cloudflare (Universal, Let's Encrypt, `*.falconbrakes.com` + корінь, до 25.02.2027)
  видався лише 19:42 → ~3 хв HTTPS через Cloudflare давав handshake failure для резолверів, що вже бачили нові NS.
  Наступного разу (CCP / інші): перед зміною NS поставити записи DNS only і вмикати проксі після Active сертифіката.
- Перевірено через edge: головна 200 (`server: cloudflare`, `cf-cache-status: DYNAMIC`, LiteMage hit), `http` → 301
  `https`, `www` → 301 корінь, кошик 200, логін 200, about / blog / contact 200, статика MISS → HIT, robots.txt
  без доповнень Cloudflare.
- **Не через Cloudflare:** пошук на проді (`/catalogsearch/result/?q=…`) — 500 і напряму з сервера (21 с) → проблема
  старого коду / OpenSearch проду, до запуску не чіпаємо (прод — власник).
- Справжній IP на проді не перевірено (доступ `falcon_prod` закрито); на CDR / dev — працює (див. 1.5).
- **Е1 завершено.** На запуску лишається тільки `~/www/shared/.origin_token` на проді + деплой (1.2).

**Доповнення 1.3 (2026-11-29): правило проти завантаження файлів (дірка з 2.9).** Custom rule 4
**Block cart file uploads (REST items, custom_options)** → Block:
`(http.request.method in {"POST" "PUT"} and starts_with(lower(path), "/rest/") and lower(path) contains "carts/" and
lower(path) contains "/items") or starts_with(lower(path), "/media/custom_options")`.
Вебшели йшли через REST cart items (`file_info` у custom options, base64); тіло запиту на Free не перевірити, тож блокуємо
сам шлях. Фронт Luma / CDR товари в кошик через REST не додає (код і логи dev — 0 таких запитів), checkout-ендпоінти
(`estimate-shipping-methods`, `payment-information`) не зачеплено. Перевірено: POST / PUT `…/carts/…/items` (і в іншому
регістрі) та `/media/custom_options/…` → 403 від Cloudflare; головна, кошик 200. Custom rules 4/5, вільний слот 1.
Якщо колись з'явиться інтеграція (мобільний застосунок, маркетплейс), що додає товари через REST, — виняток за IP / токеном.

## Е2. Каталог і дані — 18 год

**Результат для клієнта:** dev Falcon працює на каталозі CDR з цінами Falcon. Усе збираємо й перевіряємо на
dev (`devfalcon`). Прод не чіпаємо до Е5, крім безпеки (2.9).

**Порядок і залежності:**

```
2.0 рішення й доступи ─┬─► 2.1 аналіз (read-only) ─► 2.7 ціни, 2.8 редиректи (правила)
                       ├─► 2.2 код CDR → репо Falcon ──────────────┐
                       └─► 2.3 база на сервері ─► 2.4 дані Falcon ─► 2.5 налаштування ─► 2.6 перевірка каталогу
                                                                                               │
                                     2.10 dev на новій базі: деплой 2.2 + reindex + smoke ◄────┘ ─► 2.7 / 2.8 застосувати
2.9 безпека проду — незалежно, якнайраніше (завантаження тривають)
```

### 2.0 Рішення й доступи — до старту, не в годинах

| # | Що | Пропозиція |
|---|---|---|
| а | `develop` = `main` | чекає дозволу force push (див. 0.1) |
| б | **Репозиторій** (0.3) | **Рішення 23.11: без історії CDR.** Репо GitLab Falcon лишається (CI, ключі, dev налаштовані), історія Falcon теж. Гілка `feature/cdr-engine` від `main` → **один коміт** «код CDR `main` <sha> замість коду Falcon» (дерево з `git archive` CDR, без історії) + прибрані сміттєві файли CDR → MR у `develop`. У корені файл `CDR_BASE` з sha CDR, з якого взято код: пізніші виправлення CDR переносимо `git format-patch <CDR_BASE>..<new>` → `git am -3` і оновлюємо `CDR_BASE` |
| в | **Модулі Falcon** (0.4) | Код Falcon не переносимо. Вміст `FalconContent` (About / Contact / Shipping) переносимо в Е4. `Checkout` (ціна за одиницю в кошику) і `Wishlist` — тільки якщо клієнт хоче (питання) |
| г | **Де збирати базу** (0.5) | **Рішення 23.11: локально.** У Docker Falcon дві бази поруч: `falcon` (код `main`) і `falcon_cdr` (`develop`, структура CDR). На сервер базу везуть, коли локально все працює. Сервер тим часом: диск 92%, +41 ГБ за годину 23.11, причина невідома |
| д | **Дамп CDR** | ✅ 23.11: дамп від тебе (`~/Downloads/crossdrilledroto_mage2.sql.gz`, знятий 23.11 19:00, 15,3 ГБ SQL). Фільтр `bin/falcon-db/cdr-dump-filter.py`: 6 ГБ даних беремо, 9 ГБ — лише структура, 0,4 ГБ разових бекапів відкидаємо |
| е | **Вікно для дампу** | `--single-transaction`, ~12 ГБ сирих даних. Навантажує спільний MariaDB, тож запускаємо вночі за Торонто |

### 2.1 Аналіз до будь-яких змін — read-only, ~1 год (у рядку «9 год»)

Мета — підтвердити, що 2 год на ціни і 3 год на редиректи реальні, до того як обіцяти результат.
- **Прод CDR:** розміри таблиць, лічильники того, що вичищаємо (замовлення, покупці, відгуки, купони, адміни,
  інтеграції, ключі), SKU конфігурейблів.
- **Зіставлення цін:** яка частка 191 059 SKU Falcon збігається з товарами CDR. Гіпотеза: 190 887 конфігурейблів
  CDR = старі прості, SKU збережені. Чи однакові ціни в усіх дітей одного конфігурейбла. Модель ціни: Falcon має
  `special_price` + −25%, CDR — `price` + −35%.
- **Зіставлення URL:** які з 282 616 адрес Falcon (категорії make / model / year / trim, товари) лягають на
  сторінки авто / товари CDR за шаблоном, і скільки лишається на «найближчу сторінку».
- Свіжий дамп проду Falcon (2.4) — тоді ж, щоб цифри власних даних були на сьогодні.

#### Результат 2.1 (2026-11-23, локально: `falcon_cdr` з дампу CDR 23.11 + `falcon_ref` з dev)

- **Каталог після імпорту збігається з планом клієнта:** 190 887 конфігурейблів, 4 530 138 простих (4 530 081 діти
  у `super_link` / фітментах + 57 самостійних), 36 категорій, 23 363 сторінки авто (139 марок, 3 579 моделей,
  19 644 cross-link, 1 deal), 3 748 928 нотаток. Інвентар старих URL CDR — 282 880. Таблиці замовлень, покупців,
  відгуків, купонів, адмінів і підписників порожні, тригерів немає. Розмір 13 ГБ без індексів.
- **Ціни → правило просте.** У CDR ціна однакова в усіх дітей конфігурейбла (0 винятків). SKU Falcon = SKU
  конфігурейбла CDR для 190 894 товарів; ще 57 SKU Falcon = самостійні прості CDR (числові, на кшталт `3420`). 108 SKU
  Falcon у CDR немає, але в Falcon у них і ціни немає (2 деталі × 6 комплектацій × 9 серій). У Falcon
  `special_price` = `price` × 0,75 рівно (190 820) і правило «25% Off» дає те саме. Отже, покупець платить
  **`price` Falcon × 0,75**. План: `price` Falcon на конфігурейбл, на всіх його дітей і на 57 самостійних;
  правило CDR «Decr 35%» замінити на «25% Off». Тоді покупець бачить ту саму ціну, що й зараз у Falcon. `special_price` не потрібен.
- **Редиректи майже повністю покриває сама база CDR.** Із 282 616 адрес Falcon:
  - категорії make / model (3 722) — це живі сторінки авто CDR на тих самих URL, крім 9, що мають 301;
  - year / trim (87 854) — 301 на сторінку моделі (готові 301 CDR);
  - товари (191 010) — 190 901 мають 301 CDR. 190 897 з них ведуть на товар CDR **з тим самим SKU**, 4 загальні
    колодки (`SM`, `OEF`, `CARB`, `KEV`) — на колекції;
  - **без покриття 130:** 109 товарних (108 SKU без ціни + 1 `hummer/h3t/…/parking-brake-shoe-bs-11109080.html`) і
    21 CMS-сторінка Falcon (`returns`, `terms`, `faq`, `warranty`, `shipping-info`, `garage`, `performance-brakes*`,
    `login` / `register` / `account/*` / `cart`, домашні). Їх закриваємо в Е4 разом зі сторінками Falcon або 301.
  - Отже, на 2.8 (3 год) лишається лише 130 адрес і HTTP-перевірка всього списку на dev.

#### Збірка бази — стан 2026-11-23 (локально, `falcon_cdr`)

Усе в `bin/falcon-db/` (повторювано, тож на запуску проганяємо на свіжих дампах):
`build.sh import <дамп CDR>` → `build.sh ref <host>` + `build.sh data <host>` (read-only з Falcon) → `build.sh apply <local|dev|prod>`.

| Крок | Що робить | Стан |
|---|---|---|
| `cdr-dump-filter.py` | каталог CDR без даних CDR (структура для замовлень / покупців / відгуків / купонів / адмінів / логів / індексів) | ✅ |
| `10-cdr-cleanup.sql` | ключі Stripe / Payment Services / PayPal CDR, автоконфіг webhooks, трекінг (GTM, GA4, Ads, Meta, Reddit, Klaviyo), SMTP / Turnstile / reCAPTCHA, meta DBC і скрипти в head/footer, ролі адмінів CDR, тестовий `test-sku` | ✅ 0 згадок CDR у конфігу |
| `20-falcon-config.sql` | Falcon: назва, адреса у Флориді, USD, лише US, відправники пошти (тимчасово `info@falconbrakes.com` — **питання клієнту**), без копій листів на CDR / DBC, title / description / copyright | ✅ |
| `30-falcon-prices.sql` | `price` Falcon → 190 756 товарів + 4 527 471 варіант, правило «25% Off», 130 товарів без ціни у Falcon вимкнено | ✅ |
| `40-falcon-data.sql` | 3 замовлення (з позиціями, оплатами, інвойсом), 28 покупців, 21 підписник; нумерація далі з 100036159 | ✅ (з копії dev 19.11) |
| `50-falcon-redirects.sql` | 301 для старих адрес Falcon, які в базі CDR ведуть у нікуди або на 404 (див. 2.8); перевірка — `build.sh check <env> [all\|N]` | ✅ local 24.11 |
| `90-environment.sql` | base URL, рушій і префікс пошуку (ніколи `cdr_prod`) | ✅ local |

Лишилось по базі: адмін Falcon і повний reindex (потрібен код CDR, 2.2); доставка / оплата / листи (Е3); тексти CMS і сторінки Falcon (Е4); на запуску — свіжі дампи CDR і Falcon і повторний прогін.

### 2.2 Код CDR → репозиторій Falcon (у рядку «9 год» + «Git і деплой 2 год»)

1. Свіжий `gitlab/main` CDR (`e4ec5468`, 20.11) → гілка в репо Falcon, за рішенням 2.0-б.
2. Прибрати сміття CDR, як у CCP 9.1: `bin/ecomscan`, zip-бекапи, `__MACOSX`, CDR-скрипти в `pub/`
   (`exportProducts*.php`, `google_product_feed.csv`). FishPig лишається, бо у Falcon свій блог (окрема WP-база
   `devfalcon_wordpress`).
3. CI: `.gitlab-ci.yml` CDR (security-патчі vendor, magepack, origin token) + `deploy_development` Falcon +
   реєстрація тем перед `static-content:deploy` (урок 20.11). `.origin_token` необов'язковий для проду до Cloudflare.
4. Тема лишається `Magelab/cdr` як є. Вигляд Falcon — це Е3.
5. Перевірка: синтаксис, юніт-тести модулів, `di:compile` на dev під час 2.10.

#### Стан 2.2 (2026-11-23)

- ✅ Локальна гілка `feature/cdr-engine` = **один коміт** `e3de4236` поверх `main` `711f0ec8`: дерево CDR `main` `e4ec5468`
  (20.11) без історії CDR. Об'єкти перенесено пакетом лише з дерева (`ls-tree` → `pack-objects` → `index-pack`), тож
  в історії Falcon немає жодного коміту CDR. Прибрано 422 сміттєві файли. Додано `CDR_BASE` і правила `.gitignore`.
  51 пара файлів, що відрізняються лише регістром (`pub/images-feed`, `pub/wp/.../Fishpig`), є і в CDR, і в Falcon — на
  macOS у робочій копії лишається одна з пари, у git обидві.
- `auth.json` у CDR ігнорується (ключі в `shared/auth.json` на сервері). Локальна копія Falcon лежить поруч, ігнорована.
- **25.11 запушено в GitLab `develop`** (fast-forward `711f0ec8..1ac8c146`, без force). Було далі — окремими комітами: CI під сервери Falcon (`shared/auth.json`, `.origin_token` необов'язковий
  до Cloudflare, змінні `DEV_*`), `pub/.htaccess` (виняток для dev-хоста), потім запуск локально на `falcon_cdr`.

#### Локальний запуск — стан 2026-11-24 (`falcon_cdr`, гілка `feature/cdr-engine`)

- ✅ Повний reindex: усі індекси Ready, крім Amasty Feed (фіди вимкнені). Час на Mac: Category Products ~4 хв,
  EAV 22 хв, Stock 3 хв, правило 21 хв, ціни 33 хв, пошук 9 хв (190 754 документи), фітмент-фасети 3 718 сторінок 2 хв.
- ✅ Ціни: гість / General — `ROUND(price × 0,75, 2)` на всіх 4,53 млн дітей (0 розбіжностей), Wholesale — повна ціна;
  конфігурейбл = найдешевша дитина. SKU 5185 — $13,82 як на falconbrakes.com (special_price Falcon нижче правила).
- ✅ Smoke: головна, марка, модель, cross-link, товар, колекції, пошук, кошик, finder, About Us, адмінка — усі 200,
  з теплим кешем 0,25–1,3 с, винятків немає, вхід в адмінку працює.
- ⚠️ Видно бренд CDR усюди (тема, CMS, title вірт. сторінок «| CrossDrilledRotors.ca» — 23 363 рядки
  `magelab_automotive_virtual_page.meta_title`), Canada в текстах — це Е3 / Е4.
- Пастки, що коштували день (усе в `build.sh` / ризиках): `my.cnf` не було → MariaDB на дефолтах; хибна статистика
  індексів після імпорту → `build.sh analyze`; розміри пачок у `env.php`; правило на 4 групи не влазить у пам'ять →
  2 групи; `indexer:reindex` тягне залежні індекси (категорії → правило → ціни → пошук) — на сервері запускати
  по одному й стежити за пам'яттю.

### 2.3 База = копія CDR без даних CDR (у рядку «9 год»)

Підхід кращий за «скопіювати й видалити»: таблиці з даними CDR беремо **лише структурою**. Тоді особисті дані
покупців CDR узагалі не виходять із бази CDR, а дамп менший.
1. Нова база `devfalcon_cdr` через cPanel (uapi). Стара `devfalcon_magento` лишається для відкату до кінця 2.10.
2. Потоковий дамп прод CDR → dev, без файлу на диску, DEFINER прибрано (як CCP 9.3):
   - **лише структура:** `sales_*`, `quote*`, інвойси / shipments / credit memo, `customer_*`, `review*` / `rating_option_vote`,
     `salesrule*`, `newsletter_*`, `admin_user*` / `admin_passwords`, `oauth_*` / `integration`, `*_cl`,
     індексні таблиці (`catalog_product_index_*`, `catalogrule_product*`, `catalog_category_product_index*`,
     `cataloginventory_stock_status*`), логи й звіти (`report_*`, `cron_schedule`, `customer_visitor`,
     `magedelight_redditpixel_*`, `mageplaza_smtp_log`, `tmp_*`), `magelab_priceupdate_backup`;
   - решта — повністю: каталог, EAV, фітменти, нотатки, сторінки авто, CMS, `url_rewrite` CDR, конфіг.
3. Скрипт чистки після імпорту (з dry-run і звітом до / після):
   - `core_config_data`: ключі й ID CDR — Stripe (live-ключі й webhook! див. інцидент CDR 09.2026, коли копія
     з живими ключами перехопила webhooks), GA4 / GTM / Meta / Reddit / Google Ads / Klaviyo / Zendesk / Turnstile /
     SMTP; адреси пошти CDR / DBC; base URL → `falcon.magelab.dev`;
   - Magepack-бандли, кеш-таблиці, `sequence_*` (порожні → з 1 або з max Falcon);
   - новий адмін `MageLab` з новим паролем, без адмінів CDR.
4. Розмір після імпорту й reindex ≈ 20–22 ГБ. Контроль диска на кожному кроці. Вище 90% зупиняємось.

### 2.4 Власні дані Falcon (у рядку «9 год»)

Зі свіжого дампу проду Falcon (лише потрібні таблиці, read-only):
- замовлення після `100036147` з позиціями, оплатами, адресами, історією, інвойсами й відправками. Тестові
  27.07 — питання до тебе;
- покупці, створені після клону, з адресами (зараз 28), і підписники (21);
- `entity_id` / `increment_id` лишаються ті самі: таблиці порожні, конфліктів немає. `sequence_*` → max+1;
- окремо зберегти експорт `url_rewrite` Falcon (для 2.8), цін Falcon (для 2.7) і CMS-сторінок Falcon (для Е4).

### 2.5 Налаштування Falcon (у рядку «9 год»)

Data patch `ConfigureFalconStore` (як `ConfigureCcpStore` у CCP). Діє в коді, тож однаково на dev і проді:
- назви website / store / view, Store Information (Bay Harbor Islands, FL), default title / description, копірайт;
- **USD:** base / default / allowed, лише US, default US, America/New_York, en_US. Валюта мусить стати
  до 2.7, бо від неї залежать ціни;
- відправники пошти Falcon (адреса — питання клієнту), meta CDR / DBC з head прибрати;
- інтеграції CDR вимкнені конфігом, модулі лишаються. Ключі шифрування: у dev свій ключ, зашифровані
  значення CDR стають нечитабельними, тож ми їх чистимо в 2.3. PayPal Falcon вносимо заново в Е3.

### 2.6 Перевірка каталогу скриптом (у рядку «9 год»)

До (прод CDR) і після (dev Falcon) однаково: 190 887 конфігурейблів, ~4,53 млн дітей, у кожного
конфігурейбла ≥ 1 дитина, 23 363 сторінки авто, ~4,5 млн фітментів, ~3,7 млн нотаток, без сиріт у
`super_link` / фітментах / медіа. Звіт — частина «You'll see» Е2.

### 2.7 Ціни Falcon — 2 год

- Правило з 2.1: SKU Falcon → конфігурейбл CDR → усі його діти отримують ціну Falcon. Що робимо з
  `special_price` і правилом −25%: (а) перенести як у Falcon — `price` + `special_price` + правило 25% замість 35% CDR;
  (б) записати одразу кінцеву ціну для покупця. Рекомендація: (а), бо так клієнт бачить ті самі «знижки», що й зараз.
- Товари CDR без відповідника у Falcon — правило ціни (питання клієнту) або приховати.
- Інструмент — `Magelab_PriceUpdate` (з run / rollback). Після прогону обов'язково ручний reindex
  `catalog_product_price` (пастка 20.11 на CDR).

- **Рішення 2026-11-24:** правило «25% Off» (rule 3) — лише для груп NOT LOGGED IN (0) і General (1). Усі 28 покупців
  Falcon — General, Wholesale / Retailer порожні. З 4 групами повний reindex правила на 4,72 млн товарів потребує
  понад 6 ГБ пам'яті PHP (масив усіх товарів ~2,7 ГБ + буферизований `catalogrule_product` 18,9 млн рядків), локально
  OOM-kill MariaDB; таблиці правила в дампі CDR — 4,7 ГБ INSERT, і `catalogrule_apply_all` перебудовує їх щоночі о 01:00.
  Дві групи — удвічі менше. Знижку лишаємо правилом, не `special_price`: так задумано в CDR (`Magelab_PriceUpdate`
  змінює лише базову ціну). Якщо колись клієнт переведе покупця в Wholesale / Retailer — той не отримає 25%.

### 2.8 Редиректи 282 616 старих адрес — 3 год

- Генератор custom `url_rewrite` (301): дерево make / model / year / trim → сторінки авто CDR; товари → нова
  сторінка товару за SKU; решта → найближча сторінка авто / категорія.
- Скрипт перевіряє на dev **весь** список: 301 → 200, без ланцюжків, без 404. Звіт.

#### Результат 2.8 (2026-11-24, локально)

`bin/falcon-db/sql/50-falcon-redirects.sql` — крок збірки, тож на запуску проганяється на свіжих дампах сам.
Він розв'язує кожну зі 282 616 адрес Falcon у новій базі (свій рядок `url_rewrite` → один 301 CDR → сторінка авто)
і перевіряє, чи кінцева сторінка жива (товар увімкнений і видимий, категорія / CMS активні). Власних 301 у Falcon
немає (лише системні адреси), тож список повний.

- **Працюють як є 282 310.** Марки / моделі — живі сторінки авто CDR, year / trim — 301 CDR на модель, товари — 301
  CDR на товар з тим самим SKU. Ланцюжків 301 → 301 немає. `garage` — рідний маршрут модуля гаража CDR (гостя веде на вхід).
- **Мертвих 303 → тепер 301** (174 рядки CDR перенаправлено, 129 додано, позначка `Falcon 301`):
  - 20 CMS-«ярликів» покинутої теми Falcon 2026 року (`<!-- provisioned by Magelab_FalconContent -->`): `login` /
    `register` / `forgot-password` / `account/*` / `cart` → рідні сторінки Magento; `returns`, `warranty` →
    `return-exchange-warranty-policy`; `terms` → `terms-and-conditions`; `shipping-info` → `shipping-information`;
    `faq` → `customer-service`; `performance-brakes*` → колекції; `home-page-…` → головна;
  - 283 товари → колекція тієї ж лінійки (категорії товарів CDR з тим самим префіксом і суфіксом SKU:
    `G-…-KCAL` → `g3000-brake-kits`, `XDS-…-DK` → `cross-drilled-slotted-rotors`): 108 SKU без ціни, яких немає в CDR;
    120 барабанних комплектів `DBK-*` без ціни у Falcon (вимкнені кроком 30); 2 товари, вимкнені в самому Falcon;
    **53 окремі колодки / підшипники** (`CARB-0788`, `3420`, `PBS-11109080`…) — усі 57 таких простих у CDR «Not Visible
    Individually», тож сторінки товару немає, і 301 CDR вели на 404. Решту 4 (загальні `SM` / `OEF` / `CARB` / `KEV`) CDR
    і сам веде на колекції. Falcon зараз продає їх як окремі товари; на новому сайті їх не купити — так задумано в CDR.
- 3 неактивні копії `*-back` (неактивні і у Falcon) лишаються 404.
- `build.sh check local` (усі 303 + по ~300 випадкових адрес кожного типу, 898 адрес, 4 хв): **усі OK** — 886 × 301 → 200,
  11 × 200, 1 × вхід (`garage`). Повторний прогін кроку дає ті самі 303 рядки (ідемпотентний).
- **Для запуску:** на dev — `build.sh check dev all` (282 тис. адрес, ~2 запити на адресу; `CHECK_JOBS` — паралельність,
  за замовчуванням 8). Якщо Е4 створить CMS-сторінку на старій адресі Falcon (`returns`, `faq`…), спершу прибрати
  відповідний рядок `Falcon 301`, інакше Magento не збереже сторінку («URL key already exists»).

### 2.9 Безпека — 2 год (прод Falcon, незалежно)

- Прибрати php-файли з `shared/pub/media/custom_options/quote` (923+). Закрити `.php*` / `.phar` у media на рівні
  `.htaccess` / сервера. Перевірити cron, код і `pub/` на сторонні файли. Видалення на проді робиш ти (auto mode), я даю команду.
- Нові паролі адмінів. Адмінів CDR видалити (у новій базі їх просто немає, див. 2.3). Нові ключі там, де ділились із CDR.

**Стан 2026-11-26: прод НЕ чіпаємо (рішення користувача), скрипти готові на потім** (`bin/falcon-security/`):
- `audit.sh` (read-only) запущено один раз: 1 082 вебшели GIF+PHP у `custom_options/quote`, нові щодня (останній 26.11 00:55);
  у `custom_options/.htaccess` є `Require all denied`; сервер LiteSpeed (`lsphp` для .php/.php8/.phtml), правила Apache в
  `media/.htaccess` під питанням. 200 на ці файли в поточних логах немає. 14 адмінів, більшість сторонні; сліди вересневого злому
  (`~/incident_202609*`, `env.php.infected`) → пароль БД і crypt key вважати скомпрометованими: нова БД, користувач і ключ на запуску (Е5).
- `harden-media.sh`: тест виконання → карантин скриптів з media → правило deny у `media/.htaccess` → повторний тест.
- `admins-reset.php`: рішення — видалити ВСІХ адмінів, створити одного нового (спершу `admin:user:create`, потім `KEEP=… DRY_RUN=1`).

**26.11 (користувач повернув 2.9): media на проді закрито.**
- `harden-media.sh`: тестові .php / .php8 / .phar у media і в `custom_options/quote` давали 403 ще ДО змін — вебшели з вебу
  не виконувались. 995 скриптів → `~/quarantine-20261126/media-php-20261126-164055.tgz`; правило `falcon-2.9` у
  `media/.htaccess` (бекап `.htaccess.bak-20261126-164055`); фото 200.
- Залишок `quote` (83 .gif + 3 .png + 1 .phtm, 86 з них з `<?php` — GIF-поліглоти, `.phtm` фільтр скрипта не ловив) →
  `~/quarantine-20261126/custom-options-quote-164552.tgz`. `custom_options` сама `r-x` з 16.07 (хтось закрив після злому).
- Товарів з опцією «файл» у проді 0, тож `custom_options/quote` → `chmod 555`: завантаження атаки більше не записуються.
  Відкат — `chmod 775`. Саму дірку в завантаженні закриває код CDR на запуску (або правило Cloudflare).
- Адміни: `KEEP=sam` → видалено 13 адмінів і 14 ролей (бекап `~/quarantine-20261126/admins-165224.json`), лишився лише `sam`
  (sam@falconbrakes.com, id 14), сесій 0. Нового адміна поки не створювали (рішення 26.11). ⚠️ `sam` створено 16.09 15:10,
  через 43 хв після останнього входу `AdminBr` і за 2 дні до злому → підтвердити в клієнта, що акаунт його, і змінити пароль.
- Klaviyo вимкнено (`klaviyo-off.php`, бекап `~/quarantine-20261126/klaviyo-165508.json`): `enable` і обидві згоди в checkout = 0
  (SMS-згода була з шаблонним текстом «[company name]»), інтеграція «Klaviyo Oauth» status 0, її токен відкликано; ключі й
  список `UFjqK6` лишились, тож можна ввімкнути назад. Підписка на розсилку тепер лише в Magento.
- Лишилось по 2.9: пароль БД і crypt key — на запуску (Е5); підтвердити `sam` у клієнта.

### 2.10 Dev на новій базі — у рядку «Git і деплой 2 год»

1. `env.php` dev → `devfalcon_cdr`, ES-префікс `falcon_dev`, кеш / сесії як зараз.
2. `deploy_development` з новим кодом (`setup:upgrade` застосує патчі CDR + `ConfigureFalconStore`).
3. Повний reindex: заміряти час, бо від нього залежить вікно запуску Е5. Під час нього стежити за диском і ES.
4. Застосувати 2.7 і 2.8, перевірки 2.6 / 2.8.
5. Smoke: головна, сторінка авто, фіндер, гараж, товар, кошик, checkout (без оплати — це Е3), пошук.
6. ✅ 26.11: стару базу `devfalcon_magento` видалено (uapi), `~/.my.cnf` → `devfalcon_cdr`.

#### Підготовка — стан 2026-11-25 (на сервері нічого не змінено)

- **Сервер:** диск 891 ГБ, зайнято 826 ГБ (92–93 %), вільно 65 ГБ; квот у `devfalcon` немає. MariaDB 11.4, binlog
  вимкнено, buffer pool 20 ГБ. PHP 8.2 CLI без ліміту пам'яті, 124 ГБ RAM, 32 ядра — локальних OOM тут не буде.
  Крону в `devfalcon` немає, тож нічне `catalogrule_apply_all` на dev не запускається.
- **⚠️ Диск — головний блокер.** ES 7.17 один на всю машину (`cdr_prod_*`, `cdr_dev_*`, `falcon_prod_*`, `falcon_dev_*`),
  пороги стандартні: на 95 % (≈ 846 ГБ) ES робить read-only **усі** індекси, і `cdr_prod` теж. Зараз запас ~20 ГБ, а нам
  треба ~21 ГБ на базу (13 ГБ імпорту + 9 ГБ таблиць індексів після reindex) плюс реліз коду CDR. Отже, **до 2.10 на
  сервері треба звільнити ≥ 15–20 ГБ** (WHM: бекапи, логи, старі релізи інших акаунтів). `devfalcon_magento` (5,9 ГБ)
  звільниться лише після перемикання. `build.sh push` сам відмовиться, якщо після імпорту й reindex диск перевалить за 93 %.
- **Фото:** каталог CDR посилається на 1 204 файли, з них 1 200 — ті самі шляхи, що вже лежать у медіа Falcon на dev.
  Копіювати медіа CDR не треба.
- **`env.php` dev** уже фіксує пошук (ES, префікс `falcon_dev`), base URL, NOINDEX, вимкнену пошту, FishPig — значення
  з бази CDR їх не перебивають. Додати треба лише назву бази й розміри батчів (`env-update.php`).
- **CI** на `feature/cdr-engine` готовий (`1ac8c146`: origin token необов'язковий). Node / magepack не потрібні. Статику
  деплой збирає до `setup:upgrade`, але теми він бере з бази — у базі CDR теми CDR уже зареєстровані.

**Від тебе перед запуском:**
1. ✅ 25.11: прибрано мертвий `var/cache` у старих релізах CBP (−129 ГБ), диск 93 % → 79 %.
2. ✅ 25.11 (GitHub-модулі й repo.magento.com відповідають 200). `~/www/shared/auth.json` на dev (chmod 600): `repo.magento.com` і `composer.amasty.com` (є в `auth.json` Falcon) +
   `github-oauth` токен з доступом на читання до `magento-ecommerce-lab/magelab-module-setup` і
   `magelab-module-attributes-setup` (у Falcon `main` цих приватних модулів не було, тож у його `auth.json` токена немає).
3. ✅ 25.11 `develop` = `feature/cdr-engine` (`1ac8c146`). **`deploy_development` не запускати до кроків 1–5:** інакше
   `setup:upgrade` коду CDR пройде по старій `devfalcon_magento`, яка є базою для відкату.

**Порядок** (інструменти в `bin/falcon-db/`, перевірки й `env-update.php` прогнані насухо на dev 25.11):

1. ✅ 25.11. База на сервері (cPanel UAPI від `devfalcon`):
   `ssh falcon_dev 'uapi Mysql create_database name=devfalcon_cdr && uapi Mysql set_privileges_on_database user=devfalcon_magento database=devfalcon_cdr privileges=ALL%20PRIVILEGES'`
2. ✅ 25.11, 32 хв: 488 таблиць, 4 721 023 товари, як локально. `bin/falcon-db/build.sh push falcon_dev devfalcon_cdr` — локальна `falcon_cdr` потоком (mysqldump → gzip → ssh →
   mysql, без файлів на дисках). Таблиці індексів і changelog — лише структура, тригерів немає (їх перестворить
   `setup:upgrade`), DEFINER вирізано (у cPanel немає SUPER). Перевіряє диск ≤ 93 %, що база існує, порожня і не схожа на
   базу CDR. Краще вночі за Торонто: навантажує спільний MariaDB.
3. ✅ 25.11. `MYSQL="ssh falcon_dev mysql" DB=devfalcon_cdr bin/falcon-db/build.sh apply dev 90` — URL і пошук dev у базі + ANALYZE.
4. ✅ Код у `develop` (25.11).
5. ✅ 25.11 18:44 UTC (бекап `env.php.bak-20261125-184414`). Перемикання (dev недоступний кілька хвилин):
   `ssh falcon_dev 'cd ~/www/current && php bin/magento maintenance:enable'`, потім
   `ssh falcon_dev 'cd ~/www && DB_NAME=devfalcon_cdr php' < bin/falcon-db/env-update.php` (бекап `env.php.bak-*` поруч).
6. ✅ 25.11: реліз `20261125_190831`, 72 тригери, maintenance знято. GitLab → `deploy_development` на новому `develop`. Він сам знімає maintenance. Перевірити тригери:
   `SELECT COUNT(*) FROM information_schema.triggers WHERE trigger_schema = 'devfalcon_cdr'` ≈ 72 (локально 72).
7. ✅ 25.11: **71 хв** на 9 індексаторів (Category Products 5,5, Product Categories 4, EAV 11,5, Stock + Inventory 16,
   правило 16 + 8, ціни 7, пошук 3; фіди Amasty пропущено) — на сервері вдвічі-вп'ятеро швидше, ніж на Mac. Повний reindex у фоні (`nohup php bin/magento indexer:reindex > ~/tmp/reindex.log 2>&1 &`), заміряти час для вікна
   Е5, стежити за `df` і `_cat/indices`.
8. ✅ частково 25.11: каталог = локальному (190 754 конфігурейбли, 4 530 080 дітей, 23 363 сторінки авто, 3 748 928
   нотаток, 190 754 документи в ES), ціни гостя = `price × 0,75` (крім 13 дітей 5185 зі спецціною), smoke 200, пошук
   працює (на старому Falcon — 500), `build.sh check dev 300` — 912 адрес OK. ✅ 26.11: повний `check dev all` — усі 282 613 адрес OK (за три проходи: 1-й ~12 год, збої — домашня мережа та 503 під час деплоїв, жодної помилки редиректу; повтор лише невдалих — у scratchpad). Перевірки: `build.sh check dev all` (2.8), цифри каталогу (2.6), smoke (головна, сторінка авто, фіндер, гараж, товар,
   кошик, checkout без оплати, пошук).
9. Після «ок»: видалити `devfalcon_magento` (−5,9 ГБ).

**Відкат:** `env.php.bak-*` назад, `current` → попередній реліз у `~/www/releases`, `cache:flush`. База
`devfalcon_magento` лишається до кроку 9.

**Локальне середовище** вже є (`falcon_cdr` на Mac, див. «Локальний запуск»), окремий дамп dev для Е3 не потрібен.

## Е3. Вигляд, доставка, оплата — 17 год

| # | Крок | Звідки |
|---|---|---|
| 3.1 | **Тема:** дочірня `Magelab/falcon` на живій темі CDR `Magelab/cdr` (як CCP `Magelab/ccp`): палітра проду Falcon (`#D9362E` / `#B92D27` / `#1B1B1B`), шрифт Inter замість Archivo / Plex, логотип, favicon, meta, `theme-color`, листи; десктоп і телефон | CCP етап 5 |
| 3.2 | **US-формулювання в шаблонах і коді:** H1 / meta сторінок авто (`RowFactory`: «… \| CrossDrilledRotors.ca»), «Ships from Mississauga», кленовий лист, `HomeStructuredData`, `pub/llms.txt`; телефон і чат Falcon **[замовник: телефон, модуль чату]** — зараз ключ чату Falcon веде в Zendesk CDR | список з CCP 0.3 |
| 3.3 | **Листи від Falcon з авто:** відправник і копії (зараз у проді Falcon лист іде від `crossdrilledrotors@gmail.com` і копіюється на 4 адреси CDR / DBC), назва магазину в листах; авто в замовленні, листі й інвойсі — функція CDR | `docs/falcon-site-findings.md` |
| 3.4 | **Доставка й оплата:** тарифи US (зі сторінки доставки Falcon: Standard безкоштовно від $100 / $8.99, Expedited $14.99, Overnight $29.99), без Канади (прибрати «Canada Post Next Day»); PayPal з Apple Pay і Google Pay; купон 10 % за підписку **[замовник: купон]**; на dev по замовленню кожним способом | |
| 3.5 | **Окремо від CDR:** прибрати трекінг CDR (GTM `GTM-P4LQC89D`, GA4 `G-QC7F3RFW14`, Meta, Reddit, Google Ads, Klaviyo CDR), meta DBC у head; до ID Falcon сайт працює без трекінгу | `docs/falcon-site-findings.md` |

#### Стан 3.1 за `docs/FALCON_THEME_HANDOFF.md` (2026-11-27, локально)

- Крок 0 погоджено: дочірня `Magelab/falcon` на `Magelab/cdr`, лише перекриття. Відповіді: бренд «American», повернення
  **30 днів**, попап «save up to 23%» лишається, телефон — пізніше, Inter 800/900 — з rsms/inter v3.19 (OFL).
- Токени за таблицею handoff (`redesign/_tokens.less`): hover/дрібний акцент `#B8241D`, текст `#5D5D5D`, фон `#F7F7F7`,
  рамки `#EEE`/`#E5E5E5`; IBM Plex Mono → Inter (eyebrow 800 uppercase), Plex більше не вантажиться; preload Inter 900.
- Головна (крок `sql/60`, повна розмітка блоків): pill «▲ YOUR AMERICAN BRAKE SPECIALIST», H1 72/900, блок вибору авто в
  темному склі («Select Your Vehicle for Perfect Fit», «SEARCH →»), чипи на фото, картки комплектів з ✓ і «Shop … →»,
  мозаїка (фото / фото / світла / акцентна), чорний About, відгуки з ★ і аватаркою, чорний футер. Меню: Catalog + Wholesale.
- Шаблони CDR зроблено налаштовуваними замість копій: колонки футера — аргумент `columns` (Falcon: SHOP / SUPPORT / COMPANY
  з макета; Warranty → сторінка повернень, FAQ → Customer Service до 4.2).
- Червоний CDR на картці товару (`@pdp-red`) → токен Falcon. `setup:static-content:deploy` теми — чисто.
- **Лишилось / помітити:** телефон у футері й «Ask a brake specialist» (з'являться з конфігу); «Read all reviews» прибрано —
  сторінки відгуків немає; на картці товару нижній ряд довіри CMS без іконок (медіа CDR) і опис «Mississauga» — 4.3/4.4;
  плитки підкатегорій без фото — 4.4; #d82731 у garage / старому пошуку (майже як червоний Falcon).

#### Картки товарів як на старому Falcon (2026-11-29, локально; на dev — з деплоєм)

- Категорії, колекції, пошук, сторінки авто: сіра картка `#F7F7F7`, рамка `#CCC`, тінь і зум фото при наведенні, ціна
  окремим рядком, «Add to Cart» `#B92D27` → `#D9362E` при наведенні (як на проді; токени `@falcon-cta*`), серце wishlist
  поруч, без червоної смуги CDR під фото. На десктопі тип деталі й нотатка — панель під карткою при наведенні.
- Шаблони CDR лише розширено (без копій у тему): чипи + нотатка в обгортці `.product-item-attributes`; сторінки авто
  й колекції виводять дочірній блок `addto` (як категорія), тема Falcon додає його на сторінки авто з одним wishlist.
- «TAXES AND S/H INCLUDED» (CDR, Канада) → «FREE US SHIPPING OVER $100» (i18n теми): у Falcon доставка до $100 платна.
- **Помічено:** у configurable-товарів у індексі цін `price = 0`, тож бейдж «-25%» і закреслена ціна на картках не
  показуються (так само в CDR); на проді Falcon бейдж є.

#### Стан 3.2 (2026-11-27, локально; на dev — з наступним деплоєм + `build.sh apply dev 65`)

- ✅ **JSON-LD головної** (`HomeStructuredData`): назва, телефон, адреса беруться зі Store Information (Falcon Performance
  Brakes, 1170 101st Street, Bay Harbor Islands, FL 33154, US), логотип і рік заснування — аргументи layout. Тема Falcon:
  `logo-falcon.png`, року немає (у CDR 2004). Порожні поля не виводяться, тож телефон з'явиться, щойно його внесуть у конфіг.
- ✅ **Картка товару:** перша картка довіри «🚚 Free US shipping / On orders over $100» замість «🍁 Canadian company /
  Ships from Ontario» (шаблон у темі Falcon). Номер CDR 1-877-251-4372 у «Ask a brake specialist» прибрано: телефон тепер
  аргумент `specialist_phone`, у Falcon порожній, тож посилання ховається.
- ✅ **Сторінки авто** (23 363 рядки): meta title « | Falcon Performance Brakes» (якщо вміщається в 60 символів), опис
  «… free US shipping over $100». Шаблони в `RowFactory`, наявні рядки переписує крок `sql/65-falcon-vehicle-pages.sql`.
- ✅ `pub/llms.txt` — Falcon, US, посилання на falconbrakes.com (без телефону й року).
- Футер (`your@email.ca`) і 404 («catalogue … across Canada») — уже через `i18n/en_US.csv` теми.
- **Лишилось:** телефон і чат **[замовник]** (кнопка «Live chat» досі відкриває Zendesk CDR); картка «90-day returns /
  Wrong fit? Free swap» — політика CDR, підтвердити в замовника (сторінка Returns — 4.2); фото DBC у
  `category/products.phtml` і в «My product reviews» — 4.4.

#### Стан 3.3 (2026-11-29, dev ✅ — `build.sh apply dev 20`)

- Відправник усіх листів — Falcon (`Falcon Sales` / `Falcon Support` / `Falcon Performance Brakes` <info@falconbrakes.com>,
  `FALCON_EMAIL` у `build.sh`, справжню адресу дасть замовник), форма контактів і `orderemail` — туди ж; `copy_to` усіх
  листів продажу порожні (кроком 20 з 26.11). Шаблони листів теми (`crossdrilledrotors/theme/Magento_Sales/email`) без
  CDR / DBC / Canada; логотип листа — `Magelab/falcon/Magento_Email/web/logo_email.png`.
- **Лист замовлення → повний шаблон Magento**, як на старому Falcon: CDR у конфігу ставить шаблон БД 22 (Thanking_Catalog
  `cross_email_template`: лише товари й кількість, без адрес, оплати, цін і суми). Крок 20 видаляє
  `sales_email/order/template` і `guest_template`. Тема листа «Your Falcon Performance Brakes order confirmation».
- `tax/sales_display/grandtotal` = 0: один рядок «Grand Total» у листах, замовленнях і інвойсах, як у кошику (було
  Excl. / Tax $0 / Incl. — так і на старому Falcon).
- Перевірено рендером листа реального замовлення на dev без відправки (пошта dev вимкнена в env.php,
  `system/smtp/disable = 1`). Поля оплати Payment Services перекладаються («Payment Type», «Card Ending in»…); сирі ключі
  `cc_type` / `cc_last_4` бачиш лише в CLI-рендері без завантаження перекладів області.
- **Лишилось:** авто в листі й інвойсі (функція CDR) — на тестовому замовленні з авто в 3.4; адреса відправника
  **[замовник]**.

#### Стан 3.4 (2026-11-29): доставка ✅ (Expedited — після деплою модуля), оплата ⏳

- **Доставка за сторінкою Falcon `/shipping-info`** (крок `sql/22-falcon-shipping.sql`, лише США):
  Standard «3-7 business days» — table rate за сумою після знижок: $8.99 до $100, $0 від $100; Expedited «2-3 business
  days» $14.99 за замовлення; Overnight «1 business day» $29.99 за замовлення. Вимкнено CDR: Canada Post Next Day,
  Expedited CA/VN $59.99, International $250, Free Shipping (замінено table rate), Iwmart $229.99 (віддалені провінції
  Канади). На старому Falcon (дамп 07.2026) для США були лише Free від $100 і «US Expedited» $14.99 **за товар**, без
  $8.99 і Overnight — сторінку доставки конфіг не виконував.
- `flatrate3..5` у базі — залишок розширення старого Falcon, якого в коді CDR немає (метод просто не з'являвся) →
  новий модуль **`Magelab_ShippingRates`** (`modules/module-shipping-rates`, carrier `magelab_expedited`: ціна за
  замовлення або за товар, країни, налаштування в Stores → Shipping Methods). `composer require` + `config.php`.
  Перевірено локально через `Shipping::collectRates` ($41.12 / $99.99 / $100 / $256.21 — усі три методи, поріг вірний);
  на dev Standard і Overnight уже працюють через REST кошика, Expedited — після деплою.
- **Оплата:** на dev способів оплати 0. CDR тримає оплату на Payment Services; у базі лишались merchant ID CDR
  (`payment/payment_methods/*`) — видалено на dev, крок 10 тепер їх чистить. Falcon на проді приймає оплату через
  Payment Services (замовлення 26.10: `payment_services_paypal_hosted_fields`, production) — потрібні **ключі Commerce
  Services і merchant ID Falcon з проду** (власник проду), для dev — sandbox. Тоді PayPal + картки + Apple Pay / Google Pay.
- Лишилось: оплата; купон 10 % **[замовник]**.

#### Тестові замовлення на dev (2026-12-02) ✅

- Оплата — тимчасово Check / Money order («TEST ONLY», після тесту вимкнено). Шлях як у покупця: вибір авто на головній
  (2026 AUDI A4) → картка товару SM-1953 (варіант авто підставився сам) → Add to Cart → REST гостьового кошика.
- 100038573 Overnight $29.99 (3 шт., $256.38) · 100038574 Standard $8.99 ($85.46) · 100038575 Expedited $14.99
  ($85.46 → $100.45) + інвойс 100033384.
- **Авто в замовленні:** CDR передає вибраний варіант через приховане поле `carinfo` форми товару
  (`pdp-vehicle-fit.js`) → `Thanking_Catalog` пише «Car Info» в `additional_options` рядка, плюс «Note» сумісності й
  атрибути варіанта (Make / Model / Year / Trim). Є в замовленні, листі замовлення, листі інвойсу і PDF інвойсу ✅.
- **Знайдено:**
  - ✅ лист інвойсу (`crossdrilledrotors/theme/Magento_Sales/email/invoice_new*.html`) — політика CDR («Cross Drilled
    Rotors guarantees 100% fitment…», без повернень обробленого, 50 % за скасування) → «Fitment» і «Returns» Falcon
    (30 днів, адреса пошти магазину); остаточне формулювання **[замовник]**;
  - ✅ Terms and Conditions у checkout (`checkout_agreement` 1, обов'язкова галочка) — текст CDR («provinces», доставка
    «before tax») → текст Falcon кроком `sql/68-falcon-checkout-terms.sql` (dev ✅); правиться в Stores → Terms and
    Conditions **[замовник]**;
  - PDF інвойсу: адреса — крок 68 ✅; логотип — завантажити в адмінці (Sales → Invoice and Packing Slip Design), це медіа;
  - той самий товар, доданий двічі, стає окремими рядками по 1 шт. (так у CDR: `additional_options` додаються після
    порівняння рядків кошика).

#### Підбір авто: Year → Make → Model → Engine (2026-11-30, запит замовника)

- Порядок списків — налаштування `magelab_vehiclecatalog/finder/level_order` (Stores → Configuration → MageLab →
  Vehicle Catalog → Vehicle Finder), за замовчуванням як у CDR (Make першим); Falcon — крок
  `sql/67-falcon-vehicle-finder.sql`. Дані авто, URL сторінок (`/audi/rs6.html?year=&engine=`) і гаражі не змінюються.
- Код: провайдер опцій фільтрує за будь-якими вже вибраними рівнями (`FitmentOptionsProviderInterface::getOptions`),
  endpoint `vehiclecatalog/ajax/options` і `garage/vehicle/children` — без прив'язки до порядку; `finder.js`,
  `preselect.js`, шаблони селектора (головна, collections / vehiclecatalog, CMS, категорія), гараж у шапці (KO) і
  сторінка «My Garage» беруть порядок із налаштування. Індекс `(year, make, model)` на
  `magelab_automotive_vehicle_category_map` (setup:upgrade). «View parts» без двигуна вимагає рік і марку.
- **magepack:** бандли в темі CDR зібрані заздалегідь і містять старі `finder` / `preselect` / `header-vehicle` →
  оновлено скриптом `bin/patch-magepack.py` (запускати після змін цих модулів).
- Крок 67 також прибирає заглушку CDR «MAKE / MODEL / YEAR / ENGINE» (тестова категорія без товарів, була пунктом
  «MAKE» у списку марок) і вимикає її сторінки `make.html`, `make/model.html`.
- Перевірено локально: юніт-тести (garage, vehicle-catalog, virtual-catalog-automotive — 196 OK), рендер головної
  (рік першим, 120 років), каскад 2026 → AUDI → RS6 → 4.0L V8 Turbocharged через endpoint. На dev (2026-12-02) ✅: каскад, відновлення вибору, Reset, пошук без двигуна,
  гараж у шапці; поля біліють по кроках (доступні — білі, заблоковані — сірі).

## Е4. Контент і фото — 16 год

| # | Крок | Звідки |
|---|---|---|
| 4.1 | Головна й контент: 119 CMS-блоків CDR зі згадками Canada / CDR / DBC → Falcon / USA (тексти й фото — з поточної головної falconbrakes.com); банери Falcon | CCP етап 4 |
| 4.2 | Сторінки Shipping / Returns / Warranty / Terms для US, About Us. У проді Falcon Returns / Warranty / Terms / FAQ / Privacy зараз порожні; About / Contact / Shipping — є (`MageLab_FalconContent`) | |
| 4.3 | Описи товарів і нотатки: 190 тис. описів CDR кажуть «склад у Канаді» → генератор CDR з формулюваннями Falcon (`--samples` на вибірці) | CCP 2.7 |
| 4.4 | Фото Falcon на товарах, у фільтрах і колекціях (коробки FALCON EVO замість DBC); фото комплектів з правильною кількістю роторів — безкоштовно | медіа Falcon за SKU |

#### CMS-блоки опису товару без DBC / CDR (2026-11-29, dev ✅ — `build.sh apply dev 62`; банери — з деплоєм)

- **Банери DBC** «Other Brakes kits available for your vehicle» (`banner1-5.jpg`, DBC Black Drill Slot / Koted /
  Stainless / Drilled / Silver) вшиті в `crossdrilledrotors/theme/…/product/view/attribute.phtml`, видно при переході
  з категорії → аргумент `show_kit_banners`, у темі Falcon `false` (`Magento_Catalog/layout/catalog_product_view.xml`).
- **Блоки серій за префіксом SKU** (111 блоків) брали картинки з `https://www.crossdrilledrotors.ca/media/…` (самі
  картинки Falcon: Evo pads, EVO rotor modules, break-in) → 41 файл скопійовано в `pub/media/wysiwyg/falcon-desc/`
  на dev, крок `sql/62-falcon-cms-blocks.sql` переписує посилання на `/media/wysiwyg/falcon-desc/…`. **На запуску:**
  папку `wysiwyg/falcon-desc` перенести в медіа проду (разом із рештою медіа).
- Биті й на CDR `BRAKE-PAD-MODULE-2.jpg` / `Mobile-brake-rotor-module-3.jpg.jpg` → `desktop_ceramic.jpg` /
  `brake-rotor-module-3.jpg`. З `ceramic-` / `kevlar-pads-description` і `g3000-description` прибрано `dbc-1` / `dbc-4`.
  Категорія «Premium X-Coated Brake Kits»: `page_108` (DBC) → `page_115`.
- Вимкнено (ніде не рендеряться або лише DBC): базові блоки серій без суфікса, `product-details-page`,
  `product_pageright_block`, `cms-footer`, `cms-customer-login` (фото супорта DBC на сторінці входу; фото Falcon — коли
  дасть замовник). Бекап таблиці на dev: `~/cms_block-before-62-20261129-1430.sql.gz`.
- Перевірено на dev: CER-0001, BC-60001000-K, вхід — 0 посилань на CDR, 0 DBC; усі 39 локальних картинок 200.

#### LiteMage (2026-11-29, dev ✅)

- Docroot Falcon — `current/pub`, а `LiteMage on` у CDR стоїть у кореневому `.htaccess` → для Falcon сервер не
  передавав `X-LITEMAGE`, модуль LiteMage був вимкнений: HTML кешувався як публічний (`max-age=86400` у браузері),
  очищення Magento не доходили (звідси `rm -rf ~/lscache`). Так само й на живому falconbrakes.com.
- `LiteMage on` додано в `pub/.htaccess`: на dev `X-LITEMAGE=1`, браузеру `no-cache`, `hit,litemage`,
  `cache:flush full_page` очищає. **На запуску** перевірити ці заголовки на falconbrakes.com.

#### Мобільна PDP і тексти товарів (2026-11-29)

- **Тексти:** усі 190 943 товари (description + short_description) закінчувались «Shipped from our Mississauga warehouse,
  with duties and taxes included.» → «Free shipping across the USA on orders over $100.»: генератор (`Wording`
  closingLine у di.xml модуля virtual-catalog) і крок `sql/66-falcon-product-texts.sql` (dev ✅, 381 886 рядків, ~3 хв;
  пошуковий індекс підтягує cron). Інших канадських / CDR / DBC фраз в описах немає.
- **Мобільна PDP:** картки довіри (`product_content`) — сітка 2×2 замість чотирьох карток на весь екран; у «Special
  offers» ціна над кнопкою (порядок у шаблоні CDR навпаки) — тема Falcon, з деплоєм.
- Лишилось: кнопка чату (Zendesk CDR) накриває правий край «Add to cart» у липкій панелі — вирішиться разом із чатом
  Falcon **[замовник]**.

#### Аудит Е4 на dev (2026-12-02, read-only)

- **4.3 тексти товарів** — ✅ (крок 66).
- **4.4 фото товарів:** усі configurable-товари використовують лише 66 файлів (фото серій за типом: `xdb-k.jpg`,
  `sm.jpg`…) — і вони вже Falcon (логотип, коробки FALCON EVO), DBC немає ✅. Бракує файлу `/w/h/wheel_hubs.jpg`
  (посилаються **27 470** товарів, маточини; у папці є `wheel-hub-bearings.jpg`, `wheel-bearings.jpg`) і трьох
  `22013_tm_*_ang.jpg` (по 1 товару). Лишаються: плитки підкатегорій без фото (29 категорій мають image), фото DBC у
  `category/products.phtml` і «My product reviews», іконки ряду довіри на PDP (медіа CDR), фото на сторінці входу.
- **4.1 CMS-блоки:** блоки головної чисті (збіги «cdr» — лише CSS-класи `cdr-…`). Слово DBC у 7 блоках опису серій
  (`ceramic-` / `kevlar-` / `oef-` / `semi-met-pads-`, `slotted-grey-`, `bearings-`, `drums-description`) і логотип
  DBC у блоці `footer` (41).
- **4.2 сторінки:** усі CMS-сторінки dev — CDR (титули «- CrossDrilledRotors.ca», About «Canadian…», Shipping /
  Terms / Privacy / Returns про Канаду, сторінки брендів XDR / DBC, `wholesale`, `automotive-brake-performance-hub`).
  На живому falconbrakes.com є тексти Falcon: About (`/about-us`, ~3 тис. символів, але title «…in Canada»), Shipping
  (`/shipping-info`), Contact, Terms (~16 тис.), Customer Service; **Returns, Warranty, FAQ, Privacy — порожні**.

#### Сторінки й блоки (2026-12-02, кроки 69–70, на dev)

- **69** `69-falcon-cms-pages.sql` генерує `bin/falcon-db/gen-cms-pages.py` з `bin/falcon-db/content/pages/<identifier>.html` (шапка-коментар: title, meta, source). Ті самі identifier, що в CDR, тож меню, футер і редиректи кроку 50 працюють. Тексти: About і Shipping — з falconbrakes.com; Terms — адаптовані під США (Флорида, Miami-Dade, USD); **чернетки для клієнта**: Returns & Warranty, FAQ (customer-service), Privacy, як оформити гуртове. Плюс enable-cookies, H1 = `content_heading` (= title), break-in без LUK. Вимкнено 9 сторінок CDR; 301 `contact-us` → `contact` і `home` → `/`. Посилання `{{store direct_url}}` (`url` додає `/` у кінці). Стилі `.falcon-page` — у `Magelab/falcon` `_extend.less`, з'являться після деплою.
- **70** `70-falcon-cms-blocks.sql`: DBC → Falcon у 7 блоках описів (колодки, ротори, підшипники, барабани), лого DBC у блоці `footer` → `wysiwyg/falcon-logo.png`.
- Контент самої сторінки `home-page` — CDR (Канада, DBC), але не показується: головну тема збирає з блоків `cdr_home_*`.

#### Фото: фільтри, категорії, логін (2026-12-03, на dev)

- **Плитки фільтрів PLP** (позиція, тип, обробка ротора, покриття, матеріал колодок, рівень, тип комплекту): 29 swatch-картинок, у базі є (`eav_attribute_option_swatch`), а файлів у `pub/media/attribute/swatch/` на dev не було, тож Magento віддавав `src=""`. Залито з локальної копії CDR; 4 картинки матеріалу колодок (коробки з логотипом DBC) замінені на нейтральні: колодки з коробки OE Formula на кольоровій підкладці (червоний, чорний, зелений, синій).
- **Картинки категорій** (29 шт., `catalog/category/*.jpg`, на dev не було жодної): зібрані 900×506 на білому з нейтральних фото (swatch, `collection-*.jpg` теми, фото комплектів Falcon).
- **Логін**: крок 71.
- **Картинки описів товарів (2026-12-03, від клієнта, під новий шрифт і кольори):** 14 десктоп + 14 мобільних (`Falcon-description-images*.zip`, з PSD) → `wysiwyg/falcon-desc/assets/` під тими самими назвами, тож блоки описів не змінювались. Стиснуті: десктоп 1600 px, мобільні 780 px, прогресивний JPEG (6,7 МБ). Старі назви колодок (`desktop carbon.jpg`, `desktop-carbon.jpg` → Carbon = PAD-MODULE-1; `desktop ceramic.jpg`, `desktop_ceramic.jpg` → Ceramic = PAD-MODULE-2) і `Mobile-brake-rotor-module-4_1.jpg` перезаписані новими. Старі файли — `falcon-desc/assets-old-20261203/`. `desktop Brake Calipers.jpg` і `evo-track.png` (блок `black-xd-description-r`) нових версій не мають. Описи колодок — крок 72: Carbon → модуль 1, Ceramic → 2, Kevlar → 3, OE Formula і Semi-Metallic → 4 (Evo Metallic); перевірено на CARB-0001, CER-0004, KEV-0004, OEF-0004, SM-0004.
- **About, Wholesale, Shipping від клієнта (2026-12-03):** готові HTML-сторінки (`Falcon-About-Us-Page.zip`, `Falcon-Wholesale-Page.zip`, `Falcon-Shipping-Page.zip`) стали вмістом `content/pages/about-us.html`, `wholesale.html`, `shipping-information.html` (крок 69, layout `cms-full-width` через новий ключ `layout:`). Свої H1, стилі `.fba` / `.fbw` / `.fbs` і скрипти всередині сторінки. Зміни до клієнтського коду: без Google Fonts (Inter 400–900 дає тема), посилання через `{{store direct_url}}`, у картці Black XD чорний ротор (`xdb-r.jpg` з каталогу, `rotor-xdb-black.jpg`), на Shipping прибрано бічний скрол на телефонах. Форма Wholesale шле заявку в контакт-форму Magento (`/contact/index/post`, лист на Contacts email = info@falconbrakes.com), помилку (ключ форми) читає з cookie `mage-messages`, інакше mailto. Картинки — `wysiwyg/falcon-about/`, `falcon-wholesale/`, `falcon-shipping/`.
- **Ціни доставки (клієнт, 2026-12-04; лише США):** Standard безкоштовно від $100, $19.99 до $100, 5–7 робочих днів; Expedited $39.99, 3–5 днів, замовлення до 1 PM EST; Overnight вимкнено. Крок 22 (checkout), крок 68 (текст умов на checkout, + пункт 7 про сторінки у футері), сторінка Shipping («$19.99 under $100»), FAQ (відповідь, JSON-LD, калькулятор), дефолти модуля `module-shipping-rates`. Міжнародна доставка ($300 з 20.11) поки не потрібна.
- **Сторінки футера від клієнта (2026-12-04, папка Google Drive):** Customer Service & FAQ (пошук, теми, FAQPage JSON-LD), Privacy Policy, Terms & Conditions, Returns & Warranty → `content/pages/*.html` (крок 69, `cms-full-width`, стилі `.fpb-help` / `.fpb-legal`, посилання через `{{store direct_url}}`). Текст юридичних сторінок не змінювати без власника. **Вимоги з README клієнта** (зроблено 2026-12-07, див. нижче «Вимоги README»): (1) на сторінці кожного ротора показати строк гарантії (1/2/3 роки) біля ціни з посиланням на `/return-exchange-warranty-policy#warranty` і в листі / інвойсі замовлення; (2) товари «final sale» / під замовлення позначати на сторінці товару; (3) посилання на Returns з кошика, checkout і листів; (4) cookie consent з «Your Privacy Choices» і GPC, якщо стоять Meta Pixel / Google Ads / Analytics. Чекбокс умов на checkout уже є (крок 68).
- **Соцмережі у футері:** Instagram, Facebook, LinkedIn, Google в нижньому рядку футера: аргумент layout `social_links` (falcon `Magento_Theme/layout/default.xml`), іконки в `cdr/footer.phtml` (CDR без аргументу їх не показує).
- **Contact від клієнта (2026-12-04, `Falcon-Contact-Developer-Package.zip` у тій самій папці Drive):** не CMS, а шаблон форми Magento в темі Falcon — `Magento_Contact/templates/form.phtml`, `layout/contact_index_index.xml` (`cms-full-width`, без заголовка Magento, meta з README), `web/css/falcon-contact.css` (CSS клієнта + Magento: без картки CDR навколо форми, без відступу під шапкою), `web/js/falcon-contact.js`. Форма лишається стандартною (action, name / email / telephone / comment, form key, honeypot, captcha, валідація); тема, номер замовлення й VIN дописуються на початок повідомлення `[Topic: …] [Order: …] [VIN: …]`. Телефон, чат і соцмережі беруться з аргументів `cdr.footer.main` (одне місце): без телефону немає картки «Call us», без чату — «Live chat»; зараз видно лише Email. Адреса в «Find us» — з макета (1170 101st Street, Bay Harbor Islands, FL 33154). Перевірено на dev 2026-12-05: десктоп і телефон, відправка → «Thanks for contacting us».
  - **Від клієнта:** телефон Falcon (аргумент `phone` у falcon `Magento_Theme/layout/default.xml`) і ключ Zendesk messaging (зараз `chat_enabled=false`; ключ CDR не годиться). Коли буде чат — `falcon-contact.js` на всіх сторінках, щоб працювали посилання `#chat`.
- **Залишки аудиту Е4 закрито (2026-12-06):**
  - `wheel_hubs.jpg` (27 470 маточин, image / small_image / thumbnail): файлу не було → взято той самий файл CDR (фото без бренду, 1000×1000) у `media/catalog/product/w/h/` на dev, база без змін.
  - Фото DBC у `crossdrilledrotors/theme` `category/products.phtml` — лише в гілці категорій 5-го рівня (старе дерево авто CDR); на Falcon таких категорій 0, не рендериться → без змін.
  - «My product reviews»: шаблон CDR показував фото DBC з crossdrilledrotors.ca → копія в темі Falcon (`Magento_Review/templates/customer/list.phtml`) з власним фото товару.
  - Ряд довіри (PDP `product_content`, головна `cdr_home_trust`): «No Duties / No Fee» (обіцянка CDR про мита з Канади) → «No Hidden Fees», крок 70. Решта вже US: Lowest Price in US, Free Shipping over $100, 30 Day Returns (= політика клієнта).
- **Вимоги README (2026-12-07, локально перевірено; на dev — з деплоєм):** новий модуль **`Magelab_StorePolicy`** (`modules/module-store-policy`, `composer require` + `config.php`):
  - **Гарантія ротора:** Stores → Configuration → Catalog → Warranty and Final Sale → «Warranty by SKU Series», рядок `ПРЕФІКС = роки` (`XDB = 3`); товар підходить, якщо SKU починається з `ПРЕФІКС-` (комплекти й варіанти теж). Серії роторів і комплектів: `BC` Black Koted, `G` G3000, `SLB` Slotted Black, `SLG` Slotted Silver Geomet, `SS` XD & Slotted Silver Geomet, `STST` Premium Silver Geomet, `XDB` Black XD, `XDG` XD Silver Geomet, `XDS` XD & Slotted Black Koted. Поки правил немає — нічого не показується; **строки дає клієнт**, тоді — крок у базі (`store_policy/warranty/rules`).
  - **Final sale:** атрибут товару `final_sale` (Yes/No, група General; configurable або варіант). Список товарів — **від клієнта**.
  - Обидва — на сторінці товару під ціною (порядок 5 у flex-колонці CDR, посилання на `#warranty` / `#returns`) і в `additional_options` позиції замовлення при оформленні: лист замовлення, лист інвойсу, PDF-інвойс, My Orders, адмінка — як було на момент покупки. Перевірено локально: замовлення 100038573, PDF з «Warranty: 2-year rotor warranty» і «Final sale».
  - **Посилання на Returns:** під підсумком кошика й під Order Summary на checkout (Returns & Warranty, Shipping, Terms, Privacy, через `window.checkoutConfig.storePolicy`); у листах — підвал листів теми Falcon (`Magento_Email/email/footer.html`).
  - **Your Privacy Choices** (Privacy Policy обіцяє «cookie settings link in our website footer» і повагу до GPC): посилання в нижньому рядку футера (аргумент `privacy_choices` у `cdr.footer.main`), діалог з перемикачем, cookie `fpb_privacy=optout` на рік; GPC = відмова, перемикач заблоковано. У `<head>` першим: `window.fpbPrivacy` і Google Consent Mode v2 default (`ad_*` denied при відмові), подія `fpb_privacy` у dataLayer. Трекерів на dev зараз немає (GA4, Ads, Pixel, Klaviyo вимкнені), тож банера не потрібно; **на запуску GTM / Pixel ставити так, щоб читали цей стан**.
  - Під підпискою у футері — «Unsubscribe anytime. See our Privacy Policy.» (README Privacy: посилання з підписки).
  - **Лого в PDF-інвойсі:** крок 73 (`sales/identity/logo`, `logo_html`), файл `bin/falcon-db/media/sales/store/logo/default/falcon-invoice-logo.png` (лого теми на білому, RGB) — на dev залито й застосовано.
- **Гайди від клієнта (2026-12-07, Drive «BRAKE PAD/ROTORS COMPARAISON»):** сторінки `rotor-guide` і `brake-pad-guide` (`content/pages/*.html`, крок 69 тепер створює сторінки, яких немає; `cms-full-width`, скоуп `.frg` / `.fpg`, перший заголовок — H1, картинки з base64 → `media/wysiwyg/rotor-guide`, `brake-pad-guide`); на головній замість «Difference between Falcon brake kits» — блок «Not sure which Falcon brakes to choose?» (крок 74, `cdr_home_collections`, картинки `wysiwyg/falcon-*-guide-card.jpg`). На dev залито й перевірено 07.12 (десктоп, 390 px, перемикач покриття, фільтр колодок).
- **G3000 (клієнт, 2026-12-07):** картинки комплектів у новому форматі — `g3000-dk` (картинка клієнта), `g3000-k`, `g3000-cal`, `g3000-k-cal` (зібрано з роторів pic2 / макетів STST, коробки Evo Metallic = колодки Premium Semi-Metallic комплектів), ті самі назви файлів (`bin/falcon-db/media/catalog/product/g/3/`), зменшені копії в `catalog/product/cache` видалено, старі файли на dev — `~/backup-g3000-20261207`. Опис: крок 75, блок `g3000-description` (один на всі SKU `G-`) = модуль клієнта `G3000-Rotor-Description-{Desktop,Mobile}.jpg` + обкатка гладкого ротора. На dev залито й перевірено 07.12. **На запуску** `launch-media.sh` перенесе файли, але зменшені копії на проді теж прибрати (`find catalog/product/cache -path '*/g/3/*' -name 'g3000-*k*.jpg' -delete` і `g3000-dk`).
- **OE Formula (клієнт, 2026-12-07):** крок 76 — головна картинка всіх OEF = коробка клієнта `o/e/oef-box.jpg` (нова назва, щоб не заважав кеш), фото колодки `oef.jpg` лишилось другим у галереї; генератор (`SkuImageResolver` fixedMap у di.xml модуля віртуального каталогу) теж дає `oef-box.jpg`. Ще 3 ракурси коробки від клієнта не використано (одна головна на серію). Опис: крок 78, блок `oef-pads-description` = лист клієнта `Falcon-OE-Formula-Brake-Pads-Sheet-{Desktop,Mobile}.jpg` (замість модуля Evo Metallic з кроку 72). На dev залито й перевірено 07.12.
- **Пари дисків -D / -R (клієнт 07.12, зроблено 10.12):** 18 файлів замість одного диска на фото — `-D` = два праві диски з `-DK` своєї лінійки (логотип як у -DK), `-R` = ті самі два + одна коробка (bc, stst — Evo Ceramic `cer`; slb, slg, ss, xdb, xdg, xds — Evo Carbon `carb`; g3000 — Evo Metallic `sm`), логотип як у -K; 1000×1000, ті самі назви, база не мінялась. Тінь під дисками згладжено (у -DK від CDR вона з білими вирізами). Файли: `b/c/bc-{d,r}.jpg`, `s/l/slb-{d,r}.jpg`, `s/l/slg-{d,r}.jpg`, `s/s/ss-{d,r}.jpg`, `s/t/stst-{d,r}.jpg`, `x/d/xdb-{d,r}.jpg`, `x/d/xdg-{d,r}.jpg`, `x/d/xds-{d,r}.jpg`, `g/3/g3000-{d,r}.jpg` (копії в `bin/falcon-db/media/catalog/product/`). На dev: старі 5000-px файли в `~/backup-dr-20261210`, зменшені копії видалено, `cache:clean full_page`. **Cloudflare purge для дева потрібен** (g3000-d ще віддавався зі старого кешу). **На запуску** `launch-media.sh` перенесе файли; на проді теж видалити їхні копії в `catalog/product/cache`.
- **Блог (10.12):** назва сайту WordPress дева (`devfalcon_wordpress.wp_options.blogname`) = «Falcon Brakes Blog»; підміну CDR «Wordpress → Cross Drilled Rotor Blogs» у `FishPig/WordPress/Controller/Action/SeoMetaDataProvider.php` прибрано. **На запуску** — та сама назва в WordPress проду.
- **Запуск (5.x):** ці файли є лише в `shared/pub/media` dev → скопіювати на прод `attribute/swatch/`, `catalog/category/`, `wysiwyg/falcon-desc/assets/`, `wysiwyg/falcon-about/`, `wysiwyg/falcon-wholesale/` і `wysiwyg/falcon-shipping/` (усе це робить `bin/falcon-db/launch-media.sh`, уся папка медіа dev), а також `catalog/product/w/h/wheel_hubs.jpg` і чотири іконки ряду довіри PDP у корені `wysiwyg/` (`Box_return_svg_3.png`, `free-delivery-truck-svgrepo-com_4.png`, `no_FEE_2.png`, `price-tag-svgrepo-com_1__3.png`) — це медіа CDR, на проді Falcon їх немає.

## Е5. Запуск — 5 год

| # | Крок |
|---|---|
| 5.1 | **Вікно перемикання:** maintenance → фінальна вивантаження нових замовлень / покупців / підписників Falcon з моменту дампу (2.3) → імпорт → деплой нової кодової бази на прод → нова БД (окрема назва, стара лишається для відкату) → переіндексація 4,7 млн записів пошуку й цін (час заміряти на dev; сервер спільний з CDR) → smoke-тест → відкрити |
| 5.2 | Sitemap → Search Console, моніторинг 404 / 5xx перших днів, правка редиректів |
| 5.3 | Відкат: попередній реліз + стара БД (`env.php`), DNS не чіпаємо |

**Чекліст вікна запуску (2026-12-07):**
1. Перед вікном: ключі Payment Services Falcon на dev (sandbox) і перевірене тестове замовлення; телефон, ключ Zendesk, строки гарантії й final sale внесені (кроки в базі); `env.php` проду з `indexer/batch_size/catalog_category_product = 5000` і `catalog_product_price/configurable = 3500000`; диск сервера нижче 85 % (ES flood 95 % — read-only пошук усіх сайтів).
2. Maintenance на старому прод; фінальна вивантаження замовлень / покупців / підписників з моменту дампу → імпорт.
3. Деплой нової кодової бази на прод, нова БД (стара лишається для відкату), `build.sh apply prod`.
4. Медіа: `bin/falcon-db/launch-media.sh <prod-media>` (root, спершу dry run, потім `--go`): уся папка медіа dev без кешу, замінені файли проду — у бекап.
5. Переіндексація (`build.sh analyze` перед нею), cron, `cache:flush`.
6. Smoke-тест: головна, PLP з фільтрами, PDP (гарантія під ціною), кошик, checkout з оплатою, лист замовлення, PDF-інвойс з лого, contact, 301 зі старих адрес; заголовки LiteMage (`X-LiteSpeed-Cache`, `no-cache` браузеру).
7. Cloudflare: закрити origin лише на 80/443 (пошта відкрита), purge; Email Deliverability зелений.
8. Трекери (GTM / Ads / Meta / Klaviyo), коли клієнт дасть ID: після `privacy.choices.head`, з повагою до `window.fpbPrivacy.optedOut` / Consent Mode.
9. Sitemap → Search Console, моніторинг 404 / 5xx.

**Пошта falconbrakes.com (2026-12-04).** На сервері (cPanel `falconbrakes`): ящик `info@`, пересилки `orders@` і `support@` → `info@`,
Email Routing = Local Mail Exchanger. У Cloudflare додано: A `mail` → 148.113.220.215 (**DNS only**), MX `@` →
`mail.falconbrakes.com` (10), TXT SPF `v=spf1 +mx +ip4:148.113.220.215 ~all`, TXT `default._domainkey` (ключ з
`/var/cpanel/domain_keys/public/falconbrakes.com`), TXT `_dmarc` `v=DMARC1; p=none;`. Перевірено `dig @1.1.1.1`.
Cloudflare Email Routing **не вмикати** (замінить MX на свої). Попередження Cloudflare «origin IP partially exposed» через
`mail` — неминуче, поки пошта на тому ж сервері.
- **На запуску:** закриваючи сервер від обходу Cloudflare (лише IP Cloudflare), закривати **тільки 80/443**. Поштові порти
  25, 465, 587, 993, 995, 143, 110 лишаються відкритими для всіх, інакше пошта перестане ходити.
- Перевірити cPanel → Email Deliverability → falconbrakes.com (DKIM, SPF, DMARC зелені).

## Що потрібно від замовника

З клієнтського плану: доступ до GoDaddy (або 5 хв разом), телефон Falcon і модуль чату, купон 10 %,
пізніше ID Google Ads / GTM / Meta / Klaviyo.

Додатково з нашого аналізу:
- правило цін для товарів CDR, яких немає у Falcon (2.6), і підтвердження USD;
- рішення по 0.3 (репозиторій) і 0.4 (модулі Falcon: ціна за одиницю, wishlist);
- справжня адреса для листів Falcon (замість `crossdrilledrotors@gmail.com`) і кого копіювати;
- тексти Returns / Warranty / Terms / Privacy для US.

## Ризики

| Ризик | Що робимо |
|---|---|
| Ціни: SKU Falcon не збігаються з товарами CDR 1:1 | аналіз зіставлення першим кроком Е2, до обіцянки «кожен варіант з ціною Falcon» |
| Диск сервера 88%: нова база ~20–22 ГБ, повний reindex, ES watermarks 85/90/95% спільні з CDR (на 95% — read-only пошук усіх сайтів) | дамп без `*_cl` / індексів / логів, потоком без файлу; стару базу dev видалити після перевірки; вище 90% — стоп; reindex у нічне вікно |
| Модель цін різна: Falcon = `price` + `special_price` + −25%, CDR = `price` + −35% | рішення в 2.7 до прогону; звірка ціни для покупця на вибірці SKU |
| Ключі шифрування двох баз | обидва ключі в `env.php` або перешифрувати; перевірити PayPal на dev |
| Редиректи 282 тис. — 3 год вистачить лише на правила за шаблоном | спершу частка, що лягає на шаблон; решта — на сторінку авто / категорію |
| Нові замовлення Falcon між дампом і запуском | фінальна дозаливка у вікні 5.1 |
| Прод Falcon скомпрометований завантаженнями | 2.9 до перемикання; перевірити cron / код на сторонні файли |
| Після імпорту дампу статистика індексів InnoDB хибна (20 сторінок вибірки: у `catalog_product_entity_int` 1 914 значень `store_id` замість 2) → reindex `catalog_category_product` висить годинами (локально 24.11: 10 год на першій пачці) | `build.sh analyze` (його викликають `import` і `apply`): `STATS_SAMPLE_PAGES=4000` на таблицях > 500 тис. рядків + `ANALYZE` усіх таблиць; на сервері — перед кожним повним reindex. Плюс у `env.php` (локально, dev і прод) `indexer/batch_size/catalog_category_product = 5000`: на стандартних 100 000 MariaDB перемикає EAV-join на сканування за константним ключем (20 000 уже перемикає), корінь — 3 хв на пачку замість 1 с. І `indexer/batch_size/catalog_product_price/configurable = 3500000`: Magento ділить пачку композитних товарів на найбільшу кількість дітей (6 953 у CDR), тож стандартні 5000 дають **1 конфігурейбл на пачку** — ціни 190 тис. конфігурейблів × 4 групи рахувались би ~15 год; 3,5 млн / 6 953 ≈ 504 на пачку |
| `develop` (з відкладеною гілкою теми) випадково злитий у `main` | 0.1: не зливати, замінити `develop` новою кодовою базою |
