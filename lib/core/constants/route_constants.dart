class RouteConstants {
  // Public Routes
  static const String home = '/';
  static const String products = '/products';
  static const String productDetail = '/products/:id';
  static const String categoryProducts = '/category/:category';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String orderConfirmation = '/order-confirmation/:orderId';
  
  // Auth Routes
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  
  // Admin Routes
  static const String adminDashboard = '/admin';
  static const String adminProducts = '/admin/products';
  static const String adminAddProduct = '/admin/products/add';
  static const String adminEditProduct = '/admin/products/edit/:id';
  static const String adminOrders = '/admin/orders';
  static const String adminOrderDetail = '/admin/orders/:id';
  static const String adminInventory = '/admin/inventory';
  static const String adminExpenses = '/admin/expenses';
  static const String adminAnalytics = '/admin/analytics';
  
  // Route Names
  static const String homeRouteName = 'home';
  static const String productsRouteName = 'products';
  static const String productDetailRouteName = 'product-detail';
  static const String categoryProductsRouteName = 'category-products';
  static const String cartRouteName = 'cart';
  static const String checkoutRouteName = 'checkout';
  static const String orderConfirmationRouteName = 'order-confirmation';
  static const String loginRouteName = 'login';
  static const String registerRouteName = 'register';
  static const String forgotPasswordRouteName = 'forgot-password';
  static const String adminDashboardRouteName = 'admin-dashboard';
  static const String adminProductsRouteName = 'admin-products';
  static const String adminAddProductRouteName = 'admin-add-product';
  static const String adminEditProductRouteName = 'admin-edit-product';
  static const String adminOrdersRouteName = 'admin-orders';
  static const String adminOrderDetailRouteName = 'admin-order-detail';
  static const String adminInventoryRouteName = 'admin-inventory';
  static const String adminExpensesRouteName = 'admin-expenses';
  static const String adminAnalyticsRouteName = 'admin-analytics';

  RouteConstants._();
}
