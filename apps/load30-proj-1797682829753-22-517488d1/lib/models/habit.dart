import 'package:flutter/material.dart';

DateTime dayOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime shiftDay(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

const List<String> weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> monthNames = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String formatFriendlyDate(DateTime date) {
  final weekday = weekdayNames[date.weekday - 1];
  final month = monthNames[date.month - 1];
  return '$weekday, $month ${date.day}';
}

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.createdAt,
    Set<DateTime>? completedDays,
  }) : completedDays = completedDays ?? <DateTime>{};

  final String id;
  final String name;
  final IconData icon;
  final DateTime createdAt;
  final Set<DateTime> completedDays;

  bool isCompletedOn(DateTime date) => completedDays.contains(dayOnly(date));

  void toggleOn(DateTime date) {
    final key = dayOnly(date);
    if (!completedDays.remove(key)) {
      completedDays.add(key);
    }
  }

  int currentStreak([DateTime? reference]) {
    final today = dayOnly(reference ?? DateTime.now());
    var cursor = completedDays.contains(today)
        ? today
        : shiftDay(today, -1);
    var count = 0;
    while (completedDays.contains(cursor)) {
      count++;
      cursor = shiftDay(cursor, -1);
    }
    return count;
  }

  int get bestStreak {
    if (completedDays.isEmpty) return 0;
    final sorted = completedDays.toList()..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < sorted.length; i++) {
      if (sorted[i] == shiftDay(sorted[i - 1], 1)) {
        run++;
        if (run > best) best = run;
      } else {
        run = 1;
      }
    }
    return best;
  }
}
