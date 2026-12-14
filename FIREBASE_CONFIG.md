# دليل إعداد Firebase للمشروع

## الخطوة 1: الحصول على Firebase Configuration

1. اذهب إلى [Firebase Console](https://console.firebase.google.com/)
2. اختر مشروعك أو أنشئ مشروع جديد
3. اذهب إلى **Project Settings** (⚙️)
4. في قسم **Your apps**، اختر **Web app** (</>)
5. انسخ الـ `firebaseConfig`

## الخطوة 2: تحديث web/index.html

افتح `web/index.html` وابحث عن:

```javascript
const firebaseConfig = {
  apiKey: "YOUR_API_KEY",
  authDomain: "ecomerce.firebaseapp.com",
  projectId: "ecomerce",
  storageBucket: "ecomerce.appspot.com",
  messagingSenderId: "123456789",
  appId: "1:123456789:web:abc123"
};
```

واستبدله بالقيم الحقيقية من Firebase Console.

## مثال (للمشروع abath-store):

```javascript
const firebaseConfig = {
  apiKey: "AIza...", // من Firebase Console
  authDomain: "ecomerce.firebaseapp.com",
  projectId: "ecomerce",
  storageBucket: "ecomerce.appspot.com",
  messagingSenderId: "...",
  appId: "..."
};
```

## الخطوة 3: تفعيل Firebase Services

في Firebase Console:

### 1. Authentication
- اذهب إلى **Authentication** > **Sign-in method**
- فعّل **Email/Password**

### 2. Firestore Database
- اذهب إلى **Firestore Database**
- أنشئ قاعدة بيانات (ابدأ في **test mode** ثم عدّل القواعد)

### 3. Storage
- اذهب إلى **Storage**
- ابدأ Storage

### 4. Firestore Security Rules (مهم!)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Public read access for products and categories
    match /products/{product} {
      allow read: if true;
      allow write: if request.auth != null && get(/databases/$(database)/documents/admins/$(request.auth.uid)).data.isAdmin == true;
    }
    
    match /categories/{category} {
      allow read: if true;
      allow write: if request.auth != null && get(/databases/$(database)/documents/admins/$(request.auth.uid)).data.isAdmin == true;
    }
    
    // Admin access only
    match /admins/{admin} {
      allow read, write: if request.auth != null && request.auth.uid == admin;
    }
    
    match /orders/{order} {
      allow read: if request.auth != null;
      allow create: if true; // Guest orders allowed
      allow update, delete: if request.auth != null && get(/databases/$(database)/documents/admins/$(request.auth.uid)).data.isAdmin == true;
    }
    
    match /inventory/{doc} {
      allow read, write: if request.auth != null && get(/databases/$(database)/documents/admins/$(request.auth.uid)).data.isAdmin == true;
    }
    
    match /expenses/{expense} {
      allow read, write: if request.auth != null && get(/databases/$(database)/documents/admins/$(request.auth.uid)).data.isAdmin == true;
    }
  }
}
```

### 5. Storage Security Rules

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /products/{allPaths=**} {
      allow read: if true;
      allow write: if request.auth != null;
    }
  }
}
```

## الخطوة 4: إنشاء أول Admin User

بعد إعداد Firebase، قم بإضافة مستخدم admin يدوياً:

1. في **Firestore Database**، أنشئ collection اسمه `admins`
2. أنشئ document بـ ID = UID المستخدم من Authentication
3. أضف الحقول:
```json
{
  "uid": "user-uid-from-auth",
  "email": "admin@example.com",
  "displayName": "مدير النظام",
  "isAdmin": true,
  "role": "super_admin",
  "createdAt": Timestamp.now()
}
```

## الخطوة 5: اختبار الإعداد

1. شغل المشروع محلياً: `flutter run -d chrome`
2. تأكد من عدم ظهور أخطاء Firebase
3. جرب تسجيل الدخول كـ admin

## استكشاف الأخطاء

### خطأ: "Firebase: No Firebase App '[DEFAULT]' has been created"
**الحل**: تأكد من تشغيل `firebase.initializeApp(firebaseConfig)` في `web/index.html`

### خطأ: "Firebase: Error (auth/configuration-not-found)"
**الحل**: تأكد من صحة `firebaseConfig` في `web/index.html`

### خطأ: "Permission denied"
**الحل**: راجع Firestore Security Rules
