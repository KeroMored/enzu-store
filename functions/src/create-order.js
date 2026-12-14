'use strict';

/**
 * createOrder — the only place an order can be created.
 *
 * The client sends what it wants to buy and the totals it showed the
 * customer. The server re-reads every product, prices the cart from the
 * stored prices, takes the shipping fee from shipping_zones, and writes the
 * order and the stock decrements in one transaction. Any price the client
 * sent is ignored; a mismatch between the client's displayed total and the
 * server's total is reported as `price-changed` instead of charging
 * something the customer did not see.
 */

const { onCall, HttpsError } = require('firebase-functions/v2/https');
const { getFirestore, Timestamp } = require('firebase-admin/firestore');
const crypto = require('crypto');

const MAX_ITEMS = 50;
const MAX_QUANTITY_PER_LINE = 1000;
const MAX_NOTES_LENGTH = 500;
const DEFAULT_SHIPPING_FEE = 50;
const CURRENCY = 'EGP';
const PRICE_TOLERANCE = 0.01;

/** Throw a callable error carrying a stable, translatable `code`. */
function fail(httpsCode, appCode, message, extra) {
  throw new HttpsError(
    httpsCode,
    message,
    Object.assign({ code: appCode }, extra || {}),
  );
}

function isPlainObject(value) {
  return (
    value !== null &&
    typeof value === 'object' &&
    !Array.isArray(value) &&
    !(value instanceof Timestamp)
  );
}

function asString(value) {
  return typeof value === 'string' ? value.trim() : '';
}

function asNumber(value) {
  return typeof value === 'number' && Number.isFinite(value) ? value : null;
}

function round2(value) {
  return Math.round(value * 100) / 100;
}

function validateShippingAddress(raw) {
  if (!isPlainObject(raw)) {
    fail(
      'invalid-argument',
      'invalid-shipping-address',
      'shippingAddress is missing or is not an object.',
      { field: 'shippingAddress' },
    );
  }

  const fullName = asString(raw.fullName);
  if (!fullName || fullName.length > 100) {
    fail(
      'invalid-argument',
      'invalid-shipping-address',
      'shippingAddress.fullName is missing or too long.',
      { field: 'fullName' },
    );
  }

  const phoneNumber = asString(raw.phoneNumber).replace(/[\s-]/g, '');
  if (!/^\+?[0-9]{8,15}$/.test(phoneNumber)) {
    fail(
      'invalid-argument',
      'invalid-shipping-address',
      'shippingAddress.phoneNumber is missing or malformed.',
      { field: 'phoneNumber' },
    );
  }

  const governorate = asString(raw.governorate);
  if (!governorate || governorate.length > 100) {
    fail(
      'invalid-argument',
      'invalid-shipping-address',
      'shippingAddress.governorate is missing or too long.',
      { field: 'governorate' },
    );
  }

  const detailedAddress = asString(raw.detailedAddress);
  if (!detailedAddress || detailedAddress.length > 300) {
    fail(
      'invalid-argument',
      'invalid-shipping-address',
      'shippingAddress.detailedAddress is missing or too long.',
      { field: 'detailedAddress' },
    );
  }

  let secondaryPhone = null;
  if (raw.secondaryPhone !== undefined && raw.secondaryPhone !== null) {
    const cleaned = asString(raw.secondaryPhone).replace(/[\s-]/g, '');
    if (cleaned) {
      if (!/^\+?[0-9]{8,15}$/.test(cleaned)) {
        fail(
          'invalid-argument',
          'invalid-shipping-address',
          'shippingAddress.secondaryPhone is malformed.',
          { field: 'secondaryPhone' },
        );
      }
      secondaryPhone = cleaned;
    }
  }

  const cityOrArea = asString(raw.cityOrArea);
  if (cityOrArea.length > 100) {
    fail(
      'invalid-argument',
      'invalid-shipping-address',
      'shippingAddress.cityOrArea is too long.',
      { field: 'cityOrArea' },
    );
  }

  let deliveryInstructions = null;
  if (raw.deliveryInstructions !== undefined && raw.deliveryInstructions !== null) {
    const cleaned = asString(raw.deliveryInstructions);
    if (cleaned.length > 300) {
      fail(
        'invalid-argument',
        'invalid-shipping-address',
        'shippingAddress.deliveryInstructions is too long.',
        { field: 'deliveryInstructions' },
      );
    }
    deliveryInstructions = cleaned || null;
  }

  const countryCode = asString(raw.countryCode) || 'EG';
  if (!/^[A-Za-z]{2}$/.test(countryCode)) {
    fail(
      'invalid-argument',
      'invalid-shipping-address',
      'shippingAddress.countryCode must be a two-letter country code.',
      { field: 'countryCode' },
    );
  }

  return {
    fullName,
    phoneNumber,
    secondaryPhone,
    governorate,
    cityOrArea,
    detailedAddress,
    deliveryInstructions,
    countryCode: countryCode.toUpperCase(),
  };
}

