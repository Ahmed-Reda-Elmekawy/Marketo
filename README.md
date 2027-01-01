<p align="center">
  <img src="docs/readme/cover.png" alt="Marketo" width="100%">
</p>

<h1 align="center">Marketo — Egyptian Shopping App</h1>

<p align="center">
  <strong>Developed by Eng. Ahmed Reda El-Mekawy</strong><br>
  Creativa Mansoura — Flutter Mobile App Development graduation project
</p>

<p align="center">
  <img src="docs/readme/creativa-logo.jpg" alt="Creativa Mansoura" width="96">
</p>

<p align="center">
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.50.3-02569B?logo=flutter&logoColor=white">
  <img alt="Dart" src="https://img.shields.io/badge/Dart-3.14.3-0175C2?logo=dart&logoColor=white">
  <img alt="Android" src="https://img.shields.io/badge/Android-first-3DDC84?logo=android&logoColor=white">
  <img alt="Modes" src="https://img.shields.io/badge/Modes-AR%2FEN%20%C3%97%20Night%2FDaylight-FFB44A">
  <img alt="Currency" src="https://img.shields.io/badge/Currency-EGP-0B1426">
</p>

## What is Marketo?

Marketo is my Egyptian e-commerce app: I sell real products without holding
stock. Products come from Taager into my Odoo store, a Cloudflare Worker
exposes a small, safe API, and the Flutter app is the customer storefront —
Arabic RTL first, English LTR fully supported, prices in Egyptian pounds,
cash on delivery to every governorate.

The catalog is live: **994 products** across five departments — Home (377),
Entertainment (292), Health & Beauty (200), Electronics (87) and
Clothing (37).

## Offers and store rules

- **10% launch offer** until 6 January 2027.
- **Shipping 25 EGP** to all Egyptian governorates.
- **Free shipping** on orders over **1,000 EGP**.
- **Cash on delivery** — the customer pays when the order arrives.
- Offers and changing numbers live on Home only; onboarding simply explains
  how the app works, so it never goes stale when an offer changes.

## Preview — every screen in the app

All 33 screens, captured from the running app on an Android emulator in English Night mode and shown in 3D phone mockups.

### 1. Getting in

| Splash | Onboarding | Login | Sign up | Verify email |
|---|---|---|---|---|
| <img src="docs/readme/screens/01-splash.png" alt="Splash" width="160"> | <img src="docs/readme/screens/02-onboarding.png" alt="Onboarding" width="160"> | <img src="docs/readme/screens/03-login.png" alt="Login" width="160"> | <img src="docs/readme/screens/04-signup.png" alt="Sign up" width="160"> | <img src="docs/readme/screens/05-verify-email.png" alt="Verify email" width="160"> |

| Change email |
|---|
| <img src="docs/readme/screens/06-change-email.png" alt="Change email" width="160"> |

### 2. Verification and account recovery

| Email code | Forgot password | Reset code | New password | Verify phone |
|---|---|---|---|---|
| <img src="docs/readme/screens/07-email-otp.png" alt="Email code" width="160"> | <img src="docs/readme/screens/08-forgot-password.png" alt="Forgot password" width="160"> | <img src="docs/readme/screens/09-reset-otp.png" alt="Reset code" width="160"> | <img src="docs/readme/screens/10-new-password.png" alt="New password" width="160"> | <img src="docs/readme/screens/11-verify-phone.png" alt="Verify phone" width="160"> |

| Code sent | Confirm password | Password changed |
|---|---|---|
| <img src="docs/readme/screens/12-code-sent.png" alt="Code sent" width="160"> | <img src="docs/readme/screens/13-confirm-password.png" alt="Confirm password" width="160"> | <img src="docs/readme/screens/14-password-changed.png" alt="Password changed" width="160"> |

### 3. Shopping

| Home | Categories | Category products | Search | Filters |
|---|---|---|---|---|
| <img src="docs/readme/screens/15-home.png" alt="Home" width="160"> | <img src="docs/readme/screens/16-categories.png" alt="Categories" width="160"> | <img src="docs/readme/screens/17-category-products.png" alt="Category products" width="160"> | <img src="docs/readme/screens/18-search.png" alt="Search" width="160"> | <img src="docs/readme/screens/19-filters.png" alt="Filters" width="160"> |

| Product details | Cart | Checkout | Order success | Favourites |
|---|---|---|---|---|
| <img src="docs/readme/screens/20-product-details.png" alt="Product details" width="160"> | <img src="docs/readme/screens/21-cart.png" alt="Cart" width="160"> | <img src="docs/readme/screens/22-checkout.png" alt="Checkout" width="160"> | <img src="docs/readme/screens/23-order-success.png" alt="Order success" width="160"> | <img src="docs/readme/screens/24-favourites.png" alt="Favourites" width="160"> |

### 4. Account and support

| Profile | My orders | Order tracking | Addresses | New address |
|---|---|---|---|---|
| <img src="docs/readme/screens/25-profile.png" alt="Profile" width="160"> | <img src="docs/readme/screens/26-my-orders.png" alt="My orders" width="160"> | <img src="docs/readme/screens/27-order-tracking.png" alt="Order tracking" width="160"> | <img src="docs/readme/screens/28-addresses.png" alt="Addresses" width="160"> | <img src="docs/readme/screens/29-new-address.png" alt="New address" width="160"> |

