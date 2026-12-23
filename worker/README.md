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

- The Odoo key is an External JSON-2 API key (Odoo Preferences → Account
  Security → New API Key). Rotate it at least every three months.
- The external API needs a Custom Odoo plan; the free one-app plan does not
  expose it.
