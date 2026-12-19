import 'package:flutter/material.dart';

String dayKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.accentIndex,
    required this.createdAt,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  String name;
  IconData icon;
  int accentIndex;
  final DateTime createdAt;
  final Set<String> completedDays;

  bool isCompletedOn(DateTime date) => completedDays.contains(dayKey(date));

  void toggle(DateTime date) {
    final key = dayKey(date);
    if (!completedDays.remove(key)) {
      completedDays.add(key);
    }
  }

  int streakThrough(DateTime reference) {
    var cursor = dateOnly(reference);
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

  int get totalCompletions => completedDays.length;
}
