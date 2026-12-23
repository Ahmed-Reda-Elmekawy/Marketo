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

## Data and the offline fallback

`CatalogRepository` is the contract the UI depends on. `CatalogRepositoryImpl`
tries a remote data source first when one is configured and otherwise uses
`DemoCatalogDataSource`, which ships with the app. The same fallback covers a
remote failure, which is what makes the app demo-able with no connection.

Two remote contracts are defined and not yet implemented:

- `OdooCatalogDataSource` for the Marketo Odoo database (products, categories,
  prices). It is behind `AppConfig.enableOdoo` (off) and holds no credentials.
  The real connection is added after the demo, over a read path that needs no
  stored credentials; nothing about the backend lives in the repository.
- `CourseApiCatalogDataSource` for the training-content catalog.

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
