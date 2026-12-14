import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:uuid/uuid.dart';
import '../../core/services/firebase_service.dart';
import '../../core/services/device_service.dart';
import '../models/order_model.dart';
import '../models/order_line_item_model.dart';
import '../models/payment_model.dart';
import '../models/shipping_address_model.dart';
import 'loyalty_points_repository.dart';
import 'coupon_repository.dart';

class OrderRepository {
  final FirebaseService _firebaseService;
  final LoyaltyPointsRepository? _loyaltyPointsRepository;
  final CouponRepository? _couponRepository;
  final _uuid = const Uuid();

  OrderRepository(
    this._firebaseService, {
    LoyaltyPointsRepository? loyaltyPointsRepository,
    CouponRepository? couponRepository,
  })  : _loyaltyPointsRepository = loyaltyPointsRepository,
        _couponRepository = couponRepository;

  CollectionReference get _ordersCollection =>
      _firebaseService.firestore.collection('orders');

  CollectionReference get _productsCollection =>
      _firebaseService.firestore.collection('products');

  /// Create order with atomic transaction
  /// Returns order or throws exception
  Future<OrderModel> createOrder({
    required ShippingAddressModel shippingAddress,
    required List<OrderLineItemModel> items,
    required PaymentModel payment,
    required double subtotal,
    required double totalDiscount,
    required double shippingFee,
    required double total,
    required String idempotencyKey,
    String? customerId,
    String? customerNotes,
    String? appliedCouponId, // ✨ معرف الكوبون المستخدم
  }) async {
    try {
      // Generate order number and tracking token
      final orderNumber = _generateOrderNumber();
      final trackingToken = _generateTrackingToken();
      final now = DateTime.now();

      // Create order model
      final order = OrderModel(
        orderNumber: orderNumber,
        customerId: customerId,
        shippingAddress: shippingAddress,
        items: items,
        payment: payment,
        status: OrderStatus.pending,
        subtotal: subtotal,
        totalDiscount: totalDiscount,
        shippingFee: shippingFee,
        total: total,
        customerNotes: customerNotes,
        trackingToken: trackingToken,
        idempotencyKey: idempotencyKey,
        createdAt: now,
        updatedAt: now,
        statusHistory: [
          OrderStatusHistory(
            status: OrderStatus.pending,
            timestamp: now,
            changedBy: 'system',
          ),
        ],
      );

      final orderDoc = _ordersCollection.doc(idempotencyKey);

      // 0. Idempotency pre-check.
      //    The order's document id IS the idempotency key, so a retry asks
      //    for the exact document it would have written. Guests may only ask
      //    "is this id free?" (the rules allow a read of a document that does
      //    not exist and deny reading an existing order back, so one
      //    customer's address and totals never leak to anyone holding an id).
      //    A denied read therefore means the order is already there: this is
      //    a retry, and the order we wrote a moment ago is the answer.
      try {
        final existingOrder = await orderDoc.get();
        if (existingOrder.exists) {
          _firebaseService.logger.w(
            'Duplicate order attempt: $idempotencyKey',
          );
          return OrderModel.fromFirestore(existingOrder);
        }
      } on FirebaseException catch (e) {
        if (e.code == 'permission-denied') {
          _firebaseService.logger.w(
            'Duplicate order attempt (already written): $idempotencyKey',
          );
          return order.copyWith(id: orderDoc.id);
        }
        rethrow;
      }

      // Execute transaction: create order + update stock
      final createdOrder = await _firebaseService.firestore
          .runTransaction<OrderModel>((transaction) async {
            // Re-read inside the transaction so two tabs cannot both write.
            final existingOrder = await transaction.get(orderDoc);
            if (existingOrder.exists) {
              _firebaseService.logger.w(
                'Duplicate order attempt: $idempotencyKey',
              );
              return OrderModel.fromFirestore(existingOrder);
            }

            // 1. Verify stock availability for all items
            final List<DocumentSnapshot> productSnapshots = [];
            
            for (final item in items) {
              final productDoc = _productsCollection.doc(item.productId);
              final productSnapshot = await transaction.get(productDoc);
              
              if (!productSnapshot.exists) {
                throw Exception('المنتج ${item.productName} غير موجود');
              }
              
              productSnapshots.add(productSnapshot);
              
              final productData = productSnapshot.data() as Map<String, dynamic>;
              final currentStock = productData['stock'] as int;

              if (currentStock < item.quantity) {
                throw Exception(
                  'المنتج ${item.productName} غير متوفر بالكمية المطلوبة. متوفر: $currentStock',
                );
              }
            }

            // 2. Create order document (id = idempotency key)
            transaction.set(orderDoc, order.toFirestore());

            // 3. Update stock for all items atomically
            for (int i = 0; i < items.length; i++) {
              final item = items[i];
              final productSnapshot = productSnapshots[i];
              final productDoc = _productsCollection.doc(item.productId);
              final productData = productSnapshot.data() as Map<String, dynamic>;
              
              // ✨ Check if this is a bundle product
              final isBundle = productData['isBundle'] ?? false;
              final bundleProductIds = productData['bundleProductIds'] as List?;
              
              if (isBundle && bundleProductIds != null && bundleProductIds.isNotEmpty) {
                // Bundle: خصم كل منتج في العرض المجمع
                for (final bundleProductId in bundleProductIds) {
                  final bundleItemDoc = _productsCollection.doc(bundleProductId);
                  transaction.update(bundleItemDoc, {
                    'stock': FieldValue.increment(-item.quantity),
                    'updatedAt': FieldValue.serverTimestamp(),
                  });
                }
              } else {
                // Regular product: خصم عادي
                transaction.update(productDoc, {
                  'stock': FieldValue.increment(-item.quantity),
                  'updatedAt': FieldValue.serverTimestamp(),
                });
              }
            }

            // Return order with ID
            return order.copyWith(id: orderDoc.id);
          });

      _firebaseService.logger.i('Order created: ${createdOrder.orderNumber}');
      
      // ✨ Mark coupon as used if applied
      if (appliedCouponId != null && _couponRepository != null) {
        try {
          final couponUsed = await _couponRepository!.useCoupon(
            appliedCouponId,
            createdOrder.id!,
          );
          if (couponUsed) {
            _firebaseService.logger.i('✅ Coupon $appliedCouponId marked as used');
          } else {
            _firebaseService.logger.w('⚠️ Failed to mark coupon as used');
          }
        } catch (e) {
          _firebaseService.logger.w('⚠️ Error marking coupon as used: $e');
          // Don't fail the order if coupon marking fails
        }
      }
      
      return createdOrder;
    } catch (e, stackTrace) {
      _firebaseService.logger.e('Failed to create order', error: e, stackTrace: stackTrace);
      print('❌ Order creation error: $e');
      print('❌ Stack trace: $stackTrace');
      rethrow;
    }
  }

