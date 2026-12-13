import 'package:adhan/adhan.dart';

/// طرق حساب مواقيت الصلاة المعتمدة في التطبيق.
///
/// الأسماء والأوصاف مأخوذة من الجهات التي تعتمدها مكتبة `adhan` الفلكية،
/// ولا تُغيّر النصوص الشرعية؛ الفرق بينها في زوايا الفجر والعشاء فقط.
class PrayerMethodOption {
  final String id;
  final String label;
  final String hint;
  final CalculationMethod method;

  const PrayerMethodOption({
    required this.id,
    required this.label,
    required this.hint,
    required this.method,
  });
}

const kPrayerMethodOptions = <PrayerMethodOption>[
  PrayerMethodOption(
    id: 'mwl',
    label: 'رابطة العالم الإسلامي',
    hint: 'الفجر 18° والعشاء 17° — الافتراضي',
    method: CalculationMethod.muslim_world_league,
  ),
  PrayerMethodOption(
    id: 'umm_al_qura',
    label: 'أم القرى — مكة المكرمة',
    hint: 'المعتمد في السعودية',
    method: CalculationMethod.umm_al_qura,
  ),
  PrayerMethodOption(
    id: 'dubai',
    label: 'دائرة الشؤون الإسلامية — دبي',
    hint: 'المعتمد في دول الخليج',
    method: CalculationMethod.dubai,
  ),
  PrayerMethodOption(
    id: 'egyptian',
    label: 'الهيئة المصرية العامة للمساحة',
    hint: 'مصر والسودان',
    method: CalculationMethod.egyptian,
  ),
  PrayerMethodOption(
    id: 'karachi',
    label: 'جامعة العلوم الإسلامية — كراتشي',
    hint: 'شبه القارة الهندية',
    method: CalculationMethod.karachi,
  ),
  PrayerMethodOption(
    id: 'kuwait',
    label: 'وزارة الأوقاف — الكويت',
    hint: 'دولة الكويت',
    method: CalculationMethod.kuwait,
  ),
  PrayerMethodOption(
    id: 'qatar',
    label: 'وزارة الأوقاف — قطر',
    hint: 'دولة قطر',
    method: CalculationMethod.qatar,
  ),
  PrayerMethodOption(
    id: 'turkey',
    label: 'رئاسة الشؤون الدينية — تركيا',
    hint: 'تركيا',
    method: CalculationMethod.turkey,
  ),
  PrayerMethodOption(
    id: 'north_america',
    label: 'الجمعية الإسلامية لأمريكا الشمالية',
    hint: 'أمريكا الشمالية',
    method: CalculationMethod.north_america,
  ),
];

const _defaultMethod = PrayerMethodOption(
  id: 'mwl',
  label: 'رابطة العالم الإسلامي',
  hint: 'الفجر 18° والعشاء 17° — الافتراضي',
  method: CalculationMethod.muslim_world_league,
);

PrayerMethodOption prayerMethodById(String? id) {
  for (final option in kPrayerMethodOptions) {
    if (option.id == id) {
      return option;
    }
  }

  return _defaultMethod;
}
