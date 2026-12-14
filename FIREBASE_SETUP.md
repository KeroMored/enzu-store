# دليل إعداد Firebase - Firebase Setup Guide

## 📋 نظرة عامة

هذا الدليل يشرح خطوة بخطوة كيفية إعداد Firebase لمنصة التجارة الإلكترونية.

---

## 🚀 الخطوة 1: إنشاء مشروع Firebase

### 1.1 إنشاء المشروع

1. اذهب إلى [Firebase Console](https://console.firebase.google.com/)
2. انقر على "Add project" أو "إضافة مشروع"
3. أدخل اسم المشروع (مثال: `fashion-store-ecommerce`)
4. (اختياري) عطّل Google Analytics إذا لم تكن بحاجة إليه
5. انقر على "Create project" أو "إنشاء مشروع"
6. انتظر حتى يتم إنشاء المشروع

### 1.2 إضافة تطبيق الويب

1. في صفحة Project Overview، انقر على أيقونة الويب `</>`
2. أدخل اسم التطبيق (مثال: `Fashion Store Web`)
3. ✅ **حدد** "Also set up Firebase Hosting" إذا أردت استخدامه
4. انقر على "Register app" أو "تسجيل التطبيق"
5. **احتفظ بصفحة Firebase Config مفتوحة** - سنحتاجها لاحقاً

---

## 🔧 الخطوة 2: إعداد ملف index.html

### 2.1 الحصول على Firebase Config

من الصفحة المفتوحة، ستجد كود مشابه لهذا:

```javascript
const firebaseConfig = {
  apiKey: "AIzaSyXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX",
  authDomain: "ecomerce.firebaseapp.com",
  projectId: "ecomerce",
  storageBucket: "ecomerce.appspot.com",
  messagingSenderId: "123456789012",
  appId: "1:123456789012:web:abcdef123456"
};
```

### 2.2 تحديث web/index.html

افتح ملف `web/index.html` وأضف التالي قبل `</body>`:

```html
<!-- Firebase SDK -->
<script src="https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.7.0/firebase-auth-compat.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.7.0/firebase-firestore-compat.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.7.0/firebase-storage-compat.js"></script>

<!-- Firebase Configuration -->
<script>
  // استبدل هذه القيم بقيمك من Firebase Console
  const firebaseConfig = {
    apiKey: "YOUR_API_KEY_HERE",
    authDomain: "YOUR_AUTH_DOMAIN_HERE",
    projectId: "YOUR_PROJECT_ID_HERE",
    storageBucket: "YOUR_STORAGE_BUCKET_HERE",
    messagingSenderId: "YOUR_MESSAGING_SENDER_ID_HERE",
    appId: "YOUR_APP_ID_HERE"
  };
  
  // Initialize Firebase
  firebase.initializeApp(firebaseConfig);
</script>
```

⚠️ **مهم:** استبدل القيم بقيمك الفعلية من Firebase Console

---

## 🔐 الخطوة 3: تفعيل Authentication

### 3.1 تفعيل Email/Password Authentication

1. في Firebase Console، اذهب إلى **Authentication** من القائمة الجانبية
2. انقر على **Get started** أو **البدء**
3. اذهب إلى تبويب **Sign-in method**
4. انقر على **Email/Password**
5. ✅ فعّل **Enable** للخيار الأول (Email/Password)
6. ❌ اترك الخيار الثاني (Email link) معطلاً
7. انقر على **Save** أو **حفظ**

### 3.2 إعدادات إضافية (اختياري)

في نفس صفحة Authentication > Settings:

**Authorized domains:**
- سيكون `localhost` مضافاً افتراضياً
- أضف domain الإنتاج الخاص بك لاحقاً

**Password policy:**
- يمكنك تخصيص متطلبات كلمة المرور

---

## 📊 الخطوة 4: إعداد Cloud Firestore

### 4.1 إنشاء قاعدة البيانات

1. اذهب إلى **Firestore Database** من القائمة الجانبية
2. انقر على **Create database** أو **إنشاء قاعدة بيانات**
3. **اختر الموقع:**
   - للشرق الأوسط: `europe-west1` (بلجيكا) أو `asia-south1` (الهند)
   - لا يمكن تغيير الموقع لاحقاً!
4. **اختر وضع البداية:**
   - ✅ **Production mode** (موصى به)
   - سنضيف القواعد يدوياً
5. انقر على **Create** أو **إنشاء**

### 4.2 إضافة قواعد الأمان

1. اذهب إلى **Firestore Database > Rules**
2. استبدل القواعد الافتراضية بالتالي:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Helper function to check if user is admin
    function isAdmin() {
      return request.auth != null && 
             get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Helper function to check if user is authenticated
    function isAuthenticated() {
      return request.auth != null;
    }
    
    // Users collection
    match /users/{userId} {
      // Anyone can read user data (for admin checks, etc.)
      allow read: if isAuthenticated();
      
      // Users can only write their own document
      allow create: if isAuthenticated() && request.auth.uid == userId;
      
      // Only admins can update roles
      allow update: if isAuthenticated() && 
                      (request.auth.uid == userId || isAdmin());
                      
      allow delete: if isAdmin();
    }
    
    // Products collection
    match /products/{productId} {
      // Everyone can read products (public storefront)
      allow read: if true;
      
      // Only admins can create, update, or delete products
      allow create, update, delete: if isAdmin();
    }
    
    // Orders collection
    match /orders/{orderId} {
      // Users can read their own orders, admins can read all
      allow read: if isAuthenticated() && 
                    (resource.data.userId == request.auth.uid || isAdmin());
      
      // Anyone can create orders (guest checkout support)
      // But after creation, only admins can modify
      allow create: if true;
      
      // Only admins can update order status
      allow update: if isAdmin();
      
      // Only admins can delete orders
      allow delete: if isAdmin();
    }
    
    // Categories collection
    match /categories/{categoryId} {
      allow read: if true;
      allow write: if isAdmin();
    }
    
    // Inventory collection
    match /inventory/{inventoryId} {
      allow read: if isAdmin();
      allow write: if isAdmin();
    }
    
    // Expenses collection (admin only)
    match /expenses/{expenseId} {
      allow read, write: if isAdmin();
    }
    
    // Sales collection (auto-generated, admin read-only)
    match /sales/{saleId} {
      allow read: if isAdmin();
      // Write only through Cloud Functions
      allow write: if false;
    }
  }
}
```

3. انقر على **Publish** أو **نشر**

### 4.3 إنشاء Indexes (اختياري - سيتم تلقائياً عند الحاجة)

Firestore سيطلب منك إنشاء indexes تلقائياً عندما تقوم بـ queries معقدة. يمكنك إنشاؤها مسبقاً:

1. اذهب إلى **Firestore Database > Indexes**
2. انقر على **Create index** أو **إنشاء فهرس**

**مثال - Index للمنتجات:**
- Collection: `products`
- Fields:
  - `category` (Ascending)
  - `createdAt` (Descending)
- Query scope: Collection

---

## 💾 الخطوة 5: إعداد Firebase Storage

### 5.1 تفعيل Storage

1. اذهب إلى **Storage** من القائمة الجانبية
2. انقر على **Get started** أو **البدء**
3. اقرأ تنبيه الأمان وانقر على **Next** أو **التالي**
4. اختر نفس الموقع الذي اخترته لـ Firestore
5. انقر على **Done** أو **تم**

### 5.2 إضافة قواعد الأمان لـ Storage

1. اذهب إلى **Storage > Rules**
2. استبدل القواعد بالتالي:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    
    // Helper function to check if user is admin
    function isAdmin() {
      return request.auth != null &&
             firestore.get(/databases/(default)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Product images (admin write, public read)
    match /products/images/{imageId} {
      // Anyone can read product images
      allow read: if true;
      
      // Only admins can upload/delete
      allow write: if isAdmin() &&
                     request.resource.size < 5 * 1024 * 1024 && // Max 5MB
                     request.resource.contentType.matches('image/.*');
    }
    
    // Category images (admin write, public read)
    match /categories/images/{imageId} {
      allow read: if true;
      allow write: if isAdmin() &&
                    request.resource.size < 2 * 1024 * 1024 && // Max 2MB
                    request.resource.contentType.matches('image/.*');
    }
    
    // User avatars (user write, public read)
    match /users/avatars/{userId}/{imageId} {
      allow read: if true;
      allow write: if request.auth != null &&
                     request.auth.uid == userId &&
                     request.resource.size < 1 * 1024 * 1024 && // Max 1MB
                     request.resource.contentType.matches('image/.*');
    }
  }
}
```

