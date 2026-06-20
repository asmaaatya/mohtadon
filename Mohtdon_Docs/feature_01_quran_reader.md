# فيتشر: القرآن الكريم (Quran Reader)

## الوصف
عرض المصحف الكامل كصور صفحات مع إمكانية البحث والتنقل بين السور والحفظ.

---

## الشاشات

### 1. QuranOptionsFragment (خيارات القرآن)
- شاشة رئيسية فيها خيارين:
  - **قراءة القرآن** → ينقل لـ `QuranTabsFragment`
  - **القرّاء** → ينقل لـ `RecitersFragment`

### 2. QuranTabsFragment (تبويبات القرآن)
- فيها Tabs (ViewPager):
  - **قائمة السور** → `QuranListFragment`
  - **الصفحات المحفوظة** → `SavedQuranPagesFragment`
- بالضغط على سورة أو صفحة → ينقل لـ `QuranViewPagerFragment`

### 3. QuranListFragment (قائمة السور)
- تعرض 114 سورة في RecyclerView
- كل سورة تعرض: رقم السورة، اسم السورة، مكان النزول (مكية/مدنية)، عدد الآيات
- عند الضغط على سورة → ينقل لعرض صفحة القرآن المناسبة

### 4. QuranViewPagerFragment (عارض المصحف)
- ViewPager يعرض 604 صفحة
- يستقبل `startPageNum` (رقم الصفحة لبدء العرض)
- كل صفحة هي `QuranPageFragment`
- يعرض اسم السورة والجزء في الأعلى
- فيه زر بحث → ينقل لـ `QuranSearchFragment`

### 5. QuranPageFragment (صفحة القرآن)
- تعرض صورة صفحة واحدة من المصحف
- الصور في `assets/quran/images/`
- تنسيق اسم الملف:
  - صفحة 1-9: `page001.png` - `page009.png`
  - صفحة 10-99: `page010.png` - `page099.png`
  - صفحة 100-604: `page100.png` - `page604.png`

### 6. QuranSearchFragment (بحث في القرآن)
- بحث بنص الآية في قاعدة بيانات Room
- عرض نتائج البحث (اسم السورة، رقم الآية، النص)
- عند الضغط على نتيجة → ينقل لصفحة القرآن المناسبة

### 7. SavedQuranPagesFragment (الصفحات المحفوظة)
- عرض الصفحات المفضلة/المحفوظة

---

## الـ Endpoints

### 1. جلب جميع السور
```
GET https://api.quran.com/api/v4/chapters?language=en
```
**Response Model (SurahDto):**
```dart
class SurahDto {
  List<Chapter> chapters;
}

class Chapter {
  int id;
  String revelationPlace;   // "makkah" أو "madinah"
  int versesCount;
  String nameArabic;
  List<int> pages;          // أرقام الصفحات
  TranslatedName translatedName;
}
```

**Domain Model (Surah):**
```dart
class Surah {
  int id;
  String? nameArabic;
  List<int> pages;           // أرقام الصفحات (لمعرفة أول صفحة للسورة)
  String? revelationPlace;   // مكية أو مدنية
  int versesCount;
}
```

### 2. جلب آيات سورة معينة
```
GET https://api.quran.com/api/v4/surah/{surahNum}
```
- `surahNum`: رقم السورة (1-114)

**Response Model (AyahDto):**
```dart
class AyahDto {
  AyahData data;
}
```

---

## البيانات المحلية

### 1. صور المصحف
- **المسار:** `assets/quran/images/`
- **عدد الصور:** 604 صورة PNG
- **التنسيق:** `page001.png` إلى `page604.png`
- **الإجمالي:** 604 صفحة

### 2. Quran.json (بيانات السور والآيات)
- **المسار:** `assets/quran/Quran.json`
- **الهيكل:**
```json
[
  {
    "id": 1,
    "name": "الفاتحة",
    "type": "مكية",
    "array": [
      {
        "ar": "بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ"
      }
    ]
  }
]
```
- يُستخدم في شاشة التفسير لجلب نص الآيات

### 3. Room Database (قاعدة بيانات البحث)
- **الجدول:** `quran`
- **المسار:** `assets/quran/databases/`

**Entity (Aya):**
```dart
class Aya {
  int id;
  int jozz;           // رقم الجزء
  int sora;            // رقم السورة
  String soraNameEn;   // اسم السورة بالإنجليزي
  String soraNameAr;   // اسم السورة بالعربي
  int page;            // رقم الصفحة
  int lineStart;
  int lineEnd;
  int ayaNo;           // رقم الآية
  String ayaText;      // نص الآية
  String ayaTextEmlaey; // نص الآية الإملائي (للبحث)
}
```

**Queries:**
```sql
-- بحث بنص الآية
SELECT * FROM quran WHERE aya_text_emlaey LIKE '%' || :subAya || '%'

-- جلب آية بالمعرف
SELECT aya_text FROM quran WHERE id IS :ayaId

-- جلب اسم السورة بالصفحة
SELECT page as pageNumber, sora_name_ar as soraName, jozz as jozzaName 
FROM quran WHERE page = :pageNum
```

**PageData Model:**
```dart
class PageData {
  int pageNumber;
  String soraName;    // اسم السورة
  String jozzaName;   // رقم الجزء
}
```

---

## الـ Use Cases

| UseCase | الوصف | المدخلات | المخرجات |
|---|---|---|---|
| `GetAllSurahUseCase` | جلب جميع السور من API | لا يوجد | `List<Surah>` |
| `GetSurahAyahsUseCase` | جلب آيات سورة | رقم السورة | آيات السورة |
| `GetAyaByIdUseCase` | جلب آية بالمعرف | `ayaId: Int` | نص الآية `String` |

---

## الثوابت المهمة
```dart
const int TOTAL_QURAN_PAGES_NUMBER = 604;
```

---

## تدفق التنقل (Navigation Flow)
```
QuranOptionsFragment
├── → QuranTabsFragment
│   ├── QuranListFragment (قائمة السور)
│   │   └── → QuranViewPagerFragment(startPageNum)
│   │       ├── QuranPageFragment × 604
│   │       └── → QuranSearchFragment
│   │           └── → QuranViewPagerFragment(startPageNum)
│   └── SavedQuranPagesFragment (المحفوظات)
└── → RecitersFragment (القرّاء)
```
