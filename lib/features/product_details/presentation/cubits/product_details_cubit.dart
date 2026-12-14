import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../data/repositories/product_repository.dart';
import '../../../../core/services/cart_service.dart';
import '../../../../data/models/cart_model.dart';
import 'product_details_state.dart';

class ProductDetailsCubit extends Cubit<ProductDetailsState> {
  final ProductRepository _productRepository;
  final CartService _cartService;

  ProductDetailsCubit(this._productRepository, this._cartService)
    : super(ProductDetailsInitial());

  /// Load product details by ID
  Future<void> loadProduct(String productId) async {
    emit(ProductDetailsLoading());

    try {
      final product = await _productRepository.getProductById(productId);

      if (product == null) {
        emit(ProductDetailsError('المنتج غير موجود'));
        return;
      }

      emit(ProductDetailsLoaded(product: product));
    } catch (e) {
      emit(ProductDetailsError('فشل في تحميل تفاصيل المنتج: $e'));
    }
  }

  /// Update selected quantity
  void updateQuantity(int quantity) {
    final currentState = state;
    if (currentState is! ProductDetailsLoaded) return;

    if (quantity < 1) {
      quantity = 1;
    }

    if (quantity > currentState.product.stockQuantity) {
      quantity = currentState.product.stockQuantity;
    }

    emit(currentState.copyWith(selectedQuantity: quantity));
  }

  /// Increment quantity
  void incrementQuantity() {
    final currentState = state;
    if (currentState is! ProductDetailsLoaded) return;

    if (currentState.selectedQuantity < currentState.product.stockQuantity) {
      updateQuantity(currentState.selectedQuantity + 1);
    }
  }

  /// Decrement quantity
  void decrementQuantity() {
    final currentState = state;
    if (currentState is! ProductDetailsLoaded) return;

    if (currentState.selectedQuantity > 1) {
      updateQuantity(currentState.selectedQuantity - 1);
    }
  }

  /// Select variant (if product has variants)
  void selectVariant(String variantId) {
    final currentState = state;
    if (currentState is! ProductDetailsLoaded) return;

    emit(currentState.copyWith(selectedVariant: variantId));
  }

  /// Add product to cart
  Future<void> addToCart() async {
    final currentState = state;
    if (currentState is! ProductDetailsLoaded) return;

    if (!currentState.hasEnoughStock) {
      emit(ProductDetailsError('الكمية المطلوبة غير متوفرة في المخزون'));
      emit(currentState);
      return;
    }

    emit(ProductDetailsAddingToCart(currentState.product));

    try {
      // Get current cart
      final currentCart = await _cartService.getCart();

      // Create cart item
      final cartItem = CartItemModel(
        productId: currentState.product.id ?? '',
        name: currentState.product.name,
        price: currentState.product.discountPrice ?? currentState.product.price,
        originalPrice: currentState.product.price,
        quantity: currentState.selectedQuantity,
        imageUrl: currentState.product.images.isNotEmpty
            ? currentState.product.images.first
            : null,
        selectedVariant: currentState.selectedVariant,
      );

      // Add to cart
      final updatedCart = currentCart.addItem(cartItem);
      await _cartService.saveCart(updatedCart);

      emit(
        ProductDetailsAddedToCart(
          currentState.product,
          currentState.selectedQuantity,
        ),
      );

      // Return to loaded state
      await Future.delayed(const Duration(seconds: 2));
      emit(currentState);
    } catch (e) {
      emit(ProductDetailsError('فشل في إضافة المنتج للسلة: $e'));
      emit(currentState);
    }
  }

  /// Refresh product data
  Future<void> refresh() async {
    final currentState = state;
    if (currentState is ProductDetailsLoaded) {
      final productId = currentState.product.id;
      if (productId != null) {
        await loadProduct(productId);
      }
    }
  }
}
