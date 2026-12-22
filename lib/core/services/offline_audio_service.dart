import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class OfflineAudioService {
  OfflineAudioService({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  /// Keys formatted as `"{moshafId}_{paddedSurahId}"`.
  final ValueNotifier<Set<String>> downloadedKeys = ValueNotifier(<String>{});

  /// Active download progress `[0.0 .. 1.0]` keyed by `"{moshafId}_{paddedSurahId}"`.
  final ValueNotifier<Map<String, double>> downloadProgress = ValueNotifier(
    const <String, double>{},
  );

  Directory? _offlineDir;
  bool _initialized = false;

  static String trackKey(int moshafId, String paddedSurahId) =>
      '${moshafId}_$paddedSurahId';

  Future<void> init() async {
    if (_initialized || kIsWeb) return;
    final dir = await _ensureOfflineDir();
    final found = <String>{};
    if (await dir.exists()) {
      await for (final entity in dir.list()) {
        if (entity is File && entity.path.endsWith('.mp3')) {
          final base = p.basenameWithoutExtension(entity.path);
          found.add(base);
        }
      }
    }
    downloadedKeys.value = found;
    _initialized = true;
  }

  Future<Directory> _ensureOfflineDir() async {
    if (_offlineDir != null) return _offlineDir!;
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'offline_quran'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    _offlineDir = dir;
    return dir;
  }

  bool isDownloaded(int moshafId, String paddedSurahId) =>
      downloadedKeys.value.contains(trackKey(moshafId, paddedSurahId));

  double? progressFor(int moshafId, String paddedSurahId) =>
      downloadProgress.value[trackKey(moshafId, paddedSurahId)];

  Future<String?> getLocalFilePath(int moshafId, String paddedSurahId) async {
    if (kIsWeb) return null;
    if (!_initialized) await init();
    final key = trackKey(moshafId, paddedSurahId);
    if (!downloadedKeys.value.contains(key)) return null;
    final dir = await _ensureOfflineDir();
    final file = File(p.join(dir.path, '$key.mp3'));
    return await file.exists() ? file.path : null;
  }

  Future<bool> downloadSurah({
    required int moshafId,
    required String paddedSurahId,
    required String url,
  }) async {
    if (kIsWeb) return false;
    final key = trackKey(moshafId, paddedSurahId);
    if (downloadProgress.value.containsKey(key)) return false;

    final dir = await _ensureOfflineDir();
    final tempPath = p.join(dir.path, '$key.part');
    final finalPath = p.join(dir.path, '$key.mp3');

    _setProgress(key, 0.01);
    try {
      await _dio.download(
        url,
        tempPath,
        onReceiveProgress: (received, total) {
          if (total > 0) {
            _setProgress(key, (received / total).clamp(0.01, 0.99));
          }
        },
      );

      final tempFile = File(tempPath);
      if (await tempFile.exists()) {
        final finalFile = File(finalPath);
        if (await finalFile.exists()) {
          await finalFile.delete();
        }
        await tempFile.rename(finalPath);
      }

      final updatedSet = Set<String>.from(downloadedKeys.value)..add(key);
      downloadedKeys.value = updatedSet;
      _clearProgress(key);
      return true;
    } catch (_) {
      final tempFile = File(tempPath);
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
      _clearProgress(key);
      return false;
    }
  }

  Future<void> deleteSurah({
    required int moshafId,
    required String paddedSurahId,
  }) async {
    if (kIsWeb) return;
    final key = trackKey(moshafId, paddedSurahId);
    final dir = await _ensureOfflineDir();
    final file = File(p.join(dir.path, '$key.mp3'));
    if (await file.exists()) {
      await file.delete();
    }
    final updatedSet = Set<String>.from(downloadedKeys.value)..remove(key);
    downloadedKeys.value = updatedSet;
  }

  void _setProgress(String key, double value) {
    final next = Map<String, double>.from(downloadProgress.value);
    next[key] = value;
    downloadProgress.value = next;
  }

  void _clearProgress(String key) {
    final next = Map<String, double>.from(downloadProgress.value)..remove(key);
    downloadProgress.value = next;
  }
}
