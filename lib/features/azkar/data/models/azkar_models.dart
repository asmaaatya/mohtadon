import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:mohtadon/features/azkar/data/services/azkar_audio_service.dart';

class ZekrItemModel extends Equatable {
  const ZekrItemModel({
    required this.id,
    required this.text,
    required this.count,
    this.bless = '',
    this.isQuran = false,
    this.surah,
    this.audioUrl,
  });

  factory ZekrItemModel.fromJson(Map<String, dynamic> json) {
    final rawCount = json['count'];
    final parsedCount = rawCount is num
        ? rawCount.toInt()
        : int.tryParse(rawCount?.toString() ?? '') ?? 1;
    final text = (json['text'] ?? '').toString().trim();
    return ZekrItemModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      text: text,
      count: parsedCount < 1 ? 1 : parsedCount,
      bless: (json['bless'] ?? '').toString().trim(),
      isQuran: json['isQuran'] as bool? ?? detectQuranText(text),
      surah: json['surah']?.toString(),
      audioUrl: json['audio']?.toString(),
    );
  }

  factory ZekrItemModel.fromAzkaryJson(
    Map<String, dynamic> json, {
    required int id,
    String? audioUrl,
  }) {
    final rawRepeat = json['repeat'];
    final parsedCount = rawRepeat is num
        ? rawRepeat.toInt()
        : int.tryParse(rawRepeat?.toString() ?? '') ?? 1;
    final text = (json['zekr'] ?? '').toString().trim();
    return ZekrItemModel(
      id: id,
      text: text,
      count: parsedCount < 1 ? 1 : parsedCount,
      bless: (json['bless'] ?? '').toString().trim(),
      isQuran: json['isQuran'] as bool? ?? detectQuranText(text),
      surah: json['surah']?.toString(),
      audioUrl: audioUrl ?? json['audio']?.toString(),
    );
  }

  static bool detectQuranText(String text) {
    return text.contains('الله لا إلـه إلا هو الحي القيوم') ||
        text.contains('الله لا إله إلا هو الحي القيوم') ||
        text.contains('اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ') ||
        text.contains('قُلْ هُوَ ٱللَّهُ أَحَدٌ') ||
        text.contains('قُلْ هُوَ اللَّهُ أَحَدٌ') ||
        text.contains('قُلْ أَعُوذُ بِرَبِّ ٱلْفَلَقِ') ||
        text.contains('قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ') ||
        text.contains('قُلْ أَعُوذُ بِرَبِّ ٱلنَّاسِ') ||
        text.contains('قُلْ أَعُوذُ بِرَبِّ النَّاسِ') ||
        text.contains('آمَنَ الرَّسُولُ بِمَا أُنْزِلَ إِلَيْهِ') ||
        text.contains('آية الكرسي');
  }

  final int id;
  final String text;
  final int count;
  final String bless;
  final bool isQuran;
  final String? surah;
  final String? audioUrl;

  ZekrItemModel copyWith({
    int? id,
    String? text,
    int? count,
    String? bless,
    bool? isQuran,
    String? surah,
    String? audioUrl,
  }) {
    return ZekrItemModel(
      id: id ?? this.id,
      text: text ?? this.text,
      count: count ?? this.count,
      bless: bless ?? this.bless,
      isQuran: isQuran ?? this.isQuran,
      surah: surah ?? this.surah,
      audioUrl: audioUrl ?? this.audioUrl,
    );
  }

  @override
  List<Object?> get props => [id, text, count, bless, isQuran, surah, audioUrl];
}

class AzkarCategoryModel extends Equatable {
  const AzkarCategoryModel({
    required this.id,
    required this.category,
    required this.items,
  });

  factory AzkarCategoryModel.fromJson(Map<String, dynamic> json) {
    final rawList = json['array'] as List<dynamic>? ?? const [];
    return AzkarCategoryModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      category: (json['category'] ?? '').toString().trim(),
      items: rawList
          .whereType<Map<String, dynamic>>()
          .map(ZekrItemModel.fromJson)
          .toList(),
    );
  }

  /// Loads one of the 4 curated Azkary groups (Morning, Evening, Sleep, Post-Prayer)
  /// with their virtues (`bless`), Quranic flags, and Hisn Al-Muslim audio URLs.
  static Future<AzkarCategoryModel> loadCuratedGroup(
    AzkarAudioGroup group,
  ) async {
    final raw = await rootBundle.loadString(
      AzkarAudioCatalog.assetForGroup(group),
    );
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final content = decoded['content'] as List<dynamic>? ?? const [];
    final audioUrls = AzkarAudioCatalog.forGroup(group);

    final items = <ZekrItemModel>[];
    for (var i = 0; i < content.length; i++) {
      final entry = content[i];
      if (entry is Map<String, dynamic>) {
        items.add(
          ZekrItemModel.fromAzkaryJson(
            entry,
            id: i + 1,
            audioUrl: i < audioUrls.length ? audioUrls[i] : null,
          ),
        );
      }
    }

    final title = (decoded['title'] ?? AzkarAudioCatalog.titleForGroup(group))
        .toString()
        .trim();

    return AzkarCategoryModel(
      id: -(group.index + 1),
      category: title,
      items: items,
    );
  }

  final int id;
  final String category;
  final List<ZekrItemModel> items;

  @override
  List<Object?> get props => [id, category, items];
}