function validateItems(rawItems) {
  if (!Array.isArray(rawItems) || rawItems.length === 0) {
    fail('invalid-argument', 'empty-cart', 'The cart is empty.', {
      field: 'items',
    });
  }
  if (rawItems.length > MAX_ITEMS) {
    fail(
      'invalid-argument',
      'too-many-items',
      `An order can hold at most ${MAX_ITEMS} lines.`,
      { field: 'items', max: MAX_ITEMS, received: rawItems.length },
    );
  }

  return rawItems.map((raw, index) => {
    if (!isPlainObject(raw)) {
      fail('invalid-argument', 'invalid-item', 'An item is not an object.', {
        index,
      });
    }

    const productId = asString(raw.productId);
    if (!productId || productId.length > 200) {
      fail(
        'invalid-argument',
        'invalid-item',
        'An item is missing productId.',
        { index, field: 'productId' },
      );
    }

    const quantity = raw.quantity;
    if (
      typeof quantity !== 'number' ||
      !Number.isInteger(quantity) ||
      quantity <= 0 ||
      quantity > MAX_QUANTITY_PER_LINE
    ) {
      fail(
        'invalid-argument',
        'invalid-quantity',
        'An item has a quantity that is not a positive whole number.',
        { index, field: 'quantity', quantity: quantity === undefined ? null : quantity },
      );
    }

    let selectedVariant = null;
    if (raw.selectedVariant !== undefined && raw.selectedVariant !== null) {
      if (typeof raw.selectedVariant !== 'string') {
        fail(
          'invalid-argument',
          'invalid-item',
          'selectedVariant must be a string.',
          { index, field: 'selectedVariant' },
        );
      }
      const cleaned = raw.selectedVariant.trim();
      if (cleaned.length > 100) {
        fail(
          'invalid-argument',
          'invalid-item',
          'selectedVariant is too long.',
          { index, field: 'selectedVariant' },
        );
      }
      selectedVariant = cleaned || null;
    }

    return { productId, quantity, selectedVariant };
  });
}

function validateIdempotencyKey(raw) {
  const key = asString(raw);
  if (!key) {
    fail(
      'invalid-argument',
      'missing-idempotency-key',
      'idempotencyKey is required.',
      { field: 'idempotencyKey' },
    );
  }
  if (!/^[A-Za-z0-9_-]{8,128}$/.test(key)) {
    fail(
      'invalid-argument',
      'invalid-idempotency-key',
      'idempotencyKey must be 8-128 characters of A-Z, a-z, 0-9, "-" or "_".',
      { field: 'idempotencyKey' },
    );
  }
  return key;
}

function generateOrderNumber(now) {
  const parts = new Intl.DateTimeFormat('en-CA', {
    timeZone: 'Africa/Cairo',
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
  }).format(now.toDate());
  const datePart = parts.replace(/-/g, '');
  const randomPart = crypto.randomBytes(2).toString('hex').toUpperCase();
  return `ORD-${datePart}-${randomPart}`;
}

function toIso(value) {
  if (value === null || value === undefined) return null;
  if (value instanceof Timestamp) return value.toDate().toISOString();
  if (value instanceof Date) return value.toISOString();
  if (typeof value.toDate === 'function') return value.toDate().toISOString();
  return value;
}

/** The document as Firestore holds it, with timestamps as ISO strings. */
function serializeOrder(id, data) {
  return Object.assign({}, data, {
    id,
    createdAt: toIso(data.createdAt),
    updatedAt: toIso(data.updatedAt),
    statusHistory: (Array.isArray(data.statusHistory)
      ? data.statusHistory
      : []
    ).map((entry) =>
      Object.assign({}, entry, { timestamp: toIso(entry.timestamp) }),
    ),
  });
}

/** Shipping fee for a governorate from the active shipping_zones documents. */
function shippingFeeFor(zoneDocs, governorate) {
  for (const zone of zoneDocs) {
    const data = zone.data() || {};
    const governorates = Array.isArray(data.governorates)
      ? data.governorates
      : typeof data.governorate === 'string'
        ? [data.governorate]
        : [];
    if (!governorates.includes(governorate)) continue;
    const fee =
      asNumber(data.shippingFee) !== null
        ? asNumber(data.shippingFee)
        : asNumber(data.fee);
    if (fee !== null && fee >= 0) return fee;
  }
  // Mirrors the app: a governorate with no configured zone pays the default.
  return DEFAULT_SHIPPING_FEE;
}

