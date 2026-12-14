# Setup Guide - دليل الإعداد

## ✅ Architecture Implemented

The project now follows a clean, practical architecture:

```
lib/
├── app/                        # Application layer
│   ├── app.dart               # Main app configuration
│   ├── router/                # Navigation
│   │   ├── app_router.dart   # Route configuration
│   │   └── route_guards.dart # Auth guards
│   ├── theme/                 # UI theme
│   │   ├── app_colors.dart
│   │   ├── app_text_styles.dart
│   │   └── app_theme.dart
│   └── localization/          # i18n
│       ├── app_ar.arb
│       └── app_en.arb
│
├── core/                       # Core infrastructure
│   ├── constants/             # App constants
│   ├── errors/                # Error handling
│   ├── network/               # Network utilities
│   ├── services/              # Core services
│   │   ├── firebase_service.dart
│   │   ├── auth_service.dart
│   │   └── storage_service.dart
│   ├── utils/                 # Utilities
│   └── widgets/               # Reusable widgets
│
├── data/                       # Data layer
│   ├── models/                # Data models
│   │   ├── user_model.dart
│   │   ├── product_model.dart
│   │   ├── order_model.dart
│   │   ├── cart_model.dart
│   │   ├── shipping_address_model.dart
│   │   ├── category_model.dart
│   │   ├── expense_model.dart
│   │   └── inventory_movement_model.dart
│   ├── repositories/          # Data repositories
│   │   ├── user_repository.dart
│   │   └── product_repository.dart
│   └── datasources/           # Data sources
│
├── features/                   # Feature modules
│   ├── home/
│   ├── catalog/
│   ├── product_details/
│   ├── cart/
│   ├── checkout/
│   ├── orders/
│   ├── admin/
│   ├── inventory/
│   └── accounting/
│
└── main.dart                   # Entry point
```

---

## 🔧 Firebase Configuration Required

### 1. Setup Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project or use existing one
3. Add a Web app
4. Copy the Firebase configuration

### 2. Configure web/index.html

Add Firebase SDK and configuration before `</body>` tag:

```html
<!-- Firebase SDK -->
<script src="https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.7.0/firebase-auth-compat.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.7.0/firebase-firestore-compat.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.7.0/firebase-storage-compat.js"></script>

<!-- Firebase Configuration -->
<script>
  const firebaseConfig = {
    apiKey: "YOUR_API_KEY",
    authDomain: "YOUR_AUTH_DOMAIN",
    projectId: "YOUR_PROJECT_ID",
    storageBucket: "YOUR_STORAGE_BUCKET",
    messagingSenderId: "YOUR_MESSAGING_SENDER_ID",
    appId: "YOUR_APP_ID"
  };
  
  firebase.initializeApp(firebaseConfig);
</script>
```

### 3. Enable Firebase Services

Enable the following in Firebase Console:

- **Authentication** → Email/Password
- **Firestore Database** → Create database
- **Storage** → Enable storage

### 4. Firestore Security Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    function isAdmin() {
      return request.auth != null && 
             get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    match /products/{productId} {
      allow read: if true;
      allow write: if isAdmin();
    }
    
    match /orders/{orderId} {
      allow read: if request.auth != null;
      allow create: if true;
      allow update: if isAdmin();
    }
    
    match /categories/{categoryId} {
      allow read: if true;
      allow write: if isAdmin();
    }
    
    match /expenses/{expenseId} {
      allow read, write: if isAdmin();
    }
    
    match /inventoryMovements/{movementId} {
      allow read, write: if isAdmin();
    }
  }
}
```

### 5. Storage Security Rules

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    function isAdmin() {
      return request.auth != null &&
             firestore.get(/databases/(default)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    match /products/images/{imageId} {
      allow read: if true;
      allow write: if isAdmin() &&
                     request.resource.size < 5 * 1024 * 1024 &&
                     request.resource.contentType.matches('image/.*');
    }
  }
}
```

---

## 🚀 Running the Application

### Install Dependencies

```bash
flutter pub get
```

### Run on Chrome

```bash
flutter run -d chrome
```

### Build for Production

```bash
flutter build web --release
```

---

## 📦 Implemented Files

### Core Services (3 files)
- ✅ `core/services/firebase_service.dart` - Firebase initialization and singleton
- ✅ `core/services/auth_service.dart` - Authentication operations
- ✅ `core/services/storage_service.dart` - File upload/download

