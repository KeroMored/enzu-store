class AppConstants {
  // App Info
  static const String appName = 'Fashion Store';
  static const String appNameAr = 'متجر الموضة';
  
  // Pagination
  static const int productsPerPage = 20;
  static const int ordersPerPage = 50;
  
  // Image
  static const int maxImageSizeInBytes = 5 * 1024 * 1024; // 5MB
  static const List<String> allowedImageExtensions = ['jpg', 'jpeg', 'png', 'webp'];
  
  // Cart
  static const String cartStorageKey = 'shopping_cart';
  static const int maxCartItems = 99;
  
  // Order Status
  static const String orderStatusPending = 'pending';
  static const String orderStatusProcessing = 'processing';
  static const String orderStatusShipped = 'shipped';
  static const String orderStatusDelivered = 'delivered';
  static const String orderStatusCancelled = 'cancelled';
  
  // User Roles
  static const String roleAdmin = 'admin';
  static const String roleCustomer = 'customer';
  static const String roleGuest = 'guest';
  
  // Product Categories
  static const List<String> productCategories = [
    'watches_men',
    'watches_women',
    'bags',
    'handbags',
    'belts',
    'wallets',
    'perfumes',
    'clothing',
    'accessories',
  ];
  
  // Currency
  static const String currencySymbol = 'L.E';
  static const String currencySymbolAr = 'L.E';
  
  // Date Format
  static const String dateFormat = 'yyyy-MM-dd';
  static const String dateTimeFormat = 'yyyy-MM-dd HH:mm';
  
  // Validation
  static const int minPasswordLength = 8;
  static const int minProductNameLength = 3;
  static const int maxProductNameLength = 100;
  static const int maxProductDescriptionLength = 1000;
  
  // Cache Duration
  static const Duration cacheExpiration = Duration(hours: 1);
  
  // Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);

  AppConstants._();
}
