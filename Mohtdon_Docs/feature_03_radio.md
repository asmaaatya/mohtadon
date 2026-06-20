# فيتشر: الراديو الإسلامي (Islamic Radio)

## الوصف
عرض قائمة محطات الراديو الإسلامية مع إمكانية التشغيل المباشر (Streaming).

---

## الشاشة

### FmRadioFragment (محطات الراديو)
- عرض قائمة محطات الراديو في RecyclerView
- كل محطة تعرض: اسم المحطة
- عند الضغط على محطة → تشغيل البث المباشر
- التشغيل يتم عبر نفس مشغّل الصوت (ExoPlayer) المشترك

---

## الـ Endpoint

### جلب جميع محطات الراديو
```
GET https://www.mp3quran.net/api/radio-v2/radio_ar.json
```

**Response Model:**
```dart
class RadioNetworkResponse {
  List<Radio> radios;
}

class Radio {
  String list;       // معرف القائمة
  String listUrl;    // رابط القائمة
  String name;       // اسم المحطة
  String url;        // رابط البث المباشر
}
```

**Domain Model (RadioEntity):**
```dart
class RadioEntity {
  String name;      // اسم المحطة (default: "")
  String source;    // رابط البث (default: "")
  String image;     // صورة المحطة (default: "")
}
```

---

## الـ Use Cases

| UseCase | الوصف | المدخلات | المخرجات |
|---|---|---|---|
| `GetAllRadioStation` | جلب جميع المحطات | لا يوجد | `List<RadioEntity>?` |

---

## Repository

```dart
// RadioRepository Interface
abstract class RadioRepository {
  Future<List<RadioEntity>?> getAllRadioStation();
}
```

---

## Mapper (Radio → RadioEntity)
التحويل من `Radio` (DTO) إلى `RadioEntity` (Domain):
```dart
RadioEntity mapToRadioEntity(Radio radio) {
  return RadioEntity(
    name: radio.name,
    source: radio.url,
    image: "",  // لا توجد صور في الـ API
  );
}
```

---

## التشغيل
- يستخدم نفس `AudioItem` Model مع مشغّل الصوت:
```dart
AudioItem(
  reciterAndHisMoshaf: radioEntity.name,
  surah: "",
  image: "",
  source: radioEntity.source,  // رابط البث المباشر
)
```

---

## تدفق التنقل
```
Bottom Navigation (FM Radio)
└── FmRadioFragment (قائمة المحطات)
    └── تشغيل مباشر (لا ينتقل لشاشة جديدة)
```
