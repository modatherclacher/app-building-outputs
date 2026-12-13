import 'package:flutter/foundation.dart';

/// Canonical `yyyy-MM-dd` key for a local calendar day.
String dayKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.completedDates,
  });

  final String id;
  final String name;
  final String emoji;

  /// Keys (see [dayKey]) of the days this habit was checked off.
  final Set<String> completedDates;

  bool isDoneOn(String day) => completedDates.contains(day);

  /// Consecutive days completed, ending today (or yesterday if today is
  /// still unchecked, so an active streak is not "lost" during the day).
  int get currentStreak {
    var now = DateTime.now();
    var day = DateTime(now.year, now.month, now.day);
    if (!isDoneOn(dayKey(day))) {
      day = day.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isDoneOn(dayKey(day))) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  Habit copyWith({String? name, String? emoji, Set<String>? completedDates}) {
    return Habit(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      completedDates: completedDates ?? this.completedDates,
    );
  }
}
