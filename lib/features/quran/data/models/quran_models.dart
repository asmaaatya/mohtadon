import 'package:equatable/equatable.dart';

class QuranChapterModel extends Equatable {
  const QuranChapterModel({
    required this.id,
    required this.nameArabic,
    required this.nameSimple,
    required this.revelationPlace,
    required this.versesCount,
    required this.startPage,
    required this.endPage,
    required this.bismillahPre,
  });

  factory QuranChapterModel.fromJson(Map<String, dynamic> json) {
    final pages = (json['pages'] as List<dynamic>? ?? const [1, 1])
        .map((e) => (e as num?)?.toInt() ?? 1)
        .toList();
    final rawPlace = (json['revelation_place'] ?? '').toString().toLowerCase();
    final arabicPlace = rawPlace == 'madinah' ? 'مدنية' : 'مكية';

    return QuranChapterModel(
      id: (json['id'] as num?)?.toInt() ?? 1,
      nameArabic: (json['name_arabic'] ?? '').toString(),
      nameSimple: (json['name_simple'] ?? '').toString(),
      revelationPlace: arabicPlace,
      versesCount: (json['verses_count'] as num?)?.toInt() ?? 0,
      startPage: pages.isNotEmpty ? pages.first : 1,
      endPage: pages.length > 1
          ? pages.last
          : (pages.isNotEmpty ? pages.first : 1),
      bismillahPre: json['bismillah_pre'] == true,
    );
  }

  final int id;
  final String nameArabic;
  final String nameSimple;
  final String revelationPlace;
  final int versesCount;
  final int startPage;
  final int endPage;
  final bool bismillahPre;

  @override
  List<Object?> get props => [
    id,
    nameArabic,
    revelationPlace,
    versesCount,
    startPage,
    endPage,
  ];
}

class SavedQuranPageModel extends Equatable {
  const SavedQuranPageModel({
    required this.pageNumber,
    required this.soraName,
    required this.jozz,
  });

  factory SavedQuranPageModel.fromJson(Map<String, dynamic> json) {
    return SavedQuranPageModel(
      pageNumber: (json['pageNumber'] as num?)?.toInt() ?? 1,
      soraName: (json['soraName'] ?? '').toString(),
      jozz: (json['jozz'] as num?)?.toInt() ?? 1,
    );
  }

  final int pageNumber;
  final String soraName;
  final int jozz;

  Map<String, dynamic> toJson() => {
    'pageNumber': pageNumber,
    'soraName': soraName,
    'jozz': jozz,
  };

  @override
  List<Object?> get props => [pageNumber, soraName, jozz];
}
