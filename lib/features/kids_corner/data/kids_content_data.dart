import 'package:flutter/material.dart';
import 'package:mohtadon/features/kids_corner/data/models/kids_models.dart';

class KidsContentData {
  KidsContentData._();

  static const List<KidsZekrItem> situationalAzkar = [
    KidsZekrItem(
      id: 'before_eat',
      situationTitle: 'قبل الأكل',
      situationSubtitle: 'نبدأ أكلنا بذكر الله ليبارك لنا فيه',
      emoji: '🍎',
      zekrText: 'بِسْمِ اللَّهِ',
      simpleMeaning: 'يعني: يا رب بارك لنا في الأكل اللذيذ ده واجعله يقوّينا.',
      accentColor: Color(0xFFE68A3E),
    ),
    KidsZekrItem(
      id: 'after_eat',
      situationTitle: 'بعد الأكل',
      situationSubtitle: 'كلمة شكر جميلة لربنا على الأكل اللي بنحبه',
      emoji: '🥣',
      zekrText: 'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنَا وَسَقَانَا',
      simpleMeaning: 'يعني: شكراً يا رب على نعمتك الجميلة اللي شبّعتنا.',
      accentColor: Color(0xFF39A978),
    ),
    KidsZekrItem(
      id: 'leave_home',
      situationTitle: 'عند الخروج من البيت',
      situationSubtitle: 'أمان الطريق في كل مشوار حلو',
      emoji: '🚪',
      zekrText: 'بِسْمِ اللَّهِ، تَوَكَّلْتُ عَلَى اللَّهِ',
      simpleMeaning: 'يعني: ربنا يحفظنا في الطريق ويخلّينا في أمان طول اليوم.',
      accentColor: Color(0xFF148BA1),
    ),
    KidsZekrItem(
      id: 'enter_home',
      situationTitle: 'عند الدخول للبيت',
      situationSubtitle: 'الرجوع للبيت بالخير والسلام',
      emoji: '🏡',
      zekrText: 'بِسْمِ اللَّهِ وَلَجْنَا، وَالسَّلَامُ عَلَيْكُمْ',
      simpleMeaning: 'يعني: رجعنا بيتنا بالخير والبركة والمحبة لأهلنا.',
      accentColor: Color(0xFF2B8CBE),
    ),
    KidsZekrItem(
      id: 'before_sleep',
      situationTitle: 'قبل النوم',
      situationSubtitle: 'ننام بهدوء وأمان في حفظ الله',
      emoji: '🌙',
      zekrText: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
      simpleMeaning: 'يعني: يا رب احفظني وأنا نايم وصحّيني بكرة نشيط ومبسوط.',
      accentColor: Color(0xFF5C6BC0),
      askGoodThingToday: true,
    ),
    KidsZekrItem(
      id: 'wake_up',
      situationTitle: 'عند الاستيقاظ',
      situationSubtitle: 'بداية يوم جديد مليان خير ونشاط',
      emoji: '☀️',
      zekrText: 'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا',
      simpleMeaning:
          'يعني: شكراً يا رب على اليوم الجديد اللي هنعمل فيه حاجات جميلة.',
      accentColor: Color(0xFFF59E0B),
    ),
  ];

