import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class AppSettingsModel extends Equatable {
  final String id;
  final double shippingFee;
  final DateTime updatedAt;

  const AppSettingsModel({
    required this.id,
    required this.shippingFee,
    required this.updatedAt,
  });

  // Create from Firestore document
  factory AppSettingsModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppSettingsModel(
      id: doc.id,
      shippingFee: (data['shippingFee'] ?? 50.0).toDouble(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  // Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'shippingFee': shippingFee,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // Copy with method
  AppSettingsModel copyWith({
    String? id,
    double? shippingFee,
    DateTime? updatedAt,
  }) {
    return AppSettingsModel(
      id: id ?? this.id,
      shippingFee: shippingFee ?? this.shippingFee,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [id, shippingFee, updatedAt];
}
