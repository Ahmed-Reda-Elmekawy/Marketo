// Marketo API worker: the only piece that talks to Odoo.
//
// Secrets (ODOO_URL, ODOO_API_KEY, ODOO_LOGIN, optional ODOO_DB) are Worker
// secrets set with `wrangler secret put`; nothing secret lives in this file
// or in wrangler.toml.
//
// Odoo transport: the worker tries the External JSON-2 API first
// (`POST /json/2/<model>/<method>` with a bearer key) and falls back to the
// legacy `/jsonrpc` endpoint when JSON-2 is not served by the instance.
//
// Catalogue: /products pages through the whole published catalogue (the
// database holds ~1000 products, so a single capped search is not enough),
// and every product's category is one of the ids /categories returns, so the
// category filter in the app always matches.

const CACHE_SECONDS = 300;
const PRODUCT_PAGE_SIZE = 200;
const MAX_PRODUCT_PAGES = 60;
const CATALOG_CACHE_KEY = 'https://marketo-cache.internal/catalog-v2';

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

function odooBase(env) {
  const base = String(env.ODOO_URL || '').replace(/\/$/, '');
  if (!base) {
    throw new Error('Worker is missing ODOO_URL');
  }
  if (!env.ODOO_API_KEY) {
    throw new Error('Worker is missing ODOO_API_KEY');
  }
  return base;
}

async function postJson(url, headers, body) {
  const response = await fetch(url, {
    method: 'POST',
    headers,
    body: JSON.stringify(body || {}),
  });
  const text = await response.text();
  let data = null;
  try {
    data = text ? JSON.parse(text) : null;
  } catch (error) {
    data = null;
  }
  return { ok: response.ok, status: response.status, data, text };
}

async function tryJson2(env, model, method, body) {
  const headers = {
    'Content-Type': 'application/json; charset=utf-8',
    Authorization: `bearer ${env.ODOO_API_KEY}`,
    'User-Agent': 'Marketo API worker',
  };
  if (env.ODOO_DB) {
    headers['X-Odoo-Database'] = env.ODOO_DB;
  }
  return postJson(`${odooBase(env)}/json/2/${model}/${method}`, headers, body);
}

let cachedUid = null;

async function legacyLogin(env) {
  if (cachedUid !== null) {
    return { ok: true, status: 200, data: { result: cachedUid }, text: '' };
  }
  const response = await postJson(`${odooBase(env)}/jsonrpc`, { 'Content-Type': 'application/json' }, {
    jsonrpc: '2.0',
    method: 'call',
    params: {
      service: 'common',
      method: 'login',
      args: [env.ODOO_DB, env.ODOO_LOGIN, env.ODOO_API_KEY],
    },
  });
  if (response.ok && response.data && typeof response.data.result === 'number') {
    cachedUid = response.data.result;
  }
  return response;
}

async function tryLegacy(env, model, method, args, kwargs) {
  const login = await legacyLogin(env);
  if (
    !login.ok ||
    !login.data ||
    login.data.error ||
    typeof login.data.result !== 'number'
  ) {
    throw new Error(`legacy login failed: ${login.text}`);
  }
  const uid = login.data.result;
  const response = await postJson(
    `${odooBase(env)}/jsonrpc`,
    { 'Content-Type': 'application/json' },
    {
      jsonrpc: '2.0',
      method: 'call',
      params: {
        service: 'object',
        method: 'execute_kw',
        args: [env.ODOO_DB, uid, env.ODOO_API_KEY, model, method, args, kwargs || {}],
      },
    },
  );
  if (!response.ok || !response.data || response.data.error) {
    throw new Error(`legacy ${model}.${method} failed: ${response.text}`);
  }
  return response.data.result;
}

function shouldFallBack(response) {
  if (response.ok) {
    return false;
  }
  const text = String(response.text || '').toLowerCase();
  if ([400, 401, 403, 404, 405, 501].includes(response.status)) {
    return true;
  }
  return text.includes('not found') || text.includes('route') || text.includes('method');
}

async function call(env, model, method, json2Body, args, kwargs) {
  const attempt = await tryJson2(env, model, method, json2Body);
  if (attempt.ok) {
    console.log(`[odoo] ${model}.${method} via json-2`);
    return attempt.data;
  }
  if (!shouldFallBack(attempt)) {
    throw new Error(`Odoo ${attempt.status}: ${attempt.text}`);
  }
  console.log(
    `[odoo] ${model}.${method} json-2 unavailable (${attempt.status}), falling back to /jsonrpc`,
  );
  return tryLegacy(env, model, method, args, kwargs);
}

function searchRead(env, model, domain, fields, limit, offset, order) {
  const options = { limit, offset: offset || 0 };
  if (order) {
    options.order = order;
  }
  return call(
    env,
    model,
    'search_read',
    { domain, fields, ...options },
    [domain],
    { fields, ...options },
  );
}

