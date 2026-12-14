# نظام المصادقة - KOALA STORE

## نظرة عامة

تم تطبيق نظام مصادقة كامل باستخدام Google Sign-In مع التحكم في الأدوار (Role-Based Access Control).

## كيف يعمل النظام

### 1. تسجيل الدخول بواسطة Google

- أي مستخدم يمكنه تسجيل الدخول باستخدام حساب Google الخاص به
- عند تسجيل الدخول لأول مرة، يتم إنشاء مستند للمستخدم تلقائياً في collection `users`

### 2. بيانات المستخدم (UserModel)

كل مستخدم لديه المعلومات التالية في Firestore:

```dart
{
  "id": "user_uid",
  "email": "user@example.com",
  "displayName": "User Name",
  "photoUrl": "https://...",
  "role": "user",  // أو "admin"
  "isActive": true,
  "createdAt": Timestamp,
  "updatedAt": Timestamp
}
```

### 3. الأدوار (Roles)

هناك دورين أساسيين:

#### `user` (المستخدم العادي) - الافتراضي
- يمكنه تصفح المنتجات
- يمكنه إنشاء الطلبات
- يمكنه عرض طلباته الخاصة
- **لا يمكنه** الوصول إلى لوحة التحكم

#### `admin` (المشرف)
- كل صلاحيات المستخدم العادي
- الوصول إلى لوحة التحكم (`/admin`)
- إدارة المنتجات (إضافة، تعديل، حذف)
- إدارة الطلبات (تغيير الحالة، إضافة ملاحظات)
- عرض التقارير والإحصائيات

### 4. كيفية تحويل مستخدم إلى مشرف

يجب تغيير قيمة `role` من `user` إلى `admin` في Firestore Console:

1. افتح Firebase Console
2. اذهب إلى Firestore Database
3. افتح collection `users`
4. اختر المستخدم المطلوب
5. عدّل حقل `role` من `"user"` إلى `"admin"`
6. احفظ التغييرات

أو باستخدام UserRepository في الكود:

```dart
await userRepository.updateUserRole(userId, UserRole.admin);
```

### 5. قواعد الأمان (Security Rules)

تم تطبيق قواعد أمان متقدمة في Firestore:

```javascript
function isAdmin() {
  return isAuthenticated() && 
         exists(/databases/$(database)/documents/users/$(request.auth.uid)) &&
         get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin' &&
         get(/databases/$(database)/documents/users/$(request.auth.uid)).data.isActive == true;
}
```

## الملفات المهمة

### Models
- `lib/data/models/user_model.dart` - نموذج بيانات المستخدم مع UserRole enum

### Repositories
- `lib/data/repositories/user_repository.dart` - إدارة بيانات المستخدمين في Firestore

### Services
- `lib/core/services/auth_service.dart` - خدمة المصادقة الرئيسية
  - `signInWithGoogle()` - تسجيل الدخول بواسطة Google
  - `signOut()` - تسجيل الخروج
  - `isCurrentUserAdmin()` - التحقق من صلاحيات المشرف
  - `getCurrentUserRole()` - الحصول على دور المستخدم الحالي
  - `_createOrUpdateUser()` - إنشاء أو تحديث بيانات المستخدم

## تدفق العمل (Flow)

### عند تسجيل الدخول لأول مرة:
1. المستخدم يضغط على "تسجيل الدخول بواسطة Google"
2. يتم فتح نافذة Google Sign-In
3. بعد الموافقة، يتم استدعاء `signInWithGoogle()`
4. يتم إنشاء مستند في `users` collection
5. يتم تعيين `role: "user"` افتراضياً
6. يتم حفظ معلومات المستخدم (الاسم، البريد، الصورة)

### عند تسجيل الدخول مجدداً:
1. المستخدم يضغط على "تسجيل الدخول"
2. يتم التحقق من وجود المستخدم في `users` collection
3. يتم تحديث `updatedAt` فقط (لا يتم تغيير الدور)
4. يتم توجيه المستخدم حسب دوره

### التحقق من صلاحيات المشرف:
```dart
// في أي صفحة تحتاج التحقق
final authService = context.read<AuthService>();
final isAdmin = await authService.isCurrentUserAdmin();

if (isAdmin) {
  // عرض لوحة التحكم
} else {
  // عرض رسالة عدم وجود صلاحيات
}
```

## أمثلة على الاستخدام

### 1. التحقق من الدور قبل الوصول لصفحة:

```dart
onPressed: () async {
  final isAdmin = await context.read<AuthService>().isCurrentUserAdmin();
  if (isAdmin) {
    Navigator.pushNamed(context, '/admin');
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('ليس لديك صلاحيات الوصول')),
    );
  }
}
```

### 2. الحصول على بيانات المستخدم الحالي:

```dart
final authService = context.read<AuthService>();
final currentUser = authService.currentUser;
final userRole = await authService.getCurrentUserRole();

print('User: ${currentUser?.displayName}');
print('Role: $userRole');
```

### 3. تحديث دور مستخدم (للمشرفين فقط):

```dart
final userRepository = context.read<UserRepository>();
await userRepository.updateUserRole('user_uid', UserRole.admin);
```

## الحماية والأمان

### 1. قواعد Firestore
- المستخدمون العاديون يمكنهم قراءة وتعديل بياناتهم الخاصة فقط
- المشرفون يمكنهم قراءة جميع بيانات المستخدمين
- فقط المشرفون يمكنهم تغيير الأدوار
- يجب أن يكون `isActive: true` للوصول إلى لوحة التحكم

### 2. التحقق في التطبيق
- كل صفحة admin تتحقق من الصلاحيات عند الدخول
- الأزرار والقوائم تظهر حسب صلاحيات المستخدم
- الطلبات إلى Firestore محمية بالقواعد

### 3. منع الوصول غير المصرح
- لا يمكن لمستخدم عادي الوصول إلى `/admin` routes
- الطلبات غير المصرح بها ترجع بخطأ من Firestore
- يتم عرض رسالة خطأ واضحة للمستخدم

## ملاحظات مهمة

1. **الدور الافتراضي هو `user`** - يجب تغييره يدوياً في Firestore لجعل المستخدم مشرفاً

2. **التحقق من الصلاحيات يتم على مستويين:**
   - في التطبيق (للواجهة)
   - في قواعد Firestore (للأمان الحقيقي)

3. **يمكن تعطيل مستخدم** بتغيير `isActive` إلى `false` حتى لو كان مشرفاً

4. **الموقع المنشور:** https://quiz-d728a.web.app

## اختبار النظام

1. قم بتسجيل الدخول بحساب Google
2. تحقق من إنشاء المستند في Firestore → users collection
3. تحقق من أن `role: "user"` و `isActive: true`
4. حاول الوصول إلى `/admin` - يجب أن تحصل على رسالة خطأ
5. غيّر `role` إلى `"admin"` في Firestore
6. أعد تحميل الصفحة وحاول الوصول إلى `/admin` - يجب أن ينجح

---

تم التطوير بواسطة Kiro AI Assistant 🤖
آخر تحديث: 26 أكتوبر 2026
