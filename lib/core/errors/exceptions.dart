class ServerException implements Exception {
  final String message;
  const ServerException([this.message = 'Server error occurred']);

  @override
  String toString() => message;
}

class CacheException implements Exception {
  final String message;
  const CacheException([this.message = 'Cache error occurred']);

  @override
  String toString() => message;
}

class NetworkException implements Exception {
  final String message;
  const NetworkException([this.message = 'No internet connection']);

  @override
  String toString() => message;
}

class AuthenticationException implements Exception {
  final String message;
  const AuthenticationException([this.message = 'Authentication failed']);

  @override
  String toString() => message;
}

class ValidationException implements Exception {
  final String message;
  const ValidationException([this.message = 'Validation failed']);

  @override
  String toString() => message;
}

class NotFoundException implements Exception {
  final String message;
  const NotFoundException([this.message = 'Resource not found']);

  @override
  String toString() => message;
}

class PermissionException implements Exception {
  final String message;
  const PermissionException([this.message = 'Permission denied']);

  @override
  String toString() => message;
}

class InsufficientStockException implements Exception {
  final String message;
  const InsufficientStockException([this.message = 'Insufficient stock']);

  @override
  String toString() => message;
}

/// An order was refused by the `createOrder` Cloud Function.
///
/// [code] is the function's stable machine code (`price-changed`,
/// `out-of-stock`, ...) and [message] is the Arabic text to show the customer.
class OrderCreationException implements Exception {
  final String code;
  final String message;

  const OrderCreationException(this.code, this.message);

  @override
  String toString() => message;
}
