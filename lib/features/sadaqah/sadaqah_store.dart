import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SadaqahState {
  final Map<String, List<String>> logByDate;
  final int monthlyGoal;
  final String dedicatee;

  const SadaqahState({
    required this.logByDate,
    required this.monthlyGoal,
    required this.dedicatee,
  });

  factory SadaqahState.initial() => const SadaqahState(
        logByDate: {},
        monthlyGoal: 20,
        dedicatee: 'والدي ووالدتي رحمهما الله',
      );

  int get monthCount {
    final now = DateTime.now();
    final prefix = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    var total = 0;
    logByDate.forEach((date, deeds) {
      if (date.startsWith(prefix)) {
        total += deeds.length;
      }
    });
    return total;
  }

  int get totalCount {
    var total = 0;
    for (final deeds in logByDate.values) {
      total += deeds.length;
    }
    return total;
  }

  List<String> get todayDeeds {
    final now = DateTime.now();
    final key =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    return logByDate[key] ?? const [];
  }

  SadaqahState copyWith({
    Map<String, List<String>>? logByDate,
    int? monthlyGoal,
    String? dedicatee,
  }) {
    return SadaqahState(
      logByDate: logByDate ?? this.logByDate,
      monthlyGoal: monthlyGoal ?? this.monthlyGoal,
      dedicatee: dedicatee ?? this.dedicatee,
    );
  }
}

class SadaqahNotifier extends StateNotifier<SadaqahState> {
  SadaqahNotifier() : super(SadaqahState.initial()) {
    _load();
  }

  static const _logKey = 'sadaqah_log';
  static const _goalKey = 'sadaqah_goal';
  static const _dedicateeKey = 'sadaqah_dedicatee';

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> _load() async {
    try {
      final preferences = await SharedPreferences.getInstance();

      final rawLog = preferences.getString(_logKey);
      final log = <String, List<String>>{};

      if (rawLog != null) {
        final decoded = jsonDecode(rawLog) as Map<String, dynamic>;
        decoded.forEach((date, deeds) {
          log[date] = (deeds as List<dynamic>).cast<String>();
        });
      }

      state = state.copyWith(
        logByDate: log,
        monthlyGoal: preferences.getInt(_goalKey) ?? 20,
        dedicatee: preferences.getString(_dedicateeKey) ??
            'والدي ووالدتي رحمهما الله',
      );
    } catch (_) {
      // عند أي خطأ نبقى على القيم الابتدائية
    }
  }

  Future<void> _persist() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(_logKey, jsonEncode(state.logByDate));
      await preferences.setInt(_goalKey, state.monthlyGoal);
      await preferences.setString(_dedicateeKey, state.dedicatee);
    } catch (_) {
      // تجاهل أخطاء الحفظ
    }
  }

  void toggleDeed(String deed) {
    final key = _todayKey();
    final current = [...(state.logByDate[key] ?? const <String>[])];

    if (current.contains(deed)) {
      current.remove(deed);
    } else {
      current.add(deed);
    }

    final nextLog = {...state.logByDate};
    if (current.isEmpty) {
      nextLog.remove(key);
    } else {
      nextLog[key] = current;
    }

    state = state.copyWith(logByDate: nextLog);
    _persist();
  }

  bool isDoneToday(String deed) => state.todayDeeds.contains(deed);

  void setGoal(int goal) {
    state = state.copyWith(monthlyGoal: goal);
    _persist();
  }

  void setDedicatee(String name) {
    state = state.copyWith(dedicatee: name);
    _persist();
  }

  void clearAll() {
    state = SadaqahState.initial();
  }
}

final sadaqahProvider =
    StateNotifierProvider<SadaqahNotifier, SadaqahState>(
  (ref) => SadaqahNotifier(),
);
