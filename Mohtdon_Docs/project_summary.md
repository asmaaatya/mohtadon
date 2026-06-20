# مشروع محتدون (Mohtdon) - ملخص شامل

## نظرة عامة
تطبيق إسلامي شامل مبني بـ Android Native (Kotlin) يتبع **Clean Architecture** مع **3 Modules**:
- **app** – طبقة العرض (UI) مع Hilt DI
- **data** – طبقة البيانات (API Services, Repositories Implementation, Room DB, Mappers)
- **domain** – طبقة الـ Business Logic (Models, Repository Interfaces, Use Cases)

---

## التقنيات المستخدمة
| التقنية | الاستخدام |
|---|---|
| **Kotlin** | لغة البرمجة |
| **Hilt (Dagger)** | Dependency Injection |
| **Retrofit + Gson** | API Calls |
| **Room Database** | قاعدة بيانات محلية للقرآن |
| **ExoPlayer (Media3)** | تشغيل الصوتيات |
| **Navigation Component** | التنقل بين الشاشات |
| **StateFlow / SharedFlow** | إدارة الحالة |
| **MVVM Pattern** | هيكلية UI |
| **Data Binding** | ربط البيانات بالواجهة |
| **Fused Location Provider** | تحديد الموقع |
| **WorkManager** | إشعارات الأذان |
| **SharedPreferences** | تخزين محلي (إحداثيات، حالة الصلوات) |

---

## الـ Base URLs

| الخدمة | Base URL |
|---|---|
| **القرّاء (Reciters)** | `https://www.mp3quran.net/api/v3/` |
| **القرآن (Surah API)** | `https://api.quran.com/api/v4/` |
| **الراديو (Radio)** | `https://www.mp3quran.net/api/` |
| **مواقيت الصلاة (Prayer Times)** | `http://api.aladhan.com/` |
| **الحديث (Hadith)** | `https://www.hadithapi.com/api/` |

---

## ملفات الـ Assets المحلية (JSON)

| الملف | المحتوى | المسار |
|---|---|---|
| `azkar.json` | 132 باب من الأذكار (كل باب فيه category + array من الأذكار) | `assets/azkar/azkar.json` |
| `duaa2.json` | 132 دعاء (كل واحد فيه category + zekr) | `assets/duaa/duaa2.json` |
| `names.json` | 100 اسم من أسماء الله الحسنى (name + text/meaning) | `assets/nameOfAllah/names.json` |
| `Quran.json` | بيانات القرآن الكامل (114 سورة مع id, name, type, array of ayat) | `assets/quran/Quran.json` |
| `ar_muyassar.json` | التفسير الميسّر لكل آية (sura, aya, text) | `assets/tafseer/ar_muyassar.json` |
| `quran images` | صور صفحات المصحف (604 صفحة PNG) | `assets/quran/images/page001.png - page604.png` |
| `quran.db` | قاعدة بيانات Room للقرآن (بحث بالنص) | `assets/quran/databases/` |

---

## هيكلة الـ Navigation

### Bottom Navigation (5 تبويبات)
1. **Track** → `TrackerFragment` (متابعة الصلوات)
2. **Quran** → `QuranOptionsFragment` (خيارات القرآن)
3. **Home** → `HomeFragment` (الصفحة الرئيسية) ← **Default**
4. **FM Radio** → `FmRadioFragment` (الراديو)
5. **More** → `MoreFragment` (المزيد)

### شاشات الـ Home
من الـ Home يتم التنقل إلى:
- الأذكار (`AzkarListFragment`)
- الأدعية (`DuaaListFragment`)
- التفسير (`SurahListFragment`)
- القبلة (`QiblaFragment`)
- متابعة الصلوات (`TrackerFragment`)
- الحديث (`HadithCategoryFragment`)
- المزيد (`MoreFragment`)

### شاشات الـ More
من More يتم التنقل إلى:
- القبلة
- أسماء الله الحسنى
- الشهادة
- السبحة
- التقويم الهجري

---

## الفيتشرز (الميزات)

### 1. القرآن الكريم (Quran Reader)
- عرض صور صفحات المصحف (604 صفحة)
- ViewPager للتنقل بين الصفحات
- قائمة السور مع عدد الآيات ومكان النزول
- حفظ الصفحات المفضلة
- البحث في القرآن عبر Room DB

### 2. القرّاء (Reciters & Audio Player)
- عرض قائمة القرّاء من API
- عرض سور كل قارئ
- مشغّل صوتي كامل (ExoPlayer/Media3)
- إشعارات التشغيل (Media Notification)

### 3. راديو القرآن (Radio)
- عرض محطات الراديو الإسلامية
- تشغيل البث المباشر

### 4. مواقيت الصلاة (Prayer Times)
- عرض مواقيت اليوم
- عرض مواقيت الشهر
- إشعارات الأذان (WorkManager)
- متابعة أداء الصلوات

### 5. الأذكار (Azkar)
- 132 باب من الأذكار
- تفاصيل كل ذكر مع عدد التكرار

### 6. الأدعية (Duaa)
- 132 دعاء مع التصنيف
- عرض نص الدعاء

### 7. الحديث الشريف (Hadith)
- 9 كتب حديث
- أبواب كل كتاب
- أحاديث كل باب

### 8. التفسير (Tafseer)
- قائمة السور
- التفسير الميسّر لكل آية

### 9. القبلة (Qibla Finder)
- بوصلة القبلة بالسينسورات

### 10. أسماء الله الحسنى
- 99 اسم مع المعنى

### 11. السبحة (Rosary/Sebha)
- عداد تسبيح مع زر إعادة ضبط

### 12. الشهادة
- عرض نص الشهادتين

### 13. متابعة الصلوات (Prayer Tracker)
- تتبع أداء الصلوات الخمس يومياً
- تقويم أسبوعي
- شريط تقدم يومي

### 14. التقويم الهجري
- عرض التاريخ الهجري

### 15. المزيد (More)
- القبلة، أسماء الله الحسنى، السبحة، الشهادة
- مشاركة بالأجر، مكة لايف، المدينة لايف