  static const List<KidsStoryItem> stories = [
    KidsStoryItem(
      id: 'mercy_cat',
      title: 'رحمة بالقطة الصغيرة',
      category: 'الرحمة بالحيوان',
      emoji: '🐱',
      moral: 'ربنا يحب القلب الرحيم بكل مخلوقاته.',
      requiredActiveDays: 0,
      accentColor: Color(0xFF39A978),
      scenes: [
        KidsStoryScene(
          emoji: '☀️',
          title: 'يوم مشمس في الحديقة',
          text:
              'كان عمر يمشي مع والده في يوم حار جداً، فسمع صوتاً رقيقاً يقول: «مياو... مياو». نظر تحت الشجرة فوجد قطة صغيرة عطشانة جداً.',
          bgColor: Color(0xFFEAF7F1),
        ),
        KidsStoryScene(
          emoji: '💧',
          title: 'فكرة جميلة',
          text:
              'كان مع عمر زجاجة ماء باردة، وتذكّر حديث النبي ﷺ أن الرحمة بالحيوان فيها أجر كبير عند الله.',
          bgColor: Color(0xFFE6F4F7),
          question: 'لو كنت مكان عمر، كنت هتعمل إيه؟',
          choices: [
            KidsStoryChoice(
              label: 'أسقي القطة في طبق صغير',
              feedback:
                  'يا سلام على قلبك الرحيم! ⭐ سقي الحيوان فيه صدقة وأجر عظيم.',
            ),
            KidsStoryChoice(
              label: 'أنادي بابا يساعدني نسقيها سوا',
              feedback:
                  'فكرة ذكية ولطيفة جداً! ⭐ التعاون على الخير بيسعد ربنا.',
            ),
          ],
        ),
        KidsStoryScene(
          emoji: '🌟',
          title: 'ابتسامة ورضا',
          text:
              'شربت القطة الصغيرة حتى ارتوت، ونظرت إلى عمر بسعادة. ابتسم والد عمر وقال له: «أحسنت يا بطل! في كل كبد رطبة أجر».',
          bgColor: Color(0xFFFFF8E7),
        ),
      ],
    ),
    KidsStoryItem(
      id: 'why_salam',
      title: 'لماذا نقول «السلام عليكم»؟',
      category: 'قصص «لماذا؟» اليومية',
      emoji: '🤝',
      moral: 'السلام ينشر المحبة والأمان بين الناس.',
      requiredActiveDays: 0,
      accentColor: Color(0xFF148BA1),
      scenes: [
        KidsStoryScene(
          emoji: '🤔',
          title: 'سؤال سلمى الذكي',
          text:
              'سألت سلمى والدتها: «يا ماما، ليه لما نقابل حد بنقول له السلام عليكم بدل أي كلمة تانية؟»',
          bgColor: Color(0xFFE8F5F8),
        ),
        KidsStoryScene(
          emoji: '🕊️',
          title: 'هدية من كلام جميل',
          text:
              'ابتسمت الأم وقالت: «لأن السلام عليكم معناها: أتمنى لك الأمان والطمأنينة والخير من الله! كأنك بتقدم للي قدامك هدية جميلة بكلامك».',
          bgColor: Color(0xFFF0F9F4),
          question: 'لما تدخل البيت وتلاقي جدّو وماما، تحب تعمل إيه؟',
          choices: [
            KidsStoryChoice(
              label: 'أبتسم وأقول: السلام عليكم ورحمة الله',
              feedback: 'رائع يا بطل! ⭐ الابتسامة مع السلام بتفرّح البيت كله.',
            ),
            KidsStoryChoice(
              label: 'أسلّم عليهم وأحضنهم',
              feedback: 'ما أجمل قلبك! ⭐ ده ينشر المحبة والبركة في البيت.',
            ),
          ],
        ),
        KidsStoryScene(
          emoji: '💛',
          title: 'مفتاح المحبة',
          text:
              'قال النبي ﷺ: «أفشوا السلام بينكم تحابّوا». ومن يومها أصبحت سلمى أول من يبتسم ويقول: السلام عليكم!',
          bgColor: Color(0xFFFFF7E6),
        ),
      ],
    ),
    KidsStoryItem(
      id: 'prophet_honesty',
      title: 'الصادق الأمين ﷺ',
      category: 'من سيرة النبي ﷺ',
      emoji: '💎',
      moral: 'الأمانة والصدق يرفعان صاحبهما ويحببانه إلى الناس.',
      requiredActiveDays: 2,
      accentColor: Color(0xFFE68A3E),
      scenes: [
        KidsStoryScene(
          emoji: '🏜️',
          title: 'اسم جميل في مكة',
          text:
              'قبل أن يكبر نبينا محمد ﷺ ويصبح رسولاً، كان كل أهل مكة يحبونه جداً ويلقّبونه بـ «الصادق الأمين» لأنه لم يكذب أبداً وكان يحفظ أمانات الناس.',
          bgColor: Color(0xFFFFF4EA),
        ),
        KidsStoryScene(
          emoji: '🎁',
          title: 'موقف الأمانة',
          text:
              'لو صاحبك نسي قلمه الجميل أو لعبته معاك في المدرسة، وقال لك: خليه معاك لحد بكرة.',
          bgColor: Color(0xFFE9F6F8),
          question: 'إيه التصرف اللي يعمله البطل الأمين؟',
          choices: [
            KidsStoryChoice(
              label: 'أحافظ عليه وأرجّعه له سليم بكرة',
              feedback: 'برافو يا أمين! ⭐ دي بالضبط صفة النبي محمد ﷺ.',
            ),
            KidsStoryChoice(
              label: 'أحطه في شنطتي في مكان آمن عشان ما يضيعش',
              feedback: 'ذكي وأمين جداً! ⭐ ربنا يحب الأمناء.',
            ),
          ],
        ),
        KidsStoryScene(
          emoji: '✨',
          title: 'قدوتنا الحبيب',
          text:
              'الأمانة بتخلّي كل الناس تثق فينا وتحبنا، والأهم إن ربنا سبحانه وتعالى يرضى عنّا.',
          bgColor: Color(0xFFEBF7F0),
        ),
      ],
    ),
    KidsStoryItem(
      id: 'why_sneeze',
      title: 'لماذا نقول «الحمد لله» لما نعطس؟',
      category: 'قصص «لماذا؟» اليومية',
      emoji: '🤧',
      moral: 'نشكر الله على نعمة الصحة والراحة حتى في أصغر المواقف.',
      requiredActiveDays: 3,
      accentColor: Color(0xFF2B8CBE),
      scenes: [
        KidsStoryScene(
          emoji: '🌬️',
          title: 'عطسة كبيرة!',
          text:
              'عطس يوسف وقال بسرعة: «الحمد لله!» فردّ عليه أخوه: «يرحمك الله!»، فسأله يوسف: «هو ليه بنحمد ربنا لما نعطس؟»',
          bgColor: Color(0xFFE8F4FA),
        ),
        KidsStoryScene(
          emoji: '💪',
          title: 'حماية ذكية لجسمنا',
          text:
              'شرح له والده أن العطس يطرد التراب والجراثيم من أنفنا في ثانية واحدة، وبعدها نحس براحة جميلة! فنشكر الله على نعمة الجسم السليم.',
          bgColor: Color(0xFFEFF9F3),
          question: 'لو سمعت صاحبك عطس وقال «الحمد لله»، تقول له إيه؟',
          choices: [
            KidsStoryChoice(
              label: 'أقول له: يرحمك الله!',
              feedback:
                  'ممتاز يا بطل! ⭐ وهو يرد عليك: يهديكم الله ويصلح بالكم.',
            ),
          ],
        ),
        KidsStoryScene(
          emoji: '🌈',
          title: 'دعاء جميل بين الأصحاب',
          text:
              'كلمة «الحمد لله» و«يرحمك الله» تخلّينا ندعي لبعض بالخير والرحمة في كل وقت.',
          bgColor: Color(0xFFFFF8E8),
        ),
      ],
    ),
    KidsStoryItem(
      id: 'ibrahim_stars',
      title: 'سيدنا إبراهيم والنجوم',
      category: 'من قصص الأنبياء',
      emoji: '🌌',
      moral: 'التفكّر في الكون يقودنا لمعرفة عظمة الله الخالق.',
      requiredActiveDays: 5,
      accentColor: Color(0xFF5C6BC0),
      scenes: [
        KidsStoryScene(
          emoji: '✨',
          title: 'النظر إلى السماء',
          text:
              'كان سيدنا إبراهيم عليه السلام ذكياً يحب التفكّر. نظر إلى السماء ليلاً فرأى كوكباً يلمع، ثم القمر المنير، ثم الشمس المشرقة.',
          bgColor: Color(0xFFEDEFFA),
        ),
        KidsStoryScene(
          emoji: '🌍',
          title: 'من خلق كل هذا؟',
          text:
              'لاحظ إبراهيم أن النجوم والقمر والشمس كلها تغيب وتختفي، فعرف بعقله النقي أن الله وحده هو الخالق الدائم الذي لا يغيب أبداً.',
          bgColor: Color(0xFFE8F5F8),
          question: 'إيه أجمل حاجة في الطبيعة بتحب تشكر ربنا عليها؟',
          choices: [
            KidsStoryChoice(
              label: 'الشمس والقمر والنجوم',
              feedback:
                  'سبحان الله الخالق البديع! ⭐ التفكر في خلق الله عبادة جميلة.',
            ),
            KidsStoryChoice(
              label: 'العصافير والورود والبحر',
              feedback: 'ما أجمل نظرتك للكون! ⭐ سبحان الله وبحمده.',
            ),
          ],
        ),
        KidsStoryScene(
          emoji: '🕌',
          title: 'خليل الله',
          text:
              'أحب الله سيدنا إبراهيم لصدقه وشجاعته وتفكّره، فجعله خليله وبنى الكعبة المشرفة مع ابنه إسماعيل عليهما السلام.',
          bgColor: Color(0xFFFFF6E5),
        ),
      ],
    ),
  ];

