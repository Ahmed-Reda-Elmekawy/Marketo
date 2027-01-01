// Marketo API worker: the only piece that talks to Odoo.
//
// Secrets (ODOO_URL, ODOO_API_KEY, ODOO_LOGIN, optional ODOO_DB) are Worker
// secrets set with `wrangler secret put`; nothing secret lives in this file
// or in wrangler.toml.
//
// Odoo transport: the worker tries the External JSON-2 API first
// (`POST /json/2/<model>/<method>` with a bearer key) and falls back to the
// legacy `/jsonrpc` endpoint (common.login + object.execute_kw) when JSON-2
// is not served by the instance. The app never sees the difference.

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

/**
 * Calls one ORM method. `json2Body`, `args` and `kwargs` describe the same
 * call for the two transports.
 */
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

function searchRead(env, model, domain, fields, limit) {
  return call(
    env,
    model,
    'search_read',
    { domain, fields, limit },
    [domain],
    { fields, limit },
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

function extraImageUrl(env, imageId) {
  return `${odooBase(env)}/web/image/product.image/${imageId}/image_512`;
}

/// Variant groups per template, only for products that really have
/// attribute lines in Odoo (size, colour, ...). Products without
/// variants get no entry, so the app hides the selector for them.
async function getVariantGroups(env, rows) {
  const lineIds = rows.flatMap((row) =>
    Array.isArray(row.attribute_line_ids) ? row.attribute_line_ids : [],
  );
  if (lineIds.length === 0) {
    return new Map();
  }
  const lines = await readRecords(env, 'product.template.attribute.line', lineIds, [
    'id',
    'product_tmpl_id',
    'attribute_id',
    'value_ids',
  ]);
  const valueIds = lines.flatMap((line) =>
    Array.isArray(line.value_ids) ? line.value_ids : [],
  );
  const values = valueIds.length
    ? await readRecords(env, 'product.attribute.value', valueIds, ['id', 'name'])
    : [];
  const valueName = new Map(values.map((value) => [value.id, value.name]));
  const groups = new Map();
  for (const line of lines) {
    const templateId = firstId(line.product_tmpl_id);
    const name = Array.isArray(line.attribute_id) ? line.attribute_id[1] : '';
    const options = (line.value_ids || [])
      .map((id) => valueName.get(id))
      .filter(Boolean);
    if (!templateId || !name || options.length === 0) {
      continue;
    }
    if (!groups.has(templateId)) {
      groups.set(templateId, []);
    }
    groups.get(templateId).push({ name, values: options });
  }
  return groups;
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
  const rows = await searchRead(
    env,
    'product.template',
    [
      ['is_published', '=', true],
      ['sale_ok', '=', true],
    ],
    [
      'id',
      'name',
      'list_price',
      'default_code',
      'public_categ_ids',
      'categ_id',
      'product_variant_id',
      'product_template_image_ids',
      'attribute_line_ids',
    ],
    200,
  );
  const variantGroups = await getVariantGroups(env, rows);
  return rows.map((row) => ({
    id: row.id,
    name: row.name,
    price: row.list_price,
    image_url: imageUrl(env, row.id),
    image_urls: (row.product_template_image_ids || []).map((imageId) =>
      extraImageUrl(env, imageId),
    ),
    variants: variantGroups.get(row.id) || [],
    category: firstId(row.public_categ_ids) ?? firstId(row.categ_id),
    sku: row.default_code || '',
  }));
}

async function getCategories(env) {
  const rows = await searchRead(
    env,
    'product.public.category',
    [],
    ['id', 'name'],
    100,
  );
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

  const existing = await searchRead(
    env,
    'res.partner',
    [['phone', '=', customer.phone]],
    ['id'],
    1,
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
      return cors(
        json(
          { error: String(error && error.message ? error.message : error) },
          502,
        ),
      );
    }
  },
};
