import '../../../../data/models/admin_user_model.dart';

abstract class AdminAuthState {}

class AdminAuthInitial extends AdminAuthState {}

class AdminAuthLoading extends AdminAuthState {}

class AdminAuthAuthenticated extends AdminAuthState {
  final AdminUserModel admin;

  AdminAuthAuthenticated(this.admin);
}

class AdminAuthUnauthenticated extends AdminAuthState {}

class AdminAuthUnauthorized extends AdminAuthState {
  final String message;

  AdminAuthUnauthorized(this.message);
}

class AdminAuthError extends AdminAuthState {
  final String message;

  AdminAuthError(this.message);
}
