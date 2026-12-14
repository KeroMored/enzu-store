# 🛍️ متجر أباث - Abath Store

## موقع التجارة الإلكترونية للأزياء الفاخرة

[![Live](https://img.shields.io/badge/Live-abath--store.web.app-success)](https://abath-store.web.app)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-blue)](https://flutter.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Hosting-orange)](https://firebase.google.com)

---

## 🌐 الموقع المباشر

### **https://abath-store.web.app**

---

## 📋 نظرة عامة

متجر أباث هو منصة تجارة إلكترونية متطورة مبنية بتقنية Flutter Web، متخصصة في الأزياء والإكسسوارات الفاخرة. يتميز الموقع بتصميم عصري وتجربة مستخدم سلسة مع animations احترافية.

## ✨ المميزات الرئيسية

### 🎨 تصميم عصري
- **Material Design 3** مع ألوان فاخرة (Sage Green & Beige)
- **Responsive Design** يعمل على جميع الأجهزة
- **RTL Support** دعم كامل للعربية
- **Dark Mode Ready** جاهز للوضع الليلي

### 🎭 Animations احترافية
- ✨ **Fade & Slide In** - ظهور سلس للعناصر
- 🎯 **Staggered Grid** - ظهور تدريجي للمنتجات
- 🖱️ **Hover Effects** - تفاعل عند التمرير
- 👆 **Press Feedback** - ردة فعل عند الضغط
- 🦸 **Hero Animations** - انتقالات سينمائية
- 🛒 **Animated Badge** - شارة متحركة للسلة
- 💬 **WhatsApp FAB** - زر واتساب عائم

### 🛍️ وظائف التجارة الإلكترونية
- 📦 عرض المنتجات بشكل احترافي
- 🔍 تفاصيل المنتج مع صور
- 🛒 سلة تسوق متطورة
- 👤 نظام مستخدمين
- 🔐 لوحة تحكم إدارية
- 💬 تواصل مباشر عبر WhatsApp

## 🏗️ البنية التقنية

### Frontend
```
Flutter Web 3.x
├── Material Design 3
├── Provider (State Management)
├── Go Router (Navigation)
└── Custom Animation System
```

### Backend
```
Firebase
├── Hosting (Live)
├── Authentication (Ready)
├── Firestore Database (Ready)
└── Cloud Storage (Ready)
```

### Project Structure
```
lib/
├── app/
│   ├── router/      # Navigation & routing
│   └── theme/       # Colors, typography, themes
├── core/
│   ├── animations/  # Motion constants & animations
│   ├── services/    # Auth, storage services
│   └── widgets/     # Reusable components
└── features/
    ├── home/        # الصفحة الرئيسية
    ├── catalog/     # كتالوج المنتجات
    ├── product/     # تفاصيل المنتج
    ├── cart/        # سلة التسوق
    ├── auth/        # تسجيل دخول
    └── admin/       # لوحة التحكم
```

## 🚀 Quick Start

### المتطلبات
- Flutter SDK 3.0+
- Firebase CLI
- Node.js (للـ Firebase CLI)

### التثبيت

```bash
# 1. Clone المشروع
git clone <repository-url>
cd ecomerce

# 2. Install dependencies
flutter pub get

# 3. Login to Firebase
firebase login

# 4. Select project
firebase use quiz-d728a

# 5. Run locally
flutter run -d chrome
```

### Build للإنتاج

```bash
# Build Web
flutter build web --release

# Deploy to Firebase
firebase deploy --only hosting:abath-store
```

## 📱 الصفحات المتاحة

| الصفحة | الرابط | الوصف |
|-------|--------|-------|
| الرئيسية | `/` | الصفحة الرئيسية مع المنتجات المميزة |
| الكتالوج | `/catalog` | جميع المنتجات مع التصنيفات |
| تفاصيل المنتج | `/product/:id` | صفحة تفاصيل المنتج |
| السلة | `/cart` | سلة التسوق |
| الدفع | `/checkout` | صفحة إتمام الطلب |
| تسجيل دخول | `/auth/login` | تسجيل دخول المستخدم |
| الملف الشخصي | `/profile` | حساب المستخدم |
| لوحة التحكم | `/admin` | إدارة المنتجات والطلبات |

## 🎨 نظام الألوان

```dart
Primary:        #2F4F4F (Dark Slate Gray)
Primary Light:  #E8EDEA (Sage Green Light)
Primary Accent: #8FA99B (Sage Green)
Secondary:      #D4C5A0 (Beige)
Background:     #F8F6F1 (Warm White)
Surface:        #FFFFFF (White)
Text Primary:   #1A1A1A (Near Black)
Text Secondary: #757575 (Gray)
```

## 🎭 Animation Constants

```dart
Durations:
  instant: 100ms
  fast:    200ms
  standard: 300ms
  slow:    400ms
  
Curves:
  easeOutCubic
  easeOutBack
  easeInOutCubic
  
Scales:
  hover:   1.05x
  press:   0.98x
  
Stagger:
  interval: 100ms
  max:      600ms
```

## 📦 الحزم المستخدمة

```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.2          # State management
  go_router: ^14.7.1        # Routing
  firebase_core: ^3.12.0    # Firebase core
  firebase_auth: ^5.4.1     # Authentication
  cloud_firestore: ^5.6.0   # Database
  firebase_storage: ^12.4.0 # Storage
  url_launcher: ^6.3.1      # WhatsApp integration
```

## 🔧 Firebase Configuration

### Project Info
```
Display Name: ecommerce
Project ID:   quiz-d728a
Region:       us-central
```

### Sites
```
✅ abath-store.web.app (Current)
   quiz-d728a.web.app  (Default)
```

### للحصول على Firebase Config:
1. افتح [Firebase Console](https://console.firebase.google.com/project/quiz-d728a)
2. Project Settings ⚙️
3. Your apps → Web app
4. انسخ `firebaseConfig`
5. ضعه في `web/index.html`

## 📞 معلومات التواصل

- **WhatsApp**: +201000000000
- **Website**: https://abath-store.web.app
- **Admin Panel**: https://abath-store.web.app/admin/login

## 📊 Build Stats

```
✓ Build Time:     34.7s
✓ Files:          33
✓ Errors:         0
✓ Warnings:       6 (non-critical)
✓ Tests:          8/8 passing
✓ Font Reduction: 99%+
```

## 🎯 Roadmap

### Phase 1: Core Setup ✅
- [x] Project structure
- [x] Firebase setup
- [x] Basic routing
- [x] Theme system
- [x] Animation system

### Phase 2: UI/UX ✅
- [x] HomePage with logo
- [x] Product catalog
- [x] Product details
- [x] Shopping cart
- [x] Animations & interactions

### Phase 3: Backend Integration (Next)
- [ ] Complete Firebase config
- [ ] Authentication flow
- [ ] Firestore data structure
- [ ] Product CRUD operations
- [ ] Order management

### Phase 4: E-commerce Features
- [ ] Payment gateway
- [ ] Order tracking
- [ ] User reviews
- [ ] Wishlist
- [ ] Search & filters

### Phase 5: Advanced Features
- [ ] Admin analytics
- [ ] Push notifications
- [ ] Email marketing
- [ ] Multi-language
- [ ] PWA features

## 🐛 Troubleshooting

### الموقع لا يعمل؟
1. افتح DevTools (F12) → Console
2. تحقق من أخطاء JavaScript
3. تحقق من Firebase Config
4. راجع [FIREBASE_CORRECT_CONFIG.md](FIREBASE_CORRECT_CONFIG.md)

### مشاكل النشر؟
```bash
# تحقق من المشروع النشط
firebase projects:list

# حدد المشروع الصحيح
firebase use quiz-d728a

# تحقق من المواقع
firebase hosting:sites:list

# انشر من جديد
firebase deploy --only hosting:abath-store
```

### أخطاء البناء؟
```bash
# نظف المشروع
flutter clean

# احصل على الحزم
flutter pub get

# ابنِ من جديد
flutter build web --release
```

## 📚 Documentation

- [FIREBASE_CORRECT_CONFIG.md](FIREBASE_CORRECT_CONFIG.md) - دليل Firebase الكامل
- [DEPLOYMENT_SUCCESS.md](DEPLOYMENT_SUCCESS.md) - تفاصيل النشر
- [ANIMATION_SYSTEM.md](ANIMATION_SYSTEM.md) - نظام الحركة
- [START_HERE.md](START_HERE.md) - دليل البداية السريع
- [COMMANDS_CHEATSHEET.md](COMMANDS_CHEATSHEET.md) - الأوامر الأساسية

## 🤝 Contributing

المشروع مفتوح للتطوير. لإضافة ميزات جديدة:

1. Fork المشروع
2. أنشئ branch جديد (`git checkout -b feature/amazing-feature`)
3. Commit التغييرات (`git commit -m 'Add amazing feature'`)
4. Push للـ branch (`git push origin feature/amazing-feature`)
5. افتح Pull Request

## 📝 License

هذا المشروع خاص بـ **متجر أباث**.

## 👨‍💻 Author

**Abath Store Team**

---

## 🎉 النشر الحالي

```
✅ Status:      Live
✅ Version:     1.0.0
✅ Last Deploy: October 26, 2026
✅ URL:         https://abath-store.web.app
✅ Console:     https://console.firebase.google.com/project/quiz-d728a
```

---

<div align="center">

### مشروع مبني بـ ❤️ باستخدام Flutter & Firebase

**[🌐 زيارة الموقع](https://abath-store.web.app)** • 
**[📱 واتساب](https://wa.me/201000000000)** • 
**[⚙️ Firebase Console](https://console.firebase.google.com/project/quiz-d728a)**

</div>
