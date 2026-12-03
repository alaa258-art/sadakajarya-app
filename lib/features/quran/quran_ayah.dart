class QuranAyah {
  final int surah;
  final int ayah;
  final String text;

  const QuranAyah({
    required this.surah,
    required this.ayah,
    required this.text,
  });

  factory QuranAyah.fromJson(Map<String, dynamic> json) {
    return QuranAyah(
      surah: json['surah'] as int,
      ayah: json['ayah'] as int,
      text: json['text'] as String,
    );
  }
}
