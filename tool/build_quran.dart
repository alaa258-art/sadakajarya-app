import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';

/// يحوّل نص المصحف من ملف المصدر إلى JSON ويحسب بصمات التحقق.
/// التشغيل: dart run tool/build_quran.dart
void main() {
  const srcPath = 'assets/quran/source/quran-uthmani.txt';
  const outDir = 'assets/quran/hafs';

  final file = File(srcPath);
  if (!file.existsSync()) {
    stderr.writeln('خطأ: لم يُعثر على ملف المصدر $srcPath');
    exit(1);
  }

  final ayahs = <Map<String, dynamic>>[];
  var lineNo = 0;

  for (final raw in file.readAsLinesSync()) {
    lineNo++;
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;

    final parts = line.split('|');
    if (parts.length < 3) {
      stderr.writeln('خطأ في السطر $lineNo: عدد الحقول غير صحيح');
      exit(1);
    }

    final surah = int.tryParse(parts[0].trim());
    final ayah = int.tryParse(parts[1].trim());
    final text = parts.sublist(2).join('|').trim();

    if (surah == null || ayah == null || text.isEmpty) {
      stderr.writeln('خطأ في السطر $lineNo: بيانات غير صالحة');
      exit(1);
    }

    ayahs.add({'surah': surah, 'ayah': ayah, 'text': text});
  }

  // التحقق من الأعداد
  if (ayahs.length != 6236) {
    stderr.writeln('خطأ: عدد الآيات ${ayahs.length} والمتوقع 6236');
    exit(1);
  }

  final surahs = ayahs.map((a) => a['surah'] as int).toSet();
  if (surahs.length != 114) {
    stderr.writeln('خطأ: عدد السور ${surahs.length} والمتوقع 114');
    exit(1);
  }

  // التحقق من تسلسل الآيات داخل كل سورة
  for (var s = 1; s <= 114; s++) {
    final list = ayahs.where((a) => a['surah'] == s).toList();
    for (var i = 0; i < list.length; i++) {
      if (list[i]['ayah'] != i + 1) {
        stderr.writeln('خطأ: انقطاع في تسلسل آيات السورة $s عند الآية ${i + 1}');
        exit(1);
      }
    }
  }

  // حساب البصمات
  final checksums = <String, String>{};
  for (var s = 1; s <= 114; s++) {
    final text = ayahs
        .where((a) => a['surah'] == s)
        .map((a) => a['text'])
        .join('|');
    checksums['$s'] = sha256.convert(utf8.encode(text)).toString();
  }

  final allText = ayahs.map((a) => a['text']).join('|');
  checksums['all'] = sha256.convert(utf8.encode(allText)).toString();

  Directory(outDir).createSync(recursive: true);
  File('$outDir/ayahs.json')
      .writeAsStringSync(jsonEncode(ayahs), flush: true);
  File('$outDir/checksums.json')
      .writeAsStringSync(const JsonEncoder.withIndent('  ').convert(checksums),
          flush: true);

  stdout.writeln('تم التحويل بنجاح');
  stdout.writeln('عدد الآيات: ${ayahs.length}');
  stdout.writeln('عدد السور: ${surahs.length}');
  stdout.writeln('البصمة الكاملة: ${checksums['all']}');
}
