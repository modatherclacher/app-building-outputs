import 'package:flutter/material.dart';

/// A single habit and the set of days on which it was completed.
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final int id;
  final String name;
  final String emoji;
  final Color color;
  final Set<String> completedDays;

  bool isCompletedOn(DateTime day) => completedDays.contains(dateKey(day));

  void toggle(DateTime day) {
    final key = dateKey(day);
    if (!completedDays.remove(key)) {
      completedDays.add(key);
    }
  }

  /// Consecutive completed days ending on [day]. If [day] itself is not
  /// completed yet, the streak through the previous day is shown instead.
  int streak(DateTime day) {
    var cursor = DateUtils.dateOnly(day);
    if (!isCompletedOn(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var count = 0;
    while (isCompletedOn(cursor)) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }
}

/// Stable `yyyy-mm-dd` key for a calendar day.
String dateKey(DateTime day) {
  final date = DateUtils.dateOnly(day);
  final month = date.month.toString().padLeft(2, '0');
  final dayOfMonth = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$dayOfMonth';
}
