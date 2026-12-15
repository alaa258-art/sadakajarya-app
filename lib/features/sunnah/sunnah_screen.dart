import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
    text: 'خيركم من تعلم القرآن وعلّمه',
    grade: HadithGrade.sahih,
    gradeLabel: 'صحيح · رواه البخاري',
    source: 'البخاري ٥٠٢٧',
    narrator: 'عن عثمان بن عفان رضي الله عنه',
    explanation: 'فضل عظيم لتعلّم القرآن الكريم وتعليمه للناس.',
  ),
  HadithEntry(
    text: 'لا ضرر ولا ضرار',
    grade: HadithGrade.sahih,
    gradeLabel: 'حسن (يُعمل به) — أصل فقهي عظيم',
    source: 'مالك «الموطأ» مرسلاً، وابن ماجه ٢٣٤٠ — حسّنه النووي وابن الصلاح',
    narrator: 'يُروى عن ابن عباس رضي الله عنهما',
    explanation:
        'أصل عظيم في الفقه. درجته حسن لا صحيح صريح عند جماعة من المحققين، ويُعمل به على نطاق واسع.',
  ),
  HadithEntry(
    text: 'اطلبوا العلم ولو في الصين',
    grade: HadithGrade.notAuthentic,
    gradeLabel: 'ضعيف جدًا / لا يصح مرفوعًا',
    source: 'البيهقي في «شعب الإيمان» — ضعّفه جماعة من أهل الحديث',
    narrator: 'يُنسب إلى أنس بن مالك رضي الله عنه',
    explanation:
        'طلب العلم مشروع وثابت بأدلة صحيحة، لكن هذا اللفظ لا يصح نسبته إلى النبي ﷺ.',
  ),
  HadithEntry(
    text: 'أنا مدينة العلم وعليٌّ بابها',
    grade: HadithGrade.notAuthentic,
    gradeLabel: 'ضعيف جدًا إلى موضوع (بحسب طرقه)',
    source: 'الترمذي ٣٧٢٣ — حسّنه الترمذي غريبًا، وضعّفه جمهور المحققين',
    narrator: 'يُنسب إلى علي رضي الله عنه',
    explanation:
        'فيه خلاف بين أهل الحديث؛ والأحوط عدم نسبته إلى النبي ﷺ جزماً. وفضل علي رضي الله عنه ثابت بأحاديث صحيحة.',
  ),
  HadithEntry(
    text: 'حب الوطن من الإيمان',
    grade: HadithGrade.notAuthentic,
    gradeLabel: 'لا أصل له مرفوعًا',
    source: 'السخاوي «المقاصد الحسنة» — لم يثبت له إسناد',
    narrator: 'عبارة مشهورة',
    explanation:
        'المعنى قد يُحسن بضوابط، لكن اللفظ ليس حديثًا عن النبي ﷺ فلا يُنسب إليه.',
  ),
  HadithEntry(
    text: 'اختلاف أمتي رحمة',
    grade: HadithGrade.notAuthentic,
    gradeLabel: 'لا يثبت مرفوعًا',
    source: 'البيهقي «المدخل» — قال: لا يُعرف مرفوعًا',
    narrator: 'عبارة مشهورة',
    explanation:
        'لم يثبت رفعه إلى النبي ﷺ. والخلاف قد يكون رحمة في مسائل الاجتهاد مع أدب وضوابط.',
  ),
  HadithEntry(
    text: 'من عرف نفسه فقد عرف ربه',
    grade: HadithGrade.notAuthentic,
    gradeLabel: 'ليس حديثًا نبويًا',
    source: 'ابن تيمية «مجموع الفتاوى» ٢/٣٢ — ليس معروفًا عن النبي ﷺ',
    narrator: 'عبارة مشهورة',
    explanation:
        'كلام يُنسب لأهل العلم أو الحكمة، ولا يصح نسبته إلى النبي ﷺ.',
  ),
  HadithEntry(
    text: 'خير الأمور أوسطها',
    grade: HadithGrade.notAuthentic,
    gradeLabel: 'لا يثبت بهذا اللفظ',
    source: 'البيهقي «شعب الإيمان» — إسناده ضعيف',
    narrator: 'عبارة مشهورة',
    explanation:
        'معنى الوسطية صحيح في الشريعة، لكن هذا اللفظ لا يثبت حديثًا عن النبي ﷺ.',
  ),
  HadithEntry(
    text: 'نحن قوم لا نأكل حتى نجوع وإذا أكلنا لا نشبع',
    grade: HadithGrade.notAuthentic,
    gradeLabel: 'لا أصل له مرفوعًا',
    source: 'لم يرد بإسناد ثابت عن النبي ﷺ — راجع «المقاصد الحسنة»',
    narrator: 'عبارة مشهورة',
    explanation:
        'لا يصح نسبته إلى النبي ﷺ. والثابت الحث على الاقتصاد في الأكل: «ثلث لطعامه…» (الترمذي).',
  ),
  HadithEntry(
    text: 'الجار قبل الدار والرفيق قبل الطريق',
    grade: HadithGrade.notAuthentic,
    gradeLabel: 'لا يصح مرفوعًا',
    source: 'العجلوني «كشف الخفاء» — لا يثبت رفعه',
    narrator: 'عبارة مشهورة',
    explanation:
        'معنى حسن الجوار ثابت في السنة الصحيحة، لكن هذا اللفظ نفسه لا يثبت حديثًا.',
  ),
  HadithEntry(
    text: 'النظافة من الإيمان',
    grade: HadithGrade.notAuthentic,
    gradeLabel: 'لا يثبت بهذا اللفظ',
    source: 'الثابت: «الطهور شطر الإيمان» · مسلم ٢٢٣',
    narrator: 'عبارة مشهورة',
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
  int _selectedTab = 0;

  void _selectTab(int index) {
    setState(() {
      _selectedTab = index;
    });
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
                label: 'حفظ المتون',
                selected: _selectedTab == 1,
                onTap: () => _selectTab(1),
              ),
              _TabChip(
                label: 'احذر: مشتهر',
                selected: _selectedTab == 2,
                onTap: () => _selectTab(2),
              ),
            ],
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: _selectedTab,
            children: [
              const _DailyHadithView(),
              const _MemorisationView(),
              const _WarningsView(),
            ],
          ),
        ),
      ],
    );
  }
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
    final authentic = hadithDatabase
        .where((entry) => entry.grade == HadithGrade.sahih)
        .toList();
    final daily = authentic[DateTime.now().day % authentic.length];

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 28),
      children: [
        _HadithCard(entry: daily),
        const _SectionTitle('الشرح المختصر'),
        _TextCard(
          text: daily.explanation,
          footer: 'تحقّق دائمًا من المصدر قبل النشر.',
        ),
        const _SectionTitle('فائدة عملية لليوم'),
        const _TextCard(
          text:
              'قبل أن تبدأ عملاً صالحاً اليوم، استحضر نية التقرب إلى الله ونفع الآخرين.',
        ),
        const _SectionTitle('أحاديث ثابتة مختارة'),
        for (final entry in authentic.take(4))
          _CompactHadithCard(entry: entry),
      ],
    );
  }
}

