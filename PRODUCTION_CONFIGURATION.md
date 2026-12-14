# Production Configuration Guide
**Project:** Premium Fashion E-commerce Platform  
**Last Updated:** January 15, 2024

---

## Table of Contents
1. [Firebase Project Configuration](#1-firebase-project-configuration)
2. [Authentication Setup](#2-authentication-setup)
3. [Firestore Configuration](#3-firestore-configuration)
4. [Storage Configuration](#4-storage-configuration)
5. [Security Rules Deployment](#5-security-rules-deployment)
6. [Required Indexes](#6-required-indexes)
7. [Environment Configuration](#7-environment-configuration)
8. [Performance Optimization](#8-performance-optimization)

---

## 1. Firebase Project Configuration

### 1.1 Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project"
3. Enter project name (e.g., "ecommerce-prod")
4. Enable Google Analytics (recommended)
5. Create project

### 1.2 Enable Required Services

**Required Services:**
- ✅ Authentication
- ✅ Cloud Firestore
- ✅ Storage
- ✅ Hosting

**Navigate to each service and click "Get Started"**

---

### 1.3 Register Web App

1. Project Settings → General
2. Scroll to "Your apps"
3. Click "Add app" → Web (</>) icon
4. App nickname: "E-commerce Web"
5. ✅ Check "Also set up Firebase Hosting"
6. Click "Register app"

**Copy the Firebase configuration:**

```javascript
const firebaseConfig = {
  apiKey: "AIza...",
  authDomain: "your-project.firebaseapp.com",
  projectId: "your-project-id",
  storageBucket: "your-project-id.appspot.com",
  messagingSenderId: "123456789",
  appId: "1:123456789:web:abc123"
};
```

**Save this configuration** - you'll need it in step 1.4

---

### 1.4 Add Firebase Config to App

**File:** `web/index.html`

**Find this section** (around line 40):

```html
<!-- Firebase Configuration -->
<script>
  // TODO: Replace with your Firebase project configuration
  const firebaseConfig = {
    apiKey: "YOUR_API_KEY",
    authDomain: "your-project.firebaseapp.com",
    projectId: "your-project-id",
    storageBucket: "your-project-id.appspot.com",
    messagingSenderId: "123456789",
    appId: "1:123456789:web:abc123"
  };
  firebase.initializeApp(firebaseConfig);
</script>
```

**Replace with your actual configuration from step 1.3**

⚠️ **IMPORTANT:** 
- Never commit API keys to public repositories
- For production, consider using environment variables
- Firebase API keys are safe for client-side use (protected by security rules)

---

## 2. Authentication Setup

### 2.1 Enable Email/Password Provider

1. Firebase Console → Authentication
2. Click "Sign-in method" tab
3. Click "Email/Password"
4. Toggle "Enable"
5. Click "Save"

### 2.2 Configure Authorized Domains

1. Authentication → Settings → Authorized domains
2. Add your production domain:
   - `your-domain.com`
   - `www.your-domain.com`
3. Firebase Hosting domain is auto-authorized:
   - `your-project.web.app`
   - `your-project.firebaseapp.com`

### 2.3 Email Templates (Optional)

Customize email templates for:
- Password reset
- Email verification
- Email change

Location: Authentication → Templates

---

## 3. Firestore Configuration

### 3.1 Create Database

1. Firebase Console → Firestore Database
2. Click "Create database"
3. **IMPORTANT:** Select "Production mode"
4. Choose location:
   - Recommended: `europe-west1` (Belgium) or `us-central1` (Iowa)
   - Closer to your users = lower latency
5. Click "Enable"

### 3.2 Collections Structure

**Required Collections:**

```
ecommerce (root)
├── products/
│   └── {productId}
│       ├── id: string
│       ├── name: string
│       ├── description: string
│       ├── price: number
│       ├── costPrice: number (admin only)
│       ├── stockQuantity: number
│       ├── category: string
│       ├── imageUrls: string[]
│       ├── isActive: boolean
│       ├── createdAt: timestamp
│       └── updatedAt: timestamp
│
├── categories/
│   └── {categoryId}
│       ├── id: string
│       ├── name: string
│       ├── description: string
│       ├── imageUrl: string
│       ├── displayOrder: number
│       └── isActive: boolean
│
├── orders/
│   └── {orderId}
│       ├── orderId: string
│       ├── orderNumber: string
│       ├── customerId: string | null
│       ├── status: string
│       ├── items: array (OrderLineItems)
│       ├── subtotal: number
│       ├── shippingFee: number
│       ├── total: number
│       ├── shippingAddress: map
│       ├── payment: map
│       ├── trackingToken: string
│       ├── idempotencyKey: string
│       ├── createdAt: timestamp
│       └── updatedAt: timestamp
│
├── admins/
│   └── {userId} (Firebase Auth UID)
│       ├── userId: string
│       ├── email: string
│       ├── displayName: string
│       ├── role: string (superAdmin | admin | staff)
│       ├── isActive: boolean
│       ├── createdAt: timestamp
│       └── createdBy: string
│
└── expenses/
    └── {expenseId}
        ├── expenseId: string
        ├── category: string
        ├── amount: number
        ├── description: string
        ├── date: timestamp
        ├── paymentMethod: string
        ├── supplierName: string | null
        ├── invoiceNumber: string | null
        ├── attachmentUrls: string[]
        ├── isVoided: boolean
        ├── voidReason: string | null
        ├── voidedAt: timestamp | null
        ├── voidedBy: string | null
        ├── createdAt: timestamp
        └── createdBy: string
```

---

## 4. Storage Configuration

### 4.1 Create Storage Bucket

1. Firebase Console → Storage
2. Click "Get started"
3. **IMPORTANT:** Select "Production mode"
4. Use default bucket location (same as Firestore)
5. Click "Done"

### 4.2 Folder Structure

```
gs://your-project.appspot.com/
├── products/
│   ├── {productId}_1.jpg
│   ├── {productId}_2.jpg
│   └── ...
│
└── expenses/
    ├── {expenseId}_receipt.pdf
    └── ...
```

**File Naming Convention:**
- Products: `{productId}_{index}.{extension}`
- Expenses: `{expenseId}_{type}.{extension}`

---

## 5. Security Rules Deployment

### 5.1 Review Rules

**Firestore Rules:** `firestore.rules`

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Helper functions
    function isAuthenticated() {
      return request.auth != null;
    }
    
    function isAdmin() {
      return isAuthenticated() && 
             exists(/databases/$(database)/documents/admins/$(request.auth.uid)) &&
             get(/databases/$(database)/documents/admins/$(request.auth.uid)).data.isActive == true;
    }
    
    // Products: Public read (active only, costPrice hidden), Admin write
    match /products/{productId} {
      allow read: if resource.data.isActive == true && 
                     (!request.query.keys().hasAny(['costPrice']));
      allow write: if isAdmin();
    }
    
    // Categories: Public read (active only), Admin write
    match /categories/{categoryId} {
      allow read: if resource.data.isActive == true;
      allow write: if isAdmin();
    }
    
    // Orders: Authenticated read (own orders or tracking token), Admin write
    match /orders/{orderId} {
      allow read: if isAuthenticated() && 
                     (resource.data.customerId == request.auth.uid || isAdmin()) ||
                     (resource.data.trackingToken == request.query.trackingToken && 
                      resource.data.shippingAddress.phoneNumber == request.query.phoneNumber);
      allow create: if true; // Guest checkout allowed
      allow update, delete: if isAdmin();
    }
    
    // Admins: Admin read/write only
    match /admins/{userId} {
      allow read: if isAdmin();
      allow create: if false; // Created manually
      allow update: if isAdmin();
      allow delete: if false; // Deactivate instead
    }
    
    // Expenses: Admin only
    match /expenses/{expenseId} {
      allow read, write: if isAdmin();
      allow delete: if false; // Void instead
    }
  }
}
```

**Storage Rules:** `storage.rules`

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    
    // Helper function
    function isAdmin() {
      return request.auth != null && 
             firestore.get(/databases/(default)/documents/admins/$(request.auth.uid)).data.isActive == true;
    }
    
    // Product images: Public read, Admin write
    match /products/{imageId} {
      allow read: if true;
      allow write: if isAdmin() && 
                      request.resource.size < 5 * 1024 * 1024 && // 5MB
                      request.resource.contentType.matches('image/(jpeg|png|webp)');
    }
    
    // Expense attachments: Admin only
    match /expenses/{fileId} {
      allow read, write: if isAdmin() && 
                            request.resource.size < 10 * 1024 * 1024 && // 10MB
                            request.resource.contentType.matches('image/(jpeg|png|webp)|application/pdf');
    }
  }
}
```

---

### 5.2 Deploy Rules

```bash
# Initialize Firebase (first time only)
firebase init

# Select:
# - Firestore
# - Storage
# - Hosting

# Deploy Firestore rules
firebase deploy --only firestore:rules

# Deploy Storage rules
firebase deploy --only storage

# Or deploy both at once
firebase deploy --only firestore:rules,storage
```

**Verify Deployment:**
1. Firebase Console → Firestore → Rules
2. Check "Last published" timestamp
3. Review rules content

---

## 6. Required Indexes

### 6.1 Why Indexes Are Needed

Firestore requires composite indexes for queries with:
- Multiple where() clauses
- where() + orderBy()
- Different fields in orderBy()

### 6.2 Required Indexes List

**Index 1: Orders by Status and Date**
- Collection: `orders`
- Fields:
  - status: Ascending
  - createdAt: Descending
- Query scope: Collection

**Index 2: Orders by Customer and Date**
- Collection: `orders`
- Fields:
  - customerId: Ascending
  - createdAt: Descending
- Query scope: Collection

**Index 3: Orders by Tracking Token**
- Collection: `orders`
- Fields:
  - trackingToken: Ascending
- Query scope: Collection

**Index 4: Products by Category and Status**
- Collection: `products`
- Fields:
  - category: Ascending
  - isActive: Ascending
  - createdAt: Descending
- Query scope: Collection

**Index 5: Expenses by Category and Date**
- Collection: `expenses`
- Fields:
  - category: Ascending
  - date: Descending
  - isVoided: Ascending
- Query scope: Collection

---

### 6.3 Create Indexes

**Method 1: Automatic (Recommended)**

When you run queries in the app, Firestore will show error messages with direct links to create indexes:

```
The query requires an index. You can create it here: https://console.firebase.google.com/...
```

Click the link and Firestore creates the index automatically.

**Method 2: Manual**

1. Firebase Console → Firestore → Indexes
2. Click "Create Index"
3. Fill in collection and fields
4. Click "Create"
5. Wait for index to build (~1-5 minutes)

**Method 3: CLI (Advanced)**

Create `firestore.indexes.json`:

```json
{
  "indexes": [
    {
      "collectionGroup": "orders",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "status", "order": "ASCENDING" },
        { "fieldPath": "createdAt", "order": "DESCENDING" }
      ]
    },
    {
      "collectionGroup": "orders",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "customerId", "order": "ASCENDING" },
        { "fieldPath": "createdAt", "order": "DESCENDING" }
      ]
    },
    {
      "collectionGroup": "orders",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "trackingToken", "order": "ASCENDING" }
      ]
    },
    {
      "collectionGroup": "products",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "category", "order": "ASCENDING" },
        { "fieldPath": "isActive", "order": "ASCENDING" },
        { "fieldPath": "createdAt", "order": "DESCENDING" }
      ]
    },
    {
      "collectionGroup": "expenses",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "category", "order": "ASCENDING" },
        { "fieldPath": "date", "order": "DESCENDING" },
        { "fieldPath": "isVoided", "order": "ASCENDING" }
      ]
    }
  ]
}
```

Deploy:
```bash
firebase deploy --only firestore:indexes
```

---

## 7. Environment Configuration

### 7.1 Development vs Production

**Development:**
- Use Firebase Emulator Suite
- Local Firestore, Auth, Storage
- Fast iteration, no costs

**Production:**
- Real Firebase project
- Live data
- Monitor costs

### 7.2 Environment Variables (Optional)

For sensitive configuration, use environment variables:

**Create `.env` file:**
```
FIREBASE_API_KEY=AIza...
FIREBASE_AUTH_DOMAIN=your-project.firebaseapp.com
FIREBASE_PROJECT_ID=your-project-id
FIREBASE_STORAGE_BUCKET=your-project-id.appspot.com
FIREBASE_MESSAGING_SENDER_ID=123456789
FIREBASE_APP_ID=1:123456789:web:abc123
```

**Add to `.gitignore`:**
```
.env
.env.local
.env.production
```

**Load in app** (requires flutter_dotenv package):
```dart
await dotenv.load(fileName: ".env");
final apiKey = dotenv.env['FIREBASE_API_KEY'];
```

---

### 7.3 Firebase Hosting Configuration

**File:** `firebase.json`

```json
{
  "firestore": {
    "rules": "firestore.rules",
    "indexes": "firestore.indexes.json"
  },
  "storage": {
    "rules": "storage.rules"
  },
  "hosting": {
    "public": "build/web",
    "ignore": [
      "firebase.json",
      "**/.*",
      "**/node_modules/**"
    ],
    "rewrites": [
      {
        "source": "**",
        "destination": "/index.html"
      }
    ],
    "headers": [
      {
        "source": "**/*.@(jpg|jpeg|gif|png|webp|svg|ico)",
        "headers": [
          {
            "key": "Cache-Control",
            "value": "public, max-age=31536000, immutable"
          }
        ]
      },
      {
        "source": "**/*.@(js|css)",
        "headers": [
          {
            "key": "Cache-Control",
            "value": "public, max-age=31536000, immutable"
          }
        ]
      }
    ]
  }
}
```

---

## 8. Performance Optimization

### 8.1 Firestore Performance

**Best Practices:**
- ✅ Use pagination (limit queries to 20-50 docs)
- ✅ Create indexes for all queries
- ✅ Use where() clauses to filter before orderBy()
- ✅ Avoid fetching entire collections
- ✅ Use snapshots only when real-time updates needed
- ✅ Cache data when possible

**Current Implementation:**
- ✅ Product catalog: paginated (20 items)
- ✅ Orders: filtered by status/date
- ⚠️ Financial reports: fetch all orders in range (needs pagination for >1000 orders)

---

### 8.2 Storage Performance

**Best Practices:**
- ✅ Use CDN URLs (automatic with Firebase Storage)
- ✅ Compress images before upload
- ✅ Use WebP format (25-35% smaller than JPEG)
- ✅ Generate thumbnails for different screen sizes
- ✅ Set cache headers (configured in firebase.json)

**To-Do:**
- ⚠️ Convert all images to WebP
- ⚠️ Generate responsive image sizes (400w, 800w, 1200w)

---

### 8.3 Caching Strategy

**Client-Side Caching:**
- ✅ Images: `cached_network_image` (disk + memory)
- ✅ Cart: SharedPreferences
- ⚠️ Product catalog: consider 5-minute cache
- ⚠️ Categories: consider 1-hour cache

**Firestore Persistence:**
```dart
// Enable offline persistence (already configured)
FirebaseFirestore.instance.settings = const Settings(
  persistenceEnabled: true,
  cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
);
```

---

## 9. Monitoring & Alerts

### 9.1 Firebase Performance Monitoring

1. Firebase Console → Performance
2. Click "Get Started"
3. Follow setup instructions (usually automatic)

**Metrics Tracked:**
- Page load times
- Network requests
- User flows

---

### 9.2 Firebase Crashlytics

1. Firebase Console → Crashlytics
2. Click "Get Started"
3. Add to pubspec.yaml:
```yaml
dependencies:
  firebase_crashlytics: ^latest
```

4. Initialize in main.dart:
```dart
await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
```

---

### 9.3 Budget Alerts

1. Google Cloud Console → Billing
2. Navigate to "Budgets & alerts"
3. Create budget:
   - Name: "Firebase Monthly Budget"
   - Amount: $50 (or your limit)
   - Alerts at: 50%, 90%, 100%
4. Add email notification

---

## 10. Security Checklist

### Pre-Launch Security Review

- [ ] Firebase security rules deployed
- [ ] Storage security rules deployed
- [ ] Admin user created with strong password
- [ ] API keys configured correctly
- [ ] Authorized domains set
- [ ] Cost price hidden from public queries
- [ ] Order price validation server-side
- [ ] Idempotency keys implemented
- [ ] Audit trails enabled
- [ ] No secrets in source code
- [ ] .env files in .gitignore

---

## 11. Production Deployment Verification

### After Deployment Checklist

- [ ] Homepage loads correctly
- [ ] Product catalog displays products
- [ ] Search and filters work
- [ ] Add to cart functions
- [ ] Cart persists on refresh
- [ ] Checkout completes successfully
- [ ] Order confirmation displays
- [ ] Admin login works
- [ ] Admin dashboard displays stats
- [ ] Financial reports calculate correctly
- [ ] No console errors
- [ ] Lighthouse score ≥80 (performance)
- [ ] All Firestore indexes created
- [ ] Security rules active
- [ ] Monitoring enabled

---

## 12. Support & Troubleshooting

### Common Issues

**Issue 1: "Missing or insufficient permissions"**
- **Cause:** Security rules not deployed
- **Fix:** Run `firebase deploy --only firestore:rules`

**Issue 2: "The query requires an index"**
- **Cause:** Composite index not created
- **Fix:** Click the error link to create index automatically

**Issue 3: "Admin user cannot login"**
- **Cause:** Admin document not created in Firestore
- **Fix:** See ADMIN_BOOTSTRAP.md

**Issue 4: "Cost prices visible to public"**
- **Cause:** Security rules not properly filtering fields
- **Fix:** Verify rules deployed, test with incognito browser

---

## 13. Contacts & Resources

**Firebase Documentation:**
- https://firebase.google.com/docs
- https://firebase.google.com/docs/firestore
- https://firebase.google.com/docs/storage
- https://firebase.google.com/docs/auth

**Firebase Console:**
- https://console.firebase.google.com/project/YOUR_PROJECT

**Support:**
- Firebase Support: https://firebase.google.com/support
- Stack Overflow: [firebase] [flutter] tags

**Project Admin:**
- Email: KrullusMoreed@gmail.com

---

**Configuration Status:** ✅ READY FOR PRODUCTION  
**Last Updated:** January 15, 2024  
**Next Review:** After first deployment
