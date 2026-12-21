import 'package:equatable/equatable.dart';

class HadithChapterModel extends Equatable {
  const HadithChapterModel({
    required this.id,
    required this.chapterNumber,
    required this.chapterArabic,
    required this.chapterEnglish,
  });

  factory HadithChapterModel.fromJson(Map<String, dynamic> json) {
    final rawNum = json['chapterNumber'];
    final parsedNum = rawNum is num
        ? rawNum.toInt()
        : int.tryParse(rawNum?.toString() ?? '') ??
              (json['id'] as num?)?.toInt() ??
              1;

    return HadithChapterModel(
      id: (json['id'] as num?)?.toInt() ?? parsedNum,
      chapterNumber: parsedNum,
      chapterArabic: (json['chapterArabic'] ?? '').toString().trim(),
      chapterEnglish: (json['chapterEnglish'] ?? '').toString().trim(),
    );
  }

  final int id;
  final int chapterNumber;
  final String chapterArabic;
  final String chapterEnglish;

  @override
  List<Object?> get props => [id, chapterNumber, chapterArabic];
}

class HadithItemModel extends Equatable {
  const HadithItemModel({
    required this.id,
    required this.hadithNumber,
    required this.hadithArabic,
    required this.status,
  });

  factory HadithItemModel.fromJson(Map<String, dynamic> json) {
    return HadithItemModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      hadithNumber: (json['hadithNumber'] ?? '').toString(),
      hadithArabic: (json['hadithArabic'] ?? '').toString().trim(),
      status: (json['status'] ?? '').toString().trim(),
    );
  }

  final int id;
  final String hadithNumber;
  final String hadithArabic;
  final String status;

  @override
  List<Object?> get props => [id, hadithNumber, hadithArabic, status];
}