  static const List<KidsSmallStepItem> dailySmallSteps = [
    KidsSmallStepItem(
      id: 'step_prayer',
      title: 'صليت صلاة في وقتها',
      subtitle: 'أو حاولت ألحق الصلاة مع أهلي',
      emoji: '🕌',
      parentHighlightText: 'حافظ على الصلاة وحاول أداءها في وقتها',
    ),
    KidsSmallStepItem(
      id: 'step_help',
      title: 'ساعدت في البيت',
      subtitle: 'رتبت لعبي أو ساعدت ماما وبابا',
      emoji: '🧹',
      parentHighlightText: 'ساعد في البيت بروح جميلة وتعاون',
    ),
    KidsSmallStepItem(
      id: 'step_share',
      title: 'شاركت لعبتي أو ابتسمت',
      subtitle: 'فرحت أخويا أو صاحبي بحاجة لطيفة',
      emoji: '🤝',
      parentHighlightText: 'شارك ألعابه ونشر الابتسامة مع من حوله',
    ),
    KidsSmallStepItem(
      id: 'step_zekr',
      title: 'قلت ذكر واحد بتركيز',
      subtitle: 'بصوت هادئ وقلب حاضر',
      emoji: '💫',
      parentHighlightText: 'تدرّب على قول الذكر بتركيز وهدوء',
    ),
    KidsSmallStepItem(
      id: 'step_kindness',
      title: 'كلمة طيبة لأهلي',
      subtitle: 'قلت شكراً أو بحبك لماما وبابا',
      emoji: '💛',
      parentHighlightText: 'قال كلاماً طيباً وعبّر عن شكره لأهله',
    ),
  ];

