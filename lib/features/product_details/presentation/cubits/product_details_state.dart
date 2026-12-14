import '../../../../data/models/product_model.dart';

abstract class ProductDetailsState {}

class ProductDetailsInitial extends ProductDetailsState {}

class ProductDetailsLoading extends ProductDetailsState {}

class ProductDetailsLoaded extends ProductDetailsState {
  final ProductModel product;
  final int selectedQuantity;
  final String? selectedVariant;

  ProductDetailsLoaded({
    required this.product,
    this.selectedQuantity = 1,
    this.selectedVariant,
  });

  ProductDetailsLoaded copyWith({
    ProductModel? product,
    int? selectedQuantity,
    String? selectedVariant,
  }) {
    return ProductDetailsLoaded(
      product: product ?? this.product,
      selectedQuantity: selectedQuantity ?? this.selectedQuantity,
      selectedVariant: selectedVariant ?? this.selectedVariant,
    );
  }

  bool get isInStock => product.stockQuantity > 0;
  bool get hasEnoughStock => product.stockQuantity >= selectedQuantity;
  double get totalPrice => product.discountPrice != null
      ? product.discountPrice! * selectedQuantity
      : product.price * selectedQuantity;
}

class ProductDetailsError extends ProductDetailsState {
  final String message;

  ProductDetailsError(this.message);
}

class ProductDetailsAddingToCart extends ProductDetailsState {
  final ProductModel product;

  ProductDetailsAddingToCart(this.product);
}

class ProductDetailsAddedToCart extends ProductDetailsState {
  final ProductModel product;
  final int quantity;

  ProductDetailsAddedToCart(this.product, this.quantity);
}
