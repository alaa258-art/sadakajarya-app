import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// تفسير الميسر (مجمع الملك فهد لطباعة المصحف الشريف).
/// يُجلب عند الطلب من واجهة alquran.cloud ويُحفظ محليًا على الجهاز
/// ليعمل بلا إنترنت بعد أول فتح، دون أي حساب أو تتبّع.
class TafsirRepository {
  static const String sourceLabel =
      'التفسير الميسر — مجمع الملك فهد لطباعة المصحف الشريف';
  static const String _baseUrl = 'https://api.alquran.cloud/v1/ayah';
  static const String _edition = 'ar.muyassar';

  final http.Client _client;
  final Directory? _cacheDirectoryOverride;
  final Map<int, Future<void>> _writes = {};

  TafsirRepository({
    http.Client? client,
    Directory? cacheDirectory,
  })  : _client = client ?? http.Client(),
        _cacheDirectoryOverride = cacheDirectory;

  Future<Directory> get _cacheDir async {
    final override = _cacheDirectoryOverride;
    if (override != null) {
      return override;
    }
    final documents = await getApplicationDocumentsDirectory();
    return Directory('${documents.path}/tafsir_muyassar');
  }

  Future<Map<int, String>> _loadSurahCache(int surah) async {
    try {
      if (kIsWeb) {
        final prefs = await SharedPreferences.getInstance();
        final raw = prefs.getString('tafsir_muyassar_$surah');
        if (raw == null) {
          return {};
        }
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        return decoded.map(
          (key, value) => MapEntry(int.parse(key), value as String),
        );
      }
      final dir = await _cacheDir;
      final file = File('${dir.path}/$surah.json');
      if (!await file.exists()) {
        return {};
      }
      final decoded =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      return decoded.map(
        (key, value) => MapEntry(int.parse(key), value as String),
      );
    } catch (_) {
      return {};
    }
  }

  /// يحذف التفسيرات المحفوظة محليًا (يُستدعى من «حذف جميع البيانات»).
  Future<void> clearCache() async {
    try {
      if (kIsWeb) {
        final prefs = await SharedPreferences.getInstance();
        for (final key in prefs.getKeys()) {
          if (key.startsWith('tafsir_muyassar_')) {
            await prefs.remove(key);
          }
        }
        return;
      }
      final dir = await _cacheDir;
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    } catch (_) {
      // يُحذف الكاش تلقائيًا عند إزالة التطبيق، ولا نُفشل مسح بقية البيانات.
    }
  }

  /// يُرجع التفسير من الكاش المحلي إن وُجد، وإلا يجلبه من الشبكة ويحفظه.
  Future<String> loadAyahTafsir({
    required int surah,
    required int ayah,
  }) async {
    final cached = await _loadSurahCache(surah);
    final local = cached[ayah];
    if (local != null && local.trim().isNotEmpty) {
      return local;
    }

    final uri = Uri.parse('$_baseUrl/$surah:$ayah/$_edition');
    final response =
        await _client.get(uri).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw StateError('تعذّر تحميل التفسير (رمز ${response.statusCode}).');
    }

    final text = parseAyahTafsir(response.body);
    await _saveAyahTafsir(surah, ayah, text, cached);
    return text;
  }

  /// استخراج نص التفسير من استجابة API، مع تنظيف أي وسوم HTML إن وُجدت.
  static String parseAyahTafsir(String body) {
    final decoded = jsonDecode(body) as Map<String, dynamic>;
    final data = decoded['data'] as Map<String, dynamic>?;
    final raw = data?['text'] as String?;

    if (raw == null || raw.trim().isEmpty) {
      throw StateError('لم يُعثر على نص التفسير في الاستجابة.');
    }

    return raw
        .replaceAll(RegExp(r'<[^>]+>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  Future<void> _saveAyahTafsir(
    int surah,
    int ayah,
    String text,
    Map<int, String> existing,
  ) async {
    final updated = {...existing, ayah: text};
    final pending = _writes[surah];
    if (pending != null) {
      await pending;
      final latest = await _loadSurahCache(surah);
      updated.addAll(latest);
    }

    Future<void> write() async {
      if (kIsWeb) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
          'tafsir_muyassar_$surah',
          jsonEncode(updated.map((key, value) => MapEntry(key.toString(), value))),
        );
        return;
      }
      final dir = await _cacheDir;
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      final file = File('${dir.path}/$surah.json');
      await file.writeAsString(
        jsonEncode(
          updated.map((key, value) => MapEntry(key.toString(), value)),
        ),
      );
    }

    final future = write();
    _writes[surah] = future;
    try {
      await future;
    } finally {
      if (identical(_writes[surah], future)) {
        _writes.remove(surah);
      }
    }
  }
}
