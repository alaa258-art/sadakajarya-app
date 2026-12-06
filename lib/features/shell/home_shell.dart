import '../settings/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app.dart';
import '../../app/navigation.dart';
import '../home/home_screen.dart';
import '../quran/quran_screen.dart';
import '../sadaqah/sadaqah_screen.dart';
import '../sunnah/sunnah_adhkar_screen.dart';
import '../tadabbur/tadabbur_screen.dart';

class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  static const _titles = [
    'صدقة جارية',
    'القرآن الكريم',
    'السنة والأذكار',
    'التدبر اليومي',
    'الصدقة الجارية',
  ];

  static const _pages = [
    HomeScreen(),
    QuranScreen(),
    SunnahAdhkarScreen(),
    TadabburScreen(),
    SadaqahScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(tabIndexProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[index]),
        actions: [
          IconButton(
            tooltip: 'الإعدادات',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const SettingsScreen(),
              ),
            ),
          ),
          IconButton(
            tooltip: 'الوضع الليلي',
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
            onPressed: () =>
                ref.read(themeModeProvider.notifier).state =
                    isDark ? ThemeMode.light : ThemeMode.dark,
          ),
        ],
      ),
      body: IndexedStack(index: index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) {
          if (i == 0) {
            ref.invalidate(lastSurahProvider);
          }
          ref.read(tabIndexProvider.notifier).state = i;
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'القرآن',
          ),
          NavigationDestination(
            icon: Icon(Icons.verified_outlined),
            selectedIcon: Icon(Icons.verified),
            label: 'السنة',
          ),
          NavigationDestination(
            icon: Icon(Icons.lightbulb_outline),
            selectedIcon: Icon(Icons.lightbulb),
            label: 'التدبر',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline),
            selectedIcon: Icon(Icons.favorite),
            label: 'الصدقة',
          ),
        ],
      ),
    );
  }
}