function readRecords(env, model, ids, fields) {
  return call(env, model, 'read', { ids, fields }, [ids], { fields });
}

function createRecord(env, model, vals) {
  return call(env, model, 'create', { vals }, [vals], {});
}

function imageUrl(env, templateId) {
  return `${odooBase(env)}/web/image/product.template/${templateId}/image_512`;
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

function pairLabel(value) {
  if (Array.isArray(value) && value.length > 1) {
    return String(value[1] || '').trim();
  }
  return '';
}

function nameKey(value) {
  return String(value || '')
    .trim()
    .replace(/\s+/g, ' ')
    .toLowerCase();
}

async function fetchAllProducts(env) {
  const domain = [
    ['is_published', '=', true],
    ['sale_ok', '=', true],
  ];
  const fields = [
    'id',
    'name',
    'list_price',
    'default_code',
    'public_categ_ids',
    'categ_id',
    'product_variant_id',
  ];
  const rows = [];
  let offset = 0;
  for (let page = 0; page < MAX_PRODUCT_PAGES; page += 1) {
    const batch = await searchRead(
      env,
      'product.template',
      domain,
      fields,
      PRODUCT_PAGE_SIZE,
      offset,
      'id asc',
    );
    if (!Array.isArray(batch) || batch.length === 0) {
      break;
    }
    rows.push(...batch);
    if (batch.length < PRODUCT_PAGE_SIZE) {
      break;
    }
    offset += PRODUCT_PAGE_SIZE;
  }
  return rows;
}

async function buildCatalog(env) {
  const [rows, publicCategories] = await Promise.all([
    fetchAllProducts(env),
    searchRead(env, 'product.public.category', [], ['id', 'name'], 200, 0, 'id asc'),
  ]);

  const publicByName = new Map();
  for (const category of publicCategories || []) {
    const key = nameKey(category.name);
    if (key && !publicByName.has(key)) {
      publicByName.set(key, category);
    }
  }

  const categories = new Map();
  for (const category of publicCategories || []) {
    categories.set(category.id, { id: category.id, name: category.name });
  }

  const products = rows.map((row) => {
    const ownId = firstId(row.categ_id);
    const ownName = pairLabel(row.categ_id);
    const publicMatch = ownName ? publicByName.get(nameKey(ownName)) : null;
    const publicId = firstId(row.public_categ_ids);
    const categoryId = publicMatch ? publicMatch.id : publicId || ownId;
    if (categoryId && !categories.has(categoryId)) {
      categories.set(categoryId, {
        id: categoryId,
        name: ownName || `Category ${categoryId}`,
      });
    }
    return {
      id: row.id,
      name: row.name,
      price: row.list_price,
      image_url: imageUrl(env, row.id),
      category: categoryId || null,
      sku: row.default_code || '',
    };
  });

  return {
    products,
    categories: [...categories.values()].sort((a, b) => a.id - b.id),
  };
}

async function catalog(env, ctx) {
  const cache = caches.default;
  const key = new Request(CATALOG_CACHE_KEY);
  const hit = await cache.match(key);
  if (hit) {
    return hit.json();
  }
  const data = await buildCatalog(env);
  const stored = new Response(JSON.stringify(data), {
    headers: {
      'Content-Type': 'application/json; charset=utf-8',
      'Cache-Control': `public, max-age=${CACHE_SECONDS}`,
    },
  });
  ctx.waitUntil(cache.put(key, stored));
  return data;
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

  const existing = await searchRead(
    env,
    'res.partner',
    [['phone', '=', customer.phone]],
    ['id'],
    1,
    0,
    'id asc',
  );
  let partnerId = existing.length > 0 ? existing[0].id : null;
  if (!partnerId) {
    partnerId = await createRecord(env, 'res.partner', {
      name: customer.name,
      phone: customer.phone,
      street: customer.address || '',
      city: customer.city || '',
      customer_rank: 1,
    });
  }

  const orderLines = [];
  for (const item of items) {
    const templates = await readRecords(env, 'product.template', [item.product_id], [
      'product_variant_id',
    ]);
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

  const orderId = await createRecord(env, 'sale.order', {
    partner_id: partnerId,
    order_line: orderLines,
  });
  const orders = await readRecords(env, 'sale.order', [orderId], ['name']);
  return {
    order_name: orders.length > 0 ? orders[0].name : `SO${orderId}`,
  };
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
        const data = await catalog(env, ctx);
        return cors(json(data.products));
      }
      if (url.pathname === '/categories' && request.method === 'GET') {
        const data = await catalog(env, ctx);
        return cors(json(data.categories));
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
      return cors(
        json(
          { error: String(error && error.message ? error.message : error) },
          502,
        ),
      );
    }
  },
};
