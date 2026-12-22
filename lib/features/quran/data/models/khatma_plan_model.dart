import 'package:equatable/equatable.dart';
import 'package:mohtadon/core/constants/app_constants.dart';

class KhatmaPlanModel extends Equatable {
  const KhatmaPlanModel({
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
    final rawTodayPages = json['todayPagesRead'] as List<dynamic>? ?? const [];
    return KhatmaPlanModel(
      isActive: json['isActive'] == true,
      dailyPagesTarget: ((json['dailyPagesTarget'] as num?)?.toInt() ?? 20)
          .clamp(1, 604),
      startPage: ((json['startPage'] as num?)?.toInt() ?? 1).clamp(
        1,
        AppConstants.totalQuranPages,
      ),
      currentPage: ((json['currentPage'] as num?)?.toInt() ?? 1).clamp(
        1,
        AppConstants.totalQuranPages,
      ),
      completedPagesCount: ((json['completedPagesCount'] as num?)?.toInt() ?? 0)
          .clamp(0, AppConstants.totalQuranPages),
      todayDateKey: (json['todayDateKey'] ?? '').toString(),
      todayPagesRead: rawTodayPages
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

  final bool isActive;
  final int dailyPagesTarget;
  final int startPage;
  final int currentPage;
  final int completedPagesCount;
  final String todayDateKey;
  final List<int> todayPagesRead;
  final int streakDays;
  final String lastCompletedWirdDate;
  final int completedKhatmasCount;
  final String startDateKey;
  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;

  int get totalPagesToRead => (AppConstants.totalQuranPages - startPage + 1)
      .clamp(1, AppConstants.totalQuranPages);

  int get remainingPages =>
      (totalPagesToRead - completedPagesCount).clamp(0, totalPagesToRead);

  int get estimatedRemainingDays =>
      remainingPages == 0 ? 0 : (remainingPages / dailyPagesTarget).ceil();

  int get pagesPerPrayer => (dailyPagesTarget / 5).ceil().clamp(1, 20);

  double get overallProgress =>
      (completedPagesCount / totalPagesToRead).clamp(0.0, 1.0);

  int get todayReadCount => todayPagesRead.length;

  int get todayRemainingPages =>
      (dailyPagesTarget - todayReadCount).clamp(0, dailyPagesTarget);

  double get todayProgress =>
      (todayReadCount / dailyPagesTarget).clamp(0.0, 1.0);

  bool get isTodayWirdCompleted => todayReadCount >= dailyPagesTarget;

  bool get isKhatmaCompleted => remainingPages == 0 && isActive;

  int get todayEndPage => (currentPage + todayRemainingPages - 1).clamp(
    currentPage,
    AppConstants.totalQuranPages,
  );

  int get currentJuz => (((currentPage - 1) / 20).floor() + 1).clamp(1, 30);

  Map<String, dynamic> toJson() => {
    'isActive': isActive,
    'dailyPagesTarget': dailyPagesTarget,
    'startPage': startPage,
    'currentPage': currentPage,
    'completedPagesCount': completedPagesCount,
    'todayDateKey': todayDateKey,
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
