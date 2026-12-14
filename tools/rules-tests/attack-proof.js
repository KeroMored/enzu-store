// Proves the holes in the CURRENT firestore.rules (expects every attack to SUCCEED).
const L = require('./lib');

(async () => {
  const testEnv = await L.setup();
  await L.seed(testEnv);

  const guest = () => testEnv.unauthenticatedContext().firestore();
  const attacker = () => testEnv.authenticatedContext('new-uid', { email: 'new@enzu.store' }).firestore();

  // --- Section A: read leaks, nothing destroyed ---
  await L.check('1. a guest reads costPrice straight off a product document', async () => {
    const snap = await L.assertSucceeds(L.getDoc(L.doc(guest(), 'products/legacy')));
    if (!snap.exists()) throw new Error('product missing');
    if (snap.data().costPrice === undefined) throw new Error('costPrice not exposed');
    console.log('     leaked costPrice =', snap.data().costPrice);
  });

  await L.check('2. a guest reads any order by document id', async () => {
    await L.assertSucceeds(L.getDoc(L.doc(guest(), 'orders/existing-order')));
  });

  await L.check('3. a guest drains stock in repeated writes (5 per write)', async () => {
    for (let i = 0; i < 2; i++) {
      await L.assertSucceeds(L.updateDoc(L.doc(guest(), 'products/p1'), { stock: 5 - i * 3, updatedAt: L.serverTimestamp() }));
    }
  });

  await L.check('4. a guest CANNOT list orders (already closed)', async () => {
    await L.assertFails(L.getDocs(L.collection(guest(), 'orders')));
  });

  await L.check('5. a guest CANNOT read users (already closed)', async () => {
    await L.assertFails(L.getDocs(L.collection(guest(), 'users')));
  });

  await L.check('6. an admin with only an admins/{uid} doc (users.role=user) can list orders', async () => {
    const db = testEnv.authenticatedContext('admins-only-uid').firestore();
    await L.assertSucceeds(L.getDocs(L.collection(db, 'orders')));
  });

  // --- Section B: self-registration -> admin -> everything ---
  await L.check('7. self-registered user writes their own users/{uid} doc with role=admin', async () => {
    await L.assertSucceeds(L.setDoc(L.doc(attacker(), 'users/new-uid'), L.userDoc('admin')));
  });

  await L.check('8. that account can then LIST every order (customers, addresses, totals)', async () => {
    await L.assertSucceeds(L.getDocs(L.collection(attacker(), 'orders')));
  });

  await L.check('9. that account can then read settings', async () => {
    await L.assertSucceeds(L.getDoc(L.doc(attacker(), 'settings/app_settings')));
  });

  await L.check('10. that account can then read expenses (money)', async () => {
    await L.assertSucceeds(L.getDocs(L.collection(attacker(), 'expenses')));
  });

  await L.check('11. that account can then read coupons', async () => {
    await L.assertSucceeds(L.getDocs(L.collection(attacker(), 'coupons')));
  });

  await L.check('12. that account can then rewrite a product price', async () => {
    const db = attacker();
    const snap = await L.getDoc(L.doc(db, 'products/p1'));
    const data = snap.data();
    data.price = 1;
    data.costPrice = 0.5;
    await L.assertSucceeds(L.setDoc(L.doc(db, 'products/p1'), data));
  });

  await L.check('13. that account can then delete a product (isSuperAdmin)', async () => {
    await L.assertSucceeds(L.deleteDoc(L.doc(attacker(), 'products/p1')));
  });

  // --- Section C: the guest path the shop needs ---
  await L.seed(testEnv);
  await L.check('14. guest checkout transaction still works (order + stock in one commit)', async () => {
    await L.assertSucceeds(L.guestPlaceOrder(guest(), 'order-uuid-2', 1));
  });
  await L.check('15. a guest browses the shop grid (active + in-stock list)', async () => {
    await L.assertSucceeds(L.getDocs(L.query(L.collection(guest(), 'products'), L.where('isActive', '==', true), L.where('stock', '>', 0))));
  });
  await L.check('16a. a guest reads a shipping zone', async () => {
    await L.assertSucceeds(L.getDoc(L.doc(guest(), 'shipping_zones/z1')));
  });
  await L.check('16b. a guest lists active categories', async () => {
    await L.assertSucceeds(L.getDocs(L.query(L.collection(guest(), 'categories'), L.where('isActive', '==', true))));
  });

  const fails = L.report();
  await testEnv.cleanup();
  process.exit(fails ? 1 : 0);
})();
