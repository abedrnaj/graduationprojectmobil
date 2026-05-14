# 🚀 StoneArt Catalog - Setup Guide

## English Version

### ✅ Project Status
Your project is now **fully optimized and ready to run**!

### Quick Start (Easiest Way)

**Option 1: Windows Users**
- Double-click `run.bat` file in the project folder
- The app will automatically start

**Option 2: Command Line**
```bash
cd c:\Users\altha\Desktop\mobile_app\stoneart_catalog
flutter run
```

### What I Fixed
1. **Removed google_fonts package** - Was causing build errors
2. **Updated theme to use Material Design fonts** - Maintains the gold color scheme
3. **Cleaned up dependencies** - All packages are now compatible
4. **Updated documentation** - Added clear instructions

### System Requirements
- Flutter 3.0+ (you have 3.41.4 ✓)
- Windows 10/11 or macOS or Linux
- 500MB free disk space

### Available Commands

```bash
# Run the app
flutter run

# Clean rebuild (if you have issues)
flutter clean
flutter pub get
flutter run

# Run on specific device
flutter run -d windows    # Windows desktop
flutter run -d chrome     # Web browser
flutter run -d edge       # Microsoft Edge

# Check for issues
flutter doctor
```

### Project Structure
```
lib/
├── main.dart           # App entry point
├── screens/            # App screens
├── providers/          # State management
├── models/             # Data models
├── theme/              # App theme & colors
└── widgets/            # Reusable components
```

### Features
✨ Stone gallery with categories
❤️ Save favorite stones
➕ Add new stones
📱 Light/Dark mode
📄 Export to PDF
🎨 Gold theme design

### Troubleshooting

**If app won't start:**
```bash
flutter clean
flutter pub get
flutter run
```

**If you get "No devices found":**
```bash
flutter devices
```
Make sure you have:
- Windows desktop enabled, OR
- Chrome installed, OR
- An Android emulator running

**For other issues:**
```bash
flutter doctor -v
```

---

## نسخة عربية 🇸🇦

### ✅ حالة المشروع
المشروع الآن **مجهز وجاهز للتشغيل بالكامل**!

### البدء السريع (الطريقة الأسهل)

**للمستخدمين على Windows:**
- انقر مرتين على ملف `run.bat` في مجلد المشروع
- التطبيق سيشتغل تلقائياً

**أو من سطر الأوامر:**
```bash
cd c:\Users\altha\Desktop\mobile_app\stoneart_catalog
flutter run
```

### ما الذي تم إصلاحه؟
1. ✅ حذف مكتبة google_fonts - كانت تسبب أخطاء
2. ✅ استخدام خطوط Material Design - تحافظ على تصميم الذهب
3. ✅ تنظيف الحزم - كل شيء متوافق الآن
4. ✅ تحديث التعليمات - تعليمات واضحة

### متطلبات النظام
- Flutter 3.0+ (لديك 3.41.4 ✓)
- Windows 10/11 أو macOS أو Linux
- 500 MB مساحة حرة

### الأوامر المفيدة

```bash
# تشغيل التطبيق
flutter run

# إعادة بناء من الصفر (إذا كان هناك مشكلة)
flutter clean
flutter pub get
flutter run

# التشغيل على جهاز معين
flutter run -d windows    # Windows desktop
flutter run -d chrome     # متصفح الويب
flutter run -d edge       # Microsoft Edge

# التحقق من المشاكل
flutter doctor
```

### مميزات التطبيق
✨ معرض الحجر مع الفئات
❤️ حفظ أحجارك المفضلة
➕ إضافة أحجار جديدة
📱 وضع ليلي ونهاري
📄 تصدير إلى PDF
🎨 تصميم فاخر بألوان الذهب

### حل المشاكل

**إذا لم يشتغل التطبيق:**
```bash
flutter clean
flutter pub get
flutter run
```

**إذا لم تظهر أجهزة:**
```bash
flutter devices
```
تأكد من:
- تفعيل سطح المكتب Windows، أو
- تثبيت Chrome، أو
- تشغيل محاكي Android

---

## 📝 Notes / ملاحظات

✅ **No logic changes** - المنطق الأساسي للتطبيق لم يتغير
✅ **Same features** - جميع الميزات موجودة
✅ **Easy to run** - سهل التشغيل بأمر واحد
✅ **Production ready** - جاهز للاستخدام

---

## Support / الدعم

If you encounter any issues, run:
```bash
flutter doctor -v
```

في حالة وجود أي مشكلة، قم بتشغيل الأمر السابق

**Happy coding! 🎉 برمجة سعيدة!**
