import 'package:flutter/material.dart';

String dayKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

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

  bool isDone(DateTime date) => completedDays.contains(dayKey(date));

  void setDone(DateTime date, bool done) {
    final key = dayKey(date);
    if (done) {
      completedDays.add(key);
    } else {
      completedDays.remove(key);
    }
  }

  int streak(DateTime today) {
    var cursor = DateUtils.dateOnly(today);
    if (!isDone(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var count = 0;
    while (isDone(cursor)) {
      count += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  int completionsInLastDays(DateTime today, int days) {
    var count = 0;
    final base = DateUtils.dateOnly(today);
    for (var i = 0; i < days; i++) {
      if (isDone(base.subtract(Duration(days: i)))) count += 1;
    }
    return count;
  }
}
