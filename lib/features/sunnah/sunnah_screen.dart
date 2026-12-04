import 'package:flutter/material.dart';

enum HadithGrade {
  sahih,
  notAuthentic,
}

class HadithEntry {
  final String text;
  final HadithGrade grade;
  final String gradeLabel;
  final String source;
  final String narrator;
  final String explanation;

  const HadithEntry({
    required this.text,
    required this.grade,
    required this.gradeLabel,
    required this.source,
    required this.narrator,
    required this.explanation,
  });
}

const hadithDatabase = <HadithEntry>[
  HadithEntry(
    text: 'إنما الأعمال بالنيات وإنما لكل امرئ ما نوى',
    grade: HadithGrade.sahih,
    gradeLabel: 'صحيح · متفق عليه',
    source: 'البخاري ١ · مسلم ١٩٠٧',
    narrator: 'عن عمر بن الخطاب رضي الله عنه',
    explanation:
        'صلاح العمل وقبوله مرتبطان بالنية، ولكل إنسان ما قصده بعمله.',
  ),
  HadithEntry(
    text: 'من دل على خير فله مثل أجر فاعله',
    grade: HadithGrade.sahih,
    gradeLabel: 'صحيح · رواه مسلم',
    source: 'مسلم ١٨٩٣',
    narrator: 'عن أبي مسعود الأنصاري رضي الله عنه',
    explanation:
        'من أرشد غيره إلى عمل صالح كان له مثل أجر من عمل به.',
  ),
  HadithEntry(
    text:
        'إذا مات الإنسان انقطع عنه عمله إلا من ثلاثة صدقة جارية أو علم ينتفع به أو ولد صالح يدعو له',
    grade: HadithGrade.sahih,
    gradeLabel: 'صحيح · رواه مسلم',
    source: 'مسلم ١٦٣١',
    narrator: 'عن أبي هريرة رضي الله عنه',
    explanation:
        'يبقى أثر هذه الأعمال بعد وفاة صاحبها، وينتفع بها الناس ويدوم نفعها.',
  ),
  HadithEntry(
    text: 'الطهور شطر الإيمان',
    grade: HadithGrade.sahih,
    gradeLabel: 'صحيح · رواه مسلم',
    source: 'مسلم ٢٢٣',
    narrator: 'عن أبي مالك الأشعري رضي الله عنه',
    explanation:
        'هذا هو اللفظ الثابت، أما عبارة «النظافة من الإيمان» فلا تثبت بهذا اللفظ.',
  ),
  HadithEntry(
    text: 'بلغوا عني ولو آية',
    grade: HadithGrade.sahih,
    gradeLabel: 'صحيح · رواه البخاري',
    source: 'البخاري ٣٤٦١',
    narrator: 'عن عبدالله بن عمرو رضي الله عنهما',
    explanation:
        'فيه الحث على تبليغ العلم الصحيح بحسب القدرة، مع التثبت قبل النشر.',
  ),
  HadithEntry(
    text: 'اطلبوا العلم ولو في الصين',
    grade: HadithGrade.notAuthentic,
    gradeLabel: 'لا يصح',
    source: 'يحتاج توثيق الحكم النهائي قبل النشر',
    narrator: 'عبارة مشتهرة',
    explanation:
        'لا تُنسب هذه العبارة إلى النبي ﷺ في التطبيق قبل اعتماد حكمها ومصدره من المراجع الشرعي.',
  ),
  HadithEntry(
    text: 'حب الوطن من الإيمان',
    grade: HadithGrade.notAuthentic,
    gradeLabel: 'ليس حديثاً ثابتاً',
    source: 'يحتاج توثيق الحكم النهائي قبل النشر',
    narrator: 'عبارة مشتهرة',
    explanation:
        'المعنى المحتمل للعبارة لا يجعلها حديثاً، فلا يجوز نسبتها إلى النبي ﷺ بلا دليل.',
  ),
  HadithEntry(
    text: 'اختلاف أمتي رحمة',
    grade: HadithGrade.notAuthentic,
    gradeLabel: 'لا يثبت',
    source: 'يحتاج توثيق الحكم النهائي قبل النشر',
    narrator: 'عبارة مشتهرة',
    explanation:
        'لا تُنشر العبارة منسوبة إلى النبي ﷺ حتى يعتمد المراجع الشرعي حكمها ومصدره.',
  ),
  HadithEntry(
    text: 'النظافة من الإيمان',
    grade: HadithGrade.notAuthentic,
    gradeLabel: 'لا يثبت بهذا اللفظ',
    source: 'الثابت: «الطهور شطر الإيمان» · مسلم ٢٢٣',
    narrator: 'عبارة مشتهرة',
    explanation:
        'المعنى العام حسن، لكن اللفظ الثابت في صحيح مسلم هو «الطهور شطر الإيمان».',
  ),
];

class SunnahScreen extends StatefulWidget {
  const SunnahScreen({super.key});

  @override
  State<SunnahScreen> createState() => _SunnahScreenState();
}

class _SunnahScreenState extends State<SunnahScreen> {
  final TextEditingController _searchController = TextEditingController();

