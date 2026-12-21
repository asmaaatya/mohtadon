import 'package:equatable/equatable.dart';

class HadithBookInfo extends Equatable {
  const HadithBookInfo({
    required this.slug,
    required this.arabicName,
    required this.author,
  });

  final String slug;
  final String arabicName;
  final String author;

  @override
  List<Object?> get props => [slug, arabicName, author];
}

class SurahMetaInfo extends Equatable {
  const SurahMetaInfo({
    required this.number,
    required this.paddedId,
    required this.name,
    required this.revelationType,
  });

  final int number;
  final String paddedId;
  final String name;
  final String revelationType;

  @override
  List<Object?> get props => [number, paddedId, name, revelationType];
}

class AppConstants {
  AppConstants._();

  static const int totalQuranPages = 604;

  static const double kaabaLatitude = 21.4224779;
  static const double kaabaLongitude = 39.8251832;

  static const double defaultLatitude = 21.4225;
  static const double defaultLongitude = 39.8262;

  static const String hadithApiKey =
      r'$2y$10$4WAF2lNQo6TMv4T5Rb8lOP090ZHE8Bol4I1acy1nc8IdyXChTOB6';

  static const String makkahLiveUrl =
      'https://www.youtube.com/live/PEmRPDJ9I8M?si=OqlRxj90ogOxD59R';
  static const String madinahLiveUrl =
      'https://www.youtube.com/live/EB0Y1ztWnic?si=U-1uZH0FBjzjr_JN';
  static const String appShareText =
      'أنصحك بتجربة تطبيق مهتدون الإسلامي الشامل للقرآن الكريم ومواقيت الصلاة والأذكار والأحاديث:\nhttps://play.google.com/store/apps/details?id=com.mohtdon.mohtdon';

  static const String prefLatitude = 'latitude';
  static const String prefLongitude = 'longitude';
  static const String prefSavedQuranPages = 'saved_quran_pages_v2';
  static const String prefLastQuranPage = 'last_quran_page';
  static const String prefQuranFontSize = 'quran_font_size';
  static const String prefSebhaCount = 'sebha_count';
  static const String prefSebhaTotalCount = 'sebha_total_count';
  static const String prefAzanEnabled = 'azan_notifications_enabled';

  static const List<HadithBookInfo> hadithBooks = [
    HadithBookInfo(
      slug: 'sahih-bukhari',
      arabicName: 'صحيح البخاري',
      author: 'الإمام محمد بن إسماعيل البخاري',
    ),
    HadithBookInfo(
      slug: 'sahih-muslim',
      arabicName: 'صحيح مسلم',
      author: 'الإمام مسلم بن الحجاج النيسابوري',
    ),
    HadithBookInfo(
      slug: 'al-tirmidhi',
      arabicName: 'سنن الترمذي',
      author: 'الإمام أبو عيسى محمد الترمذي',
    ),
    HadithBookInfo(
      slug: 'abu-dawood',
      arabicName: 'سنن أبي داود',
      author: 'الإمام سليمان بن الأشعث السجستاني',
    ),
    HadithBookInfo(
      slug: 'ibn-e-majah',
      arabicName: 'سنن ابن ماجه',
      author: 'الإمام محمد بن يزيد القزويني',
    ),
    HadithBookInfo(
      slug: 'sunan-nasai',
      arabicName: 'سنن النسائي',
      author: 'الإمام أحمد بن شعيب النسائي',
    ),
    HadithBookInfo(
      slug: 'mishkat',
      arabicName: 'مشكاة المصابيح',
      author: 'الإمام محمد بن عبد الله الخطيب التبريزي',
    ),
    HadithBookInfo(
      slug: 'musnad-ahmad',
      arabicName: 'مسند أحمد',
      author: 'الإمام أحمد بن حنبل الشيباني',
    ),
    HadithBookInfo(
      slug: 'al-silsila-sahiha',
      arabicName: 'السلسلة الصحيحة',
      author: 'الشيخ محمد ناصر الدين الألباني',
    ),
  ];

  /// Strips timezone suffixes such as `"04:23 (EET)"` -> `"04:23"`.
  static String cleanPrayerTime(String raw) {
    final trimmed = raw.trim();
    final spaceIndex = trimmed.indexOf(' ');
    if (spaceIndex != -1) {
      return trimmed.substring(0, spaceIndex);
    }
    return trimmed;
  }

  /// Parses `"HH:mm"` (or `"HH:mm (TZ)"`) into a [DateTime] on [baseDate].
  static DateTime? parsePrayerTime(String raw, DateTime baseDate) {
    final cleaned = cleanPrayerTime(raw);
    final parts = cleaned.split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return DateTime(baseDate.year, baseDate.month, baseDate.day, hour, minute);
  }

  static final Map<int, SurahMetaInfo> surahMetaMap = {
    for (final s in _allSurahs) s.number: s,
  };

