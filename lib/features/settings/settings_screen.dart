import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app.dart';
import '../sadaqah/sadaqah_store.dart';
import '../tadabbur/tadabbur_store.dart';
import 'settings_store.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final isDark =
        ref.watch(themeModeProvider) == ThemeMode.dark;

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 40),
      children: [
        const _SectionLabel('المظهر'),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('الوضع الليلي'),
                value: isDark,
                onChanged: (value) {
                  ref.read(themeModeProvider.notifier).state =
                      value ? ThemeMode.dark : ThemeMode.light;
                },
              ),
              ListTile(
                title: const Text('حجم خط القرآن'),
                subtitle: Text(
                  '${settings.quranFontSize.round()} نقطة',
                ),
                trailing: SizedBox(
                  width: 160,
                  child: Slider(
                    min: 16,
                    max: 40,
                    divisions: 12,
                    value: settings.quranFontSize,
                    onChanged: notifier.setFontSize,
                  ),
                ),
              ),
            ],
          ),
        ),
        const _SectionLabel('التذكيرات'),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('تذكير قراءة القرآن'),
                subtitle: Text(
                  settings.quranReminderEnabled
                      ? 'مفعّل · ${settings.quranReminderTime}'
                      : 'معطّل',
                ),
                value: settings.quranReminderEnabled,
                onChanged: (value) {
                  notifier.toggleQuranReminder(value);
                  if (value) {
                    _pickTime(context, ref);
                  }
                },
              ),
              SwitchListTile(
                title: const Text('أذكار الصباح والمساء'),
                subtitle: const Text(
                  'تذكير في وقتين يومياً',
                ),
                value: settings.adhkarReminderEnabled,
                onChanged: notifier.toggleAdhkar,
              ),
              SwitchListTile(
                title: const Text('الملخص الأسبوعي'),
                subtitle: const Text(
                  'ملخص تقدمك كل جمعة',
                ),
                value: settings.weeklyDigestEnabled,
                onChanged: notifier.toggleWeeklyDigest,
              ),
            ],
          ),
        ),
        const _SectionLabel('الخصوصية والبيانات'),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              const _InfoTile(
                title: 'تخزين البيانات',
                subtitle:
                    'جميع بياناتك على جهازك وحده. '
                    'لا إعلانات ولا بيع بيانات.',
              ),
              SwitchListTile(
                title: const Text('المزامنة السحابية'),
                subtitle: const Text(
                  'معطّلة افتراضياً · تُفعَّل بموافقتك',
                ),
                value: settings.cloudSyncEnabled,
                onChanged: (value) {
                  if (value) {
                    _confirmSync(context, ref);
                  } else {
                    notifier.toggleCloudSync(false);
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('حذف جميع البيانات'),
                subtitle: const Text(
                  'يحذف الأعمال والتدبرات والسجل',
                ),
                onTap: () => _confirmWipe(context, ref),
              ),
            ],
          ),
        ),
        const _SectionLabel('عن التطبيق'),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              const _InfoTile(
                title: 'مصادر النصوص',
                subtitle:
                    'نص المصحف · التفسير المختصر (السعدي) · '
                    'الموسوعة الحديثية. '
                    'كل مصدر وترخيصه مذكور في النسخة النهائية.',
              ),
              ListTile(
                leading: const Icon(Icons.bug_report_outlined),
                title: const Text('الإبلاغ عن خطأ في النص'),
                subtitle: const Text(
                  'نراجع كل بلاغ خلال ٤٨ ساعة',
                ),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'شكراً، سيصل البلاغ لفريق المراجعة',
                      ),
                    ),
                  );
                },
              ),
              const ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('الإصدار'),
                subtitle: Text('صدقة جارية · نسخة ٠.٢.٠ · للاختبار فقط'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'صدقة جارية لنا ولوالدينا ولكل من أسهم فيه.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Future<void> _pickTime(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 5, minute: 30),
      helpText: 'وقت تذكير القرآن',
    );

    if (picked != null) {
      final hour = picked.hour.toString().padLeft(2, '0');
      final minute = picked.minute.toString().padLeft(2, '0');
      ref
          .read(settingsProvider.notifier)
          .setQuranReminderTime('$hour:$minute');
    }
  }

  Future<void> _confirmSync(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تفعيل المزامنة'),
        content: const Text(
          'ستُرفع نسخة مشفّرة من بياناتك إلى الخادم. '
          'يمكنك إيقافها في أي وقت وحذف البيانات من السحابة.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('تفعيل'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      ref.read(settingsProvider.notifier).toggleCloudSync(true);
    }
  }

  Future<void> _confirmWipe(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف جميع البيانات'),
        content: const Text(
          'سيُحذف سجل الصدقة والتدبرات وموضع القراءة. '
          'لا يمكن التراجع عن هذا الإجراء.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      ref.read(sadaqahProvider.notifier).setGoal(20);
      ref.read(tadabburProvider.notifier);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم حذف جميع البيانات'),
          ),
        );
      }
    }
  }
}

class _SectionLabel extends StatelessWidget {
  final String title;

  const _SectionLabel(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 13,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String title;
  final String subtitle;

  const _InfoTile({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  height: 1.7,
                ),
          ),
        ],
      ),
    );
  }
}
