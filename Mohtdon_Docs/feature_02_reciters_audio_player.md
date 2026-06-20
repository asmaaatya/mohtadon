# فيتشر: القرّاء ومشغّل الصوت (Reciters & Audio Player)

## الوصف
عرض قائمة القرّاء مع سور كل قارئ وتشغيل التلاوات عبر مشغّل صوتي متكامل.

---

## الشاشات

### 1. RecitersFragment (قائمة القرّاء)
- عرض جميع القرّاء من API
- كل قارئ يعرض: اسمه + أنواع المصاحف (مصحف معلم، مرتل، إلخ)
- القائمة قابلة للتوسيع (Expandable) لعرض المصاحف
- بحث في القرّاء بالاسم
- شريط أدوات فيه: عنوان الصفحة + زر بحث + زر رجوع + زر إغلاق البحث

**UiState:**
```dart
class ReciterUiState {
  List<ReciterEntity> reciters = [];
  bool isLoading = false;
  bool isDataExist = false;
  bool isError = false;
  String errorMessage = "";
  String searchText = "";
  bool isTabSearchVisible = false;
  bool isTabTitleVisible = true;
}
```

**UiEffects:**
```dart
enum ReciterUiEffect {
  back,
}
```

### 2. SurahsFragment (سور القارئ)
- تستقبل `MoshafEntity` كـ argument
- تعرض قائمة سور المصحف المحدد
- كل سورة تعرض: رقم السورة، اسم السورة، نوع السورة (مكية/مدنية)
- عند الضغط على سورة → ينقل لمشغّل الصوت

**UiState:**
```dart
class SurahUiState {
  List<SuraEntity?> surahList = [];
  String reciterInfo = "";
  MoshafEntity? moshaf;
}
```

### 3. AudioItemControllerFragment (مشغّل الصوت)
- مشغّل صوتي كامل يشمل:
  - عرض اسم القارئ ونوع المصحف
  - عرض اسم السورة الحالية
  - أزرار: Play/Pause, Next, Previous, Shuffle, Repeat
  - Seek Forward / Seek Back
  - شريط التقدم (Progress Bar)
  - الوقت الحالي / المدة الكلية
  - إشعار التشغيل (Media Notification)

---

## الـ Endpoint

### جلب جميع القرّاء
```
GET https://www.mp3quran.net/api/v3/reciters
```

**Response Model:**
```dart
class RecitersNetworkResponse {
  List<Reciter> reciters;
}

class Reciter {
  int id;
  String letter;       // حرف البداية
  String name;         // اسم القارئ
  List<Moshaf> moshaf; // قائمة المصاحف
}

class Moshaf {
  int id;
  int moshafType;      // نوع المصحف
  String name;         // اسم المصحف (مرتل، معلم، إلخ)
  String server;       // رابط السيرفر (base URL للملفات الصوتية)
  String surahList;    // أرقام السور مفصولة بفاصلة "1,2,3,..."
  int surahTotal;      // عدد السور الكلي
}
```

**Domain Model (ReciterEntity):**
```dart
class ReciterEntity {
  int id;
  String name;
  List<MoshafEntity> moshafEntity;
  bool isExpandable;    // هل القارئ متوسع في القائمة
}

class MoshafEntity {
  String reciterName;
  int id;
  int moshafType;
  String moshafName;
  String server;        // base URL للملفات الصوتية
  String surahList;     // "1,2,3,4,..."
  int surahTotal;
}

class SuraEntity {
  String id;            // "001", "002", ...
  String name;          // اسم السورة بالعربي
  String revelationType; // مكية/مدنية
}
```

---

## بناء رابط الصوت (Audio URL Construction)

رابط ملف صوت السورة يتكون من:
```
{moshaf.server}/{surahId}.mp3
```

**مثال:**
```
https://server11.mp3quran.net/a_jaber/001.mp3
```

- `server`: يأتي من بيانات المصحف `moshaf.server`
- `surahId`: رقم السورة بـ 3 أرقام (001, 002, ..., 114)
- السور المتاحة: تأتي من `moshaf.surahList` مفصولة بفاصلة

---

## ماب السور (Surah Map)
يتم تحويل أرقام السور القادمة من `surahList` إلى بيانات السورة باستخدام خريطة ثابتة تحتوي على 114 سورة:
```dart
Map<String, SuraEntity> suraMap = {
  "1": SuraEntity("001", "الفاتحة", "مكية"),
  "2": SuraEntity("002", "البقرة", "مدنية"),
  // ... حتى
  "114": SuraEntity("114", "الناس", "مكية"),
};
```

---

## مشغّل الصوت (Audio Player)

### AudioItem Model
```dart
class AudioItem {
  String reciterAndHisMoshaf;  // اسم القارئ ونوع المصحف
  String surah;                 // اسم السورة
  String image;                 // صورة (URL)
  String source;                // رابط الملف الصوتي
}
```

### Player Events
```dart
enum PlayerEvents {
  pausePlay,
  goToSpecificItem(int index),
  next,
  previous,
  shuffle,
  repeat,
  addPlaylist(List<AudioItem> audios),
  seekForward,
  seekBack,
  addNewAudioItem(AudioItem audio),
}
```

### Player States
```dart
class AudioPlayerState {
  AudioItem currentSong;
  double currentMediaPosition;    // 0.0 - 1.0
  bool isPlaying;
  bool isBuffering;
  bool isShuffleEnabled;
  bool isRepeatEnabled;
  int currentSongDurationMs;      // المدة الكلية بالمللي ثانية
  int currentSongProgressMs;      // التقدم الحالي بالمللي ثانية
}
```

### وظائف المشغّل
| الوظيفة | الوصف |
|---|---|
| `pauseOrPlay()` | إيقاف/تشغيل |
| `nextItem()` | التالي |
| `previousItem()` | السابق |
| `shuffleClick()` | تفعيل/إلغاء العشوائي |
| `repeatClick()` | تفعيل/إلغاء التكرار (تكرار واحد) |
| `seekForward()` | تقديم |
| `seekBack()` | ترجيع |
| `addPlaylist(items)` | إضافة قائمة تشغيل |
| `addNewAudioItem(item)` | تشغيل عنصر جديد مباشرة |
| `goToSpecificItem(index)` | الانتقال لعنصر محدد |

---

## الـ Use Cases

| UseCase | الوصف | المدخلات | المخرجات |
|---|---|---|---|
| `GetAllReciterUseCase` | جلب جميع القرّاء | لا يوجد | `List<ReciterEntity>?` |

---

## تدفق التنقل
```
QuranOptionsFragment
└── → RecitersFragment (قائمة القرّاء)
    └── → SurahsFragment(moshaf: MoshafEntity)
        └── → AudioItemControllerFragment (المشغّل)
```
