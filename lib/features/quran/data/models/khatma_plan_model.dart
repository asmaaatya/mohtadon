import 'package:equatable/equatable.dart';
import 'package:mohtadon/core/constants/app_constants.dart';

enum KhatmaType { tilawah, hifz, murajaah }

enum KhatmaUnit { pages, ayat, rub }

class KhatmaPlanModel extends Equatable {
  const KhatmaPlanModel({
    this.type = KhatmaType.tilawah,
    this.unit = KhatmaUnit.pages,
    this.isActive = false,
    this.dailyPagesTarget = 20,
    this.startPage = 1,
    this.currentPage = 1,
    this.completedPagesCount = 0,
    this.todayDateKey = '',
    this.todayPagesRead = const [],
    this.streakDays = 0,
    this.lastCompletedWirdDate = '',
    this.completedKhatmasCount = 0,
    this.startDateKey = '',
    this.reminderEnabled = false,
    this.reminderHour = 20,
    this.reminderMinute = 0,
  });

  factory KhatmaPlanModel.fromJson(Map<String, dynamic> json) {
    final rawType = (json['type'] as num?)?.toInt() ?? 0;
    final parsedType =
        KhatmaType.values[rawType.clamp(0, KhatmaType.values.length - 1)];

    final rawUnit = (json['unit'] as num?)?.toInt() ?? 0;
    final parsedUnit =
        KhatmaUnit.values[rawUnit.clamp(0, KhatmaUnit.values.length - 1)];

    final maxTotal = maxTotalForUnit(parsedUnit);
    final rawTodayItems =
        (json['todayCompletedItems'] ?? json['todayPagesRead'])
            as List<dynamic>? ??
        const [];

    final dailyTarget =
        ((json['dailyTarget'] ?? json['dailyPagesTarget']) as num?)?.toInt() ??
        defaultDailyTarget(parsedType, parsedUnit);

    return KhatmaPlanModel(
      type: parsedType,
      unit: parsedUnit,
      isActive: json['isActive'] == true,
      dailyPagesTarget: dailyTarget.clamp(1, maxTotal),
      startPage: ((json['startPosition'] ?? json['startPage']) as num? ?? 1)
          .toInt()
          .clamp(1, maxTotal),
      currentPage:
          ((json['currentPosition'] ?? json['currentPage']) as num? ?? 1)
              .toInt()
              .clamp(1, maxTotal),
      completedPagesCount:
          ((json['completedUnitsCount'] ?? json['completedPagesCount'])
                      as num? ??
                  0)
              .toInt()
              .clamp(0, maxTotal),
      todayDateKey: (json['todayDateKey'] ?? '').toString(),
      todayPagesRead: rawTodayItems
          .map((e) => (e as num?)?.toInt())
          .whereType<int>()
          .toList(),
      streakDays: (json['streakDays'] as num?)?.toInt() ?? 0,
      lastCompletedWirdDate: (json['lastCompletedWirdDate'] ?? '').toString(),
      completedKhatmasCount:
          (json['completedKhatmasCount'] as num?)?.toInt() ?? 0,
      startDateKey: (json['startDateKey'] ?? '').toString(),
      reminderEnabled: json['reminderEnabled'] == true,
      reminderHour: ((json['reminderHour'] as num?)?.toInt() ?? 20).clamp(
        0,
        23,
      ),
      reminderMinute: ((json['reminderMinute'] as num?)?.toInt() ?? 0).clamp(
        0,
        59,
      ),
    );
  }

  static const int totalPages = AppConstants.totalQuranPages; // 604
  static const int totalAyat = 6236;
  static const int totalRubs = 240; // 30 juz * 8 rub

  static int maxTotalForUnit(KhatmaUnit unit) {
    return switch (unit) {
      KhatmaUnit.pages => totalPages,
      KhatmaUnit.ayat => totalAyat,
      KhatmaUnit.rub => totalRubs,
    };
  }

