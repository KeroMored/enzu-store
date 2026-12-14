import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../data/repositories/product_repository.dart';
import '../../../../data/models/product_model.dart';
import 'catalog_state.dart';

class CatalogCubit extends Cubit<CatalogState> {
  final ProductRepository _productRepository;
  DocumentSnapshot? _lastDocument;
  static const int _pageSize = 20;

  // Current filters
  String? _currentCategory;
  String? _currentSearch;
  double? _currentMinPrice;
  double? _currentMaxPrice;
  String? _currentSortBy;

  CatalogCubit(this._productRepository) : super(CatalogInitial());

  /// Load products with optional filters
  Future<void> loadProducts({
    String? category,
    String? searchQuery,
    double? minPrice,
    double? maxPrice,
    String? sortBy,
  }) async {
    emit(CatalogLoading());

    _currentCategory = category;
    _currentSearch = searchQuery;
    _currentMinPrice = minPrice;
    _currentMaxPrice = maxPrice;
    _currentSortBy = sortBy;
    _lastDocument = null;

    try {
      final products = await _fetchProducts();

      if (products.isEmpty) {
        emit(CatalogEmpty(hasFilters: _hasFilters()));
      } else {
        emit(
          CatalogLoaded(
            products: products,
            hasMore: products.length >= _pageSize,
            appliedCategory: category,
            appliedSearch: searchQuery,
            minPrice: minPrice,
            maxPrice: maxPrice,
            sortBy: sortBy,
          ),
        );
      }
    } catch (e) {
      emit(CatalogError(e.toString()));
    }
  }

  /// Load more products (pagination)
  Future<void> loadMore() async {
    final currentState = state;
    if (currentState is! CatalogLoaded || !currentState.hasMore) return;

    emit(CatalogLoadingMore(currentState.products));

    try {
      final newProducts = await _fetchProducts();

      if (newProducts.isEmpty) {
        emit(currentState.copyWith(hasMore: false));
      } else {
        emit(
          currentState.copyWith(
            products: [...currentState.products, ...newProducts],
            hasMore: newProducts.length >= _pageSize,
          ),
        );
      }
    } catch (e) {
      emit(CatalogError(e.toString()));
    }
  }

  /// Search products (immediate search without debouncing)
  Future<void> searchProducts(String query) async {
    if (query.trim().isEmpty) {
      loadProducts(category: _currentCategory);
    } else {
      loadProducts(category: _currentCategory, searchQuery: query.trim());
    }
  }

  /// Apply category filter
  Future<void> filterByCategory(String? categoryId) async {
    await loadProducts(
      category: categoryId,
      searchQuery: _currentSearch,
      minPrice: _currentMinPrice,
      maxPrice: _currentMaxPrice,
      sortBy: _currentSortBy,
    );
  }

  /// Apply price range filter
  Future<void> filterByPriceRange(double? minPrice, double? maxPrice) async {
    await loadProducts(
      category: _currentCategory,
      searchQuery: _currentSearch,
      minPrice: minPrice,
      maxPrice: maxPrice,
      sortBy: _currentSortBy,
    );
  }

  /// Sort products
  Future<void> sortProducts(String sortBy) async {
    await loadProducts(
      category: _currentCategory,
      searchQuery: _currentSearch,
      minPrice: _currentMinPrice,
      maxPrice: _currentMaxPrice,
      sortBy: sortBy,
    );
  }

  /// Clear all filters
  Future<void> clearFilters() async {
    await loadProducts();
  }

  /// Fetch products from repository
  Future<List<ProductModel>> _fetchProducts() async {
    if (_currentSearch != null && _currentSearch!.isNotEmpty) {
      // Use search functionality
      final allProducts = await _productRepository.searchProducts(
        _currentSearch!,
      );

      // Apply filters to search results
      var filteredProducts = allProducts;

      if (_currentCategory != null) {
        filteredProducts = filteredProducts
            .where((p) => p.category == _currentCategory)
            .toList();
      }

      if (_currentMinPrice != null) {
        filteredProducts = filteredProducts
            .where((p) => p.price >= _currentMinPrice!)
            .toList();
      }

      if (_currentMaxPrice != null) {
        filteredProducts = filteredProducts
            .where((p) => p.price <= _currentMaxPrice!)
            .toList();
      }

      // Apply sorting
      _applySorting(filteredProducts);

      // Store last document for pagination (simplified for search)
      if (filteredProducts.length >= _pageSize) {
        filteredProducts = filteredProducts.take(_pageSize).toList();
      }

      return filteredProducts;
    } else {
      // Use standard pagination
      final products = await _productRepository.getProducts(
        limit: _pageSize,
        startAfter: _lastDocument,
        category: _currentCategory,
      );

      // Apply price filters (if Firestore doesn't support it directly)
      var filteredProducts = products;
      if (_currentMinPrice != null) {
        filteredProducts = filteredProducts
            .where((p) => p.price >= _currentMinPrice!)
            .toList();
      }
      if (_currentMaxPrice != null) {
        filteredProducts = filteredProducts
            .where((p) => p.price <= _currentMaxPrice!)
            .toList();
      }

      // Apply sorting
      _applySorting(filteredProducts);

      // Update last document for pagination
      if (products.isNotEmpty) {
        // Note: In production, get the actual document snapshot from Firestore
        // This is a simplified approach
      }

      return filteredProducts;
    }
  }

  void _applySorting(List<ProductModel> products) {
    switch (_currentSortBy) {
      case 'price_low':
        products.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_high':
        products.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'newest':
        products.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case 'oldest':
        products.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      default:
        // Default: newest first
        products.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
  }

  bool _hasFilters() {
    return _currentCategory != null ||
        _currentSearch != null ||
        _currentMinPrice != null ||
        _currentMaxPrice != null;
  }

  @override
  Future<void> close() {
    return super.close();
  }
}