  static const List<KidsAlbumSticker> albumStickers = [
    KidsAlbumSticker(
      id: 'star',
      title: 'نجمة البداية',
      emoji: '⭐',
      requiredStars: 1,
    ),
    KidsAlbumSticker(
      id: 'sun',
      title: 'شمس النشاط',
      emoji: '☀️',
      requiredStars: 3,
    ),
    KidsAlbumSticker(
      id: 'flower',
      title: 'زهرة الأدب',
      emoji: '🌸',
      requiredStars: 5,
    ),
    KidsAlbumSticker(
      id: 'butterfly',
      title: 'فراشة اللطف',
      emoji: '🦋',
      requiredStars: 8,
    ),
    KidsAlbumSticker(
      id: 'moon',
      title: 'قمر الهدوء',
      emoji: '🌙',
      requiredStars: 12,
    ),
    KidsAlbumSticker(
      id: 'dove',
      title: 'حمامة السلام',
      emoji: '🕊️',
      requiredStars: 16,
    ),
    KidsAlbumSticker(
      id: 'rainbow',
      title: 'قوس الأمل',
      emoji: '🌈',
      requiredStars: 20,
    ),
    KidsAlbumSticker(
      id: 'tree',
      title: 'شجرة الخير',
      emoji: '🌳',
      requiredStars: 25,
    ),
    KidsAlbumSticker(
      id: 'mosque',
      title: 'بطل المسجد',
      emoji: '🕌',
      requiredStars: 30,
    ),
  ];

  static const List<KidsMatchQuestion> matchQuestions = [
    KidsMatchQuestion(
      emoji: '🛏️',
      situation: 'وقت النوم على السرير',
      correctZekr: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
      options: [
        'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
        'بِسْمِ اللَّهِ (قبل الأكل)',
        'بِسْمِ اللَّهِ تَوَكَّلْتُ عَلَى اللَّهِ',
      ],
    ),
    KidsMatchQuestion(
      emoji: '🍽️',
      situation: 'قبل ما نبدأ نأكل الطعام اللذيذ',
      correctZekr: 'بِسْمِ اللَّهِ',
      options: [
        'بِسْمِ اللَّهِ',
        'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا',
        'غُفْرَانَكَ',
      ],
    ),
    KidsMatchQuestion(
      emoji: '🚪',
      situation: 'لما نخرج من البيت للمدرسة أو النادي',
      correctZekr: 'بِسْمِ اللَّهِ، تَوَكَّلْتُ عَلَى اللَّهِ',
      options: [
        'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنَا',
        'بِسْمِ اللَّهِ، تَوَكَّلْتُ عَلَى اللَّهِ',
        'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
      ],
    ),
    KidsMatchQuestion(
      emoji: '☀️',
      situation: 'أول ما نصحى من النوم الصبح',
      correctZekr: 'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا',
      options: [
        'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا',
        'بِسْمِ اللَّهِ (قبل الأكل)',
        'يَرْحَمُكَ اللَّهُ',
      ],
    ),
    KidsMatchQuestion(
      emoji: '🥣',
      situation: 'بعد ما نخلص أكلنا ونشبع',
      correctZekr: 'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنَا وَسَقَانَا',
      options: [
        'بِسْمِ اللَّهِ تَوَكَّلْتُ عَلَى اللَّهِ',
        'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنَا وَسَقَانَا',
        'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
      ],
    ),
  ];

