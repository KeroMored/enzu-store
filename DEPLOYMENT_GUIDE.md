# دليل النشر على Firebase Hosting

## المتطلبات الأساسية

1. **تثبيت Firebase CLI**:
```bash
npm install -g firebase-tools
```

2. **تسجيل الدخول إلى Firebase**:
```bash
firebase login
```

---

## الخطوة 1: إعداد Firebase Configuration

### 1.1 الحصول على Firebase Config

1. اذهب إلى [Firebase Console](https://console.firebase.google.com/)
2. اختر مشروع **abath-store**
3. اذهب إلى **Project Settings** (⚙️)
4. في قسم **Your apps**، اختر/أنشئ **Web app**
5. انسخ الـ `firebaseConfig`

### 1.2 تحديث web/index.html

افتح `web/index.html` وابحث عن السطر:

```javascript
const firebaseConfig = {
  apiKey: "YOUR_API_KEY",
  ...
};
```

استبدله بالقيم الحقيقية من Firebase Console.

**مثال للمشروع abath-store**:
```javascript
const firebaseConfig = {
  apiKey: "AIzaSyB...", // من Firebase Console
  authDomain: "ecomerce.firebaseapp.com",
  projectId: "ecomerce",
  storageBucket: "ecomerce.appspot.com",
  messagingSenderId: "123456789",
  appId: "1:123456789:web:abc123def456"
};
```

---

## الخطوة 2: بناء التطبيق للويب

### 2.1 بناء نسخة الإنتاج

```bash
flutter build web --release
```

هذا الأمر:
- ✅ يبني التطبيق للويب
- ✅ يضغط الملفات
- ✅ ينشئ المجلد `build/web`

### 2.2 التحقق من البناء

تأكد من وجود المجلد:
```
build/
  web/
    index.html
    main.dart.js
    flutter.js
    assets/
    icons/
```

---

## الخطوة 3: النشر على Firebase Hosting

### 3.1 تهيئة Firebase (أول مرة فقط)

```bash
firebase init hosting
```

عند السؤال:
- **What do you want to use as your public directory?** → `build/web`
- **Configure as a single-page app?** → `Yes`
- **Set up automatic builds and deploys with GitHub?** → `No`

### 3.2 النشر على site محدد

⚠️ **مهم**: إذا كان عندك أكثر من site على نفس Firebase Project:

```bash
firebase deploy --only hosting:abath-store
```

أو

```bash
firebase deploy --only hosting --site abath-store
```

**ملاحظة**: استبدل `abath-store` باسم الـ site ID الخاص بك إذا كان مختلف.

### 3.3 التأكيد

بعد النشر، ستحصل على رابط:
```
✔ Deploy complete!

Project Console: https://console.firebase.google.com/project/ecomerce/overview
Hosting URL: https://abath-store.web.app
```

---

## الخطوة 4: التحقق من النشر

### 4.1 اختبار الموقع

افتح: [https://abath-store.web.app](https://abath-store.web.app)

### 4.2 التحقق من:
- ✅ اللوجو يظهر بشكل صحيح
- ✅ شاشة التحميل تعمل
- ✅ لا توجد أخطاء Firebase
- ✅ الصفحة الرئيسية تحمل بشكل صحيح

---

## إعداد Firebase Services (مهم!)

### 1. Authentication

1. اذهب إلى **Authentication** > **Sign-in method**
2. فعّل **Email/Password**
3. احفظ التغييرات

### 2. Firestore Database

1. اذهب إلى **Firestore Database**
2. اضغط **Create database**
3. اختر **Start in test mode** (سنغير القواعد لاحقاً)
4. اختر Location: **us-central1** (أو الأقرب لمصر)

### 3. إضافة Firestore Security Rules

اذهب إلى **Firestore Database** > **Rules**:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Products: قراءة عامة، كتابة للأدمن فقط
    match /products/{product} {
      allow read: if true;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/admins/$(request.auth.uid)).data.isAdmin == true;
    }
    
    // Categories: قراءة عامة، كتابة للأدمن فقط
    match /categories/{category} {
      allow read: if true;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/admins/$(request.auth.uid)).data.isAdmin == true;
    }
    
    // Orders: إنشاء للجميع، قراءة/تحديث للأدمن
    match /orders/{order} {
      allow read, update, delete: if request.auth != null && 
        get(/databases/$(database)/documents/admins/$(request.auth.uid)).data.isAdmin == true;
      allow create: if true; // Guest orders allowed
    }
    
    // Admins: فقط المستخدم نفسه
    match /admins/{admin} {
      allow read, write: if request.auth != null && request.auth.uid == admin;
    }
    
    // Inventory & Expenses: أدمن فقط
    match /inventory/{doc} {
      allow read, write: if request.auth != null && 
        get(/databases/$(database)/documents/admins/$(request.auth.uid)).data.isAdmin == true;
    }
    
    match /expenses/{expense} {
      allow read, write: if request.auth != null && 
        get(/databases/$(database)/documents/admins/$(request.auth.uid)).data.isAdmin == true;
    }
  }
}
```

### 4. Storage

1. اذهب إلى **Storage**
2. اضغط **Get started**
3. استخدم القواعد الافتراضية

### 5. Storage Security Rules

في **Storage** > **Rules**:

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

---

## إضافة أول Admin User

### الطريقة 1: من Console

1. اذهب إلى **Authentication** > **Users**
2. اضغط **Add user**
3. أدخل:
   - Email: `admin@abath-store.com`
   - Password: (كلمة مرور قوية)
4. انسخ الـ **User UID**

5. اذهب إلى **Firestore Database**
6. أنشئ collection اسمه `admins`
7. أنشئ document بـ ID = الـ UID الذي نسخته
8. أضف الحقول:
```json
{
  "uid": "USER_UID_HERE",
  "email": "admin@abath-store.com",
  "displayName": "مدير النظام",
  "isAdmin": true,
  "role": "super_admin",
  "createdAt": (اضغط على Timestamp ثم now)
}
```

---

## تحديثات مستقبلية

### لإعادة النشر بعد تغييرات:

```bash
# 1. بناء التطبيق
flutter build web --release

