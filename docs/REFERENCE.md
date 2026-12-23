# Reference branches

Two branches hold code written before the rule that one agent owns the
application code. They are kept as reference only: read them, copy from them,
do not merge them.

| Branch | What it holds | Head when this note was written |
| --- | --- | --- |
| `core/theme-tokens` | Token layer built from the design documents: colour roles, spacing, radii, shadows, Cairo text scale, and a light theme built from the tokens only, plus its tests | `119e1d2` |
| `core/data-layer` | API models for product, category, cart line, address and order with parsing and value equality, and tests over recorded payloads | `21ef1cf` |

Neither branch is merged, and nothing builds on them. The app owner writes the
real implementation on `feat/app-core` with the toolchain on his machine, which
is also where the analyzer and the tests actually run.

What is worth reading there: the shape of the token API (one colour set plus a
brightness, so the dark palette from `docs/design/DARK_TOKENS.md` drops in as
values only) and the recorded payloads used in the model tests, which are the
same shapes documented in `docs/API.md`.