  int _selectedTab = 0;
  HadithMatch? _result;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    setState(() {
      _selectedTab = index;
    });
  }

  void _fillAndCheck(String text) {
    _searchController.text = text;
    _checkHadith();
  }

  void _checkHadith() {
    final query = _normalize(_searchController.text);

    if (query.split(' ').where((word) => word.isNotEmpty).length < 3) {
      setState(() {
        _result = const HadithMatch(
          entry: null,
          score: 0,
          message: 'اكتب ثلاث كلمات على الأقل حتى يمكن البحث.',
        );
      });
      return;
    }

    HadithEntry? bestEntry;
    double bestScore = 0;

    for (final entry in hadithDatabase) {
      final score = _similarity(query, _normalize(entry.text));

      if (score > bestScore) {
        bestScore = score;
        bestEntry = entry;
      }
    }

    setState(() {
      if (bestScore >= 0.42) {
        _result = HadithMatch(
          entry: bestEntry,
          score: bestScore,
          message: null,
        );
      } else {
        _result = const HadithMatch(
          entry: null,
          score: 0,
          message:
              'لم نعثر على النص في قاعدة البيانات التجريبية. عدم العثور عليه لا يعني أنه موضوع أو ضعيف؛ فقد يكون بلفظ آخر أو في مصدر غير مدرج.',
        );
      }
    });
  }

  String _normalize(String input) {
    return input
        .replaceAll(RegExp(r'[\u064B-\u0652\u0670\u0640]'), '')
        .replaceAll(RegExp('[أإآٱ]'), 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .replaceAll(RegExp(r'[^\u0600-\u06FF\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  double _similarity(String first, String second) {
    final firstWords = first
        .split(' ')
        .where((word) => word.length > 1)
        .toSet();

    final secondWords = second
        .split(' ')
        .where((word) => word.length > 1)
        .toSet();

    if (firstWords.isEmpty || secondWords.isEmpty) {
      return 0;
    }

    final intersection = firstWords.intersection(secondWords).length;
    final union = firstWords.union(secondWords).length;

    return intersection / union;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 54,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 7,
            ),
            children: [
              _TabChip(
                label: 'حديث اليوم',
                selected: _selectedTab == 0,
                onTap: () => _selectTab(0),
              ),
              _TabChip(
                label: 'فاحص الحديث',
                selected: _selectedTab == 1,
                onTap: () => _selectTab(1),
              ),
              _TabChip(
                label: 'حفظ المتون',
                selected: _selectedTab == 2,
                onTap: () => _selectTab(2),
              ),
              _TabChip(
                label: 'احذر: مشتهر',
                selected: _selectedTab == 3,
                onTap: () => _selectTab(3),
              ),
            ],
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: _selectedTab,
            children: [
              const _DailyHadithView(),
              _CheckerView(
                controller: _searchController,
                result: _result,
                onCheck: _checkHadith,
                onExample: _fillAndCheck,
              ),
              const _MemorisationView(),
              const _WarningsView(),
            ],
          ),
        ),
      ],
    );
  }
}

class HadithMatch {
  final HadithEntry? entry;
  final double score;
  final String? message;

  const HadithMatch({
    required this.entry,
    required this.score,
    required this.message,
  });
}

class _TabChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 7),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }
}

class _DailyHadithView extends StatelessWidget {
  const _DailyHadithView();

  @override
  Widget build(BuildContext context) {
    final daily = hadithDatabase[
        DateTime.now().day % 5
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 28),
      children: [
        _HadithCard(entry: daily),
        const _SectionTitle('الشرح المختصر'),
        _TextCard(
          text: daily.explanation,
          footer: 'يُراجع النص النهائي قبل النشر العام.',
        ),
        const _SectionTitle('فائدة عملية لليوم'),
        const _TextCard(
          text:
              'قبل أن تبدأ عملاً صالحاً اليوم، استحضر نية التقرب إلى الله ونفع الآخرين.',
        ),
        const _SectionTitle('أحاديث الصدقة الجارية'),
        for (final entry in hadithDatabase.take(3))
          _CompactHadithCard(entry: entry),
      ],
    );
  }
}

class _CheckerView extends StatelessWidget {
  final TextEditingController controller;
  final HadithMatch? result;
  final VoidCallback onCheck;
  final ValueChanged<String> onExample;