class MatnItem {
  final int number;
  final String title;
  final String text;
  final String source;

  const MatnItem({
    required this.number,
    required this.title,
    required this.text,
    required this.source,
  });
}

class MatnBook {
  final String id;
  final String title;
  final String author;
  final String about;
  final List<MatnItem> items;

  const MatnBook({
    required this.id,
    required this.title,
    required this.author,
    required this.about,
    required this.items,
  });
}

const nawawiForty = MatnBook(
  id: 'nawawi40',
  title: 'الأربعون النووية',
  author: 'الإمام يحيى بن شرف النووي',
  about:
      'متن جامع يضم أحاديث جامعة لأصول الإسلام. عدد الأحاديث في هذه النسخة داخل التطبيق: 42 حديثًا (الأصل 42).',
  items: [
    MatnItem(number: 1, title: 'الأعمال بالنيات', text: 'إنما الأعمال بالنيات، وإنما لكل امرئ ما نوى، فمن كانت هجرته إلى الله ورسوله فهجرته إلى الله ورسوله، ومن كانت هجرته لدنيا يصيبها أو امرأة ينكحها فهجرته إلى ما هاجر إليه.', source: 'البخاري ١ · مسلم ١٩٠٧'),
    MatnItem(number: 2, title: 'مراتب الدين (حديث جبريل)', text: 'الإسلام أن تشهد أن لا إله إلا الله وأن محمدًا رسول الله، وتقيم الصلاة، وتؤتي الزكاة، وتصوم رمضان، وتحج البيت إن استطعت إليه سبيلًا… والإيمان أن تؤمن بالله وملائكته وكتبه ورسله واليوم الآخر وتؤمن بالقدر خيره وشره… والإحسان أن تعبد الله كأنك تراه فإن لم تكن تراه فإنه يراك.', source: 'مسلم ٨'),
    MatnItem(number: 3, title: 'أركان الإسلام', text: 'بني الإسلام على خمس: شهادة أن لا إله إلا الله وأن محمدًا رسول الله، وإقام الصلاة، وإيتاء الزكاة، وحج البيت، وصوم رمضان.', source: 'البخاري ٨ · مسلم ١٦'),
    MatnItem(number: 4, title: 'مراحل الخلق', text: 'إن أحدكم يُجمع خلقه في بطن أمه أربعين يومًا نطفة، ثم يكون علقة مثل ذلك، ثم يكون مضغة مثل ذلك، ثم يُرسل إليه الملك فينفخ فيه الروح ويؤمر بأربع كلمات: بكتب رزقه وأجله وعمله وشقي أو سعيد.', source: 'البخاري ٣٢٠٨ · مسلم ٢٦٤٣'),
    MatnItem(number: 5, title: 'رد المحدثات في الدين', text: 'من أحدث في أمرنا هذا ما ليس منه فهو رد.', source: 'البخاري ٢٦٩٧ · مسلم ١٧١٨'),
    MatnItem(number: 6, title: 'الحلال بيّن والحرام بيّن', text: 'إن الحلال بيّن، وإن الحرام بيّن، وبينهما أمور مشتبهات لا يعلمهن كثير من الناس… ألا وإن لكل ملك حمى، ألا وإن حمى الله محارمه… ألا وإن في الجسد مضغة إذا صلحت صلح الجسد كله، وإذا فسدت فسد الجسد كله، ألا وهي القلب.', source: 'البخاري ٥٢ · مسلم ١٥٩٩'),
    MatnItem(number: 7, title: 'الدين النصيحة', text: 'الدين النصيحة. قلنا: لمن؟ قال: لله، ولكتابه، ولرسوله، ولأئمة المسلمين وعامتهم.', source: 'مسلم ٥٥'),
    MatnItem(number: 8, title: 'حرمة دم المسلم وماله', text: 'أمرت أن أقاتل الناس حتى يشهدوا أن لا إله إلا الله وأن محمدًا رسول الله، ويقيموا الصلاة، ويؤتوا الزكاة، فإذا فعلوا ذلك عصموا مني دماءهم وأموالهم إلا بحق الإسلام، وحسابهم على الله تعالى.', source: 'البخاري ٢٥ · مسلم ٢٢'),
    MatnItem(number: 9, title: 'النهي عن كثرة السؤال والتكلف', text: 'ما نهيتكم عنه فاجتنبوه، وما أمرتكم به فأتوا منه ما استطعتم، فإنما أهلك الذين من قبلكم كثرة مسائلهم واختلافهم على أنبيائهم.', source: 'البخاري ٧٢٨٨ · مسلم ١٣٣٧'),
    MatnItem(number: 10, title: 'طيب الكسب وقبول الدعاء', text: 'إن الله طيب لا يقبل إلا طيبًا… ثم ذكر الرجل يطيل السفر أشعث أغبر يمد يديه إلى السماء: يا رب يا رب، ومطعمه حرام، ومشربه حرام، وملبسه حرام، وغُذي بالحرام، فأنى يُستجاب له؟', source: 'مسلم ١٠١٥'),
    MatnItem(number: 11, title: 'دع ما يريبك', text: 'دع ما يريبك إلى ما لا يريبك.', source: 'الترمذي ٢٥١٨ · النسائي ٥٧١١ (حسّنَه الترمذي وصحّحه النووي)'),
    MatnItem(number: 12, title: 'من حسن إسلام المرء', text: 'من حسن إسلام المرء تركه ما لا يعنيه.', source: 'الترمذي ٢٣١٧ (حسن)'),
    MatnItem(number: 13, title: 'كمال الإيمان', text: 'لا يؤمن أحدكم حتى يحب لأخيه ما يحب لنفسه.', source: 'البخاري ١٣ · مسلم ٤٥'),
    MatnItem(number: 14, title: 'حرمة دم المسلم', text: 'لا يحل دم امرئ مسلم يشهد أن لا إله إلا الله وأني رسول الله إلا بإحدى ثلاث: الثيب الزاني، والنفس بالنفس، والتارك لدينه المفارق للجماعة.', source: 'البخاري ٦٨٧٨ · مسلم ١٦٧٦'),
    MatnItem(number: 15, title: 'قول الخير أو الصمت', text: 'من كان يؤمن بالله واليوم الآخر فليقل خيرًا أو ليصمت، ومن كان يؤمن بالله واليوم الآخر فليكرم جاره، ومن كان يؤمن بالله واليوم الآخر فليكرم ضيفه.', source: 'البخاري ٦٠١٨ · مسلم ٤٧'),
    MatnItem(number: 16, title: 'النهي عن الغضب', text: 'لا تغضب.', source: 'البخاري ٦١١٦'),
    MatnItem(number: 17, title: 'الإحسان في كل شيء', text: 'إن الله كتب الإحسان على كل شيء، فإذا قتلتم فأحسنوا القتلة، وإذا ذبحتم فأحسنوا الذبح، وليحد أحدكم شفرته، وليرح ذبيحته.', source: 'مسلم ١٩٥٥'),
    MatnItem(number: 18, title: 'حسن الخلق', text: 'اتق الله حيثما كنت، وأتبع السيئة الحسنة تمحها، وخالق الناس بخلق حسن.', source: 'الترمذي ١٩٨٧ (حسن)'),
    MatnItem(number: 19, title: 'احفظ الله يحفظك', text: 'احفظ الله يحفظك، احفظ الله تجده تجاهك، إذا سألت فاسأل الله، وإذا استعنت فاستعن بالله… واعلم أن الأمة لو اجتمعت على أن ينفعوك بشيء لم ينفعوك إلا بشيء قد كتبه الله لك…', source: 'الترمذي ٢٥١٦ (حسن صحيح)'),
    MatnItem(number: 20, title: 'الحياء من الإيمان', text: 'إن مما أدرك الناس من كلام النبوة الأولى: إذا لم تستحِ فاصنع ما شئت.', source: 'البخاري ٣٤٨٣'),
    MatnItem(number: 21, title: 'الاستقامة', text: 'قل: آمنت بالله ثم استقم.', source: 'مسلم ٣٨'),
    MatnItem(number: 22, title: 'طريق الجنة', text: 'أرأيت إذا صليت المكتوبات، وصمت رمضان، وأحللت الحلال، وحرمت الحرام، ولم أزد على ذلك شيئًا، أأدخل الجنة؟ قال: نعم.', source: 'مسلم ١٥'),
    MatnItem(number: 23, title: 'الطهور شطر الإيمان', text: 'الطهور شطر الإيمان، والحمد لله تملأ الميزان، وسبحان الله والحمد لله تملآن - أو تملأ - ما بين السماوات والأرض…', source: 'مسلم ٢٢٣'),
    MatnItem(number: 24, title: 'تحريم الظلم', text: 'يا عبادي إني حرمت الظلم على نفسي وجعلته بينكم محرمًا فلا تظالموا… يا عبادي إنما هي أعمالكم أحصيها لكم ثم أوفيكم إياها، فمن وجد خيرًا فليحمد الله، ومن وجد غير ذلك فلا يلومن إلا نفسه.', source: 'مسلم ٢٥٧٧'),
    MatnItem(number: 25, title: 'فضل الصدقة عن كل سلامى', text: 'يصبح على كل سلامى من أحدكم صدقة: فكل تسبيحة صدقة، وكل تحميدة صدقة، وكل تهليلة صدقة، وكل تكبيرة صدقة، وأمر بالمعروف صدقة، ونهي عن المنكر صدقة، ويجزئ من ذلك ركعتان يركعهما من الضحى.', source: 'مسلم ١٠٠٦'),
    MatnItem(number: 26, title: 'الصدقة على كل مفصل', text: 'كل سلامى من الناس عليه صدقة كل يوم تطلع فيه الشمس: تعدل بين اثنين صدقة، وتعين الرجل في دابته فتحمله عليها أو ترفع له عليها متاعه صدقة…', source: 'البخاري ٢٩٨٩ · مسلم ١٠٠٩'),
    MatnItem(number: 27, title: 'البر والإثم', text: 'البر حسن الخلق، والإثم ما حاك في نفسك وكرهت أن يطلع عليه الناس.', source: 'مسلم ٢٥٥٣'),
    MatnItem(number: 28, title: 'السمع والطاعة ولزوم الجماعة', text: 'أوصيكم بتقوى الله، والسمع والطاعة وإن تأمر عليكم عبد… فعليكم بسنتي وسنة الخلفاء الراشدين المهديين، عضوا عليها بالنواجذ، وإياكم ومحدثات الأمور…', source: 'أبو داود ٤٦٠٧ · الترمذي ٢٦٧٦ (حسن صحيح)'),
    MatnItem(number: 29, title: 'أبواب الخير', text: 'ألا أدلك على أبواب الخير؟ الصوم جنة، والصدقة تطفئ الخطيئة كما يطفئ الماء النار… ألا أخبرك برأس الأمر وعموده وذروة سنامه؟ رأس الأمر الإسلام، وعموده الصلاة، وذروة سنامه الجهاد… كف عليك هذا.', source: 'الترمذي ٢٦١٦ (حسن)'),
    MatnItem(number: 30, title: 'حدود الله', text: 'إن الله فرض فرائض فلا تضيعوها، وحد حدودًا فلا تعتدوها، وحرم أشياء فلا تنتهكوها، وسكت عن أشياء رحمة لكم غير نسيان فلا تبحثوا عنها.', source: 'الدارقطني (حسن)'),
    MatnItem(number: 31, title: 'الزهد الحقيقي', text: 'ازهد في الدنيا يحبك الله، وازهد فيما عند الناس يحبك الناس.', source: 'ابن ماجه ٤١٠٢ (حسن)'),
    MatnItem(number: 32, title: 'لا ضرر ولا ضرار', text: 'لا ضرر ولا ضرار.', source: 'ابن ماجه ٢٣٤٠ — حسّنه النووي وابن الصلاح (أصل فقهي عظيم)'),
    MatnItem(number: 33, title: 'البينة على المدعي', text: 'لو يُعطى الناس بدعواهم لادعى رجال أموال قوم ودماءهم، لكن البينة على المدعي، واليمين على من أنكر.', source: 'البيهقي (حسن)'),
    MatnItem(number: 34, title: 'إنكار المنكر', text: 'من رأى منكم منكرًا فليغيره بيده، فإن لم يستطع فبلسانه، فإن لم يستطع فبقلبه، وذلك أضعف الإيمان.', source: 'مسلم ٤٩'),
    MatnItem(number: 35, title: 'أخوة المؤمنين', text: 'لا تحاسدوا، ولا تناجشوا، ولا تباغضوا، ولا تدابروا، ولا يبع بعضكم على بيع بعض، وكونوا عباد الله إخوانًا. المسلم أخو المسلم لا يظلمه ولا يخذله ولا يكذبه ولا يحقره…', source: 'مسلم ٢٥٦٤'),
    MatnItem(number: 36, title: 'قضاء الحوائج', text: 'من نفّس عن مؤمن كربة من كرب الدنيا نفّس الله عنه كربة من كرب يوم القيامة… والله في عون العبد ما كان العبد في عون أخيه… ومن سلك طريقًا يلتمس فيه علمًا سهّل الله له به طريقًا إلى الجنة…', source: 'مسلم ٢٦٩٩'),
    MatnItem(number: 37, title: 'الحسنات والسيئات', text: 'إن الله كتب الحسنات والسيئات ثم بيّن ذلك: من همّ بحسنة فلم يعملها كتبها الله عنده حسنة كاملة… ومن همّ بسيئة فلم يعملها كتبها الله عنده حسنة كاملة…', source: 'البخاري ٦٤٩١ · مسلم ١٣١'),
    MatnItem(number: 38, title: 'ولاية الله', text: 'إن الله تعالى قال: من عادى لي وليًا فقد آذنته بالحرب… وما تقرب إلي عبدي بشيء أحب إلي مما افترضته عليه، وما يزال عبدي يتقرب إلي بالنوافل حتى أحبه…', source: 'البخاري ٦٥٠٢'),
    MatnItem(number: 39, title: 'التجاوز عن الخطأ والنسيان', text: 'إن الله تجاوز لي عن أمتي الخطأ والنسيان وما استُكرهوا عليه.', source: 'ابن ماجه ٢٠٤٥ (حسن)'),
    MatnItem(number: 40, title: 'كن في الدنيا كأنك غريب', text: 'كن في الدنيا كأنك غريب أو عابر سبيل.', source: 'البخاري ٦٤١٦'),
    MatnItem(number: 41, title: 'اتباع الهوى', text: 'لا يؤمن أحدكم حتى يكون هواه تبعًا لما جئت به.', source: 'النووي في «الأربعين» (حسن صحيح)'),
    MatnItem(number: 42, title: 'سعة مغفرة الله', text: 'يا ابن آدم إنك ما دعوتني ورجوتني غفرت لك على ما كان منك ولا أبالي… لو بلغت ذنوبك عنان السماء ثم استغفرتني غفرت لك…', source: 'الترمذي ٣٥٤٠ (حسن)'),
  ],
);

