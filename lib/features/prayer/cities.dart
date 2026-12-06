class CityInfo {
  final String name;
  final String country;
  final double latitude;
  final double longitude;

  const CityInfo({
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
  });

  String get label => '$name، $country';
}

const List<CityInfo> kCities = [
  CityInfo(
    name: 'القاهرة',
    country: 'مصر',
    latitude: 30.0444,
    longitude: 31.2357,
  ),
  CityInfo(
    name: 'الإسكندرية',
    country: 'مصر',
    latitude: 31.2001,
    longitude: 29.9187,
  ),
  CityInfo(
    name: 'الزقازيق',
    country: 'مصر',
    latitude: 30.5877,
    longitude: 31.5020,
  ),
  CityInfo(
    name: 'المنصورة',
    country: 'مصر',
    latitude: 31.0409,
    longitude: 31.3785,
  ),
  CityInfo(
    name: 'دبي',
    country: 'الإمارات',
    latitude: 25.2048,
    longitude: 55.2708,
  ),
  CityInfo(
    name: 'أبوظبي',
    country: 'الإمارات',
    latitude: 24.4539,
    longitude: 54.3773,
  ),
  CityInfo(
    name: 'الشارقة',
    country: 'الإمارات',
    latitude: 25.3463,
    longitude: 55.4209,
  ),
  CityInfo(
    name: 'العين',
    country: 'الإمارات',
    latitude: 24.1302,
    longitude: 55.8023,
  ),
  CityInfo(
    name: 'الرياض',
    country: 'السعودية',
    latitude: 24.7136,
    longitude: 46.6753,
  ),
  CityInfo(
    name: 'جدة',
    country: 'السعودية',
    latitude: 21.4858,
    longitude: 39.1925,
  ),
  CityInfo(
    name: 'مكة المكرمة',
    country: 'السعودية',
    latitude: 21.3891,
    longitude: 39.8579,
  ),
  CityInfo(
    name: 'المدينة المنورة',
    country: 'السعودية',
    latitude: 24.5247,
    longitude: 39.5692,
  ),
  CityInfo(
    name: 'الدوحة',
    country: 'قطر',
    latitude: 25.2854,
    longitude: 51.5310,
  ),
  CityInfo(
    name: 'الكويت',
    country: 'الكويت',
    latitude: 29.3759,
    longitude: 47.9774,
  ),
  CityInfo(
    name: 'المنامة',
    country: 'البحرين',
    latitude: 26.2285,
    longitude: 50.5860,
  ),
  CityInfo(
    name: 'مسقط',
    country: 'عُمان',
    latitude: 23.5880,
    longitude: 58.3829,
  ),
  CityInfo(
    name: 'عمّان',
    country: 'الأردن',
    latitude: 31.9454,
    longitude: 35.9284,
  ),
  CityInfo(
    name: 'بغداد',
    country: 'العراق',
    latitude: 33.3152,
    longitude: 44.3661,
  ),
  CityInfo(
    name: 'الخرطوم',
    country: 'السودان',
    latitude: 15.5007,
    longitude: 32.5599,
  ),
  CityInfo(
    name: 'الدار البيضاء',
    country: 'المغرب',
    latitude: 33.5731,
    longitude: -7.5898,
  ),
  CityInfo(
    name: 'إسطنبول',
    country: 'تركيا',
    latitude: 41.0082,
    longitude: 28.9784,
  ),
  CityInfo(
    name: 'لندن',
    country: 'بريطانيا',
    latitude: 51.5074,
    longitude: -0.1278,
  ),
  CityInfo(
    name: 'باريس',
    country: 'فرنسا',
    latitude: 48.8566,
    longitude: 2.3522,
  ),
  CityInfo(
    name: 'نيويورك',
    country: 'أمريكا',
    latitude: 40.7128,
    longitude: -74.0060,
  ),
  CityInfo(
    name: 'تورنتو',
    country: 'كندا',
    latitude: 43.6532,
    longitude: -79.3832,
  ),
];
