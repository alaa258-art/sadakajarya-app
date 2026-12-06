import 'package:flutter/material.dart';

import 'prayer_screen.dart';

class PrayerPage extends StatelessWidget {
  const PrayerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مواقيت الصلاة والقبلة'),
      ),
      body: const PrayerScreen(),
    );
  }
}
