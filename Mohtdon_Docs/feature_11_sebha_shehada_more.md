# فيتشر: السبحة والشهادة والمزيد (Sebha, Shehada & More)

## 1. السبحة (Rosary / Sebha)

### الوصف
عداد تسبيح بسيط مع زر إعادة ضبط.

### الشاشة: RosaryFragment
- **عنوان الصفحة:** "السبحه"
- **عداد (counterTv):** يعرض العدد الحالي (يبدأ من 0)
- **عند الضغط على العداد:** يزيد 1
- **زر إعادة ضبط (resetBtn):** يرجّع العداد لـ 0
- لا يوجد بحث في هذه الشاشة

### المنطق
```dart
int counter = 0;

void onCounterTap() {
  counter++;
  // تحديث النص
}

void onResetTap() {
  counter = 0;
  // تحديث النص لـ "0"
}
```

### الـ Endpoints
**لا يوجد - منطق محلي فقط**

---

## 2. الشهادة (Shehada)

### الوصف
عرض نص الشهادتين.

### الشاشة: ShehadaFragment
- **عنوان الصفحة:** "الشهاده"
- تعرض نص الشهادتين (ثابت في الـ Layout XML)
- لا يوجد بحث
- لا يوجد منطق خاص - عرض ثابت فقط

### الـ Endpoints
**لا يوجد - نص ثابت في الـ Layout**

---

## 3. التقويم الهجري (Hijri Calendar)

### الوصف
عرض التقويم الهجري.

### الشاشة: HijriCalenderFragment
- كانت تستخدم مكتبة `MaterialHijriCalendarView` (معلّقة حالياً)
- ملاحظة: الميزة غير مكتملة في المشروع الأصلي

### ملاحظة للـ Flutter
- يمكن استخدام package مثل `hijri_calendar` أو `hijri`
- يعرض التاريخ الهجري الحالي مع إمكانية التنقل بين الأشهر

### الـ Endpoints
**لا يوجد**

---

## 4. العداد (Counter)

### الوصف
شاشة عداد بسيطة.

### الشاشة: CounterFragment
- شاشة بسيطة جداً (inflate فقط)
- ملاحظة: الميزة غير مكتملة - فقط الـ Layout موجود

### الـ Endpoints
**لا يوجد**

---

## 5. أقرب المساجد (Nearest Mosques)

### الوصف
عرض أقرب المساجد.

### الشاشة: NearbestMosquesFragment
- شاشة بسيطة (Template فقط)
- ملاحظة: الميزة غير مكتملة في المشروع الأصلي

### ملاحظة للـ Flutter
- يمكن استخدام Google Maps API أو Places API
- يحتاج `google_maps_flutter` package
- البحث بـ `nearby mosques` حول الموقع الحالي

### الـ Endpoints
**لا يوجد في المشروع الحالي**

---

## 6. شاشة المزيد (More)

### الوصف
شاشة تعرض قائمة بالميزات الإضافية.

### الشاشة: MoreFragment
- تعرض 7 عناصر في RecyclerView:

| الفهرس | الاسم | الأيقونة | التنقل |
|---|---|---|---|
| 0 | القبله | `qibla_blue_icon` | → QiblaFragment |
| 1 | أسماء الله الحسنى | `names_of_allah` | → NamesOfAllahFragment |
| 2 | السبحه | `sebha_icon` | → RosaryFragment |
| 3 | الشهاده | `shehada_icon` | → ShehadaFragment |
| 4 | مشاركه بالأجر | `qibla_blue_icon` | مشاركة رابط التطبيق |
| 5 | مكه لايف | `qibla_blue_icon` | فتح بث مكة المباشر |
| 6 | المدينه لايف | `qibla_blue_icon` | فتح بث المدينة المباشر |

**Model:**
```dart
class MoreItemModel {
  String title;
  int iconResId;   // drawable resource ID
}
```

**UiState:**
```dart
class MoreListUiState {
  List<MoreItemModel> moreList = [];
}
```

---

## تدفق التنقل العام
```
Bottom Navigation (More)
└── MoreFragment
    ├── → QiblaFragment
    ├── → NamesOfAllahFragment → NameOfAllahMeaningFragment
    ├── → RosaryFragment
    ├── → ShehadaFragment
    └── → HijriCalenderFragment
```
