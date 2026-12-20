import 'package:flutter/material.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    required this.completedDates,
  });

  final String id;
  String name;
  String emoji;
  Color color;
  final Set<DateTime> completedDates;

  static DateTime dayKey(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  bool isDoneOn(DateTime day) => completedDates.contains(dayKey(day));

  void toggle(DateTime day) {
    final DateTime key = dayKey(day);
    if (!completedDates.add(key)) {
      completedDates.remove(key);
    }
  }

  int streak(DateTime today) {
    DateTime cursor = dayKey(today);
    if (!completedDates.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    int count = 0;
    while (completedDates.contains(cursor)) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  int completionsInLast(int days, DateTime today) {
    int count = 0;
    for (int i = 0; i < days; i++) {
      if (isDoneOn(today.subtract(Duration(days: i)))) {
        count++;
      }
    }
    return count;
  }
}
