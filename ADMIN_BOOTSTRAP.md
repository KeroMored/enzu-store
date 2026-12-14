# Admin Bootstrap Guide

## Creating the Initial Administrator

This guide explains how to create the first admin user for your e-commerce dashboard.

**IMPORTANT:** Never embed passwords, private keys, or service account credentials in your Flutter code.

---

## Prerequisites

- Firebase project configured
- Firebase CLI installed
- Admin SDK access (Node.js environment recommended)

---

## Step 1: Create User in Firebase Authentication

### Option A: Using Firebase Console (Easiest)

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Select your project
3. Navigate to **Authentication** → **Users**
4. Click **Add User**
5. Enter:
   - Email: `KrullusMoreed@gmail.com`
   - Password: (choose a strong password)
6. Click **Add User**
7. **Copy the User UID** (you'll need it in Step 2)

### Option B: Using Firebase CLI

```bash
# Install Firebase tools if not already installed
npm install -g firebase-tools

# Login
firebase login

# Create user programmatically (requires Admin SDK script)
```

---

## Step 2: Add Admin Record to Firestore

### Using Firebase Console:

1. Go to **Firestore Database**
2. Create collection: `admins`
3. Click **Add Document**
4. Document ID: Use the **User UID** from Step 1
5. Add fields:
   ```
   email: "KrullusMoreed@gmail.com"
   displayName: "Admin"
   role: "superAdmin"
   isActive: true
   createdAt: (timestamp) now
   lastLoginAt: null
   ```
6. Click **Save**

### Using Admin SDK Script:

Create a Node.js script `bootstrap-admin.js`:

```javascript
const admin = require('firebase-admin');

// Initialize with service account
const serviceAccount = require('./serviceAccountKey.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const db = admin.firestore();
const auth = admin.auth();

async function bootstrapAdmin() {
  try {
    // Create auth user
    const userRecord = await auth.createUser({
      email: 'KrullusMoreed@gmail.com',
      password: 'YourSecurePassword123!', // Change this!
      emailVerified: true,
      displayName: 'Admin'
    });

    console.log('Created user:', userRecord.uid);

    // Set custom claims (optional but recommended)
    await auth.setCustomUserClaims(userRecord.uid, {
      admin: true,
      role: 'superAdmin'
    });

    // Add admin document to Firestore
    await db.collection('admins').doc(userRecord.uid).set({
      email: 'KrullusMoreed@gmail.com',
      displayName: 'Admin',
      role: 'superAdmin',
      isActive: true,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      lastLoginAt: null
    });

    console.log('Admin user created successfully!');
    console.log('UID:', userRecord.uid);
    console.log('Email:', userRecord.email);
    
  } catch (error) {
    console.error('Error creating admin:', error);
  }
}

bootstrapAdmin().then(() => process.exit(0));
```

Run it:
```bash
node bootstrap-admin.js
```

---

## Step 3: Configure Firestore Security Rules

Update your `firestore.rules`:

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
    
    function isSuperAdmin() {
      return isAdmin() && 
             get(/databases/$(database)/documents/admins/$(request.auth.uid)).data.role == 'superAdmin';
    }
    
    // Admin collection - only admins can read their own data
    match /admins/{adminId} {
      allow read: if isAuthenticated() && request.auth.uid == adminId;
      allow write: if isSuperAdmin();
    }
    
    // Products - admins can CRUD
    match /products/{productId} {
      allow read: if true; // Public read
      allow create, update, delete: if isAdmin();
    }
    
    // Orders - admins can manage
    match /orders/{orderId} {
      allow read: if isAdmin() || 
                     (resource.data.trackingToken == request.query.token &&
                      resource.data.shippingAddress.phoneNumber == request.query.phone);
      allow create: if isAuthenticated() || isValidGuestOrder();
      allow update: if isAdmin();
    }
    
    function isValidGuestOrder() {
      return request.resource.data.keys().hasAll([
        'orderNumber', 'shippingAddress', 'items', 'payment'
      ]) && request.resource.data.items.size() > 0;
    }
    
    // Categories
    match /categories/{categoryId} {
      allow read: if true;
      allow write: if isAdmin();
    }
    
    // Suppliers (if implemented)
    match /suppliers/{supplierId} {
      allow read, write: if isAdmin();
    }
    
    // Inventory movements
    match /inventory_movements/{movementId} {
      allow read: if isAdmin();
      allow create: if isAdmin();
    }
  }
}
```

Deploy rules:
```bash
firebase deploy --only firestore:rules
```

---

## Step 4: Configure Storage Security Rules

Update your `storage.rules`:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    
    // Helper function
    function isAdmin() {
      return request.auth != null && 
             firestore.exists(/databases/(default)/documents/admins/$(request.auth.uid)) &&
             firestore.get(/databases/(default)/documents/admins/$(request.auth.uid)).data.isActive == true;
    }
    
    // Product images - admins only
    match /products/{productId}/{allPaths=**} {
      allow read: if true; // Public read
      allow write: if isAdmin();
    }
    
    // Other uploads - admins only
    match /{allPaths=**} {
      allow read: if true;
      allow write: if isAdmin();
    }
  }
}
```

