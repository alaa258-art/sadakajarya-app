import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  final double quranFontSize;
  final bool quranReminderEnabled;
  final String quranReminderTime;
  final bool adhkarReminderEnabled;
  final bool weeklyDigestEnabled;
  final bool cloudSyncEnabled;
  final String prayerCalcMethod;
  final bool hanafiAsr;

  const AppSettings({
    this.quranFontSize = 25,
    this.quranReminderEnabled = false,
    this.quranReminderTime = '05:30',
    this.adhkarReminderEnabled = false,
    this.weeklyDigestEnabled = false,
    this.cloudSyncEnabled = false,
    this.prayerCalcMethod = 'mwl',
    this.hanafiAsr = false,
  });

  AppSettings copyWith({
    double? quranFontSize,
    bool? quranReminderEnabled,
    String? quranReminderTime,
    bool? adhkarReminderEnabled,
    bool? weeklyDigestEnabled,
    bool? cloudSyncEnabled,
    String? prayerCalcMethod,
    bool? hanafiAsr,
  }) {
    return AppSettings(
      quranFontSize: quranFontSize ?? this.quranFontSize,
      quranReminderEnabled:
          quranReminderEnabled ?? this.quranReminderEnabled,
      quranReminderTime: quranReminderTime ?? this.quranReminderTime,
      adhkarReminderEnabled:
          adhkarReminderEnabled ?? this.adhkarReminderEnabled,
      weeklyDigestEnabled: weeklyDigestEnabled ?? this.weeklyDigestEnabled,
      cloudSyncEnabled: cloudSyncEnabled ?? this.cloudSyncEnabled,
      prayerCalcMethod: prayerCalcMethod ?? this.prayerCalcMethod,
      hanafiAsr: hanafiAsr ?? this.hanafiAsr,
    );
  }
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier() : super(const AppSettings()) {
    _load();
  }

  static const _fontSizeKey = 'quran_font_size';
  static const _quranReminderKey = 'quran_reminder_enabled';
  static const _quranReminderTimeKey = 'quran_reminder_time';
  static const _adhkarKey = 'adhkar_reminder_enabled';
  static const _weeklyKey = 'weekly_digest_enabled';
  static const _cloudKey = 'cloud_sync_enabled';
  static const _prayerMethodKey = 'prayer_calc_method';
  static const _hanafiAsrKey = 'prayer_hanafi_asr';

  Future<void> _load() async {
    try {
      final preferences = await SharedPreferences.getInstance();

      state = AppSettings(
        quranFontSize:
            preferences.getDouble(_fontSizeKey) ?? 25,
        quranReminderEnabled:
            preferences.getBool(_quranReminderKey) ?? false,
        quranReminderTime:
            preferences.getString(_quranReminderTimeKey) ?? '05:30',
        adhkarReminderEnabled:
            preferences.getBool(_adhkarKey) ?? false,
        weeklyDigestEnabled:
            preferences.getBool(_weeklyKey) ?? false,
        cloudSyncEnabled:
            preferences.getBool(_cloudKey) ?? false,
        prayerCalcMethod:
            preferences.getString(_prayerMethodKey) ?? 'mwl',
        hanafiAsr: preferences.getBool(_hanafiAsrKey) ?? false,
      );
    } catch (_) {
      // نبقى على القيم الافتراضية
    }
  }

  Future<void> _persist() async {
    try {
      final preferences = await SharedPreferences.getInstance();

      await Future.wait([
        preferences.setDouble(_fontSizeKey, state.quranFontSize),
        preferences.setBool(
            _quranReminderKey, state.quranReminderEnabled),
        preferences.setString(
            _quranReminderTimeKey, state.quranReminderTime),
        preferences.setBool(_adhkarKey, state.adhkarReminderEnabled),
        preferences.setBool(_weeklyKey, state.weeklyDigestEnabled),
        preferences.setBool(_cloudKey, state.cloudSyncEnabled),
        preferences.setString(_prayerMethodKey, state.prayerCalcMethod),
        preferences.setBool(_hanafiAsrKey, state.hanafiAsr),
      ]);
    } catch (_) {
      // تجاهل أخطاء الحفظ
    }
  }

  void setFontSize(double size) {
    state = state.copyWith(quranFontSize: size.clamp(16, 40));
    _persist();
  }

  void toggleQuranReminder(bool enabled) {
    state = state.copyWith(quranReminderEnabled: enabled);
    _persist();
  }

  void setQuranReminderTime(String time) {
    state = state.copyWith(quranReminderTime: time);
    _persist();
  }

  void toggleAdhkar(bool enabled) {
    state = state.copyWith(adhkarReminderEnabled: enabled);
    _persist();
  }

  void toggleWeeklyDigest(bool enabled) {
    state = state.copyWith(weeklyDigestEnabled: enabled);
    _persist();
  }

  void toggleCloudSync(bool enabled) {
    state = state.copyWith(cloudSyncEnabled: enabled);
    _persist();
  }

  void setPrayerCalcMethod(String id) {
    state = state.copyWith(prayerCalcMethod: id);
    _persist();
  }

  void setHanafiAsr(bool enabled) {
    state = state.copyWith(hanafiAsr: enabled);
    _persist();
  }

  void resetAll() {
    state = const AppSettings();
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>(
  (ref) => SettingsNotifier(),
);
