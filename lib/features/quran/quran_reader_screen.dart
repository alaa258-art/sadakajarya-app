import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/arabic_digits.dart';
import '../settings/settings_store.dart';
import 'quran_ayah.dart';
import 'quran_repository.dart';
import 'quran_audio_player.dart';
import 'surah_data.dart';
import 'tafsir_panel.dart';
import 'tafsir_repository.dart';

class QuranReaderScreen extends ConsumerStatefulWidget {
  final SurahInfo surah;
  final int? initialAyah;
  final TafsirRepository? tafsirRepository;
  final bool showAudioPlayer;

  const QuranReaderScreen({
    super.key,
    required this.surah,
    this.initialAyah,
    this.tafsirRepository,
    this.showAudioPlayer = true,
  });

  @override
  ConsumerState<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends ConsumerState<QuranReaderScreen> {
  final QuranRepository _repository = QuranRepository();
  final ScrollController _scrollController = ScrollController();
  late final TafsirRepository _tafsirRepository =
      widget.tafsirRepository ?? TafsirRepository();

  late Future<List<QuranAyah>> _ayahsFuture;

  bool _showControls = false;
  int? _currentAyah;
  int? _tafsirAyah;
  bool _didScrollToInitialAyah = false;
  final Map<int, GlobalKey> _ayahKeys = {};

  @override
  void initState() {
    super.initState();

    _ayahsFuture = _repository.loadSurah(widget.surah.number);
    _saveLastSurah();
  }

  Future<void> _saveLastSurah() async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.setInt(
      'last_surah',
      widget.surah.number,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToAyah(int ayah) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _ayahKeys[ayah]?.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
          alignment: 0.3,
        );
      }
    });
  }

  void _toggleTafsir(int ayah) {
    setState(() {
      _tafsirAyah = _tafsirAyah == ayah ? null : ayah;
    });
  }

  @override
  Widget build(BuildContext context) {
    final fontSize = ref.watch(settingsProvider).quranFontSize;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'سورة ${widget.surah.name}',
          style: const TextStyle(
            fontFamily: 'Amiri',
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'حجم خط المصحف',
            icon: const Icon(Icons.text_fields),
            onPressed: () {
              setState(() {
                _showControls = !_showControls;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: _showControls
                ? Material(
                    key: const ValueKey('font-controls'),
                    color:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: Row(
                        children: [
                          const Text('حجم الخط'),
                          Expanded(
                            child: Slider(
                              min: 16,
                              max: 40,
                              divisions: 12,
                              value: fontSize,
                              label: arabicDigits(fontSize.round()),
                              onChanged:
                                  ref.read(settingsProvider.notifier).setFontSize,
                            ),
                          ),
                          Text(arabicDigits(fontSize.round())),
                        ],
                      ),
                    ),
                  )
                : const SizedBox.shrink(
                    key: ValueKey('no-font-controls'),
                  ),
          ),
          Expanded(
            child: FutureBuilder<List<QuranAyah>>(
              future: _ayahsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return _ErrorView(
                    message: snapshot.error.toString(),
                    onRetry: () {
                      setState(() {
                        _ayahsFuture = _repository.loadSurah(
                          widget.surah.number,
                        );
                      });
                    },
                  );
                }

                final ayahs = snapshot.data ?? const <QuranAyah>[];

                if (ayahs.isEmpty) {
                  return const Center(
                    child: Text('تعذّر تحميل آيات هذه السورة.'),
                  );
                }

                if (widget.initialAyah != null && !_didScrollToInitialAyah) {
                  _didScrollToInitialAyah = true;
                  final target = widget.initialAyah!;
                  _currentAyah = target;
                  _scrollToAyah(target);
                }

                return SelectionArea(
                  child: ListView(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(
                      18,
                      12,
                      18,
                      40,
                    ),
                    children: [
                      _SurahHeader(surah: widget.surah),
                      const SizedBox(height: 12),
                      if (widget.showAudioPlayer)
                        QuranAudioPlayer(
                          surahNumber: widget.surah.number,
                          ayahCount: widget.surah.ayahCount,
                          onAyahChanged: (ayah) {
                            setState(() {
                              _currentAyah = ayah;
                            });
                            if (ayah != null) {
                              _scrollToAyah(ayah);
                            }
                          },
                        ),
                      const SizedBox(height: 8),
                      const Text(
                        'اضغط على أي آية لعرض تفسيرها الميسر',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      for (final ayah in ayahs)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AnimatedContainer(
                              key: _ayahKeys.putIfAbsent(
                                ayah.ayah,
                                () => GlobalKey(),
                              ),
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeInOut,
                              decoration: BoxDecoration(
                                color: _currentAyah == ayah.ayah
                                    ? (Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? const Color(0xFF2F6B58)
                                            .withValues(alpha: 0.35)
                                        : const Color(0xFFE6F2EC))
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              margin: const EdgeInsets.only(bottom: 2),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: () => _toggleTafsir(ayah.ayah),
                                child: Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(text: ayah.text),
                                      WidgetSpan(
                                        alignment: PlaceholderAlignment.middle,
                                        child: Container(
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _currentAyah == ayah.ayah
                                                ? const Color(0xFF2F6B58)
                                                : Theme.of(context)
                                                    .colorScheme
                                                    .primary
                                                    .withValues(alpha: 0.08),
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                          child: Text(
                                            '\u06DD${arabicDigits(ayah.ayah)}',
                                            style: TextStyle(
                                              fontFamily: 'AmiriQuran',
                                              color: _currentAyah == ayah.ayah
                                                  ? Colors.white
                                                  : Theme.of(context)
                                                      .colorScheme
                                                      .primary,
                                              fontWeight: FontWeight.bold,
                                              fontSize: fontSize * 0.72,
                                              height: 1.6,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  textAlign: TextAlign.justify,
                                  textDirection: TextDirection.rtl,
                                  style: TextStyle(
                                    fontFamily: 'AmiriQuran',
                                    fontSize: fontSize,
                                    height: 2.2,
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyLarge
                                        ?.color,
                                  ),
                                ),
                              ),
                            ),
                            AnimatedSize(
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeInOut,
                              child: _tafsirAyah == ayah.ayah
                                  ? AyahTafsirPanel(
                                      surah: widget.surah.number,
                                      ayah: ayah.ayah,
                                      repository: _tafsirRepository,
                                      onClose: () => _toggleTafsir(
                                        ayah.ayah,
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                            const SizedBox(height: 4),
                          ],
                        ),
                      const SizedBox(height: 28),
                      FilledButton.icon(
                        onPressed: () async {
                          final preferences =
                              await SharedPreferences.getInstance();

                          await preferences.setInt(
                            'last_surah',
                            widget.surah.number,
                          );

                          if (!context.mounted) {
                            return;
                          }

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'تم حفظ موضعك في هذه السورة',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.bookmark_add_outlined),
                        label: const Text('حفظ موضعي في هذه السورة'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SurahHeader extends StatelessWidget {
  final SurahInfo surah;

  const _SurahHeader({
    required this.surah,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
        child: Column(
          children: [
            Text(
              'بسم الله الرحمن الرحيم',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontFamily: 'Amiri',
                    fontWeight: FontWeight.bold,
                    height: 1.8,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              'سورة ${surah.name} — ترتيبها ${arabicDigits(surah.number)} '
              'وعدد آياتها ${arabicDigits(surah.ayahCount)}',
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            const Text(
              'تعذّر تحميل آيات السورة',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: onRetry,
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }
}
