import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../data/models/user_model.dart';

abstract class AuthRepository {
  /// Sign in with email and password
  Future<Either<Failure, UserModel>> signIn(String email, String password);

  /// Sign up with email, password, and display name
  Future<Either<Failure, UserModel>> signUp(
    String email,
    String password,
    String displayName,
  );

  /// Sign out current user
  Future<Either<Failure, void>> signOut();

  /// Get current authenticated user
  Future<Either<Failure, UserModel?>> getCurrentUser();

  /// Stream of authentication state changes
  Stream<UserModel?> get authStateChanges;

  /// Send password reset email
  Future<Either<Failure, void>> sendPasswordResetEmail(String email);

  /// Check if email is already registered
  Future<Either<Failure, bool>> isEmailRegistered(String email);
}