  static const List<KidsWuduStep> wuduSteps = [
    KidsWuduStep(order: 1, emoji: '💧', title: 'أقول بسم الله وأغسل يدي'),
    KidsWuduStep(order: 2, emoji: '👄', title: 'المضمضة والاستنشاق'),
    KidsWuduStep(order: 3, emoji: '😊', title: 'غسل الوجه بالكامل'),
    KidsWuduStep(order: 4, emoji: '💪', title: 'غسل اليدين إلى المرفقين'),
    KidsWuduStep(order: 5, emoji: '👂', title: 'مسح الرأس والأذنين'),
    KidsWuduStep(order: 6, emoji: '🦶', title: 'غسل القدمين إلى الكعبين'),
  ];

  static const List<KidsAllahNameQuestion> allahNamesQuestions = [
    KidsAllahNameQuestion(
      emoji: '❤️',
      clue: 'ربنا رحمته واسعة جداً، يحبنا ويرحمنا ويرحم العصافير والقطط.',
      correctName: 'الرَّحْمَن',
      options: ['الرَّحْمَن', 'السَّمِيع', 'الْخَالِق'],
      explanation: 'الرحمن هو الذي وسعت رحمته كل شيء في الدنيا.',
    ),
    KidsAllahNameQuestion(
      emoji: '🍎',
      clue: 'ربنا يعطينا الطعام والماء والهواء والبيت والعائلة وكل النعم.',
      correctName: 'الرَّزَّاق',
      options: ['الْحَفِيظ', 'الرَّزَّاق', 'الْبَصِير'],
      explanation: 'الرزاق هو الذي يرزق كل إنسان وطائر ومخلوق بما يحتاجه.',
    ),
    KidsAllahNameQuestion(
      emoji: '🛡️',
      clue: 'ربنا يحفظنا لما ننام ولما نخرج في الطريق ولما نلعب.',
      correctName: 'الْحَفِيظ',
      options: ['الْحَفِيظ', 'الرَّزَّاق', 'الشَّكُور'],
      explanation: 'الحفيظ هو الذي يحمينا ويرعانا في كل وقت ومكان.',
    ),
    KidsAllahNameQuestion(
      emoji: '🌸',
      clue: 'ربنا يدبّر أمورنا برفق وحنان ويساعدنا بطرق جميلة ولطيفة.',
      correctName: 'اللَّطِيف',
      options: ['الْقَوِيّ', 'اللَّطِيف', 'السَّمِيع'],
      explanation: 'اللطيف هو الرفيق بعباده الذي يوصل إليهم الخير بلطفه.',
    ),
    KidsAllahNameQuestion(
      emoji: '🤲',
      clue: 'ربنا يسمع دعاءنا حتى لو قلناه بصوت هامس صغير في قلبنا.',
      correctName: 'السَّمِيع',
      options: ['السَّمِيع', 'الرَّزَّاق', 'الرَّحْمَن'],
      explanation: 'السميع هو الذي يسمع كل دعاء وهمس ولا يخفى عليه شيء.',
    ),
  ];

  static const List<KidsPrayerDefinition> kidsPrayers = [
    KidsPrayerDefinition(
      key: 'fajr',
      name: 'الفجر',
      subtitle: 'بداية يومنا بالنور والبركة',
      emoji: '🌅',
      rakaatLabel: 'ركعتان',
      accentColor: Color(0xFF148BA1),
    ),
    KidsPrayerDefinition(
      key: 'dhuhr',
      name: 'الظهر',
      subtitle: 'نستريح مع ربنا في منتصف اليوم',
      emoji: '☀️',
      rakaatLabel: '4 ركعات',
      accentColor: Color(0xFFE68A3E),
    ),
    KidsPrayerDefinition(
      key: 'asr',
      name: 'العصر',
      subtitle: 'صلاة جميلة قبل المساء',
      emoji: '🌤️',
      rakaatLabel: '4 ركعات',
      accentColor: Color(0xFF39A978),
    ),
    KidsPrayerDefinition(
      key: 'maghrib',
      name: 'المغرب',
      subtitle: 'عند غروب الشمس وبداية الليل',
      emoji: '🌇',
      rakaatLabel: '3 ركعات',
      accentColor: Color(0xFF2B8CBE),
    ),
    KidsPrayerDefinition(
      key: 'isha',
      name: 'العشاء',
      subtitle: 'نختم بها يومنا بسكينة قبل النوم',
      emoji: '🌙',
      rakaatLabel: '4 ركعات',
      accentColor: Color(0xFF5C6BC0),
    ),
  ];

