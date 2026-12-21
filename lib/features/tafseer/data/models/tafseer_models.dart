import 'package:equatable/equatable.dart';

class TafseerSurahModel extends Equatable {
  const TafseerSurahModel({
    required this.id,
    required this.name,
    required this.revelationPlace,
    required this.ayat,
  });

  factory TafseerSurahModel.fromJson(Map<String, dynamic> json) {
    final rawAyat = json['array'] as List<dynamic>? ?? const [];
    final ayat = rawAyat
        .whereType<Map<String, dynamic>>()
        .map((e) => (e['ar'] ?? '').toString())
        .toList();

    return TafseerSurahModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString(),
      revelationPlace: (json['type'] ?? '').toString(),
      ayat: ayat,
    );
  }

  final int id;
  final String name;
  final String revelationPlace;
  final List<String> ayat;

  int get numberOfAyat => ayat.length;

  @override
  List<Object?> get props => [id, name, revelationPlace, numberOfAyat];
}

class AyahTafseerItem extends Equatable {
  const AyahTafseerItem({
    required this.ayahNumber,
    required this.ayahText,
    required this.tafseerText,
  });

  final int ayahNumber;
  final String ayahText;
  final String tafseerText;

  @override
  List<Object?> get props => [ayahNumber, ayahText, tafseerText];
}
