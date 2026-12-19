import 'package:flutter/material.dart';

String dayKey(DateTime date) {
  final d = DateTime(date.year, date.month, date.day);
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  String name;
  String emoji;
  Color color;
  final Set<String> completedDates;

  bool isDone(DateTime date) => completedDates.contains(dayKey(date));

  void toggle(DateTime date) {
    final key = dayKey(date);
    if (!completedDates.remove(key)) {
      completedDates.add(key);
    }
  }

  int currentStreak(DateTime today) {
    var streak = 0;
    var cursor = dateOnly(today);
    if (!isDone(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    while (isDone(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int completionsInLastDays(DateTime today, int days) {
    var count = 0;
    final end = dateOnly(today);
    for (var i = 0; i < days; i++) {
      if (isDone(end.subtract(Duration(days: i)))) count++;
    }
    return count;
  }
}
