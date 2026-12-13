import 'dart:async';
import 'dart:math' as math;

import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../settings/settings_store.dart';
import 'cities.dart';
import 'prayer_methods.dart';

class PrayerScreen extends ConsumerStatefulWidget {
  const PrayerScreen({super.key});

  @override
  ConsumerState<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends ConsumerState<PrayerScreen> {
  double _latitude = 25.2048;
  double _longitude = 55.2708;
  String _locationName = 'دبي، الإمارات';

  bool _loadingLocation = false;
  String? _locationMessage;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _restoreLocation();
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _restoreLocation() async {
    final preferences = await SharedPreferences.getInstance();

    final latitude = preferences.getDouble('prayer_latitude');
    final longitude = preferences.getDouble('prayer_longitude');
    final locationName = preferences.getString('prayer_location_name');

    if (!mounted || latitude == null || longitude == null) {
      return;
    }

    setState(() {
      _latitude = latitude;
      _longitude = longitude;
      _locationName = locationName ?? 'الموقع المحفوظ';
    });
  }

  Future<void> _saveLocation({
    required double latitude,
    required double longitude,
    required String name,
  }) async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.setDouble('prayer_latitude', latitude);
    await preferences.setDouble('prayer_longitude', longitude);
    await preferences.setString('prayer_location_name', name);
  }

  CalculationParameters _parametersFor(AppSettings settings) {
    final parameters =
        prayerMethodById(settings.prayerCalcMethod).method.getParameters();

    parameters.madhab = settings.hanafiAsr ? Madhab.hanafi : Madhab.shafi;

    return parameters;
  }

  PrayerTimes _timesFor(CalculationParameters parameters) {
    return PrayerTimes.today(
      Coordinates(_latitude, _longitude),
      parameters,
    );
  }

  _NextPrayer _nextPrayerFrom(
    PrayerTimes times,
    CalculationParameters parameters,
  ) {
    final now = DateTime.now();

    final candidates = <_NextPrayer>[
      _NextPrayer(name: 'الفجر', time: times.fajr),
      _NextPrayer(name: 'الظهر', time: times.dhuhr),
      _NextPrayer(name: 'العصر', time: times.asr),
      _NextPrayer(name: 'المغرب', time: times.maghrib),
      _NextPrayer(name: 'العشاء', time: times.isha),
    ];

    for (final candidate in candidates) {
      if (candidate.time.isAfter(now)) {
        return candidate;
      }
    }

    final tomorrow = DateTime(now.year, now.month, now.day + 1);

    final fajr = PrayerTimes(
      Coordinates(_latitude, _longitude),
      DateComponents.from(tomorrow),
      parameters,
    ).fajr;

    return _NextPrayer(name: 'الفجر', time: fajr);
  }

  String _remainingText(Duration remaining) {
    if (remaining.isNegative) {
      return 'حان وقتها';
    }

    final hours = remaining.inHours;
    final minutes = remaining.inMinutes.remainder(60);

    if (hours == 0 && minutes == 0) {
      return 'بعد أقل من دقيقة';
    }

    if (hours == 0) {
      return 'بعد ${_unit(minutes, 'دقيقة', 'دقيقتين', 'دقائق')}';
    }

    if (minutes == 0) {
      return 'بعد ${_unit(hours, 'ساعة', 'ساعتين', 'ساعات')}';
    }

    return 'بعد ${_unit(hours, 'ساعة', 'ساعتين', 'ساعات')} '
        'و${_unit(minutes, 'دقيقة', 'دقيقتين', 'دقائق')}';
  }

  String _unit(int value, String singular, String dual, String plural) {
    if (value == 1) {
      return singular;
    }

    if (value == 2) {
      return dual;
    }

    if (value >= 3 && value <= 10) {
      return '$value $plural';
    }

    return '$value $singular';
  }

  double get _qiblaDirection {
    return Qibla(
      Coordinates(_latitude, _longitude),
    ).direction;
  }

  Future<void> _detectLocation() async {
    setState(() {
      _loadingLocation = true;
      _locationMessage = null;
    });

    try {
      final serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw Exception('فعّل خدمة الموقع على جهازك ثم حاول مرة أخرى');
      }

      var permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        throw Exception('لم يتم السماح للتطبيق باستخدام الموقع');
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception(
          'إذن الموقع مرفوض نهائياً؛ يمكنك اختيار المدينة يدوياً',
        );
      }

      final position = await Geolocator.getCurrentPosition();

