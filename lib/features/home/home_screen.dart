import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/section_card.dart';

final tasbihProvider = StateProvider<int>((ref) => 0);

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(tasbihProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
      children: [
        SectionCard(
          label: 'ورد اليوم',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('سورة الملك · الصفحة ٥٦٢',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: const LinearProgressIndicator(value: 0.65, minHeight: 8),
              ),
              const SizedBox(height: 8),
              Text('٦٥٪ · بقي لك وجه واحد',
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        SectionCard(
          label: 'آية اليوم',
          child: Column(
            children: [
              const Text(
                'وَمَا تُقَدِّمُوا لِأَنفُسِكُم مِّنْ خَيْرٍ تَجِدُوهُ عِندَ اللَّهِ',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, height: 2.1),
              ),
              const SizedBox(height: 8),
              Text('البقرة: ١١٠',
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        SectionCard(
          label: 'المسبحة',
          child: Column(
            children: [
              const Text('سبحان الله وبحمده'),
              const SizedBox(height: 6),
              Text('$count',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      )),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () =>
                          ref.read(tasbihProvider.notifier).state = count + 1,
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
      ],
    );
  }
}
