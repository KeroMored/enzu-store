import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/product_model.dart';

class CartItem {
  final ProductModel product;
  int quantity;
  final List<String?> selectedColors; // List of colors for each item

  CartItem({
    required this.product,
    this.quantity = 1,
    List<String?>? selectedColors,
  }) : selectedColors = selectedColors ?? List.filled(1, null);

  Map<String, dynamic> toJson() {
    final productData = product.toFirestore();
    return {
      'product': {
        ...productData,
        'id': product.id,
        'createdAt': product.createdAt.toIso8601String(),
        'updatedAt': product.updatedAt.toIso8601String(),
      },
      'quantity': quantity,
      'selectedColors': selectedColors,
    };
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final productData = json['product'] as Map<String, dynamic>;
    return CartItem(
      product: ProductModel(
        id: productData['id'] ?? '',
        name: productData['name'] ?? '',
        nameAr: productData['nameAr'] ?? '',
        description: productData['description'] ?? '',
        descriptionAr: productData['descriptionAr'] ?? '',
        price: (productData['price'] ?? 0).toDouble(),
        costPrice: productData['costPrice']?.toDouble(),
        category: productData['category'] ?? '',
        images: List<String>.from(productData['images'] ?? []),
        stock: productData['stock'] ?? 0,
        isActive: productData['isActive'] ?? true,
        createdAt: productData['createdAt'] != null 
            ? DateTime.parse(productData['createdAt']) 
            : DateTime.now(),
        updatedAt: productData['updatedAt'] != null 
            ? DateTime.parse(productData['updatedAt']) 
            : DateTime.now(),
      ),
      quantity: json['quantity'] ?? 1,
      selectedColors: json['selectedColors'] != null 
          ? List<String?>.from(json['selectedColors'])
          : List.filled(json['quantity'] ?? 1, null),
    );
  }
}

class CartRepository extends ChangeNotifier {
  static const String _cartKey = 'shopping_cart';
  final SharedPreferences _prefs;
  List<CartItem> _cartItems = [];

  CartRepository(this._prefs) {
    _loadCart();
  }

  // Load cart from local storage
  void _loadCart() {
    final cartJson = _prefs.getString(_cartKey);
    if (cartJson != null) {
      final List<dynamic> decoded = json.decode(cartJson);
      _cartItems = decoded.map((item) => CartItem.fromJson(item)).toList();
    }
  }

  // Save cart to local storage
  Future<void> _saveCart() async {
    final encoded = json.encode(_cartItems.map((item) => item.toJson()).toList());
    await _prefs.setString(_cartKey, encoded);
    notifyListeners(); // Notify UI about changes
  }

  // Get all cart items
  List<CartItem> getCartItems() {
    return List.unmodifiable(_cartItems);
  }

  // Get cart items count
  int get itemCount => _cartItems.fold(0, (sum, item) => sum + item.quantity);

  // Get total price
  double get totalPrice {
    return _cartItems.fold(0.0, (sum, item) => sum + (item.product.price * item.quantity));
  }

  // Add item to cart
  Future<void> addToCart(ProductModel product, {int quantity = 1}) async {
    final existingIndex = _cartItems.indexWhere((item) => item.product.id == product.id);
    
    if (existingIndex >= 0) {
      // Product already in cart, increase quantity
      _cartItems[existingIndex].quantity += quantity;
      // Extend selectedColors list to match new quantity
      while (_cartItems[existingIndex].selectedColors.length < _cartItems[existingIndex].quantity) {
        _cartItems[existingIndex].selectedColors.add(null);
      }
    } else {
      // Add new product to cart
      _cartItems.add(CartItem(
        product: product, 
        quantity: quantity,
        selectedColors: List.filled(quantity, null),
      ));
    }
    
    await _saveCart();
  }

  // Add item to cart with specific colors
  Future<void> addToCartWithColors(ProductModel product, List<String?> selectedColors) async {
    final existingIndex = _cartItems.indexWhere((item) => item.product.id == product.id);
    
    if (existingIndex >= 0) {
      // Product already in cart, add more with their colors
      _cartItems[existingIndex].quantity += selectedColors.length;
      _cartItems[existingIndex].selectedColors.addAll(selectedColors);
    } else {
      // Add new product to cart
      _cartItems.add(CartItem(
        product: product, 
        quantity: selectedColors.length,
        selectedColors: selectedColors,
      ));
    }
    
    await _saveCart();
  }

  // Update item quantity
  Future<void> updateQuantity(String productId, int quantity) async {
    final index = _cartItems.indexWhere((item) => item.product.id == productId);
    
    if (index >= 0) {
      if (quantity <= 0) {
        _cartItems.removeAt(index);
      } else {
        final oldQuantity = _cartItems[index].quantity;
        _cartItems[index].quantity = quantity;
        
        // Adjust selectedColors list
        if (quantity > oldQuantity) {
          // Add more null colors
          for (int i = oldQuantity; i < quantity; i++) {
            _cartItems[index].selectedColors.add(null);
          }
        } else if (quantity < oldQuantity) {
          // Remove extra colors
          _cartItems[index].selectedColors.removeRange(quantity, oldQuantity);
        }
      }
      await _saveCart();
    }
  }

  // Remove item from cart
  Future<void> removeFromCart(String productId) async {
    _cartItems.removeWhere((item) => item.product.id == productId);
    await _saveCart();
  }

  // Clear cart
  Future<void> clearCart() async {
    _cartItems.clear();
    await _saveCart();
  }

  // Check if product is in cart
  bool isInCart(String productId) {
    return _cartItems.any((item) => item.product.id == productId);
  }

  // Get cart item by product id
  CartItem? getCartItem(String productId) {
    try {
      return _cartItems.firstWhere((item) => item.product.id == productId);
    } catch (e) {
      return null;
    }
  }
}
