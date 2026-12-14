// Shared helpers for the enzu-store rules tests.
const fs = require('fs');
const path = require('path');

const RULES_DIR = __dirname; // rules are copied here by `npm run copy-rules`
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
  deleteDoc,
  collection,
  getDocs,
  query,
  where,
  runTransaction,
  Timestamp,
  increment,
  serverTimestamp,
} = require('firebase/firestore');

const PROJECT = 'demo-enzu';

async function setup() {
  const cfg = {
    projectId: PROJECT,
    firestore: { host: '127.0.0.1', port: 8090, rules: fs.readFileSync(path.join(RULES_DIR, 'firestore.rules'), 'utf8') },
  };
  if (process.env.WITH_STORAGE === '1') {
    cfg.storage = { host: '127.0.0.1', port: 9190, rules: fs.readFileSync(path.join(RULES_DIR, 'storage.rules'), 'utf8') };
  }
  const testEnv = await initializeTestEnvironment(cfg);
  await testEnv.clearFirestore();
  if (process.env.WITH_STORAGE === '1') await testEnv.clearStorage();
  return testEnv;
}

const now = Timestamp.fromDate(new Date('2026-12-14T10:00:00Z'));

function product(over = {}) {
  return {
    name: 'Hoodie',
    nameAr: 'هودي',
    description: 'desc',
    descriptionAr: 'وصف',
    price: 100,
    category: 'clothes',
    images: ['https://example.invalid/a.jpg'],
    stock: 10,
    isActive: true,
    availableSizes: [],
    availableColors: [],
    isSpecialOffer: false,
    originalPrice: null,
    offerBadge: null,
    isBestSeller: false,
    isBundle: false,
    createdAt: now,
    updatedAt: now,
    ...over,
  };
}

function orderDoc(over = {}) {
  return {
    orderNumber: 'ORD-20261214-AB12',
    customerId: null,
    shippingAddress: {
      fullName: 'Kero',
      phoneNumber: '01000000000',
      governorate: 'Minya',
      city: 'Minya',
      street: 'x',
      buildingNumber: '1',
      notes: '',
    },
    items: [
      {
        productId: 'p1',
        productName: 'Hoodie',
        productNameAr: 'هودي',
        quantity: 2,
        unitPrice: 100,
        unitCost: 40,
        imageUrl: 'x',
        discount: 0,
      },
    ],
    payment: { method: 'cashOnDelivery', status: 'pending', amount: 250, currency: 'EGP' },
    status: 'pending',
    subtotal: 200,
    totalDiscount: 0,
    shippingFee: 50,
    total: 250,
    currency: 'EGP',
    customerNotes: null,
    adminNotes: null,
    trackingToken: 'tok-abc-123',
    idempotencyKey: 'order-uuid-1',
    createdAt: now,
    updatedAt: now,
    statusHistory: [{ status: 'pending', timestamp: now, changedBy: 'system' }],
    ...over,
  };
}

function userDoc(role = 'user', over = {}) {
  return {
    email: 'someone@enzu.store',
    displayName: 'Someone',
    photoUrl: null,
    phoneNumber: '01000000000',
    role,
    isActive: true,
    createdAt: now,
    updatedAt: now,
    ...over,
  };
}

function adminDoc(role = 'superAdmin') {
  return {
    email: 'kerolesmored@gmail.com',
    displayName: 'Admin',
    role,
    isActive: true,
    createdAt: now,
    lastLoginAt: null,
  };
}

async function seed(testEnv) {
  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'products/p1'), product());
    await setDoc(doc(db, 'products/p2'), product({ name: 'Tee', stock: 0 }));
    // a product as it exists in the live project today: costPrice on the public doc
    await setDoc(doc(db, 'products/legacy'), product({ name: 'Legacy', costPrice: 250 }));
    await setDoc(doc(db, 'categories/c1'), { name: 'clothes', nameAr: 'ملابس', isActive: true, createdAt: now, updatedAt: now });
    await setDoc(doc(db, 'shipping_zones/z1'), { name: 'Minya', governorate: 'Minya', fee: 50, isActive: true, estimatedDays: '2-3' });
    await setDoc(doc(db, 'orders/existing-order'), orderDoc());
    await setDoc(doc(db, 'users/customer-uid'), userDoc('user'));
    await setDoc(doc(db, 'users/admin-uid'), userDoc('admin'));
    await setDoc(doc(db, 'admins/admin-uid'), adminDoc('superAdmin'));
    await setDoc(doc(db, 'users/admins-only-uid'), userDoc('user', { email: 'only-admin-doc@enzu.store' }));
    await setDoc(doc(db, 'admins/admins-only-uid'), adminDoc('superAdmin'));
    await setDoc(doc(db, 'users/role-admin-uid'), userDoc('admin', { email: 'role-admin@enzu.store' }));
    await setDoc(doc(db, 'product_costs/p1'), { costPrice: 40, updatedAt: now });
    await setDoc(doc(db, 'orders/customer-order'), orderDoc({ idempotencyKey: 'customer-order', customerId: 'customer-uid' }));
    await setDoc(doc(db, 'settings/app_settings'), { shippingFee: 50, updatedAt: now });
    await setDoc(doc(db, 'expenses/e1'), { category: 'shipping', description: 'x', amount: 100, date: now, paymentMethod: 'cash', createdBy: 'admin-uid', createdAt: now, isVoided: false });
    await setDoc(doc(db, 'coupons/c1'), { code: 'SAVE10', discount: 10, isActive: true });
  });
}

// Results table
const results = [];
async function check(name, fn) {
  try {
    await fn();
    results.push(['PASS', name, '']);
  } catch (e) {
    results.push(['FAIL', name, (e && e.message ? e.message : String(e)).split('\n')[0].slice(0, 160)]);
  }
}
function report() {
  let fails = 0;
  for (const [status, name, msg] of results) {
    if (status === 'FAIL') fails++;
    console.log(`${status}  ${name}${msg ? '  <- ' + msg : ''}`);
  }
  console.log(`\n${results.length - fails}/${results.length} passed, ${fails} failed`);
  return fails;
}

// Mirrors the guest checkout path in order_repository.createOrder:
// an idempotency pre-check, then the order + stock transaction.
async function guestPlaceOrder(db, orderId = 'order-uuid-1', qty = 2) {
  const pre = doc(db, 'orders', orderId);
  try {
    const snap = await getDoc(pre);
    if (snap.exists()) return 'duplicate';
  } catch (e) {
    if (e.code === 'permission-denied') return 'duplicate';
    throw e;
  }
  return runTransaction(db, async (tx) => {
    const orderRef = doc(db, 'orders', orderId);
    const existing = await tx.get(orderRef);
    if (existing.exists()) return 'duplicate';
    const prodRef = doc(db, 'products/p1');
    const snap = await tx.get(prodRef);
    const stock = snap.data().stock;
    if (stock < qty) throw new Error('out of stock');
    tx.set(orderRef, orderDoc({ idempotencyKey: orderId }));
    tx.update(prodRef, { stock: increment(-qty), updatedAt: serverTimestamp() });
    return 'created';
  });
}

module.exports = {
  setup, seed, check, report, guestPlaceOrder,
  product, orderDoc, userDoc, adminDoc,
  assertFails, assertSucceeds,
  doc, getDoc, setDoc, updateDoc, deleteDoc, collection, getDocs, query, where, Timestamp, increment, serverTimestamp,
};
