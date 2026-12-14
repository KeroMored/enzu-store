import 'package:equatable/equatable.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

enum PaymentMethod {
  cashOnDelivery,
  onlinePayment, // For future gateway integration
  bankTransfer,
}

enum PaymentStatus { pending, paid, failed, refunded, partiallyRefunded }

class PaymentModel extends Equatable {
  final PaymentMethod method;
  final PaymentStatus status;
  final double amount;
  final String currency; // For future expansion (default: 'EGP')
  final String? transactionId; // For online payments
  final String? gatewayReference; // For gateway integration
  final DateTime? paidAt;
  final Map<String, dynamic>? metadata; // Additional gateway data

  const PaymentModel({
    required this.method,
    required this.status,
    required this.amount,
    this.currency = 'EGP',
    this.transactionId,
    this.gatewayReference,
    this.paidAt,
    this.metadata,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'method': method.name,
      'status': status.name,
      'amount': amount,
      'currency': currency,
      'transactionId': transactionId,
      'gatewayReference': gatewayReference,
      'paidAt': paidAt != null ? Timestamp.fromDate(paidAt!) : null,
      'metadata': metadata,
    };
  }

  // Create from JSON
  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      method: PaymentMethod.values.firstWhere(
        (e) => e.name == json['method'],
        orElse: () => PaymentMethod.cashOnDelivery,
      ),
      status: PaymentStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => PaymentStatus.pending,
      ),
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'EGP',
      transactionId: json['transactionId'] as String?,
      gatewayReference: json['gatewayReference'] as String?,
      paidAt: json['paidAt'] != null
          ? (json['paidAt'] as Timestamp).toDate()
          : null,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  // Copy with method
  PaymentModel copyWith({
    PaymentMethod? method,
    PaymentStatus? status,
    double? amount,
    String? currency,
    String? transactionId,
    String? gatewayReference,
    DateTime? paidAt,
    Map<String, dynamic>? metadata,
  }) {
    return PaymentModel(
      method: method ?? this.method,
      status: status ?? this.status,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      transactionId: transactionId ?? this.transactionId,
      gatewayReference: gatewayReference ?? this.gatewayReference,
      paidAt: paidAt ?? this.paidAt,
      metadata: metadata ?? this.metadata,
    );
  }

  // Helper getters
  bool get isPending => status == PaymentStatus.pending;
  bool get isPaid => status == PaymentStatus.paid;
  bool get isFailed => status == PaymentStatus.failed;
  bool get isRefunded =>
      status == PaymentStatus.refunded ||
      status == PaymentStatus.partiallyRefunded;

  String get methodDisplay {
    switch (method) {
      case PaymentMethod.cashOnDelivery:
        return 'الدفع عند الاستلام';
      case PaymentMethod.onlinePayment:
        return 'دفع إلكتروني';
      case PaymentMethod.bankTransfer:
        return 'تحويل بنكي';
    }
  }

  String get statusDisplay {
    switch (status) {
      case PaymentStatus.pending:
        return 'قيد الانتظار';
      case PaymentStatus.paid:
        return 'تم الدفع';
      case PaymentStatus.failed:
        return 'فشل الدفع';
      case PaymentStatus.refunded:
        return 'تم الاسترجاع';
      case PaymentStatus.partiallyRefunded:
        return 'استرجاع جزئي';
    }
  }

  @override
  List<Object?> get props => [
    method,
    status,
    amount,
    currency,
    transactionId,
    gatewayReference,
    paidAt,
    metadata,
  ];
}
