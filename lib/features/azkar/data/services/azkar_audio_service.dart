import 'dart:io';

import 'package:path_provider/path_provider.dart';

enum AzkarAudioGroup { morning, evening, sleep, postPrayer }

/// Audio catalog mapping curated Azkar groups to Hisn Al-Muslim / Alafasy MP3s.
class AzkarAudioCatalog {
  AzkarAudioCatalog._();

  static const morning = <String?>[
    'https://www.hisnmuslim.com/audio/ar/75.mp3',
    'https://server8.mp3quran.net/afs/112.mp3',
    'https://server8.mp3quran.net/afs/113.mp3',
    'https://server8.mp3quran.net/afs/114.mp3',
    'https://www.hisnmuslim.com/audio/ar/77.mp3',
    'https://www.hisnmuslim.com/audio/ar/79.mp3',
    'https://www.hisnmuslim.com/audio/ar/87.mp3',
    'https://www.hisnmuslim.com/audio/ar/80.mp3',
    'https://www.hisnmuslim.com/audio/ar/81.mp3',
    'https://www.hisnmuslim.com/audio/ar/83.mp3',
    'https://www.hisnmuslim.com/audio/ar/86.mp3',
    'https://www.hisnmuslim.com/audio/ar/78.mp3',
    'https://www.hisnmuslim.com/audio/ar/90.mp3',
    'https://www.hisnmuslim.com/audio/ar/94.mp3',
    'https://www.hisnmuslim.com/audio/ar/82.mp3',
    'https://www.hisnmuslim.com/audio/ar/82.mp3',
    'https://www.hisnmuslim.com/audio/ar/84.mp3',
    'https://www.hisnmuslim.com/audio/ar/88.mp3',
    'https://www.hisnmuslim.com/audio/ar/89.mp3',
    'https://www.hisnmuslim.com/audio/ar/85.mp3',
    'https://www.hisnmuslim.com/audio/ar/97.mp3',
    'https://www.hisnmuslim.com/audio/ar/98.mp3',
    null,
    null,
    null,
    null,
    'https://www.hisnmuslim.com/audio/ar/95.mp3',
    null,
    'https://www.hisnmuslim.com/audio/ar/93.mp3',
    'https://www.hisnmuslim.com/audio/ar/91.mp3',
    'https://www.hisnmuslim.com/audio/ar/96.mp3',
  ];

  static const evening = <String?>[
    'https://www.hisnmuslim.com/audio/ar/75.mp3',
    'https://www.hisnmuslim.com/audio/ar/101.mp3',
    'https://server8.mp3quran.net/afs/112.mp3',
    'https://server8.mp3quran.net/afs/113.mp3',
    'https://server8.mp3quran.net/afs/114.mp3',
    'https://www.hisnmuslim.com/audio/ar/77.mp3',
    'https://www.hisnmuslim.com/audio/ar/79.mp3',
    'https://www.hisnmuslim.com/audio/ar/87.mp3',
    'https://www.hisnmuslim.com/audio/ar/80.mp3',
    'https://www.hisnmuslim.com/audio/ar/81.mp3',
    'https://www.hisnmuslim.com/audio/ar/83.mp3',
    'https://www.hisnmuslim.com/audio/ar/86.mp3',
    'https://www.hisnmuslim.com/audio/ar/78.mp3',
    'https://www.hisnmuslim.com/audio/ar/90.mp3',
    'https://www.hisnmuslim.com/audio/ar/94.mp3',
    'https://www.hisnmuslim.com/audio/ar/82.mp3',
    'https://www.hisnmuslim.com/audio/ar/82.mp3',
    'https://www.hisnmuslim.com/audio/ar/84.mp3',
    'https://www.hisnmuslim.com/audio/ar/88.mp3',
    'https://www.hisnmuslim.com/audio/ar/89.mp3',
    'https://www.hisnmuslim.com/audio/ar/85.mp3',
    'https://www.hisnmuslim.com/audio/ar/97.mp3',
    'https://www.hisnmuslim.com/audio/ar/98.mp3',
    null,
    null,
    null,
    'https://www.hisnmuslim.com/audio/ar/95.mp3',
    'https://www.hisnmuslim.com/audio/ar/93.mp3',
    'https://www.hisnmuslim.com/audio/ar/91.mp3',
  ];

