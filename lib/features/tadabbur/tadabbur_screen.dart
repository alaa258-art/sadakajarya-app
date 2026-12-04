import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'tadabbur_store.dart';

String _arabicDigits(int number) {
  const digits = '٠١٢٣٤٥٦٧٨٩';
  return number
      .toString()
      .split('')
      .map((c) => digits[int.parse(c)])
      .join();
}

class TadabburScreen extends ConsumerStatefulWidget {
  const TadabburScreen({super.key});

  @override
  ConsumerState<TadabburScreen> createState() => _TadabburScreenState();
}

class _TadabburScreenState extends ConsumerState<TadabburScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _saveNote(DailyAyah ayah) {
    final body = _controller.text.trim();

    if (body.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اكتب تأمّلك أولاً قبل الحفظ')),
      );
      return;
    }

    ref.read(tadabburProvider.notifier).addNote(
          reference: ayah.reference,
          ayahText: ayah.text,
          body: body,
        );

    _controller.clear();
    FocusScope.of(context).unfocus();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('حُفظ تدبّرك على جهازك')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ayah = ayahOfDay();
    final notes = ref.watch(tadabburProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 28),
      children: [
        _AyahCard(ayah: ayah),
        const _Header('التفسير المختصر'),
        _TextCard(
          body: ayah.tafsir,
          footer: 'مقتبس من: تيسير الكريم الرحمن للسعدي',
        ),
        const _Header('العبرة العملية اليوم'),
        _TextCard(body: ayah.lesson),
        const _Header('تدبّري الشخصي'),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _controller,
                  maxLines: 5,
                  textDirection: TextDirection.rtl,
                  decoration: const InputDecoration(
                    hintText:
                        'ماذا لمس قلبك في هذه الآية؟ وماذا ستغيّر اليوم؟',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'ملاحظتك خاصة بك، تُحفظ على جهازك وحده، '
                  'وليست تفسيراً معتمداً.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: () => _saveNote(ayah),
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('حفظ التدبر'),
                ),
              ],
            ),
          ),
        ),
        _Header('تدبّراتي السابقة (${_arabicDigits(notes.length)})'),
        if (notes.isEmpty)
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'لم تكتب تدبّراً بعد. ابدأ بتأمل قصير في آية اليوم.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          )
        else
          for (final note in notes) _NoteCard(note: note),
      ],
    );
  }
}

class _AyahCard extends StatelessWidget {
  final DailyAyah ayah;

  const _AyahCard({required this.ayah});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      color: scheme.primaryContainer.withValues(alpha: 0.45),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Text(
              'آية اليوم للتدبر',
              style: TextStyle(
                color: scheme.outline,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              ayah.text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 21, height: 2.15),
            ),
            const SizedBox(height: 10),
            Text(
              ayah.reference,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _TextCard extends StatelessWidget {
  final String body;
  final String? footer;

  const _TextCard({required this.body, this.footer});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              body,
              textAlign: TextAlign.justify,
              style: const TextStyle(height: 1.95),
            ),
            if (footer != null) ...[
              const SizedBox(height: 8),
              Text(
                footer!,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NoteCard extends ConsumerWidget {
  final TadabburNote note;

  const _NoteCard({required this.note});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = note.createdAt;
    final dateLabel =
        '${_arabicDigits(date.year)}/${_arabicDigits(date.month)}/${_arabicDigits(date.day)}';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    note.reference,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
                Text(
                  dateLabel,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                IconButton(
                  tooltip: 'حذف التدبر',
                  icon: const Icon(Icons.delete_outline, size: 20),
                  onPressed: () => _confirmDelete(context, ref),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              note.body,
              textAlign: TextAlign.justify,
              style: const TextStyle(height: 1.9),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف التدبر'),
        content: const Text('هل تريد حذف هذا التأمل نهائياً؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      ref.read(tadabburProvider.notifier).deleteNote(note.id);
    }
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