3. انقر على **Publish** أو **نشر**

### 5.3 إنشاء مجلدات (اختياري)

يمكنك إنشاء المجلدات التالية يدوياً أو ستُنشأ تلقائياً عند أول رفع:
- `products/images/`
- `categories/images/`
- `users/avatars/`

---

## 👤 الخطوة 6: إنشاء أول مستخدم Admin

### الطريقة الموصى بها:

#### 6.1 تسجيل حساب جديد في التطبيق

1. شغّل التطبيق: `flutter run -d chrome`
2. سجّل حساب جديد من صفحة التسجيل
3. سجّل الدخول

#### 6.2 تحويل المستخدم إلى Admin

1. اذهب إلى **Firestore Database** في Firebase Console
2. افتح collection اسمه `users`
3. ابحث عن المستخدم الذي أنشأته
4. انقر على document المستخدم
5. ابحث عن field اسمه `role`
6. غيّر القيمة من `"customer"` إلى `"admin"`
7. احفظ التغييرات

**أو أضف field جديد إذا لم يكن موجوداً:**
1. انقر على "Add field"
2. Field name: `role`
3. Type: `string`
4. Value: `admin`
5. احفظ

#### 6.3 التحقق

1. سجّل الخروج من التطبيق
2. سجّل الدخول مرة أخرى
3. يجب أن تظهر لك لوحة تحكم الإدارة

