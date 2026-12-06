import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({super.key});

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen> {
  late Future<List<AdhkarCategory>> _future;
  int _selectedCategory = 0;

  @override
  void initState() {
    super.initState();
    _future = _loadAdhkar();
  }

  Future<List<AdhkarCategory>> _loadAdhkar() async {
    final raw = await rootBundle.loadString('assets/adhkar/hisn_almuslim.json');
    final data = jsonDecode(raw) as List<dynamic>;

    return data
        .map(
          (category) => AdhkarCategory.fromJson(
            category as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<AdhkarCategory>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return _ErrorCard(message: snapshot.error.toString());
        }

        final categories = snapshot.data ?? const <AdhkarCategory>[];

        if (categories.isEmpty) {
          return const Center(child: Text('لا توجد أذكار حالياً'));
        }

        final selected = categories[_selectedCategory];

        return Column(
          children: [
            SizedBox(
              height: 56,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                itemBuilder: (context, index) {
                  return ChoiceChip(
                    label: Text(categories[index].title),
                    selected: _selectedCategory == index,
                    onSelected: (_) {
                      setState(() {
                        _selectedCategory = index;
                      });
                    },
                  );
                },
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemCount: categories.length,
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 28),
                children: [
                  _IntroCard(category: selected),
                  const SizedBox(height: 12),
                  for (final item in selected.items) _DhikrCard(item: item),
                  const SizedBox(height: 8),
                  Text(
                    'هذه نسخة أولى من مختارات حصن المسلم، وسيتم توسيعها بعد المراجعة.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          height: 1.7,
                        ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class AdhkarCategory {
  final String title;
  final List<DhikrItem> items;

  const AdhkarCategory({
    required this.title,
    required this.items,
  });

  factory AdhkarCategory.fromJson(Map<String, dynamic> json) {
    final items = (json['items'] as List<dynamic>)
        .map(
          (item) => DhikrItem.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList();

    return AdhkarCategory(
      title: json['category'] as String,
      items: items,
    );
  }
}

class DhikrItem {
  final String text;
  final int count;
  final String source;

  const DhikrItem({
    required this.text,
    required this.count,
    required this.source,
  });

  factory DhikrItem.fromJson(Map<String, dynamic> json) {
    return DhikrItem(
      text: json['text'] as String,
      count: json['count'] as int,
      source: json['source'] as String,
    );
  }
}

class _IntroCard extends StatelessWidget {
  final AdhkarCategory category;

  const _IntroCard({required this.category});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              category.title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              'اقرأ الأذكار بتأنٍّ، واضغط على بطاقة الذكر لنسخه ومشاركته.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.7,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DhikrCard extends StatefulWidget {
  final DhikrItem item;

  const _DhikrCard({required this.item});

  @override
  State<_DhikrCard> createState() => _DhikrCardState();
}

class _DhikrCardState extends State<_DhikrCard> {
  int _done = 0;

  void _increase() {
    if (_done < widget.item.count) {
      setState(() {
        _done++;
      });
    }
  }

  void _reset() {
    setState(() {
      _done = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isComplete = _done >= widget.item.count;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: _increase,
        onLongPress: () async {
          await Clipboard.setData(ClipboardData(text: widget.item.text));

          if (!context.mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم نسخ الذكر')),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.item.text,
                textAlign: TextAlign.justify,
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 22,
                  height: 2.0,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Chip(
                    avatar: const Icon(Icons.repeat, size: 18),
                    label: Text('التكرار: ${_arabicNumber(widget.item.count)}'),
                  ),
                  Chip(
                    avatar: Icon(
                      isComplete
                          ? Icons.check_circle
                          : Icons.touch_app_outlined,
                      size: 18,
                    ),
                    label: Text(
                      isComplete
                          ? 'اكتمل'
                          : '${_arabicNumber(_done)} / ${_arabicNumber(widget.item.count)}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                widget.item.source,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (_done > 0) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _reset,
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('إعادة'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _arabicNumber(int number) {
    const digits = '٠١٢٣٤٥٦٧٨٩';

    return number
        .toString()
        .split('')
        .map((character) => digits[int.parse(character)])
        .join();
  }
}

class _ErrorCard extends StatelessWidget {
  final String message;

  const _ErrorCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Card(
        margin: const EdgeInsets.all(18),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Text(
            'تعذر تحميل الأذكار:\n$message',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
