import 'dotenv/config';
import mongoose from 'mongoose';
import { pathToFileURL } from 'node:url';

const baseUrl = (process.env.SMOKE_API_URL || 'http://localhost:5000').replace(/\/$/, '');
const api = `${baseUrl}/api/v1`;
const adminIdentifier =
  process.env.SMOKE_ADMIN_IDENTIFIER ||
  process.env.SEED_ADMIN_EMAIL ||
  process.env.SEED_ADMIN_PHONE;
const adminPassword =
  process.env.SMOKE_ADMIN_PASSWORD || process.env.SEED_ADMIN_PASSWORD;

const created = { users: [], dealers: [], products: [] };
let exitCode = 0;

function pass(name, detail = '') {
  console.log(`PASS ${name}${detail ? ` - ${detail}` : ''}`);
}

function fail(name, detail = '') {
  exitCode = 1;
  console.error(`FAIL ${name}${detail ? ` - ${detail}` : ''}`);
}

async function request(method, path, token, body) {
  const response = await fetch(`${api}${path}`, {
    method,
    headers: {
      ...(body === undefined ? {} : { 'Content-Type': 'application/json' }),
      ...(token ? { Authorization: `Bearer ${token}` } : {})
    },
    body: body === undefined ? undefined : JSON.stringify(body)
  });
  const json = await response.json().catch(() => null);
  return { status: response.status, json };
}

function expectStatus(name, actual, expected) {
  if (actual === expected) {
    pass(name, `HTTP ${actual}`);
    return true;
  }
  fail(name, `expected HTTP ${expected}, got ${actual}`);
  return false;
}

function randomDigits(length) {
  let value = '';
  for (let i = 0; i < length; i += 1) value += String(Math.floor(Math.random() * 10));
  return value;
}

async function login(identifier, password) {
  const result = await request('POST', '/auth/login', null, { identifier, password });
  if (!expectStatus('login', result.status, 200)) return null;
  pass('login response', 'access and refresh tokens returned');
  return result.json?.data;
}

async function cleanup() {
  if (!process.env.MONGODB_URI) return;
  try {
    await mongoose.connect(process.env.MONGODB_URI, { serverSelectionTimeoutMS: 15000 });
    const { User } = await import('../src/models/user.js');
    const { Dealer } = await import('../src/models/dealer.js');
    const { DealerLedger } = await import('../src/models/dealer-ledger.js');
    const { Product } = await import('../src/models/product.js');
    const { RateHistory } = await import('../src/models/rate-history.js');
    const { RefreshToken } = await import('../src/models/refresh-token.js');

    if (created.users.length > 0) {
      await RefreshToken.deleteMany({ userId: { $in: created.users } });
      await User.deleteMany({ _id: { $in: created.users } });
    }
    if (created.dealers.length > 0) {
      await DealerLedger.deleteMany({ dealerId: { $in: created.dealers } });
      await Dealer.deleteMany({ _id: { $in: created.dealers } });
    }
    if (created.products.length > 0) {
      await RateHistory.deleteMany({ productId: { $in: created.products } });
      await Product.deleteMany({ _id: { $in: created.products } });
    }
  } finally {
    await mongoose.disconnect();
  }
}

