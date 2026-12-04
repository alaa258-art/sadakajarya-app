import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sadaqah_store.dart';

String _arabicDigits(int number) {
  const digits = '٠١٢٣٤٥٦٧٨٩';
  return number
      .toString()
      .split('')
      .map((c) => digits[int.parse(c)])
      .join();
}

class SadaqahDeed {
  final String title;
  final String subtitle;
  final int points;

  const SadaqahDeed(this.title, this.subtitle, this.points);
}

const _deeds = <SadaqahDeed>[
  SadaqahDeed('نشر علم نافع', 'شارك آية أو حديثاً صحيحاً', 3),
  SadaqahDeed('إطعام مسكين', 'عبر جمعية موثوقة', 5),
  SadaqahDeed('الدعاء لميت', 'دعاء مأثور جاهز', 2),
  SadaqahDeed('سقيا ماء', 'المساهمة في حفر بئر', 4),
  SadaqahDeed('إماطة الأذى', 'أزل ما يؤذي المارة', 2),
  SadaqahDeed('كفالة يتيم', 'كفالة شهرية أو جزء منها', 6),
];

class SadaqahScreen extends ConsumerWidget {
  const SadaqahScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(sadaqahProvider);
    final notifier = ref.read(sadaqahProvider.notifier);
    final progress =
        (state.monthCount / state.monthlyGoal).clamp(0, 1).toDouble();

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 28),
      children: [
        _GoalCard(
          state: state,
          progress: progress,
          onEditGoal: () => _editGoal(context, ref),
          onEditDedicatee: () => _editDedicatee(context, ref),
        ),
        const _Header('أعمال اليوم'),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              for (final deed in _deeds)
                CheckboxListTile(
                  value: notifier.isDoneToday(deed.title),
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(deed.title),
                  subtitle: Text(
                    '${deed.subtitle} · ${_arabicDigits(deed.points)} نقاط',
                  ),
                  onChanged: (_) {
                    notifier.toggleDeed(deed.title);
                    if (notifier.isDoneToday(deed.title)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تقبّل الله، سُجّل العمل'),
                        ),
                      );
                    }
                  },
                ),
            ],
          ),
        ),
        const _Header('سجل الإهداء'),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'إجمالي الأعمال المسجلة: ${_arabicDigits(state.totalCount)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  'كل عمل تسجّله يُحفظ على جهازك باسم من أهديته له، '
                  'ويبقى محفوظاً بعد إغلاق التطبيق.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'التطبيق لا يجمع أموالاً. الأعمال التي تحتاج مالاً '
          'تُنفَّذ عبر جهة خيرية مرخّصة خارج التطبيق.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Future<void> _editGoal(BuildContext context, WidgetRef ref) async {
    final state = ref.read(sadaqahProvider);
    final controller =
        TextEditingController(text: state.monthlyGoal.toString());

    final result = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('هدف الصدقة الشهري'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'عدد الأعمال في الشهر',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              final value = int.tryParse(controller.text) ?? state.monthlyGoal;
              Navigator.pop(context, value.clamp(1, 1000));
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );

    if (result != null) {
      ref.read(sadaqahProvider.notifier).setGoal(result);
    }
  }

  Future<void> _editDedicatee(BuildContext context, WidgetRef ref) async {
    final state = ref.read(sadaqahProvider);
    final controller = TextEditingController(text: state.dedicatee);

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('الإهداء'),
        content: TextField(
          controller: controller,
          textDirection: TextDirection.rtl,
          decoration: const InputDecoration(
            labelText: 'اسم من تُهدي إليه الأعمال',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      ref.read(sadaqahProvider.notifier).setDedicatee(result);
    }
  }
}

class _GoalCard extends StatelessWidget {
  final SadaqahState state;
  final double progress;
  final VoidCallback onEditGoal;
  final VoidCallback onEditDedicatee;

  const _GoalCard({
    required this.state,
    required this.progress,
    required this.onEditGoal,
    required this.onEditDedicatee,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      color: scheme.primaryContainer.withValues(alpha: 0.45),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'هدف الصدقة الشهري',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  tooltip: 'تعديل الهدف',
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: onEditGoal,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${_arabicDigits(state.monthCount)} من '
              '${_arabicDigits(state.monthlyGoal)} عملاً '
              '· ${_arabicDigits((progress * 100).round())}٪',
              style: const TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: onEditDedicatee,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    const Icon(Icons.card_giftcard_outlined, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'مُهداة إلى: ${state.dedicatee}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    const Icon(Icons.edit_outlined, size: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String title;

  const _Header(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 16, 2, 6),
      child: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
      ),
    );
  }
}
