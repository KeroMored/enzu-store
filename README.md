# متجر كوالا - KOALA STORE

<div align="center">

**منصة التجارة الإلكترونية الحديثة**

[![Flutter](https://img.shields.io/badge/Flutter-3.10.7-blue)](https://flutter.dev/)
[![Firebase](https://img.shields.io/badge/Firebase-Hosting-orange)](https://firebase.google.com/)
[![Status](https://img.shields.io/badge/Status-Production%20Ready-success)](https://quiz-d728a.web.app)

🌐 **[quiz-d728a.web.app](https://quiz-d728a.web.app)**

</div>

---

## 🚀 البدء السريع

### للتطوير المحلي:

```bash
# 1. تشغيل التطبيق
flutter run -d chrome

# 2. بناء المشروع
flutter build web --release

# 3. النشر على Firebase
firebase deploy --only hosting
```

---

## 📚 التوثيق الرئيسي

| الملف | الوصف |
|-------|--------|
| **[📖 IMPLEMENTATION_PLAN.md](IMPLEMENTATION_PLAN.md)** | خطة التنفيذ الكاملة |
| **[🔥 FIREBASE_SETUP.md](FIREBASE_SETUP.md)** | إعداد Firebase |
| **[🔐 AUTH_SYSTEM.md](AUTH_SYSTEM.md)** | نظام المصادقة والأدوار |
| **[📝 RECENT_UPDATES.md](RECENT_UPDATES.md)** | آخر التحديثات |

---

## ✨ المميزات الرئيسية

### 🛒 للعملاء
- تسجيل دخول بواسطة Google (للجميع)
- تصفح المنتجات مع بحث وفلترة
- إضافة للسلة والطلبات
- تتبع الطلبات
- تصميم متجاوب بالكامل

### 👨‍💼 لوحة التحكم (للمشرفين فقط)
- 📦 إدارة المنتجات (CRUD) مع pagination
- 📋 إدارة الطلبات مع pagination
- 📊 لوحة إحصائيات شاملة
- 💰 إدارة المصروفات
- 📈 تقارير المبيعات والمخزون
- 🔐 نظام تحكم بالأدوار (RBAC)

### 🆕 التحديثات الأخيرة (26 أكتوبر 2026)
- ✅ إصلاح حقل القيمة الشرائية (costPrice)
- ✅ إضافة Pagination للطلبات والمنتجات (10 عناصر/صفحة)
- ✅ نظام تسجيل دخول Google لجميع المستخدمين
- ✅ نظام التحكم بالأدوار (user/admin)
- ✅ تخزين المستخدمين في `users` collection
- ✅ تحديث قواعد الأمان في Firestore

---

## 🔐 نظام المصادقة

### كيف يعمل؟

1. **تسجيل الدخول**: أي شخص يمكنه تسجيل الدخول بحساب Google
2. **التخزين**: يتم حفظ المستخدم في `users` collection
3. **الدور الافتراضي**: `user` (مستخدم عادي)
4. **الترقية للمشرف**: يتم تغيير `role` إلى `admin` في Firestore يدوياً

### الأدوار المتاحة:

#### 👤 User (مستخدم عادي)
- تصفح المنتجات
- إنشاء الطلبات
- عرض طلباته فقط

#### 👨‍💼 Admin (مشرف)
- كل صلاحيات المستخدم العادي
- الوصول إلى `/admin`
- إدارة المنتجات والطلبات
- عرض التقارير والإحصائيات

### كيفية جعل مستخدم مشرفاً:

1. افتح Firebase Console
2. Firestore Database → `users` collection
3. اختر المستخدم
4. غيّر `role` من `"user"` إلى `"admin"`
5. تأكد من `isActive: true`

**📖 دليل كامل**: [AUTH_SYSTEM.md](AUTH_SYSTEM.md)

---

## 🏗️ التقنيات المستخدمة

- **Frontend**: Flutter Web 3.10.7
- **Backend**: Firebase
  - Firestore (Database)
  - Authentication (Google Sign-In)
  - Storage (للصور)
  - Hosting (للنشر)
- **State Management**: BLoC/Cubit
- **Navigation**: Go Router with Deep Linking
- **UI**: Material Design 3

---

## 📊 الحالة الحالية

| المقياس | الحالة |
|---------|--------|
| **الكود** | ✅ جاهز للإنتاج |
| **الأخطاء** | ✅ 0 خطأ |
| **البناء** | ✅ ناجح |
| **النشر** | ✅ منشور |
| **Authentication** | ✅ مكتمل |
| **Pagination** | ✅ مكتمل |
| **Security Rules** | ✅ محدثة |

---

## 🎯 الأوامر الأساسية

### التطوير
```bash
# تشغيل محلياً
flutter run -d chrome

# بناء للإنتاج
flutter build web --release

# تحليل الكود
flutter analyze

# تشغيل الاختبارات
flutter test
```

### Firebase
```bash
# نشر القواعد فقط
firebase deploy --only firestore

# نشر التطبيق فقط
firebase deploy --only hosting

# نشر كل شيء
firebase deploy
```

---

## 📁 هيكل المشروع

```
lib/
├── app/
│   ├── routes/              # التوجيه (Go Router)
│   └── theme/               # الثيم والألوان
├── core/
│   ├── services/
│   │   └── auth_service.dart     # خدمة المصادقة ⭐
│   └── widgets/             # Widgets مشتركة
├── data/
│   ├── models/
│   │   ├── product_model.dart
│   │   ├── order_model.dart
│   │   └── user_model.dart       # نموذج المستخدم ⭐
│   └── repositories/
│       ├── product_repository.dart
│       ├── order_repository.dart
│       └── user_repository.dart  # مستودع المستخدمين ⭐
└── features/
    ├── home/                # الصفحة الرئيسية
    ├── products/            # صفحة المنتجات
    ├── cart/                # السلة
    ├── checkout/            # إتمام الطلب
    └── admin/               # لوحة التحكم
        ├── presentation/
        │   └── pages/
        │       ├── admin_dashboard_page.dart
        │       ├── admin_products_page.dart     # مع Pagination ⭐
        │       ├── admin_orders_page.dart       # مع Pagination ⭐
        │       └── admin_product_form_page.dart # إصلاح costPrice ⭐
        └── widgets/
```

⭐ = ملفات محدثة أو جديدة

---

## 🔥 Firebase Collections

### `products` (المنتجات)
```javascript
{
  id: string,
  name: string,
  nameAr: string,
  price: number,
  costPrice: number,        // ⭐ القيمة الشرائية
  stock: number,
  category: string,
  images: string[],
  isActive: boolean,
  isFeatured: boolean,
  createdAt: Timestamp
}
```

### `orders` (الطلبات)
```javascript
{
  id: string,
  orderNumber: string,
  customerId: string | null,
  items: OrderItem[],
  total: number,
  status: string,
  trackingToken: string,
  shippingAddress: Address,
  createdAt: Timestamp
}
```

### `users` (المستخدمين) ⭐ جديد
```javascript
{
  id: string,
  email: string,
  displayName: string,
  photoUrl: string,
  role: "user" | "admin",   // ⭐ الدور
  isActive: boolean,        // ⭐ حالة النشاط
  createdAt: Timestamp,
  updatedAt: Timestamp
}
```

---

## 🔐 قواعد الأمان

تم تطبيق قواعد أمان شاملة في Firestore:

```javascript
// التحقق من المشرف
function isAdmin() {
  return isAuthenticated() && 
         exists(/databases/$(database)/documents/users/$(request.auth.uid)) &&
         get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin' &&
         get(/databases/$(database)/documents/users/$(request.auth.uid)).data.isActive == true;
}
```

**ملاحظة**: القواعد تتحقق من `users` collection بدلاً من `admins` collection القديمة.

---

## 🌐 الروابط المهمة

- **الموقع المنشور**: https://quiz-d728a.web.app
- **لوحة التحكم**: https://quiz-d728a.web.app/admin
- **Firebase Console**: https://console.firebase.google.com/project/quiz-d728a

---

## 📝 التثبيت والإعداد

### المتطلبات
- Flutter SDK ^3.10.7
- Firebase CLI
- حساب Firebase

### خطوات الإعداد
```bash
# 1. استنساخ المشروع
git clone <repository-url>
cd ecomerce

# 2. تثبيت الحزم
flutter pub get

# 3. إعداد Firebase
firebase login
firebase init

# 4. تشغيل محلياً
flutter run -d chrome

# 5. بناء ونشر
flutter build web --release
firebase deploy
```

**📖 دليل مفصل**: [FIREBASE_SETUP.md](FIREBASE_SETUP.md)

---

## 🧪 الاختبار

### اختبار نظام المصادقة:

1. افتح الموقع: https://quiz-d728a.web.app
2. سجّل الدخول بحساب Google
3. تحقق من Firestore أن المستخدم أُضيف في `users` collection
4. تحقق من `role: "user"` و `isActive: true`
5. حاول الوصول إلى `/admin` - يجب رفض الوصول
6. في Firestore، غيّر `role` إلى `"admin"`
7. أعد تحميل الصفحة وجرّب `/admin` - يجب السماح

---

## 🐛 استكشاف الأخطاء

### مشكلة: لا يمكن الوصول إلى لوحة التحكم
- تحقق من `role == "admin"` في Firestore
- تحقق من `isActive == true`
- تحقق من تحديث قواعد Firestore

### مشكلة: المنتجات لا تظهر
- تحقق من Firestore Console
- تحقق من `isActive: true` للمنتجات
- تحقق من Browser Console للأخطاء

### مشكلة: الصور لا تظهر
- تحقق من Firebase Storage Rules
- تحقق من روابط الصور في Firestore

---

## 🚀 الخطوات التالية

### تحسينات مقترحة:
1. ✨ صفحة إدارة المستخدمين في لوحة التحكم
2. ✨ إشعارات البريد الإلكتروني
3. ✨ تقارير متقدمة
4. ✨ Dark Mode
5. ✨ PWA Support

---

## 📄 الترخيص

هذا المشروع مملوك لمتجر كوالا.  
جميع الحقوق محفوظة © 2026

---

<div align="center">

### 🎉 جاهز للاستخدام!

**صُنع بـ ❤️ بواسطة Kiro AI**

🌐 **[quiz-d728a.web.app](https://quiz-d728a.web.app)**

</div>
