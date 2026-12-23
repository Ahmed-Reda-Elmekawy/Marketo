# Marketo

A Flutter shopping app for Marketo customers: browse the catalog, open a
product, build a cart and place an order. The app ships with a bundled demo
catalog so it runs with no backend and no internet.

> Marketo is a personal project. It is not affiliated with, endorsed by or
> operated by any company.

## Requirements

- Flutter 3.24 or newer (stable channel) with the Dart SDK it ships with
- Chrome for the fastest run, or an Android emulator / device

## Run it

Generate the platform folders once (the repository ships the Dart code and
config only):

```bash
flutter create --platforms=android,ios,web --org com.elmekawy .
```

Then, to run against the live catalog and orders:

```bash
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=https://<worker-url>
```

Without `API_BASE_URL` the app runs on the bundled demo catalog and issues
local order references.

Otherwise:

```bash
flutter pub get
flutter run -d chrome        # fastest
flutter run                  # Android emulator or connected device
```

Analyze and test:

```bash
flutter analyze
flutter test
```

Build an Android APK for the demo:

```bash
flutter build apk --debug
# or, for a phone: flutter build apk --release
```

## Design

- One ink colour `#0F172A`, one warm accent `#FF6B35`, one light background
  `#F8FAFC`.
- Cairo for Arabic and Inter for English, both bundled in `assets/fonts`.
- An 8-point spacing scale, a 12 radius and one soft shadow.
- Product photos are bundled in `assets/products` so the demo runs offline.
- The app icon lives in `assets/branding/app_icon.png`; after the platform
  folders exist, generate the launcher icons with
  `dart run flutter_launcher_icons`.

## Project structure

```
lib/
  app/                     app widget: providers, theme, router
  core/
    constants/             app-wide constants
    error/                 failures and exceptions
    network/               transport contracts
    routing/               go_router configuration
    theme/                 colors, spacing, light theme
    utils/                 small helpers (price formatting)
    widgets/               shared widgets
  features/
    catalog/               data | domain | presentation
    product/               presentation
    cart/                  domain | presentation
    checkout/              presentation
  l10n/                    Arabic and English strings and the locale Cubit
test/                      unit and widget tests
docs/ARCHITECTURE.md       layers, decisions and stage status
```

## Catalog data

`assets/catalog/marketo_catalog.json` holds the real Marketo catalog: 994
published products with Arabic and English names, prices, categories and image
URLs. It is the default source, so the app opens with real products offline.
Source order is: API worker (when `API_BASE_URL` is set) → bundled catalog →
the small demo set.

## Backend

`worker/` holds a small Cloudflare Worker that talks to Odoo and keeps the API
key. Deploy it with:

```bash
cd worker
npm install
npx wrangler login
npx wrangler secret put ODOO_API_KEY
npx wrangler deploy
```

`ODOO_URL` and `ODOO_DB` are plain variables in `worker/wrangler.toml`; the key
is a secret. See `worker/README.md` and `docs/ARCHITECTURE.md`.

## Stages

- Stage 1 (done): project skeleton, theme, localisation, routing, catalog,
  product page, cart and checkout with bundled demo data.
- Stage 2 (next): read the catalog from the Marketo Odoo database with the
  bundled data as the offline fallback.
- Stage 3: order submission, accounts and payment.

## العربية

**نظرة عامة:** تطبيق ماركتو لعملاء المتجر، بيعرض الكتالوج والأقسام، وصفحة
المنتج، والسلة، وشاشة إتمام الأوردر، وبيانات تجريبية محفوظة جوه التطبيق تشتغل
من غير إنترنت.

**المتطلبات:** Flutter نسخة 3.24 أو أحدث (stable)، ومتصفح Chrome أو محاكي
أندرويد.

**خطوات التشغيل:** أول مرة بس، توليد ملفات المنصات:

```bash
flutter create --platforms=android,ios,web --org com.elmekawy .
```

بعد كده:

```bash
flutter pub get
flutter run -d chrome
flutter test
flutter build apk --debug
```

**هيكل المجلدات:** `lib/app` للتطبيق، و`lib/core` للأساسيات (الثيم، التوجيه،
الأخطاء، الشبكة)، و`lib/features` لكل ميزة مقسمة إلى data وdomain وpresentation،
و`lib/l10n` للنصوص العربية والإنجليزية.

**حالة المراحل:** المرحلة الأولى (الهيكل + الكتالوج + السلة + إتمام الأوردر
ببيانات تجريبية) خلصت. المرحلة الثانية ربط الكتالوج بقاعدة ماركتو على أودو
مع بقاء البيانات التجريبية كبديل. المرحلة الثالثة إرسال الأوردر والحسابات
والدفع.

**ملاحظة:** ماركتو مشروع شخصي، وغير تابع لأي شركة.
