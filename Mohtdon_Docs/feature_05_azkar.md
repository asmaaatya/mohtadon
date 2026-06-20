# فيتشر: الأذكار (Azkar)

## الوصف
عرض 132 باب من الأذكار مع تفاصيل كل ذكر وعدد التكرار.

---

## الشاشات

### 1. AzkarListFragment (قائمة الأذكار)
- عرض 132 باب من الأذكار في RecyclerView
- كل عنصر يعرض: اسم باب الذكر (category)
- عند الضغط → ينقل لـ `AzkarDetailsFragment` مع تمرير `position`

**UiState:**
```dart
class AzkarListUiState {
  List<String> azkarList = [];  // أسماء أبواب الأذكار
}
```

### 2. AzkarDetailsFragment (تفاصيل الأذكار)
- تستقبل `position: Int` كـ argument
- تعرض قائمة الأذكار داخل الباب المحدد
- كل ذكر يعرض:
  - نص الذكر (`text`)
  - عدد التكرار (`count`)

**Model:**
```dart
class ZekrDetailsModel {
  String text;   // نص الذكر
  int count;     // عدد التكرار
}
```

---

## مصدر البيانات: JSON محلي

### ملف البيانات
- **المسار:** `assets/azkar/azkar.json`
- **الحجم:** ~149 KB
- **عدد العناصر:** 132 باب

### هيكل JSON
```json
[
  {
    "category": "أذكار الصباح",
    "array": [
      {
        "text": "أعوذ بالله من الشيطان الرجيم...",
        "count": 1
      },
      {
        "text": "بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ...",
        "count": 3
      }
    ]
  },
  {
    "category": "أذكار المساء",
    "array": [...]
  }
]
```

---

## منطق العمل

### جلب قائمة الأذكار
```dart
// يقرأ ملف azkar.json من الـ assets
// يستخرج الـ "category" من كل عنصر (0 إلى 131)
// يعرض القائمة
```

### جلب تفاصيل ذكر معين
```dart
// يقرأ ملف azkar.json
// يجلب العنصر في الموضع (position)
// يستخرج الـ "array" منه
// لكل عنصر في الـ array يأخذ "text" و "count"
```

---

## ملاحظات مهمة
- **لا يوجد API** - البيانات كلها محلية من ملف JSON
- **عدد الأبواب ثابت:** 132 (من 0 إلى 131)
- **الملف مشترك** بين القائمة والتفاصيل (يُقرأ مرتين)
- يُستخدم helper function: `getInputStreambuffer(context)` لقراءة الملف

---

## الـ Endpoints
**لا يوجد endpoints - بيانات محلية فقط**

---

## تدفق التنقل
```
HomeFragment
└── → AzkarListFragment (132 باب)
    └── → AzkarDetailsFragment(position: int)
        └── عرض أذكار الباب المحدد مع عدد التكرار
```
