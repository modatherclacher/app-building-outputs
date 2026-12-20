import 'package:flutter/material.dart';

String dayKey(DateTime date) {
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '${date.year.toString().padLeft(4, '0')}-$month-$day';
}

DateTime dayOnly(DateTime date) => DateTime(date.year, date.month, date.day);

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.createdAt,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  String name;
  IconData icon;
  Color color;
  final DateTime createdAt;
  final Set<String> completedDays;

  bool isCompletedOn(DateTime day) => completedDays.contains(dayKey(day));

  void setCompleted(DateTime day, bool completed) {
    final String key = dayKey(day);
    if (completed) {
      completedDays.add(key);
    } else {
      completedDays.remove(key);
    }
  }

  int currentStreak({DateTime? today}) {
    var cursor = dayOnly(today ?? DateTime.now());
    if (!isCompletedOn(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isCompletedOn(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int bestStreak() {
    if (completedDays.isEmpty) {
      return 0;
    }
    final List<DateTime> days =
        completedDays.map(DateTime.parse).toList()..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < days.length; i++) {
      final int gap = days[i].difference(days[i - 1]).inDays;
      if (gap == 1) {
        run++;
        if (run > best) {
          best = run;
        }
      } else if (gap > 1) {
        run = 1;
      }
    }
    return best;
  }
}