---

## 🔬 الخطوة 7: اختبار الإعداد

### 7.1 اختبار Authentication

```dart
// Test sign up
await FirebaseAuth.instance.createUserWithEmailAndPassword(
  email: 'test@example.com',
  password: 'Test@123',
);

// Test sign in
await FirebaseAuth.instance.signInWithEmailAndPassword(
  email: 'test@example.com',
  password: 'Test@123',
);

// Test sign out
await FirebaseAuth.instance.signOut();
```

### 7.2 اختبار Firestore

```dart
// Test write (as admin)
await FirebaseFirestore.instance
    .collection('products')
    .add({
      'name': 'Test Product',
      'nameAr': 'منتج تجريبي',
      'price': 100.0,
      'stock': 10,
      'createdAt': FieldValue.serverTimestamp(),
    });

// Test read
final products = await FirebaseFirestore.instance
    .collection('products')
    .get();
print('Products count: ${products.docs.length}');
```

### 7.3 اختبار Storage

```dart
// Test upload
final storageRef = FirebaseStorage.instance
    .ref()
    .child('products/images/test.jpg');

await storageRef.putData(imageBytes);
final downloadUrl = await storageRef.getDownloadURL();
print('Image uploaded: $downloadUrl');
```

---

## 📊 الخطوة 8: إضافة بيانات تجريبية (اختياري)

### 8.1 إضافة فئات (Categories)

في Firestore Console > Data > Add collection:

**Collection ID:** `categories`

**Documents:**

```javascript
// Document 1
{
  id: "watches_men",
  name: "Men's Watches",
  nameAr: "ساعات رجالي",
  icon: "watch",
  order: 1,
  isActive: true
}

// Document 2
{
  id: "watches_women",
  name: "Women's Watches",
  nameAr: "ساعات نسائي",
  icon: "watch",
  order: 2,
  isActive: true
}

// Document 3
{
  id: "bags",
  name: "Bags",
  nameAr: "حقائب",
  icon: "shopping_bag",
  order: 3,
  isActive: true
}

// ... إضافة المزيد حسب الحاجة
```

### 8.2 إضافة منتجات تجريبية

```javascript
// Example Product
{
  id: "auto-generated",
  name: "Luxury Watch",
  nameAr: "ساعة فاخرة",
  description: "High-quality luxury watch with leather strap",
  descriptionAr: "ساعة فاخرة عالية الجودة بحزام جلدي",
  price: 1200.00,
  costPrice: 800.00,
  category: "watches_men",
  images: [
    "https://example.com/watch1.jpg",
    "https://example.com/watch2.jpg"
  ],
  stock: 15,
  isActive: true,
  createdAt: "2026-10-26T09:00:00Z",
  updatedAt: "2026-10-26T09:00:00Z"
}
```

---

## 🔒 الخطوة 9: إعدادات الأمان للإنتاج

### 9.1 تحديث Firestore Rules

عند النشر للإنتاج، راجع القواعد وتأكد من:

- ✅ عدم السماح بقراءة/كتابة غير محدودة
- ✅ التحقق من صلاحيات Admin في جميع العمليات الحساسة
- ✅ التحقق من حجم البيانات المرفوعة
- ✅ استخدام validation rules

### 9.2 تفعيل App Check (موصى به)

1. اذهب إلى **App Check** في Firebase Console
2. اتبع التعليمات لتفعيله
3. سيحمي من الاستخدام غير المصرح به

### 9.3 إعداد Quotas & Limits

1. راقب استخدام Firebase
2. ضع حدود للـ:
   - عدد الطلبات في الدقيقة
   - حجم التخزين
   - عدد الوثائق المقروءة/المكتوبة

---

