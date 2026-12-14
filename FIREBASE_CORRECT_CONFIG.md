# Firebase Configuration - المعلومات الصحيحة ✅

## معلومات المشروع الصحيحة

### ⚠️ مهم جدًا: الفرق بين Display Name و Project ID

```
✅ Project Display Name: ecommerce
✅ Project ID (الفعلي): quiz-d728a
✅ Hosting Site Name: abath-store
✅ رابط الموقع: https://abath-store.web.app
```

## Firebase Configuration الصحيح

```javascript
const firebaseConfig = {
  apiKey: "YOUR_API_KEY",              // اجلبه من Firebase Console
  authDomain: "quiz-d728a.firebaseapp.com",
  projectId: "quiz-d728a",             // اسم المشروع الفعلي (Project ID)
  storageBucket: "quiz-d728a.appspot.com",
  messagingSenderId: "YOUR_SENDER_ID",
  appId: "YOUR_APP_ID"
};
```

## المواقع المتاحة في المشروع

```
┌─────────────┬─────────────────────────────┐
│ Site ID     │ Default URL                 │
├─────────────┼─────────────────────────────┤
│ abath-store │ https://abath-store.web.app │ ← الموقع المطلوب
│ quiz-d728a  │ https://quiz-d728a.web.app  │
└─────────────┴─────────────────────────────┘
```

## الملفات المهمة

### 1. `.firebaserc`
```json
{
  "projects": {
    "default": "quiz-d728a"
  }
}
```
✅ تم التحديث بشكل صحيح

### 2. `firebase.json`
```json
{
  "hosting": {
    "site": "abath-store",
    "public": "build/web",
    "ignore": ["firebase.json", "**/.*", "**/node_modules/**"],
    "rewrites": [
      {
        "source": "**",
        "destination": "/index.html"
      }
    ]
  }
}
```
✅ تم التحديث بشكل صحيح

### 3. `web/index.html`
```javascript
const firebaseConfig = {
  projectId: "quiz-d728a",                    // ✅ صحيح
  authDomain: "quiz-d728a.firebaseapp.com",   // ✅ صحيح
  storageBucket: "quiz-d728a.appspot.com"     // ✅ صحيح
};
```
✅ تم التحديث بشكل صحيح

## خطوات النشر الصحيحة

### 1. تحديد المشروع
```bash
firebase use quiz-d728a
```

### 2. التحقق من المواقع المتاحة
```bash
firebase hosting:sites:list
```
يجب أن ترى `abath-store` في القائمة

### 3. بناء التطبيق
```bash
flutter build web --release
```

### 4. نشر على الموقع المحدد
```bash
# الطريقة الأولى (مفضلة)
firebase deploy --only hosting:abath-store

# أو الطريقة الثانية
firebase deploy --only hosting --site abath-store
```

## التحقق من النشر

بعد النشر بنجاح:
```bash
✔ Deploy complete!

Project Console: https://console.firebase.google.com/project/quiz-d728a/overview
Hosting URL: https://abath-store.web.app
```

## الأخطاء الشائعة وحلولها

### ❌ خطأ: "could not find sites for project abath-store"
**السبب**: استخدام اسم الموقع بدلاً من اسم المشروع
**الحل**: استخدم `firebase use quiz-d728a`

### ❌ خطأ: "No targets in firebase.json for hosting"
**السبب**: عدم تحديد الموقع في firebase.json
**الحل**: أضف `"site": "abath-store"` في firebase.json

### ❌ خطأ: Deploy يذهب لموقع خاطئ
**السبب**: عدم تحديد الموقع في أمر النشر
**الحل**: استخدم `firebase deploy --only hosting:abath-store`

## روابط مهمة

- **الموقع المباشر**: https://abath-store.web.app
- **Firebase Console**: https://console.firebase.google.com/project/quiz-d728a
- **Hosting Settings**: https://console.firebase.google.com/project/quiz-d728a/hosting/sites
- **Admin Panel**: https://abath-store.web.app/admin/login

## Firebase Console Access

للحصول على Firebase Configuration الكامل:
1. افتح Firebase Console: https://console.firebase.google.com/project/quiz-d728a
2. اذهب إلى Project Settings (⚙️ أعلى اليسار)
3. انزل لـ "Your apps" 
4. اختر Web App أو أضف واحد جديد
5. انسخ قيم `firebaseConfig`

## ملاحظات مهمة

1. **Project Display Name** = "ecommerce" (الاسم المعروض فقط)
2. **Project ID** = "quiz-d728a" (المعرّف الفعلي - لا يمكن تغييره)
3. **Site name** (`abath-store`) يمكن تغييره أو إضافة مواقع جديدة
4. يمكن أن يكون لديك مواقع متعددة على نفس المشروع
5. كل موقع له رابط منفصل: `https://[site-name].web.app`

---

✅ **جميع الملفات محدثة الآن مع المعلومات الصحيحة**
