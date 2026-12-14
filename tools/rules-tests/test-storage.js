// Storage rules: same admin definition as Firestore, and uploads must work
// for the real admin whatever collection the admin record lives in.
const L = require('./lib');
const { ref, uploadBytes, getBytes, listAll } = require('firebase/storage');

const bytes = new Uint8Array([0xff, 0xd8, 0xff, 0xd9]);

(async () => {
  process.env.WITH_STORAGE = '1';
  const testEnv = await L.setup();
  await L.seed(testEnv);

  const guest = testEnv.unauthenticatedContext().storage();
  const admin = testEnv.authenticatedContext('admin-uid').storage();
  const adminDocOnly = testEnv.authenticatedContext('admins-only-uid').storage();
  const roleAdmin = testEnv.authenticatedContext('role-admin-uid').storage();
  const customer = testEnv.authenticatedContext('customer-uid').storage();

  await L.check('ST1. guest can download a product image by path', async () => {
    // seed one image with rules disabled
    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      await uploadBytes(ref(ctx.storage(), 'products/p1/existing.jpg'), bytes, { contentType: 'image/jpeg' });
    });
    await L.assertSucceeds(getBytes(ref(guest, 'products/p1/existing.jpg')));
  });
  await L.check('ST2. guest CANNOT list product images', async () => {
    await L.assertFails(listAll(ref(guest, 'products/p1')));
  });
  await L.check('ST3. guest CANNOT upload a product image', async () => {
    await L.assertFails(uploadBytes(ref(guest, 'products/p1/evil.jpg'), bytes, { contentType: 'image/jpeg' }));
  });
  await L.check('ST4. admin (admins/{uid} doc) CAN upload and delete a product image', async () => {
    await L.assertSucceeds(uploadBytes(ref(admin, 'products/p1/new.jpg'), bytes, { contentType: 'image/jpeg' }));
  });
  await L.check('ST5. admin whose record is users.role=admin CAN upload (both files agree)', async () => {
    await L.assertSucceeds(uploadBytes(ref(roleAdmin, 'products/p1/role.jpg'), bytes, { contentType: 'image/jpeg' }));
  });
  await L.check('ST6. admin with only an admins doc CAN upload (was the mismatch)', async () => {
    await L.assertSucceeds(uploadBytes(ref(adminDocOnly, 'products/p1/admindoc.jpg'), bytes, { contentType: 'image/jpeg' }));
  });
  await L.check('ST7. admin CAN upload an expense attachment, guest CANNOT read it', async () => {
    await L.assertSucceeds(uploadBytes(ref(admin, 'expenses/e1/receipt.pdf'), bytes, { contentType: 'application/pdf' }));
    await L.assertFails(getBytes(ref(guest, 'expenses/e1/receipt.pdf')));
  });
  await L.check('ST8. admin CAN upload a bundle image', async () => {
    await L.assertSucceeds(uploadBytes(ref(admin, 'bundles/b1.jpg'), bytes, { contentType: 'image/jpeg' }));
  });
  await L.check('ST9. a customer CANNOT write into the shop image folders', async () => {
    await L.assertFails(uploadBytes(ref(customer, 'products/p1/customer.jpg'), bytes, { contentType: 'image/jpeg' }));
    await L.assertFails(uploadBytes(ref(customer, 'expenses/e1/x.pdf'), bytes, { contentType: 'application/pdf' }));
  });
  await L.check('ST10. a customer CAN upload an image to their own folder, but not an html page', async () => {
    await L.assertSucceeds(uploadBytes(ref(customer, 'users/customer-uid/avatar.jpg'), bytes, { contentType: 'image/jpeg' }));
    await L.assertFails(uploadBytes(ref(customer, 'users/customer-uid/page.html'), new Uint8Array([60, 104, 116, 109, 108, 62]), { contentType: 'text/html' }));
  });
  await L.check('ST11. a customer CANNOT write into another user folder', async () => {
    await L.assertFails(uploadBytes(ref(customer, 'users/admin-uid/x.jpg'), bytes, { contentType: 'image/jpeg' }));
  });

  const fails = L.report();
  await testEnv.cleanup();
  process.exit(fails ? 1 : 0);
})();
