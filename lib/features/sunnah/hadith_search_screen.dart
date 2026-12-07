import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:http/http.dart' as http;

class HadithResult {
  final String text;
  final List<String> infoLines;

  const HadithResult({required this.text, required this.infoLines});
}

class HadithSearchScreen extends StatefulWidget {
  const HadithSearchScreen({super.key});

  @override
  State<HadithSearchScreen> createState() => _HadithSearchScreenState();
}

class _HadithSearchScreenState extends State<HadithSearchScreen> {
  final TextEditingController _controller = TextEditingController();

  bool _loading = false;
  bool _searched = false;
  String? _message;
  List<HadithResult> _results = const [];

  static const _labels = [
    'المحدث:',
    'المصدر:',
    'الصفحة أو الرقم:',
    'خلاصة حكم المحدث:',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final query = _controller.text.trim();

    if (query.length < 3) {
      setState(() {
        _message = 'اكتب كلمتين على الأقل من نص الحديث';
      });
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _loading = true;
      _message = null;
      _results = const [];
    });

    try {
      final uri = Uri.https('dorar.net', '/dorar_api.json', {'skey': query});
      final response =
          await http.get(uri).timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        throw Exception('status');
      }

      final body =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final ahadith = body['ahadith'];
      final htmlText =
          ahadith is Map ? (ahadith['result'] ?? '').toString() : '';

      final results = _parse(htmlText);

      if (!mounted) return;

      setState(() {
        _results = results;
        _searched = true;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _message =
            'تعذر الاتصال بالموسوعة الحديثية، تحقق من الإنترنت ثم حاول مرة أخرى';
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  List<HadithResult> _parse(String source) {
    final document = html_parser.parse(source);
    final texts = document.querySelectorAll('.hadith');
    final infos = document.querySelectorAll('.hadith-info');

    final results = <HadithResult>[];

    for (var i = 0; i < texts.length; i++) {
      final text = _clean(texts[i].text)
          .replaceFirst(RegExp(r'^\d+\s*-\s*'), '');

      if (text.isEmpty) continue;

      final info = i < infos.length ? _formatInfo(infos[i].text) : '';

      results.add(
        HadithResult(
          text: text,
          infoLines: info
              .split('\n')
              .map((line) => line.trim())
              .where((line) => line.isNotEmpty)
              .toList(),
        ),
      );
    }

    return results;
  }

  String _clean(String value) {
    return value.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  String _formatInfo(String value) {
    var text = _clean(value);

    for (final label in _labels) {
      text = text.replaceAll(label, '\n$label');
    }

    return text.trim();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 32),
      children: [
        Card(
          color: colors.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'البحث في الأحاديث',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                const Text(
                  'اكتب جزءاً من نص الحديث لتعرف مصدره وحكم العلماء عليه.',
                  style: TextStyle(height: 1.7),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _controller,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _search(),
                  decoration: InputDecoration(
                    hintText: 'مثال: إنما الأعمال بالنيات',
                    filled: true,
                    fillColor: colors.surface,
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.search),
                      onPressed: _loading ? null : _search,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (_message != null)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(_message!, textAlign: TextAlign.center),
          ),
        if (!_loading && _searched && _results.isEmpty && _message == null)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'لم نجد نتائج لهذا النص في الموسوعة. هذا لا يعني أن الحديث '
                'ضعيف أو غير موجود، فجرّب كلمات أخرى من الحديث، أو راجع '
                'المصادر المعتمدة وأهل العلم.',
                style: TextStyle(height: 1.8),
              ),
            ),
          ),
        for (final result in _results) _HadithCard(result: result),
        const SizedBox(height: 12),
        Text(
          'المصدر: الموسوعة الحديثية في موقع الدرر السنية dorar.net\n'
          'الأحكام منقولة عن المحدثين كما هي، والتطبيق لا يحكم على الأحاديث.',
          textAlign: TextAlign.center,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(height: 1.8),
        ),
      ],
    );
  }
}

class _HadithCard extends StatelessWidget {
  final HadithResult result;

  const _HadithCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onLongPress: () async {
          final full = '${result.text}\n\n${result.infoLines.join('\n')}';
          await Clipboard.setData(ClipboardData(text: full));

          if (!context.mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم نسخ الحديث ومصدره')),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                result.text,
                textAlign: TextAlign.justify,
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 20,
                  height: 1.9,
                ),
              ),
              const Divider(height: 24),
              for (final line in result.infoLines)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    line,
                    style: line.startsWith('خلاصة حكم المحدث')
                        ? TextStyle(
                            fontWeight: FontWeight.bold,
                            color: colors.primary,
                            height: 1.7,
                          )
                        : Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(height: 1.7),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