  static int defaultDailyTarget(KhatmaType type, KhatmaUnit unit) {
    return switch ((type, unit)) {
      (KhatmaType.tilawah, KhatmaUnit.pages) => 20,
      (KhatmaType.tilawah, KhatmaUnit.ayat) => 100,
      (KhatmaType.tilawah, KhatmaUnit.rub) => 8,
      (KhatmaType.hifz, KhatmaUnit.pages) => 1,
      (KhatmaType.hifz, KhatmaUnit.ayat) => 5,
      (KhatmaType.hifz, KhatmaUnit.rub) => 1,
      (KhatmaType.murajaah, KhatmaUnit.pages) => 10,
      (KhatmaType.murajaah, KhatmaUnit.ayat) => 80,
      (KhatmaType.murajaah, KhatmaUnit.rub) => 4,
    };
  }

  static String typeLabel(KhatmaType type) {
    return switch (type) {
      KhatmaType.tilawah => 'ختمة تلاوة',
      KhatmaType.hifz => 'ختمة حفظ',
      KhatmaType.murajaah => 'ختمة مراجعة',
    };
  }

  static String typeShortLabel(KhatmaType type) {
    return switch (type) {
      KhatmaType.tilawah => 'تلاوة',
      KhatmaType.hifz => 'حفظ',
      KhatmaType.murajaah => 'مراجعة',
    };
  }

  static String unitSingular(KhatmaUnit unit) {
    return switch (unit) {
      KhatmaUnit.pages => 'صفحة',
      KhatmaUnit.ayat => 'آية',
      KhatmaUnit.rub => 'ربع',
    };
  }

  static String unitPlural(KhatmaUnit unit) {
    return switch (unit) {
      KhatmaUnit.pages => 'صفحات',
      KhatmaUnit.ayat => 'آيات',
      KhatmaUnit.rub => 'أرباع',
    };
  }

  static String formatUnitCount(int count, KhatmaUnit unit) {
    if (count == 1) return '1 ${unitSingular(unit)}';
    if (count == 2) {
      return switch (unit) {
        KhatmaUnit.pages => 'صفحتان',
        KhatmaUnit.ayat => 'آيتان',
        KhatmaUnit.rub => 'ربعان',
      };
    }
    if (count >= 3 && count <= 10) return '$count ${unitPlural(unit)}';
    return '$count ${unitSingular(unit)}';
  }

  final KhatmaType type;
  final KhatmaUnit unit;
  final bool isActive;

  /// Daily goal in [unit] (kept field name `dailyPagesTarget` for compatibility).
  final int dailyPagesTarget;

  /// Starting position in [unit] (`1 .. maxTotalUnits`).
  final int startPage;

  /// Current position in [unit] (`1 .. maxTotalUnits`).
  final int currentPage;

  /// Completed count in [unit] (`0 .. totalPagesToRead`).
  final int completedPagesCount;

  final String todayDateKey;

  /// Unit indices completed today (e.g. page numbers, aya IDs, or rub numbers).
  final List<int> todayPagesRead;

  final int streakDays;
  final String lastCompletedWirdDate;
  final int completedKhatmasCount;
  final String startDateKey;
  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;

  // Semantic aliases for clarity across units
  int get maxTotalUnits => maxTotalForUnit(unit);
  int get dailyTarget => dailyPagesTarget;
  int get startPosition => startPage;
  int get currentPosition => currentPage;
  int get completedUnitsCount => completedPagesCount;

  int get totalPagesToRead =>
      (maxTotalUnits - startPage + 1).clamp(1, maxTotalUnits);

  int get remainingPages =>
      (totalPagesToRead - completedPagesCount).clamp(0, totalPagesToRead);

  int get estimatedRemainingDays =>
      remainingPages == 0 ? 0 : (remainingPages / dailyPagesTarget).ceil();

  int get pagesPerPrayer => (dailyPagesTarget / 5).ceil().clamp(1, 50);

  double get overallProgress =>
      (completedPagesCount / totalPagesToRead).clamp(0.0, 1.0);

  int get todayReadCount => todayPagesRead.length;

  int get todayRemainingPages =>
      (dailyPagesTarget - todayReadCount).clamp(0, dailyPagesTarget);

