import 'package:equatable/equatable.dart';

class CartItemModel extends Equatable {
  final String productId;
  final String name;
  final double price;
  final double originalPrice;
  final int quantity;
  final String? imageUrl;
  final String? selectedVariant;

  const CartItemModel({
    required this.productId,
    required this.name,
    required this.price,
    required this.originalPrice,
    required this.quantity,
    this.imageUrl,
    this.selectedVariant,
  });

  double get totalPrice => price * quantity;
  double get originalTotalPrice => originalPrice * quantity;
  double get discount => originalTotalPrice - totalPrice;

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'name': name,
      'price': price,
      'originalPrice': originalPrice,
      'quantity': quantity,
      'imageUrl': imageUrl,
      'selectedVariant': selectedVariant,
    };
  }

  // Create from JSON
  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      productId: json['productId'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      originalPrice: (json['originalPrice'] as num).toDouble(),
      quantity: json['quantity'] as int,
      imageUrl: json['imageUrl'] as String?,
      selectedVariant: json['selectedVariant'] as String?,
    );
  }

  // Copy with method
  CartItemModel copyWith({
    String? productId,
    String? name,
    double? price,
    double? originalPrice,
    int? quantity,
    String? imageUrl,
    String? selectedVariant,
  }) {
    return CartItemModel(
      productId: productId ?? this.productId,
      name: name ?? this.name,
      price: price ?? this.price,
      originalPrice: originalPrice ?? this.originalPrice,
      quantity: quantity ?? this.quantity,
      imageUrl: imageUrl ?? this.imageUrl,
      selectedVariant: selectedVariant ?? this.selectedVariant,
    );
  }

  @override
  List<Object?> get props => [
    productId,
    name,
    price,
    originalPrice,
    quantity,
    imageUrl,
    selectedVariant,
  ];
}

class CartModel extends Equatable {
  final List<CartItemModel> items;

  const CartModel({required this.items});

  // Empty cart
  const CartModel.empty() : items = const [];

  // Calculate subtotal (sum of all items)
  double get subtotal {
    return items.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  // Calculate total discount
  double get totalDiscount {
    return items.fold(0.0, (sum, item) => sum + item.discount);
  }

  // Calculate total (subtotal - discount)
  double get total => subtotal;

  // Get total items count
  int get totalItems {
    return items.fold(0, (sum, item) => sum + item.quantity);
  }

  // Check if cart is empty
  bool get isEmpty => items.isEmpty;

  // Check if cart is not empty
  bool get isNotEmpty => items.isNotEmpty;

  // Get item by product id
  CartItemModel? getItem(String productId) {
    try {
      return items.firstWhere((item) => item.productId == productId);
    } catch (e) {
      return null;
    }
  }

  // Check if product exists in cart
  bool hasProduct(String productId) {
    return items.any((item) => item.productId == productId);
  }

  // Get quantity of a product
  int getQuantity(String productId) {
    final item = getItem(productId);
    return item?.quantity ?? 0;
  }

  // Add item to cart
  CartModel addItem(CartItemModel newItem) {
    final existingItemIndex = items.indexWhere(
      (item) => item.productId == newItem.productId,
    );

    if (existingItemIndex >= 0) {
      // Update quantity if item exists
      final updatedItems = List<CartItemModel>.from(items);
      final existingItem = updatedItems[existingItemIndex];
      updatedItems[existingItemIndex] = existingItem.copyWith(
        quantity: existingItem.quantity + newItem.quantity,
      );
      return CartModel(items: updatedItems);
    } else {
      // Add new item
      return CartModel(items: [...items, newItem]);
    }
  }

  // Remove item from cart
  CartModel removeItem(String productId) {
    return CartModel(
      items: items.where((item) => item.productId != productId).toList(),
    );
  }

  // Update item quantity
  CartModel updateQuantity(String productId, int quantity) {
    if (quantity <= 0) {
      return removeItem(productId);
    }

    final updatedItems = items.map((item) {
      if (item.productId == productId) {
        return item.copyWith(quantity: quantity);
      }
      return item;
    }).toList();

    return CartModel(items: updatedItems);
  }

  // Clear cart
  CartModel clear() {
    return const CartModel.empty();
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {'items': items.map((item) => item.toJson()).toList()};
  }

  // Create from JSON
  factory CartModel.fromJson(Map<String, dynamic> json) {
    final itemsJson = json['items'] as List? ?? [];
    final items = itemsJson
        .map(
          (itemJson) =>
              CartItemModel.fromJson(itemJson as Map<String, dynamic>),
        )
        .toList();

    return CartModel(items: items);
  }

  @override
  List<Object?> get props => [items];
}
