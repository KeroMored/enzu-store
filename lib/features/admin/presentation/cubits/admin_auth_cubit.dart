import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../data/repositories/admin_repository.dart';
import '../../../../data/models/admin_user_model.dart';
import 'admin_auth_state.dart';

class AdminAuthCubit extends Cubit<AdminAuthState> {
  final AuthService _authService;
  final AdminRepository _adminRepository;
  AdminUserModel? _currentAdmin;

  AdminAuthCubit(this._authService, this._adminRepository)
    : super(AdminAuthInitial()) {
    _checkAuthStatus();
  }

  AdminUserModel? get currentAdmin => _currentAdmin;

  /// Check current auth status
  Future<void> _checkAuthStatus() async {
    final user = _authService.currentUser;

    if (user == null) {
      emit(AdminAuthUnauthenticated());
      return;
    }

    // Check if user is admin
    final admin = await _adminRepository.getAdminById(user.uid);

    if (admin == null) {
      emit(AdminAuthUnauthorized('ليس لديك صلاحيات الوصول للوحة التحكم'));
      return;
    }

    if (!admin.isActive) {
      emit(AdminAuthUnauthorized('حسابك الإداري غير مفعل'));
      return;
    }

    _currentAdmin = admin;
    await _adminRepository.updateLastLogin(user.uid);
    emit(AdminAuthAuthenticated(admin));
  }

  /// Sign in with Google
  Future<void> signInWithGoogle() async {
    emit(AdminAuthLoading());

    try {
      // Authenticate with Google
      final userCredential = await _authService.signInWithGoogle();

      // Check if email is kerolesmored@gmail.com
      if (userCredential.email != 'kerolesmored@gmail.com') {
        await _authService.signOut();
        emit(AdminAuthUnauthorized('ليس لديك صلاحيات الوصول للوحة التحكم'));
        return;
      }

      // Try to get existing admin record
      var admin = await _adminRepository.getAdminById(userCredential.uid);

      // If admin doesn't exist, create one
      if (admin == null) {
        final newAdmin = AdminUserModel(
          id: userCredential.uid,
          email: userCredential.email!,
          displayName: userCredential.displayName ?? 'Admin',
          role: AdminRole.superAdmin,
          isActive: true,
          createdAt: DateTime.now(),
          lastLoginAt: DateTime.now(),
        );
        
        await _adminRepository.createAdminUser(newAdmin);
        admin = newAdmin;
      } else {
        if (!admin.isActive) {
          await _authService.signOut();
          emit(AdminAuthUnauthorized('حسابك الإداري غير مفعل'));
          return;
        }
        await _adminRepository.updateLastLogin(userCredential.uid);
      }

      _currentAdmin = admin;
      emit(AdminAuthAuthenticated(admin));
    } catch (e) {
      emit(AdminAuthError('خطأ في تسجيل الدخول: $e'));
    }
  }

  /// Sign in with email and password
  Future<void> signIn(String email, String password) async {
    emit(AdminAuthLoading());

    try {
      // Authenticate with Firebase
      final userCredential = await _authService.signInWithEmailAndPassword(
        email,
        password,
      );

      // Verify admin access
      final admin = await _adminRepository.getAdminById(userCredential.uid);

      if (admin == null) {
        await _authService.signOut();
        emit(AdminAuthUnauthorized('ليس لديك صلاحيات الوصول للوحة التحكم'));
        return;
      }

      if (!admin.isActive) {
        await _authService.signOut();
        emit(AdminAuthUnauthorized('حسابك الإداري غير مفعل'));
        return;
      }

      _currentAdmin = admin;
      await _adminRepository.updateLastLogin(userCredential.uid);
      emit(AdminAuthAuthenticated(admin));
    } catch (e) {
      emit(AdminAuthError('خطأ في تسجيل الدخول: $e'));
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      await _authService.signOut();
      _currentAdmin = null;
      emit(AdminAuthUnauthenticated());
    } catch (e) {
      emit(AdminAuthError('فشل تسجيل الخروج'));
    }
  }

  /// Refresh current admin data
  Future<void> refreshAdmin() async {
    if (_currentAdmin == null) return;

    final admin = await _adminRepository.getAdminById(_currentAdmin!.id);

    if (admin == null || !admin.isActive) {
      await signOut();
      return;
    }

    _currentAdmin = admin;
    emit(AdminAuthAuthenticated(admin));
  }
}
