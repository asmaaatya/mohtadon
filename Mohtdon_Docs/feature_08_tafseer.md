# فيتشر: التفسير (Tafseer)

## الوصف
عرض التفسير الميسّر لكل آية في القرآن الكريم.

---

## الشاشات

### 1. SurahListFragment (قائمة السور)
- عرض 114 سورة في RecyclerView
- كل سورة تعرض:
  - رقم السورة (`id`)
  - اسم السورة (`name`)
  - مكان النزول (`type` - مكية/مدنية)
  - عدد الآيات (`array.length`)
- عند الضغط → ينقل لـ `SurahTafseerFragment` مع `position`

**Model:**
```dart
class SurahModel {
  int id;
  String name;
  String revelationPlace;  // مكية/مدنية
  int numberOfAyat;
}
```

**UiState:**
```dart
class SurahListUiState {
  List<SurahModel> surahList = [];
}
```

### 2. SurahTafseerFragment (تفسير السورة)
- تستقبل `position: Int` كـ argument
- تعرض:
  - اسم السورة في الأعلى
  - قائمة بكل آية وتفسيرها
  - كل عنصر يعرض: رقم الآية + نص الآية + نص التفسير

**Models:**
```dart
class SurahTafseerModel {
  String ayahNumber;     // رقم الآية
  String ayahTafseer;    // نص التفسير
}

class SurahTafseerRvModel {
  String ayahNumber;
  String ayahText;       // نص الآية
  String ayahTafseer;    // نص التفسير
}
```

**UiState:**
```dart
class SurahTafseerUiState {
  String surahName = "";
  List<SurahTafseerModel> surahTafseer = [];
  List<String> surahAyatText = [];
}
```

---

## مصادر البيانات: JSON محلي

### 1. Quran.json (بيانات السور)
- **المسار:** `assets/quran/Quran.json`
- **الاستخدام:** جلب قائمة السور + نصوص الآيات

**هيكل JSON:**
```json
[
  {
    "id": 1,
    "name": "الفاتحة",
    "type": "مكية",
    "array": [
      { "ar": "بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ" },
      { "ar": "الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ" },
      { "ar": "الرَّحْمَنِ الرَّحِيمِ" }
    ]
  }
]
```

### 2. ar_muyassar.json (التفسير الميسّر)
- **المسار:** `assets/tafseer/ar_muyassar.json`
- **الحجم:** ~3 MB

**هيكل JSON:**
```json
[
  {
    "sura": 1,
    "aya": "1",
    "text": "ابتدأتُ قراءتي باسم الله مستعيناً به..."
  },
  {
    "sura": 1,
    "aya": "2",
    "text": "الثناء على الله بصفاته التي كلها أوصاف كمال..."
  }
]
```

---

## منطق العمل

### جلب قائمة السور (SurahListViewModel)
```dart
// 1. قراءة Quran.json
// 2. لكل عنصر: استخراج id, name, type, array.length
// 3. إنشاء SurahModel لكل سورة
// 4. عرض القائمة
```

### جلب تفسير سورة (SurahTafseerViewModel)
```dart
// 1. جلب اسم السورة ونصوص الآيات من Quran.json
//    - يجلب العنصر في الموضع position
//    - يستخرج "name" و "array"
//    - من "array" يستخرج كل "ar" (نص الآية)

// 2. جلب التفسير من ar_muyassar.json
//    - يقرأ كل العناصر
//    - يفلتر العناصر اللي sura == (position + 1)
//    - يأخذ "aya" و "text" من كل عنصر مطابق

// 3. دمج النتائج: نص الآية + التفسير
```

> **ملاحظة مهمة:** الـ `position` يبدأ من 0 بينما `sura` في التفسير يبدأ من 1، لذا يتم المقارنة بـ `(position + 1)`

---

## الـ Endpoints
**لا يوجد endpoints - بيانات محلية فقط (Quran.json + ar_muyassar.json)**

---

## تدفق التنقل
```
HomeFragment
└── → SurahListFragment (114 سورة - قائمة التفسير)
    └── → SurahTafseerFragment(position: int)
        └── عرض اسم السورة + كل آية مع تفسيرها
```
