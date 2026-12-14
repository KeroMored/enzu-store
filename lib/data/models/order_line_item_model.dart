import 'package:equatable/equatable.dart';

/// Snapshot of product information at order time
class OrderLineItemModel extends Equatable {
  final String productId;
  final String productName;
  final String? productNameAr;
  final String? sku;
  final String? selectedVariant;
  final int quantity;
  final double unitPrice; // Selling price at order time
  final double unitCost; // Cost price for profit calculation
  final String? imageUrl;
  final double? discount; // Per-unit discount if any

  const OrderLineItemModel({
    required this.productId,
    required this.productName,
    this.productNameAr,
    this.sku,
    this.selectedVariant,
    required this.quantity,
    required this.unitPrice,
    required this.unitCost,
    this.imageUrl,
    this.discount,
  });

  // Calculate line total
  double get lineTotal => unitPrice * quantity;

  // Calculate discount total
  double get discountTotal => (discount ?? 0) * quantity;

  // Calculate profit
  double get profit => (unitPrice - unitCost) * quantity;

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'productNameAr': productNameAr,
      'sku': sku,
      'selectedVariant': selectedVariant,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'unitCost': unitCost,
      'imageUrl': imageUrl,
      'discount': discount,
    };
  }

  // Create from JSON
  factory OrderLineItemModel.fromJson(Map<String, dynamic> json) {
    return OrderLineItemModel(
      productId: json['productId'] as String,
      productName: json['productName'] as String,
      productNameAr: json['productNameAr'] as String?,
      sku: json['sku'] as String?,
      selectedVariant: json['selectedVariant'] as String?,
      quantity: (json['quantity'] as num).toInt(),
      unitPrice: (json['unitPrice'] as num).toDouble(),
      // Orders created by the createOrder function carry no cost snapshot:
      // cost prices are admin-only and live in product_costs. The admin
      // reports join them by productId.
      unitCost: (json['unitCost'] as num?)?.toDouble() ?? 0,
      imageUrl: json['imageUrl'] as String?,
      discount: json['discount'] != null
          ? (json['discount'] as num).toDouble()
          : null,
    );
  }

  @override
  List<Object?> get props => [
    productId,
    productName,
    productNameAr,
    sku,
    selectedVariant,
    quantity,
    unitPrice,
    unitCost,
    imageUrl,
    discount,
  ];
}
