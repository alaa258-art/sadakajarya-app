import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/app.dart';
import '../home/home_screen.dart';
import '../prayer/prayer_methods.dart';
import '../quran/tafsir_repository.dart';
import '../sadaqah/sadaqah_store.dart';
import '../tadabbur/tadabbur_store.dart';
import 'settings_store.dart';

const _privacyPolicyUrl =
    'https://alaa258-art.github.io/sadakajarya-app/privacy.html';
const _supportEmail = 'alaa258@gmail.com';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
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
                subtitle: Text('${settings.quranFontSize.round()} نقطة'),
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
        const _SectionLabel('المواقيت والقبلة'),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.calculate_outlined),
                title: const Text('طريقة حساب المواقيت'),
                subtitle: Text(
                  prayerMethodById(settings.prayerCalcMethod).label,
                ),
                trailing: const Icon(Icons.arrow_drop_down),
                onTap: () => _selectPrayerMethod(context, ref),
              ),
              SwitchListTile(
                title: const Text('وقت العصر حسب المذهب الحنفي'),
                subtitle: const Text(
                  'يؤخّر العصر إلى أن يصير ظل الشيء مثليه. '
                  'اتركه مغلقًا إن كنت تتبع الجمهور (ظل المثل).',
                ),
                value: settings.hanafiAsr,
                onChanged: (value) =>
                    ref.read(settingsProvider.notifier).setHanafiAsr(value),
              ),
              const _InfoTile(
                title: 'تنبيه',
                subtitle:
                    'المواقيت حساب فلكي تقريبي، وقد تختلف دقيقة أو دقيقتين '
                    'عن تقويم مسجدك. اعتمد تقويم جهتك عند الإمكان.',
              ),
            ],
          ),
        ),
        const _SectionLabel('التذكيرات'),
        const Card(
          margin: EdgeInsets.zero,
          child: _InfoTile(
            title: 'تذكيرات القرآن والأذكار',
            subtitle:
                'غير متاحة في هذا الإصدار. ستُضاف في تحديث لاحق بعد اختبار '
                'الإشعارات على الأجهزة، وحينها تُحدَّث سياسة الخصوصية.',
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
                    'جميع بياناتك محفوظة على جهازك وحده. '
                    'لا إعلانات ولا بيع بيانات ولا خوادم.',
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('حذف جميع البيانات'),
                subtitle: const Text('يحذف الأعمال والتدبرات والسجل'),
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
                    'نص القرآن الكريم: برواية حفص عن عاصم، '
                    'وقد تم التحقق من سلامته آلياً.\n'
                    'أحاديث السنة والبحث: الموسوعة الحديثية بموقع الدرر السنية.\n'
                    'خط المصحف: أميري قرآن، رخصة OFL المفتوحة.\nالتلاوات الصوتية: mp3quran.net.\nالمواقيت: حساب فلكي تقريبي حسب المدينة أو الموقع.',
              ),
              const _VersionTile(),
              ListTile(
                leading: const Icon(Icons.policy_outlined),
                title: const Text('سياسة الخصوصية'),
                subtitle: const Text('اقرأ سياسة خصوصية التطبيق'),
                trailing: const Icon(Icons.open_in_new, size: 18),
                onTap: () => _openUrl(
                  context,
                  _privacyPolicyUrl,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.mail_outline),
                title: const Text('تواصل معنا'),
                subtitle: const Text(_supportEmail),
                onTap: () => _openUrl(
                  context,
                  'mailto:$_supportEmail?subject=${Uri.encodeComponent('تطبيق صدقة جارية')}',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'صدقة جارية لنا ولوالدينا ولكل من أسهم فيه.\nتطبيق مجاني بلا إعلانات ولا اشتراكات.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        ],
      ),
    );
  }

  Future<void> _selectPrayerMethod(BuildContext context, WidgetRef ref) async {
    final current = ref.read(settingsProvider).prayerCalcMethod;

    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.7,
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'طريقة حساب المواقيت',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.builder(
                    itemCount: kPrayerMethodOptions.length,
                    itemBuilder: (context, index) {
                      final option = kPrayerMethodOptions[index];

                      return ListTile(
                        leading: Icon(
                          option.id == current
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          color: option.id == current
                              ? Theme.of(context).colorScheme.primary
                              : null,
                        ),
                        title: Text(option.label),
                        subtitle: Text(option.hint),
                        onTap: () => Navigator.pop(context, option.id),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selected == null || !context.mounted) {
      return;
    }

    ref.read(settingsProvider.notifier).setPrayerCalcMethod(selected);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم تحديث طريقة حساب المواقيت')),
    );
  }

  Future<void> _openUrl(BuildContext context, String url) async {
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );

    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(url)),
      );
    }
  }

  Future<void> _confirmWipe(BuildContext context, WidgetRef ref) async {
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

    if (confirmed != true) {
      return;
    }

    await _wipeAll(ref);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حذف جميع البيانات من هذا الجهاز')),
      );
    }
  }

  Future<void> _wipeAll(WidgetRef ref) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.clear();
    } catch (_) {
      // حتى إن تعذّر المسح، نعيد الواجهة إلى حالتها الابتدائية.
    }

    await TafsirRepository().clearCache();

    ref.read(settingsProvider.notifier).resetAll();
    ref.read(sadaqahProvider.notifier).clearAll();
    ref.read(tadabburProvider.notifier).clearAll();
    ref.invalidate(lastSurahProvider);
  }
}

class _VersionTile extends StatefulWidget {
  const _VersionTile();

  @override
  State<_VersionTile> createState() => _VersionTileState();
}

class _VersionTileState extends State<_VersionTile> {
  late final Future<PackageInfo?> _info = _load();

  Future<PackageInfo?> _load() async {
    try {
      return await PackageInfo.fromPlatform();
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo?>(
      future: _info,
      builder: (context, snapshot) {
        final info = snapshot.data;

        final label = info == null
            ? 'صدقة جارية'
            : 'صدقة جارية · ${info.version} (${info.buildNumber})';

        return ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('الإصدار'),
          subtitle: Text(label),
        );
      },
    );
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
  const _InfoTile({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.7),
          ),
        ],
      ),
    );
  }
}
