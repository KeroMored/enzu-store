import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../errors/exceptions.dart';
import 'firebase_service.dart';

class AuthService {
  final FirebaseService _firebaseService;

  AuthService(this._firebaseService);

  FirebaseAuth get _auth => _firebaseService.auth;
  FirebaseFirestore get _firestore => _firebaseService.firestore;

  /// Get current Firebase user
  User? get currentFirebaseUser => _auth.currentUser;

  /// Get current user (alias for compatibility)
  User? get currentUser => _auth.currentUser;

  /// Stream of auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Sign in with email and password
  Future<User> signIn(String email, String password) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user == null) {
        throw const AuthenticationException('Sign in failed');
      }

      _firebaseService.logger.i('User signed in: ${userCredential.user!.uid}');
      
      // Create/update user in Firestore
      await _createOrUpdateUser(userCredential.user!);
      
      return userCredential.user!;
    } on FirebaseAuthException catch (e) {
      _firebaseService.logger.e('Sign in failed', error: e);
      throw AuthenticationException(_mapAuthError(e.code));
    }
  }

  /// Sign in with email and password (alias for compatibility)
  Future<User> signInWithEmailAndPassword(String email, String password) async {
    return signIn(email, password);
  }

  /// Sign up with email and password
  Future<User> signUp(String email, String password, String displayName) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user == null) {
        throw const AuthenticationException('Sign up failed');
      }

      await userCredential.user!.updateDisplayName(displayName);
      _firebaseService.logger.i('User signed up: ${userCredential.user!.uid}');

      return userCredential.user!;
    } on FirebaseAuthException catch (e) {
      _firebaseService.logger.e('Sign up failed', error: e);
      throw AuthenticationException(_mapAuthError(e.code));
    }
  }

  /// Sign in with Google
  Future<User> signInWithGoogle() async {
    try {
      // Create Google Sign-In provider
      final googleProvider = GoogleAuthProvider();
      
      // Sign in with popup (for web)
      final userCredential = await _auth.signInWithPopup(googleProvider);

      if (userCredential.user == null) {
        throw const AuthenticationException('Google sign-in failed');
      }

      _firebaseService.logger.i('User signed in with Google: ${userCredential.user!.uid}');
      
      // Create/update user in Firestore
      await _createOrUpdateUser(userCredential.user!);
      
      return userCredential.user!;
    } on FirebaseAuthException catch (e) {
      // Handle popup closed by user
      if (e.code == 'popup-closed-by-user') {
        _firebaseService.logger.w('Google sign-in popup closed by user');
        throw const AuthenticationException('تم إلغاء تسجيل الدخول');
      }
      _firebaseService.logger.e('Google sign-in failed', error: e);
      throw AuthenticationException(_mapAuthError(e.code));
    } catch (e) {
      _firebaseService.logger.e('Google sign-in failed', error: e);
      throw AuthenticationException('فشل تسجيل الدخول بجوجل');
    }
  }

  /// Create or update user document in Firestore
  Future<void> _createOrUpdateUser(User firebaseUser) async {
    try {
      final userDoc = _firestore.collection('users').doc(firebaseUser.uid);
      final docSnapshot = await userDoc.get();

      if (docSnapshot.exists) {
        // Update existing user
        await userDoc.update({
          'displayName': firebaseUser.displayName ?? 'مستخدم',
          'photoUrl': firebaseUser.photoURL,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        // Create new user with default role 'user'
        await userDoc.set({
          'email': firebaseUser.email!,
          'displayName': firebaseUser.displayName ?? 'مستخدم',
          'photoUrl': firebaseUser.photoURL,
          'phoneNumber': firebaseUser.phoneNumber,
          'role': 'user', // Default role
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
          'isActive': true,
        });
        
        _firebaseService.logger.i('Created new user profile: ${firebaseUser.uid}');
      }
    } catch (e) {
      _firebaseService.logger.e('Failed to create/update user in Firestore', error: e);
      // Don't throw - allow authentication to succeed even if Firestore update fails
    }
  }

  /// Sign in with Phone Number
  /// Returns a confirmation result that can be used to verify the code
  Future<ConfirmationResult> signInWithPhoneNumber(String phoneNumber) async {
    try {
      final confirmationResult = await _auth.signInWithPhoneNumber(phoneNumber);
      _firebaseService.logger.i('Phone verification code sent to: $phoneNumber');
      return confirmationResult;
    } on FirebaseAuthException catch (e) {
      _firebaseService.logger.e('Phone sign-in failed', error: e);
      throw AuthenticationException(_mapAuthError(e.code));
    } catch (e) {
      _firebaseService.logger.e('Phone sign-in failed', error: e);
      throw AuthenticationException('فشل إرسال رمز التحقق');
    }
  }

  /// Verify phone number with code
  Future<User> verifyPhoneCode(ConfirmationResult confirmationResult, String code) async {
    try {
      final userCredential = await confirmationResult.confirm(code);
      
      if (userCredential.user == null) {
        throw const AuthenticationException('Phone verification failed');
      }

      _firebaseService.logger.i('User verified phone: ${userCredential.user!.uid}');
      return userCredential.user!;
    } on FirebaseAuthException catch (e) {
      _firebaseService.logger.e('Phone verification failed', error: e);
      throw AuthenticationException(_mapAuthError(e.code));
    } catch (e) {
      _firebaseService.logger.e('Phone verification failed', error: e);
      throw AuthenticationException('رمز التحقق غير صحيح');
    }
  }

  /// Check if current user is admin
  Future<bool> isCurrentUserAdmin() async {
    try {
      final user = currentUser;
      if (user == null) return false;

      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (!userDoc.exists) return false;

      final data = userDoc.data();
      return data?['role'] == 'admin';
    } catch (e) {
      _firebaseService.logger.e('Failed to check admin status', error: e);
      return false;
    }
  }

  /// Get current user role
  Future<String> getCurrentUserRole() async {
    try {
      final user = currentUser;
      if (user == null) return 'guest';

      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (!userDoc.exists) return 'user';

      final data = userDoc.data();
      return data?['role'] ?? 'user';
    } catch (e) {
      _firebaseService.logger.e('Failed to get user role', error: e);
      return 'user';
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      _firebaseService.logger.i('User signed out');
    } catch (e) {
      _firebaseService.logger.e('Sign out failed', error: e);
      throw ServerException('Sign out failed: $e');
    }
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      _firebaseService.logger.i('Password reset email sent to: $email');
    } on FirebaseAuthException catch (e) {
      _firebaseService.logger.e('Send password reset email failed', error: e);
      throw AuthenticationException(_mapAuthError(e.code));
    }
  }

  /// Map Firebase Auth error codes to user-friendly messages
  String _mapAuthError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No user found with this email';
      case 'wrong-password':
        return 'Wrong password';
      case 'invalid-email':
        return 'Invalid email address';
      case 'user-disabled':
        return 'This account has been disabled';
      case 'email-already-in-use':
        return 'An account already exists with this email';
      case 'operation-not-allowed':
        return 'Operation not allowed';
      case 'weak-password':
        return 'Password is too weak';
      case 'invalid-credential':
        return 'Invalid credentials';
      case 'network-request-failed':
        return 'Network error. Please check your connection';
      default:
        return 'Authentication failed: $code';
    }
  }
}