  double get todayProgress =>
      (todayReadCount / dailyPagesTarget).clamp(0.0, 1.0);

  bool get isTodayWirdCompleted => todayReadCount >= dailyPagesTarget;

  bool get isKhatmaCompleted => remainingPages == 0 && isActive;

  int get todayEndPage =>
      (currentPage + todayRemainingPages - 1).clamp(currentPage, maxTotalUnits);

  /// Estimated Mushaf page (1..604) corresponding to [currentPosition].
  int get estimatedMushafPage {
    return switch (unit) {
      KhatmaUnit.pages => currentPage.clamp(1, totalPages),
      KhatmaUnit.rub =>
        (((currentPage - 1) * totalPages) / totalRubs).floor().clamp(
              0,
              totalPages - 1,
            ) +
            1,
      KhatmaUnit.ayat =>
        (((currentPage - 1) * totalPages) / totalAyat).floor().clamp(
              0,
              totalPages - 1,
            ) +
            1,
    };
  }

  int get currentJuz {
    return switch (unit) {
      KhatmaUnit.pages => (((currentPage - 1) / 20).floor() + 1).clamp(1, 30),
      KhatmaUnit.rub => (((currentPage - 1) / 8).floor() + 1).clamp(1, 30),
      KhatmaUnit.ayat => (((estimatedMushafPage - 1) / 20).floor() + 1).clamp(
        1,
        30,
      ),
    };
  }

  Map<String, dynamic> toJson() => {
    'type': type.index,
    'unit': unit.index,
    'isActive': isActive,
    'dailyTarget': dailyPagesTarget,
    'dailyPagesTarget': dailyPagesTarget,
    'startPosition': startPage,
    'startPage': startPage,
    'currentPosition': currentPage,
    'currentPage': currentPage,
    'completedUnitsCount': completedPagesCount,
    'completedPagesCount': completedPagesCount,
    'todayDateKey': todayDateKey,
    'todayCompletedItems': todayPagesRead,
    'todayPagesRead': todayPagesRead,
    'streakDays': streakDays,
    'lastCompletedWirdDate': lastCompletedWirdDate,
    'completedKhatmasCount': completedKhatmasCount,
    'startDateKey': startDateKey,
    'reminderEnabled': reminderEnabled,
    'reminderHour': reminderHour,
    'reminderMinute': reminderMinute,
  };

  KhatmaPlanModel copyWith({
    KhatmaType? type,
    KhatmaUnit? unit,
    bool? isActive,
    int? dailyPagesTarget,
    int? startPage,
    int? currentPage,
    int? completedPagesCount,
    String? todayDateKey,
    List<int>? todayPagesRead,
    int? streakDays,
    String? lastCompletedWirdDate,
    int? completedKhatmasCount,
    String? startDateKey,
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
  }) {
    return KhatmaPlanModel(
      type: type ?? this.type,
      unit: unit ?? this.unit,
      isActive: isActive ?? this.isActive,
      dailyPagesTarget: dailyPagesTarget ?? this.dailyPagesTarget,
      startPage: startPage ?? this.startPage,
      currentPage: currentPage ?? this.currentPage,
      completedPagesCount: completedPagesCount ?? this.completedPagesCount,
      todayDateKey: todayDateKey ?? this.todayDateKey,
      todayPagesRead: todayPagesRead ?? this.todayPagesRead,
      streakDays: streakDays ?? this.streakDays,
      lastCompletedWirdDate:
          lastCompletedWirdDate ?? this.lastCompletedWirdDate,
      completedKhatmasCount:
          completedKhatmasCount ?? this.completedKhatmasCount,
      startDateKey: startDateKey ?? this.startDateKey,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
    );
  }

  @override
  List<Object?> get props => [
    type,
    unit,
    isActive,
    dailyPagesTarget,
    startPage,
    currentPage,
    completedPagesCount,
    todayDateKey,
    todayPagesRead,
    streakDays,
    lastCompletedWirdDate,
    completedKhatmasCount,
    startDateKey,
    reminderEnabled,
    reminderHour,
    reminderMinute,
  ];
}
