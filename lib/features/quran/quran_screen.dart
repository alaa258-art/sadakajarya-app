import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'quran_reader_screen.dart';
import 'surah_data.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  int? _lastSurah;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadLastSurah();
  }

  Future<void> _loadLastSurah() async {
    final preferences = await SharedPreferences.getInstance();

    if (!mounted) {
      return;
    }

    setState(() {
      _lastSurah = preferences.getInt('last_surah');
    });
  }

  Future<void> _openSurah(SurahInfo surah) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuranReaderScreen(surah: surah),
      ),
    );

    await _loadLastSurah();
  }

  @override
  Widget build(BuildContext context) {
    final filteredSurahs = surahs.where((surah) {
      final query = _query.trim();

      if (query.isEmpty) {
        return true;
      }

      return surah.name.contains(query) ||
          surah.number.toString() == query;
    }).toList(growable: false);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
          child: TextField(
            onChanged: (value) {
              setState(() {
                _query = value;
              });
            },
            textDirection: TextDirection.rtl,
            decoration: InputDecoration(
              hintText: 'ابحث باسم السورة أو رقمها',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        if (_lastSurah != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
            child: Card(
              child: ListTile(
                leading: const Icon(Icons.bookmark),
                title: const Text('تابع من حيث توقفت'),
                subtitle: Text(
                  'سورة ${surahs[_lastSurah! - 1].name}',
                ),
                trailing: const Icon(Icons.arrow_back_ios_new),
                onTap: () => _openSurah(surahs[_lastSurah! - 1]),
              ),
            ),
          ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
            itemCount: filteredSurahs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 4),
            itemBuilder: (context, index) {
              final surah = filteredSurahs[index];

              return Card(
                margin: EdgeInsets.zero,
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(_arabicNumber(surah.number)),
                  ),
                  title: Text(
                    'سورة ${surah.name}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    '${_arabicNumber(surah.ayahCount)} آية',
                  ),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () => _openSurah(surah),
                ),
              );
            },
          ),
        ),
      ],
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
