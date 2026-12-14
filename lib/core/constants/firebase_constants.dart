class FirebaseConstants {
  // Collection Names
  static const String usersCollection = 'users';
  static const String productsCollection = 'products';
  static const String ordersCollection = 'orders';
  static const String categoriesCollection = 'categories';
  static const String inventoryCollection = 'inventory';
  static const String expensesCollection = 'expenses';
  static const String salesCollection = 'sales';
  
  // Storage Paths
  static const String productImagesPath = 'products/images';
  static const String categoryImagesPath = 'categories/images';
  static const String userAvatarsPath = 'users/avatars';
  
  // Firestore Fields - Products
  static const String fieldProductId = 'id';
  static const String fieldProductName = 'name';
  static const String fieldProductNameAr = 'nameAr';
  static const String fieldProductDescription = 'description';
  static const String fieldProductDescriptionAr = 'descriptionAr';
  static const String fieldProductPrice = 'price';
  static const String fieldProductCostPrice = 'costPrice';
  static const String fieldProductCategory = 'category';
  static const String fieldProductImages = 'images';
  static const String fieldProductStock = 'stock';
  static const String fieldProductIsActive = 'isActive';
  static const String fieldProductCreatedAt = 'createdAt';
  static const String fieldProductUpdatedAt = 'updatedAt';
  
  // Firestore Fields - Orders
  static const String fieldOrderId = 'id';
  static const String fieldOrderNumber = 'orderNumber';
  static const String fieldOrderUserId = 'userId';
  static const String fieldOrderItems = 'items';
  static const String fieldOrderTotal = 'total';
  static const String fieldOrderStatus = 'status';
  static const String fieldOrderShippingAddress = 'shippingAddress';
  static const String fieldOrderCustomerName = 'customerName';
  static const String fieldOrderCustomerPhone = 'customerPhone';
  static const String fieldOrderCustomerEmail = 'customerEmail';
  static const String fieldOrderCreatedAt = 'createdAt';
  static const String fieldOrderUpdatedAt = 'updatedAt';
  
  // Firestore Fields - Users
  static const String fieldUserId = 'id';
  static const String fieldUserEmail = 'email';
  static const String fieldUserDisplayName = 'displayName';
  static const String fieldUserRole = 'role';
  static const String fieldUserCreatedAt = 'createdAt';
  
  // Firestore Fields - Expenses
  static const String fieldExpenseId = 'id';
  static const String fieldExpenseAmount = 'amount';
  static const String fieldExpenseCategory = 'category';
  static const String fieldExpenseDescription = 'description';
  static const String fieldExpenseDate = 'date';
  static const String fieldExpenseCreatedBy = 'createdBy';

  FirebaseConstants._();
}