  /// Get order by ID
  Future<OrderModel?> getOrderById(String orderId) async {
    try {
      final doc = await _ordersCollection.doc(orderId).get();
      if (!doc.exists) return null;
      return OrderModel.fromFirestore(doc);
    } catch (e) {
      _firebaseService.logger.e('Failed to get order', error: e);
      return null;
    }
  }

  /// Get order by tracking token (for guest orders)
  Future<OrderModel?> getOrderByTrackingToken(
    String trackingToken,
    String phoneNumber,
  ) async {
    try {
      final query = await _ordersCollection
          .where('trackingToken', isEqualTo: trackingToken)
          .limit(1)
          .get();

      if (query.docs.isEmpty) return null;

      final order = OrderModel.fromFirestore(query.docs.first);

      // Verify phone number matches
      if (order.shippingAddress.phoneNumber != phoneNumber) {
        _firebaseService.logger.w('Phone number mismatch for tracking token');
        return null;
      }

      return order;
    } catch (e) {
      _firebaseService.logger.e(
        'Failed to get order by tracking token',
        error: e,
      );
      return null;
    }
  }

  /// Get orders by customer ID
  Future<List<OrderModel>> getOrdersByCustomerId(String customerId) async {
    try {
      final query = await _ordersCollection
          .where('customerId', isEqualTo: customerId)
          .orderBy('createdAt', descending: true)
          .get();

      return query.docs.map((doc) => OrderModel.fromFirestore(doc)).toList();
    } catch (e) {
      _firebaseService.logger.e('Failed to get customer orders', error: e);
      return [];
    }
  }

