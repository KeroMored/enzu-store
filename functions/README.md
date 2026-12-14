# Cloud Functions — Enzo Store

`createOrder` is the only way an order gets created. The browser sends what
the customer wants to buy plus the totals it displayed; the function prices
the cart from Firestore, takes the shipping fee from `shipping_zones`, and
writes the order and the stock decrements in one transaction.

## What the function owns

- **Prices and totals.** The stored `price` of each product is the only
  price. `subtotal`, the shipping fee and `total` are computed on the server.
  If the server total differs from the total the app showed the customer by
  more than 0.01 EGP, the call fails with `price-changed` and the app tells
  the customer the prices changed. Nothing is written.
- **Stock.** Stock is decremented for every line, and for the component
  products of a bundle, in the same transaction as the order. A line whose
  quantity exceeds the stock on hand fails with `out-of-stock`.
- **Idempotency.** The order document id is the client's `idempotencyKey`. A
  replay finds the existing document and returns it without touching stock.
- **Validation.** Empty cart, more than 50 lines, non-positive or fractional
  quantities, a missing or malformed address, and a missing idempotency key
  are all rejected with `invalid-argument` and a stable `details.code`.

## Error codes

The function puts a machine code in `details.code`; `OrderRepository` maps
them to Arabic messages for the customer.

| code | meaning |
| --- | --- |
| `empty-cart` | no lines in the request |
| `too-many-items` | more than 50 lines |
| `invalid-quantity` | quantity is not a positive whole number |
| `invalid-item` | a line is malformed (missing `productId`, bad `selectedVariant`) |
| `invalid-shipping-address` | a required address field is missing or malformed |
| `missing-idempotency-key` / `invalid-idempotency-key` | bad key |
| `invalid-totals` | `subtotal`, `shippingFee` or `total` is not a number |
| `discount-not-supported` | the client sent a discount; coupons are not verified server-side yet |
| `invalid-customer` | `customerId` is not the signed-in account |
| `product-not-found` | a product (or a bundle component) no longer exists |
| `product-unavailable` | the product is not for sale |
| `out-of-stock` | quantity above the stock on hand |
| `price-changed` | the server total does not match the total shown to the customer |

## Local run

```bash
cd functions && npm install
cd .. && npx firebase emulators:start --only functions,firestore
```

The emulator tests live in `tools/functions-tests` and cover the whole flow
(happy path, idempotent replay, tampered price, out of stock, bundles, input
validation, and the rules):

```bash
cd tools/functions-tests && npm install
cd ../.. && tools/functions-tests/node_modules/.bin/firebase emulators:exec \
  --config firebase.emulator-tests.json --only firestore,functions \
  --project demo-enzu "node tools/functions-tests/e2e.js"
```

## Deploying

Cloud Functions require the **Blaze** (pay-as-you-go) plan. The Spark plan
cannot deploy functions at all. The function is small and stays inside the
free monthly invocation grant at this store's volume, but a billing account
must be attached to `quiz-d728a` first.

Deploy order (rules first, then functions, then hosting) is in the pull
request that added this directory.