### Data Models (8 files)
- ✅ `data/models/user_model.dart` - User with role-based access
- ✅ `data/models/product_model.dart` - Product with bilingual support
- ✅ `data/models/order_model.dart` - Order with guest checkout support
- ✅ `data/models/cart_model.dart` - Shopping cart
- ✅ `data/models/shipping_address_model.dart` - Delivery address
- ✅ `data/models/category_model.dart` - Product categories
- ✅ `data/models/expense_model.dart` - Business expenses
- ✅ `data/models/inventory_movement_model.dart` - Stock movements

### Repositories (2 files)
- ✅ `data/repositories/user_repository.dart` - User CRUD operations
- ✅ `data/repositories/product_repository.dart` - Product CRUD with pagination

### Routing (2 files)
- ✅ `app/router/app_router.dart` - Complete route configuration
- ✅ `app/router/route_guards.dart` - Admin route protection

### Application (2 files)
- ✅ `main.dart` - Entry point with Firebase initialization
- ✅ `app/app.dart` - App configuration with providers

### Feature Pages (12 files)
- ✅ `features/home/presentation/pages/home_page.dart`
- ✅ `features/catalog/presentation/pages/catalog_page.dart`
- ✅ `features/product_details/presentation/pages/product_details_page.dart`
- ✅ `features/cart/presentation/pages/cart_page.dart`
- ✅ `features/checkout/presentation/pages/checkout_page.dart`
- ✅ `features/orders/presentation/pages/orders_page.dart`
- ✅ `features/admin/presentation/pages/admin_login_page.dart`
- ✅ `features/admin/presentation/pages/admin_dashboard_page.dart`
- ✅ `features/admin/presentation/pages/admin_products_page.dart`
- ✅ `features/admin/presentation/pages/admin_orders_page.dart`
- ✅ `features/inventory/presentation/pages/inventory_page.dart`
- ✅ `features/accounting/presentation/pages/accounting_page.dart`

**Total: 29 new/modified files**

---

## 🎯 Key Features

### ✅ Implemented

1. **Clean Architecture** - Clear separation of concerns
2. **Firebase Integration** - Auth, Firestore, Storage
3. **Routing** - go_router with admin guards
4. **State Management** - Ready for flutter_bloc
5. **Services Layer** - Centralized Firebase access
6. **Repository Pattern** - Data abstraction
7. **Type-safe Models** - All entities with serialization
8. **Logging** - Structured logging with logger package
9. **Error Handling** - Custom exceptions and mapping
10. **Pagination Support** - In product repository
11. **RTL Support** - Arabic language ready
12. **Theme System** - Professional design system

### 📝 Ready to Implement

1. **Cubits** - State management for each feature
2. **UI Components** - Complete widget implementations
3. **Business Logic** - Multi-step workflows
4. **Validation** - Form validation
5. **Caching** - Offline support
6. **Search** - Product search functionality
7. **Analytics** - Business metrics

---

## 🧪 Testing

The foundation is ready for testing:

```bash
# Run tests
flutter test

# Run with coverage
flutter test --coverage
```

---

## 📝 Next Steps

1. **Configure Firebase** (Required before running)
   - Add Firebase config to `web/index.html`
   - Enable Authentication
   - Create Firestore database
   - Enable Storage

2. **Create First Admin User**
   - Register in the app
   - Go to Firestore Console
   - Update user document: set `role` to `"admin"`

3. **Implement Features**
   - Add Cubits for state management
   - Build UI components
   - Implement business logic
   - Add validation

4. **Test Thoroughly**
   - Unit tests for models and repositories
   - Widget tests for UI components
   - Integration tests for workflows

---

## 🔍 Architecture Benefits

### Clean Separation
- **app/** - Application configuration
- **core/** - Shared infrastructure
- **data/** - Models and repositories
- **features/** - Feature-specific code

### Maintainability
- Single responsibility per file
- Clear dependencies
- Easy to test
- Easy to extend

### Scalability
- Add new features without affecting existing code
- Independent feature modules
- Shared infrastructure

### Type Safety
- All models with proper types
- Repository interfaces
- Error handling with custom exceptions

---

## 🐛 Troubleshooting

### Firebase not initialized
- Check `web/index.html` has Firebase SDK
- Verify Firebase config is correct
- Check browser console for errors

### Routes not working
- Ensure all pages are imported in `app_router.dart`
- Check route paths match exactly

### Admin access denied
- Verify user document has `role: "admin"` in Firestore
- Check Firestore security rules allow admin operations

---

## 📚 Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [Firebase Documentation](https://firebase.google.com/docs)
- [go_router Documentation](https://pub.dev/packages/go_router)
- [flutter_bloc Documentation](https://bloclibrary.dev/)

---

**Status:** ✅ Foundation Complete - Ready for Feature Development  
**Last Updated:** October 26, 2026
