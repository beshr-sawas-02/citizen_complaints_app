# 📱 تطبيق شكاوى المواطنين - Flutter

تطبيق موبايل لإدارة ومتابعة شكاوى المواطنين مبني بـ Flutter مع GetX.

## 🎨 التصميم
- **الألوان**: كحلي (Navy) + أبيض
- **الخط**: Cairo (عربي)
- **الاتجاه**: RTL (من اليمين لليسار)

## 🛠️ التقنيات المستخدمة

| التقنية | الاستخدام |
|---------|-----------|
| Flutter 3.29+ | Framework |
| GetX | State Management + Navigation + DI |
| Dio | HTTP Client |
| GetStorage | Local Storage |
| Mapbox GL | Maps & Location |
| Image Picker | Camera & Gallery |
| Shimmer | Loading Effects |

## 📁 هيكل المشروع

```
lib/
├── main.dart
├── bindings/          # GetX Dependency Injection
├── controllers/       # GetX Controllers
├── data/
│   ├── models/        # Data Models
│   ├── providers/     # API Provider (Dio)
│   └── repositories/  # Data Access Layer
├── routes/            # Navigation Routes
├── utils/             # Helpers & Constants
├── views/             # UI Screens
└── widgets/           # Reusable Components
```


## 📱 الشاشات

| الشاشة | الوصف |
|--------|-------|
| Splash | شاشة البداية |
| Onboarding | التعريف بالتطبيق |
| Login | تسجيل الدخول |
| Register | إنشاء حساب |
| Home | الرئيسية + الإحصائيات |
| Complaints List | قائمة الشكاوى |
| Complaint Details | تفاصيل الشكوى + التايم لاين |
| Create Complaint | تقديم شكوى جديدة |
| Notifications | الإشعارات |
| Profile | الملف الشخصي |
| My Ratings | تقييماتي |



## 📦 التبعيات (pubspec.yaml)

```yaml
dependencies:
  get: ^4.6.6
  dio: ^5.4.3+1
  get_storage: ^2.1.1
  mapbox_gl: ^0.16.0
  geolocator: ^11.0.0
  image_picker: ^1.0.7
  image_cropper: ^5.0.1
  cached_network_image: ^3.3.1
  shimmer: ^3.0.0
  intl: ^0.19.0
  animate_do: ^3.3.4
```

## 🎯 الميزات

- ✅ تسجيل دخول / إنشاء حساب
- ✅ عرض الشكاوى مع التصفية والبحث
- ✅ تقديم شكوى جديدة مع صور وموقع
- ✅ تتبع حالة الشكوى (Timeline)
- ✅ إشعارات التحديثات
- ✅ تقييم الخدمة
- ✅ تعديل الملف الشخصي
- ✅ تغيير كلمة المرور
- ✅ دعم كامل للغة العربية (RTL)

## 📄 الترخيص

MIT License

---

**تطوير**: فريق التطوير