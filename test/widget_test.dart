import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mohtadon/core/bloc/theme_bloc.dart';
import 'package:mohtadon/core/constants/app_constants.dart';
import 'package:mohtadon/core/services/audio_player_service.dart';
import 'package:mohtadon/core/services/ayah_notes_service.dart';
import 'package:mohtadon/core/services/azan_notification_service.dart';
import 'package:mohtadon/core/services/daily_habits_service.dart';
import 'package:mohtadon/core/services/fasting_service.dart';
import 'package:mohtadon/core/services/khatma_service.dart';
import 'package:mohtadon/core/services/kids_corner_service.dart';
import 'package:mohtadon/core/services/location_service.dart';
import 'package:mohtadon/core/services/offline_audio_service.dart';
import 'package:mohtadon/core/services/prayer_extras_service.dart';
import 'package:mohtadon/core/services/prayer_settings_service.dart';
import 'package:mohtadon/core/services/prayer_timings_cache.dart';
import 'package:mohtadon/core/services/seasonal_tools_service.dart';
import 'package:mohtadon/core/widgets/app_shimmer.dart';
import 'package:mohtadon/features/azkar/data/models/azkar_models.dart';
import 'package:mohtadon/features/azkar/data/services/azkar_audio_service.dart';
import 'package:mohtadon/features/azkar/presentation/bloc/azkar_bloc.dart';
import 'package:mohtadon/features/azkar/presentation/widgets/azkar_zekr_text.dart';
import 'package:mohtadon/features/home/domain/use_cases/get_day_prayer_times_use_case.dart';
import 'package:mohtadon/features/kids_corner/data/kids_content_data.dart';
import 'package:mohtadon/features/kids_corner/presentation/widgets/kids_celebration_widget.dart';
import 'package:mohtadon/features/prayer_tracker/presentation/bloc/prayer_tracker_bloc.dart';
import 'package:mohtadon/features/quran/data/models/khatma_plan_model.dart';
import 'package:mohtadon/features/quran/data/models/quran_models.dart';
import 'package:mohtadon/features/radio/data/models/radio_station_model.dart';
import 'package:mohtadon/features/radio/presentation/bloc/radio_bloc.dart';
import 'package:mohtadon/features/reciters/data/models/reciter_models.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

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

  group('Khatma & Daily Wird Tracker', () {
    test('KhatmaPlanModel computes progress, Juz, and JSON round-trip', () {
      const model = KhatmaPlanModel(
        isActive: true,
        dailyPagesTarget: 20,
        startPage: 1,
        currentPage: 41,
        completedPagesCount: 40,
        todayDateKey: '2026-12-21',
        todayPagesRead: [31, 32, 33, 34, 35],
        streakDays: 3,
      );

      expect(model.pagesPerPrayer, 4);
      expect(model.currentJuz, 3);
      expect(model.todayReadCount, 5);
      expect(model.todayRemainingPages, 15);
      expect(model.isTodayWirdCompleted, isFalse);
      expect(KhatmaPlanModel.fromJson(model.toJson()), model);
    });

    test(
      'KhatmaService tracks daily Wird completion, streak, and Khatma finish',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        SharedPreferences.setMockInitialValues({});

        final service = KhatmaService();
        await service.init();
        await service.startNewPlan(
          dailyPagesTarget: 2,
          startPage: 603,
          reminderEnabled: false,
        );

        final first = await service.markPageRead(603);
        expect(first.justCompletedTodayWird, isFalse);
        expect(first.justCompletedKhatma, isFalse);
        expect(service.plan.value.currentPage, 604);
        expect(service.plan.value.todayReadCount, 1);

        final second = await service.markPageRead(604);
        expect(second.justCompletedTodayWird, isTrue);
        expect(second.justCompletedKhatma, isTrue);
        expect(service.plan.value.streakDays, 1);
        expect(service.plan.value.completedKhatmasCount, 1);
        expect(service.plan.value.isKhatmaCompleted, isTrue);
      },
    );

    test(
      'supports simultaneous Tilawah (pages), Hifz (ayat), and Murajaah (rub) plans',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        SharedPreferences.setMockInitialValues({});

        final service = KhatmaService();
        await service.init();

        await service.startNewPlan(
          type: KhatmaType.tilawah,
          unit: KhatmaUnit.pages,
          dailyPagesTarget: 20,
        );
        await service.startNewPlan(
          type: KhatmaType.hifz,
          unit: KhatmaUnit.ayat,
          dailyPagesTarget: 5,
        );
        await service.startNewPlan(
          type: KhatmaType.murajaah,
          unit: KhatmaUnit.rub,
          dailyPagesTarget: 4,
        );

        expect(service.activePlans.length, 3);
        expect(service.planFor(KhatmaType.hifz).maxTotalUnits, 6236);
        expect(service.planFor(KhatmaType.murajaah).maxTotalUnits, 240);

        final hifzRes = await service.advanceByUnits(
          type: KhatmaType.hifz,
          count: 5,
        );
        expect(hifzRes.justCompletedTodayWird, isTrue);
        expect(service.planFor(KhatmaType.hifz).todayReadCount, 5);
        expect(service.planFor(KhatmaType.hifz).currentPosition, 6);

        await service.advanceByUnits(type: KhatmaType.murajaah, count: 2);
        expect(service.planFor(KhatmaType.murajaah).todayReadCount, 2);
        expect(service.planFor(KhatmaType.murajaah).todayRemainingPages, 2);
      },
    );
  });

  group('DailyHabitsService (Smart Today Hub)', () {
    test('currentSlot maps morning, evening, and sleep windows accurately', () {
      expect(
        DailyHabitsService.currentSlot(DateTime(2026, 12, 21, 7, 30)),
        AzkarSlot.morning,
      );
      expect(
        DailyHabitsService.currentSlot(DateTime(2026, 12, 21, 16, 45)),
        AzkarSlot.evening,
      );
      expect(
        DailyHabitsService.currentSlot(DateTime(2026, 12, 21, 22, 15)),
        AzkarSlot.sleep,
      );
      expect(
        DailyHabitsService.currentSlot(DateTime(2026, 12, 21, 1, 30)),
        AzkarSlot.sleep,
      );
    });

    test('persists Azkar slot completion and feedback mode', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});

      final habits = DailyHabitsService();
      await habits.init();
      expect(habits.state.value.morningDone, isFalse);

      await habits.updateAzkarSlotProgress(
        slot: AzkarSlot.morning,
        progress: 1.0,
        isDone: true,
      );
      expect(habits.state.value.morningDone, isTrue);
      expect(habits.state.value.completedAzkarSlotsCount, 1);

      await habits.setFeedbackMode(TapFeedbackMode.both);
      expect(habits.state.value.feedbackMode, TapFeedbackMode.both);
    });
  });

  group('Phase 2: AyahNotesService & OfflineAudio', () {
    test('AyahNotesService saves, retrieves, and deletes Ayah notes', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});

      final service = AyahNotesService();
      await service.init();
      expect(service.hasNote(1, 1), isFalse);

      await service.saveNote(
        sura: 1,
        aya: 1,
        soraNameAr: 'الفاتحة',
        page: 1,
        ayaText: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
        noteText: 'الاستعانة بالله في كل أمر',
      );
      expect(service.hasNote(1, 1), isTrue);
      expect(service.getNote(1, 1)?.note, 'الاستعانة بالله في كل أمر');

      await service.deleteNote(1, 1);
      expect(service.hasNote(1, 1), isFalse);
    });

    test('OfflineAudioService trackKey and AudioTrack.isOffline work', () {
      expect(OfflineAudioService.trackKey(12, '001'), '12_001');
      const online = AudioTrack(
        title: 'سورة الفاتحة',
        subtitle: 'قارئ',
        url: 'https://example.com/001.mp3',
      );
      const offline = AudioTrack(
        title: 'سورة الفاتحة',
        subtitle: 'قارئ',
        url: 'https://example.com/001.mp3',
        localPath: '/data/offline_quran/12_001.mp3',
      );
      expect(online.isOffline, isFalse);
      expect(offline.isOffline, isTrue);
    });
  });

  group('Phase 3: PrayerSettingsService & Travel Mode', () {
    test(
      'PrayerSettingsService persists per-prayer modes and work preset',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        SharedPreferences.setMockInitialValues({});

        final service = PrayerSettingsService();
        await service.init();
        expect(service.state.value.modeFor('dhuhr'), PrayerAlertMode.fullAzan);

        await service.applyPresetWorkMode();
        expect(service.state.value.modeFor('fajr'), PrayerAlertMode.preAlert);
        expect(service.state.value.modeFor('dhuhr'), PrayerAlertMode.silent);
        expect(service.state.value.modeFor('asr'), PrayerAlertMode.silent);

        await service.setPrayerMode('isha', PrayerAlertMode.off);
        expect(service.state.value.modeFor('isha'), PrayerAlertMode.off);
      },
    );

    test('LocationService.distanceKm detects city-level travel accurately', () {
      // Cairo to Alexandria is ~180 km (> 20 km threshold)
      final dist = LocationService.distanceKm(
        30.0444,
        31.2357,
        31.2001,
        29.9187,
      );
      expect(dist, greaterThan(150));
      expect(dist, lessThan(220));
    });
  });

  group('Phase 3: PrayerSettingsService & Travel Mode', () {
    test(
      'PrayerSettingsService persists per-prayer modes and work preset',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        SharedPreferences.setMockInitialValues({});

        final service = PrayerSettingsService();
        await service.init();
        expect(service.state.value.modeFor('dhuhr'), PrayerAlertMode.fullAzan);

        await service.applyPresetWorkMode();
        expect(service.state.value.modeFor('fajr'), PrayerAlertMode.preAlert);
        expect(service.state.value.modeFor('dhuhr'), PrayerAlertMode.silent);
        expect(service.state.value.modeFor('asr'), PrayerAlertMode.silent);

        await service.setPrayerMode('isha', PrayerAlertMode.off);
        expect(service.state.value.modeFor('isha'), PrayerAlertMode.off);
      },
    );

    test('LocationService.distanceKm detects city-level travel accurately', () {
      // Cairo to Alexandria is ~180 km (> 20 km threshold)
      final dist = LocationService.distanceKm(
        30.0444,
        31.2357,
        31.2001,
        29.9187,
      );
      expect(dist, greaterThan(150));
      expect(dist, lessThan(220));
    });
  });

  group('Phase 4: SeasonalToolsService', () {
    test(
      'persists opt-in seasonal toggles and computes Ramadan countdown',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        SharedPreferences.setMockInitialValues({});

        final service = SeasonalToolsService();
        await service.init();
        expect(service.state.value.ramadanModeEnabled, isFalse);

        await service.setRamadanModeEnabled(true);
        await service.setMondayThursdayEnabled(true);
        await service.setWhiteDaysEnabled(true);

        expect(service.state.value.ramadanModeEnabled, isTrue);
        expect(service.state.value.mondayThursdayEnabled, isTrue);
        expect(service.state.value.whiteDaysEnabled, isTrue);

        final days = SeasonalToolsService.daysUntilRamadan(
          DateTime(2026, 12, 21),
        );
        expect(days, greaterThanOrEqualTo(0));
        expect(days, lessThanOrEqualTo(355));
      },
    );
  });

  group('Phase 4: SeasonalToolsService', () {
    test(
      'persists opt-in seasonal toggles and computes Ramadan countdown',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        SharedPreferences.setMockInitialValues({});

        final service = SeasonalToolsService();
        await service.init();
        expect(service.state.value.ramadanModeEnabled, isFalse);

        await service.setRamadanModeEnabled(true);
        await service.setMondayThursdayEnabled(true);
        await service.setWhiteDaysEnabled(true);

        expect(service.state.value.ramadanModeEnabled, isTrue);
        expect(service.state.value.mondayThursdayEnabled, isTrue);
        expect(service.state.value.whiteDaysEnabled, isTrue);

        final days = SeasonalToolsService.daysUntilRamadan(
          DateTime(2026, 12, 21),
        );
        expect(days, greaterThanOrEqualTo(0));
        expect(days, lessThanOrEqualTo(355));
      },
    );
  });

  group('Kids Corner', () {
    test(
      'KidsCornerService awards stars, tracks highlights, and unlocks days',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        SharedPreferences.setMockInitialValues({});

        final kids = KidsCornerService();
        await kids.init();
        expect(kids.state.value.isEnabled, isFalse);

        await kids.setEnabled(true);
        await kids.setChildName('عمر');
        await kids.completeZekr(
          zekrId: 'before_sleep',
          situationTitle: 'قبل النوم',
        );
        await kids.toggleSmallStep(
          stepId: 'step_help',
          parentHighlightText: 'ساعد في البيت بروح جميلة',
        );
        await kids.completeStory(
          storyId: 'mercy_cat',
          storyTitle: 'رحمة بالقطة الصغيرة',
        );
        await kids.rewardGameWin(gameName: 'رتّب خطوات الوضوء');

        expect(kids.state.value.isEnabled, isTrue);
        expect(kids.state.value.childName, 'عمر');
        expect(kids.state.value.stars, 6); // 1 zekr + 1 step + 2 story + 2 game
        expect(kids.state.value.activeDaysCount, 1);
        expect(kids.state.value.weeklyHighlights.length, 4);
        expect(KidsContentData.situationalAzkar.length, 6);
        expect(KidsContentData.stories.length, 5);
        expect(KidsContentData.wuduSteps.length, 6);
      },
    );
  });

  group('Kids Corner', () {
    test(
      'KidsCornerService awards stars, tracks highlights, and unlocks days',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        SharedPreferences.setMockInitialValues({});

        final kids = KidsCornerService();
        await kids.init();
        expect(kids.state.value.isEnabled, isFalse);

        await kids.setEnabled(true);
        await kids.setChildName('عمر');
        await kids.completeZekr(
          zekrId: 'before_sleep',
          situationTitle: 'قبل النوم',
        );
        await kids.toggleSmallStep(
          stepId: 'step_help',
          parentHighlightText: 'ساعد في البيت بروح جميلة',
        );
        await kids.completeStory(
          storyId: 'mercy_cat',
          storyTitle: 'رحمة بالقطة الصغيرة',
        );
        await kids.rewardGameWin(gameName: 'رتّب خطوات الوضوء');

        expect(kids.state.value.isEnabled, isTrue);
        expect(kids.state.value.childName, 'عمر');
        expect(kids.state.value.stars, 6); // 1 zekr + 1 step + 2 story + 2 game
        expect(kids.state.value.activeDaysCount, 1);
        expect(kids.state.value.weeklyHighlights.length, 4);
        expect(KidsContentData.situationalAzkar.length, 6);
        expect(KidsContentData.stories.length, 5);
        expect(KidsContentData.wuduSteps.length, 6);
      },
    );
  });

  group('PrayerTracker Time Gate', () {
    test('allows marking only after prayer time arrives', () {
      final now = DateTime(2026, 12, 22, 10, 0); // 10:00 AM
      final today = DateTime(2026, 12, 22);
      final yesterday = DateTime(2026, 12, 21);
      final tomorrow = DateTime(2026, 12, 23);

      // Fajr at 05:15 already passed -> allowed
      expect(
        PrayerTrackerBloc.canMarkPrayer(
          selectedDate: today,
          rawPrayerTime: '05:15 (EET)',
          now: now,
        ),
        isTrue,
      );
      // Dhuhr at 12:05 has not arrived yet -> blocked
      expect(
        PrayerTrackerBloc.canMarkPrayer(
          selectedDate: today,
          rawPrayerTime: '12:05 (EET)',
          now: now,
        ),
        isFalse,
      );
      // Yesterday -> allowed, Tomorrow -> blocked
      expect(
        PrayerTrackerBloc.canMarkPrayer(
          selectedDate: yesterday,
          rawPrayerTime: '20:00',
          now: now,
        ),
        isTrue,
      );
      expect(
        PrayerTrackerBloc.canMarkPrayer(
          selectedDate: tomorrow,
          rawPrayerTime: '05:00',
          now: now,
        ),
        isFalse,
      );
    });

    test(
      'PrayerTrackerBloc starts in shimmer loading state and loads cached timings on first open',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        await initializeDateFormatting('ar');
        SharedPreferences.setMockInitialValues({});
        PrayerTimingsCache.clearMemory();

        const sampleTimings = GetDayPrayerTimesResponse(
          fajr: '05:15',
          dhuhr: '12:05',
          asr: '15:10',
          maghrib: '17:30',
          isha: '18:55',
        );
        final today = DateTime.now();
        await LocationService.saveCoordinates(30.0444, 31.2357);
        await PrayerTimingsCache.save(
          date: today,
          latitude: 30.0444,
          longitude: 31.2357,
          timings: sampleTimings,
        );

        final bloc = PrayerTrackerBloc();
        expect(bloc.state.isLoading, isTrue);

        final completer = Completer<void>();
        bloc.add(PrayerTrackerTabVisible(completer: completer));
        await completer.future;

        expect(bloc.state.isLoading, isFalse);
        expect(bloc.state.errorMessage, isNull);
        expect(bloc.state.prayers.length, 5);
        expect(bloc.state.prayers.first.key, 'fajr');
        await bloc.close();
      },
    );

    testWidgets('AppShimmer renders placeholder skeleton smoothly', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppShimmer(child: ShimmerBox(width: 120, height: 24)),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(AppShimmer), findsOneWidget);
      expect(find.byType(ShimmerBox), findsOneWidget);
    });

    test(
      'Kids Corner celebration dotLottie assets load as valid JSON',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        for (final style in KidsCelebrationStyle.values) {
          final widget = KidsCelebrationLottie(style: style);
          expect(widget.assetPath.startsWith('assets/'), isFalse);
          final raw = await rootBundle.loadString(widget.fullAssetPath);
          final decoded = jsonDecode(raw) as Map<String, dynamic>;
          expect(decoded['layers'], isA<List<dynamic>>());
          expect((decoded['layers'] as List<dynamic>).isNotEmpty, isTrue);
          expect((decoded['op'] as num), greaterThan(decoded['ip'] as num));
        }
      },
    );

    test(
      'Azkary curated groups load with audio catalog and Quran detection',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        for (final group in AzkarAudioGroup.values) {
          final cat = await AzkarCategoryModel.loadCuratedGroup(group);
          expect(cat.items, isNotEmpty);
          expect(cat.items.any((e) => e.audioUrl != null), isTrue);
        }
        final morning = await AzkarCategoryModel.loadCuratedGroup(
          AzkarAudioGroup.morning,
        );
        expect(morning.items.first.isQuran, isTrue);
      },
    );

    testWidgets('AzkarZekrText renders Quranic verse seals smoothly', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AzkarZekrText(
              text:
                  'بِسْمِ اللهِ الرَّحْمَنِ الرَّحِيمِ قُلْ هُوَ ٱللَّهُ أَحَدٌ، ٱللَّهُ ٱلصَّمَدُ، لَمْ يَلِدْ وَلَمْ يُولَدْ، وَلَمْ يَكُن لَّهُۥ كُفُوًا أَحَدٌۢ.',
              fontSize: 22,
              isQuran: true,
            ),
          ),
        ),
      );
      expect(find.byType(AzkarZekrText), findsOneWidget);
    });
  });

  group('PrayerExtrasService (Nawafil & Qada)', () {
    test(
      'tracks 12-rakaat Rawatib, Qiyam/Witr, and Qada plan with undo',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        SharedPreferences.setMockInitialValues({});

        final service = PrayerExtrasService();
        await service.init();

        final today = DateTime(2026, 12, 28);
        final todayKey = PrayerExtrasService.dateKeyOf(today);

        for (final def in PrayerExtrasService.rawatibDefinitions) {
          await service.toggleNafl(date: today, naflKey: def.key);
        }
        expect(service.state.value.rawatibRakaatForDate(todayKey), 12);

        await service.setQiyamRakaat(date: today, rakaat: 8);
        await service.setWitrRakaat(date: today, rakaat: 1);
        expect(service.state.value.qiyamRakaatForDate(todayKey), 8);
        expect(service.state.value.witrRakaatForDate(todayKey), 1);

        // Qada duration calculator: 3 missed days -> 15 prayers (3 per Fard)
        await service.addMissedDays(3);
        expect(service.state.value.totalQadaRemaining, 15);
        expect(service.state.value.estimatedQadaDaysRemaining, 3);

        // Mark 1 Fajr made up + 1 full day made up
        await service.markQadaPrayed('fajr');
        expect(service.state.value.qadaRemaining['fajr'], 2);
        expect(service.state.value.qadaCompletedTotal, 1);

        final fullDayCount = await service.markFullDayQada();
        expect(fullDayCount, 5);
        expect(service.state.value.totalQadaRemaining, 9);
        expect(service.state.value.qadaCompletedTotal, 6);

        // Undo full day action
        final undone = await service.undoLastQadaAction();
        expect(undone, isTrue);
        expect(service.state.value.totalQadaRemaining, 14);
        expect(service.state.value.qadaCompletedTotal, 1);
      },
    );
  });

  group('PrayerExtrasService (Nawafil & Qada)', () {
    test(
      'tracks 12-rakaat Rawatib, Qiyam/Witr, and Qada plan with undo',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        SharedPreferences.setMockInitialValues({});

        final service = PrayerExtrasService();
        await service.init();

        final today = DateTime(2026, 12, 28);
        final todayKey = PrayerExtrasService.dateKeyOf(today);

        for (final def in PrayerExtrasService.rawatibDefinitions) {
          await service.toggleNafl(date: today, naflKey: def.key);
        }
        expect(service.state.value.rawatibRakaatForDate(todayKey), 12);

        await service.setQiyamRakaat(date: today, rakaat: 8);
        await service.setWitrRakaat(date: today, rakaat: 1);
        expect(service.state.value.qiyamRakaatForDate(todayKey), 8);
        expect(service.state.value.witrRakaatForDate(todayKey), 1);

        // Qada duration calculator: 3 missed days -> 15 prayers (3 per Fard)
        await service.addMissedDays(3);
        expect(service.state.value.totalQadaRemaining, 15);
        expect(service.state.value.estimatedQadaDaysRemaining, 3);

        // Mark 1 Fajr made up + 1 full day made up
        await service.markQadaPrayed('fajr');
        expect(service.state.value.qadaRemaining['fajr'], 2);
        expect(service.state.value.qadaCompletedTotal, 1);

        final fullDayCount = await service.markFullDayQada();
        expect(fullDayCount, 5);
        expect(service.state.value.totalQadaRemaining, 9);
        expect(service.state.value.qadaCompletedTotal, 6);

        // Undo full day action
        final undone = await service.undoLastQadaAction();
        expect(undone, isTrue);
        expect(service.state.value.totalQadaRemaining, 14);
        expect(service.state.value.qadaCompletedTotal, 1);
      },
    );
  });

  group('FastingService', () {
    test(
      'tracks daily fasting, Qada makeup with undo, and upcoming Sunnah days',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        SharedPreferences.setMockInitialValues({});

        final fasting = FastingService();
        await fasting.init();

        await fasting.setQadaDays(7);
        expect(fasting.state.value.qadaRemaining, 7);

        final day = DateTime(2026, 12, 28);
        await fasting.toggleFastingForDate(date: day, type: FastingType.qada);
        expect(fasting.state.value.isFastingDate(day), isTrue);
        expect(fasting.state.value.qadaRemaining, 6);
        expect(fasting.state.value.qadaCompletedTotal, 1);
        expect(fasting.state.value.fastedCountInMonth(day), 1);

        // Untoggling restores Qada count cleanly
        await fasting.toggleFastingForDate(date: day, type: FastingType.qada);
        expect(fasting.state.value.isFastingDate(day), isFalse);
        expect(fasting.state.value.qadaRemaining, 7);
        expect(fasting.state.value.qadaCompletedTotal, 0);

        // 1-tap Qada completion + Undo
        await fasting.markOneQadaDayDone();
        expect(fasting.state.value.qadaRemaining, 6);
        await fasting.undoLastAction();
        expect(fasting.state.value.qadaRemaining, 7);

        final upcoming = FastingService.upcomingSunnahDays(day, count: 5);
        expect(upcoming.length, 5);
      },
    );
  });

  group('FastingService', () {
    test(
      'tracks daily fasting, Qada makeup with undo, and upcoming Sunnah days',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        SharedPreferences.setMockInitialValues({});

        final fasting = FastingService();
        await fasting.init();

        await fasting.setQadaDays(7);
        expect(fasting.state.value.qadaRemaining, 7);

        final day = DateTime(2026, 12, 28);
        await fasting.toggleFastingForDate(date: day, type: FastingType.qada);
        expect(fasting.state.value.isFastingDate(day), isTrue);
        expect(fasting.state.value.qadaRemaining, 6);
        expect(fasting.state.value.qadaCompletedTotal, 1);
        expect(fasting.state.value.fastedCountInMonth(day), 1);

        // Untoggling restores Qada count cleanly
        await fasting.toggleFastingForDate(date: day, type: FastingType.qada);
        expect(fasting.state.value.isFastingDate(day), isFalse);
        expect(fasting.state.value.qadaRemaining, 7);
        expect(fasting.state.value.qadaCompletedTotal, 0);

        // 1-tap Qada completion + Undo
        await fasting.markOneQadaDayDone();
        expect(fasting.state.value.qadaRemaining, 6);
        await fasting.undoLastAction();
        expect(fasting.state.value.qadaRemaining, 7);

        final upcoming = FastingService.upcomingSunnahDays(day, count: 5);
        expect(upcoming.length, 5);
      },
    );
  });

  group('Kids Corner Prayer & Quran Tracking', () {
    test(
      'tracks kids 5 daily prayers and short surah Quran reading with stars',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        SharedPreferences.setMockInitialValues({});

        final kids = KidsCornerService();
        await kids.init();

        for (final p in KidsContentData.kidsPrayers) {
          final marked = await kids.toggleKidsPrayer(
            prayerKey: p.key,
            prayerArabicName: p.name,
          );
          expect(marked, isTrue);
        }
        // 4 prayers * 1 star + 5th prayer bonus 2 stars = 6 stars
        expect(kids.state.value.todayCompletedPrayers.length, 5);
        expect(kids.state.value.stars, 6);

        await kids.completeKidsSurah(
          surahId: 'surah_112',
          surahTitle: 'سورة الإخلاص',
          ayatCount: 4,
        );
        await kids.logQuickQuranReading(ayatCount: 5, label: '5 آيات');
        expect(kids.state.value.completedKidsSurahs, contains('surah_112'));
        expect(kids.state.value.todayQuranAyatCount, 9);
        expect(kids.state.value.totalQuranSessions, 2);
        expect(kids.state.value.stars, 9); // 6 + 2 + 1
        expect(KidsContentData.kidsShortSurahs.length, 10);
      },
    );
  });

  group('Azan Timezone & Radio Categories', () {
    test('configureLocalTimezone resolves local UTC offset accurately', () {
      AzanNotificationService.configureLocalTimezone(const Duration(hours: 2));
      expect(tz.local.currentTimeZone.offset, const Duration(hours: 2));

      AzanNotificationService.configureLocalTimezone(const Duration(hours: 3));
      expect(tz.local.currentTimeZone.offset, const Duration(hours: 3));
    });

    test(
      'RadioStationModel classifies recitations and thematic stations cleanly',
      () {
        expect(
          RadioStationModel.cleanStationName('***قصص الأنبياء***'),
          'قصص الأنبياء',
        );
        expect(
          RadioStationModel.classifyStation('عبدالباسط عبدالصمد'),
          RadioCategory.recitations,
        );
        expect(
          RadioStationModel.classifyStation('إذاعة القرآن الكريم - السعودية'),
          RadioCategory.quranRadio,
        );
        expect(
          RadioStationModel.classifyStation('المختصر في تفسير القرآن الكريم'),
          RadioCategory.tafseer,
        );
        expect(
          RadioStationModel.classifyStation('أذكار الصباح'),
          RadioCategory.azkarAndRuqyah,
        );
        expect(
          RadioStationModel.classifyStation('قصص الأنبياء'),
          RadioCategory.seerahAndHadith,
        );
        expect(
          RadioStationModel.classifyStation(
            'ترجمة معاني القرآن باللغة الإنجليزية',
          ),
          RadioCategory.translations,
        );
      },
    );
  });

  group('BLoC Architecture Verification', () {
    test('ThemeBloc toggles and sets dark mode via events', () async {
      final bloc = ThemeBloc(initialIsDark: false);
      expect(bloc.state.isDark, isFalse);

      bloc.add(const ThemeToggled());
      await expectLater(bloc.stream, emits(const ThemeState(isDark: true)));

      bloc.add(const ThemeModeSet(isDark: false));
      await expectLater(bloc.stream, emits(const ThemeState(isDark: false)));
      await bloc.close();
    });

    test('AzkarBloc loads categories and filters via search events', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final bloc = AzkarBloc()..add(const AzkarLoaded());

      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<AzkarState>(
            (s) => !s.isLoading && s.allCategories.isNotEmpty,
          ),
        ),
      );

      final totalCount = bloc.state.allCategories.length;
      bloc.add(const AzkarSearched('الصباح'));
      await expectLater(
        bloc.stream,
        emits(
          predicate<AzkarState>(
            (s) =>
                s.searchQuery == 'الصباح' &&
                s.filteredCategories.length < totalCount,
          ),
        ),
      );
      await bloc.close();
    });

    test(
      'RadioBloc updates selected category and search query via events',
      () async {
        final bloc = RadioBloc()
          ..add(const RadioCategorySelected(RadioCategory.recitations));

        await expectLater(
          bloc.stream,
          emits(
            predicate<RadioState>(
              (s) => s.selectedCategory == RadioCategory.recitations,
            ),
          ),
        );

        bloc.add(const RadioStationsSearched('القاهرة'));
        await expectLater(
          bloc.stream,
          emits(predicate<RadioState>((s) => s.searchQuery == 'القاهرة')),
        );
        await bloc.close();
      },
    );
  });
}
