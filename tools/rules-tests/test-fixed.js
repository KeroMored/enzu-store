// Asserts the CORRECTED rules: attacks fail, the shop still works.
const L = require('./lib');

(async () => {
  const testEnv = await L.setup();
  await L.seed(testEnv);

  const guest = () => testEnv.unauthenticatedContext().firestore();
  const attacker = () => testEnv.authenticatedContext('new-uid', { email: 'new@enzu.store' }).firestore();
  const customer = () => testEnv.authenticatedContext('customer-uid', { email: 'c@enzu.store' }).firestore();
  const admin = () => testEnv.authenticatedContext('admin-uid').firestore();
  const adminDocOnly = () => testEnv.authenticatedContext('admins-only-uid').firestore();
  const roleOnlyAdmin = () => testEnv.authenticatedContext('role-admin-uid').firestore();

  // ---------- the guest path must keep working ----------
  await L.check('G1. guest browses the shop grid (active + in stock)', async () => {
    await L.assertSucceeds(L.getDocs(L.query(L.collection(guest(), 'products'), L.where('isActive', '==', true), L.where('stock', '>', 0))));
  });
  await L.check('G2. guest opens one product by id', async () => {
    await L.assertSucceeds(L.getDoc(L.doc(guest(), 'products/p1')));
  });
  await L.check('G3. guest reads a shipping zone', async () => {
    await L.assertSucceeds(L.getDoc(L.doc(guest(), 'shipping_zones/z1')));
  });
  await L.check('G4. guest lists active categories', async () => {
    await L.assertSucceeds(L.getDocs(L.query(L.collection(guest(), 'categories'), L.where('isActive', '==', true))));
  });
  // Order creation moved to the createOrder Cloud Function: the browser no
  // longer writes an order document or touches stock, so the guest path is
  // "browse, then call the function".
  await L.check('G5. guest CANNOT create an order document directly', async () => {
    await L.assertFails(L.setDoc(L.doc(guest(), 'orders/order-uuid-2'), L.orderDoc({ idempotencyKey: 'order-uuid-2' })));
  });
  await L.check('G6. guest CANNOT create an order through a transaction with a stock decrement', async () => {
    const db = guest();
    const { runTransaction, doc, serverTimestamp } = require('firebase/firestore');
    await L.assertFails(runTransaction(db, async (tx) => {
      const prodRef = doc(db, 'products/p1');
      const snap = await tx.get(prodRef);
      tx.set(doc(db, 'orders/order-uuid-3'), L.orderDoc({ idempotencyKey: 'order-uuid-3' }));
      tx.update(prodRef, { stock: snap.data().stock - 2, updatedAt: serverTimestamp() });
    }));
  });
  await L.check('G6b. guest CANNOT probe whether an order id exists', async () => {
    await L.assertFails(L.getDoc(L.doc(guest(), 'orders/does-not-exist')));
  });

  // ---------- what a guest must NOT get ----------
  await L.check('G7. guest CANNOT read an order by id', async () => {
    await L.assertFails(L.getDoc(L.doc(guest(), 'orders/existing-order')));
  });
  await L.check('G8. guest CANNOT list orders', async () => {
    await L.assertFails(L.getDocs(L.collection(guest(), 'orders')));
  });
  await L.check('G9. guest CANNOT read users, settings, expenses, coupons, product_costs', async () => {
    await L.assertFails(L.getDocs(L.collection(guest(), 'users')));
    await L.assertFails(L.getDoc(L.doc(guest(), 'settings/app_settings')));
    await L.assertFails(L.getDocs(L.collection(guest(), 'expenses')));
    await L.assertFails(L.getDocs(L.collection(guest(), 'coupons')));
    await L.assertFails(L.getDocs(L.collection(guest(), 'product_costs')));
  });
  await L.check('G10. guest CANNOT rewrite a product (price or full doc)', async () => {
    const snap = await L.getDoc(L.doc(guest(), 'products/p1'));
    const data = snap.data();
    data.price = 1;
    await L.assertFails(L.setDoc(L.doc(guest(), 'products/p1'), data));
    await L.assertFails(L.updateDoc(L.doc(guest(), 'products/p1'), { price: 1 }));
  });
  await L.check('G11. guest CANNOT change stock in either direction', async () => {
    await L.assertFails(L.updateDoc(L.doc(guest(), 'products/p1'), { stock: 999, updatedAt: L.serverTimestamp() }));
    await L.assertFails(L.updateDoc(L.doc(guest(), 'products/p1'), { stock: 9, updatedAt: L.serverTimestamp() }));
  });
  await L.check('G12. guest CANNOT create or delete a product', async () => {
    await L.assertFails(L.setDoc(L.doc(guest(), 'products/p2'), L.product({ stock: 5 })));
    await L.assertFails(L.deleteDoc(L.doc(guest(), 'products/p1')));
  });
  await L.check('G13. guest CANNOT create a users document', async () => {
    await L.assertFails(L.setDoc(L.doc(guest(), 'users/someone'), L.userDoc('admin')));
  });
  await L.check('G14. guest order attributed to another customer is rejected', async () => {
    await L.assertFails(L.setDoc(L.doc(guest(), 'orders/order-uuid-9'), L.orderDoc({ idempotencyKey: 'order-uuid-9', customerId: 'customer-uid' })));
  });

  // ---------- self-registration must not buy admin ----------
  await L.check('S1. a new account can create its own profile with role=user', async () => {
    await L.assertSucceeds(L.setDoc(L.doc(attacker(), 'users/new-uid'), L.userDoc('user')));
  });
  await L.check('S2. a new account CANNOT create its own profile with role=admin', async () => {
    await L.assertFails(L.setDoc(L.doc(attacker(), 'users/new-uid'), L.userDoc('admin')));
  });
  await L.check('S3. a new account CANNOT promote itself to admin later', async () => {
    await L.assertFails(L.updateDoc(L.doc(attacker(), 'users/new-uid'), { role: 'admin' }));
  });
  await L.check('S4. a new account CANNOT flip isActive or createdAt', async () => {
    await L.assertFails(L.updateDoc(L.doc(attacker(), 'users/new-uid'), { isActive: false }));
    await L.assertFails(L.updateDoc(L.doc(attacker(), 'users/new-uid'), { createdAt: L.Timestamp.fromDate(new Date('2020-01-01')) }));
  });
  await L.check('S5. a new account can still edit its own display name', async () => {
    await L.assertSucceeds(L.updateDoc(L.doc(attacker(), 'users/new-uid'), { displayName: 'New Name', updatedAt: L.serverTimestamp() }));
  });
  await L.check('S6. a new account CANNOT create an admins document', async () => {
    await L.assertFails(L.setDoc(L.doc(attacker(), 'admins/new-uid'), L.adminDoc('superAdmin')));
  });
  await L.check('S7. a new account CANNOT read other customers', async () => {
    await L.assertFails(L.getDoc(L.doc(attacker(), 'users/customer-uid')));
    await L.assertFails(L.getDocs(L.collection(attacker(), 'users')));
  });
  await L.check('S8. a new account CANNOT read orders, expenses, settings, coupons', async () => {
    await L.assertFails(L.getDocs(L.collection(attacker(), 'orders')));
    await L.assertFails(L.getDocs(L.collection(attacker(), 'expenses')));
    await L.assertFails(L.getDoc(L.doc(attacker(), 'settings/app_settings')));
    await L.assertFails(L.getDocs(L.collection(attacker(), 'coupons')));
  });
  await L.check('S9. a new account CANNOT rewrite prices or read cost prices', async () => {
    const snap = await L.getDoc(L.doc(attacker(), 'products/p1'));
    const data = snap.data();
    data.price = 1;
    await L.assertFails(L.setDoc(L.doc(attacker(), 'products/p1'), data));
    await L.assertFails(L.getDocs(L.collection(attacker(), 'product_costs')));
  });

  // ---------- the admin must keep every power the app uses ----------
  await L.check('A1. admin (admins/{uid} doc) lists and reads orders', async () => {
    await L.assertSucceeds(L.getDocs(L.collection(admin(), 'orders')));
    await L.assertSucceeds(L.getDoc(L.doc(admin(), 'orders/existing-order')));
  });
  await L.check('A2. admin reads settings, expenses, coupons, customers', async () => {
    await L.assertSucceeds(L.getDoc(L.doc(admin(), 'settings/app_settings')));
    await L.assertSucceeds(L.getDocs(L.collection(admin(), 'expenses')));
    await L.assertSucceeds(L.getDocs(L.collection(admin(), 'coupons')));
    await L.assertSucceeds(L.getDocs(L.collection(admin(), 'users')));
  });
  await L.check('A3. admin saves a product from the product form (full doc)', async () => {
    const snap = await L.getDoc(L.doc(admin(), 'products/p1'));
    const data = snap.data();
    data.price = 120;
    await L.assertSucceeds(L.setDoc(L.doc(admin(), 'products/p1'), data));
  });
  await L.check('A4. admin writes a stock-only update (inventory page, cancel restores stock)', async () => {
    await L.assertSucceeds(L.updateDoc(L.doc(admin(), 'products/p1'), { stock: 40, updatedAt: L.serverTimestamp() }));
  });
  await L.check('A5. admin cancels an order: status + stock restore in one transaction', async () => {
    const db = admin();
    await L.assertSucceeds((async () => {
      const { runTransaction, doc, increment, serverTimestamp } = require('firebase/firestore');
      await runTransaction(db, async (tx) => {
        const orderRef = doc(db, 'orders/existing-order');
        await tx.get(orderRef);
        tx.update(orderRef, {
          status: 'cancelled',
          updatedAt: serverTimestamp(),
          statusHistory: [{ status: 'cancelled', timestamp: L.Timestamp.fromDate(new Date()), changedBy: 'admin-uid' }],
        });
        tx.update(doc(db, 'products/p1'), { stock: increment(2), updatedAt: serverTimestamp() });
      });
    })());
  });
  await L.check('A6. admin changes an order status and admin notes', async () => {
    await L.assertSucceeds(L.updateDoc(L.doc(admin(), 'orders/existing-order'), {
      status: 'confirmed', updatedAt: L.serverTimestamp(), adminNotes: 'called customer',
    }));
  });
  await L.check('A6b. admin CANNOT put a costPrice back on a public product document', async () => {
    const snap = await L.getDoc(L.doc(admin(), 'products/p1'));
    const data = snap.data();
    data.costPrice = 40;
    await L.assertFails(L.setDoc(L.doc(admin(), 'products/p1'), data));
  });
  await L.check('A7. admin manages product costs, coupons, categories, shipping zones', async () => {
    await L.assertSucceeds(L.setDoc(L.doc(admin(), 'product_costs/p1'), { costPrice: 40, updatedAt: L.serverTimestamp() }));
    await L.assertSucceeds(L.getDocs(L.collection(admin(), 'product_costs')));
    await L.assertSucceeds(L.setDoc(L.doc(admin(), 'coupons/c2'), { code: 'X', discount: 5, isActive: true }));
    await L.assertSucceeds(L.setDoc(L.doc(admin(), 'categories/c2'), { name: 'new', nameAr: 'جديد', isActive: true }));
    await L.assertSucceeds(L.setDoc(L.doc(admin(), 'shipping_zones/z2'), { name: 'Cairo', governorate: 'Cairo', fee: 60, isActive: true }));
  });
  await L.check('A8. admin promotes a customer and deactivates one', async () => {
    await L.assertSucceeds(L.updateDoc(L.doc(admin(), 'users/customer-uid'), { role: 'admin', updatedAt: L.serverTimestamp() }));
    await L.assertSucceeds(L.updateDoc(L.doc(admin(), 'users/customer-uid'), { role: 'user', isActive: false, updatedAt: L.serverTimestamp() }));
  });
  await L.check('A9. admin writes an expense with itself as createdBy', async () => {
    await L.assertSucceeds(L.setDoc(L.doc(admin(), 'expenses/e2'), {
      category: 'shipping', description: 'delivery', amount: 250, date: L.Timestamp.fromDate(new Date()),
      paymentMethod: 'cash', createdBy: 'admin-uid', createdAt: L.serverTimestamp(), isVoided: false,
    }));
  });
  await L.check('A10. admin login bootstrap: reads its own admins doc and stamps lastLoginAt', async () => {
    await L.assertSucceeds(L.getDoc(L.doc(admin(), 'admins/admin-uid')));
    await L.assertSucceeds(L.updateDoc(L.doc(admin(), 'admins/admin-uid'), { lastLoginAt: L.serverTimestamp() }));
  });
  await L.check('A11. an admin whose record is only users.role=admin still works (compat)', async () => {
    await L.assertSucceeds(L.getDocs(L.collection(roleOnlyAdmin(), 'orders')));
  });

  // ---------- customers with an account ----------
  await L.check('C1. a signed-in customer reads their own order but not someone else\'s', async () => {
    await L.assertSucceeds(L.getDoc(L.doc(customer(), 'orders/customer-order')));
    await L.assertFails(L.getDoc(L.doc(customer(), 'orders/existing-order')));
  });
  await L.check('C2. a signed-in customer reads their own profile only', async () => {
    await L.assertSucceeds(L.getDoc(L.doc(customer(), 'users/customer-uid')));
    await L.assertFails(L.getDoc(L.doc(customer(), 'users/admin-uid')));
  });

  const fails = L.report();
  await testEnv.cleanup();
  process.exit(fails ? 1 : 0);
})();
