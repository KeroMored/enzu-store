import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import '../../core/services/firebase_service.dart';
import '../models/user_model.dart';

class UserRepository {
  final FirebaseService _firebaseService;

  UserRepository(this._firebaseService);

  CollectionReference get _collection =>
      _firebaseService.firestore.collection('users');

  /// Get or create user profile after Google sign-in
  Future<UserModel> getOrCreateUser(auth.User firebaseUser) async {
    try {
      final doc = await _collection.doc(firebaseUser.uid).get();

      if (doc.exists) {
        // User exists, update last sign-in time
        await _collection.doc(firebaseUser.uid).update({
          'updatedAt': FieldValue.serverTimestamp(),
        });
        
        return UserModel.fromFirestore(doc);
      } else {
        // New user, create profile
        final now = DateTime.now();
        final newUser = UserModel(
          id: firebaseUser.uid,
          email: firebaseUser.email!,
          displayName: firebaseUser.displayName ?? 'مستخدم',
          photoUrl: firebaseUser.photoURL,
          phoneNumber: firebaseUser.phoneNumber,
          role: UserRole.user, // Default role
          createdAt: now,
          updatedAt: now,
          isActive: true,
        );

        await _collection.doc(firebaseUser.uid).set(newUser.toFirestore());
        _firebaseService.logger.i('Created new user profile: ${firebaseUser.uid}');
        
        return newUser;
      }
    } catch (e) {
      _firebaseService.logger.e('Failed to get/create user', error: e);
      rethrow;
    }
  }

  /// Get user by ID
  Future<UserModel?> getUserById(String userId) async {
    try {
      final doc = await _collection.doc(userId).get();
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    } catch (e) {
      _firebaseService.logger.e('Failed to get user', error: e);
      return null;
    }
  }

  /// Update user profile
  Future<void> updateUser(UserModel user) async {
    try {
      await _collection.doc(user.id).update({
        'displayName': user.displayName,
        'photoUrl': user.photoUrl,
        'phoneNumber': user.phoneNumber,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      _firebaseService.logger.i('User profile updated: ${user.id}');
    } catch (e) {
      _firebaseService.logger.e('Failed to update user', error: e);
      rethrow;
    }
  }

  /// Update user role (admin only)
  Future<void> updateUserRole(String userId, UserRole role) async {
    try {
      await _collection.doc(userId).update({
        'role': role.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      _firebaseService.logger.i('User role updated: $userId -> ${role.name}');
    } catch (e) {
      _firebaseService.logger.e('Failed to update user role', error: e);
      rethrow;
    }
  }

  /// Get all users (admin only)
  Future<List<UserModel>> getAllUsers() async {
    try {
      final snapshot = await _collection.orderBy('createdAt', descending: true).get();
      return snapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList();
    } catch (e) {
      _firebaseService.logger.e('Failed to get all users', error: e);
      return [];
    }
  }

  /// Get users stream (admin only)
  Stream<List<UserModel>> getUsersStream() {
    return _collection.orderBy('createdAt', descending: true).snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList(),
        );
  }

  /// Check if user is admin
  Future<bool> isUserAdmin(String userId) async {
    try {
      final user = await getUserById(userId);
      return user?.isAdmin ?? false;
    } catch (e) {
      return false;
    }
  }
}