const umdatAlAhkam = MatnBook(
  id: 'umdat',
  title: 'عمدة الأحكام (مختارات)',
  author: 'الحافظ عبدالغني المقدسي',
  about:
      'أحاديث الأحكام المتفق عليها (من البخاري ومسلم). النسخة داخل التطبيق: مختارات مرتبة بالأبواب (40 حديثًا) كبداية للحفظ — يمكن توسيعها لاحقًا بإذن الله.',
  items: [
    MatnItem(number: 1, title: 'الطهارة: المياه والطهور', text: 'إن الماء طهور لا ينجسه شيء.', source: 'أبو داود ٦٦ · الترمذي ٦٦ (صححه غير واحد؛ وأصل الطهورية ثابت)'),
    MatnItem(number: 2, title: 'الطهارة: سؤر الهرة', text: 'إنها ليست بنجس، إنها من الطوافين عليكم والطوافات.', source: 'أبو داود ٧٥ · الترمذي ٩٢ (صحيح)'),
    MatnItem(number: 3, title: 'الطهارة: الوضوء', text: 'لا يقبل الله صلاة أحدكم إذا أحدث حتى يتوضأ.', source: 'البخاري ١٣٥ · مسلم ٢٢٥'),
    MatnItem(number: 4, title: 'الطهارة: صفة الوضوء', text: 'من توضأ فأحسن الوضوء خرجت خطاياه من جسده حتى تخرج من تحت أظفاره.', source: 'مسلم ٢٤٥'),
    MatnItem(number: 5, title: 'الطهارة: المسح على الخفين', text: 'رُخِّص للمسافر ثلاثة أيام ولياليهن، وللمقيم يوم وليلة.', source: 'مسلم ٢٧٦'),
    MatnItem(number: 6, title: 'الطهارة: الغسل من الجنابة', text: 'إذا جلس بين شعبها الأربع ثم جهدها فقد وجب الغسل.', source: 'البخاري ٢٩١ · مسلم ٣٤٨'),
    MatnItem(number: 7, title: 'الطهارة: التيمم', text: 'إن الصعيد الطيب طهور المسلم وإن لم يجد الماء عشر سنين.', source: 'الترمذي ١٢٤ (حسن)'),
    MatnItem(number: 8, title: 'الصلاة: المواقيت', text: 'وقت الظهر إذا زالت الشمس… ووقت العصر ما لم تصفر الشمس… ووقت المغرب ما لم يغب الشفق… ووقت العشاء إلى نصف الليل… ووقت الفجر ما لم تطلع الشمس.', source: 'مسلم ٦١٢'),
    MatnItem(number: 9, title: 'الصلاة: الأذان', text: 'إذا نودي للصلاة فأتوها وعليكم السكينة، فما أدركتم فصلوا، وما فاتكم فأتموا.', source: 'البخاري ٦٣٦ · مسلم ٦٠٢'),
    MatnItem(number: 10, title: 'الصلاة: فضل الجماعة', text: 'صلاة الجماعة تفضل صلاة الفذ بسبع وعشرين درجة.', source: 'البخاري ٦٤٥ · مسلم ٦٥٠'),
    MatnItem(number: 11, title: 'الصلاة: استقبال القبلة', text: 'إذا قمت إلى الصلاة فأسبغ الوضوء، ثم استقبل القبلة فكبّر.', source: 'البخاري ٦٢٥١ · مسلم ٣٩٧'),
    MatnItem(number: 12, title: 'الصلاة: صفة الصلاة', text: 'صلوا كما رأيتموني أصلي.', source: 'البخاري ٦٣١'),
    MatnItem(number: 13, title: 'الصلاة: الطمأنينة', text: 'ارجع فصلِّ فإنك لم تصلِّ… حتى تطمئن راكعًا، ثم ارفع حتى تعتدل قائمًا…', source: 'البخاري ٧٩٣ · مسلم ٣٩٧'),
    MatnItem(number: 14, title: 'الصلاة: سجود السهو', text: 'إذا نسي أحدكم فليسجد سجدتين وهو جالس.', source: 'البخاري ١٢٢٤ · مسلم ٥٧٠'),
    MatnItem(number: 15, title: 'الصلاة: صلاة الجمعة', text: 'الجمعة على كل مسلم في جماعة إلا أربعة: عبد مملوك، أو امرأة، أو صبي، أو مريض.', source: 'أبو داود ١٠٦٧ (صحيح بإسناد آخر)'),
    MatnItem(number: 16, title: 'الصلاة: صلاة العيد', text: 'كان النبي ﷺ يخرج يوم الفطر والأضحى إلى المصلى…', source: 'البخاري ٩٥٦ · مسلم ٨٨٩'),
    MatnItem(number: 17, title: 'الصلاة: كسوف الشمس والقمر', text: 'إن الشمس والقمر آيتان من آيات الله، لا ينكسفان لموت أحد ولا لحياته، فإذا رأيتم ذلك فاذكروا الله وكبروا وصلوا وتصدقوا.', source: 'البخاري ١٠٤٤ · مسلم ٩١١'),
    MatnItem(number: 18, title: 'الجنائز: تشييع الجنازة', text: 'من شهد الجنازة حتى يصلى عليها فله قيراط، ومن شهدها حتى تدفن فله قيراطان… مثل الجبلين العظيمين.', source: 'البخاري ١٣٢٥ · مسلم ٩٤٥'),
    MatnItem(number: 19, title: 'الزكاة: وجوبها', text: 'ما من صاحب ذهب ولا فضة لا يؤدي منها حقها إلا إذا كان يوم القيامة صُفِّحت له صفائح من نار…', source: 'مسلم ٩٨٧'),
    MatnItem(number: 20, title: 'الزكاة: زكاة الفطر', text: 'فرض رسول الله ﷺ زكاة الفطر صاعًا من تمر أو صاعًا من شعير على العبد والحر والذكر والأنثى والصغير والكبير من المسلمين.', source: 'البخاري ١٥٠٣ · مسلم ٩٨٤'),
    MatnItem(number: 21, title: 'الصيام: وجوبه', text: 'من شهد منكم الشهر فليصمه.', source: 'البخاري ١٨٩٩ · مسلم ١٠٨٠ (أصل)'),
    MatnItem(number: 22, title: 'الصيام: فضل رمضان', text: 'من صام رمضان إيمانًا واحتسابًا غُفر له ما تقدم من ذنبه.', source: 'البخاري ٣٨ · مسلم ٧٦٠'),
    MatnItem(number: 23, title: 'الصيام: السحور', text: 'تسحروا فإن في السحور بركة.', source: 'البخاري ١٩٢٣ · مسلم ١٠٩٥'),
    MatnItem(number: 24, title: 'الصيام: الاعتكاف', text: 'كان النبي ﷺ يعتكف العشر الأواخر من رمضان.', source: 'البخاري ٢٠٢٦ · مسلم ١١٧٢'),
    MatnItem(number: 25, title: 'الحج: فضل الحج', text: 'من حج لله فلم يرفث ولم يفسق رجع كيوم ولدته أمه.', source: 'البخاري ١٥٢١ · مسلم ١٣٥٠'),
    MatnItem(number: 26, title: 'الحج: الإحرام', text: 'يُهل أهل المدينة من ذي الحليفة…', source: 'البخاري ١٥٢٤ · مسلم ١١٨٢'),
    MatnItem(number: 27, title: 'الحج: يوم عرفة', text: 'الحج عرفة.', source: 'الترمذي ٨٨٩ (صحيح)'),
    MatnItem(number: 28, title: 'البيوع: البيع عن تراض', text: 'إنما البيع عن تراض.', source: 'ابن ماجه ٢١٨٥ (صحيح بإسناد آخر)'),
    MatnItem(number: 29, title: 'البيوع: تحريم الربا', text: 'لعن رسول الله ﷺ آكل الربا وموكله.', source: 'مسلم ١٥٩٨'),
    MatnItem(number: 30, title: 'البيوع: الخيار', text: 'البيّعان بالخيار ما لم يتفرقا.', source: 'البخاري ٢١٠٧ · مسلم ١٥٣١'),
    MatnItem(number: 31, title: 'النكاح: النكاح والشهود', text: 'لا نكاح إلا بولي.', source: 'أبو داود ٢٠٨٥ · الترمذي ١١٠١ (صحيح)'),
    MatnItem(number: 32, title: 'النكاح: ما يُخطب للنكاح', text: 'تنكح المرأة لأربع: لمالها ولحسبها وجمالها ولدينها، فاظفر بذات الدين تربت يداك.', source: 'البخاري ٥٠٩٠ · مسلم ١٤٦٦'),
    MatnItem(number: 33, title: 'النكاح: الصداق والوليمة', text: 'أولم ولو بشاة.', source: 'البخاري ٥١٦٧ · مسلم ١٤٢٧'),
    MatnItem(number: 34, title: 'العدة/الحداد', text: 'لا يحل لامرأة تؤمن بالله واليوم الآخر أن تحد على ميت فوق ثلاث ليالٍ إلا على زوج أربعة أشهر وعشرًا.', source: 'البخاري ٥٣٣٤ · مسلم ١٤٨٦'),
    MatnItem(number: 35, title: 'اللعان', text: 'المتلاعنان لا يجتمعان أبدًا.', source: 'الدارقطني (صحيح بإسناده)'),
    MatnItem(number: 36, title: 'الرضاع', text: 'يحرم من الرضاع ما يحرم من النسب.', source: 'البخاري ٢٦٤٥ · مسلم ١٤٤٥'),
    MatnItem(number: 37, title: 'الحدود: درؤها بالشبهات', text: 'ادرؤوا الحدود عن المسلمين ما استطعتم، فإن كان له مخرج فخلوا سبيله…', source: 'الترمذي ١٤٢٤ (حسن)'),
    MatnItem(number: 38, title: 'الأيمان والنذور', text: 'من حلف على يمين فرأى غيرها خيرًا منها فليأت الذي هو خير وليكفر عن يمينه.', source: 'مسلم ١٦٥٠'),
    MatnItem(number: 39, title: 'الأطعمة: التسمية والأكل', text: 'يا غلام سمِّ الله، وكُل بيمينك، وكُل مما يليك.', source: 'البخاري ٥٣٧٦ · مسلم ٢٠٢٢'),
    MatnItem(number: 40, title: 'القضاء والشهادات', text: 'إنكم تختصمون إليّ، ولعل بعضكم ألحن بحجته من بعض… فمن قضيت له بحق أخيه شيئًا فلا يأخذه، فإنما أقطع له قطعة من النار.', source: 'البخاري ٢٦٨٠ · مسلم ١٧١٣'),
  ],
);

