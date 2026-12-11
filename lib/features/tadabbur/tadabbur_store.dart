import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DailyAyah {
  final int surah;
  final int ayah;
  final String surahName;
  final String text;
  final String tafsir;
  final String lesson;

  const DailyAyah({
    required this.surah,
    required this.ayah,
    required this.surahName,
    required this.text,
    required this.tafsir,
    required this.lesson,
  });

  String get reference => 'سورة $surahName: $ayah';
}

const dailyAyahs = <DailyAyah>[
  DailyAyah(
    surah: 2,
    ayah: 110,
    surahName: 'البقرة',
    text: 'وَمَا تُقَدِّمُوا۟ لِأَنفُسِكُم مِّنْ خَيْرٍ تَجِدُوهُ عِندَ ٱللَّهِ',
    tafsir:
        'ما تقدّموه لأنفسكم من أعمال البر في حياتكم تجدوا ثوابه عند الله '
        'يوم القيامة أعظم مما قدمتم وأكثر بركة.',
    lesson: 'اختر اليوم عملاً صغيراً يبقى أثره بعدك، ولو بكلمة خير تنشرها.',
  ),
  DailyAyah(
    surah: 18,
    ayah: 46,
    surahName: 'الكهف',
    text:
        'وَٱلْبَـٰقِيَـٰتُ ٱلصَّـٰلِحَـٰتُ خَيْرٌ عِندَ رَبِّكَ ثَوَابًا وَخَيْرٌ أَمَلًا',
    tafsir:
        'الأعمال الصالحة الباقية خير عند الله من زينة الدنيا الزائلة، '
        'لأن ثوابها دائم وأملها لا ينقطع.',
    lesson: 'اجعل لك اليوم ذكراً أو صدقة تبقى في ميزانك بعد رحيلك.',
  ),
  DailyAyah(
    surah: 14,
    ayah: 41,
    surahName: 'إبراهيم',
    text:
        'رَبَّنَا ٱغْفِرْ لِى وَلِوَٰلِدَىَّ وَلِلْمُؤْمِنِينَ يَوْمَ يَقُومُ ٱلْحِسَابُ',
    tafsir:
        'دعاء إبراهيم عليه السلام لنفسه ولوالديه وللمؤمنين، '
        'وفيه أن الدعاء للوالدين من أعظم برّهما.',
    lesson: 'ادعُ اليوم لوالديك بظهر الغيب، فالدعاء صدقة لا تنقطع.',
  ),
  DailyAyah(
    surah: 73,
    ayah: 20,
    surahName: 'المزمل',
    text:
        'وَمَا تُقَدِّمُوا۟ لِأَنفُسِكُم مِّنْ خَيْرٍ تَجِدُوهُ عِندَ ٱللَّهِ '
        'هُوَ خَيْرًا وَأَعْظَمَ أَجْرًا',
    tafsir:
        'ما تقدمونه من خير تجدون ثوابه مدخراً عند الله، '
        'وهو خير مما تركتم وأعظم أجراً.',
    lesson: 'لا تحتقر عملاً صغيراً، فالله يضاعفه ويبارك فيه.',
  ),
  DailyAyah(
    surah: 36,
    ayah: 12,
    surahName: 'يس',
    text:
        'إِنَّا نَحْنُ نُحْىِ ٱلْمَوْتَىٰ وَنَكْتُبُ مَا قَدَّمُوا۟ وَءَاثَـٰرَهُمْ',
    tafsir:
        'يكتب الله ما قدّم العباد من أعمال، ويكتب آثارهم الباقية بعدهم، '
        'وهي أصل الصدقة الجارية.',
    lesson: 'فكّر في الأثر الذي سيبقى منك، واعمل اليوم على تقويته.',
  ),
  DailyAyah(
    surah: 2,
    ayah: 261,
    surahName: 'البقرة',
    text:
        'مَّثَلُ ٱلَّذِينَ يُنفِقُونَ أَمْوَٰلَهُمْ فِى سَبِيلِ ٱللَّهِ '
        'كَمَثَلِ حَبَّةٍ أَنۢبَتَتْ سَبْعَ سَنَابِلَ',
    tafsir:
        'النفقة في سبيل الله تنمو وتتضاعف كما تنمو الحبة الواحدة '
        'فتخرج سبع سنابل في كل سنبلة مئة حبة.',
    lesson: 'أنفق اليوم ولو بالقليل، فالبركة في المضاعفة لا في المقدار.',
  ),
  DailyAyah(
    surah: 99,
    ayah: 7,
    surahName: 'الزلزلة',
    text: 'فَمَن يَعْمَلْ مِثْقَالَ ذَرَّةٍ خَيْرًا يَرَهُۥ',
    tafsir:
        'لا يضيع عند الله شيء من العمل ولو كان في غاية الصغر، '
        'فكل خير محفوظ ويراه صاحبه يوم القيامة.',
    lesson: 'لا تؤجل عملاً صغيراً بحجة قلّته، فالذرة محسوبة عند الله.',
  ),
];

DailyAyah ayahOfDay([DateTime? date]) {
  final now = date ?? DateTime.now();
  final dayNumber = now.difference(DateTime(now.year, 1, 1)).inDays;
  return dailyAyahs[dayNumber % dailyAyahs.length];
}

class TadabburNote {
  final String id;
  final String reference;
  final String ayahText;
  final String body;
  final DateTime createdAt;

  const TadabburNote({
    required this.id,
    required this.reference,
    required this.ayahText,
    required this.body,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'reference': reference,
        'ayahText': ayahText,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
      };

  factory TadabburNote.fromJson(Map<String, dynamic> json) {
    return TadabburNote(
      id: json['id'] as String,
      reference: json['reference'] as String,
      ayahText: json['ayahText'] as String,
      body: json['body'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

class TadabburNotifier extends StateNotifier<List<TadabburNote>> {
  TadabburNotifier() : super(const []) {
    _load();
  }

  static const _key = 'tadabbur_notes';

  Future<void> _load() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final raw = preferences.getString(_key);

      if (raw == null) {
        return;
      }

      final decoded = jsonDecode(raw) as List<dynamic>;
      state = decoded
          .map((item) =>
              TadabburNote.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // تجاهل أخطاء القراءة
    }
  }

  Future<void> _persist() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final encoded =
          jsonEncode(state.map((note) => note.toJson()).toList());
      await preferences.setString(_key, encoded);
    } catch (_) {
      // تجاهل أخطاء الحفظ
    }
  }

  void addNote({
    required String reference,
    required String ayahText,
    required String body,
  }) {
    final note = TadabburNote(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      reference: reference,
      ayahText: ayahText,
      body: body,
      createdAt: DateTime.now(),
    );

    state = [note, ...state];
    _persist();
  }

  void deleteNote(String id) {
    state = state.where((note) => note.id != id).toList();
    _persist();
  }

  void clearAll() {
    state = const [];
  }
}

final tadabburProvider =
    StateNotifierProvider<TadabburNotifier, List<TadabburNote>>(
  (ref) => TadabburNotifier(),
);