## 🚀 الخطوة 10: Cloud Functions (اختياري - متقدم)

### متى تحتاج Cloud Functions؟

- تقليل المخزون بشكل آمن عند الطلب
- إرسال إشعارات Email/SMS
- معالجة المدفوعات
- إنشاء تقارير معقدة
- مزامنة البيانات

### مثال - تقليل المخزون بشكل آمن:

```javascript
const functions = require('firebase-functions');
const admin = require('firebase-admin');
admin.initializeApp();

exports.createOrder = functions.https.onCall(async (data, context) => {
  const db = admin.firestore();
  const batch = db.batch();
  
  try {
    // Start transaction
    const orderRef = db.collection('orders').doc();
    batch.set(orderRef, data.order);
    
    // Reduce stock for each item
    for (const item of data.items) {
      const productRef = db.collection('products').doc(item.productId);
      const product = await productRef.get();
      
      if (!product.exists) {
        throw new functions.https.HttpsError(
          'not-found',
          `Product ${item.productId} not found`
        );
      }
      
      const currentStock = product.data().stock;
      
      if (currentStock < item.quantity) {
        throw new functions.https.HttpsError(
          'failed-precondition',
          `Insufficient stock for product ${item.productId}`
        );
      }
      
      batch.update(productRef, {
        stock: admin.firestore.FieldValue.increment(-item.quantity)
      });
    }
    
    // Commit all changes
    await batch.commit();
    
    return { success: true, orderId: orderRef.id };
    
  } catch (error) {
    console.error('Error creating order:', error);
    throw new functions.https.HttpsError('internal', error.message);
  }
});
```

---

## 📱 الخطوة 11: اختبار من المتصفح

### 11.1 تشغيل التطبيق

```bash
cd w:\projects\ecomerce
flutter run -d chrome
```

### 11.2 فحص Console

افتح Developer Tools (F12) وتحقق من:

```javascript
// Check if Firebase initialized
console.log(firebase.apps.length > 0 ? 'Firebase initialized' : 'Firebase NOT initialized');

// Check services
console.log('Auth:', firebase.auth());
console.log('Firestore:', firebase.firestore());
console.log('Storage:', firebase.storage());
```

### 11.3 اختبار العمليات

1. ✅ سجّل حساب جديد
2. ✅ سجّل الدخول
3. ✅ سجّل الخروج
4. ✅ اذهب إلى Firestore وتحقق من إنشاء document المستخدم

---

## 🐛 حل المشاكل الشائعة (Troubleshooting)

### مشكلة: "Firebase not initialized"

**الحل:**
- تأكد من إضافة Firebase scripts في `index.html`
- تأكد من استدعاء `firebase.initializeApp(config)`
- تحقق من صحة Firebase config

### مشكلة: "Permission denied" في Firestore

**الحل:**
- راجع Firestore Rules
- تأكد من تسجيل الدخول قبل العمليات المحمية
- تحقق من أن role المستخدم صحيح

### مشكلة: "Network error" أو "CORS"

**الحل:**
- تأكد من إضافة `localhost` في Authorized domains
- أضف domain الإنتاج عند النشر

### مشكلة: صور لا تظهر من Storage

**الحل:**
- راجع Storage Rules
- تأكد من أن المسارات صحيحة
- تحقق من أن الصور مرفوعة فعلاً

---

## 📚 موارد إضافية

### الوثائق الرسمية:
- [Firebase Documentation](https://firebase.google.com/docs)
- [FlutterFire Documentation](https://firebase.flutter.dev/)
- [Firestore Security Rules](https://firebase.google.com/docs/firestore/security/get-started)

### الفيديوهات:
- [Firebase for Flutter - Official](https://www.youtube.com/watch?v=wUSkeTaBonA)
- [Firestore Security Rules Explained](https://www.youtube.com/watch?v=eW5MdE3ZcAw)

---

## ✅ Checklist النهائي

قبل البدء بالتطوير، تأكد من:

- [ ] مشروع Firebase تم إنشاؤه
- [ ] Firebase Config تم إضافته في `index.html`
- [ ] Authentication مفعّل (Email/Password)
- [ ] Firestore Database تم إنشاؤه
- [ ] Firestore Rules تم تحديثه
- [ ] Storage مفعّل
- [ ] Storage Rules تم تحديثه
- [ ] أول مستخدم Admin تم إنشاؤه
- [ ] الاختبارات الأساسية تعمل
- [ ] Firebase Console يظهر البيانات

---

**آخر تحديث:** 26 أكتوبر 2026  
**الحالة:** جاهز للاستخدام
