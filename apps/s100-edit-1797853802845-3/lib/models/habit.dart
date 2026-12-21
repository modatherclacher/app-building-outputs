import 'package:flutter/material.dart';

/// Number of whole days since 1970-01-01 for the given calendar date.
///
/// Using day numbers keeps check marks stable across time zones and daylight
/// saving changes.
int dayNumber(DateTime date) =>
    DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

/// The local calendar date [delta] days away from [date], at midnight.
DateTime addDays(DateTime date, int delta) =>
    DateTime(date.year, date.month, date.day + delta);

enum HabitCategory {
  hydration('Hydration', Icons.water_drop_rounded, Color(0xFF0B6E99)),
  move('Move', Icons.directions_run_rounded, Color(0xFF2E7D32)),
  mind('Mind', Icons.menu_book_rounded, Color(0xFF5B4BC4)),
  calm('Calm', Icons.self_improvement_rounded, Color(0xFF9A4F8B)),
  sleep('Sleep', Icons.bedtime_rounded, Color(0xFF3F5BA9)),
  other('Other', Icons.auto_awesome_rounded, Color(0xFFA15C00));

  const HabitCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.category,
    required this.createdAt,
    this.completedDays = const <int>{},
  });

  final String id;
  final String name;
  final HabitCategory category;
  final DateTime createdAt;

  /// Day numbers (see [dayNumber]) on which the habit was checked off.
  final Set<int> completedDays;

  bool isCompletedOn(DateTime date) => completedDays.contains(dayNumber(date));

  Habit copyWith({
    String? name,
    HabitCategory? category,
    Set<int>? completedDays,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      createdAt: createdAt,
      completedDays: completedDays ?? this.completedDays,
    );
  }

  Habit toggledOn(DateTime date) {
    final next = Set<int>.of(completedDays);
    final day = dayNumber(date);
    if (!next.add(day)) {
      next.remove(day);
    }
    return copyWith(completedDays: Set<int>.unmodifiable(next));
  }

  /// Consecutive days completed ending today, or ending yesterday when today
  /// has not been checked off yet.
  int currentStreak(DateTime today) {
    var day = dayNumber(today);
    if (!completedDays.contains(day)) {
      day -= 1;
    }
    var streak = 0;
    while (completedDays.contains(day)) {
      streak += 1;
      day -= 1;
    }
    return streak;
  }

  int bestStreak() {
    if (completedDays.isEmpty) return 0;
    final sorted = completedDays.toList()..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < sorted.length; i++) {
      if (sorted[i] == sorted[i - 1] + 1) {
        run += 1;
        if (run > best) best = run;
      } else {
        run = 1;
      }
    }
    return best;
  }

  /// Completed days within the last [days] calendar days ending on [today].
  int completionsInLastDays(DateTime today, int days) {
    final end = dayNumber(today);
    var count = 0;
    for (var i = 0; i < days; i++) {
      if (completedDays.contains(end - i)) count += 1;
    }
    return count;
  }
}
