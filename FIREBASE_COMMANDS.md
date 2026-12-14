# 🔥 أوامر Firebase المهمة

## 📋 أوامر Hosting

### عرض جميع Sites
```bash
firebase hosting:sites:list
```
يعرض جميع الـ sites في المشروع مع الـ URLs

### النشر على site محدد
```bash
firebase deploy --only hosting:abath-store
```
أو
```bash
firebase deploy --only hosting --site abath-store
```

### النشر على جميع Sites
```bash
firebase deploy --only hosting
```

### عرض Channels (Preview URLs)
```bash
firebase hosting:channel:list
```

### حذف Channel
```bash
firebase hosting:channel:delete CHANNEL_NAME
```

---

## 🔐 أوامر Authentication

### عرض المستخدمين
```bash
firebase auth:export users.json
```

### استيراد مستخدمين
```bash
firebase auth:import users.json
```

---

## 📊 أوامر Firestore

### تصدير البيانات
```bash
firebase firestore:export gs://YOUR_BUCKET/backup
```

### استيراد البيانات
```bash
firebase firestore:import gs://YOUR_BUCKET/backup
```

### حذف collection (احذر!)
```bash
firebase firestore:delete COLLECTION_PATH --recursive
```

---

## 📁 أوامر Storage

### عرض الملفات
```bash
gsutil ls gs://YOUR_BUCKET
```

### نسخ ملفات
```bash
gsutil cp -r LOCAL_PATH gs://YOUR_BUCKET/PATH
```

---

## ⚙️ أوامر عامة

### تسجيل الدخول
```bash
firebase login
```

### تسجيل الخروج
```bash
firebase logout
```

### عرض المشاريع
```bash
firebase projects:list
```

### تحديد المشروع الحالي
```bash
firebase use PROJECT_ID
```
مثال:
```bash
firebase use abath-store
```

### عرض المشروع الحالي
```bash
firebase use
```

### إضافة alias للمشروع
```bash
firebase use --add
```

---

## 🔍 أوامر المعلومات

### عرض معلومات المشروع
```bash
firebase projects:list
```

### عرض إعدادات المشروع
```bash
firebase setup:web
```

---

## 🚀 سيناريوهات شائعة

### السيناريو 1: عندك أكثر من site

1. **شوف الـ sites المتاحة:**
```bash
firebase hosting:sites:list
```

2. **ارفع على site محدد:**
```bash
firebase deploy --only hosting:abath-store
```

### السيناريو 2: عندك أكثر من project

1. **شوف المشاريع:**
```bash
firebase projects:list
```

2. **اختر مشروع:**
```bash
firebase use abath-store
```

3. **ارفع:**
```bash
firebase deploy --only hosting
```

### السيناريو 3: تبي تجرب قبل النشر

1. **أنشئ preview channel:**
```bash
firebase hosting:channel:deploy preview
```

2. **هيديك URL للمعاينة:**
```
✔ Channel URL: https://abath-store--preview-xxxxx.web.app
```

3. **لما تتأكد، ارفع على production:**
```bash
firebase deploy --only hosting:abath-store
```

---

## ⚠️ تحذيرات

### أوامر خطرة (احذر!)

❌ **حذف المشروع:**
```bash
firebase projects:delete PROJECT_ID
```

❌ **حذف جميع بيانات Firestore:**
```bash
firebase firestore:delete --all-collections
```

❌ **حذف جميع ملفات Storage:**
```bash
gsutil rm -r gs://YOUR_BUCKET/*
```

---

## 💡 نصائح

### نصيحة 1: استخدم Aliases
```bash
# أضف aliases للمشاريع
firebase use --add

# ثم استخدمها بسهولة:
firebase use production
firebase use staging
```

### نصيحة 2: Preview قبل النشر
```bash
# جرب محلياً:
firebase serve

# أو أنشئ preview channel:
firebase hosting:channel:deploy test
```

### نصيحة 3: Backup قبل التحديثات
```bash
# backup Firestore:
firebase firestore:export gs://YOUR_BUCKET/backup-$(date +%Y%m%d)

# backup Storage:
gsutil -m cp -r gs://YOUR_BUCKET gs://BACKUP_BUCKET
```

---

## 📚 مراجع مفيدة

- [Firebase CLI Documentation](https://firebase.google.com/docs/cli)
- [Hosting Documentation](https://firebase.google.com/docs/hosting)
- [Firestore Documentation](https://firebase.google.com/docs/firestore)

---

## 🎯 للمشروع الحالي (abath-store)

### الأوامر الأساسية:

```bash
# 1. عرض الـ sites
firebase hosting:sites:list

# 2. البناء
flutter build web --release

# 3. النشر على abath-store
firebase deploy --only hosting:abath-store

# 4. فتح الموقع
# https://abath-store.web.app
```

---

<div align="center">

**🔥 Firebase CLI Reference**

للمساعدة في أي أمر:
```bash
firebase COMMAND --help
```

</div>
