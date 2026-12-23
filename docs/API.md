# Marketo API contract

The app talks to one service: the Marketo API worker (`worker/`). The worker is
the only piece that reaches the database, so this document is the whole
contract between the app and the backend.

Every shape below is the shape the worker returns today, read from
`worker/src/index.js` on `main`. Anything not built yet is marked **Proposed**
and is not to be treated as available.

## What is live, and what is not

| Endpoint | Today, live | Proposed, not built |
| --- | --- | --- |
| `GET /health` | `{"ok": true}` | - |
| `GET /products` | one list capped at 200, no parameters | pagination, search, filter, sort, bilingual names |
| `GET /categories` | one list capped at 100, no parameters | the same set as products |
| `POST /orders` | creates a draft order, returns its reference | authentication, the delivery method, the cash-on-delivery flag |
| `GET /config` | not served | the cash-on-delivery flag the app reads |

Two markers are used throughout. **Today** is what the worker on `main` does now,
and the app may build against it. **Proposed** is written down but not built, and
no screen may depend on it.

## Base URL

The deployed worker URL, printed by `wrangler deploy`. The app receives it at
build time as `--dart-define=API_BASE_URL=...` and has no other backend address.

## Transport

- JSON over HTTPS, `Content-Type: application/json; charset=utf-8`.
- CORS is open (`Access-Control-Allow-Origin: *`, methods `GET, POST, OPTIONS`),
  so the same worker serves the web build, Android and iOS.
- The two GET reads carry `Cache-Control: public, max-age=300` and are cached
  for five minutes at the edge. `POST /orders` carries the same header today,
  which is a defect listed under Error codes.

## Authentication

**Today:** none. The worker answers any caller.

**Proposed:** a bearer token issued to the app and checked by the worker, sent as
`Authorization: Bearer <token>`. The token belongs in secure storage on the
device, never in the repository. Until this lands, no endpoint may be treated as
private.

## Endpoints

### GET /health

Liveness only.

```json
{ "ok": true }
```

### GET /products

Published, sellable products. The worker reads published products from the
database (`is_published` and `sale_ok` true), caps the answer at 200 rows and
maps each row to the app shape.

```json
[
  {
    "id": 12,
    "name": "Wireless Earbuds Pro",
    "price": 1299.0,
    "image_url": "https://<backend-host>/web/image/product.template/12/image_512",
    "category": 3,
    "sku": "SKU-1"
  }
]
```

| Field | Type | Notes |
| --- | --- | --- |
| `id` | integer | Product template id. Send it back as `product_id` when ordering. |
| `name` | string | Single display name as stored in the backend. |
| `price` | number | EGP, no currency symbol, no rounding applied by the worker. |
| `image_url` | string | Absolute URL to the 512 px image. |
| `category` | integer or null | Category id, or `null` when the product has none. |
| `sku` | string | Empty string when the product has no code. |

Notes:

- No pagination today: the answer is one capped list. **Proposed:** `?page=` and
  `?limit=` with a `total` field, so the app can page a catalogue larger than
  200 items.
- No search, filter or sort parameters today. **Proposed:** `?q=`, `?category=`,
  `?sort=` and `?min_price=`/`?max_price=`.
- No bilingual fields today: the worker sends one name. **Proposed:** `name_ar`
  and `name_en` once the backend carries both.

### GET /categories

```json
[{ "id": 3, "name": "Electronics" }]
```

| Field | Type | Notes |
| --- | --- | --- |
| `id` | integer | Category id, matching `category` on a product. |
| `name` | string | Display name as stored in the backend. |

Capped at 100 rows. Same bilingual note as products.

### POST /orders

Creates the customer when the phone is unknown, then one order with one line per
item, and returns the order reference.

Request:

```json
{
  "customer": {
    "name": "Ahmed",
    "phone": "01000000000",
    "address": "12 El Gomhoria St",
    "city": "Mansoura"
  },
  "items": [{ "product_id": 12, "qty": 2 }],
  "payment_method": "cod"
}
```

