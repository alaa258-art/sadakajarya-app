import '../../app/arabic_digits.dart';
import '../quran/surah_data.dart';

class VerseRef {
  final int surah;
  final int ayah;

  const VerseRef(this.surah, this.ayah);

  String get label =>
      'سورة ${surahs[surah - 1].name}: ${arabicDigits(ayah)}';

  String get shortLabel =>
      '${surahs[surah - 1].name}: ${arabicDigits(ayah)}';
}

class Story {
  final String id;
  final String title;
  final String subtitle;
  final List<String> paragraphs;
  final List<VerseRef> references;
  final String sourceNote;

  const Story({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.paragraphs,
    required this.references,
    required this.sourceNote,
  });
}
