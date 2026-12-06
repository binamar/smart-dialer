# Smart Dialer (Flutter)

تطبيق اتصال وجهات اتصال مكتوب بـ Flutter (Dart) لأندرويد.

مميزات إضافية: ملاحظات خاصة وتصنيفات لكل جهة، مفضلة، بحث في الملاحظات، إزالة الجهات المكررة،
مراسلة واتساب/تيليجرام بدون حفظ الرقم، إخفاء أرقام من السجل، إحصائيات المكالمات، وتذكيرات بالاتصال.

## البناء
GitHub Actions → "Build Android APK" يبني ملف APK تلقائياً عند كل دفع، ويمكن تنزيله من Artifacts.

محلياً:
```
cd mobile_app
flutter create . --org com.mosbah --project-name smart_dialer --platforms=android
flutter pub get
flutter build apk --release
```
