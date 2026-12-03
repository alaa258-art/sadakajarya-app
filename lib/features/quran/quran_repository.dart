import 'dart:convert';

import 'package:flutter/services.dart';

import 'quran_ayah.dart';

class QuranRepository {
  List<QuranAyah>? _cachedAyahs;

  Future<List<QuranAyah>> loadAllAyahs() async {
    if (_cachedAyahs != null) {
      return _cachedAyahs!;
    }

    final source = await rootBundle.loadString(
      'assets/quran/hafs/ayahs.json',
    );

    final decoded = jsonDecode(source) as List<dynamic>;

    final ayahs = decoded
        .map(
          (item) => QuranAyah.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList(growable: false);

    if (ayahs.length != 6236) {
      throw StateError(
        'عدد الآيات غير صحيح: ${ayahs.length} بدلاً من 6236',
      );
    }

    _cachedAyahs = ayahs;
    return ayahs;
  }

  Future<List<QuranAyah>> loadSurah(int surahNumber) async {
    final ayahs = await loadAllAyahs();

    return ayahs
        .where((ayah) => ayah.surah == surahNumber)
        .toList(growable: false);
  }
}
