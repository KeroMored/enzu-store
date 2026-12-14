'use strict';

/**
 * End-to-end checks for the createOrder Cloud Function.
 *
 * Runs against the Firestore + Functions emulators (never a live project):
 *
 *   cd tools/functions-tests && npm install
 *   cd ../.. && tools/functions-tests/node_modules/.bin/firebase emulators:exec \
 *     --config firebase.emulator-tests.json \
 *     --only firestore,functions --project demo-enzu \
 *     "node tools/functions-tests/e2e.js"
 *
 * What it exercises: a guest order succeeds and takes stock once, a replay
 * with the same idempotency key returns the same order without taking stock
 * again, a tampered client price is rejected with `price-changed`, a quantity
 * above stock is rejected, a bundle takes stock from its components, input
 * validation rejects bad payloads, and the new rules deny a guest write to
 * orders or products while admin and owner reads still work.
 */

process.env.FIRESTORE_EMULATOR_HOST =
  process.env.FIRESTORE_EMULATOR_HOST || '127.0.0.1:8091';

const fs = require('fs');
const path = require('path');

const admin = require('firebase-admin');
const { initializeApp } = require('firebase/app');
const {
  getFunctions,
  connectFunctionsEmulator,
  httpsCallable,
} = require('firebase/functions');
const {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} = require('@firebase/rules-unit-testing');
const {
  doc,
  getDoc,
  setDoc,
  updateDoc,
  collection,
  getDocs,
  query,
  where,
  Timestamp: ClientTimestamp,
} = require('firebase/firestore');

const PROJECT = 'demo-enzu';
const RULES = fs.readFileSync(
  path.join(__dirname, '..', '..', 'firestore.rules'),
  'utf8',
);

admin.initializeApp({ projectId: PROJECT });
const db = admin.firestore();

const clientApp = initializeApp(
  { projectId: PROJECT, apiKey: 'demo-api-key', appId: '1:1:web:1' },
  'client',
);
const functions = getFunctions(clientApp, 'us-central1');
connectFunctionsEmulator(functions, '127.0.0.1', 5002);
const createOrder = httpsCallable(functions, 'createOrder');

const results = [];
async function check(name, fn) {
  try {
    await fn();
    results.push(['PASS', name, '']);
  } catch (e) {
    const msg = (e && e.message ? e.message : String(e)).split('\n')[0];
    results.push(['FAIL', name, msg.slice(0, 200)]);
  }
}

function assert(condition, message) {
  if (!condition) throw new Error(message);
}

function assertEqual(actual, expected, label) {
  if (actual !== expected) {
    throw new Error(`${label}: expected ${expected}, got ${actual}`);
  }
}

async function expectCallableError(payload, expectedCode) {
  try {
    await createOrder(payload);
  } catch (e) {
    const code = e.details && e.details.code;
    if (code !== expectedCode) {
      throw new Error(
        `expected details.code "${expectedCode}", got "${code}" (callable code ${e.code}, message ${e.message})`,
      );
    }
    return e;
  }
  throw new Error(`expected the call to fail with "${expectedCode}" but it succeeded`);
}

const now = admin.firestore.Timestamp.fromDate(new Date('2026-12-14T10:00:00Z'));

function product(over) {
  return Object.assign(
    {
      name: 'Hoodie',
      nameAr: 'هودي',
      description: 'desc',
      descriptionAr: 'وصف',
      price: 100,
      category: 'clothes',
      images: ['https://example.invalid/a.jpg'],
      stock: 10,
      isActive: true,
      isBundle: false,
      createdAt: now,
      updatedAt: now,
    },
    over || {},
  );
}

const address = {
  fullName: 'Kero',
  phoneNumber: '01000000000',
  governorate: 'القاهرة',
  cityOrArea: 'القاهرة',
  detailedAddress: 'شارع 1، الدور 2',
  secondaryPhone: null,
  deliveryInstructions: null,
  countryCode: 'EG',
};