      if (!mounted) {
        return;
      }

      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _locationName = 'موقعك الحالي';
        _locationMessage = 'تم تحديث المواقيت حسب موقعك';
      });

      await _saveLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        name: 'موقعك الحالي',
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _locationMessage = error
            .toString()
            .replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _loadingLocation = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final method = prayerMethodById(settings.prayerCalcMethod);
    final parameters = _parametersFor(settings);
    final times = _timesFor(parameters);
    final next = _nextPrayerFrom(times, parameters);
    final remaining = next.time.difference(DateTime.now());

    final prayers = <_PrayerItem>[
      _PrayerItem(
        name: 'الفجر',
        time: times.fajr,
        icon: Icons.brightness_4_outlined,
      ),
      _PrayerItem(
        name: 'الشروق',
        time: times.sunrise,
        icon: Icons.wb_twilight,
      ),
      _PrayerItem(
        name: 'الظهر',
        time: times.dhuhr,
        icon: Icons.light_mode_outlined,
      ),
      _PrayerItem(
        name: 'العصر',
        time: times.asr,
        icon: Icons.wb_sunny_outlined,
      ),
      _PrayerItem(
        name: 'المغرب',
        time: times.maghrib,
        icon: Icons.nights_stay_outlined,
      ),
      _PrayerItem(
        name: 'العشاء',
        time: times.isha,
        icon: Icons.dark_mode_outlined,
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 32),
      children: [
        Card(
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _locationName,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'مواقيت الصلاة واتجاه القبلة لهذا اليوم',
                ),
                const SizedBox(height: 4),
                Text(
                  'طريقة الحساب: ${method.label}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.access_time_filled,
                        size: 20,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'الصلاة القادمة: ${next.name} '
                          '${_formatTime(next.time)} — '
                          '${_remainingText(remaining)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed:
                          _loadingLocation ? null : _detectLocation,
                      icon: _loadingLocation
                          ? const SizedBox(
                              width: 17,
                              height: 17,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(
                              Icons.my_location,
                              size: 19,
                            ),
                      label: const Text('تحديد موقعي'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _selectCity,
                      icon: const Icon(
                        Icons.location_city,
                        size: 19,
                      ),
                      label: const Text('اختيار المدينة'),
                    ),
                  ],
                ),
                if (_locationMessage != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _locationMessage!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              for (var index = 0;
                  index < prayers.length;
                  index++) ...[
                ListTile(
                  tileColor: prayers[index].time.isAtSameMomentAs(next.time)
                      ? Theme.of(context)
                          .colorScheme
                          .secondaryContainer
                          .withValues(alpha: 0.5)
                      : null,
                  leading: Icon(
                    prayers[index].icon,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: Row(
                    children: [
                      Text(prayers[index].name),
                      if (prayers[index].time.isAtSameMomentAs(next.time)) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'القادمة',
                            style: TextStyle(
                              fontSize: 11,
                              color:
                                  Theme.of(context).colorScheme.onPrimary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  trailing: Text(
                    _formatTime(prayers[index].time),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (index != prayers.length - 1)
                  const Divider(height: 1),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        _QiblaCard(direction: _qiblaDirection),
        const SizedBox(height: 14),
        Text(
          'طريقة الحساب: ${method.label} (${method.hint}).\n'
          'المواقيت حساب فلكي تقريبي، وقد تختلف دقيقة أو دقيقتين '
          'عن تقويم المسجد أو الجهة الرسمية في مدينتك؛ '
          'ويمكنك تغيير طريقة الحساب من الإعدادات.',
          textAlign: TextAlign.center,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(height: 1.7),
        ),
      ],
    );
  }

  Future<void> _selectCity() async {
    final selected = await showModalBottomSheet<CityInfo>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.72,
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'اختر الدولة والمدينة',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.builder(
                    itemCount: kCities.length,
                    itemBuilder: (context, index) {
                      final city = kCities[index];

                      return ListTile(
                        leading:
                            const Icon(Icons.location_on_outlined),
                        title: Text(city.name),
                        subtitle: Text(city.country),
                        onTap: () {
                          Navigator.pop(context, city);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selected == null || !mounted) {
      return;
    }

    setState(() {
      _latitude = selected.latitude;
      _longitude = selected.longitude;
      _locationName = selected.label;
      _locationMessage = null;
    });

    await _saveLocation(
      latitude: selected.latitude,
      longitude: selected.longitude,
      name: selected.label,
    );
  }

  String _formatTime(DateTime time) {
    final localTime = time.toLocal();

    final hour =
        localTime.hour % 12 == 0 ? 12 : localTime.hour % 12;

    final minute =
        localTime.minute.toString().padLeft(2, '0');

    final period = localTime.hour < 12 ? 'ص' : 'م';

    return '$hour:$minute $period';
  }
}

class _PrayerItem {
  final String name;
  final DateTime time;
  final IconData icon;

  const _PrayerItem({
    required this.name,
    required this.time,
    required this.icon,
  });
}

class _NextPrayer {
  final String name;
  final DateTime time;

  const _NextPrayer({
    required this.name,
    required this.time,
  });
}

class _QiblaCard extends StatelessWidget {
  final double direction;

  const _QiblaCard({
    required this.direction,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Text(
              'اتجاه القبلة',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 5),
            Text(
              '${direction.toStringAsFixed(1)} درجة من الشمال',
            ),
            const SizedBox(height: 18),
            StreamBuilder<CompassEvent>(
              stream: FlutterCompass.events,
              builder: (context, snapshot) {
                final heading = snapshot.data?.heading;

                if (heading == null) {
                  return Column(
                    children: [
                      Icon(
                        Icons.explore_outlined,
                        size: 76,
                        color: Theme.of(context)
                            .colorScheme
                            .primary,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'البوصلة غير متاحة في المتصفح أو '
                        'على هذا الجهاز؛ استخدم الدرجة الموضحة أعلاه.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(height: 1.6),
                      ),
                    ],
                  );
                }

                final angle =
                    (direction - heading) * math.pi / 180;

                return Column(
                  children: [
                    Transform.rotate(
                      angle: angle,
                      child: Icon(
                        Icons.navigation,
                        size: 96,
                        color: Theme.of(context)
                            .colorScheme
                            .primary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'حرّك الجهاز حتى يشير السهم إلى أعلى',
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
