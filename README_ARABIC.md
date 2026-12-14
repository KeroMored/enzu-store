# متجر أباث - منصة التجارة الإلكترونية

<div align="center">

![متجر أباث](assets/images/Logo.jpg)

**منصة تجارة إلكترونية فاخرة للأزياء والإكسسوارات**

🌐 [abath-store.web.app](https://abath-store.web.app)

</div>

---

## 📋 نظرة عامة

متجر أباث هو منصة تجارة إلكترونية حديثة مبنية بتقنية Flutter Web، مصممة خصيصاً لبيع الأزياء والإكسسوارات الفاخرة مع تجربة مستخدم راقية وسلسة.

### المنتجات
- ⌚ ساعات رجالية ونسائية
- 👜 حقائب فاخرة
- 👔 أحزمة جلدية
- 👛 محافظ
- 💐 عطور

---

## ✨ المميزات

### للعملاء
- 🛒 **تسوق سهل**: واجهة بسيطة وأنيقة
- 👤 **شراء كضيف**: لا حاجة لحساب
- 🔍 **بحث وفلترة**: ابحث عن المنتجات بسهولة
- 📱 **متجاوب**: يعمل على جميع الأجهزة
- 💬 **واتساب**: تواصل مباشر مع المتجر
- 🎨 **حركات أنيقة**: تفاعلات سلسة وفاخرة

### لوحة التحكم (Admin)
- 📦 **إدارة المنتجات**: إضافة/تعديل/حذف
- 📋 **إدارة الطلبات**: متابعة حالة الطلبات
- 📊 **المحاسبة**: تقارير مالية شاملة
- 📈 **المخزون**: إدارة الكميات
- 💰 **المصروفات**: تسجيل المصروفات

---

## 🚀 البدء السريع

### المتطلبات
- Flutter SDK ^3.10.7
- Firebase Account
- Node.js (لـ Firebase CLI)

### التثبيت

```bash
# 1. استنساخ المشروع
git clone <repository-url>
cd ecomerce

# 2. تثبيت الحزم
flutter pub get

# 3. تشغيل المشروع
flutter run -d chrome
```

### إعداد Firebase

اتبع الخطوات في: [FIREBASE_CONFIG.md](FIREBASE_CONFIG.md)

### النشر

اتبع الدليل الكامل في: [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md)

**أوامر سريعة**:
```bash
# بناء للويب
flutter build web --release

# النشر على Firebase
firebase deploy --only hosting
```

---

## 🏗️ البنية المعمارية

### التقنيات المستخدمة
- **Frontend**: Flutter Web
- **Backend**: Firebase (Firestore + Auth + Storage)
- **State Management**: BLoC/Cubit
- **Navigation**: Go Router
- **Styling**: Custom Theme System

### هيكل المشروع

```
lib/
├── app/                    # إعدادات التطبيق
│   ├── router/            # التنقل والمسارات
│   └── theme/             # الألوان والأنماط
├── core/                   # الوظائف المشتركة
│   ├── animations/        # نظام الحركات
│   ├── services/          # الخدمات (Firebase, Auth)
│   ├── widgets/           # Widgets قابلة لإعادة الاستخدام
│   └── utils/             # أدوات مساعدة
├── data/                   # طبقة البيانات
│   ├── models/            # نماذج البيانات
│   └── repositories/      # المستودعات
└── features/              # الميزات
    ├── home/              # الصفحة الرئيسية
    ├── catalog/           # صفحة المنتجات
    ├── product_details/   # تفاصيل المنتج
    ├── cart/              # سلة التسوق
    ├── checkout/          # الدفع
    ├── orders/            # الطلبات
    └── admin/             # لوحة التحكم
```

---

## 🎨 نظام الحركات (Animation System)

المشروع يتضمن نظام حركات متطور للحصول على تجربة فاخرة:

- ✨ **Hover Effects**: تأثيرات عند المرور على المنتجات
- 🎭 **Staggered Animations**: دخول متدرج للعناصر
- 💫 **Page Transitions**: انتقالات سلسة بين الصفحات
- 🎪 **Floating Button**: زر واتساب عائم بحركة مميزة
- 🛒 **Cart Badge**: شارة السلة بحركة ارتداد

📖 **دليل كامل**: [ANIMATION_SYSTEM.md](ANIMATION_SYSTEM.md)

---

## 📱 لقطات الشاشة

### الصفحة الرئيسية
- عرض اللوجو في الأعلى
- قسم البطل (Hero Section)
- الفئات مع حركات Hover
- زر واتساب عائم

### صفحة المنتجات
- شبكة المنتجات مع دخول متدرج
- فلاتر وترتيب
- بطاقات منتجات تفاعلية

### لوحة التحكم
- لوحة معلومات شاملة
- إدارة سهلة للمنتجات
- تقارير مالية مفصلة

---

## 🔐 الأمان

- ✅ **Firebase Security Rules**: قواعد أمان صارمة
- ✅ **Admin Authorization**: التحقق من صلاحيات المدير
- ✅ **Data Validation**: التحقق من صحة البيانات
- ✅ **Secure Storage**: تخزين آمن للصور

---

## 📊 حالة المشروع

| الميزة | الحالة | التقدم |
|--------|--------|--------|
| نظام الحركات | ✅ مكتمل | 100% |
| المنتجات | ✅ مكتمل | 100% |
| سلة التسوق | ✅ مكتمل | 100% |
| الدفع | ✅ مكتمل | 100% |
| لوحة التحكم | ✅ مكتمل | 100% |
| المحاسبة | ✅ مكتمل | 100% |
| واجهة الموبايل | ✅ متجاوب | 100% |

**الحالة الإجمالية**: 🎉 **جاهز للإنتاج**

---

## 📚 التوثيق

- 📖 [دليل إعداد Firebase](FIREBASE_CONFIG.md)
- 🚀 [دليل النشر](DEPLOYMENT_GUIDE.md)
- 🎨 [نظام الحركات](ANIMATION_SYSTEM.md)
- 🔍 [مراجعة الكود](PRODUCTION_CODE_REVIEW.md)
- ✅ [تقرير الإصلاحات](FINAL_FIX_REPORT.md)

---

## 🛠️ تطوير

### تشغيل الاختبارات
```bash
flutter test
```

### تحليل الكود
```bash
flutter analyze
```

### تنسيق الكود
```bash
dart format lib/
```

---

## 🤝 المساهمة

1. Fork المشروع
2. إنشاء فرع للميزة (`git checkout -b feature/amazing-feature`)
3. Commit التغييرات (`git commit -m 'Add amazing feature'`)
4. Push للفرع (`git push origin feature/amazing-feature`)
5. فتح Pull Request

---

## 📝 الترخيص

هذا المشروع خاص ومملوك لمتجر أباث.

---

## 📞 التواصل

- 📧 Email: admin@abath-store.com
- 💬 WhatsApp: +201000000000
- 🌐 Website: https://abath-store.web.app

---

<div align="center">

صُنع بـ ❤️ لمتجر أباث

**2026 © متجر أباث - جميع الحقوق محفوظة**

</div>
