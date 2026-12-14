import 'package:equatable/equatable.dart';
import '../../../../data/models/product_model.dart';

abstract class CatalogState extends Equatable {
  const CatalogState();

  @override
  List<Object?> get props => [];
}

class CatalogInitial extends CatalogState {}

class CatalogLoading extends CatalogState {}

class CatalogLoaded extends CatalogState {
  final List<ProductModel> products;
  final bool hasMore;
  final String? appliedCategory;
  final String? appliedSearch;
  final double? minPrice;
  final double? maxPrice;
  final String? sortBy;

  const CatalogLoaded({
    required this.products,
    this.hasMore = true,
    this.appliedCategory,
    this.appliedSearch,
    this.minPrice,
    this.maxPrice,
    this.sortBy,
  });

  CatalogLoaded copyWith({
    List<ProductModel>? products,
    bool? hasMore,
    String? appliedCategory,
    String? appliedSearch,
    double? minPrice,
    double? maxPrice,
    String? sortBy,
  }) {
    return CatalogLoaded(
      products: products ?? this.products,
      hasMore: hasMore ?? this.hasMore,
      appliedCategory: appliedCategory ?? this.appliedCategory,
      appliedSearch: appliedSearch ?? this.appliedSearch,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      sortBy: sortBy ?? this.sortBy,
    );
  }

  bool get hasFilters =>
      appliedCategory != null ||
      appliedSearch != null ||
      minPrice != null ||
      maxPrice != null;

  @override
  List<Object?> get props => [
    products,
    hasMore,
    appliedCategory,
    appliedSearch,
    minPrice,
    maxPrice,
    sortBy,
  ];
}

class CatalogLoadingMore extends CatalogState {
  final List<ProductModel> currentProducts;

  const CatalogLoadingMore(this.currentProducts);

  @override
  List<Object?> get props => [currentProducts];
}

class CatalogError extends CatalogState {
  final String message;

  const CatalogError(this.message);

  @override
  List<Object?> get props => [message];
}

class CatalogEmpty extends CatalogState {
  final bool hasFilters;

  const CatalogEmpty({this.hasFilters = false});

  @override
  List<Object?> get props => [hasFilters];
}
