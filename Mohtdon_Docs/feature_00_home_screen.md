# فيتشر: الصفحة الرئيسية (Home Screen)

## الوصف
الشاشة الرئيسية للتطبيق - تعرض الصلاة القادمة مع العد التنازلي، دعاء اليوم، آية اليوم، وأزرار التنقل لباقي الميزات.

---

## الشاشة

### HomeFragment (الصفحة الرئيسية)
- **التاريخ الحالي** بالعربي (يوم، شهر، سنة)
- **الصلاة القادمة:**
  - اسم الصلاة القادمة
  - وقت الصلاة القادمة (بتنسيق `hh:mm a`)
  - الوقت المتبقي حتى الصلاة القادمة
  - نسبة التقدم (progress)
  - سؤال "هل صليت [الصلاة السابقة]؟"
- **محتوى اليوم:**
  - دعاء اليوم (عشوائي)
  - آية اليوم (عشوائية)
- **شبكة التنقل** (5 عناصر):
  | الفهرس | الوجهة |
  |---|---|
  | 0 | الأذكار |
  | 1 | الأدعية |
  | 2 | الحديث |
  | 3 | التفسير |
  | 4 | المزيد |
- **زر متابعة الصلوات** → ينقل لـ TrackerFragment

---

## الـ UiState

```dart
class HomeUiState {
  DayPrayerTimes? dayPrayerTimes;
  bool isLoading = false;
  bool error = false;
  String nextSalahName = "";                            // اسم الصلاة القادمة
  String nextSalahTime = "";                            // وقت الصلاة القادمة
  String currentTimeAndNextSalahTimeDifference = "";    // الوقت المتبقي
  String doYouPrayTheLastSalah = "";                    // هل صليت الصلاة السابقة
  String thePercentageBetweenCurrentTimeAndNextSalahTime = ""; // نسبة التقدم
  String currentDate = "";                              // التاريخ بالعربي
  String randomAya = "";                                // آية اليوم
  String randomDuaa = "";                               // دعاء اليوم
}
```

---

## منطق الصلاة القادمة

### خوارزمية تحديد الصلاة القادمة
```dart
void getNextSalahNameAndTime() {
  DayPrayerTimes prayers = uiState.dayPrayerTimes;
  DateTime currentTime = DateTime.now();

  if (currentTime.isBefore(prayers.fajr)) {
    // الصلاة القادمة = الفجر
    // هل صليت العشاء؟
  } else if (currentTime.isBefore(prayers.dhuhr)) {
    // الصلاة القادمة = الظهر
    // هل صليت الفجر؟
  } else if (currentTime.isBefore(prayers.asr)) {
    // الصلاة القادمة = العصر
    // هل صليت الظهر؟
  } else if (currentTime.isBefore(prayers.maghrib)) {
    // الصلاة القادمة = المغرب
    // هل صليت العصر؟
  } else if (currentTime.isBefore(prayers.isha)) {
    // الصلاة القادمة = العشاء
    // هل صليت المغرب؟
  } else {
    // بعد العشاء → جلب فجر اليوم التالي
    // الصلاة القادمة = فجر الغد
    // هل صليت العشاء؟
  }
}
```

### حساب الوقت المتبقي
```dart
Duration difference = nextSalahTime.difference(currentTime);
String remaining = "${difference.inHours}:${difference.inMinutes % 60}";
```

---

## مصادر البيانات

### 1. مواقيت الصلاة (API)
- يستخدم `GetDayPrayerTimesUseCase`
- يجلب مواقيت اليوم الحالي عند فتح الشاشة
- إذا كانت كل الصلوات قد مرت → يجلب فجر اليوم التالي

```
GET http://api.aladhan.com/v1/timings/{date}?latitude={lat}&longitude={lng}
```

### 2. دعاء اليوم (JSON محلي)
- **المسار:** `assets/duaa/duaa.json`
- **الهيكل:**
```json
{
  "data": [
    { "text": "نص الدعاء..." },
    { "text": "نص دعاء آخر..." }
  ]
}
```
- يختار رقم عشوائي من 0 إلى 49
- يستخرج `text` من العنصر المقابل

### 3. آية اليوم (JSON محلي)
- **المسار:** `assets/quran/ayat.json`
- **الهيكل:**
```json
{
  "data": [
    { "text": "نص الآية..." },
    { "text": "نص آية أخرى..." }
  ]
}
```
- يختار رقم عشوائي من 0 إلى 49
- يستخرج `text` من العنصر المقابل

---

## محتوى اليوم (Today Things)

```dart
class HomeTodayThingsRvItem {
  String title;    // "دعاء اليوم" أو "ايه اليوم"
  String content;  // النص
}
```

يتم عرض عنصرين:
1. `HomeTodayThingsRvItem("دعاء اليوم", randomDuaa)`
2. `HomeTodayThingsRvItem("ايه اليوم", randomAya)`

---

## الـ Endpoints المستخدمة

| الـ Endpoint | الاستخدام |
|---|---|
| `GET /v1/timings/{date}?latitude&longitude` | جلب مواقيت الصلاة |

---

## تدفق التنقل
```
HomeFragment (Default في Bottom Nav)
├── → AzkarListFragment (الأذكار)
├── → DuaaListFragment (الأدعية)
├── → HadithCategoryFragment (الحديث)
├── → SurahListFragment (التفسير)
├── → MoreFragment (المزيد)
├── → TrackerFragment (متابعة الصلوات)
└── → QiblaFragment (القبلة)
```
