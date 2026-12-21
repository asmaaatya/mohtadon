import 'package:equatable/equatable.dart';
import 'package:mohtadon/core/constants/app_constants.dart';

class MoshafModel extends Equatable {
  const MoshafModel({
    required this.id,
    required this.reciterName,
    required this.name,
    required this.server,
    required this.surahList,
    required this.surahTotal,
    required this.moshafType,
  });

  factory MoshafModel.fromJson(
    Map<String, dynamic> json, {
    required String reciterName,
  }) {
    return MoshafModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      reciterName: reciterName,
      name: (json['name'] ?? '').toString().trim(),
      server: (json['server'] ?? '').toString().trim(),
      surahList: (json['surah_list'] ?? '').toString().trim(),
      surahTotal: (json['surah_total'] as num?)?.toInt() ?? 0,
      moshafType: (json['moshaf_type'] as num?)?.toInt() ?? 0,
    );
  }

  final int id;
  final String reciterName;
  final String name;
  final String server;
  final String surahList;
  final int surahTotal;
  final int moshafType;

  List<SurahMetaInfo> get surahs {
    if (surahList.isEmpty) return const [];
    final result = <SurahMetaInfo>[];
    for (final rawId in surahList.split(',')) {
      final numId = int.tryParse(rawId.trim());
      if (numId == null) continue;
      final meta = AppConstants.surahMetaMap[numId];
      if (meta != null) {
        result.add(meta);
      }
    }
    return result;
  }

  String buildSurahAudioUrl(String paddedId) {
    final normalizedServer = server.endsWith('/') ? server : '$server/';
    return '$normalizedServer$paddedId.mp3';
  }

  @override
  List<Object?> get props => [id, reciterName, name, server, surahTotal];
}

class ReciterModel extends Equatable {
  const ReciterModel({
    required this.id,
    required this.name,
    required this.letter,
    required this.moshafs,
  });

  factory ReciterModel.fromJson(Map<String, dynamic> json) {
    final name = (json['name'] ?? '').toString().trim();
    final rawMoshafs = json['moshaf'] as List<dynamic>? ?? const [];
    return ReciterModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: name,
      letter: (json['letter'] ?? '').toString(),
      moshafs: rawMoshafs
          .whereType<Map<String, dynamic>>()
          .map((m) => MoshafModel.fromJson(m, reciterName: name))
          .toList(),
    );
  }

  final int id;
  final String name;
  final String letter;
  final List<MoshafModel> moshafs;

  @override
  List<Object?> get props => [id, name, letter, moshafs];
}