  static const List<SurahMetaInfo> _allSurahs = [
    SurahMetaInfo(
      number: 1,
      paddedId: '001',
      name: 'الفاتحة',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 2,
      paddedId: '002',
      name: 'البقرة',
      revelationType: 'مدنية',
    ),
    SurahMetaInfo(
      number: 3,
      paddedId: '003',
      name: 'آل عمران',
      revelationType: 'مدنية',
    ),
    SurahMetaInfo(
      number: 4,
      paddedId: '004',
      name: 'النساء',
      revelationType: 'مدنية',
    ),
    SurahMetaInfo(
      number: 5,
      paddedId: '005',
      name: 'المائدة',
      revelationType: 'مدنية',
    ),
    SurahMetaInfo(
      number: 6,
      paddedId: '006',
      name: 'الأنعام',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 7,
      paddedId: '007',
      name: 'الأعراف',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 8,
      paddedId: '008',
      name: 'الأنفال',
      revelationType: 'مدنية',
    ),
    SurahMetaInfo(
      number: 9,
      paddedId: '009',
      name: 'التوبة',
      revelationType: 'مدنية',
    ),
    SurahMetaInfo(
      number: 10,
      paddedId: '010',
      name: 'يونس',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 11,
      paddedId: '011',
      name: 'هود',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 12,
      paddedId: '012',
      name: 'يوسف',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 13,
      paddedId: '013',
      name: 'الرعد',
      revelationType: 'مدنية',
    ),
    SurahMetaInfo(
      number: 14,
      paddedId: '014',
      name: 'إبراهيم',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 15,
      paddedId: '015',
      name: 'الحجر',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 16,
      paddedId: '016',
      name: 'النحل',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 17,
      paddedId: '017',
      name: 'الإسراء',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 18,
      paddedId: '018',
      name: 'الكهف',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 19,
      paddedId: '019',
      name: 'مريم',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 20,
      paddedId: '020',
      name: 'طه',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 21,
      paddedId: '021',
      name: 'الأنبياء',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 22,
      paddedId: '022',
      name: 'الحج',
      revelationType: 'مدنية',
    ),
    SurahMetaInfo(
      number: 23,
      paddedId: '023',
      name: 'المؤمنون',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 24,
      paddedId: '024',
      name: 'النور',
      revelationType: 'مدنية',
    ),
    SurahMetaInfo(
      number: 25,
      paddedId: '025',
      name: 'الفرقان',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 26,
      paddedId: '026',
      name: 'الشعراء',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 27,
      paddedId: '027',
      name: 'النمل',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 28,
      paddedId: '028',
      name: 'القصص',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 29,
      paddedId: '029',
      name: 'العنكبوت',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 30,
      paddedId: '030',
      name: 'الروم',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 31,
      paddedId: '031',
      name: 'لقمان',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 32,
      paddedId: '032',
      name: 'السجدة',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 33,
      paddedId: '033',
      name: 'الأحزاب',
      revelationType: 'مدنية',
    ),
    SurahMetaInfo(
      number: 34,
      paddedId: '034',
      name: 'سبأ',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 35,
      paddedId: '035',
      name: 'فاطر',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 36,
      paddedId: '036',
      name: 'يس',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 37,
      paddedId: '037',
      name: 'الصافات',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 38,
      paddedId: '038',
      name: 'ص',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 39,
      paddedId: '039',
      name: 'الزمر',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 40,
      paddedId: '040',
      name: 'غافر',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 41,
      paddedId: '041',
      name: 'فصلت',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 42,
      paddedId: '042',
      name: 'الشورى',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 43,
      paddedId: '043',
      name: 'الزخرف',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 44,
      paddedId: '044',
      name: 'الدخان',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 45,
      paddedId: '045',
      name: 'الجاثية',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 46,
      paddedId: '046',
      name: 'الأحقاف',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 47,
      paddedId: '047',
      name: 'محمد',
      revelationType: 'مدنية',
    ),
    SurahMetaInfo(
      number: 48,
      paddedId: '048',
      name: 'الفتح',
      revelationType: 'مدنية',
    ),
    SurahMetaInfo(
      number: 49,
      paddedId: '049',
      name: 'الحجرات',
      revelationType: 'مدنية',
    ),
    SurahMetaInfo(
      number: 50,
      paddedId: '050',
      name: 'ق',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 51,
      paddedId: '051',
      name: 'الذاريات',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 52,
      paddedId: '052',
      name: 'الطور',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 53,
      paddedId: '053',
      name: 'النجم',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 54,
      paddedId: '054',
      name: 'القمر',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 55,
      paddedId: '055',
      name: 'الرحمن',
      revelationType: 'مدنية',
    ),
    SurahMetaInfo(
      number: 56,
      paddedId: '056',
      name: 'الواقعة',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 57,
      paddedId: '057',
      name: 'الحديد',
      revelationType: 'مدنية',
    ),
    SurahMetaInfo(
      number: 58,
      paddedId: '058',
      name: 'المجادلة',
      revelationType: 'مدنية',
    ),
    SurahMetaInfo(
      number: 59,
      paddedId: '059',
      name: 'الحشر',
      revelationType: 'مدنية',
    ),
    SurahMetaInfo(
      number: 60,
      paddedId: '060',
      name: 'الممتحنة',
      revelationType: 'مدنية',
    ),
    SurahMetaInfo(
      number: 61,
      paddedId: '061',
      name: 'الصف',
      revelationType: 'مدنية',
    ),
    SurahMetaInfo(
      number: 62,
      paddedId: '062',
      name: 'الجمعة',
      revelationType: 'مدنية',
    ),
    SurahMetaInfo(
      number: 63,
      paddedId: '063',
      name: 'المنافقون',
      revelationType: 'مدنية',
    ),
    SurahMetaInfo(
      number: 64,
      paddedId: '064',
      name: 'التغابن',
      revelationType: 'مدنية',
    ),
    SurahMetaInfo(
      number: 65,
      paddedId: '065',
      name: 'الطلاق',
      revelationType: 'مدنية',
    ),
    SurahMetaInfo(
      number: 66,
      paddedId: '066',
      name: 'التحريم',
      revelationType: 'مدنية',
    ),
    SurahMetaInfo(
      number: 67,
      paddedId: '067',
      name: 'الملك',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 68,
      paddedId: '068',
      name: 'القلم',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 69,
      paddedId: '069',
      name: 'الحاقة',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 70,
      paddedId: '070',
      name: 'المعارج',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 71,
      paddedId: '071',
      name: 'نوح',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 72,
      paddedId: '072',
      name: 'الجن',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 73,
      paddedId: '073',
      name: 'المزمل',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 74,
      paddedId: '074',
      name: 'المدثر',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 75,
      paddedId: '075',
      name: 'القيامة',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 76,
      paddedId: '076',
      name: 'الإنسان',
      revelationType: 'مدنية',
    ),
    SurahMetaInfo(
      number: 77,
      paddedId: '077',
      name: 'المرسلات',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 78,
      paddedId: '078',
      name: 'النبأ',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 79,
      paddedId: '079',
      name: 'النازعات',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 80,
      paddedId: '080',
      name: 'عبس',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 81,
      paddedId: '081',
      name: 'التكوير',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 82,
      paddedId: '082',
      name: 'الانفطار',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 83,
      paddedId: '083',
      name: 'المطففين',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 84,
      paddedId: '084',
      name: 'الانشقاق',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 85,
      paddedId: '085',
      name: 'البروج',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 86,
      paddedId: '086',
      name: 'الطارق',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 87,
      paddedId: '087',
      name: 'الأعلى',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 88,
      paddedId: '088',
      name: 'الغاشية',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 89,
      paddedId: '089',
      name: 'الفجر',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 90,
      paddedId: '090',
      name: 'البلد',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 91,
      paddedId: '091',
      name: 'الشمس',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 92,
      paddedId: '092',
      name: 'الليل',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 93,
      paddedId: '093',
      name: 'الضحى',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 94,
      paddedId: '094',
      name: 'الشرح',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 95,
      paddedId: '095',
      name: 'التين',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 96,
      paddedId: '096',
      name: 'العلق',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 97,
      paddedId: '097',
      name: 'القدر',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 98,
      paddedId: '098',
      name: 'البينة',
      revelationType: 'مدنية',
    ),
    SurahMetaInfo(
      number: 99,
      paddedId: '099',
      name: 'الزلزلة',
      revelationType: 'مدنية',
    ),
    SurahMetaInfo(
      number: 100,
      paddedId: '100',
      name: 'العاديات',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 101,
      paddedId: '101',
      name: 'القارعة',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 102,
      paddedId: '102',
      name: 'التكاثر',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 103,
      paddedId: '103',
      name: 'العصر',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 104,
      paddedId: '104',
      name: 'الهمزة',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 105,
      paddedId: '105',
      name: 'الفيل',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 106,
      paddedId: '106',
      name: 'قريش',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 107,
      paddedId: '107',
      name: 'الماعون',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 108,
      paddedId: '108',
      name: 'الكوثر',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 109,
      paddedId: '109',
      name: 'الكافرون',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 110,
      paddedId: '110',
      name: 'النصر',
      revelationType: 'مدنية',
    ),
    SurahMetaInfo(
      number: 111,
      paddedId: '111',
      name: 'المسد',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 112,
      paddedId: '112',
      name: 'الإخلاص',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 113,
      paddedId: '113',
      name: 'الفلق',
      revelationType: 'مكية',
    ),
    SurahMetaInfo(
      number: 114,
      paddedId: '114',
      name: 'الناس',
      revelationType: 'مكية',
    ),
  ];
}
