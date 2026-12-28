import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class QuranAyaModel extends Equatable {
  const QuranAyaModel({
    required this.id,
    required this.jozz,
    required this.sora,
    required this.soraNameEn,
    required this.soraNameAr,
    required this.page,
    required this.lineStart,
    required this.lineEnd,
    required this.ayaNo,
    required this.ayaText,
    required this.ayaTextEmlaey,
  });

  factory QuranAyaModel.fromMap(Map<String, Object?> map) {
    return QuranAyaModel(
      id: (map['id'] as num?)?.toInt() ?? 0,
      jozz: (map['jozz'] as num?)?.toInt() ?? 1,
      sora: (map['sora'] as num?)?.toInt() ?? 1,
      soraNameEn: (map['sora_name_en'] ?? '').toString(),
      soraNameAr: (map['sora_name_ar'] ?? '').toString(),
      page: (map['page'] as num?)?.toInt() ?? 1,
      lineStart: (map['line_start'] as num?)?.toInt() ?? 0,
      lineEnd: (map['line_end'] as num?)?.toInt() ?? 0,
      ayaNo: (map['aya_no'] as num?)?.toInt() ?? 1,
      ayaText: (map['aya_text'] ?? '').toString(),
      ayaTextEmlaey: (map['aya_text_emlaey'] ?? '').toString(),
    );
  }

  final int id;
  final int jozz;
  final int sora;
  final String soraNameEn;
  final String soraNameAr;
  final int page;
  final int lineStart;
  final int lineEnd;
  final int ayaNo;
  final String ayaText;
  final String ayaTextEmlaey;

  @override
  List<Object?> get props => [id, jozz, sora, page, ayaNo];
}

class QuranPageMeta extends Equatable {
  const QuranPageMeta({
    required this.pageNumber,
    required this.soraName,
    required this.jozz,
    required this.soraNumber,
  });

  final int pageNumber;
  final String soraName;
  final int jozz;
  final int soraNumber;

  @override
  List<Object?> get props => [pageNumber, soraName, jozz, soraNumber];
}

class QuranDatabaseService {
  Database? _db;

  Future<Database> _openDatabase() async {
    if (_db != null && _db!.isOpen) {
      return _db!;
    }

    final databasesPath = await getDatabasesPath();
    final dbPath = p.join(databasesPath, 'quran.db');

    final exists = await databaseExists(dbPath);
    if (!exists) {
      await Directory(p.dirname(dbPath)).create(recursive: true);
      final data = await rootBundle.load('assets/quran/databases/quran.db');
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      await File(dbPath).writeAsBytes(bytes, flush: true);
    }

    _db = await openDatabase(dbPath, readOnly: true);
    return _db!;
  }

  Future<List<QuranAyaModel>> getPageAyat(int pageNumber) async {
    final db = await _openDatabase();
    final rows = await db.query(
      'quran',
      where: 'page = ?',
      whereArgs: [pageNumber],
      orderBy: 'id ASC',
    );
    return rows.map(QuranAyaModel.fromMap).toList();
  }

  Future<QuranPageMeta?> getPageMeta(int pageNumber) async {
    final db = await _openDatabase();
    final rows = await db.rawQuery(
      'SELECT page, sora, sora_name_ar, jozz FROM quran WHERE page = ? ORDER BY id ASC LIMIT 1',
      [pageNumber],
    );
    if (rows.isEmpty) return null;
    final row = rows.first;
    return QuranPageMeta(
      pageNumber: (row['page'] as num?)?.toInt() ?? pageNumber,
      soraNumber: (row['sora'] as num?)?.toInt() ?? 1,
      soraName: (row['sora_name_ar'] ?? '').toString(),
      jozz: (row['jozz'] as num?)?.toInt() ?? 1,
    );
  }

  Future<List<QuranAyaModel>> searchAyat(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return [];

    final db = await _openDatabase();
    final rows = await db.query(
      'quran',
      where: 'aya_text_emlaey LIKE ?',
      whereArgs: ['%$trimmed%'],
      limit: 120,
      orderBy: 'id ASC',
    );
    return rows.map(QuranAyaModel.fromMap).toList();
  }

  /// Resolves the Mushaf page number for a global Ayah ID (1..6236).
  Future<int> getPageForAyaId(int ayaId) async {
    final db = await _openDatabase();
    final rows = await db.query(
      'quran',
      columns: ['page'],
      where: 'id = ?',
      whereArgs: [ayaId],
      limit: 1,
    );
    if (rows.isEmpty) return 1;
    return (rows.first['page'] as num?)?.toInt() ?? 1;
  }

  /// Returns all Ayat belonging to [surahNumber] (1..114) in order.
  Future<List<QuranAyaModel>> getSurahAyat(int surahNumber) async {
    final db = await _openDatabase();
    final rows = await db.query(
      'quran',
      where: 'sora = ?',
      whereArgs: [surahNumber],
      orderBy: 'aya_no ASC',
    );
    return rows.map(QuranAyaModel.fromMap).toList();
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