async function run() {
  if (!adminIdentifier || !adminPassword) {
    console.error('Set SMOKE_ADMIN_IDENTIFIER and SMOKE_ADMIN_PASSWORD, or the SEED_ADMIN_* values.');
    exitCode = 1;
    return;
  }

  const health = await request('GET', '/health');
  if (!expectStatus('health endpoint', health.status, 200)) return;
  if (health.json?.data?.db !== true) {
    fail('database readiness', 'health returned db=false');
    return;
  }
  pass('database readiness');

  const adminAuth = await login(adminIdentifier, adminPassword);
  if (!adminAuth) return;

  const refresh = await request(
    'POST',
    '/auth/refresh',
    null,
    { refreshToken: adminAuth.refreshToken }
  );
  expectStatus('refresh token rotation', refresh.status, 200);

  const me = await request('GET', '/auth/me', adminAuth.accessToken);
  expectStatus('authenticated /auth/me', me.status, 200);

  const suffix = `${Date.now()}${randomDigits(4)}`;
  const staffEmail = `smoke.staff.${suffix}@example.com`;
  const staffPassword = `Smoke-${randomDigits(12)}!`;
  const createStaff = await request('POST', '/users/staff', adminAuth.accessToken, {
    name: 'Smoke Staff',
    email: staffEmail,
    password: staffPassword,
    permissions: ['view_stock']
  });
  if (expectStatus('create staff', createStaff.status, 201)) {
    created.users.push(createStaff.json.data.id);
  } else {
    return;
  }

  const staffAuth = await login(staffEmail, staffPassword);
  if (!staffAuth) return;
  created.users.push(staffAuth.user.id);

  const staffUsers = await request('GET', '/users/staff', staffAuth.accessToken);
  expectStatus('staff cannot manage users', staffUsers.status, 403);

  const staffCreateDealer = await request('POST', '/dealers', staffAuth.accessToken, {
    name: 'Smoke Forbidden Dealer',
    dealerType: 'retail'
  });
  expectStatus('staff cannot manage dealers', staffCreateDealer.status, 403);

  const staffProducts = await request('GET', '/products', staffAuth.accessToken);
  if (expectStatus('staff can read products', staffProducts.status, 200)) {
    const serialized = JSON.stringify(staffProducts.json?.data?.items ?? []);
    if (!serialized.includes('"mrp"') && !serialized.includes('"dealerPrice"')) {
      pass('staff cannot see MRP or dealer price');
    } else {
      fail('staff cannot see MRP or dealer price');
    }
  }

  const createDealer = await request('POST', '/dealers', adminAuth.accessToken, {
    name: `Smoke Dealer ${suffix}`,
    dealerType: 'retail'
  });
  if (!expectStatus('create dealer', createDealer.status, 201)) return;
  const dealerId = createDealer.json.data.id;
  created.dealers.push(dealerId);

  const opening = await request(
    'POST',
    `/dealers/${dealerId}/opening-balance`,
    adminAuth.accessToken,
    { amount: 1234.56, note: 'Smoke opening balance' }
  );
  expectStatus('set dealer opening balance', opening.status, 200);

  const repeatedOpening = await request(
    'POST',
    `/dealers/${dealerId}/opening-balance`,
    adminAuth.accessToken,
    { amount: 999.99, note: 'Second opening attempt' }
  );
  expectStatus('second opening balance is rejected', repeatedOpening.status, 409);

  const ledger = await request(
    'GET',
    `/dealers/${dealerId}/ledger`,
    adminAuth.accessToken
  );
  if (expectStatus('read dealer ledger', ledger.status, 200)) {
    const entries = ledger.json?.data?.items ?? [];
    if (entries.length === 1 && entries[0].type === 'opening') {
      pass('opening balance ledger count', '1 opening entry');
    } else {
      fail('opening balance ledger count', `expected 1 opening entry, got ${entries.length}`);
    }
  }

  const createProduct = await request('POST', '/products', adminAuth.accessToken, {
    brand: 'Smoke',
    category: 'Smoke Test',
    name: `Smoke Product ${suffix}`,
    code: `SMOKE-${suffix}`,
    packSize: 1,
    variants: [{ label: 'Standard', reorderLevel: 0 }]
  });
  if (!expectStatus('create product', createProduct.status, 201)) return;
  const product = createProduct.json.data;
  const productId = product.id;
  const variantId = product.variants[0].id;
  created.products.push(productId);

  const firstPatch = await request(
    'PATCH',
    `/products/${productId}/variants/${variantId}/rates`,
    adminAuth.accessToken,
    { wholesaleRate: 25 }
  );
  expectStatus('first repeated rate patch', firstPatch.status, 200);

  const secondPatch = await request(
    'PATCH',
    `/products/${productId}/variants/${variantId}/rates`,
    adminAuth.accessToken,
    { wholesaleRate: 25 }
  );
  expectStatus('second repeated rate patch', secondPatch.status, 200);

  const history = await request(
    'GET',
    `/products/${productId}/rate-history`,
    adminAuth.accessToken
  );
  if (expectStatus('read repeated patch history', history.status, 200)) {
    const entries = history.json?.data?.items ?? [];
    if (entries.length === 1) {
      pass('repeated patch creates one history entry');
    } else {
      fail('repeated patch history count', `expected 1 entry, got ${entries.length}`);
    }
  }

  await request('POST', '/auth/logout', null, { refreshToken: adminAuth.refreshToken });
  await request('POST', '/auth/logout', null, { refreshToken: staffAuth.refreshToken });
}

if (
  !process.env.NODE_TEST_CONTEXT &&
  process.argv[1] &&
  import.meta.url === pathToFileURL(process.argv[1]).href
) {
  run()
    .catch((error) => {
      fail('smoke script', error instanceof Error ? error.message : String(error));
    })
    .finally(async () => {
      await cleanup().catch((error) => {
        fail('cleanup', error instanceof Error ? error.message : String(error));
      });
      if (exitCode === 0) console.log('SMOKE TEST PASSED');
      else console.log('SMOKE TEST FAILED');
      process.exit(exitCode);
    });
}