  static const sleep = <String?>[
    'https://www.hisnmuslim.com/audio/ar/102.mp3',
    'https://www.hisnmuslim.com/audio/ar/103.mp3',
    'https://www.hisnmuslim.com/audio/ar/104.mp3',
    'https://www.hisnmuslim.com/audio/ar/105.mp3',
    null,
    null,
    null,
  ];

  static const postPrayer = <String?>[
    'https://www.hisnmuslim.com/audio/ar/66.mp3',
    'https://www.hisnmuslim.com/audio/ar/67.mp3',
    'https://www.hisnmuslim.com/audio/ar/68.mp3',
    null,
    null,
    null,
    null,
    'https://www.hisnmuslim.com/audio/ar/71.mp3',
  ];

  static List<String?> forGroup(AzkarAudioGroup group) => switch (group) {
    AzkarAudioGroup.morning => morning,
    AzkarAudioGroup.evening => evening,
    AzkarAudioGroup.sleep => sleep,
    AzkarAudioGroup.postPrayer => postPrayer,
  };

  static List<String> available(AzkarAudioGroup group) =>
      forGroup(group).whereType<String>().toSet().toList();

  static String assetForGroup(AzkarAudioGroup group) => switch (group) {
    AzkarAudioGroup.morning => 'assets/azkar/azkar_sabah.json',
    AzkarAudioGroup.evening => 'assets/azkar/azkar_massa.json',
    AzkarAudioGroup.sleep => 'assets/azkar/azkar_sleep.json',
    AzkarAudioGroup.postPrayer => 'assets/azkar/azkar_post_prayer.json',
  };

  static String titleForGroup(AzkarAudioGroup group) => switch (group) {
    AzkarAudioGroup.morning => 'أذكار الصباح',
    AzkarAudioGroup.evening => 'أذكار المساء',
    AzkarAudioGroup.sleep => 'أذكار النوم',
    AzkarAudioGroup.postPrayer => 'أذكار بعد الصلاة',
  };
}

/// Offline audio cache & downloader for curated Azkar recitations.
class AzkarAudioService {
  AzkarAudioService._();

  static Future<String?> localPathFor(String url) async {
    final file = await _fileFor(url);
    return await file.exists() ? file.path : null;
  }

  static Future<bool> areAllDownloaded(Iterable<String> urls) async {
    final list = urls.toList();
    if (list.isEmpty) return false;
    for (final url in list) {
      if (await localPathFor(url) == null) return false;
    }
    return true;
  }

  static Future<String> download(String url) async {
    final file = await _fileFor(url);
    if (await file.exists()) return file.path;

    final partial = File('${file.path}.part');
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 12);
    try {
      final request = await client.getUrl(Uri.parse(url));
      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('Audio download failed: ${response.statusCode}');
      }
      await response.pipe(partial.openWrite());
      await partial.rename(file.path);
      return file.path;
    } finally {
      client.close(force: true);
      if (await partial.exists() && !await file.exists()) {
        await partial.delete();
      }
    }
  }

  static Future<File> _fileFor(String url) async {
    final directory = await getApplicationDocumentsDirectory();
    final uri = Uri.parse(url);
    final lastSegment = uri.pathSegments.isNotEmpty
        ? uri.pathSegments.last
        : 'track.mp3';
    final name = '${uri.host}_$lastSegment'.replaceAll(
      RegExp(r'[^A-Za-z0-9_.-]'),
      '_',
    );
    return File('${directory.path}/azkar_audio_$name');
  }
}
