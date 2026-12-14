import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/services/firebase_service.dart';
import '../models/admin_user_model.dart';

class AdminRepository {
  final FirebaseService _firebaseService;

  AdminRepository(this._firebaseService);

  CollectionReference get _adminsCollection =>
      _firebaseService.firestore.collection('admins');

  /// Get admin user by ID
  Future<AdminUserModel?> getAdminById(String userId) async {
    try {
      final doc = await _adminsCollection.doc(userId).get();
      if (!doc.exists) return null;
      return AdminUserModel.fromFirestore(doc);
    } catch (e) {
      _firebaseService.logger.e('Failed to get admin user', error: e);
      return null;
    }
  }

  /// Get admin user by email
  Future<AdminUserModel?> getAdminByEmail(String email) async {
    try {
      final query = await _adminsCollection
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (query.docs.isEmpty) return null;
      return AdminUserModel.fromFirestore(query.docs.first);
    } catch (e) {
      _firebaseService.logger.e('Failed to get admin by email', error: e);
      return null;
    }
  }

  /// Check if user is admin
  Future<bool> isAdmin(String userId) async {
    try {
      final admin = await getAdminById(userId);
      return admin != null && admin.isActive;
    } catch (e) {
      _firebaseService.logger.e('Failed to check admin status', error: e);
      return false;
    }
  }

  /// Update last login
  Future<void> updateLastLogin(String userId) async {
    try {
      await _adminsCollection.doc(userId).update({
        'lastLoginAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      _firebaseService.logger.e('Failed to update last login', error: e);
    }
  }

  /// Create admin user (for bootstrap)
  Future<void> createAdminUser(AdminUserModel admin) async {
    try {
      await _adminsCollection.doc(admin.id).set(admin.toFirestore());
      _firebaseService.logger.i('Admin user created: ${admin.email}');
    } catch (e) {
      _firebaseService.logger.e('Failed to create admin user', error: e);
      rethrow;
    }
  }

  /// Get all admin users
  Future<List<AdminUserModel>> getAllAdmins() async {
    try {
      final query = await _adminsCollection.get();
      return query.docs
          .map((doc) => AdminUserModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      _firebaseService.logger.e('Failed to get all admins', error: e);
      return [];
    }
  }

  /// Deactivate admin user
  Future<void> deactivateAdmin(String userId) async {
    try {
      await _adminsCollection.doc(userId).update({'isActive': false});
    } catch (e) {
      _firebaseService.logger.e('Failed to deactivate admin', error: e);
      rethrow;
    }
  }
}
