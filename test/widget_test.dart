import 'package:flutter_test/flutter_test.dart';
import 'package:mohtadon/core/constants/app_constants.dart';
import 'package:mohtadon/features/azkar/data/models/azkar_models.dart';
import 'package:mohtadon/features/quran/data/models/quran_models.dart';
import 'package:mohtadon/features/reciters/data/models/reciter_models.dart';

void main() {
  group('AppConstants', () {
    test('contains all 114 surahs with padded ids', () {
      expect(AppConstants.surahMetaMap.length, 114);
      expect(AppConstants.surahMetaMap[1]?.name, 'الفاتحة');
      expect(AppConstants.surahMetaMap[1]?.paddedId, '001');
      expect(AppConstants.surahMetaMap[114]?.name, 'الناس');
      expect(AppConstants.surahMetaMap[114]?.paddedId, '114');
    });

    test('contains all 9 hadith books', () {
      expect(AppConstants.hadithBooks.length, 9);
      expect(AppConstants.hadithBooks.first.slug, 'sahih-bukhari');
    });

    test('cleanPrayerTime and parsePrayerTime handle timezone suffixes', () {
      expect(AppConstants.cleanPrayerTime('04:23 (EET)'), '04:23');
      final base = DateTime(2026, 5, 1);
      final parsed = AppConstants.parsePrayerTime('15:35 (EET)', base);
      expect(parsed, DateTime(2026, 5, 1, 15, 35));
    });
  });

  group('Feature Models', () {
    test('MoshafModel constructs audio URLs and parses surah list', () {
      const moshaf = MoshafModel(
        id: 1,
        reciterName: 'مشاري العفاسي',
        name: 'حفص عن عاصم',
        server: 'https://server8.mp3quran.net/afs',
        surahList: '1,2,114',
        surahTotal: 3,
        moshafType: 11,
      );
      expect(
        moshaf.buildSurahAudioUrl('001'),
        'https://server8.mp3quran.net/afs/001.mp3',
      );
      expect(moshaf.surahs.length, 3);
      expect(moshaf.surahs.first.name, 'الفاتحة');
    });

    test('AzkarCategoryModel parses JSON correctly', () {
      final category = AzkarCategoryModel.fromJson({
        'id': 1,
        'category': 'أذكار الصباح',
        'array': [
          {'id': 1, 'text': 'سبحان الله', 'count': 3},
        ],
      });
      expect(category.category, 'أذكار الصباح');
      expect(category.items.length, 1);
      expect(category.items.first.count, 3);
    });

    test('QuranChapterModel parses revelation place and start page', () {
      final chapter = QuranChapterModel.fromJson({
        'id': 2,
        'revelation_place': 'madinah',
        'name_arabic': 'البقرة',
        'name_simple': 'Al-Baqarah',
        'verses_count': 286,
        'pages': [2, 49],
        'bismillah_pre': true,
      });
      expect(chapter.revelationPlace, 'مدنية');
      expect(chapter.startPage, 2);
      expect(chapter.endPage, 49);
    });
  });
}
