import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, String> _parseTafseerIndex(String raw) {
  final decoded = jsonDecode(raw) as List<dynamic>;
  final map = <String, String>{};
  for (final item in decoded) {
    if (item is! Map<String, dynamic>) continue;
    final sura =
        (item['sura'] as num?)?.toInt() ??
        int.tryParse(item['sura']?.toString() ?? '') ??
        0;
    final aya =
        (item['aya'] as num?)?.toInt() ??
        int.tryParse(item['aya']?.toString() ?? '') ??
        0;
    final text = (item['text'] ?? '').toString().trim();
    if (sura > 0 && aya > 0 && text.isNotEmpty) {
      map['$sura:$aya'] = text;
    }
  }
  return map;
}

class AyahNoteModel extends Equatable {
  const AyahNoteModel({
    required this.sura,
    required this.aya,
    required this.soraNameAr,
    required this.page,
    required this.ayaText,
    required this.note,
    required this.updatedAtMillis,
  });

  factory AyahNoteModel.fromJson(Map<String, dynamic> json) {
    return AyahNoteModel(
      sura: (json['sura'] as num?)?.toInt() ?? 1,
      aya: (json['aya'] as num?)?.toInt() ?? 1,
      soraNameAr: (json['soraNameAr'] ?? '').toString(),
      page: (json['page'] as num?)?.toInt() ?? 1,
      ayaText: (json['ayaText'] ?? '').toString(),
      note: (json['note'] ?? '').toString(),
      updatedAtMillis: (json['updatedAtMillis'] as num?)?.toInt() ?? 0,
    );
  }

  final int sura;
  final int aya;
  final String soraNameAr;
  final int page;
  final String ayaText;
  final String note;
  final int updatedAtMillis;

  String get key => '$sura:$aya';

  Map<String, dynamic> toJson() => {
    'sura': sura,
    'aya': aya,
    'soraNameAr': soraNameAr,
    'page': page,
    'ayaText': ayaText,
    'note': note,
    'updatedAtMillis': updatedAtMillis,
  };

  @override
  List<Object?> get props => [
    sura,
    aya,
    soraNameAr,
    page,
    ayaText,
    note,
    updatedAtMillis,
  ];
}

class AyahNotesService {
  static const String _prefNotesKey = 'ayah_notes_v1';

  final ValueNotifier<List<AyahNoteModel>> notes = ValueNotifier(const []);

  Map<String, String>? _tafseerCache;
  Future<Map<String, String>>? _tafseerLoading;
  bool _loaded = false;

  Future<void> init() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefNotesKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        notes.value = decoded
            .whereType<Map<String, dynamic>>()
            .map(AyahNoteModel.fromJson)
            .toList();
      } catch (_) {
        notes.value = const [];
      }
    }
    _loaded = true;
  }

  AyahNoteModel? getNote(int sura, int aya) {
    final target = '$sura:$aya';
    for (final n in notes.value) {
      if (n.key == target) return n;
    }
    return null;
  }

  bool hasNote(int sura, int aya) => getNote(sura, aya) != null;

  Future<void> saveNote({
    required int sura,
    required int aya,
    required String soraNameAr,
    required int page,
    required String ayaText,
    required String noteText,
  }) async {
    final trimmed = noteText.trim();
    if (trimmed.isEmpty) {
      await deleteNote(sura, aya);
      return;
    }

    final updated = List<AyahNoteModel>.from(notes.value)
      ..removeWhere((n) => n.sura == sura && n.aya == aya);

    updated.insert(
      0,
      AyahNoteModel(
        sura: sura,
        aya: aya,
        soraNameAr: soraNameAr,
        page: page,
        ayaText: ayaText,
        note: trimmed,
        updatedAtMillis: DateTime.now().millisecondsSinceEpoch,
      ),
    );
    await _persist(updated);
  }

  Future<void> deleteNote(int sura, int aya) async {
    final updated = notes.value
        .where((n) => !(n.sura == sura && n.aya == aya))
        .toList();
    await _persist(updated);
  }

  Future<void> _persist(List<AyahNoteModel> list) async {
    notes.value = list;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _prefNotesKey,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
  }

  /// Lazily loads `assets/tafseer/ar_muyassar.json` on a background isolate
  /// and returns Tafseer Al-Muyassar for a single `(sura, aya)`.
  Future<String> getTafseer(int sura, int aya) async {
    if (_tafseerCache == null) {
      _tafseerLoading ??= _loadTafseerMap();
      _tafseerCache = await _tafseerLoading;
    }
    return _tafseerCache!['$sura:$aya'] ?? 'لا يتوفر تفسير لهذه الآية حالياً.';
  }

  Future<Map<String, String>> _loadTafseerMap() async {
    final raw = await rootBundle.loadString('assets/tafseer/ar_muyassar.json');
    return compute(_parseTafseerIndex, raw);
  }
}
