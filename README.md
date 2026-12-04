# فال‌نامه (Falnameh) - فال‌گیری فارسی

🌟 اپلیکیشن فال‌نامه یک اپ‌لیکیشن فال‌گیری جامع فارسی است که انواع مختلف فال‌ها را در یک جا ارائه می‌دهد.

## ✨ ویژگی‌های اپلیکیشن

- **فال ماه تولد** - فال بر اساس ماه تولد شمسی
- **فال سال حیوانی** - فال بر اساس سال حیوانی (شمسی و قمری)
- **فال ستاره‌شناسی** - فال بر اساس برج نجومی
- **فال ازدواج** - پیش‌بینی سازگاری و آینده ازدواجی
- **فال روزانه** - فال‌های روزانه متفاوت
- **فال قهوه** - تفسیر نقوش قهوه‌ریزی
- **فال حافظ** - استخاره از دیوان حافظ
- **فال تاروت** - فال کارت‌های تاروت

## 🎯 ویژگی‌های فنی

- ✅ رابط کاربری کامل RTL برای فارسی
- ✅ طراحی مادی و حرفه‌ای
- ✅ حفظ داده‌های کاربر با SharedPreferences
- ✅ تاریخ شمسی (جلالی)
- ✅ پشتیبانی از تم روز و شب
- ✅ Performance بهینه‌شده
- ✅ بدون تبلیغات

## 📱 نیازمندی‌ها

- Android 5.0+ (API 21+)
- حداقل 50 MB فضای آزاد

## 🚀 نحوه استفاده

1. اپلیکیشن را نصب کنید
2. تاریخ تولد شمسی خود را وارد کنید
3. نوع فال مورد نظر را انتخاب کنید
4. نتیجه فال را مشاهده کنید

## 🛠 توسعه

### نیازمندی‌های توسعه

- Flutter 3.13.0 یا بالاتر
- Dart 3.1.0 یا بالاتر
- Android SDK 21+

### راه‌اندازی پروژه

```bash
# کلون کردن پروژه
git clone https://github.com/miladmahmoudinia-prog/falnameh-android.git
cd falnameh-android

# دریافت dependencies
flutter pub get

# اجرای اپلیکیشن
flutter run

# ساخت APK release
flutter build apk --release

# ساخت AAB برای Google Play
flutter build appbundle --release
```

### ساختار پروژه

```
lib/
├── main.dart                 # نقطه ورود اپلیکیشن
├── models/
│   ├── user_model.dart       # مدل کاربر
│   └── fortune_model.dart    # مدل فال‌ها
├── screens/
│   ├── splash_screen.dart    # صفحه شروع
│   ├── onboarding_screen.dart # صفحه ثبت تاریخ تولد
│   ├── home_screen.dart      # صفحه خانه
│   ├── profile_screen.dart   # صفحه پروفایل
│   └── fortune_detail_screen.dart # صفحه جزئیات فال
└── services/
    ├── fortune_service.dart  # سرویس فال‌ها
    └── theme_service.dart    # سرویس تم
```

### Dependencies اصلی

- **provider** - مدیریت وضعیت
- **shared_preferences** - ذخیره‌سازی محلی
- **google_fonts** - فونت‌های فارسی
- **intl** - محلی‌سازی و تاریخ

## 📊 بیلد اتوماتیک

پروژه دارای GitHub Actions workflow است که:

- ✅ هر push به شاخه‌های اصلی را Build می‌کند
- ✅ کد را Analyze می‌کند
- ✅ APK release تولید می‌کند
- ✅ APK را به Releases منتشر می‌کند

### دانلود APK

APK‌های ساخته‌شده از [Releases](https://github.com/miladmahmoudinia-prog/falnameh-android/releases) قابل دانلود هستند.

## 🎨 طراحی و رنگ‌ها

- **رنگ اصلی**: #8B4513 (قهوه‌ای)
- **رنگ سیاق**: #6B3410 (قهوه‌ای تیره)
- **فونت**: Vazir (فارسی)
- **حالت**: Material Design 3

## 📝 لایسنس

این پروژه تحت لایسنس MIT منتشر شده است.

## 👨‍💻 توسعه‌دهنده

Milad Mahmoudinia

## 📧 تماس

برای هرگونه سؤال یا پیشنهاد، لطفا یک Issue باز کنید.

---

**نسخه**: 1.0.0  
**آخرین بروزرسانی**: 1405/09/13
