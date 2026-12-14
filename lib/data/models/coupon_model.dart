import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

enum CouponType {
  freeShipping,    // شحن مجاني
  discount5Percent, // خصم 5%
  discount8Percent, // خصم 8%
  discount30Fixed,  // خصم 30 جنيه
  discount40Fixed,  // خصم 40 جنيه
  discount50Fixed,  // خصم 50 جنيه
  discount60Fixed,  // خصم 60 جنيه (للعرض فقط في السبينر)
  discount75Fixed,  // خصم 75 جنيه (للطلبات فوق 1000ج)
}

enum CouponSource {
  game,        // من اللعبة
  loyaltyPoints, // من نقاط الولاء
}

class CouponModel extends Equatable {
  final String id;
  final String code;
  final CouponType type;
  final CouponSource source;
  final String deviceId;
  final DateTime createdAt;
  final DateTime expiryAt; // 15 دقيقة من وقت الإنشاء
  final bool isUsed;
  final String? usedInOrderId;
  final DateTime? usedAt;

  const CouponModel({
    required this.id,
    required this.code,
    required this.type,
    required this.source,
    required this.deviceId,
    required this.createdAt,
    required this.expiryAt,
    this.isUsed = false,
    this.usedInOrderId,
    this.usedAt,
  });

  // Check if coupon is valid
  bool get isValid {
    return !isUsed && DateTime.now().isBefore(expiryAt);
  }

  // Get discount value
  double getDiscountValue(double subtotal, double shippingCost) {
    switch (type) {
      case CouponType.freeShipping:
        // شحن مجاني فقط للطلبات فوق 750 جنيه
        return subtotal >= 750.0 ? shippingCost : 0.0;
      case CouponType.discount5Percent:
        return subtotal * 0.05;
      case CouponType.discount8Percent:
        return subtotal * 0.08;
      case CouponType.discount30Fixed:
        return 30.0;
      case CouponType.discount40Fixed:
        return 40.0;
      case CouponType.discount50Fixed:
        return 50.0;
      case CouponType.discount60Fixed:
        return 60.0;
      case CouponType.discount75Fixed:
        return subtotal >= 1000.0 ? 75.0 : 0.0; // فقط للطلبات فوق 1000ج
    }
  }

  // Get discount description
  String get description {
    switch (type) {
      case CouponType.freeShipping:
        return 'شحن مجاني (للطلبات فوق 750ج)';
      case CouponType.discount5Percent:
        return 'خصم 5%';
      case CouponType.discount8Percent:
        return 'خصم 8%';
      case CouponType.discount30Fixed:
        return 'خصم 30 جنيه';
      case CouponType.discount40Fixed:
        return 'خصم 40 جنيه';
      case CouponType.discount50Fixed:
        return 'خصم 50 جنيه';
      case CouponType.discount60Fixed:
        return 'خصم 60 جنيه';
      case CouponType.discount75Fixed:
        return 'خصم 75 جنيه (للطلبات فوق 1000ج)';
    }
  }

  // Convert to Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'code': code,
      'type': type.name,
      'source': source.name,
      'deviceId': deviceId,
      'createdAt': Timestamp.fromDate(createdAt),
      'expiryAt': Timestamp.fromDate(expiryAt),
      'isUsed': isUsed,
      'usedInOrderId': usedInOrderId,
      'usedAt': usedAt != null ? Timestamp.fromDate(usedAt!) : null,
    };
  }

  // Create from Firestore
  factory CouponModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CouponModel(
      id: doc.id,
      code: data['code'] as String,
      type: CouponType.values.firstWhere((e) => e.name == data['type']),
      source: CouponSource.values.firstWhere((e) => e.name == data['source']),
      deviceId: data['deviceId'] as String,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      expiryAt: (data['expiryAt'] as Timestamp).toDate(),
      isUsed: data['isUsed'] as bool? ?? false,
      usedInOrderId: data['usedInOrderId'] as String?,
      usedAt: data['usedAt'] != null 
          ? (data['usedAt'] as Timestamp).toDate() 
          : null,
    );
  }

  // Copy with
  CouponModel copyWith({
    String? id,
    String? code,
    CouponType? type,
    CouponSource? source,
    String? deviceId,
    DateTime? createdAt,
    DateTime? expiryAt,
    bool? isUsed,
    String? usedInOrderId,
    DateTime? usedAt,
  }) {
    return CouponModel(
      id: id ?? this.id,
      code: code ?? this.code,
      type: type ?? this.type,
      source: source ?? this.source,
      deviceId: deviceId ?? this.deviceId,
      createdAt: createdAt ?? this.createdAt,
      expiryAt: expiryAt ?? this.expiryAt,
      isUsed: isUsed ?? this.isUsed,
      usedInOrderId: usedInOrderId ?? this.usedInOrderId,
      usedAt: usedAt ?? this.usedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        code,
        type,
        source,
        deviceId,
        createdAt,
        expiryAt,
        isUsed,
        usedInOrderId,
        usedAt,
      ];
}