  /// Get all orders (for admin)
  Future<List<OrderModel>> getAllOrders({
    OrderStatus? status,
    int limit = 50,
    DocumentSnapshot? startAfter,
  }) async {
    try {
      Query query = _ordersCollection.orderBy('createdAt', descending: true);

      if (status != null) {
        query = query.where('status', isEqualTo: status.name);
      }

      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      query = query.limit(limit);

      final snapshot = await query.get();
      return snapshot.docs.map((doc) => OrderModel.fromFirestore(doc)).toList();
    } catch (e) {
      _firebaseService.logger.e('Failed to get orders', error: e);
      return [];
    }
  }

  /// Update order status with history (+ loyalty points integration)
  Future<void> updateOrderStatus({
    required String orderId,
    required OrderStatus newStatus,
    String? changedBy,
    String? notes,
  }) async {
    try {
      final order = await getOrderById(orderId);
      if (order == null) {
        throw Exception('Order not found');
      }

      // Validate status transition
      if (!_isValidStatusTransition(order.status, newStatus)) {
        throw Exception(
          'لا يمكن تغيير الحالة من ${order.statusDisplay} إلى ${_getStatusDisplay(newStatus)}',
        );
      }

      final now = DateTime.now();
      final newHistory = OrderStatusHistory(
        status: newStatus,
        timestamp: now,
        changedBy: changedBy,
        notes: notes,
      );

      await _ordersCollection.doc(orderId).update({
        'status': newStatus.name,
        'updatedAt': Timestamp.fromDate(now),
        'statusHistory': FieldValue.arrayUnion([newHistory.toJson()]),
      });

      _firebaseService.logger.i(
        'Order $orderId status updated to ${newStatus.name}',
      );

      // ✨ Loyalty Points Integration
      await _handleLoyaltyPointsForStatusChange(
        orderId: orderId,
        order: order,
        newStatus: newStatus,
      );
    } catch (e) {
      _firebaseService.logger.e('Failed to update order status', error: e);
      rethrow;
    }
  }

  /// Cancel order (with stock restoration)
  Future<void> cancelOrder({
    required String orderId,
    String? changedBy,
    String? reason,
  }) async {
    try {
      final order = await getOrderById(orderId);
      if (order == null) {
        throw Exception('Order not found');
      }

      if (!order.canBeCancelled) {
        throw Exception('لا يمكن إلغاء هذا الطلب في حالته الحالية');
      }

      // Transaction: update order status + restore stock
      await _firebaseService.firestore.runTransaction((transaction) async {
        final orderDoc = _ordersCollection.doc(orderId);
        final now = DateTime.now();

        // Update order status
        final newHistory = OrderStatusHistory(
          status: OrderStatus.cancelled,
          timestamp: now,
          changedBy: changedBy,
          notes: reason,
        );

        transaction.update(orderDoc, {
          'status': OrderStatus.cancelled.name,
          'updatedAt': Timestamp.fromDate(now),
          'statusHistory': FieldValue.arrayUnion([newHistory.toJson()]),
        });

        // Restore stock
        for (final item in order.items) {
          final productDoc = _productsCollection.doc(item.productId);
          final productSnapshot = await transaction.get(productDoc);
          
          if (productSnapshot.exists) {
            final productData = productSnapshot.data() as Map<String, dynamic>;
            
            // ✨ Check if this is a bundle product
            final isBundle = productData['isBundle'] ?? false;
            final bundleProductIds = productData['bundleProductIds'] as List?;
            
            if (isBundle && bundleProductIds != null && bundleProductIds.isNotEmpty) {
              // Bundle: إرجاع كل منتج في العرض المجمع
              for (final bundleProductId in bundleProductIds) {
                final bundleItemDoc = _productsCollection.doc(bundleProductId);
                transaction.update(bundleItemDoc, {
                  'stock': FieldValue.increment(item.quantity),
                  'updatedAt': FieldValue.serverTimestamp(),
                });
              }
            } else {
              // Regular product: إرجاع عادي
              transaction.update(productDoc, {
                'stock': FieldValue.increment(item.quantity),
                'updatedAt': FieldValue.serverTimestamp(),
              });
            }
          }
        }
      });

      _firebaseService.logger.i('Order $orderId cancelled');
    } catch (e) {
      _firebaseService.logger.e('Failed to cancel order', error: e);
      rethrow;
    }
  }

