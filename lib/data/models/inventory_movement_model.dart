import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

enum MovementType { purchase, sale, adjustment, return_, damage }

class InventoryMovementModel extends Equatable {
  final String id;
  final String productId;
  final MovementType type;
  final int quantity;
  final String? referenceId; // Order ID or Purchase ID
  final String? notes;
  final String createdBy;
  final DateTime createdAt;

  const InventoryMovementModel({
    required this.id,
    required this.productId,
    required this.type,
    required this.quantity,
    this.referenceId,
    this.notes,
    required this.createdBy,
    required this.createdAt,
  });

  factory InventoryMovementModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return InventoryMovementModel(
      id: doc.id,
      productId: data['productId'] ?? '',
      type: MovementType.values.firstWhere(
        (e) => e.toString() == 'MovementType.${data['type']}',
        orElse: () => MovementType.adjustment,
      ),
      quantity: data['quantity'] ?? 0,
      referenceId: data['referenceId'],
      notes: data['notes'],
      createdBy: data['createdBy'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'productId': productId,
      'type': type.toString().split('.').last,
      'quantity': quantity,
      'referenceId': referenceId,
      'notes': notes,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  @override
  List<Object?> get props => [
    id,
    productId,
    type,
    quantity,
    referenceId,
    notes,
    createdBy,
    createdAt,
  ];
}
