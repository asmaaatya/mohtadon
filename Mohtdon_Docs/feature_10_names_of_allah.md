# فيتشر: أسماء الله الحسنى (Names of Allah)

## الوصف
عرض أسماء الله الحسنى (99 اسم) في شبكة مع عرض معنى كل اسم.

---

## الشاشات

### 1. NamesOfAllahFragment (شبكة الأسماء)
- عرض 99 اسم في GridView (شبكة)
- كل عنصر يعرض: اسم الله
- عند الضغط → ينقل لـ `NameOfAllahMeaningFragment` مع تمرير `name`

**UiState:**
```dart
class NamesListUiState {
  List<String> namesOfAllahList = [];
}
```

### 2. NameOfAllahMeaningFragment (معنى الاسم)
- تستقبل `name: String` كـ argument
- تعرض: اسم الله + المعنى/التفسير

---

## مصدر البيانات: JSON محلي

### ملف البيانات
- **المسار:** `assets/nameOfAllah/names.json`
- **الحجم:** ~25 KB
- **عدد العناصر:** 100 (من 0 إلى 99)

### هيكل JSON
```json
[
  {
    "name": "الله",
    "text": "هو الاسم الذي تفرد به الحق سبحانه وخص به نفسه..."
  },
  {
    "name": "الرحمن",
    "text": "هو المنعم بجلائل النعم وعظائم المنن..."
  },
  {
    "name": "الرحيم",
    "text": "هو المنعم بدقائق النعم وصغائرها..."
  }
]
```

---

## منطق العمل

### جلب قائمة الأسماء (NamesOfAllahViewModel)
```dart
// 1. قراءة names.json من الـ assets
// 2. لكل عنصر (0 إلى 99): استخراج "name"
// 3. تجميع الأسماء في قائمة
// 4. عرض القائمة في GridView
```

### جلب معنى اسم (NameMeaningViewModel)
```dart
// 1. قراءة names.json
// 2. البحث عن الاسم المطابق في القائمة
// 3. إرجاع الـ "text" (المعنى)
// ملاحظة: يبحث بالمقارنة النصية (name == nameTxt)
```

---

## ملاحظات مهمة
- **لا يوجد API** - بيانات محلية فقط
- العدد 100 عنصر (يشمل اسم "الله" + 99 اسم)
- الـ GridView يستخدم `NamesGridViewAdapter`
- البحث عن المعنى يتم بمقارنة الاسم بالنص الكامل

---

## الـ Endpoints
**لا يوجد endpoints - بيانات محلية فقط**

---

## تدفق التنقل
```
MoreFragment
└── → NamesOfAllahFragment (شبكة 99 اسم)
    └── → NameOfAllahMeaningFragment(name: string)
        └── عرض الاسم + المعنى
```
