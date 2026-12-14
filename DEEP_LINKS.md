# نظام الروابط المباشرة (Deep Links) - KOALA STORE

## ✅ تم تفعيل نظام الروابط المباشرة!

الآن كل صفحة في الموقع لها رابط خاص بها يمكنك مشاركته.

## 🔗 أنواع الروابط

### 1. الصفحة الرئيسية
```
https://koalastore.web.app
```

### 2. صفحة منتج معين
```
https://koalastore.web.app/product/{product-id}
```

**مثال:**
```
https://koalastore.web.app/product/abc123
https://koalastore.web.app/product/xyz789
```

### 3. صفحة الإدارة
```
https://koalastore.web.app/admin
https://koalastore.web.app/admin/products
https://koalastore.web.app/admin/orders
https://koalastore.web.app/admin/settings
```

### 4. صفحة Checkout
```
https://koalastore.web.app/checkout
```

## 📱 كيفية الحصول على رابط منتج

### الطريقة 1: من المتصفح
1. افتح المنتج
2. انسخ الرابط من شريط العنوان في المتصفح
3. شاركه على Facebook, WhatsApp, أو أي مكان

### الطريقة 2: من Admin Panel
1. افتح Admin Panel
2. اذهب لصفحة المنتجات
3. كل منتج له ID
4. استخدم الصيغة: `https://koalastore.web.app/product/{product-id}`

## 🎯 مثال عملي

**سيناريو:** عندك ساعة رولكس ذهبية وعايز تشير الرابط على Facebook

1. **افتح المنتج في الموقع**
   - افتح https://koalastore.web.app
   - اضغط على الساعة
   
2. **انسخ الرابط**
   - هيطلع في المتصفح مثلاً: `https://koalastore.web.app/product/rolex-gold-123`
   
3. **شارك الرابط**
   - اكتب بوست على Facebook
   - حط الرابط في البوست
   - لما حد يضغط على الرابط → هيفتح صفحة الساعة مباشرة!

## ✨ المميزات

### قبل (Hash URLs)
```
❌ https://koalastore.web.app/#/product/abc123
```
- الرابط فيه علامة # قبيحة
- مش بيظهر كويس على السوشيال ميديا
- محركات البحث مش بتحبه

### بعد (Clean URLs)
```
✅ https://koalastore.web.app/product/abc123
```
- رابط نظيف وجميل
- يظهر احترافي على Facebook و WhatsApp
- محركات البحث بتحبه (SEO أفضل)

## 🌐 السوشيال ميديا

عند مشاركة الرابط على Facebook أو WhatsApp، هيظهر:

```
KOALA STORE

كل اللي يكمل أناقتك هتلاقيه في KOALA.

[صورة اللوجو]
```

## 🔧 التفاصيل التقنية

### التعديلات المنفذة

1. **main.dart**
   ```dart
   import 'package:flutter_web_plugins/url_strategy.dart';
   
   void main() {
     usePathUrlStrategy(); // Clean URLs
     runApp(MyApp());
   }
   ```

2. **firebase.json**
   ```json
   {
     "rewrites": [
       {
         "source": "**",
         "destination": "/index.html"
       }
     ]
   }
   ```

3. **index.html**
   - تم تحديث meta tags للـ Open Graph
   - تم تحديث العنوان والوصف

### GoRouter Configuration
```dart
GoRouter(
  routes: [
    GoRoute(path: '/', builder: ...),
    GoRoute(path: '/product/:id', builder: ...),
    GoRoute(path: '/admin', builder: ...),
    GoRoute(path: '/checkout', builder: ...),
  ],
)
```

## 📊 أمثلة روابط حقيقية

بعد إضافة منتجات في Admin Panel، الروابط هتبقى:

```
https://koalastore.web.app/product/watch-rolex-gold
https://koalastore.web.app/product/bag-gucci-black
https://koalastore.web.app/product/belt-leather-brown
https://koalastore.web.app/product/wallet-lv-classic
```

## ⚠️ ملاحظات مهمة

1. **الروابط case-sensitive**: يعني `Product` مختلف عن `product`
2. **Product ID** يجب أن يكون فريد لكل منتج
3. **لو الرابط مش موجود**: المستخدم يروح للصفحة الرئيسية
4. **تحديث الصورة**: بعد كل build جديد، الصورة الجديدة هتظهر

## 🚀 الموقع المباشر

https://koalastore.web.app

---

**آخر تحديث:** October 26, 2026
