import 'package:flutter/material.dart';

import '../adhkar/adhkar_screen.dart';
import 'hadith_search_screen.dart';
import 'sunnah_screen.dart';

class SunnahAdhkarScreen extends StatelessWidget {
  const SunnahAdhkarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Material(
            child: TabBar(
              tabs: [
                Tab(icon: Icon(Icons.verified_outlined), text: 'الأحاديث'),
                Tab(icon: Icon(Icons.manage_search), text: 'البحث'),
                Tab(icon: Icon(Icons.self_improvement_outlined), text: 'الأذكار'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                SunnahScreen(),
                HadithSearchScreen(),
                AdhkarScreen(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
