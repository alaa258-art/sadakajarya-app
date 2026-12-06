import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/navigation.dart';
import '../quran/quran_reader_screen.dart';
import '../quran/surah_data.dart';
import '../prayer/prayer_shortcut_card.dart';

final tasbihProvider = StateProvider<int>((ref) => 0);

final doneDeedsProvider = StateProvider<Set<int>>((ref) => <int>{});

final lastSurahProvider = FutureProvider<int?>((ref) async {
  try {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getInt('last_surah');
  } catch (_) {
    return null;
  }
});

String toArabicDigits(int number) {
  const digits = '٠١٢٣٤٥٦٧٨٩';
  return number
      .toString()
      .split('')
      .map((c) => digits[int.parse(c)])
      .join();
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lastSurah = ref.watch(lastSurahProvider).valueOrNull;
    final surah = surahs[(lastSurah ?? 1) - 1];
    final tasbih = ref.watch(tasbihProvider);
    final doneDeeds = ref.watch(doneDeedsProvider);

    void goTab(int i) => ref.read(tabIndexProvider.notifier).state = i;

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 28),
      children: [
          const PrayerShortcutCard(),
          const SizedBox(height: 12),
        _WirdCard(
          surah: surah,
          hasHistory: lastSurah != null,
          onContinue: () async {
            await Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => QuranReaderScreen(surah: surah),
              ),
            );
            ref.invalidate(lastSurahProvider);
          },
          onOpenList: () => goTab(1),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _StatBox(value: toArabicDigits(tasbih), label: 'تسبيحات اليوم'),
            const SizedBox(width: 10),
            _StatBox(
              value: toArabicDigits(surah.number),
              label: 'رقم السورة الحالية',
            ),
            const SizedBox(width: 10),
            _StatBox(
              value: toArabicDigits(doneDeeds.length),
              label: 'أعمال اليوم',
            ),
          ],
        ),
        _SectionHeader(
          title: 'آية اليوم',
          action: 'تدبّرها',
          onTap: () => goTab(3),
        ),
        const _AyahCard(),
        _SectionHeader(
          title: 'حديث اليوم',
          action: 'ركن السنة',
          onTap: () => goTab(2),
        ),
        const _HadithCard(),
        _SectionHeader(
          title: 'عمل الصدقة اليوم',
          action: 'اللوحة',
          onTap: () => goTab(4),
        ),
        const _DeedsCard(),
        const _SectionHeader(title: 'المسبحة'),
        _TasbihCard(count: tasbih),
      ],
    );
  }
}

class _WirdCard extends StatelessWidget {
  final SurahInfo surah;
  final bool hasHistory;
  final VoidCallback onContinue;
  final VoidCallback onOpenList;

  const _WirdCard({
    required this.surah,
    required this.hasHistory,
    required this.onContinue,
    required this.onOpenList,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final progress = surah.number / 114;

    return Card(
      color: scheme.primaryContainer.withValues(alpha: 0.45),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'ورد اليوم',
              style: TextStyle(
                color: scheme.outline,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                SizedBox(
                  width: 62,
                  height: 62,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 62,
                        height: 62,
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 6,
                          backgroundColor: scheme.surfaceContainerHighest,
                        ),
                      ),
                      Text(
                        '${toArabicDigits((progress * 100).round())}٪',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'سورة ${surah.name}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        hasHistory
                            ? 'آخر سورة فتحتها · موضعك في المصحف'
                            : 'ابدأ وردك من سورة الفاتحة',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: onContinue,
                    child: Text(
                      hasHistory ? 'تابع من حيث وقفت' : 'ابدأ القراءة',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onOpenList,
                    child: const Text('فهرس السور'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String value;
  final String label;

  const _StatBox({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          child: Column(
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onTap;

  const _SectionHeader({required this.title, this.action, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 16, 2, 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          if (action != null)
            TextButton(onPressed: onTap, child: Text(action!)),
        ],
      ),
    );
  }
}

class _AyahCard extends StatelessWidget {
  const _AyahCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'وَمَا تُقَدِّمُوا۟ لِأَنفُسِكُم مِّنْ خَيْرٍ تَجِدُوهُ عِندَ ٱللَّهِ',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 21, height: 2.1),
            ),
            const SizedBox(height: 6),
            Text(
              'البقرة: ١١٠ · رواية حفص عن عاصم',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _HadithCard extends StatelessWidget {
  const _HadithCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    'صحيح · رواه مسلم',
                    style: TextStyle(
                      color: scheme.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  'مسلم ١٦٣١',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              '«إِذَا مَاتَ الإِنْسَانُ انْقَطَعَ عَنْهُ عَمَلُهُ إِلَّا مِنْ ثَلَاثَةٍ: '
              'إِلَّا مِنْ صَدَقَةٍ جَارِيَةٍ، أَوْ عِلْمٍ يُنْتَفَعُ بِهِ، '
              'أَوْ وَلَدٍ صَالِحٍ يَدْعُو لَهُ»',
              textAlign: TextAlign.justify,
              style: TextStyle(fontSize: 17, height: 2),
            ),
            const SizedBox(height: 6),
            Text(
              'عن أبي هريرة رضي الله عنه',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _DeedsCard extends ConsumerWidget {
  const _DeedsCard();

  static const _deeds = [
    ('إطعام مسكين', 'مُهداة إلى الوالدين'),
    ('الدعاء للوالدين', 'دعاء مأثور بضغطة واحدة'),
    ('نشر علم نافع', 'شارك آية أو حديثاً صحيحاً'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final done = ref.watch(doneDeedsProvider);

    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < _deeds.length; i++)
            CheckboxListTile(
              value: done.contains(i),
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(_deeds[i].$1),
              subtitle: Text(_deeds[i].$2),
              onChanged: (checked) {
                final next = {...done};
                if (checked == true) {
                  next.add(i);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تقبّل الله، سُجّل العمل')),
                  );
                } else {
                  next.remove(i);
                }
                ref.read(doneDeedsProvider.notifier).state = next;
              },
            ),
        ],
      ),
    );
  }
}

class _TasbihCard extends ConsumerWidget {
  final int count;

  const _TasbihCard({required this.count});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('سبحان الله وبحمده'),
            const SizedBox(height: 4),
            Text(
              '$count',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            Text(
              'الهدف اليوم: ١٠٠',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (count / 100).clamp(0, 1).toDouble(),
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      final next = count + 1;
                      ref.read(tasbihProvider.notifier).state = next;
                      if (next == 33 || next == 100) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'بلغت ${toArabicDigits(next)} · تقبّل الله',
                            ),
                          ),
                        );
                      }
                    },
                    child: const Text('سبّح'),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton(
                  onPressed: () =>
                      ref.read(tasbihProvider.notifier).state = 0,
                  child: const Text('تصفير'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
