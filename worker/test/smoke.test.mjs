import assert from 'node:assert/strict';
import test from 'node:test';

import worker from '../src/index.js';

const env = {
  ODOO_URL: 'https://odoo.test',
  ODOO_DB: 'marketo',
  ODOO_LOGIN: 'demo@example.com',
  ODOO_API_KEY: 'test-key',
};
const ctx = { waitUntil: () => {} };

function installFetch(handler) {
  globalThis.fetch = handler;
  globalThis.caches = {
    default: { match: async () => undefined, put: async () => {} },
  };
}

function jsonrpc(result) {
  return new Response(JSON.stringify({ jsonrpc: '2.0', result }), {
    status: 200,
  });
}

test('products fall back to legacy jsonrpc and map the payload', async () => {
  const calls = [];
  installFetch(async (url, init) => {
    const target = String(url);
    calls.push(target);
    const body = init && init.body ? JSON.parse(init.body) : null;
    if (target.includes('/json/2/')) {
      return new Response('{"message":"not found"}', { status: 404 });
    }
    const params = body.params;
    if (params.service === 'common') {
      return jsonrpc(7);
    }
    const model = params.args[3];
    const context = (params.args[6] && params.args[6].context) || {};
    if (model === 'product.public.category') {
      const name = context.lang === 'en_US' ? 'Electronics' : 'إلكترونيات';
      return jsonrpc([{ id: 3, name }]);
    }
    assert.equal(model, 'product.template');
    return jsonrpc([
      {
        id: 12,
        name: 'Wireless Earbuds Pro',
        list_price: 1299,
        default_code: 'SKU-1',
        public_categ_ids: [3],
        categ_id: [1, 'All'],
        product_variant_id: [99, 'Earbuds'],
      },
    ]);
  });

  const response = await worker.fetch(
    new Request('https://api.test/products'),
    env,
    ctx,
  );

  assert.equal(response.status, 200);
  const products = await response.json();
  assert.equal(products.length, 1);
  assert.equal(products[0].id, 12);
  assert.equal(products[0].price, 1299);
  assert.equal(products[0].category, 3);
  assert.equal(products[0].sku, 'SKU-1');
  assert.match(products[0].image_url, /web\/image\/product\.template\/12/);
  assert.ok(calls.some((url) => url.includes('/json/2/product.template/search_read')));
  assert.ok(calls.some((url) => url.endsWith('/jsonrpc')));

  const categories = await (
    await worker.fetch(new Request('https://api.test/categories'), env, ctx)
  ).json();
  assert.equal(categories.length, 1);
  assert.equal(categories[0].id, 3);
  assert.equal(categories[0].name_ar, 'إلكترونيات');
  assert.equal(categories[0].name_en, 'Electronics');
});

test('orders create the partner, the variant line and the sale order', async () => {
  installFetch(async (url, init) => {
    const target = String(url);
    const body = init && init.body ? JSON.parse(init.body) : null;
    if (target.includes('/json/2/')) {
      return new Response('{"message":"Invalid apikey"}', { status: 401 });
    }
    const params = body.params;
    if (params.service === 'common') {
      return jsonrpc(7);
    }
    const model = params.args[3];
    const method = params.args[4];
    if (model === 'res.partner' && method === 'search_read') {
      return jsonrpc([]);
    }
    if (model === 'res.partner' && method === 'create') {
      return jsonrpc(55);
    }
    if (model === 'product.template' && method === 'read') {
      return jsonrpc([{ id: 12, product_variant_id: [99, 'Earbuds'] }]);
    }
    if (model === 'sale.order' && method === 'create') {
      return jsonrpc(321);
    }
    if (model === 'sale.order' && method === 'read') {
      return jsonrpc([{ id: 321, name: 'S00042' }]);
    }
    return jsonrpc(null);
  });

  const response = await worker.fetch(
    new Request('https://api.test/orders', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        customer: {
          name: 'Ahmed',
          phone: '01000000000',
          address: '12 El Gomhoria',
          city: 'Mansoura',
        },
        items: [{ product_id: 12, qty: 2 }],
        payment_method: 'cod',
      }),
    }),
    env,
    ctx,
  );

  assert.equal(response.status, 201);
  const payload = await response.json();
  assert.equal(payload.order_name, 'S00042');
});
