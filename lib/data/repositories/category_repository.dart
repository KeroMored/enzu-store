import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/firebase_constants.dart';
import '../../core/errors/exceptions.dart';
import '../../core/services/firebase_service.dart';
import '../models/category_model.dart';

class CategoryRepository {
  final FirebaseService _firebaseService;

  CategoryRepository(this._firebaseService);

  CollectionReference get _collection => _firebaseService.firestore.collection(
    FirebaseConstants.categoriesCollection,
  );

  /// Get all active categories ordered by display order
  Future<List<CategoryModel>> getActiveCategories() async {
    try {
      final snapshot = await _collection
          .where('isActive', isEqualTo: true)
          .orderBy('order')
          .get();

      return snapshot.docs
          .map((doc) => CategoryModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      _firebaseService.logger.e('Failed to get categories', error: e);
      throw ServerException('Failed to get categories: $e');
    }
  }

  /// Get category by ID
  Future<CategoryModel?> getCategoryById(String categoryId) async {
    try {
      final doc = await _collection.doc(categoryId).get();
      if (!doc.exists) return null;
      return CategoryModel.fromFirestore(doc);
    } catch (e) {
      _firebaseService.logger.e('Failed to get category', error: e);
      throw ServerException('Failed to get category: $e');
    }
  }

  /// Stream of active categories
  Stream<List<CategoryModel>> watchActiveCategories() {
    return _collection
        .where('isActive', isEqualTo: true)
        .orderBy('order')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => CategoryModel.fromFirestore(doc))
              .toList(),
        );
  }

  /// Get all categories (admin)
  Future<List<CategoryModel>> getAllCategories() async {
    try {
      final snapshot = await _collection.orderBy('order').get();
      return snapshot.docs
          .map((doc) => CategoryModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      _firebaseService.logger.e('Failed to get all categories', error: e);
      throw ServerException('Failed to get all categories: $e');
    }
  }

  /// Create category (admin)
  Future<String> createCategory(CategoryModel category) async {
    try {
      final docRef = await _collection.add(category.toFirestore());
      _firebaseService.logger.i('Category created: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      _firebaseService.logger.e('Failed to create category', error: e);
      throw ServerException('Failed to create category: $e');
    }
  }

  /// Update category (admin)
  Future<void> updateCategory(CategoryModel category) async {
    try {
      await _collection.doc(category.id).update(category.toFirestore());
      _firebaseService.logger.i('Category updated: ${category.id}');
    } catch (e) {
      _firebaseService.logger.e('Failed to update category', error: e);
      throw ServerException('Failed to update category: $e');
    }
  }

  /// Delete category (admin)
  Future<void> deleteCategory(String categoryId) async {
    try {
      await _collection.doc(categoryId).delete();
      _firebaseService.logger.i('Category deleted: $categoryId');
    } catch (e) {
      _firebaseService.logger.e('Failed to delete category', error: e);
      throw ServerException('Failed to delete category: $e');
    }
  }
}
