import 'package:go_router/go_router.dart';
import '../../core/services/auth_service.dart';
import '../../data/repositories/user_repository.dart';

class RouteGuards {
  final AuthService authService;
  final UserRepository userRepository;

  RouteGuards({required this.authService, required this.userRepository});

  /// Check if user should be redirected based on auth state
  Future<String?> checkAuthRedirect(GoRouterState state) async {
    final currentPath = state.matchedLocation;
    final isAdminRoute = currentPath.startsWith('/admin');
    final isAdminLogin = currentPath == '/admin/login';

    // Admin routes protection
    if (isAdminRoute && !isAdminLogin) {
      final user = authService.currentFirebaseUser;

      // Not authenticated
      if (user == null) {
        return '/admin/login';
      }

      // Check if user is admin (with timeout for web)
      try {
        final isAdmin = await userRepository.isUserAdmin(user.uid).timeout(
          const Duration(seconds: 3),
          onTimeout: () {
            print('Admin check timeout - denying access for safety');
            return false;
          },
        );
        
        if (!isAdmin) {
          print('User ${user.uid} is not admin - redirecting to login');
          return '/admin/login';
        }
        
        print('User ${user.uid} is admin - allowing access');
      } catch (e) {
        print('Admin check error: $e');
        // On error, redirect to login for safety
        return '/admin/login';
      }
    }

    // If authenticated and trying to access admin login, redirect to dashboard
    if (isAdminLogin) {
      final user = authService.currentFirebaseUser;
      if (user != null) {
        try {
          final isAdmin = await userRepository.isUserAdmin(user.uid).timeout(
            const Duration(seconds: 3),
            onTimeout: () => false,
          );
          
          if (isAdmin) {
            return '/admin';
          }
        } catch (e) {
          print('Login redirect check error: $e');
          // Continue to login page
        }
      }
    }

    return null; // No redirect needed
  }
}
