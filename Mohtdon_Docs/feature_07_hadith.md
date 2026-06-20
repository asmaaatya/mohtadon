# فيتشر: الحديث الشريف (Hadith)

## الوصف
عرض 9 كتب حديث مع أبواب كل كتاب وأحاديث كل باب.

---

## الشاشات

### 1. HadithCategoryFragment (كتب الحديث)
- عرض 9 كتب حديث في RecyclerView
- القائمة ثابتة (محلية):
  1. صحيح البخاري
  2. صحيح مسلم
  3. سنن الترمذي
  4. سنن أبي داود
  5. سنن ابن ماجه
  6. سنن النسائي
  7. مشكاة المصابيح
  8. مسند أحمد
  9. السلسلة الصحيحة

- عند الضغط → ينقل لـ `HadithBookChaptersFragment` مع `position`

**UiState:**
```dart
class HadithCategoryUiState {
  List<String> hadithCategoryList = [];
}
```

### 2. HadithBookChaptersFragment (أبواب الكتاب)
- تستقبل `position: Int` كـ argument
- تجلب أبواب الكتاب المحدد من API
- كل عنصر يعرض: اسم الباب
- عند الضغط → ينقل لـ `BookChapterHadithList` مع `chapterNumber` و `bookName`

**UiState:**
```dart
class HadithBookChaptersUiState {
  List<String> specificBookChaptersList = [];
}
```

### 3. BookChapterHadithList (أحاديث الباب)
- تستقبل `chapterNumber: Int` و `bookName: String` كـ arguments
- تجلب أحاديث الباب المحدد من API
- تعرض قائمة الأحاديث كنصوص

---

## الـ Endpoints

### 1. جلب أبواب كتاب حديث
```
GET https://www.hadithapi.com/api/{bookSlug}/chapters
```
**Parameters:**
| المعامل | النوع | الوصف |
|---|---|---|
| `bookSlug` | String (Path) | اسم الكتاب بالإنجليزي |
| `apiKey` | String (Query) | مفتاح API |

**API Key:**
```
$2y$10$4WAF2lNQo6TMv4T5Rb8lOP090ZHE8Bol4I1acy1nc8IdyXChTOB6
```

**قيم bookSlug الممكنة:**
| الفهرس | bookSlug | الاسم العربي |
|---|---|---|
| 0 | `sahih-bukhari` | صحيح البخاري |
| 1 | `sahih-muslim` | صحيح مسلم |
| 2 | `al-tirmidhi` | سنن الترمذي |
| 3 | `abu-dawood` | سنن أبي داود |
| 4 | `ibn-e-majah` | سنن ابن ماجه |
| 5 | `sunan-nasai` | سنن النسائي |
| 6 | `mishkat` | مشكاة المصابيح |
| 7 | `musnad-ahmad` | مسند أحمد |
| 8 | `al-silsila-sahiha` | السلسلة الصحيحة |

**Response Model (BookChaptersDto):**
```dart
class BookChaptersDto {
  int status;
  String message;
  List<Chapter> chapters;
}

class Chapter {
  int id;
  String chapterArabic;   // اسم الباب بالعربي
  String chapterEnglish;  // اسم الباب بالإنجليزي
  int bookSlug;
}
```

**Domain Model (HadithBookChapters):**
```dart
class HadithBookChapters {
  List<String> bookChapters;  // أسماء الأبواب
}
```

### 2. جلب أحاديث باب معين
```
GET https://www.hadithapi.com/api/hadiths
```
**Query Parameters:**
| المعامل | النوع | الوصف | القيمة الافتراضية |
|---|---|---|---|
| `apiKey` | String | مفتاح API | مطلوب |
| `book` | String | اسم الكتاب (bookSlug) | مطلوب |
| `chapter` | Int | رقم الباب | مطلوب |
| `paginate` | Int | عدد النتائج في الصفحة | `100` |

**Response Model (ChapterHadithDto):**
```dart
class ChapterHadithDto {
  int status;
  String message;
  Hadiths hadiths;
}

class Hadiths {
  int currentPage;
  List<Data> data;
  // + pagination fields
}

class Data {
  int id;
  String hadithArabic;    // نص الحديث بالعربي
  String hadithEnglish;
  String hadithUrdu;
  Chapter chapter;
  Book book;
}
```

**Domain Model (ChapterHadith):**
```dart
class ChapterHadith {
  List<String> bookChapters;  // نصوص الأحاديث
}
```

---

## ثوابت كتب الحديث
```dart
List<String> HadithBookNames = [
  "sahih-bukhari",
  "sahih-muslim", 
  "al-tirmidhi",
  "abu-dawood",
  "ibn-e-majah",
  "sunan-nasai",
  "mishkat",
  "musnad-ahmad",
  "al-silsila-sahiha"
];
```

---

## الـ Use Cases

| UseCase | الوصف | المدخلات | المخرجات |
|---|---|---|---|
| `GetSpecificHadithBookChaptersUseCase` | أبواب كتاب | `bookName: String` | `HadithBookChapters` |
| `GetSpecificBookChapterHadithUseCase` | أحاديث باب | `bookName: String, chapterNumber: Int` | `ChapterHadith` |

---

## تدفق التنقل
```
HomeFragment
└── → HadithCategoryFragment (9 كتب)
    └── → HadithBookChaptersFragment(position: int)
        │   يحوّل position → HadithBookNames[position]
        │   يستدعي API بـ bookSlug
        └── → BookChapterHadithList(chapterNumber: int, bookName: string)
            └── يعرض أحاديث الباب
```
