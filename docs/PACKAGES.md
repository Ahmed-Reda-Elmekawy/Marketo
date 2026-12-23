# Packages

The target set the app owner installs. This is a reference list, not a pubspec
maintained here: package resolution happens on the machine that builds the app,
so the version column says what to expect, not what is already locked.

Every library the app adopts, why it earns its place, what we rejected instead,
and its licence. Free and open source only: no paid service, no trial that
expires, no closed-source dependency.

State management is **Cubit**, through `flutter_bloc`. That is settled, not a
preference under review: the whole app is built on Cubits with `equatable`
states and `bloc_test` coverage, and no other state library enters the
codebase.

## How the versions were checked

The version column is the latest release published on pub.dev on 2026-12-23,
read from the pub.dev API together with each package's declared SDK
constraint. That confirms the version exists and what it requires; it does not
prove it resolves on Ahmed's laptop, because we cannot read the SDK installed
there.

Two constraints matter:

- `flutter_bloc` 9.1.4 and `bloc_test` 10.0.2 declare `sdk: ^3.14.0`, which
  needs a Flutter release in the 3.50 line (the version CI runs).
- `go_router` 18.2.1 and `cached_network_image` 4.1.2 require
  `flutter >= 3.44.0`.

If the laptop SDK is older, the resolver will pick the newest version that fits
instead, so the ORDER asks for `flutter pub add` rather than a blind paste of
these numbers. When the resolved set is known, this table is updated to it.

## Adopted

| Area | Package | Version | Why it earns its place | Rejected alternative | Licence |
| --- | --- | --- | --- | --- | --- |
| State management | `flutter_bloc` | 9.1.4 | Cubit is the agreed pattern: one small state object per feature, no code generation, and the state is inspectable in a test without a widget tree | Riverpod (not adopted: the team settled on Cubit), `provider` (too thin for explicit state machines), GetX (hidden wiring, hard to test) | MIT |
| State equality | `equatable` | 3.0.0 | Value equality for Cubit states, so a state change is one `==` and tests assert on objects rather than fields | Hand-written `==`/`hashCode` in every state (noise, easy to get wrong) | MIT |
| State tests | `bloc_test` | 10.0.2 | `blocTest` states the expected sequence of states in one block, which is exactly how the Cubits are specified | Hand-rolled `expectLater` on `cubit.stream` (verbose, easy to leave a stream open) | MIT |
| Mocks | `mocktail` | 1.0.5 | Mocking with no generated files and no build step, so CI stays fast | `mockito` (needs `build_runner` and a generated file per test) | MIT |
| Networking | `dio` | 5.11.1 | Interceptors for the auth token and the error mapping, cancel tokens, timeouts and typed failures in one place | `http` (no interceptors, no cancellation), `chopper`/`retrofit` (code generation for a handful of endpoints) | MIT |
| Routing | `go_router` | 18.2.1 | Declarative routes, deep links and a shell route for the bottom navigation, maintained by the Flutter team | `Navigator` 1.0 (no deep links), `auto_route` (code generation) | BSD-3-Clause |
| Remote images | `cached_network_image` | 4.1.2 | Disk cache with a placeholder and an error widget, which is what the catalog grid needs with a thousand product photos | `Image.network` (no disk cache, refetches on every scroll), `flutter_cache_manager` alone (lower level, same work again) | MIT |
| Token storage | `flutter_secure_storage` | 11.2.0 | Keychain on iOS and Keystore-backed storage on Android for the session token, never in shared preferences | `shared_preferences` (plain text), encrypted Hive (we would own the key management) | BSD-3-Clause |
| Localisation and direction | `intl` + `flutter_localizations` | 0.20.3 + SDK | ARB files, plural and number formats, and automatic RTL from the locale, instead of a hand-written string map | Hand-written maps (no plural rules, no date or number formatting, no tooling) | BSD-3-Clause |
| Splash | `flutter_native_splash` | 2.4.8 | Generates the native splash for Android (including the Android 12+ API) and iOS from one file, using the assets already in `assets/splash` | Editing the platform launch files by hand (easy to break, duplicated per platform), `flutter_launcher_icons` (icons, not splash) | MIT |
| API models | `equatable` (same package) | 3.0.0 | Immutable models with value equality and hand-written `fromJson`, which is enough for the handful of shapes the API returns | `json_serializable` (a build step and generated files for six models), `freezed` (heavier, code generation for every model) | MIT |

`flutter_localizations` ships with the Flutter SDK, so it has no version of its
own and no separate licence: it is covered by the Flutter BSD-3-Clause licence.

## Not adopted

- Any paid or trial service: none is used, and nothing in the list needs an
  account.
- Code generation for models or routes: it would add a build step to CI for a
  small number of types.
- A second state library alongside Cubit: one pattern only.
