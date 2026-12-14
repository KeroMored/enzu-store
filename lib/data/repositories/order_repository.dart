import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../core/errors/exceptions.dart';
import '../../core/services/firebase_service.dart';
import '../../core/services/device_service.dart';
import '../models/order_model.dart';
import '../models/order_line_item_model.dart';
import '../models/payment_model.dart';
import '../models/shipping_address_model.dart';
import 'loyalty_points_repository.dart';
import 'coupon_repository.dart';

/// Arabic messages for the `createOrder` function's error codes.
///
/// The function reports a stable code in `details.code` (for example
/// `price-changed`), so the app can say what happened instead of showing a
/// raw Firebase error.
const Map<String, String> _createOrderErrorMessages = {
  'empty-cart': 'السلة فارغة. أضف منتجات قبل إتمام الطلب.',
  'too-many-items': 'عدد المنتجات في الطلب أكبر من الحد المسموح (50 منتج).',
  'invalid-quantity': 'الكمية المطلوبة غير صحيحة. عدّلها وحاول مرة أخرى.',
  'invalid-item': 'أحد المنتجات في السلة غير صحيح. احذفه وأضفه مرة أخرى.',
  'invalid-notes': 'الملاحظات طويلة جداً. اختصرها وحاول مرة أخرى.',
  'invalid-shipping-address':
      'بيانات التوصيل غير مكتملة. تأكد من الاسم ورقم الهاتف والمحافظة والعنوان.',
  'missing-idempotency-key': 'تعذر إتمام الطلب. أعد المحاولة.',
  'invalid-idempotency-key': 'تعذر إتمام الطلب. أعد المحاولة.',
  'invalid-totals': 'تعذر التحقق من إجمالي الطلب. حدّث الصفحة وحاول مرة أخرى.',
  'discount-not-supported':
      'كوبونات الخصم غير مدعومة حالياً. أزل الكوبون وحاول مرة أخرى.',
  'invalid-customer': 'تعذر ربط الطلب بحسابك. سجّل الدخول من جديد.',
  'product-not-found': 'أحد المنتجات لم يعد متوفراً. راجع السلة.',
  'product-unavailable': 'أحد المنتجات لم يعد معروضاً للبيع. راجع السلة.',
  'out-of-stock': 'الكمية المطلوبة غير متوفرة. عدّل الكمية وحاول مرة أخرى.',
  'price-changed':
      'تغيرت أسعار بعض المنتجات. راجع السلة ثم أعد المحاولة.',
  'unauthenticated': 'انتهت الجلسة. سجّل الدخول من جديد ثم أعد المحاولة.',
  'permission-denied': 'تعذر إتمام الطلب. سجّل الدخول من جديد أو حاول لاحقاً.',
  'unavailable': 'تعذر الاتصال بالخادم. تحقق من الإنترنت وحاول مرة أخرى.',
  'deadline-exceeded': 'استغرق الطلب وقتاً أطول من المعتاد. حاول مرة أخرى.',
  'internal': 'حدث خطأ في الخادم. حاول مرة أخرى بعد قليل.',
  'unknown': 'تعذر إتمام الطلب. حاول مرة أخرى.',
};

class OrderRepository {
  final FirebaseService _firebaseService;
  final LoyaltyPointsRepository? _loyaltyPointsRepository;
  final CouponRepository? _couponRepository;
  /// Region and name of the deployed `createOrder` function. The callable
  /// SDK is not used on purpose: on Flutter web the pinned cloud_functions
  /// version throws "Int64 accessor not supported by dart2js" before the
  /// request is even sent, so the function is called over plain HTTPS with
  /// the same JSON envelope the callable protocol uses.
  static const String _functionsRegion = 'us-central1';
  static const String _createOrderName = 'createOrder';

  final Dio _dio;

  OrderRepository(
    this._firebaseService, {
    LoyaltyPointsRepository? loyaltyPointsRepository,
    CouponRepository? couponRepository,
    Dio? dio,
  })  : _loyaltyPointsRepository = loyaltyPointsRepository,
        _couponRepository = couponRepository,
        _dio = dio ?? Dio();

  CollectionReference get _ordersCollection =>
      _firebaseService.firestore.collection('orders');

  CollectionReference get _productsCollection =>
      _firebaseService.firestore.collection('products');

  /// Create an order through the `createOrder` Cloud Function.
  ///
  /// The client only says what it wants to buy and what it displayed to the
  /// customer; the function prices the cart from Firestore, takes the
  /// shipping fee from shipping_zones, writes the order and decrements stock
  /// in one transaction, and refuses the order if the server total differs
  /// from the displayed one (see [OrderCreationException]).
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
      final result = await _callCreateOrder({
        'shippingAddress': shippingAddress.toJson(),
        'items': items
            .map((item) => <String, dynamic>{
                  'productId': item.productId,
                  'quantity': item.quantity,
                  if (item.selectedVariant != null)
                    'selectedVariant': item.selectedVariant,
                })
            .toList(),
        'customerNotes': customerNotes,
        'customerId': customerId,
        'idempotencyKey': idempotencyKey,
        'subtotal': subtotal,
        'shippingFee': shippingFee,
        'total': total,
        'totalDiscount': totalDiscount,
        // `payment` is not sent: the function builds the payment record from
        // the server-side total, so the amount cannot be set by the client.
      });

      final payload = result['order'];
      if (payload is! Map) {
        throw const OrderCreationException(
          'unknown',
          'تعذر قراءة تأكيد الطلب من الخادم. حاول مرة أخرى.',
        );
      }
      final createdOrder = OrderModel.fromMap(
        Map<String, dynamic>.from(payload),
      );

      _firebaseService.logger.i(
        'Order created: ${createdOrder.orderNumber}',
      );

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
    } on OrderCreationException {
      rethrow;
    } catch (e, stackTrace) {
      _firebaseService.logger.e(
        'Failed to create order',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Posts to the `createOrder` function using the callable wire format:
  /// `{"data": ...}` in, `{"result": ...}` or `{"error": {...}}` out.
  Future<Map<String, dynamic>> _callCreateOrder(
    Map<String, dynamic> data,
  ) async {
    final projectId = Firebase.app().options.projectId;
    final url =
        'https://$_functionsRegion-$projectId.cloudfunctions.net/$_createOrderName';

    final Response<dynamic> response;
    try {
      response = await _dio.post<dynamic>(
        url,
        data: <String, dynamic>{'data': data},
        options: Options(
          contentType: 'application/json',
          responseType: ResponseType.json,
          validateStatus: (_) => true,
        ),
      );
    } catch (e) {
      _firebaseService.logger.e('createOrder request failed', error: e);
      throw const OrderCreationException(
        'unavailable',
        'تعذر الاتصال بالخادم. تحقق من الإنترنت وحاول مرة أخرى.',
      );
    }

    final body = response.data;
    final map = body is Map ? Map<String, dynamic>.from(body) : null;

    if (response.statusCode == 200 && map != null && map['result'] is Map) {
      return Map<String, dynamic>.from(map['result'] as Map);
    }

    String code = 'unknown';
    final error = map?['error'];
    if (error is Map) {
      final details = error['details'];
      if (details is Map && details['code'] is String) {
        code = details['code'] as String;
      } else if (error['status'] is String) {
        code = (error['status'] as String).toLowerCase();
      }
    }

    _firebaseService.logger.e(
      'Order creation failed: $code (HTTP ${response.statusCode})',
    );
    throw OrderCreationException(
      code,
      _createOrderErrorMessages[code] ??
          'تعذر إتمام الطلب. تحقق من الاتصال وحاول مرة أخرى.',
    );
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