# 2. النشر على site محدد
firebase deploy --only hosting:abath-store
```

أو

```bash
firebase deploy --only hosting --site abath-store
```

### لمشاهدة سجلات النشر:

```bash
firebase hosting:channel:list
```

### لعرض جميع Sites في المشروع:

```bash
firebase hosting:sites:list
```

هذا يعرض لك:
- أسماء جميع الـ sites
- الـ site ID لكل واحد
- الـ URL الخاص بكل site

مثال للنتيجة:
```
┌──────────────┬─────────────────────────────┐
│ Site ID      │ Default URL                 │
├──────────────┼─────────────────────────────┤
│ abath-store  │ https://abath-store.web.app │
│ other-site   │ https://other-site.web.app  │
└──────────────┴─────────────────────────────┘
```

---

## استكشاف الأخطاء الشائعة

### خطأ: "Firebase: No Firebase App"
**الحل**: تأكد من `firebaseConfig` في `web/index.html`

### خطأ: "Permission denied"
**الحل**: راجع Firestore Security Rules

### خطأ: "Failed to load image"
**الحل**: 
1. تأكد من أن الصور في `assets/images/`
2. تأكد من `pubspec.yaml` يتضمن `assets/images/`
3. أعد البناء: `flutter clean && flutter build web --release`

### الصفحة بيضاء بعد النشر
**الحل**:
1. افتح Developer Tools (F12)
2. شاهد Console للأخطاء
3. تأكد من Firebase config صحيح
4. تأكد من تفعيل Firestore

---

## نصائح للأداء

### 1. تفعيل التخزين المؤقت
Firebase Hosting يخزن تلقائياً، لكن يمكن تحسينه في `firebase.json`

### 2. ضغط الصور
قبل النشر، اضغط الصور:
```bash
# استخدم أدوات مثل ImageOptim أو TinyPNG
```

### 3. تفعيل CDN
Firebase Hosting يستخدم CDN تلقائياً ✅

---

## روابط مهمة

- **موقعك**: https://abath-store.web.app
- **Firebase Console**: https://console.firebase.google.com/project/ecomerce
- **Documentation**: https://firebase.google.com/docs/hosting

---

## الخلاصة

```bash
# الأوامر الأساسية:
flutter build web --release                        # بناء التطبيق
firebase deploy --only hosting:abath-store         # النشر على site محدد
# أو
firebase deploy --only hosting --site abath-store
```

**🎉 موقعك الآن على الإنترنت!**

https://abath-store.web.app
