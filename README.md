# 🛍️ Enzu Store

متجر إلكتروني متكامل مبني باستخدام Flutter و Firebase

## ✨ المميزات الرئيسية

### 🎯 للعملاء
- 🛒 تصفح المنتجات والفئات
- 🎨 اختيار متعدد للألوان والمقاسات
- 🎁 ألعاب ترفيهية (عجلة الحظ، سكراتش، XO)
- 💰 نقاط الولاء والكوبونات
- 📦 تتبع الطلبات
- 💬 التواصل عبر واتساب
- 🌐 دعم كامل للغة العربية

### 👨‍💼 للإدارة
- 📊 لوحة تحكم شاملة
- 📦 إدارة المنتجات والمخزون
- 🛍️ إدارة الطلبات
- 💵 نظام محاسبي متكامل
- 📈 تقارير وتحليلات
- 🚚 إدارة الشحن والمناطق
- 🎫 إدارة الكوبونات
- 👥 إدارة المستخدمين

## 🏗️ البنية التقنية

### Frontend
- **Framework**: Flutter 3.x
- **State Management**: Cubit (flutter_bloc)
- **Routing**: Go Router
- **UI/UX**: Material Design 3 مع تصميم مخصص

### Backend
- **Firebase Authentication**: نظام تسجيل الدخول
- **Cloud Firestore**: قاعدة البيانات
- **Firebase Storage**: تخزين الصور
- **Firebase Hosting**: استضافة التطبيق

### المكتبات الرئيسية
```yaml
dependencies:
  flutter_bloc: ^8.1.6
  go_router: ^14.6.2
  cloud_firestore: ^5.5.0
  firebase_auth: ^5.3.3
  firebase_storage: ^12.3.6
  cached_network_image: ^3.4.1
  intl: ^0.19.0
```

## 🚀 البدء السريع

### المتطلبات
- Flutter SDK (3.0 أو أحدث)
- Firebase Project مع Firestore و Authentication
- Node.js (لـ Firebase CLI)

### التثبيت

1. **Clone المشروع**
```bash
git clone https://github.com/YOUR_USERNAME/Enzu-store.git
cd Enzu-store
```

2. **تثبيت التبعيات**
```bash
flutter pub get
```

3. **إعداد Firebase**
```bash
# تسجيل الدخول لـ Firebase
firebase login

# تهيئة المشروع
flutterfire configure
```

4. **تشغيل التطبيق**
```bash
# للويب
flutter run -d chrome

# للأندرويد
flutter run -d android

# للـ iOS
flutter run -d ios
```

## 📱 الأنظمة المدعومة

- ✅ Web (مُحسّن)
- ✅ Android
- ✅ iOS
- ✅ Windows
- ✅ macOS
- ✅ Linux

## 🔐 أول مستخدم Admin

بعد تشغيل التطبيق لأول مرة:

1. افتح `/admin/signup`
2. أنشئ حساب Admin الأول
3. استخدم `/admin` لتسجيل الدخول

**معلومات مهمة**: 
- أول مستخدم يتم تسجيله يصبح Super Admin تلقائياً
- يمكن للـ Super Admin إضافة مشرفين آخرين

## 📂 هيكل المشروع

```
lib/
├── app/                    # تكوين التطبيق
│   ├── localization/       # الترجمات
│   ├── router/            # التوجيه
│   └── theme/             # الثيم والألوان
├── core/                  # الوظائف الأساسية
│   ├── animations/        # الرسوم المتحركة
│   ├── services/          # الخدمات
│   ├── utils/             # الأدوات المساعدة
│   └── widgets/           # الويدجتات المشتركة
├── data/                  # طبقة البيانات
│   ├── models/            # النماذج
│   └── repositories/      # المستودعات
└── features/              # الميزات
    ├── home/              # الصفحة الرئيسية
    ├── catalog/           # الكتالوج
    ├── cart/              # السلة
    ├── checkout/          # الدفع
    ├── orders/            # الطلبات
    ├── game/              # الألعاب
    ├── admin/             # لوحة التحكم
    └── ...
```

## 🔥 Firebase Setup

### Firestore Collections
```
- products              # المنتجات
- categories           # الفئات
- orders               # الطلبات
- users                # المستخدمين
- carts                # السلات
- admin_users          # المشرفين
- coupons              # الكوبونات
- shipping_zones       # مناطق الشحن
- game_attempts        # محاولات الألعاب
- loyalty_points       # نقاط الولاء
- expenses             # المصروفات
- payments             # المدفوعات
```

### Security Rules
تأكد من تطبيق القواعد الأمنية من ملف `firestore.rules`

### Storage Rules
تأكد من تطبيق القواعد الأمنية من ملف `storage.rules`

## 🎨 التخصيص

### الألوان
قم بتعديل `lib/app/theme/app_colors.dart`

### الخطوط
الخطوط موجودة في `assets/fonts/`:
- Plus Jakarta Sans (English)
- Tajawal (Arabic)

### الشعار
استبدل الصور في `assets/images/`:
- `Logo.png` - الشعار الرئيسي
- `LogoFORTAB.png` - شعار التاب

## 🌐 النشر

### Web (Firebase Hosting)
```bash
flutter build web --release
firebase deploy --only hosting
```

### Android
```bash
flutter build apk --release
# أو
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

## 📊 الميزات القادمة

- [ ] إشعارات push
- [ ] دفع إلكتروني (بطاقات)
- [ ] تتبع الشحنات مع شركات الشحن
- [ ] دردشة مباشرة مع الدعم
- [ ] تقييمات ومراجعات المنتجات
- [ ] قوائم الأمنيات
- [ ] مقارنة المنتجات
- [ ] تطبيق للموردين

## 🤝 المساهمة

نرحب بالمساهمات! الرجاء:
1. Fork المشروع
2. أنشئ branch جديد (`git checkout -b feature/AmazingFeature`)
3. Commit التغييرات (`git commit -m 'Add some AmazingFeature'`)
4. Push إلى Branch (`git push origin feature/AmazingFeature`)
5. افتح Pull Request

## 📝 الترخيص

هذا المشروع مرخص تحت MIT License - انظر ملف [LICENSE](LICENSE) للتفاصيل

## 📞 التواصل

- **الموقع**: [enzustore.com](https://enzustore.com)
- **البريد**: support@enzustore.com
- **واتساب**: متاح في التطبيق

## 🙏 شكر خاص

شكر خاص لجميع المكتبات والأدوات مفتوحة المصدر التي جعلت هذا المشروع ممكناً:
- Flutter Team
- Firebase Team
- المساهمين في المكتبات المستخدمة

---

صنع بـ ❤️ باستخدام Flutter
