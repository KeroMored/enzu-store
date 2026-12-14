import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/cart_service.dart';
import '../../../../data/models/cart_model.dart';
import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  final CartService _cartService;
  CartModel _currentCart = const CartModel.empty();

  CartCubit(this._cartService) : super(CartInitial());

  CartModel get currentCart => _currentCart;

  /// Initialize cart (load from storage)
  Future<void> initialize() async {
    emit(CartLoading());

    try {
      _currentCart = await _cartService.loadCart();

      if (_currentCart.isEmpty) {
        emit(CartEmpty());
      } else {
        emit(CartLoaded(_currentCart));
      }
    } catch (e) {
      emit(CartError(e.toString()));
    }
  }

  /// Remove product from cart
  Future<void> removeItem(String productId) async {
    try {
      _currentCart = _currentCart.removeItem(productId);
      await _cartService.saveCart(_currentCart);

      if (_currentCart.isEmpty) {
        emit(CartEmpty());
      } else {
        emit(CartLoaded(_currentCart));
      }
    } catch (e) {
      emit(CartError(e.toString()));
    }
  }

  /// Update product quantity
  Future<void> updateQuantity(String productId, int quantity) async {
    try {
      _currentCart = _currentCart.updateQuantity(productId, quantity);
      await _cartService.saveCart(_currentCart);

      if (_currentCart.isEmpty) {
        emit(CartEmpty());
      } else {
        emit(CartLoaded(_currentCart));
      }
    } catch (e) {
      emit(CartError(e.toString()));
    }
  }

  /// Clear cart
  Future<void> clearCart() async {
    try {
      _currentCart = _currentCart.clear();
      await _cartService.clearCart();
      emit(CartEmpty());
    } catch (e) {
      emit(CartError(e.toString()));
    }
  }

  /// Reload cart
  Future<void> reload() async {
    await initialize();
  }
}
