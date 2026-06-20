# فيتشر: القبلة (Qibla Finder)

## الوصف
بوصلة لتحديد اتجاه القبلة باستخدام مستشعرات الجهاز والموقع الجغرافي.

---

## الشاشة

### QiblaFragment (بوصلة القبلة)
- صورتين متراكبتين:
  - **الأولى (firstImage):** صورة البوصلة (تدور مع اتجاه الشمال)
  - **الثانية (secondImage):** سهم القبلة (يشير لاتجاه القبلة)
- تعمل بالسينسورات (Accelerometer + Magnetometer)
- تظهر بانيميشن دوران سلس

---

## البيانات المطلوبة

### إحداثيات الكعبة (ثابتة)
```dart
const double KAABA_LATITUDE = 21.4224779;
const double KAABA_LONGITUDE = 39.8251832;
```

### إحداثيات المستخدم
- تُجلب من SharedPreferences (تم تخزينها في HomeActivity)
```dart
double latitude = sharedPreferences.getString("latitude");
double longitude = sharedPreferences.getString("longitude");
```

---

## خوارزمية حساب اتجاه القبلة

```dart
// تحويل الإحداثيات من درجات إلى راديان
double lat1Radians = toRadians(userLatitude);
double lon1Radians = toRadians(userLongitude);
double lat2Radians = toRadians(21.4224779);  // الكعبة
double lon2Radians = toRadians(39.8251832);  // الكعبة

double deltaLon = lon2Radians - lon1Radians;

// حساب الزاوية باستخدام atan2
double angle = atan2(
    sin(deltaLon) * cos(lat2Radians),
    cos(lat1Radians) * sin(lat2Radians) - sin(lat1Radians) * cos(lat2Radians) * cos(deltaLon)
);

double angleDegrees = toDegrees(angle);
```

---

## البوصلة (Compass)

### Compass Class
- يستخدم `SensorManager` لجلب بيانات:
  - `TYPE_ACCELEROMETER` (مقياس التسارع)
  - `TYPE_MAGNETIC_FIELD` (المجال المغناطيسي)
- يحسب الـ `azimuth` (الاتجاه بالنسبة للشمال)
- يبلّغ المستمع بالقيمة الجديدة عبر `CompassListener`

```dart
abstract class CompassListener {
  void onNewAzimuth(double azimuth);
}
```

### أنيميشن الدوران
```dart
// دوران البوصلة (عكس الـ azimuth)
RotateAnimation(
  from: -currentAzimuth,
  to: -azimuth,
  pivotX: 0.5,  // المركز
  pivotY: 0.5,
  duration: 500, // مللي ثانية
);

// دوران سهم القبلة
RotateAnimation(
  from: -currentAzimuth + qiblaAngle,
  to: -azimuth,
  pivotX: 0.5,
  pivotY: 0.5,
  duration: 500,
);
```

---

## الـ Lifecycle
```dart
onStart()  → compass.start()   // بدء الاستماع للسينسورات
onResume() → compass.start()
onPause()  → compass.stop()    // إيقاف الاستماع
onStop()   → compass.stop()
```

---

## ملاحظات مهمة للـ Flutter
- في Flutter استخدم package مثل `flutter_compass` أو `sensors_plus`
- أو `flutter_qiblah` كـ package جاهز
- الأنيميشن يمكن استخدام `AnimatedRotation` أو `Transform.rotate`
- يحتاج صلاحية الموقع مسبقاً

---

## الـ Endpoints
**لا يوجد endpoints - يعتمد على السينسورات + الموقع المخزّن محلياً**

---

## تدفق التنقل
```
HomeFragment أو MoreFragment
└── → QiblaFragment (بوصلة القبلة)
```
