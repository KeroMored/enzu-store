# تشخيص مشكلة الصلاحيات - Admin Products

## المشكلة
عند محاولة إضافة منتج جديد، يظهر خطأ:
- "Permission denied"
- "Failed to create product"

## الأسباب المحتملة

### 1. المستخدم غير موجود في users collection
**كيفية التحقق:**
1. افتح Firebase Console
2. اذهب إلى Firestore Database
3. افتح collection `users`
4. ابحث عن UID المستخدم الحالي

**الحل إذا لم يوجد:**
المستخدم يجب أن يُنشأ تلقائياً عند تسجيل الدخول. إذا لم يحدث:
- سجل خروج ثم سجل دخول مرة أخرى
- أو أنشئ المستند يدوياً في Firestore

### 2. role ليس admin
**كيفية التحقق:**
في Firestore → users → [user_id] تحقق من:
```json
{
  "role": "admin",  // يجب أن يكون "admin" وليس "user"
  "isActive": true  // يجب أن يكون true
}
```

**الحل:**
1. افتح Firestore Console
2. users collection
3. اختر المستخدم
4. عدّل `role` من `"user"` إلى `"admin"`
5. تأكد من `isActive: true`

### 3. المستخدم غير مسجل دخول
**كيفية التحقق:**
في Developer Console للمتصفح:
```javascript
console.log(firebase.auth().currentUser);
```

**الحل:**
سجل دخول مرة أخرى

## خطوات التشخيص السريعة

### الخطوة 1: تحقق من تسجيل الدخول
في Browser Console:
```javascript
// تحقق من المستخدم الحالي
firebase.auth().currentUser

// إذا كان null، سجل دخول أولاً
```

### الخطوة 2: تحقق من UID
احصل على UID المستخدم:
```javascript
console.log(firebase.auth().currentUser.uid);
```

### الخطوة 3: تحقق من Firestore
افتح: https://console.firebase.google.com/project/quiz-d728a/firestore/data/users
ابحث عن المستخدم بـ UID الذي حصلت عليه

### الخطوة 4: تأكد من الصلاحيات
في مستند المستخدم يجب أن يكون:
```
role: "admin"
isActive: true
```

### الخطوة 5: جرب مرة أخرى
بعد التأكد من كل شيء:
1. أعد تحميل الصفحة (Ctrl+F5)
2. حاول إضافة المنتج مرة أخرى

## الحلول الشائعة

### الحل 1: إنشاء admin يدوياً
إذا لم يوجد المستخدم في users collection:

1. افتح Firestore Console
2. اذهب إلى collection `users`
3. اضغط "Add document"
4. Document ID: [استخدم UID من firebase.auth().currentUser.uid]
5. أضف الحقول:
```json
{
  "email": "your@email.com",
  "displayName": "Your Name",
  "photoUrl": "https://...",
  "role": "admin",
  "isActive": true,
  "createdAt": [Timestamp now],
  "updatedAt": [Timestamp now]
}
```

### الحل 2: تحديث القواعد تم تنفيذه
تم تحديث `firestore.rules` لتشمل:
- ✅ التحقق من جميع الحقول المطلوبة
- ✅ السماح بالحقول الاختيارية (costPrice, originalPrice, etc.)
- ✅ التحقق من أن المستخدم admin قبل create/update

### الحل 3: Cache المتصفح
أحياناً المتصفح يحفظ القواعد القديمة:
1. افتح Developer Tools (F12)
2. Application → Clear Storage
3. Clear site data
4. أعد تحميل الصفحة

## كود التشخيص في المتصفح

افتح Developer Console (F12) وشغل:

```javascript
// 1. تحقق من المستخدم الحالي
const user = firebase.auth().currentUser;
console.log('Current User:', user);
console.log('UID:', user?.uid);
console.log('Email:', user?.email);

// 2. تحقق من المستخدم في Firestore
firebase.firestore().collection('users').doc(user.uid).get()
  .then(doc => {
    if (doc.exists) {
      console.log('User Document:', doc.data());
      console.log('Role:', doc.data().role);
      console.log('Is Active:', doc.data().isActive);
    } else {
      console.error('❌ User document does not exist in Firestore!');
    }
  });

// 3. حاول إنشاء منتج تجريبي
firebase.firestore().collection('products').add({
  name: 'Test Product',
  nameAr: 'منتج تجريبي',
  description: 'Test',
  descriptionAr: 'تجربة',
  price: 100,
  costPrice: 50,
  category: 'test',
  images: [],
  stock: 10,
  isActive: true,
  createdAt: firebase.firestore.Timestamp.now(),
  updatedAt: firebase.firestore.Timestamp.now(),
  availableSizes: [],
  availableColors: [],
  isSpecialOffer: false,
  isBestSeller: false
})
.then(doc => console.log('✅ Product created:', doc.id))
.catch(error => console.error('❌ Error:', error));
```

## الخلاصة السريعة

### ✅ ما تم إصلاحه:
1. تحديث Firestore Security Rules
2. التحقق من جميع الحقول المطلوبة
3. السماح بالحقول الاختيارية

### 🔍 ما تحتاج التحقق منه:
1. **المستخدم مسجل دخول؟**
2. **المستخدم موجود في users collection؟**
3. **role = "admin"؟**
4. **isActive = true؟**

### 🚀 الخطوة التالية:
1. تأكد من أنك مسجل دخول
2. تحقق من Firestore: https://console.firebase.google.com/project/quiz-d728a/firestore/data/users
3. تأكد من role = "admin" و isActive = true
4. أعد تحميل الصفحة وحاول مرة أخرى

---

**إذا استمرت المشكلة:**
انسخ الـ Error من Browser Console (F12) وأرسله لي للمساعدة.
