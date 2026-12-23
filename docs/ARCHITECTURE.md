# Architecture

## Layers

The app is organised feature-first. Every feature owns its three layers:

```
features/<feature>/
  data/          data sources and repository implementations
  domain/        entities and repository contracts
  presentation/  Cubits, pages and widgets
```

`core/` holds what more than one feature needs: the theme, routing, error
types, transport contracts and small helpers. `l10n/` holds the strings.

The dependency rule is one-way: presentation depends on domain, data depends
on domain, and domain depends on nothing but Dart. Widgets never talk to a
data source directly.

## State management

`flutter_bloc` with Cubits. Every screen has one Cubit that owns its state as
an immutable class with a `copyWith`. The catalog Cubit keeps the loaded
products and applies the category and search filters in memory, so filtering
never touches the network.

## Backend: app to worker to Odoo

```
Flutter app  ──HTTPS/JSON──▶  Cloudflare Worker  ──External JSON-2 API──▶  Odoo
             (no secrets)      (holds the key)                          (marketo)
```

The app never talks to Odoo and never holds a backend key. It only knows the
worker URL, passed at build time with `--dart-define=API_BASE_URL=...`. With
no URL the app runs on the bundled demo catalog.

The worker lives in `worker/` and exposes:

- `GET /products` - published products (`product.template` with
  `is_published` and `sale_ok`), returned as
  `{id, name, price, image_url, category, sku}` with the image URL pointing at
  Odoo's `/web/image/product.template/<id>/image_512`.
- `GET /categories` - `product.public.category`.
- `POST /orders` - creates the partner when the phone is unknown, then the
  sales order with one line per cart item, and returns `{order_name}`.
- `GET /health`.

Reads are cached for five minutes with the Cache API and CORS is open for the
app. Every Odoo call goes through one helper that tries the External JSON-2
API (`POST /json/2/<model>/<method>` with a bearer key) and falls back to the
legacy `/jsonrpc` endpoint (`common.login` then `object.execute_kw`) when the
instance does not serve JSON-2. The fallback is logged and invisible to the
app; the legacy path needs `ODOO_LOGIN` in addition to the key.

Orders are created as draft sales orders. Mapping `payment_method` onto an
Odoo payment field is still an open decision.

### Security

- `ODOO_API_KEY` is a Worker secret (`wrangler secret put ODOO_API_KEY`).
  Nothing secret is committed: `wrangler.toml` holds only the public URL and
  database name, and `worker/.env.example` lists the names with empty values.
- The app holds no key at all; it only holds a public worker URL.
- Odoo validates every call against the API key's user rights, so the key
  should belong to a dedicated user with the smallest rights the worker needs
  (products read, sales order create).
- Rotate the key at least every three months, as Odoo caps key lifetime.

## Data and the offline fallback

`CatalogRepository` is the contract the UI depends on. `CatalogRepositoryImpl`
tries a remote data source first when one is configured and otherwise uses
`DemoCatalogDataSource`, which ships with the app. The same fallback covers a
remote failure, which is what makes the app demo-able with no connection.

`ApiCatalogDataSource` reads the catalog from the worker; `ApiOrderDataSource`
posts the order. Both sit behind `AppConfig.hasApi`, so a build with no
`API_BASE_URL` stays fully local.

Source order for the catalog:

1. `ApiCatalogDataSource` - the worker, when `API_BASE_URL` is set.
2. `BundledCatalogDataSource` - the real catalog in
   `assets/catalog/marketo_catalog.json` (994 products, six categories, Arabic
   and English names, prices, image URLs). Parsed once and reused.
3. `DemoCatalogDataSource` - twelve sample products, the last resort.

Order submission without a worker issues a local reference instead of a real
Odoo order.

`CourseApiCatalogDataSource` remains a contract for the training-content
catalog.

Both return the same entities, so enabling either one changes no UI code.

## Routing

`go_router` with named paths in `AppRoutes`. The router is created once at
startup. Paths: `/`, `/product/:id`, `/cart`, `/checkout`.

## Localisation

Arabic is the default and English is one tap away from the app bar of every
screen. The strings live in `AppLocalizations`, a hand-written
`LocalizationsDelegate` with two maps, so there is no code generation step and
nothing to build offline. Right-to-left layout follows automatically from the
locale.

## Design system

Tokens live in `core/theme`: `AppColors` (ink `#0F172A`, accent `#FF6B35`,
background `#F8FAFC`), the 8-point `AppSpacing` scale with a single 12 radius,
`AppShadows.soft`, and `AppTheme.light(locale)` which picks Cairo for Arabic
and Inter for English from the bundled fonts. Shared widgets in
`core/widgets`: `PrimaryButton`, `PriceTag`, `QuantityStepper`, `EmptyState`,
`ErrorState`, `SkeletonBox`/`ProductGridSkeleton`. The catalog adds
`CategoryChip` and `ProductCard`.

Every screen has a designed loading, empty and error state. Product images are
bundled assets (`assets/products`) so the demo never depends on the network,
and the product image animates between the grid and the product page with a
`Hero`.

## Theming

A single light theme in `AppTheme`: a Material 3 colour scheme seeded from the
brand green, one spacing scale and one radius, plus the shared card, button
and input styling. No dark theme in this stage.

## Testing

- `test/cart_cubit_test.dart` covers add, merge, decrement and shipping.
- `test/catalog_cubit_test.dart` covers loading and both filters.
- `test/widget_test.dart` covers first launch and the language switch.

CI runs `flutter analyze` and `flutter test` on every push.

## Deliberate gaps in this stage

- No accounts, no payment and no order tracking.
- The checkout form validates and confirms locally; nothing is sent anywhere.
- The Odoo and Course API sources are contracts only.
- A license file is not included yet.
