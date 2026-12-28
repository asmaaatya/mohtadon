import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class KidsZekrItem extends Equatable {
  const KidsZekrItem({
    required this.id,
    required this.situationTitle,
    required this.situationSubtitle,
    required this.emoji,
    required this.zekrText,
    required this.simpleMeaning,
    required this.accentColor,
    this.askGoodThingToday = false,
    this.localAudioAsset,
  });

  final String id;
  final String situationTitle;
  final String situationSubtitle;
  final String emoji;
  final String zekrText;
  final String simpleMeaning;
  final Color accentColor;
  final bool askGoodThingToday;
  final String? localAudioAsset;

  @override
  List<Object?> get props => [id, situationTitle, zekrText];
}

class KidsStoryScene extends Equatable {
  const KidsStoryScene({
    required this.emoji,
    required this.title,
    required this.text,
    required this.bgColor,
    this.question,
    this.choices = const [],
  });

  final String emoji;
  final String title;
  final String text;
  final Color bgColor;
  final String? question;
  final List<KidsStoryChoice> choices;

  @override
  List<Object?> get props => [title, text, question];
}

class KidsStoryChoice extends Equatable {
  const KidsStoryChoice({required this.label, required this.feedback});

  final String label;
  final String feedback;

  @override
  List<Object?> get props => [label, feedback];
}

class KidsStoryItem extends Equatable {
  const KidsStoryItem({
    required this.id,
    required this.title,
    required this.category,
    required this.emoji,
    required this.moral,
    required this.requiredActiveDays,
    required this.accentColor,
    required this.scenes,
    this.localAudioAsset,
  });

  final String id;
  final String title;
  final String category;
  final String emoji;
  final String moral;
  final int requiredActiveDays;
  final Color accentColor;
  final List<KidsStoryScene> scenes;
  final String? localAudioAsset;

  @override
  List<Object?> get props => [id, title, requiredActiveDays];
}

class KidsSmallStepItem extends Equatable {
  const KidsSmallStepItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.parentHighlightText,
  });

  final String id;
  final String title;
  final String subtitle;
  final String emoji;
  final String parentHighlightText;

  @override
  List<Object?> get props => [id, title];
}

class KidsAlbumSticker extends Equatable {
  const KidsAlbumSticker({
    required this.id,
    required this.title,
    required this.emoji,
    required this.requiredStars,
  });

  final String id;
  final String title;
  final String emoji;
  final int requiredStars;

  @override
  List<Object?> get props => [id, title, requiredStars];
}

class KidsMatchQuestion extends Equatable {
  const KidsMatchQuestion({
    required this.emoji,
    required this.situation,
    required this.correctZekr,
    required this.options,
  });

  final String emoji;
  final String situation;
  final String correctZekr;
  final List<String> options;

  @override
  List<Object?> get props => [situation, correctZekr];
}

class KidsWuduStep extends Equatable {
  const KidsWuduStep({
    required this.order,
    required this.emoji,
    required this.title,
  });

  final int order;
  final String emoji;
  final String title;

  @override
  List<Object?> get props => [order, title];
}

class KidsAllahNameQuestion extends Equatable {
  const KidsAllahNameQuestion({
    required this.emoji,
    required this.clue,
    required this.correctName,
    required this.options,
    required this.explanation,
  });

  final String emoji;
  final String clue;
  final String correctName;
  final List<String> options;
  final String explanation;

  @override
  List<Object?> get props => [correctName, clue];
}

class KidsPrayerDefinition extends Equatable {
  const KidsPrayerDefinition({
    required this.key,
    required this.name,
    required this.subtitle,
    required this.emoji,
    required this.rakaatLabel,
    required this.accentColor,
  });

  final String key;
  final String name;
  final String subtitle;
  final String emoji;
  final String rakaatLabel;
  final Color accentColor;

  @override
  List<Object?> get props => [key, name];
}

class KidsSurahItem extends Equatable {
  const KidsSurahItem({
    required this.id,
    required this.surahNumber,
    required this.title,
    required this.emoji,
    required this.ayatCount,
    required this.mushafPage,
    required this.simpleMeaning,
    required this.accentColor,
  });

  final String id;
  final int surahNumber;
  final String title;
  final String emoji;
  final int ayatCount;
  final int mushafPage;
  final String simpleMeaning;
  final Color accentColor;

  @override
  List<Object?> get props => [id, surahNumber, title, ayatCount];
}