| Pick on map | Notifications | Help | Settings |
|---|---|---|---|
| <img src="docs/readme/screens/30-pick-on-map.png" alt="Pick on map" width="160"> | <img src="docs/readme/screens/31-notifications.png" alt="Notifications" width="160"> | <img src="docs/readme/screens/32-help.png" alt="Help" width="160"> | <img src="docs/readme/screens/33-settings.png" alt="Settings" width="160"> |

## One identity, four modes

Language and theme are independent, giving four complete modes:
**Arabic Night (RTL base)**, **Arabic Daylight**, **English Night** and
**English Daylight**. The identity is deep navy night, warm daylight, an
amber action colour and a gold basket — designed first in Figma with a full
design system (variables, components, states and developer handoff), then
implemented to match. Design tokens live in one place in the app
(`lib/core/theme/design_tokens.dart`), so the whole identity can be retuned
from a single file. See [`docs/DESIGN_SYSTEM.md`](docs/DESIGN_SYSTEM.md).

**Design file:** [Marketo — New Identity on Figma](https://www.figma.com/design/egyCGY4LbMhtjwpssqdX45/Marketo-%E2%80%94-New-Identity) — design system, every screen in four modes, wireframes, user journey, case study and the interactive full-cycle prototype.

**Local design file:** [design/Marketo-New-Identity.fig](design/Marketo-New-Identity.fig) — a downloadable copy of the same Figma file, kept in this repository.

Details I care about: back arrows are vector icons centred in their 48dp
targets, field icons sit at the end of the field (email and password values
are always LTR, even on Arabic screens), password rules appear only while
the password field is focused, links look like links, and every screen is
checked in all four modes with golden tests.

## Architecture

```mermaid
flowchart LR
    T[Taager<br/>supplier & fulfilment] --> O[Odoo<br/>catalog, prices, orders]
    O --> W[Cloudflare Worker<br/>holds the API key]
    W --> F[Flutter app<br/>customer storefront]
    F -->|POST /orders| W
    W -->|draft sale order| O
```

- **Taager** supplies the products, ships orders and collects cash on
  delivery. I set the selling price; profit is price minus Taager cost.
- **Odoo** is my store backend: catalog, categories, prices and sale orders.
- **Cloudflare Worker** is the only bridge the app talks to. It holds the
  Odoo API key server-side, so no credential ever ships inside the app.
  The app-facing API is just four endpoints: `GET /health`,
  `GET /categories`, `GET /products`, `POST /orders`.
- **Flutter** renders the storefront, keeps cart/favourites/account state
  locally, and submits COD orders through the Worker. An end-to-end order
  (sale order **S00017**) verified the full path from the app into Odoo.

Without an API URL the app falls back to a bundled catalog snapshot, so it
still opens with real products offline.

## Technologies

| Area | Choice |
|---|---|
| App | Flutter 3.50.3 · Dart 3.14.3 |
| State | `flutter_bloc` Cubits (catalog, cart, favourites, account, language, theme) |
| Navigation | `go_router` |
| Networking | `http` against the Worker API |
| Local storage | `shared_preferences` |
| Maps | `flutter_map` + OpenStreetMap |
| Backend | Odoo (eCommerce) behind a Cloudflare Worker |
| Design | Figma design system, four modes, WCAG-checked contrast |
| Fonts | Cairo (Arabic) · Inter (English and numbers) |

## Getting started

Requirements: Flutter stable (3.50.3 used here) and an Android emulator or
device — or Chrome for a quick look.

```bash
flutter pub get

# Live catalog and orders through the Worker:
flutter run --dart-define=API_BASE_URL=https://marketo-api.ahmed-reda-elmekawy.workers.dev

# Or simply run it — bundled catalog, works offline:
flutter run
```

Build an APK:

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://marketo-api.ahmed-reda-elmekawy.workers.dev
```

The Worker lives in [`worker/`](worker/) — see its README for deployment.
Its Odoo API key is a Worker secret, never committed.

## Project structure

```
lib/
  app/            app widget, providers, theme wiring
  core/
    config/       runtime configuration (API base URL)
    data/         bundled catalog and local data sources
    error/        failures and exceptions
    network/      transport contracts
    routing/      go_router configuration
    theme/        design tokens — the single source of truth
    widgets/      shared widgets
  features/
    splash/  onboarding/  auth/  account/
    catalog/  product/  cart/  checkout/  favourites/
  l10n/           Arabic and English strings
test/             unit, widget and four-mode golden tests
docs/             architecture and design-system documentation
worker/           Cloudflare Worker (app ⇄ Odoo bridge)
```

Features follow a presentation / domain / data split where it pays off, and
repositories hide whether data comes from the Worker or the bundled catalog.

## Tests

```bash
flutter analyze
flutter test
```

The suite covers Cubits, repositories, formatters, screen behaviour
(next / skip / back / persistence) and golden screenshots of key screens in
all four modes, so a design change that breaks a mode fails loudly.

## Roadmap

- Order-status synchronisation from Taager back into the app.
- Worker hardening: authentication and retry/backoff on Odoo rate limits.
- Push notifications for order updates and offers.

## Contact

- Email: [ahmed.reda.elmekawy@gmail.com](mailto:ahmed.reda.elmekawy@gmail.com)
- GitHub: [@Ahmed-Reda-Elmekawy](https://github.com/Ahmed-Reda-Elmekawy)
- Figma: [Marketo — New Identity](https://www.figma.com/design/egyCGY4LbMhtjwpssqdX45/Marketo-%E2%80%94-New-Identity)

---

<p align="center"><strong>Marketo</strong> — developed by Eng. Ahmed Reda El-Mekawy · Creativa Mansoura</p>
