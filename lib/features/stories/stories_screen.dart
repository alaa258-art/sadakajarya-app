import 'package:flutter/material.dart';

import '../../app/arabic_digits.dart';
import '../quran/quran_reader_screen.dart';
import '../quran/surah_data.dart';
import 'prophet_stories.dart';
import 'story_models.dart';
import 'surah_stories.dart';

class StoriesScreen extends StatefulWidget {
  final int initialTab;

  const StoriesScreen({super.key, this.initialTab = 0});

  @override
  State<StoriesScreen> createState() => _StoriesScreenState();
}

class _StoriesScreenState extends State<StoriesScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 1),
    );
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<Story> _storiesFor(int tab) => tab == 0 ? prophetStories : surahStories;

  List<Story> _filtered(int tab) {
    final query = _query.trim();
    final list = _storiesFor(tab);
    if (query.isEmpty) {
      return list;
    }
    return list
        .where(
          (story) =>
              story.title.contains(query) || story.subtitle.contains(query),
        )
        .toList(growable: false);
  }

  void _openStory(Story story) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StoryDetailScreen(story: story),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('قصص الأنبياء والسور')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(
                hintText: 'ابحث في القصص',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'قصص الأنبياء'),
              Tab(text: 'قصص السور'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                for (var tab = 0; tab < 2; tab++)
                  _StoryList(
                    stories: _filtered(tab),
                    onOpen: _openStory,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StoryList extends StatelessWidget {
  final List<Story> stories;
  final ValueChanged<Story> onOpen;

  const _StoryList({
    required this.stories,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    if (stories.isEmpty) {
      return const Center(child: Text('لا توجد قصص مطابقة للبحث.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
      itemCount: stories.length,
      separatorBuilder: (_, __) => const SizedBox(height: 6),
      itemBuilder: (context, index) {
        final story = stories[index];
        return Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            leading: CircleAvatar(
              child: Text(arabicDigits(index + 1)),
            ),
            title: Text(
              story.title,
              style: const TextStyle(
                fontFamily: 'Amiri',
                fontWeight: FontWeight.bold,
                fontSize: 19,
              ),
            ),
            subtitle: Text(story.subtitle),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => onOpen(story),
          ),
        );
      },
    );
  }
}

class StoryDetailScreen extends StatelessWidget {
  final Story story;

  const StoryDetailScreen({super.key, required this.story});

  Future<void> _openReference(BuildContext context, VerseRef ref) async {
    final surah = surahs[ref.surah - 1];
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => QuranReaderScreen(
          surah: surah,
          initialAyah: ref.ayah,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(story.title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        children: [
          Card(
            color: scheme.primaryContainer.withValues(alpha: 0.45),
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    story.title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontFamily: 'Amiri',
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    story.subtitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          for (final paragraph in story.paragraphs) ...[
            Text(
              paragraph,
              textAlign: TextAlign.justify,
              style: const TextStyle(height: 2.0, fontSize: 16),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 4),
          Text(
            'مراجع من القرآن الكريم (اضغط لفتح الآية في المصحف)',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final ref in story.references)
                ActionChip(
                  label: Text(
                    'سورة ${surahs[ref.surah - 1].name}: ${arabicDigits(ref.ayah)}',
                  ),
                  onPressed: () => _openReference(context, ref),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                '${story.sourceNote} يُراجع كل مرجع بفتح الآية من المصحف، '
                'ولا تُضاف تفاصيل غير مذكورة في القرآن.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      height: 1.8,
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
