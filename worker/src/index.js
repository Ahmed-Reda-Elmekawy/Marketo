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
const CATALOG_CACHE_KEY = 'https://marketo-cache.internal/catalog-v6';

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

function searchRead(env, model, domain, fields, limit, offset, order, context) {
  const options = { limit, offset: offset || 0 };
  if (order) {
    options.order = order;
  }
  if (context) {
    options.context = context;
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

const LANG_AR = 'ar_001';
const LANG_EN = 'en_US';
const LIST_FIELDS = [
  'id',
  'name',
  'list_price',
  'compare_list_price',
  'description_sale',
  'default_code',
  'public_categ_ids',
  'categ_id',
];
const LIST_OPTIONAL_FIELDS = ['product_tag_ids', 'website_ribbon_id'];
const DETAIL_FIELDS = [
  'id',
  'name',
  'list_price',
  'compare_list_price',
  'default_code',
  'public_categ_ids',
  'categ_id',
  'description_sale',
  'website_description',
  'product_template_image_ids',
  'attribute_line_ids',
  'product_tag_ids',
  'website_ribbon_id',
];
const DETAIL_REQUIRED_FIELDS = [
  'id',
  'name',
  'list_price',
  'default_code',
  'public_categ_ids',
  'categ_id',
  'description_sale',
];

const DELIVERY_TEMPLATE_ID = 1; // "Standard delivery" (Delivery_007, service, 25 EGP)
const DELIVERY_PRICE = 25;

const PRODUCT_DOMAIN = [
  ['is_published', '=', true],
  ['sale_ok', '=', true],
];

async function fetchAll(env, model, domain, fields, lang) {
  const rows = [];
  let offset = 0;
  for (let page = 0; page < MAX_PRODUCT_PAGES; page += 1) {
    const batch = await searchRead(
      env,
      model,
      domain,
      fields,
      PRODUCT_PAGE_SIZE,
      offset,
      'id asc',
      lang ? { lang } : undefined,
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

async function fetchProducts(env, fields, lang) {
  try {
    return await fetchAll(env, 'product.template', PRODUCT_DOMAIN, fields, lang);
  } catch (error) {
    const optional = fields.filter((field) => !LIST_FIELDS.includes(field) && !DETAIL_REQUIRED_FIELDS.includes(field));
    if (optional.length === 0) {
      throw error;
    }
    console.log(`[catalog] retrying without optional fields: ${optional.join(', ')}`);
    const reduced = fields.filter((field) => !optional.includes(field));
    return fetchAll(env, 'product.template', PRODUCT_DOMAIN, reduced, lang);
  }
}

function tagNames(ids, tagsById) {
  if (!Array.isArray(ids)) {
    return [];
  }
  return ids
    .map((id) => tagsById.get(id))
    .filter((name) => typeof name === 'string' && name.length > 0);
}

function ribbonName(value) {
  if (Array.isArray(value) && value.length > 1) {
    const name = String(value[1] || '').trim();
    return name || null;
  }
  return null;
}

/**
 * The catalogue list: one light row per product, with both language names.
 * Detail (descriptions, all images, sizes, colours) lives in /product.
 */
async function buildCatalog(env) {
  const [rows, englishNames, publicCategories, publicCategoriesEn] = await Promise.all([
    fetchProducts(env, [...LIST_FIELDS, ...LIST_OPTIONAL_FIELDS], LANG_AR),
    fetchProducts(env, ['id', 'name', 'description_sale'], LANG_EN),
    searchRead(env, 'product.public.category', [], ['id', 'name'], 200, 0, 'id asc', {
      lang: LANG_AR,
    }),
    searchRead(env, 'product.public.category', [], ['id', 'name'], 200, 0, 'id asc', {
      lang: LANG_EN,
    }),
  ]);

  const englishById = new Map((englishNames || []).map((row) => [row.id, row]));
  const categoryEnById = new Map(
    (publicCategoriesEn || []).map((row) => [row.id, String(row.name || '').trim()]),
  );
  const categoryLabel = (id, arName) => {
    const nameAr = String(arName || '').trim();
    return {
      id,
      name: nameAr,
      name_ar: nameAr,
      name_en: categoryEnById.get(id) || nameAr,
    };
  };

  const tagIds = new Set();
  for (const row of rows) {
    for (const id of row.product_tag_ids || []) {
      tagIds.add(id);
    }
  }
  const tagsById = new Map();
  if (tagIds.size > 0) {
    const tags = await searchRead(
      env,
      'product.tag',
      [['id', 'in', [...tagIds]]],
      ['id', 'name'],
      tagIds.size,
      0,
      'id asc',
      { lang: LANG_AR },
    );
    for (const tag of tags || []) {
      tagsById.set(tag.id, tag.name);
    }
  }

  const publicByName = new Map();
  for (const category of publicCategories || []) {
    const key = nameKey(category.name);
    if (key && !publicByName.has(key)) {
      publicByName.set(key, category);
    }
  }

  const categories = new Map();
  for (const category of publicCategories || []) {
    categories.set(category.id, categoryLabel(category.id, category.name));
  }

  const products = rows.map((row) => {
    const ownId = firstId(row.categ_id);
    const ownName = pairLabel(row.categ_id);
    const publicMatch = ownName ? publicByName.get(nameKey(ownName)) : null;
    const publicId = firstId(row.public_categ_ids);
    const categoryId = publicMatch ? publicMatch.id : publicId || ownId;
    if (categoryId && !categories.has(categoryId)) {
      categories.set(categoryId, categoryLabel(categoryId, ownName || `Category ${categoryId}`));
    }
    const nameAr = String(row.name || '').trim();
    const english = englishById.get(row.id) || {};
    const nameEn = String(english.name || '').trim() || nameAr;
    const shortAr = String(row.description_sale || '').trim();
    const shortEn = String(english.description_sale || '').trim() || shortAr;
    return {
      id: row.id,
      name: nameAr,
      name_ar: nameAr,
      name_en: nameEn,
      description_short_ar: shortAr,
      description_short_en: shortEn,
      price: row.list_price,
      compare_price: Number(row.compare_list_price || 0) || null,
      image_url: imageUrl(env, row.id),
      category: categoryId || null,
      sku: row.default_code || '',
      ribbon: ribbonName(row.website_ribbon_id),
      tags: tagNames(row.product_tag_ids, tagsById),
    };
  });

  return {
    products,
    categories: [...categories.values()].sort((a, b) => a.id - b.id),
  };
}

async function readProduct(env, id, lang, fields) {
  return call(
    env,
    'product.template',
    'read',
    { ids: [id], fields, context: { lang } },
    [[id]],
    { fields, context: { lang } },
  );
}

/** One product with everything the product screen needs, in both languages. */
async function getProductDetail(env, id) {
  let records;
  let fields = DETAIL_FIELDS;
  try {
    records = await readProduct(env, id, LANG_AR, fields);
  } catch (error) {
    console.log(`[product] retrying without optional fields: ${error && error.message}`);
    fields = DETAIL_REQUIRED_FIELDS;
    records = await readProduct(env, id, LANG_AR, fields);
  }
  if (!Array.isArray(records) || records.length === 0) {
    return null;
  }
  const ar = records[0];
  let en = ar;
  try {
    const english = await readProduct(env, id, LANG_EN, fields);
    if (Array.isArray(english) && english.length > 0) {
      en = english[0];
    }
  } catch (error) {
    console.log(`[product] english read failed: ${error && error.message}`);
  }

  const images = [`${odooBase(env)}/web/image/product.template/${id}/image_1920`];
  const extraIds = ar.product_template_image_ids;
  if (Array.isArray(extraIds) && extraIds.length > 0) {
    const extra = await searchRead(
      env,
      'product.image',
      [['id', 'in', extraIds]],
      ['id'],
      extraIds.length,
      0,
      'id asc',
    );
    for (const image of extra || []) {
      images.push(`${odooBase(env)}/web/image/product.image/${image.id}/image_1024`);
    }
  }

  const sizes = [];
  const colors = [];
  const attributes = [];
  const lineIds = ar.attribute_line_ids;
  if (Array.isArray(lineIds) && lineIds.length > 0) {
    const lines = await searchRead(
      env,
      'product.template.attribute.line',
      [['id', 'in', lineIds]],
      ['attribute_id', 'value_ids'],
      lineIds.length,
      0,
      'id asc',
      { lang: LANG_AR },
    );
    const valueIds = [];
    for (const line of lines || []) {
      for (const valueId of line.value_ids || []) {
        valueIds.push(valueId);
      }
    }
    const valuesById = new Map();
    if (valueIds.length > 0) {
      const values = await searchRead(
        env,
        'product.attribute.value',
        [['id', 'in', valueIds]],
        ['id', 'name'],
        valueIds.length,
        0,
        'id asc',
        { lang: LANG_AR },
      );
      for (const value of values || []) {
        valuesById.set(value.id, value.name);
      }
    }
    for (const line of lines || []) {
      const attributeName = pairLabel(line.attribute_id);
      const values = (line.value_ids || [])
        .map((valueId) => valuesById.get(valueId))
        .filter(Boolean);
      if (values.length === 0) {
        continue;
      }
      attributes.push({ name: attributeName, values });
      const key = nameKey(attributeName);
      if (key.includes('size') || key.includes('مقاس')) {
        sizes.push(...values);
      } else if (key.includes('color') || key.includes('colour') || key.includes('لون')) {
        colors.push(...values);
      }
    }
  }

  let tags = [];
  if (Array.isArray(ar.product_tag_ids) && ar.product_tag_ids.length > 0) {
    const tagRows = await searchRead(
      env,
      'product.tag',
      [['id', 'in', ar.product_tag_ids]],
      ['id', 'name'],
      ar.product_tag_ids.length,
      0,
      'id asc',
      { lang: LANG_AR },
    );
    tags = (tagRows || []).map((tag) => tag.name);
  }

  const publicCategories = await searchRead(
    env,
    'product.public.category',
    [],
    ['id', 'name'],
    200,
    0,
    'id asc',
    { lang: LANG_AR },
  );
  const publicByName = new Map();
  for (const category of publicCategories || []) {
    const key = nameKey(category.name);
    if (key && !publicByName.has(key)) {
      publicByName.set(key, category);
    }
  }
  const ownName = pairLabel(ar.categ_id);
  const matched = ownName ? publicByName.get(nameKey(ownName)) : null;
  const categoryId = matched
    ? matched.id
    : firstId(ar.public_categ_ids) || firstId(ar.categ_id) || null;

  const nameAr = String(ar.name || '').trim();
  const nameEn = String(en.name || '').trim() || nameAr;

  return {
    id: ar.id,
    name: nameAr,
    name_ar: nameAr,
    name_en: nameEn,
    price: ar.list_price,
    compare_price: Number(ar.compare_list_price || 0) || null,
    sku: ar.default_code || '',
    image_url: images[0],
    images,
    category: categoryId,
    categories: matched ? [{ id: matched.id, name: matched.name }] : [],
    ribbon: ribbonName(ar.website_ribbon_id),
    tags,
    description_short_ar: String(ar.description_sale || '').trim(),
    description_short_en: String(en.description_sale || '').trim(),
    description_long_ar: String(ar.website_description || '').trim(),
    description_long_en: String(en.website_description || '').trim(),
    sizes,
    colors,
    attributes,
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

/** One sales order with its lines, read back from Odoo by name. */
async function getOrder(env, name) {
  const orders = await searchRead(
    env,
    'sale.order',
    [['name', '=', name]],
    ['id', 'name', 'state', 'date_order', 'partner_id', 'amount_untaxed', 'amount_tax', 'amount_total', 'currency_id', 'order_line'],
    1,
    0,
    'id desc',
  );
  if (!Array.isArray(orders) || orders.length === 0) {
    return null;
  }
  const order = orders[0];
  const lines = await searchRead(
    env,
    'sale.order.line',
    [['order_id', '=', order.id]],
    ['id', 'product_id', 'name', 'product_uom_qty', 'price_unit', 'price_subtotal'],
    order.order_line ? order.order_line.length : 100,
    0,
    'id asc',
  );
  return {
    id: order.id,
    name: order.name,
    state: order.state,
    date_order: order.date_order,
    partner: pairLabel(order.partner_id),
    partner_id: firstId(order.partner_id),
    currency: pairLabel(order.currency_id),
    amount_untaxed: order.amount_untaxed,
    amount_tax: order.amount_tax,
    amount_total: order.amount_total,
    lines: (lines || []).map((line) => ({
      product: pairLabel(line.product_id),
      product_id: firstId(line.product_id),
      description: line.name,
      qty: line.product_uom_qty,
      price_unit: line.price_unit,
      subtotal: line.price_subtotal,
    })),
  };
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
  let subtotal = 0;
  for (const item of items) {
    const templates = await readRecords(env, 'product.template', [item.product_id], [
      'product_variant_id',
    ]);
    const variantId =
      templates.length > 0 ? firstId(templates[0].product_variant_id) : null;
    const line = {
      product_id: variantId || item.product_id,
      product_uom_qty: item.qty || 1,
    };
    if (typeof item.price === 'number' && Number.isFinite(item.price) && item.price >= 0) {
      line.price_unit = item.price;
    }
    if (Number.isFinite(Number(line.price_unit)) && Number.isFinite(Number(line.product_uom_qty))) {
      subtotal += Number(line.price_unit) * Number(line.product_uom_qty);
    }
    orderLines.push([0, 0, line]);
  }

  // Shipping is a real Odoo line ("Standard delivery", 25 EGP) whenever the
  // goods total is under 1,000 EGP, so the order total matches the app.
  if (subtotal > 0 && subtotal < 1000) {
    const deliveryTemplates = await readRecords(env, 'product.template', [DELIVERY_TEMPLATE_ID], [
      'product_variant_id',
    ]);
    const deliveryVariant =
      deliveryTemplates.length > 0 ? firstId(deliveryTemplates[0].product_variant_id) : null;
    if (deliveryVariant) {
      orderLines.push([
        0,
        0,
        {
          product_id: deliveryVariant,
          name: 'الشحن',
          product_uom_qty: 1,
          price_unit: DELIVERY_PRICE,
        },
      ]);
    }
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
      if (url.pathname === '/product' && request.method === 'GET') {
        const id = Number.parseInt(url.searchParams.get('id') || '', 10);
        if (!Number.isFinite(id) || id <= 0) {
          return cors(json({ error: 'id is required' }, 400));
        }
        const product = await getProductDetail(env, id);
        if (!product) {
          return cors(json({ error: 'Product not found' }, 404));
        }
        return cors(json(product));
      }
      if (url.pathname === '/categories' && request.method === 'GET') {
        const data = await catalog(env, ctx);
        return cors(json(data.categories));
      }
      if (url.pathname === '/order' && request.method === 'GET') {
        const name = String(url.searchParams.get('name') || '').trim();
        if (!name) {
          return cors(json({ error: 'name is required' }, 400));
        }
        const order = await getOrder(env, name);
        if (!order) {
          return cors(json({ error: 'Order not found' }, 404));
        }
        return cors(json(order));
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