| Field | Type | Required | Notes |
| --- | --- | --- | --- |
| `customer.name` | string | yes | Customer name. |
| `customer.phone` | string | yes | Used to find an existing customer first. |
| `customer.address` | string | no | Street address. |
| `customer.city` | string | no | City. |
| `items` | array | yes | At least one line. |
| `items[].product_id` | integer | yes | The `id` from `GET /products`. |
| `items[].qty` | integer | yes | Quantity, defaulted to 1 by the worker if missing. |
| `payment_method` | string | no | Sent today and stored nowhere yet: orders are created as drafts. `cod` is the only value the worker takes, and the app sends it only while the cash-on-delivery flag is on. |

Response `201`:

```json
{ "order_name": "S00042" }
```

`order_name` is the reference the app shows on the success screen. It is not
invented by the app.

### GET /config — proposed

Not built. The worker does not serve this path today, so no screen may read it yet.

```json
{ "cash_on_delivery": true }
```

| Field | Type | Notes |
| --- | --- | --- |
| `cash_on_delivery` | boolean | Whether the store offers cash on delivery right now. |

The app does not hardcode a payment method. It reads this flag and hides the
cash-on-delivery option when the value is `false`, so the store can stop offering
it without an app rebuild.

Default while the field is absent: `true`, because the store offers cash on
delivery today and checkout has to work before the worker serves this path. That
default belongs to the transition only. Once the worker answers the field, the
worker's value decides and the app keeps no local copy of it.

## Error codes

What the worker returns today, and the one sentence the shopper sees for each.
The app never renders the raw body: it maps the failure to a single message.

| Status | Body today | When | Shopper sees (EN) | Shopper sees (AR) |
| --- | --- | --- | --- | --- |
| 400 | `{"error":"customer.name and customer.phone are required"}` | Order without a name or phone | "Something went wrong. Please try again." | "حصلت مشكلة. جرب تاني." |
| 400 | `{"error":"items is required"}` | Order with no lines | "Something went wrong. Please try again." | "حصلت مشكلة. جرب تاني." |
| 404 | `{"error":"Not found"}` | Unknown path | "Something went wrong. Please try again." | "حصلت مشكلة. جرب تاني." |
| 502 | `{"error":"<upstream detail>"}` | Backend unreachable, refused or answered with an error | "The store is busy right now. Please try again in a moment." | "المتجر مشغول دلوقتي. جرب تاني بعد لحظة." |
| - | client exception, no response | No connection, timeout | "We can't reach the store right now. Check your connection and try again." | "مش قادرين نوصل للمتجر دلوقتي. اتأكد من الإنترنت وجرب تاني." |

Coupon states are local to the app for now and use their own messages: invalid
code, expired code and already-used code each have one short sentence in both
languages.

**Defects to fix, all proposed and none of them live behaviour to build on:**

1. The 502 body today carries upstream detail, which can name models and fields.
   It must become a fixed code (`{"error":"unavailable"}`) with the detail kept in
   the worker log only. Until that lands, the app must never display a 502 body.
2. A malformed or missing JSON body on `POST /orders` answers 502, because the
   body is parsed inside the same `try` as the backend call. It must answer 400
   with a fixed code, so a bad request never reads as a backend failure.
3. `POST /orders` answers with `Cache-Control: public, max-age=300`, the same as a
   read. A created order must not be cacheable: the header belongs on the two GET
   reads only.

## Pagination, caching and limits

| Item | Today | Proposed |
| --- | --- | --- |
| Products | One list capped at 200 | `page` and `limit` with a `total` |
| Categories | One list capped at 100 | Same |
| Cache | 5 minutes on reads at the edge | ETag or `If-None-Match` |
| Rate limiting | None | Per-IP limit on `POST /orders` |