function payload(over) {
  return Object.assign(
    {
      shippingAddress: address,
      items: [{ productId: 'p1', quantity: 2 }],
      subtotal: 200,
      shippingFee: 50,
      total: 250,
      totalDiscount: 0,
      idempotencyKey: 'test-key-0001',
      customerNotes: null,
      customerId: null,
    },
    over || {},
  );
}

async function seedShop() {
  await db.doc('products/p1').set(product({ name: 'Hoodie', stock: 10, price: 100 }));
  await db.doc('products/p2').set(product({ name: 'Tee', stock: 5, price: 50 }));
  await db.doc('products/b1').set(
    product({
      name: 'Combo',
      nameAr: 'كومبو',
      price: 150,
      stock: 999,
      isBundle: true,
      bundleProductIds: ['p1', 'p2'],
    }),
  );
  await db.doc('shipping_zones/zone_2_central').set({
    zoneName: 'محافظات وسطى',
    governorates: ['القاهرة', 'الجيزة'],
    shippingFee: 50,
    isActive: true,
    createdAt: now,
    updatedAt: now,
  });
  await db.doc('shipping_zones/zone_3_far').set({
    zoneName: 'محافظات بعيدة',
    governorates: ['الإسكندرية'],
    shippingFee: 65,
    isActive: true,
    createdAt: now,
    updatedAt: now,
  });
  await db.doc('admins/admin-uid').set({
    email: 'admin@enzu.store',
    displayName: 'Admin',
    role: 'superAdmin',
    isActive: true,
    createdAt: now,
    lastLoginAt: null,
  });
}

async function stockOf(productId) {
  const snap = await db.doc(`products/${productId}`).get();
  return snap.data().stock;
}

