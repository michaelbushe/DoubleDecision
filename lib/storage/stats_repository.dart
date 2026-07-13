import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/session.dart';

/// Persists training history and the current level using [SharedPreferences],
/// which works across every supported platform (mobile, desktop and web).
///
/// Exposed as a [ChangeNotifier] so the home and progress screens rebuild when
/// a session is saved.
class StatsRepository extends ChangeNotifier {
  StatsRepository(this._prefs);

  static const _sessionsKey = 'dd.sessions.v1';
  static const _levelKey = 'dd.level.v1';

  final SharedPreferences _prefs;

  static Future<StatsRepository> load() async {
    final prefs = await SharedPreferences.getInstance();
    return StatsRepository(prefs);
  }

  List<TrainingSession> sessions() {
    final raw = _prefs.getStringList(_sessionsKey) ?? const [];
    final list = <TrainingSession>[];
    for (final s in raw) {
      try {
        list.add(
          TrainingSession.fromJson(jsonDecode(s) as Map<String, dynamic>),
        );
      } catch (_) {
        // Skip any corrupt entry rather than losing the whole history.
      }
    }
    list.sort((a, b) => a.startedAtMs.compareTo(b.startedAtMs));
    return list;
  }

  /// The player's current level (1-based). Defaults to 1.
  int currentLevel() => _prefs.getInt(_levelKey) ?? 1;

  Future<void> setCurrentLevel(int level) async {
    await _prefs.setInt(_levelKey, level);
    notifyListeners();
  }

  Future<void> addSession(TrainingSession session) async {
    final raw = _prefs.getStringList(_sessionsKey) ?? <String>[];
    raw.add(jsonEncode(session.toJson()));
    await _prefs.setStringList(_sessionsKey, raw);
    notifyListeners();
  }

  /// The best (lowest) threshold ever achieved, or null if no sessions yet.
  double? bestThresholdMs() {
    final s = sessions();
    if (s.isEmpty) return null;
    return s.map((e) => e.thresholdMs).reduce((a, b) => a < b ? a : b);
  }

  /// Number of distinct calendar days on which the user trained, using the
  /// device's local time zone.
  int trainingDayStreak() {
    final s = sessions();
    if (s.isEmpty) return 0;
    final days =
        s
            .map((e) => DateTime.fromMillisecondsSinceEpoch(e.startedAtMs))
            .map((d) => DateTime(d.year, d.month, d.day))
            .toSet()
            .toList()
          ..sort();
    // Count the current consecutive-day streak ending today or yesterday.
    var streak = 1;
    for (var i = days.length - 1; i > 0; i--) {
      final diff = days[i].difference(days[i - 1]).inDays;
      if (diff == 1) {
        streak++;
      } else if (diff > 1) {
        break;
      }
    }
    final last = days.last;
    final today = DateTime.now();
    final todayDay = DateTime(today.year, today.month, today.day);
    final gap = todayDay.difference(last).inDays;
    return gap <= 1 ? streak : 0;
  }

  @visibleForTesting
  Future<void> clearAll() async {
    await _prefs.remove(_sessionsKey);
    await _prefs.remove(_levelKey);
    notifyListeners();
  }
}
