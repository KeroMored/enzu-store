# ⚡ Cheatsheet - الأوامر السريعة

## 🚀 النشر (الأكثر استخداماً)

```bash
# 1. بناء المشروع
flutter build web --release

# 2. عرض الـ sites المتاحة (اختياري)
firebase hosting:sites:list

# 3. النشر على abath-store
firebase deploy --only hosting:abath-store
```

**أو الأمر البديل:**
```bash
firebase deploy --only hosting --site abath-store
```

---

## 🔍 معلومات المشروع

```bash
# عرض جميع Sites
firebase hosting:sites:list

# عرض المشروع الحالي
firebase use

# عرض جميع المشاريع
firebase projects:list
```

---

## 🛠️ التطوير المحلي

```bash
# تشغيل محلياً
flutter run -d chrome

# تشغيل Firebase محلياً
firebase serve

# تشغيل Emulator Suite
firebase emulators:start
```

---

## 🧪 الاختبار

```bash
# اختبارات Flutter
flutter test

# تحليل الكود
flutter analyze

# تنسيق الكود
dart format lib/
```

---

## 🔐 تسجيل الدخول

```bash
# تسجيل دخول
firebase login

# تسجيل خروج
firebase logout

# تسجيل دخول (CI/CD)
firebase login:ci
```

---

## 📦 التهيئة

```bash
# تهيئة Firebase (أول مرة)
firebase init

# تهيئة Hosting فقط
firebase init hosting
```

---

## 🎯 للمشروع abath-store

### الأمر الكامل من البداية للنهاية:

```bash
# 1. تحديث الحزم (إذا لزم)
flutter pub get

# 2. التأكد من عدم وجود أخطاء
flutter analyze

# 3. البناء
flutter build web --release

# 4. التأكد من المشروع الصحيح
firebase use

# 5. عرض الـ sites (اختياري)
firebase hosting:sites:list

# 6. النشر!
firebase deploy --only hosting:abath-store

# ✅ تم! افتح: https://abath-store.web.app
```

---

## ⚠️ في حالة وجود مشاكل

```bash
# تنظيف البناء
flutter clean

# إعادة البناء
flutter pub get
flutter build web --release

# تسجيل خروج ودخول Firebase
firebase logout
firebase login

# إعادة النشر
firebase deploy --only hosting:abath-store
```

---

## 💾 Backup سريع

```bash
# نسخ مجلد build
cp -r build/web backup/web-$(date +%Y%m%d)

# أو على Windows PowerShell:
Copy-Item -Recurse build\web backup\web-$(Get-Date -Format "yyyyMMdd")
```

---

## 🎨 تحديثات على اللوجو

إذا غيرت `assets/images/Logo.jpg`:

```bash
# 1. تنظيف
flutter clean

# 2. إعادة البناء
flutter pub get
flutter build web --release

# 3. النشر
firebase deploy --only hosting:abath-store
```

---

## 📱 للموبايل (مستقبلاً)

```bash
# Android
flutter build apk --release
flutter build appbundle --release

# iOS
flutter build ios --release
```

---

<div align="center">

## 🎯 الأمر الأساسي للحفظ

```bash
flutter build web --release && firebase deploy --only hosting:abath-store
```

**كل ما تحتاجه في أمر واحد!** ⚡

</div>

---

## 📚 روابط سريعة

- **الموقع**: https://abath-store.web.app
- **Console**: https://console.firebase.google.com/project/ecomerce
- **Admin Panel**: https://abath-store.web.app/admin/login

---

## 🆘 مساعدة سريعة

```bash
# مساعدة Firebase
firebase --help

# مساعدة أمر محدد
firebase deploy --help

# مساعدة Flutter
flutter --help
flutter build --help
```

---

<div align="center">

**💡 نصيحة**: احفظ هذا الملف كمرجع سريع!

</div>