  static const List<KidsSurahItem> kidsShortSurahs = [
    KidsSurahItem(
      id: 'surah_1',
      surahNumber: 1,
      title: 'سورة الفاتحة',
      emoji: '🌟',
      ayatCount: 7,
      mushafPage: 1,
      simpleMeaning: 'أعظم سورة في القرآن ونقرؤها في كل ركعة صلاة.',
      accentColor: Color(0xFF148BA1),
    ),
    KidsSurahItem(
      id: 'surah_112',
      surahNumber: 112,
      title: 'سورة الإخلاص',
      emoji: '💛',
      ayatCount: 4,
      mushafPage: 604,
      simpleMeaning: 'تعلّمنا أن الله واحد أحد ليس كمثله شيء وتعدل ثلث القرآن.',
      accentColor: Color(0xFFE68A3E),
    ),
    KidsSurahItem(
      id: 'surah_113',
      surahNumber: 113,
      title: 'سورة الفلق',
      emoji: '🛡️',
      ayatCount: 5,
      mushafPage: 604,
      simpleMeaning: 'نطلب من الله أن يحفظنا من كل شر في الصباح والمساء.',
      accentColor: Color(0xFF39A978),
    ),
    KidsSurahItem(
      id: 'surah_114',
      surahNumber: 114,
      title: 'سورة الناس',
      emoji: '🤲',
      ayatCount: 6,
      mushafPage: 604,
      simpleMeaning: 'نستعيذ بالله رب الناس ليحفظ قلوبنا وأفكارنا.',
      accentColor: Color(0xFF2B8CBE),
    ),
    KidsSurahItem(
      id: 'surah_108',
      surahNumber: 108,
      title: 'سورة الكوثر',
      emoji: '💧',
      ayatCount: 3,
      mushafPage: 602,
      simpleMeaning: 'أقصر سورة في القرآن، تبشّر نبينا ﷺ بالخير الكثير.',
      accentColor: Color(0xFF148BA1),
    ),
    KidsSurahItem(
      id: 'surah_103',
      surahNumber: 103,
      title: 'سورة العصر',
      emoji: '⏳',
      ayatCount: 3,
      mushafPage: 601,
      simpleMeaning: 'تعلّمنا قيمة الوقت والإيمان والعمل الصالح والصبر.',
      accentColor: Color(0xFF5C6BC0),
    ),
    KidsSurahItem(
      id: 'surah_110',
      surahNumber: 110,
      title: 'سورة النصر',
      emoji: '🕊️',
      ayatCount: 3,
      mushafPage: 603,
      simpleMeaning: 'تعلّمنا أن نحمد الله ونستغفره دائماً عند كل نجاح.',
      accentColor: Color(0xFF39A978),
    ),
    KidsSurahItem(
      id: 'surah_106',
      surahNumber: 106,
      title: 'سورة قريش',
      emoji: '🕋',
      ayatCount: 4,
      mushafPage: 602,
      simpleMeaning: 'تذكّرنا بشكر الله على نعمة الطعام والأمان.',
      accentColor: Color(0xFFE68A3E),
    ),
    KidsSurahItem(
      id: 'surah_105',
      surahNumber: 105,
      title: 'سورة الفيل',
      emoji: '🐘',
      ayatCount: 5,
      mushafPage: 601,
      simpleMeaning: 'قصة حفظ الله للكعبة المشرفة بقدرته العظيمة.',
      accentColor: Color(0xFF2B8CBE),
    ),
    KidsSurahItem(
      id: 'surah_107',
      surahNumber: 107,
      title: 'سورة الماعون',
      emoji: '🤝',
      ayatCount: 7,
      mushafPage: 602,
      simpleMeaning: 'تعلّمنا مساعدة الآخرين والرحمة والمحافظة على الصلاة.',
      accentColor: Color(0xFF148BA1),
    ),
  ];
}
