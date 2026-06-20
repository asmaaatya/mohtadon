# فيتشر: مواقيت الصلاة ومتابعة الصلوات (Prayer Times & Tracker)

## الوصف
عرض مواقيت الصلاة اليومية والشهرية بناءً على الموقع الجغرافي، مع متابعة أداء الصلوات الخمس يومياً وإشعارات الأذان.

---

## الشاشات

### TrackerFragment (متابعة الصلوات)
- عرض التاريخ الحالي بالعربي
- تقويم أسبوعي (7 أيام) مع إمكانية التنقل
- عرض الصلوات الخمس مع:
  - اسم الصلاة
  - وقت الصلاة
  - حالة الأداء (✓ أو ✗)
  - إمكانية تفعيل/إلغاء حالة الأداء
- شريط تقدم يومي (0-5 صلوات)
- الضغط على يوم في التقويم → يعرض مواقيت ذلك اليوم

---

## الـ Endpoints

### 1. جلب مواقيت صلاة اليوم
```
GET http://api.aladhan.com/v1/timings/{date}
```
**Query Parameters:**
| المعامل | النوع | الوصف |
|---|---|---|
| `date` | String (Path) | التاريخ بتنسيق `DD-MM-YYYY` |
| `latitude` | Double | خط العرض |
| `longitude` | Double | خط الطول |

**Response Model (DayPrayerTimesDto):**
```dart
class DayPrayerTimesDto {
  int code;
  String status;
  DayPrayerTimesData data;
}

class DayPrayerTimesData {
  Timings timings;
  // + date, meta بيانات إضافية
}

class Timings {
  String Fajr;        // "04:23 (EET)"
  String Dhuhr;       // "11:58 (EET)"
  String Asr;         // "15:35 (EET)"
  String Maghrib;     // "18:43 (EET)"
  String Isha;        // "20:08 (EET)"
  String Sunrise;
  String Sunset;
  String Imsak;
  String Midnight;
  String Firstthird;
  String Lastthird;
}
```

**Domain Model (DayPrayerTimes):**
```dart
class DayPrayerTimes {
  DateTime fajr;     // LocalTime
  DateTime dhuhr;
  DateTime asr;
  DateTime maghrib;
  DateTime isha;
}
```

### 2. جلب مواقيت صلاة الشهر
```
GET http://api.aladhan.com/v1/calendar
```
**Query Parameters:**
| المعامل | النوع | الوصف | القيمة الافتراضية |
|---|---|---|---|
| `month` | Int | رقم الشهر | مطلوب |
| `year` | Int | السنة | مطلوب |
| `latitude` | Double | خط العرض | مطلوب |
| `longitude` | Double | خط الطول | مطلوب |
| `method` | Int | طريقة الحساب | `4` (أم القرى) |

**Response Model (MonthPrayerTimesDto):**
```dart
class MonthPrayerTimesDto {
  int code;
  String status;
  List<DayPrayerTimesData> data;  // قائمة بأيام الشهر
}
```

**Domain Model (MonthPrayerTimes):**
```dart
class MonthPrayerTimes {
  List<DayPrayerTimes> data;
}
```

---

## نموذج الصلاة

```dart
class Salah {
  String salahName;     // "fajr", "dhuhr", "asr", "maghrib", "isha"
  bool isPerformed;     // هل تم الأداء
  String time;          // وقت الصلاة
  bool isItToday;       // هل هذا اليوم الحالي
}
```

**UiState:**
```dart
class TrackerUiState {
  String currentDate = "";           // التاريخ بالعربي
  List<Salah> dayPrayers = [];       // الصلوات الخمس
  int todayPrayersProgress = 0;      // عدد الصلوات المؤداة (0-5)
}
```

---

## تخزين محلي (SharedPreferences)

### إحداثيات الموقع
```dart
const String LATITUDE = "latitude";
const String LONGITUDE = "longitude";
```

### حالة أداء الصلوات
```dart
const String IS_FAJR_PERFORMED = "IS_FAJR_PERFORMED";       // bool
const String IS_DHUHR_PERFORMED = "IS_DHUHR_PERFORMED";     // bool
const String IS_ASR_PERFORMED = "IS_ASR_PERFORMED";         // bool
const String IS_MAGHRIB_PERFORMED = "IS_MAGHRIB_PERFORMED"; // bool
const String IS_ISHA_PERFORMED = "IS_ISHA_PERFORMED";       // bool
```

### ثوابت أسماء الصلوات
```dart
const String FAJR = "fajr";
const String DHUHR = "dhuhr";
const String ASR = "asr";
const String MAGHRIB = "maghrib";
const String ISHA = "isha";
```

---

## الإشعارات (Azan Notifications)

### WorkManager
- **`RegisterPrayerTimesWorker`**: يسجّل مواقيت الصلاة للإشعارات
- **`AzanNotificationWorker`**: يرسل إشعار الأذان في الوقت المحدد
- **`AzanPrayersUtil`**: يتم استدعاؤه عند فتح التطبيق لتسجيل المواقيت

---

## تحديد الموقع (Location)

يتم تحديد الموقع في `HomeActivity` عند فتح التطبيق:
1. فحص صلاحية الموقع
2. فحص تفعيل GPS
3. جلب الموقع بدقة عالية (`PRIORITY_HIGH_ACCURACY`)
4. تخزين الإحداثيات في SharedPreferences
5. يطلب تحديث واحد فقط (`setMaxUpdates(1)`)

**الصلاحيات المطلوبة:**
```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
```

---

## الـ Use Cases

| UseCase | الوصف | المدخلات | المخرجات |
|---|---|---|---|
| `GetDayPrayerTimesUseCase` | مواقيت اليوم | `date, lat, lng` | `DayPrayerTimes` |
| `GetMonthPrayerTimesUseCase` | مواقيت الشهر | `month, year, lat, lng` | `MonthPrayerTimes` |

---

## التقويم الأسبوعي
- يعرض 7 أيام (من الأحد إلى السبت)
- الضغط على يوم → يعرض مواقيت ذلك اليوم
- لون مختلف لليوم الحالي
- حالة أداء الصلوات تُعرض فقط لليوم الحالي (`isItToday`)

---

## تدفق التنقل
```
Bottom Navigation (Track)
└── TrackerFragment
    └── التنقل بين أيام الأسبوع (في نفس الشاشة)
```

أو من الـ Home:
```
HomeFragment
└── → TrackerFragment
```
