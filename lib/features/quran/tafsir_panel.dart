import 'package:flutter/material.dart';

import '../../app/arabic_digits.dart';
import 'tafsir_repository.dart';

/// لوحة تفسير آية واحدة من «التفسير الميسر»، تُجلب عند الطلب
/// وتُحفظ محليًا على الجهاز بعد أول تحميل.
class AyahTafsirPanel extends StatefulWidget {
  final int surah;
  final int ayah;
  final TafsirRepository repository;
  final VoidCallback onClose;

  const AyahTafsirPanel({
    super.key,
    required this.surah,
    required this.ayah,
    required this.repository,
    required this.onClose,
  });

  @override
  State<AyahTafsirPanel> createState() => _AyahTafsirPanelState();
}

class _AyahTafsirPanelState extends State<AyahTafsirPanel> {
  late Future<String> _tafsirFuture;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _tafsirFuture = widget.repository.loadAyahTafsir(
      surah: widget.surah,
      ayah: widget.ayah,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.fromLTRB(4, 6, 4, 8),
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.menu_book_outlined,
                  size: 18,
                  color: scheme.primary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'التفسير الميسر · الآية ${arabicDigits(widget.ayah)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: scheme.primary,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'إغلاق التفسير',
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: widget.onClose,
                ),
              ],
            ),
            FutureBuilder<String>(
              future: _tafsirFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snapshot.hasError) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'تعذّر تحميل التفسير. تحقّق من اتصال الإنترنت ثم أعد المحاولة.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () {
                          setState(_load);
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('إعادة المحاولة'),
                      ),
                    ],
                  );
                }
                return Text(
                  snapshot.data ?? '',
                  textAlign: TextAlign.justify,
                  style: const TextStyle(height: 1.95),
                );
              },
            ),
            const SizedBox(height: 10),
            Text(
              '${TafsirRepository.sourceLabel}. '
              'يُحفظ التفسير على جهازك بعد أول تحميل ليعمل دون إنترنت.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
