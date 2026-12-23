// Marketo API worker: the only piece that talks to Odoo.
//
// Secrets (ODOO_URL, ODOO_API_KEY, optional ODOO_DB) are Worker secrets set
// with `wrangler secret put`; nothing secret lives in this file or in
// wrangler.toml.

const CACHE_SECONDS = 300;

function cors(response) {
  const headers = new Headers(response.headers);
  headers.set('Access-Control-Allow-Origin', '*');
  headers.set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
  headers.set('Access-Control-Allow-Headers', 'Content-Type');
  return new Response(response.body, { status: response.status, headers });
}

function json(data, status = 200, extraHeaders = {}) {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      'Content-Type': 'application/json; charset=utf-8',
      'Cache-Control': `public, max-age=${CACHE_SECONDS}`,
      ...extraHeaders,
    },
  });
}

async function odoo(env, model, method, body) {
  const base = String(env.ODOO_URL || '').replace(/\/$/, '');
  if (!base || !env.ODOO_API_KEY) {
    throw new Error('Worker is missing ODOO_URL or ODOO_API_KEY');
  }
  const headers = {
    'Content-Type': 'application/json; charset=utf-8',
    Authorization: `bearer ${env.ODOO_API_KEY}`,
    'User-Agent': 'Marketo API worker',
  };
  if (env.ODOO_DB) {
    headers['X-Odoo-Database'] = env.ODOO_DB;
  }
  const response = await fetch(`${base}/json/2/${model}/${method}`, {
    method: 'POST',
    headers,
    body: JSON.stringify(body || {}),
  });
  if (!response.ok) {
    const text = await response.text();
    throw new Error(`Odoo ${response.status}: ${text}`);
  }
  return response.json();
}

function imageUrl(env, templateId) {
  const base = String(env.ODOO_URL || '').replace(/\/$/, '');
  return `${base}/web/image/product.template/${templateId}/image_512`;
}

function firstId(value) {
  if (Array.isArray(value) && value.length > 0) {
    const first = value[0];
    if (Array.isArray(first)) {
      return first[0] ?? null;
    }
    return first ?? null;
  }
  return null;
}

async function getProducts(env) {
  const rows = await odoo(env, 'product.template', 'search_read', {
    domain: [
      ['is_published', '=', true],
      ['sale_ok', '=', true],
    ],
    fields: [
      'id',
      'name',
      'list_price',
      'default_code',
      'public_categ_ids',
      'categ_id',
      'product_variant_id',
    ],
    limit: 200,
  });
  return rows.map((row) => ({
    id: row.id,
    name: row.name,
    price: row.list_price,
    image_url: imageUrl(env, row.id),
    category: firstId(row.public_categ_ids) ?? firstId(row.categ_id),
    sku: row.default_code || '',
  }));
}

async function getCategories(env) {
  const rows = await odoo(env, 'product.public.category', 'search_read', {
    domain: [],
    fields: ['id', 'name'],
    limit: 100,
  });
  return rows.map((row) => ({ id: row.id, name: row.name }));
}

async function createOrder(env, payload) {
  const customer = payload.customer || {};
  const items = Array.isArray(payload.items) ? payload.items : [];
  if (!customer.name || !customer.phone) {
    return { error: 'customer.name and customer.phone are required' };
  }
  if (items.length === 0) {
    return { error: 'items is required' };
  }

  const existing = await odoo(env, 'res.partner', 'search_read', {
    domain: [['phone', '=', customer.phone]],
    fields: ['id'],
    limit: 1,
  });
  let partnerId = existing.length > 0 ? existing[0].id : null;
  if (!partnerId) {
    partnerId = await odoo(env, 'res.partner', 'create', {
      vals: {
        name: customer.name,
        phone: customer.phone,
        street: customer.address || '',
        city: customer.city || '',
        customer_rank: 1,
      },
    });
  }

  const orderLines = [];
  for (const item of items) {
    const templates = await odoo(env, 'product.template', 'read', {
      ids: [item.product_id],
      fields: ['product_variant_id'],
    });
    const variantId =
      templates.length > 0 ? firstId(templates[0].product_variant_id) : null;
    orderLines.push([
      0,
      0,
      {
        product_id: variantId || item.product_id,
        product_uom_qty: item.qty || 1,
      },
    ]);
  }

  const orderId = await odoo(env, 'sale.order', 'create', {
    vals: {
      partner_id: partnerId,
      order_line: orderLines,
    },
  });
  const orders = await odoo(env, 'sale.order', 'read', {
    ids: [orderId],
    fields: ['name'],
  });
  return {
    order_name: orders.length > 0 ? orders[0].name : `SO${orderId}`,
  };
}

async function cached(request, ctx, loader) {
  const cache = caches.default;
  const hit = await cache.match(request);
  if (hit) {
    return hit;
  }
  const response = json(await loader());
  ctx.waitUntil(cache.put(request, response.clone()));
  return response;
}

export default {
  async fetch(request, env, ctx) {
    const url = new URL(request.url);

    if (request.method === 'OPTIONS') {
      return cors(new Response(null, { status: 204 }));
    }

    try {
      if (url.pathname === '/health') {
        return cors(json({ ok: true }));
      }
      if (url.pathname === '/products' && request.method === 'GET') {
        return cors(await cached(request, ctx, () => getProducts(env)));
      }
      if (url.pathname === '/categories' && request.method === 'GET') {
        return cors(await cached(request, ctx, () => getCategories(env)));
      }
      if (url.pathname === '/orders' && request.method === 'POST') {
        const payload = await request.json();
        const result = await createOrder(env, payload);
        if (result.error) {
          return cors(json(result, 400));
        }
        return cors(json(result, 201));
      }
      return cors(json({ error: 'Not found' }, 404));
    } catch (error) {
      return cors(json({ error: String(error && error.message ? error.message : error) }, 502));
    }
  },
};
