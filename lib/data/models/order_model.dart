import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'shipping_address_model.dart';
import 'payment_model.dart';
import 'order_line_item_model.dart';

enum OrderStatus {
  pending, // Awaiting confirmation
  confirmed, // Order confirmed
  preparing, // Being prepared
  shipped, // Out for delivery
  delivered, // Successfully delivered
  cancelled, // Cancelled by customer or admin
  returned, // Full return
  partiallyReturned, // Partial return
}

class OrderModel extends Equatable {
  final String? id;
  final String orderNumber; // Unique, human-readable order number
  final String? customerId; // Null for guest orders
  final ShippingAddressModel shippingAddress;
  final List<OrderLineItemModel> items;
  final PaymentModel payment;
  final OrderStatus status;
  final double subtotal;
  final double totalDiscount;
  final double shippingFee;
  final double total;
  final String currency;
  final String? customerNotes;
  final String? adminNotes;
  final String? trackingToken; // For guest order lookup
  final String? idempotencyKey; // Prevent duplicate orders
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<OrderStatusHistory> statusHistory;

  const OrderModel({
    this.id,
    required this.orderNumber,
    this.customerId,
    required this.shippingAddress,
    required this.items,
    required this.payment,
    required this.status,
    required this.subtotal,
    required this.totalDiscount,
    required this.shippingFee,
    required this.total,
    this.currency = 'EGP',
    this.customerNotes,
    this.adminNotes,
    this.trackingToken,
    this.idempotencyKey,
    required this.createdAt,
    required this.updatedAt,
    this.statusHistory = const [],
  });

  // Helpers
  bool get isPending => status == OrderStatus.pending;
  bool get isConfirmed => status == OrderStatus.confirmed;
  bool get isPreparing => status == OrderStatus.preparing;
  bool get isShipped => status == OrderStatus.shipped;
  bool get isDelivered => status == OrderStatus.delivered;
  bool get isCancelled => status == OrderStatus.cancelled;
  bool get isReturned =>
      status == OrderStatus.returned || status == OrderStatus.partiallyReturned;

  bool get canBeCancelled =>
      status == OrderStatus.pending || status == OrderStatus.confirmed;
  bool get canBeShipped =>
      status == OrderStatus.confirmed || status == OrderStatus.preparing;
  bool get canBeDelivered => status == OrderStatus.shipped;

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

  double get totalProfit => items.fold(0.0, (sum, item) => sum + item.profit);

