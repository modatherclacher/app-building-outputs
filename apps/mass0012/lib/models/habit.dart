import 'package:flutter/foundation.dart';

/// Returns [date] with the time-of-day stripped so dates can be compared as
/// calendar days.
DateTime dayKey(DateTime date) => DateTime(date.year, date.month, date.day);

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.completedDays,
  });

  final String id;
  final String name;
  final String emoji;

  /// Every day the habit was checked, stored as day keys (midnight local).
  final Set<DateTime> completedDays;

  bool isDoneOn(DateTime day) =>
      completedDays.any((completed) => dayKey(completed) == dayKey(day));

  /// Consecutive completed days ending today, or ending yesterday when today
  /// is still unchecked (so a streak survives until the day is over).
  int streak() {
    final today = dayKey(DateTime.now());
    var cursor = isDoneOn(today) ? today : today.subtract(const Duration(days: 1));
    if (!isDoneOn(cursor)) return 0;
    var count = 0;
    while (isDoneOn(cursor)) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  Habit copyWith({String? name, String? emoji, Set<DateTime>? completedDays}) {
    return Habit(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      completedDays: completedDays ?? this.completedDays,
    );
  }
}
