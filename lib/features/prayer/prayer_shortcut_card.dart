import 'package:flutter/material.dart';

import 'prayer_page.dart';

class PrayerShortcutCard extends StatelessWidget {
  const PrayerShortcutCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      color: colors.primaryContainer,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: CircleAvatar(
          backgroundColor: colors.primary,
          child: Icon(Icons.access_time_filled, color: colors.onPrimary),
        ),
        title: const Text(
          'مواقيت الصلاة والقبلة',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: const Text('مواعيد الصلاة واتجاه القبلة حسب مدينتك'),
        trailing: const Icon(Icons.chevron_left),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const PrayerPage()),
          );
        },
      ),
    );
  }
}