  String get statusDisplay {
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

  // Convert to Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'orderNumber': orderNumber,
      'customerId': customerId,
      'shippingAddress': shippingAddress.toJson(),
      'items': items.map((item) => item.toJson()).toList(),
      'payment': payment.toJson(),
      'status': status.name,
      'subtotal': subtotal,
      'totalDiscount': totalDiscount,
      'shippingFee': shippingFee,
      'total': total,
      'currency': currency,
      'customerNotes': customerNotes,
      'adminNotes': adminNotes,
      'trackingToken': trackingToken,
      'idempotencyKey': idempotencyKey,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'statusHistory': statusHistory
          .map((history) => history.toJson())
          .toList(),
    };
  }

  // Create from Firestore
  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    return OrderModel.fromMap(doc.data() as Map<String, dynamic>, id: doc.id);
  }

  /// Create from a plain map — a Firestore document, or the `order` object
  /// the createOrder Cloud Function returns (timestamps as ISO strings).
  factory OrderModel.fromMap(Map<String, dynamic> data, {String? id}) {
    return OrderModel(
      id: id ?? data['id'] as String?,
      orderNumber: data['orderNumber'] as String,
      customerId: data['customerId'] as String?,
      shippingAddress: ShippingAddressModel.fromJson(
        data['shippingAddress'] as Map<String, dynamic>,
      ),
      items: (data['items'] as List)
          .map(
            (item) => OrderLineItemModel.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      payment: PaymentModel.fromJson(data['payment'] as Map<String, dynamic>),
      status: OrderStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => OrderStatus.pending,
      ),
      subtotal: (data['subtotal'] as num).toDouble(),
      totalDiscount: (data['totalDiscount'] as num?)?.toDouble() ?? 0,
      shippingFee: (data['shippingFee'] as num).toDouble(),
      total: (data['total'] as num).toDouble(),
      currency: data['currency'] as String? ?? 'EGP',
      customerNotes: data['customerNotes'] as String?,
      adminNotes: data['adminNotes'] as String?,
      trackingToken: data['trackingToken'] as String?,
      idempotencyKey: data['idempotencyKey'] as String?,
      createdAt: _toDateTime(data['createdAt']) ?? DateTime.now(),
      updatedAt: _toDateTime(data['updatedAt']) ?? DateTime.now(),
      statusHistory:
          (data['statusHistory'] as List?)
              ?.map(
                (history) => OrderStatusHistory.fromJson(
                  history as Map<String, dynamic>,
                ),
              )
              .toList() ??
          [],
    );
  }

  // Copy with
  OrderModel copyWith({
    String? id,
    String? orderNumber,
    String? customerId,
    ShippingAddressModel? shippingAddress,
    List<OrderLineItemModel>? items,
    PaymentModel? payment,
    OrderStatus? status,
    double? subtotal,
    double? totalDiscount,
    double? shippingFee,
    double? total,
    String? currency,
    String? customerNotes,
    String? adminNotes,
    String? trackingToken,
    String? idempotencyKey,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<OrderStatusHistory>? statusHistory,
  }) {
    return OrderModel(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      customerId: customerId ?? this.customerId,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      items: items ?? this.items,
      payment: payment ?? this.payment,
      status: status ?? this.status,
      subtotal: subtotal ?? this.subtotal,
      totalDiscount: totalDiscount ?? this.totalDiscount,
      shippingFee: shippingFee ?? this.shippingFee,
      total: total ?? this.total,
      currency: currency ?? this.currency,
      customerNotes: customerNotes ?? this.customerNotes,
      adminNotes: adminNotes ?? this.adminNotes,
      trackingToken: trackingToken ?? this.trackingToken,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      statusHistory: statusHistory ?? this.statusHistory,
    );
  }

  @override
  List<Object?> get props => [
    id,
    orderNumber,
    customerId,
    shippingAddress,
    items,
    payment,
    status,
    subtotal,
    totalDiscount,
    shippingFee,
    total,
    currency,
    customerNotes,
    adminNotes,
    trackingToken,
    idempotencyKey,
    createdAt,
    updatedAt,
    statusHistory,
  ];
}

/// Accepts a Firestore [Timestamp], an ISO-8601 string (what the createOrder
/// Cloud Function returns) or epoch milliseconds.
DateTime? _toDateTime(Object? value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value);
  if (value is num) return DateTime.fromMillisecondsSinceEpoch(value.toInt());
  return null;
}

/// Track status changes for audit trail
class OrderStatusHistory extends Equatable {
  final OrderStatus status;
  final DateTime timestamp;
  final String? changedBy; // User ID or 'system'
  final String? notes;

  const OrderStatusHistory({
    required this.status,
    required this.timestamp,
    this.changedBy,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'status': status.name,
      'timestamp': Timestamp.fromDate(timestamp),
      'changedBy': changedBy,
      'notes': notes,
    };
  }

  factory OrderStatusHistory.fromJson(Map<String, dynamic> json) {
    return OrderStatusHistory(
      status: OrderStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => OrderStatus.pending,
      ),
      timestamp: _toDateTime(json['timestamp']) ?? DateTime.now(),
      changedBy: json['changedBy'] as String?,
      notes: json['notes'] as String?,
    );
  }

  @override
  List<Object?> get props => [status, timestamp, changedBy, notes];
}
