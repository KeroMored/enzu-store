import 'package:cloud_firestore/cloud_firestore.dart';

/// Model for shipping zones and their prices
class ShippingZoneModel {
  final String id;
  final String zoneName; // e.g., "المجموعة الأولى"
  final List<String> governorates; // List of governorates in this zone
  final double shippingFee;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  ShippingZoneModel({
    required this.id,
    required this.zoneName,
    required this.governorates,
    required this.shippingFee,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ShippingZoneModel.fromJson(Map<String, dynamic> json) {
    return ShippingZoneModel(
      id: json['id'] as String,
      zoneName: json['zoneName'] as String,
      governorates: List<String>.from(json['governorates'] as List),
      shippingFee: (json['shippingFee'] as num).toDouble(),
      isActive: json['isActive'] as bool? ?? true,
      createdAt: (json['createdAt'] as Timestamp).toDate(),
      updatedAt: (json['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'zoneName': zoneName,
      'governorates': governorates,
      'shippingFee': shippingFee,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  ShippingZoneModel copyWith({
    String? id,
    String? zoneName,
    List<String>? governorates,
    double? shippingFee,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ShippingZoneModel(
      id: id ?? this.id,
      zoneName: zoneName ?? this.zoneName,
      governorates: governorates ?? this.governorates,
      shippingFee: shippingFee ?? this.shippingFee,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Egyptian governorates list
class EgyptGovernorates {
  static const List<String> all = [
    'القاهرة',
    'الجيزة',
    'الإسكندرية',
    'القليوبية',
    'الشرقية',
    'الدقهلية',
    'البحيرة',
    'الغربية',
    'المنوفية',
    'كفر الشيخ',
    'دمياط',
    'بورسعيد',
    'الإسماعيلية',
    'السويس',
    'المنيا',
    'بني سويف',
    'الفيوم',
    'أسيوط',
    'سوهاج',
    'قنا',
    'الأقصر',
    'أسوان',
    'البحر الأحمر',
    'الوادي الجديد',
    'مطروح',
    'شمال سيناء',
    'جنوب سيناء',
  ];

  /// Get shipping fee for a governorate
  static double getShippingFee(String governorate, List<ShippingZoneModel> zones) {
    for (var zone in zones) {
      if (zone.isActive && zone.governorates.contains(governorate)) {
        return zone.shippingFee;
      }
    }
    // Default shipping fee if not found
    return 50.0;
  }
}
