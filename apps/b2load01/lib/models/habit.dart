import 'package:flutter/foundation.dart';

@immutable
class Habit {
  Habit({
    required this.id,
    required this.name,
    Set<DateTime>? completedDays,
  }) : completedDays = Set<DateTime>.from(completedDays ?? const <DateTime>{});

  final String id;
  final String name;

  /// Days on which this habit was completed, normalized to midnight.
  final Set<DateTime> completedDays;

  static DateTime _normalize(DateTime day) =>
      DateTime(day.year, day.month, day.day);

  bool isDoneOn(DateTime day) => completedDays.contains(_normalize(day));

  /// Consecutive completed days ending today (or yesterday if today is
  /// still pending, so streaks are not "lost" during the day).
  int currentStreak({DateTime? now}) {
    final today = _normalize(now ?? DateTime.now());
    var cursor =
        isDoneOn(today) ? today : today.subtract(const Duration(days: 1));
    var streak = 0;
    while (isDoneOn(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  Habit copyWith({String? name, Set<DateTime>? completedDays}) => Habit(
        id: id,
        name: name ?? this.name,
        completedDays: completedDays ?? this.completedDays,
      );
}
