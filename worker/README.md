# Marketo API worker

Small Cloudflare Worker between the Flutter app and Odoo. The app never holds
an Odoo key: the key lives here as a Worker secret.

## Endpoints

| Method | Path          | Returns |
| ------ | ------------- | ------- |
| GET    | `/products`   | `[{id, name, price, image_url, category, sku}]` for published products |
| GET    | `/categories` | `[{id, name}]` from `product.public.category` |
| POST   | `/orders`     | `{order_name}` after creating the partner and the sales order |
| GET    | `/health`     | `{ok: true}` |

`POST /orders` takes:

```json
{
  "customer": {"name": "Ahmed", "phone": "01000000000", "address": "12 El Gomhoria St", "city": "Mansoura"},
  "items": [{"product_id": 12, "qty": 2}],
  "payment_method": "cod"
}
```

Reads are cached for 5 minutes with the Cache API. CORS is open so the Flutter
app (web, Android, iOS) can call it directly.

## Odoo transport

The worker tries Odoo's External JSON-2 API first
(`POST /json/2/<model>/<method>` with `Authorization: bearer <key>`). If the
instance does not serve that route, it falls back automatically to the legacy
`POST /jsonrpc` endpoint: `common.login` with `[db, login, api_key]` to get the
uid, then `object.execute_kw`. Each call logs which transport answered.

The app never sees the difference, and both transports work in practice on the
One App Free plan, even though Odoo's documentation lists the external API for
Custom plans only. The legacy path needs `ODOO_LOGIN` (the user the key belongs
to) as an extra secret:

```bash
npx wrangler secret put ODOO_LOGIN
```

Orders are created as draft sales orders; mapping `payment_method` to an Odoo
payment field is a later decision.

## Deploy

```bash
cd worker
npm install
npx wrangler login
npx wrangler secret put ODOO_API_KEY     # paste the Odoo API key when asked
npx wrangler deploy
```

`ODOO_URL` and `ODOO_DB` are plain variables in `wrangler.toml`. If you prefer
keeping them out of the file, set them as secrets too:

```bash
npx wrangler secret put ODOO_URL
npx wrangler secret put ODOO_DB
```

After deploying, copy the printed `https://marketo-api.<subdomain>.workers.dev`
URL and pass it to the app as `API_BASE_URL`.

## Notes

- The Odoo key is an API key (Odoo Preferences → Account Security → New API
  Key). Rotate it at least every three months.
- JSON-2 is tried first; the legacy JSON-RPC path is the fallback and needs
  `ODOO_LOGIN`.