async function handleCreateOrder(request) {
  const payload = isPlainObject(request.data) ? request.data : {};

  const idempotencyKey = validateIdempotencyKey(payload.idempotencyKey);
  const lines = validateItems(payload.items);
  const shippingAddress = validateShippingAddress(payload.shippingAddress);

  const clientSubtotal = asNumber(payload.subtotal);
  const clientShippingFee = asNumber(payload.shippingFee);
  const clientTotal = asNumber(payload.total);
  const clientDiscount =
    payload.totalDiscount === undefined || payload.totalDiscount === null
      ? 0
      : asNumber(payload.totalDiscount);

  if (
    clientSubtotal === null ||
    clientShippingFee === null ||
    clientTotal === null ||
    clientDiscount === null ||
    clientSubtotal < 0 ||
    clientShippingFee < 0 ||
    clientTotal < 0 ||
    clientDiscount < 0
  ) {
    fail(
      'invalid-argument',
      'invalid-totals',
      'subtotal, shippingFee and total must be non-negative numbers.',
      { field: 'totals' },
    );
  }

  // Coupons are not verified server-side yet, so a client-side discount
  // cannot be trusted. Refuse it instead of quietly charging the full price.
  if (clientDiscount > 0) {
    fail(
      'failed-precondition',
      'discount-not-supported',
      'Discounts are not supported by createOrder yet.',
      { totalDiscount: clientDiscount },
    );
  }

  const customerNotes =
    payload.customerNotes === undefined || payload.customerNotes === null
      ? null
      : asString(payload.customerNotes);
  if (customerNotes && customerNotes.length > MAX_NOTES_LENGTH) {
    fail(
      'invalid-argument',
      'invalid-notes',
      `customerNotes must be at most ${MAX_NOTES_LENGTH} characters.`,
      { field: 'customerNotes' },
    );
  }

  // The signed-in caller is the only customer an order can belong to.
  const authUid = request.auth && request.auth.uid ? request.auth.uid : null;
  const claimedCustomerId =
    payload.customerId === undefined || payload.customerId === null
      ? null
      : asString(payload.customerId);
  if (claimedCustomerId && (!authUid || claimedCustomerId !== authUid)) {
    fail(
      'permission-denied',
      'invalid-customer',
      'customerId does not match the signed-in account.',
      { field: 'customerId' },
    );
  }
  const customerId = authUid;

  const db = getFirestore();
  const productsCollection = db.collection('products');
  const orderRef = db.collection('orders').doc(idempotencyKey);

  const result = await db.runTransaction(async (tx) => {
    // Idempotency: the order document id IS the key. A replay finds the
    // order already there and gets it back without touching stock again.
    const existing = await tx.get(orderRef);
    if (existing.exists) {
      return { id: existing.id, data: existing.data(), duplicate: true };
    }

    // --- reads (all reads happen before any write) ---
    const productIds = Array.from(new Set(lines.map((line) => line.productId)));
    const products = new Map();
    for (const productId of productIds) {
      products.set(productId, await tx.get(productsCollection.doc(productId)));
    }

    const componentIds = new Set();
    for (const productId of productIds) {
      const snapshot = products.get(productId);
      if (!snapshot.exists) continue;
      const data = snapshot.data() || {};
      if (data.isBundle === true && Array.isArray(data.bundleProductIds)) {
        for (const componentId of data.bundleProductIds) {
          if (typeof componentId === 'string' && !products.has(componentId)) {
            componentIds.add(componentId);
          }
        }
      }
    }
    for (const componentId of componentIds) {
      products.set(
        componentId,
        await tx.get(productsCollection.doc(componentId)),
      );
    }

    const zoneSnapshot = await tx.get(
      db.collection('shipping_zones').where('isActive', '==', true),
    );

    // --- price the cart from the stored products ---
    let subtotal = 0;
    const items = lines.map((line) => {
      const snapshot = products.get(line.productId);
      if (!snapshot || !snapshot.exists) {
        fail(
          'failed-precondition',
          'product-not-found',
          'A product in the cart no longer exists.',
          { productId: line.productId },
        );
      }
      const data = snapshot.data() || {};
      if (data.isActive === false) {
        fail(
          'failed-precondition',
          'product-unavailable',
          'A product in the cart is no longer for sale.',
          {
            productId: line.productId,
            productName: asString(data.nameAr) || asString(data.name),
          },
        );
      }
      const unitPrice = asNumber(data.price);
      if (unitPrice === null || unitPrice < 0) {
        fail(
          'failed-precondition',
          'product-unavailable',
          'A product in the cart has no valid price.',
          { productId: line.productId },
        );
      }
      subtotal += unitPrice * line.quantity;
      const images = Array.isArray(data.images) ? data.images : [];
      return {
        productId: line.productId,
        productName: asString(data.name),
        productNameAr: asString(data.nameAr) || null,
        sku: asString(data.sku) || line.productId,
        selectedVariant: line.selectedVariant,
        quantity: line.quantity,
        unitPrice: round2(unitPrice),
        imageUrl: images.length ? String(images[0]) : null,
        discount: 0,
        // No unitCost: cost prices are admin-only and are joined from
        // product_costs in the admin reports.
      };
    });
    subtotal = round2(subtotal);

    // --- stock to take, per product (bundle components included) ---
    const deltas = new Map();
    for (const line of lines) {
      const data = products.get(line.productId).data() || {};
      const isBundle =
        data.isBundle === true &&
        Array.isArray(data.bundleProductIds) &&
        data.bundleProductIds.length > 0;
      if (isBundle) {
        for (const componentId of data.bundleProductIds) {
          if (typeof componentId !== 'string') continue;
          const component = products.get(componentId);
          if (!component || !component.exists) {
            fail(
              'failed-precondition',
              'product-not-found',
              'A product inside a bundle no longer exists.',
              { productId: componentId, bundleId: line.productId },
            );
          }
          deltas.set(
            componentId,
            (deltas.get(componentId) || 0) + line.quantity,
          );
        }
      }
      deltas.set(
        line.productId,
        (deltas.get(line.productId) || 0) + line.quantity,
      );
    }

    for (const [productId, delta] of deltas) {
      const data = products.get(productId).data() || {};
      const stock = asNumber(data.stock) === null ? 0 : data.stock;
      if (stock < delta) {
        fail(
          'failed-precondition',
          'out-of-stock',
          'A product does not have enough stock for this order.',
          {
            productId,
            productName: asString(data.nameAr) || asString(data.name),
            available: stock,
            requested: delta,
          },
        );
      }
    }

    // --- totals ---
    const shippingFee = round2(shippingFeeFor(zoneSnapshot.docs, shippingAddress.governorate));
    const total = round2(subtotal + shippingFee);

    if (
      Math.abs(subtotal - clientSubtotal) > PRICE_TOLERANCE ||
      Math.abs(shippingFee - clientShippingFee) > PRICE_TOLERANCE ||
      Math.abs(total - clientTotal) > PRICE_TOLERANCE
    ) {
      fail(
        'failed-precondition',
        'price-changed',
        'Prices changed since the cart was displayed.',
        {
          subtotal,
          shippingFee,
          total,
          clientSubtotal,
          clientShippingFee,
          clientTotal,
        },
      );
    }

    // --- write the order and the stock in the same transaction ---
    const now = Timestamp.now();
    const orderData = {
      orderNumber: generateOrderNumber(now),
      customerId: customerId,
      shippingAddress: shippingAddress,
      items: items,
      payment: {
        method: 'cashOnDelivery',
        status: 'pending',
        amount: total,
        currency: CURRENCY,
        transactionId: null,
        gatewayReference: null,
        paidAt: null,
        metadata: null,
      },
      status: 'pending',
      subtotal: subtotal,
      totalDiscount: 0,
      shippingFee: shippingFee,
      total: total,
      currency: CURRENCY,
      customerNotes: customerNotes,
      adminNotes: null,
      trackingToken: crypto.randomUUID(),
      idempotencyKey: idempotencyKey,
      createdAt: now,
      updatedAt: now,
      statusHistory: [
        { status: 'pending', timestamp: now, changedBy: 'system', notes: null },
      ],
    };

    tx.set(orderRef, orderData);
    for (const [productId, delta] of deltas) {
      const stock = asNumber(products.get(productId).data().stock) === null
        ? 0
        : products.get(productId).data().stock;
      tx.update(productsCollection.doc(productId), {
        stock: stock - delta,
        updatedAt: now,
      });
    }

    return { id: idempotencyKey, data: orderData, duplicate: false };
  });

  return {
    order: serializeOrder(result.id, result.data),
    duplicate: result.duplicate,
  };
}

exports.createOrder = onCall({ enforceAppCheck: false }, handleCreateOrder);
