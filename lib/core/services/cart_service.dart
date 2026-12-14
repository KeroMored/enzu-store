import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/models/cart_model.dart';
import 'firebase_service.dart';

class CartService {
  final FirebaseService _firebaseService;
  static const String _cartKey = 'guest_cart';

  CartService(this._firebaseService);

  /// Load cart from local storage
  Future<CartModel> loadCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartJson = prefs.getString(_cartKey);

      if (cartJson == null || cartJson.isEmpty) {
        return const CartModel.empty();
      }

      final cartData = jsonDecode(cartJson) as Map<String, dynamic>;
      return CartModel.fromJson(cartData);
    } catch (e) {
      _firebaseService.logger.e('Failed to load cart', error: e);
      return const CartModel.empty();
    }
  }

  /// Save cart to local storage
  Future<void> saveCart(CartModel cart) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartJson = jsonEncode(cart.toJson());
      await prefs.setString(_cartKey, cartJson);
    } catch (e) {
      _firebaseService.logger.e('Failed to save cart', error: e);
    }
  }

  /// Clear cart
  Future<void> clearCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_cartKey);
    } catch (e) {
      _firebaseService.logger.e('Failed to clear cart', error: e);
    }
  }

  /// Get cart from storage
  Future<CartModel> getCart() async {
    return await loadCart();
  }
}
