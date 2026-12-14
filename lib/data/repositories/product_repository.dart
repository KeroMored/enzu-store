import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/firebase_constants.dart';
import '../../core/errors/exceptions.dart';
import '../../core/services/firebase_service.dart';
import '../models/product_model.dart';

class ProductRepository {
  final FirebaseService _firebaseService;

  ProductRepository(this._firebaseService);

  CollectionReference get _collection => _firebaseService.firestore.collection(
    FirebaseConstants.productsCollection,
  );

  /// Cost prices live in their own admin-only collection so they never ship
  /// to a guest with the public product document.
  CollectionReference get _costsCollection =>
      _firebaseService.firestore.collection('product_costs');

  /// Cost price for one product (admin screens only).
  Future<double?> getProductCost(String productId) async {
    try {
      final doc = await _costsCollection.doc(productId).get();
      if (!doc.exists) return null;
      final value = doc.data() as Map<String, dynamic>;
      return (value['costPrice'] as num?)?.toDouble();
    } catch (e) {
      _firebaseService.logger.e('Failed to read product cost', error: e);
      return null;
    }
  }

  /// All cost prices, keyed by product id (admin reports only).
  Future<Map<String, double>> getProductCosts() async {
    try {
      final snapshot = await _costsCollection.get();
      final costs = <String, double>{};
      for (final doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final cost = (data['costPrice'] as num?)?.toDouble();
        if (cost != null) costs[doc.id] = cost;
      }
      return costs;
    } catch (e) {
      _firebaseService.logger.e('Failed to read product costs', error: e);
      return {};
    }
  }

  /// Keep product_costs/{id} in step with the product being saved.
  Future<void> _writeCost(String productId, double? costPrice) async {
    try {
      if (costPrice == null) {
        await _costsCollection.doc(productId).delete();
      } else {
        await _costsCollection.doc(productId).set({
          'costPrice': costPrice,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    } catch (e) {
      // A missing cost price must not block saving the product itself.
      _firebaseService.logger.e('Failed to save product cost', error: e);
    }
  }

  /// Get product by ID
  Future<ProductModel?> getProductById(String productId) async {
    try {
      final doc = await _collection.doc(productId).get();
      if (!doc.exists) return null;
      return ProductModel.fromFirestore(doc);
    } catch (e) {
      _firebaseService.logger.e('Failed to get product', error: e);
      throw ServerException('Failed to get product: $e');
    }
  }

  /// Get products with pagination
  Future<List<ProductModel>> getProducts({
    int limit = 20,
    DocumentSnapshot? startAfter,
    String? category,
    bool? isActive,
  }) async {
    try {
      Query query = _collection
          .where(
            FirebaseConstants.fieldProductIsActive,
            isEqualTo: isActive ?? true,
          )
          .where(
            FirebaseConstants.fieldProductStock,
            isGreaterThan: 0, // إخفاء المنتجات التي نفذت
          );

      if (category != null) {
        query = query.where(
          FirebaseConstants.fieldProductCategory,
          isEqualTo: category,
        );
      }

      query = query.orderBy(
        FirebaseConstants.fieldProductStock,
        descending: false, // ترتيب حسب المخزون أولاً
      ).orderBy(
        FirebaseConstants.fieldProductCreatedAt,
        descending: true,
      );

      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      query = query.limit(limit);

      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => ProductModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      _firebaseService.logger.e('Failed to get products', error: e);
      throw ServerException('Failed to get products: $e');
    }
  }

  /// Search products by name
  Future<List<ProductModel>> searchProducts(String searchTerm) async {
    try {
      // Note: For production, use Algolia or similar for better search
      final snapshot = await _collection
          .where(FirebaseConstants.fieldProductIsActive, isEqualTo: true)
          .where(FirebaseConstants.fieldProductStock, isGreaterThan: 0) // إخفاء المنتجات التي نفذت
          .get();

      final products = snapshot.docs
          .map((doc) => ProductModel.fromFirestore(doc))
          .where(
            (product) =>
                product.name.toLowerCase().contains(searchTerm.toLowerCase()) ||
                product.nameAr.contains(searchTerm),
          )
          .toList();

      return products;
    } catch (e) {
      _firebaseService.logger.e('Failed to search products', error: e);
      throw ServerException('Failed to search products: $e');
    }
  }

  /// Stream of products
  Stream<List<ProductModel>> watchProducts({String? category}) {
    Query query = _collection
        .where(
          FirebaseConstants.fieldProductIsActive,
          isEqualTo: true,
        )
        .where(
          FirebaseConstants.fieldProductStock,
          isGreaterThan: 0, // إخفاء المنتجات التي نفذت
        );

    if (category != null) {
      query = query.where(
        FirebaseConstants.fieldProductCategory,
        isEqualTo: category,
      );
    }

    return query
        .orderBy(FirebaseConstants.fieldProductStock, descending: false)
        .orderBy(FirebaseConstants.fieldProductCreatedAt, descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ProductModel.fromFirestore(doc))
              .toList(),
        );
  }

  /// Get all products stream (for admin)
  Stream<List<ProductModel>> getAllProductsStream() {
    return _collection
        .orderBy(FirebaseConstants.fieldProductCreatedAt, descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ProductModel.fromFirestore(doc))
              .toList(),
        );
  }

  /// Create product (Admin only)
  Future<String> createProduct(ProductModel product) async {
    try {
      final docRef = await _collection.add(product.toFirestore());
      await _writeCost(docRef.id, product.costPrice);
      _firebaseService.logger.i('Product created: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      _firebaseService.logger.e('Failed to create product', error: e);
      throw ServerException('Failed to create product: $e');
    }
  }

  /// Update product (Admin only)
  Future<void> updateProduct(ProductModel product) async {
    try {
      await _collection.doc(product.id).update(product.toFirestore());
      await _writeCost(product.id!, product.costPrice);
      _firebaseService.logger.i('Product updated: ${product.id}');
    } catch (e) {
      _firebaseService.logger.e('Failed to update product', error: e);
      throw ServerException('Failed to update product: $e');
    }
  }

  /// Delete product (Admin only)
  Future<void> deleteProduct(String productId) async {
    try {
      await _collection.doc(productId).delete();
      _firebaseService.logger.i('Product deleted: $productId');
    } catch (e) {
      _firebaseService.logger.e('Failed to delete product', error: e);
      throw ServerException('Failed to delete product: $e');
    }
  }

  /// Update product stock
  Future<void> updateStock(String productId, int newStock) async {
    try {
      await _collection.doc(productId).update({
        FirebaseConstants.fieldProductStock: newStock,
        FirebaseConstants.fieldProductUpdatedAt: FieldValue.serverTimestamp(),
      });
      _firebaseService.logger.i('Product stock updated: $productId');
    } catch (e) {
      _firebaseService.logger.e('Failed to update stock', error: e);
      throw ServerException('Failed to update stock: $e');
    }
  }
}