const mutunBooks = <MatnBook>[nawawiForty, umdatAlAhkam];

class _MemorisationView extends StatefulWidget {
  const _MemorisationView();

  @override
  State<_MemorisationView> createState() => _MemorisationViewState();
}

class _MemorisationViewState extends State<_MemorisationView> {
  Map<String, Set<int>> _progress = {};
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final map = <String, Set<int>>{};
    for (final book in mutunBooks) {
      final list = prefs.getStringList('matn_${book.id}') ?? const <String>[];
      map[book.id] = list.map((e) => int.tryParse(e) ?? -1).where((e) => e > 0).toSet();
    }
    if (!mounted) return;
    setState(() {
      _progress = map;
      _loaded = true;
    });
  }

  Future<void> _toggle(MatnBook book, int number) async {
    final prefs = await SharedPreferences.getInstance();
    final set = {...(_progress[book.id] ?? <int>{})};
    if (set.contains(number)) {
      set.remove(number);
    } else {
      set.add(number);
    }
    await prefs.setStringList('matn_${book.id}', set.map((e) => '$e').toList());
    if (!mounted) return;
    setState(() {
      _progress = {..._progress, book.id: set};
    });
  }

  Future<void> _reset(MatnBook book) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إعادة تعيين التقدم'),
        content: Text('سيتم مسح تقدم الحفظ في «${book.title}» على هذا الجهاز فقط. هل تريد المتابعة؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('إعادة التعيين')),
        ],
      ),
    );
    if (confirm != true) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('matn_${book.id}');
    if (!mounted) return;
    setState(() {
      _progress = {..._progress, book.id: <int>{}};
    });
  }

  void _openBook(MatnBook book) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _MatnBookScreen(
          book: book,
          completed: _progress[book.id] ?? <int>{},
          onToggle: (n) => _toggle(book, n),
          onReset: () => _reset(book),
        ),
      ),
    ).then((_) => _load());
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 28),
      children: [
        const _NoticeCard(
          text:
              'احفظ المتون على مهل: اقرأ النص، افهمه، ثم علّم «حفظتُه». التقدّم يُحفظ على جهازك فقط (بدون حساب). تحقّق من النص من مصدره عند المراجعة.',
          warning: false,
        ),
        const SizedBox(height: 12),
        for (final book in mutunBooks) ...[
          _PlanCard(
            title: book.title,
            completed: (_progress[book.id] ?? const <int>{}).length,
            total: book.items.length,
            note: book.author,
            onTap: _loaded ? () => _openBook(book) : null,
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 4),
        Text(
          'ملاحظة: «عمدة الأحكام» هنا مختارات مرتبة بالأبواب (40 حديثًا) كبداية للحفظ، وليست المتن الكامل. يمكن توسيعها على دفعات مع مراجعة المصدر.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _MatnBookScreen extends StatefulWidget {
  final MatnBook book;
  final Set<int> completed;
  final Future<void> Function(int number) onToggle;
  final Future<void> Function() onReset;

  const _MatnBookScreen({
    required this.book,
    required this.completed,
    required this.onToggle,
    required this.onReset,
  });

  @override
  State<_MatnBookScreen> createState() => _MatnBookScreenState();
}

class _MatnBookScreenState extends State<_MatnBookScreen> {
  late Set<int> _done;

  @override
  void initState() {
    super.initState();
    _done = {...widget.completed};
  }

  Future<void> _toggle(int n) async {
    await widget.onToggle(n);
    setState(() {
      if (_done.contains(n)) {
        _done.remove(n);
      } else {
        _done.add(n);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final progress = book.items.isEmpty ? 0.0 : _done.length / book.items.length;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(book.title),
          actions: [
            IconButton(
              tooltip: 'إعادة تعيين التقدم',
              onPressed: () async {
                await widget.onReset();
                if (mounted) setState(() => _done = <int>{});
              },
              icon: const Icon(Icons.restart_alt),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 28),
          children: [
            _NoticeCard(text: book.about, warning: false),
            const SizedBox(height: 10),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('التقدّم: ${_arabicDigits(_done.length)} / ${_arabicDigits(book.items.length)}',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(value: progress, minHeight: 8),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            for (final item in book.items)
              _MatnItemCard(
                item: item,
                done: _done.contains(item.number),
                onToggle: () => _toggle(item.number),
              ),
          ],
        ),
      ),
    );
  }
}

class _MatnItemCard extends StatelessWidget {
  final MatnItem item;
  final bool done;
  final VoidCallback onToggle;

  const _MatnItemCard({required this.item, required this.done, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                  child: Text(_arabicDigits(item.number), style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold))),
                IconButton(
                  tooltip: done ? 'إلغاء علامة الحفظ' : 'علّم كمحفوظ',
                  onPressed: onToggle,
                  icon: Icon(done ? Icons.check_circle : Icons.radio_button_unchecked,
                      color: done ? const Color(0xFF2F6B58) : null),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(item.text, style: const TextStyle(fontFamily: 'Amiri', fontSize: 18, height: 1.9)),
            const SizedBox(height: 6),
            Text(item.source, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}


class _PlanCard extends StatelessWidget {
  final String title;
  final int completed;
  final int total;
  final String note;
  final VoidCallback? onTap;

  const _PlanCard({
    required this.title,
    required this.completed,
    required this.total,
    required this.note,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : completed / total;

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  Text('${_arabicDigits(completed)} / ${_arabicDigits(total)}'),
                  if (onTap != null) ...[
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_left, size: 18),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(value: progress, minHeight: 8),
              ),
              const SizedBox(height: 8),
              Text(note, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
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
    final dayIndex = DateTime.now().difference(DateTime(2026, 1, 1)).inDays;
    final warningOfDay = warnings[dayIndex % warnings.length];

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 28),
      children: [
        const _NoticeCard(
          text:
              'تنبيه: يعرض هذا القسم عبارات مشهورة لا يثبت نسبتها إلى النبي ﷺ كما تُتداول. الهدف حفظ السنة والصدق في النقل، لا الحرج. تحقّق من الحكم قبل المشاركة.',
          warning: true,
        ),
        const SizedBox(height: 12),
        const _SectionTitle('تحذير اليوم'),
        _HadithCard(entry: warningOfDay),
        const _SectionTitle('القائمة الكاملة للعبارات المشهورة'),
        for (final entry in warnings) _CompactHadithCard(entry: entry),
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