Deploy rules:
```bash
firebase deploy --only storage
```

---

## Step 5: Test Admin Access

1. Run your Flutter app
2. Navigate to `/admin/login`
3. Sign in with:
   - Email: `KrullusMoreed@gmail.com`
   - Password: (the password you set)
4. You should be redirected to the admin dashboard

---

## Adding Additional Admins

Once you have access as super admin:

1. Create the user in Firebase Authentication (Console or programmatically)
2. Add a document in the `admins` collection:
   ```
   email: "newadmin@example.com"
   displayName: "Staff Member"
   role: "admin" or "staff"
   isActive: true
   createdAt: (timestamp)
   lastLoginAt: null
   ```

### Admin Roles:

- **superAdmin**: Full access, can manage users and settings
- **admin**: Can manage products, orders, inventory
- **staff**: Limited access, can view and process orders only

---

## Security Best Practices

✅ **DO:**
- Use strong passwords
- Enable 2FA for admin accounts when available
- Rotate passwords regularly
- Limit admin access to trusted personnel only
- Use custom claims for additional security layer
- Monitor admin activity logs
- Use Firebase App Check for additional security

❌ **DON'T:**
- Store passwords in code
- Commit service account keys to git
- Share admin credentials
- Grant admin access based on email alone without Firestore verification
- Allow public write access to admin collection

---

## Firestore Indexes

Create composite indexes for efficient queries:

### Orders with status and date:
```
Collection: orders
Fields: status (Ascending), createdAt (Descending)
```

### Orders by customer:
```
Collection: orders
Fields: customerId (Ascending), createdAt (Descending)
```

### Products by category and active status:
```
Collection: orders
Fields: category (Ascending), isActive (Ascending), createdAt (Descending)
```

Firebase will prompt you to create these indexes when needed, or you can pre-create them in the Firebase Console under **Firestore Database** → **Indexes**.

---

## Troubleshooting

### "ليس لديك صلاحيات الوصول للوحة التحكم"

1. Check that the user UID matches the document ID in `admins` collection
2. Verify `isActive` is set to `true`
3. Check Firestore rules allow reading the admin document

### Cannot sign in

1. Verify email/password are correct
2. Check Firebase Authentication is enabled
3. Ensure Email/Password provider is enabled in Firebase Console

### Cannot upload images / create products

1. Verify Storage rules are deployed
2. Check admin document exists and `isActive = true`
3. Ensure Storage bucket permissions are correct

---

## Environment Variables (Optional)

For CI/CD and deployment, never commit credentials. Use environment variables:

```bash
# .env (add to .gitignore!)
FIREBASE_ADMIN_EMAIL=KrullusMoreed@gmail.com
# Never store password in .env for production!
```

---

## Next Steps

After bootstrapping your admin:

1. ✅ Sign in to admin dashboard
2. ✅ Create product categories
3. ✅ Add initial products
4. ✅ Configure shipping settings
5. ✅ Test order creation flow
6. ✅ Review Firestore Security Rules

---

## Support

For issues with admin setup, check:
- Firebase Console → Authentication → Users
- Firebase Console → Firestore → admins collection
- Flutter app logs for specific error messages
