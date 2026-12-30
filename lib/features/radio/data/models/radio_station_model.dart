import 'package:equatable/equatable.dart';

enum RadioCategory {
  all,
  recitations,
  quranRadio,
  tafseer,
  azkarAndRuqyah,
  seerahAndHadith,
  translations,
}

extension RadioCategoryX on RadioCategory {
  String get arabicLabel => switch (this) {
    RadioCategory.all => 'الكل',
    RadioCategory.recitations => 'تلاوات القُرّاء',
    RadioCategory.quranRadio => 'إذاعات متنوعة',
    RadioCategory.tafseer => 'تفسير وفقه',
    RadioCategory.azkarAndRuqyah => 'أذكار ورقية',
    RadioCategory.seerahAndHadith => 'سيرة وحديث',
    RadioCategory.translations => 'ترجمات',
  };
}

class RadioStationModel extends Equatable {
  const RadioStationModel({
    required this.name,
    required this.url,
    required this.category,
  });

  factory RadioStationModel.fromJson(Map<String, dynamic> json) {
    final rawName = (json['name'] ?? '').toString();
    final cleanedName = cleanStationName(rawName);
    return RadioStationModel(
      name: cleanedName,
      url: (json['url'] ?? '').toString().trim(),
      category: classifyStation(cleanedName),
    );
  }

  final String name;
  final String url;
  final RadioCategory category;

  static String cleanStationName(String raw) {
    return raw
        .replaceAll(RegExp(r'[\*]+'), '')
        .replaceAll(RegExp(r'[-—–]{2,}'), '')
        .replaceAll(RegExp(r'^[-—–\s]+|[-—–\s]+$'), '')
        .trim();
  }

  /// Classifies an Arabic mp3quran station name into recitations vs thematic
  /// radio categories.
  static RadioCategory classifyStation(String name) {
    if (name.contains('ترجمة') ||
        name.contains('باللغة') ||
        name.contains('الأوردية') ||
        name.contains('الإنجليزية') ||
        name.contains('الفرنسية')) {
      return RadioCategory.translations;
    }

    if (name.contains('تفسير') ||
        name.contains('الفقه') ||
        name.contains('الفقهية') ||
        name.contains('فتاوى') ||
        name.contains('فتوى') ||
        name.contains('غريب القرآن')) {
      return RadioCategory.tafseer;
    }

    if (name.contains('أذكار') ||
        name.contains('الرقية') ||
        name.contains('رقية') ||
        name.contains('السكينة') ||
        name.contains('تكبيرات') ||
        name.contains('دعاء') ||
        name.contains('رمضان')) {
      return RadioCategory.azkarAndRuqyah;
    }

    if (name.contains('السيرة') ||
        name.contains('الصحابة') ||
        name.contains('الأنبياء') ||
        name.contains('البخاري') ||
        name.contains('مسلم') ||
        name.contains('رياض الصالحين') ||
        name.contains('الشمائل') ||
        name.contains('الحديث')) {
      return RadioCategory.seerahAndHadith;
    }

    if (name.contains('إذاعة القرآن الكريم') ||
        name.contains('تراتيل') ||
        name.contains('تلاوات خاشعة') ||
        name.contains('سورة البقرة') ||
        name.contains('سورة الملك') ||
        name.contains('المصحف المجود') ||
        name.contains('إذاعة عامة')) {
      return RadioCategory.quranRadio;
    }

    return RadioCategory.recitations;
  }

  @override
  List<Object?> get props => [name, url, category];
}
