#!/usr/bin/env node
/**
 * Moves every product's cost price off the public product document.
 *
 * Product documents are readable by anyone (guests need them to browse and to
 * check out), so a costPrice field on them leaks the shop's margin. Cost
 * prices now live in product_costs/{productId}, which only an admin can read.
 *
 * Run this once after the new rules are deployed, with the Admin SDK and a
 * service account for the project:
 *
 *   npm install firebase-admin
 *   export GOOGLE_APPLICATION_CREDENTIALS=/path/to/serviceAccountKey.json
 *   node tools/migrate-cost-prices.js --project quiz-d728a --dry-run
 *   node tools/migrate-cost-prices.js --project quiz-d728a
 *
 * --dry-run prints what would change and writes nothing.
 */

const admin = require('firebase-admin');

const args = process.argv.slice(2);
const projectId = valueOf('--project') || 'quiz-d728a';
const dryRun = args.includes('--dry-run');

function valueOf(flag) {
  const i = args.indexOf(flag);
  return i >= 0 ? args[i + 1] : null;
}

async function main() {
  admin.initializeApp({ projectId });
  const db = admin.firestore();
  const FieldValue = admin.firestore.FieldValue;

  const products = await db.collection('products').get();
  let moved = 0;
  let skipped = 0;

  for (const doc of products.docs) {
    const data = doc.data();
    if (!Object.prototype.hasOwnProperty.call(data, 'costPrice')) {
      skipped++;
      continue;
    }
    const cost = data.costPrice;
    if (typeof cost === 'number' && cost > 0) {
      console.log(`product ${doc.id}: costPrice ${cost} -> product_costs/${doc.id}`);
      if (!dryRun) {
        await db.collection('product_costs').doc(doc.id).set(
          { costPrice: cost, updatedAt: FieldValue.serverTimestamp() },
          { merge: true },
        );
      }
    } else {
      console.log(`product ${doc.id}: costPrice ${JSON.stringify(cost)} dropped (not a usable number)`);
    }
    if (!dryRun) {
      await doc.ref.update({ costPrice: FieldValue.delete() });
    }
    moved++;
  }

  console.log(
    `${dryRun ? '[dry run] ' : ''}${moved} product document(s) cleaned, ${skipped} already clean, ${products.size} total.`,
  );
}

main().catch((error) => {
  console.error('migration failed:', error);
  process.exit(1);
});