(async () => {
  const testEnv = await initializeTestEnvironment({
    projectId: PROJECT,
    firestore: { host: '127.0.0.1', port: 8091, rules: RULES },
  });
  await testEnv.clearFirestore();
  await seedShop();

  // ---------- the happy path ----------
  let firstOrder = null;
  await check('1. guest order succeeds and takes stock once', async () => {
    const res = await createOrder(payload());
    firstOrder = res.data.order;
    assert(firstOrder.id === 'test-key-0001', `order id should be the idempotency key, got ${firstOrder.id}`);
    assert(/^ORD-\d{8}-[0-9A-F]{4}$/.test(firstOrder.orderNumber), `order number shape: ${firstOrder.orderNumber}`);
    assertEqual(firstOrder.status, 'pending', 'status');
    assertEqual(firstOrder.subtotal, 200, 'subtotal');
    assertEqual(firstOrder.shippingFee, 50, 'shippingFee');
    assertEqual(firstOrder.total, 250, 'total');
    assertEqual(firstOrder.totalDiscount, 0, 'totalDiscount');
    assertEqual(firstOrder.currency, 'EGP', 'currency');
    assertEqual(firstOrder.customerId, null, 'guest customerId');
    assertEqual(firstOrder.items.length, 1, 'items length');
    assertEqual(firstOrder.items[0].unitPrice, 100, 'unit price from the server');
    assertEqual(firstOrder.items[0].quantity, 2, 'quantity');
    assert(!('unitCost' in firstOrder.items[0]), 'items must not carry a cost snapshot');
    assertEqual(firstOrder.payment.amount, 250, 'payment amount');
    assertEqual(firstOrder.payment.status, 'pending', 'payment status');
    assert(typeof firstOrder.trackingToken === 'string' && firstOrder.trackingToken.length > 10, 'tracking token');
    assertEqual(firstOrder.statusHistory.length, 1, 'status history');
    assertEqual(firstOrder.statusHistory[0].status, 'pending', 'status history entry');
    assertEqual(firstOrder.idempotencyKey, 'test-key-0001', 'idempotencyKey field');
    assert(typeof firstOrder.createdAt === 'string', 'createdAt is an ISO string');

    const stored = await db.doc('orders/test-key-0001').get();
    assert(stored.exists, 'order document written with the idempotency key as its id');
    assertEqual(stored.data().total, 250, 'stored total');
    assertEqual(await stockOf('p1'), 8, 'stock after one order');
  });

  await check('2. replay with the same idempotency key returns the same order, no second decrement', async () => {
    const res = await createOrder(payload());
    assertEqual(res.data.duplicate, true, 'duplicate flag');
    assertEqual(res.data.order.orderNumber, firstOrder.orderNumber, 'same order number');
    assertEqual(res.data.order.id, firstOrder.id, 'same order id');
    assertEqual(await stockOf('p1'), 8, 'stock unchanged by the replay');
    const all = await db.collection('orders').get();
    assertEqual(all.size, 1, 'exactly one order document');
  });

  // ---------- what the server refuses ----------
  await check('3. tampered client price is rejected with price-changed', async () => {
    await expectCallableError(
      payload({ idempotencyKey: 'test-key-tampered', items: [{ productId: 'p1', quantity: 1 }], subtotal: 1, shippingFee: 50, total: 51 }),
      'price-changed',
    );
    assertEqual(await stockOf('p1'), 8, 'stock untouched by a rejected order');
    const snap = await db.doc('orders/test-key-tampered').get();
    assert(!snap.exists, 'no order document written for a rejected order');
  });

  await check('4. tampered shipping fee is rejected with price-changed', async () => {
    await expectCallableError(
      payload({ idempotencyKey: 'test-key-ship', items: [{ productId: 'p1', quantity: 1 }], subtotal: 100, shippingFee: 0, total: 100 }),
      'price-changed',
    );
  });

  await check('5. a quantity above stock is rejected with out-of-stock', async () => {
    await expectCallableError(
      payload({ idempotencyKey: 'test-key-stock', items: [{ productId: 'p2', quantity: 6 }], subtotal: 300, shippingFee: 50, total: 350 }),
      'out-of-stock',
    );
    assertEqual(await stockOf('p2'), 5, 'stock untouched');
  });

  await check('6. a bundle takes stock from its component products', async () => {
    const res = await createOrder(
      payload({ idempotencyKey: 'test-key-bundle', items: [{ productId: 'b1', quantity: 1 }], subtotal: 150, shippingFee: 50, total: 200 }),
    );
    assertEqual(res.data.order.total, 200, 'bundle order total');
    assertEqual(await stockOf('p1'), 7, 'component p1 decremented');
    assertEqual(await stockOf('p2'), 4, 'component p2 decremented');
    assertEqual(await stockOf('b1'), 998, 'bundle product decremented like the app did');
  });

  await check('7. a bundle whose component ran out is rejected', async () => {
    // p2 now has 4; ask for 5 bundles.
    await expectCallableError(
      payload({ idempotencyKey: 'test-key-bundle-2', items: [{ productId: 'b1', quantity: 5 }], subtotal: 750, shippingFee: 50, total: 800 }),
      'out-of-stock',
    );
  });

  await check('8. an empty cart is rejected', async () => {
    await expectCallableError(payload({ idempotencyKey: 'test-key-empty', items: [], subtotal: 0, total: 50 }), 'empty-cart');
  });

  await check('9. more than 50 lines is rejected', async () => {
    const items = Array.from({ length: 51 }, () => ({ productId: 'p1', quantity: 1 }));
    await expectCallableError(payload({ idempotencyKey: 'test-key-many', items, subtotal: 5100, total: 5150 }), 'too-many-items');
  });

  await check('10. a zero or fractional quantity is rejected', async () => {
    await expectCallableError(payload({ idempotencyKey: 'test-key-qty0', items: [{ productId: 'p1', quantity: 0 }] }), 'invalid-quantity');
    await expectCallableError(payload({ idempotencyKey: 'test-key-qty1', items: [{ productId: 'p1', quantity: 1.5 }] }), 'invalid-quantity');
    await expectCallableError(payload({ idempotencyKey: 'test-key-qty2', items: [{ productId: 'p1', quantity: -2 }] }), 'invalid-quantity');
  });

  await check('11. a missing or malformed shipping address is rejected', async () => {
    await expectCallableError(payload({ idempotencyKey: 'test-key-addr1', shippingAddress: undefined }), 'invalid-shipping-address');
    await expectCallableError(
      payload({ idempotencyKey: 'test-key-addr2', shippingAddress: Object.assign({}, address, { phoneNumber: 'abc' }) }),
      'invalid-shipping-address',
    );
    await expectCallableError(
      payload({ idempotencyKey: 'test-key-addr3', shippingAddress: Object.assign({}, address, { detailedAddress: '' }) }),
      'invalid-shipping-address',
    );
  });

  await check('12. a missing idempotency key is rejected', async () => {
    await expectCallableError(payload({ idempotencyKey: undefined }), 'missing-idempotency-key');
    await expectCallableError(payload({ idempotencyKey: '' }), 'missing-idempotency-key');
  });

  await check('13. an unknown product is rejected', async () => {
    await expectCallableError(
      payload({ idempotencyKey: 'test-key-missing', items: [{ productId: 'nope', quantity: 1 }], subtotal: 100, total: 150 }),
      'product-not-found',
    );
  });

  await check('14. a client-side discount is refused rather than trusted', async () => {
    await expectCallableError(
      payload({ idempotencyKey: 'test-key-discount', items: [{ productId: 'p1', quantity: 1 }], subtotal: 100, total: 50, totalDiscount: 100 }),
      'discount-not-supported',
    );
  });

  await check('15. a customerId that is not the caller is rejected', async () => {
    await expectCallableError(payload({ idempotencyKey: 'test-key-cust', customerId: 'someone-else' }), 'invalid-customer');
  });

  await check('16. a governorate in another zone pays that zone fee', async () => {
    await expectCallableError(
      payload({
        idempotencyKey: 'test-key-zone',
        items: [{ productId: 'p1', quantity: 1 }],
        shippingAddress: Object.assign({}, address, { governorate: 'الإسكندرية' }),
        subtotal: 100,
        shippingFee: 50,
        total: 150,
      }),
      'price-changed',
    );
  });

  // ---------- the rules after the change ----------
  const clientNow = ClientTimestamp.fromDate(
    new Date('2026-12-14T10:00:00Z'),
  );
  // A product shaped for the client SDK (its Timestamp is not the admin one).
  const clientProduct = (over) =>
    Object.assign(
      {
        name: 'Hoodie',
        nameAr: 'هودي',
        description: 'desc',
        descriptionAr: 'وصف',
        price: 100,
        category: 'clothes',
        images: ['https://example.invalid/a.jpg'],
        stock: 10,
        isActive: true,
        isBundle: false,
        createdAt: clientNow,
        updatedAt: clientNow,
      },
      over || {},
    );

  await testEnv.clearFirestore();
  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    const adminDb = ctx.firestore();
    await setDoc(doc(adminDb, 'products/p1'), clientProduct({ stock: 10 }));
    await setDoc(doc(adminDb, 'products/p2'), clientProduct({ name: 'Tee', stock: 5 }));
    await setDoc(doc(adminDb, 'shipping_zones/z1'), {
      zoneName: 'محافظات وسطى',
      governorates: ['القاهرة'],
      shippingFee: 50,
      isActive: true,
      createdAt: clientNow,
      updatedAt: clientNow,
    });
    await setDoc(doc(adminDb, 'admins/admin-uid'), {
      email: 'admin@enzu.store',
      displayName: 'Admin',
      role: 'superAdmin',
      isActive: true,
      createdAt: clientNow,
      lastLoginAt: null,
    });
    await setDoc(doc(adminDb, 'users/customer-uid'), {
      email: 'c@enzu.store',
      displayName: 'Customer',
      photoUrl: null,
      phoneNumber: '01000000000',
      role: 'user',
      isActive: true,
      createdAt: clientNow,
      updatedAt: clientNow,
    });
    await setDoc(doc(adminDb, 'orders/guest-order'), {
      orderNumber: 'ORD-20261214-AAAA',
      customerId: null,
      items: [],
      shippingAddress: address,
      payment: { method: 'cashOnDelivery', status: 'pending', amount: 250, currency: 'EGP' },
      status: 'pending',
      subtotal: 200,
      totalDiscount: 0,
      shippingFee: 50,
      total: 250,
      currency: 'EGP',
      trackingToken: 'tok',
      idempotencyKey: 'guest-order',
      createdAt: clientNow,
      updatedAt: clientNow,
      statusHistory: [],
    });
    await setDoc(doc(adminDb, 'orders/customer-order'), {
      orderNumber: 'ORD-20261214-BBBB',
      customerId: 'customer-uid',
      items: [],
      shippingAddress: address,
      payment: { method: 'cashOnDelivery', status: 'pending', amount: 250, currency: 'EGP' },
      status: 'pending',
      subtotal: 200,
      totalDiscount: 0,
      shippingFee: 50,
      total: 250,
      currency: 'EGP',
      trackingToken: 'tok2',
      idempotencyKey: 'customer-order',
      createdAt: clientNow,
      updatedAt: clientNow,
      statusHistory: [],
    });
  });

  const guestDb = () => testEnv.unauthenticatedContext().firestore();
  const adminDb = () => testEnv.authenticatedContext('admin-uid').firestore();
  const customerDb = () => testEnv.authenticatedContext('customer-uid').firestore();

  await check('17. a direct guest write to orders is denied by the rules', async () => {
    await assertFails(
      setDoc(doc(guestDb(), 'orders/direct-write'), {
        orderNumber: 'ORD-20261214-CCCC',
        customerId: null,
        items: [],
        shippingAddress: address,
        payment: { method: 'cashOnDelivery', status: 'pending', amount: 1, currency: 'EGP' },
        status: 'pending',
        subtotal: 1,
        totalDiscount: 0,
        shippingFee: 0,
        total: 1,
        currency: 'EGP',
        trackingToken: 'tok3',
        idempotencyKey: 'direct-write',
        createdAt: clientNow,
        updatedAt: clientNow,
        statusHistory: [],
      }),
    );
  });

  await check('18. a guest can no longer touch product stock', async () => {
    await assertFails(updateDoc(doc(guestDb(), 'products/p1'), { stock: 9, updatedAt: clientNow }));
    await assertFails(updateDoc(doc(guestDb(), 'products/p1'), { stock: 99, updatedAt: clientNow }));
    await assertFails(updateDoc(doc(guestDb(), 'products/p1'), { price: 1 }));
  });

  await check('19. browsing still works for a guest', async () => {
    await assertSucceeds(getDoc(doc(guestDb(), 'products/p1')));
    await assertSucceeds(getDoc(doc(guestDb(), 'shipping_zones/z1')));
    await assertSucceeds(
      getDocs(
        query(
          collection(guestDb(), 'products'),
          where('isActive', '==', true),
          where('stock', '>', 0),
        ),
      ),
    );
  });

  await check('20. a guest cannot read any order, and cannot probe one either', async () => {
    await assertFails(getDoc(doc(guestDb(), 'orders/guest-order')));
    await assertFails(getDoc(doc(guestDb(), 'orders/does-not-exist')));
    await assertFails(getDocs(collection(guestDb(), 'orders')));
  });

  await check('21. the customer reads only their own order', async () => {
    await assertSucceeds(getDoc(doc(customerDb(), 'orders/customer-order')));
    await assertFails(getDoc(doc(customerDb(), 'orders/guest-order')));
  });

  await check('22. admin still reads orders and writes stock (cancel restores it)', async () => {
    await assertSucceeds(getDoc(doc(adminDb(), 'orders/guest-order')));
    await assertSucceeds(getDocs(collection(adminDb(), 'orders')));
    await assertSucceeds(updateDoc(doc(adminDb(), 'products/p1'), { stock: 12, updatedAt: clientNow }));
  });

  // ---------- report ----------
  let fails = 0;
  for (const [status, name, msg] of results) {
    if (status === 'FAIL') fails++;
    console.log(`${status}  ${name}${msg ? '  <- ' + msg : ''}`);
  }
  console.log(`\n${results.length - fails}/${results.length} passed, ${fails} failed`);

  await testEnv.cleanup();
  process.exit(fails ? 1 : 0);
})().catch((e) => {
  console.error('e2e harness crashed:', e);
  process.exit(1);
});