  const _CheckerView({
    required this.controller,
    required this.result,
    required this.onCheck,
    required this.onExample,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 28),
      children: [
        const _NoticeCard(
          text:
              'ألصق نصاً يُنسب إلى النبي ﷺ، وسيبحث التطبيق في قاعدة محلية محدودة. النتيجة مساعدة للبحث وليست فتوى.',
          warning: false,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: controller,
          maxLines: 5,
          textDirection: TextDirection.rtl,
          decoration: const InputDecoration(
            hintText: 'اكتب أو ألصق نص الحديث هنا...',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            ActionChip(
              label: const Text('جرّب: من دل على خير'),
              onPressed: () => onExample(
                'من دل على خير فله مثل أجر فاعله',
              ),
            ),
            ActionChip(
              label: const Text('جرّب: اطلبوا العلم'),
              onPressed: () => onExample(
                'اطلبوا العلم ولو في الصين',
              ),
            ),
            ActionChip(
              label: const Text('جرّب: النظافة'),
              onPressed: () => onExample(
                'النظافة من الإيمان',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: onCheck,
          icon: const Icon(Icons.search),
          label: const Text('تحقّق من الحديث'),
        ),
        if (result != null) ...[
          const SizedBox(height: 14),
          if (result!.entry == null)
            _NoticeCard(
              text: result!.message ?? 'لم تظهر نتيجة.',
              warning: true,
            )
          else
            _SearchResult(match: result!),
        ],
      ],
    );
  }
}

class _SearchResult extends StatelessWidget {
  final HadithMatch match;

  const _SearchResult({required this.match});

  @override
  Widget build(BuildContext context) {
    final entry = match.entry!;
    final isAuthentic = entry.grade == HadithGrade.sahih;
    final color = isAuthentic
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.error;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                entry.gradeLabel,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '«${entry.text}»',
              textAlign: TextAlign.justify,
              style: const TextStyle(
                fontSize: 18,
                height: 2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              entry.source,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Text(
              entry.narrator,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const Divider(height: 24),
            Text(
              entry.explanation,
              textAlign: TextAlign.justify,
              style: const TextStyle(height: 1.8),
            ),
            const SizedBox(height: 8),
            Text(
              'درجة التشابه النصي: ${_arabicDigits((match.score * 100).round())}٪',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _MemorisationView extends StatelessWidget {
  const _MemorisationView();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 28),
      children: [
        const _NoticeCard(
          text:
              'خطة حفظ المتون في هذه النسخة نموذج أولي. يُعتمد نص كل متن ومصدره قبل إضافته إلى الخطة.',
          warning: false,
        ),
        const SizedBox(height: 12),
        _PlanCard(
          title: 'الأربعون النووية',
          completed: 0,
          total: 42,
          note: 'حديث واحد يومياً',
        ),
        const SizedBox(height: 10),
        _PlanCard(
          title: 'عمدة الأحكام',
          completed: 0,
          total: 430,
          note: 'الخطة لم تبدأ بعد',
        ),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  final String title;
  final int completed;
  final int total;
  final String note;

  const _PlanCard({
    required this.title,
    required this.completed,
    required this.total,
    required this.note,
  });

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : completed / total;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  '${_arabicDigits(completed)} / ${_arabicDigits(total)}',
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              note,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _WarningsView extends StatelessWidget {
  const _WarningsView();

  @override
  Widget build(BuildContext context) {
    final warnings = hadithDatabase
        .where((entry) => entry.grade == HadithGrade.notAuthentic)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 28),
      children: [
        const _NoticeCard(
          text:
              'هذه عبارات مشتهرة لا تُنسب إلى النبي ﷺ في التطبيق. الأحكام والمراجع النهائية لا تُنشر قبل اعتماد المراجع الشرعي.',
          warning: true,
        ),
        const SizedBox(height: 12),
        for (final entry in warnings)
          _CompactHadithCard(entry: entry),
      ],
    );
  }
}

class _HadithCard extends StatelessWidget {
  final HadithEntry entry;

  const _HadithCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _GradeBadge(entry: entry),
                const Spacer(),
                Flexible(
                  child: Text(
                    entry.source,
                    textAlign: TextAlign.end,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '«${entry.text}»',
              textAlign: TextAlign.justify,
              style: const TextStyle(
                fontSize: 18,
                height: 2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              entry.narrator,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactHadithCard extends StatelessWidget {
  final HadithEntry entry;

  const _CompactHadithCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '«${entry.text}»',
              textAlign: TextAlign.justify,
              style: const TextStyle(height: 1.8),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _GradeBadge(entry: entry),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    entry.source,
                    textAlign: TextAlign.end,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GradeBadge extends StatelessWidget {
  final HadithEntry entry;

  const _GradeBadge({required this.entry});

  @override
  Widget build(BuildContext context) {
    final authentic = entry.grade == HadithGrade.sahih;
    final color = authentic
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.error;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        entry.gradeLabel,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  final String text;
  final bool warning;

  const _NoticeCard({
    required this.text,
    required this.warning,
  });

  @override
  Widget build(BuildContext context) {
    final color = warning
        ? Theme.of(context).colorScheme.error
        : Theme.of(context).colorScheme.primary;

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
        ),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Text(
        text,
        textAlign: TextAlign.justify,
        style: TextStyle(
          color: color,
          height: 1.7,
        ),
      ),
    );
  }
}

class _TextCard extends StatelessWidget {
  final String text;
  final String? footer;

  const _TextCard({
    required this.text,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              text,
              textAlign: TextAlign.justify,
              style: const TextStyle(height: 1.9),
            ),
            if (footer != null) ...[
              const SizedBox(height: 8),
              Text(
                footer!,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 16, 2, 6),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }
}

String _arabicDigits(int number) {
  const digits = '٠١٢٣٤٥٦٧٨٩';

  return number
      .toString()
      .split('')
      .map((character) => digits[int.parse(character)])
      .join();
}
