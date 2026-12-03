import 'dart:convert';
const kQuranTotalHash =
    '7f30c647331a61100ebf24a80507dc0fcdd9f2df97f1312b5b2dfcb982a7f326';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

const kQuranTotalHash =
    '32cc746d817cad9fd4366c7597bfceb177e7649233616c0a80309074b2eb99ee';

void main() {
  const ayahsPath = 'assets/quran/hafs/ayahs.json';
  const checksumsPath = 'assets/quran/hafs/checksums.json';

  final hasQuran = File(ayahsPath).existsSync();

  test('البصمة الكاملة مطابقة للبصمة المرجعية المعتمدة', () {
    final sums = jsonDecode(File(checksumsPath).readAsStringSync()) as Map;
    expect(sums['total'], kQuranTotalHash,
        reason: 'ملف البصمات تغيّر عن النسخة المعتمدة');
  }, skip: hasQuran ? false : 'ملف المصحف لم يُضف بعد');

  test('عدد الآيات 6236 وبصمة كل سورة مطابقة', () {
    final ayahs = jsonDecode(File(ayahsPath).readAsStringSync()) as List;
    final sums = jsonDecode(File(checksumsPath).readAsStringSync()) as Map;

    expect(ayahs.length, 6236, reason: 'عدد الآيات يجب أن يكون 6236');

    for (var s = 1; s <= 114; s++) {
      final text = ayahs
          .where((a) => a['surah'] == s)
          .map((a) => a['text'])
          .join('|');
      final hash = sha256.convert(utf8.encode(text)).toString();
      expect(hash, sums['$s'], reason: 'اختلاف في نص السورة رقم $s');
    }
  }, skip: hasQuran ? false : 'ملف المصحف لم يُضف بعد');
}