  /// Update payment status
  Future<void> updatePaymentStatus({
    required String orderId,
    required PaymentStatus newStatus,
    String? transactionId,
    String? gatewayReference,
  }) async {
    try {
      final updateData = <String, dynamic>{
        'payment.status': newStatus.name,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (transactionId != null) {
        updateData['payment.transactionId'] = transactionId;
      }

      if (gatewayReference != null) {
        updateData['payment.gatewayReference'] = gatewayReference;
      }

      if (newStatus == PaymentStatus.paid) {
        updateData['payment.paidAt'] = FieldValue.serverTimestamp();
      }

      await _ordersCollection.doc(orderId).update(updateData);

      _firebaseService.logger.i(
        'Payment status updated for order $orderId: ${newStatus.name}',
      );
    } catch (e) {
      _firebaseService.logger.e('Failed to update payment status', error: e);
      rethrow;
    }
  }

  /// Update admin notes
  Future<void> updateAdminNotes(String orderId, String notes) async {
    try {
      await _ordersCollection.doc(orderId).update({
        'adminNotes': notes,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      _firebaseService.logger.e('Failed to update admin notes', error: e);
      rethrow;
    }
  }

  /// Search orders by order number or customer info
  Future<List<OrderModel>> searchOrders(String query) async {
    try {
      // Search by order number
      final orderNumberQuery = await _ordersCollection
          .where('orderNumber', isGreaterThanOrEqualTo: query)
          .where('orderNumber', isLessThanOrEqualTo: '$query\uf8ff')
          .limit(20)
          .get();

      return orderNumberQuery.docs
          .map((doc) => OrderModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      _firebaseService.logger.e('Failed to search orders', error: e);
      return [];
    }
  }

  // Helper: Generate order number (format: ORD-YYYYMMDD-XXXX)
  String _generateOrderNumber() {
    final now = DateTime.now();
    final dateStr =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    final random = _uuid.v4().substring(0, 4).toUpperCase();
    return 'ORD-$dateStr-$random';
  }

  // Helper: Generate tracking token (UUID)
  String _generateTrackingToken() {
    return _uuid.v4();
  }

  // Helper: Validate status transitions
  bool _isValidStatusTransition(OrderStatus current, OrderStatus next) {
    const transitions = {
      OrderStatus.pending: [OrderStatus.confirmed, OrderStatus.cancelled],
      OrderStatus.confirmed: [OrderStatus.preparing, OrderStatus.cancelled],
      OrderStatus.preparing: [OrderStatus.shipped, OrderStatus.cancelled],
      OrderStatus.shipped: [OrderStatus.delivered, OrderStatus.returned],
      OrderStatus.delivered: [
        OrderStatus.returned,
        OrderStatus.partiallyReturned,
      ],
    };

    return transitions[current]?.contains(next) ?? false;
  }

  String _getStatusDisplay(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'قيد الانتظار';
      case OrderStatus.confirmed:
        return 'تم التأكيد';
      case OrderStatus.preparing:
        return 'قيد التحضير';
      case OrderStatus.shipped:
        return 'تم الشحن';
      case OrderStatus.delivered:
        return 'تم التوصيل';
      case OrderStatus.cancelled:
        return 'ملغي';
      case OrderStatus.returned:
        return 'مرتجع';
      case OrderStatus.partiallyReturned:
        return 'مرتجع جزئياً';
    }
  }

  /// Handle loyalty points when order status changes
  Future<void> _handleLoyaltyPointsForStatusChange({
    required String orderId,
    required OrderModel order,
    required OrderStatus newStatus,
  }) async {
    if (_loyaltyPointsRepository == null) return;

    try {
      // Add points when delivered
      if (newStatus == OrderStatus.delivered) {
        await _loyaltyPointsRepository!.addPointsForOrder(
          orderId: orderId,
          orderAmount: order.total,
        );
        _firebaseService.logger.i('✅ Added loyalty points for order $orderId');
      }
      
      // Remove points when returned
      else if (newStatus == OrderStatus.returned) {
        await _loyaltyPointsRepository!.removePointsForOrder(orderId);
        _firebaseService.logger.i('✅ Removed loyalty points for order $orderId');
      }
    } catch (e) {
      // Log but don't fail the order status update
      _firebaseService.logger.w('Failed to update loyalty points: $e');
    }
  }
}
