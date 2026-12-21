import 'package:flutter/material.dart';

import '../utils/dates.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  String name;
  String emoji;
  Color color;
  final Set<String> completedDays;

  bool isDone(DateTime day) => completedDays.contains(dayKey(day));

  void toggle(DateTime day) {
    final String key = dayKey(day);
    if (!completedDays.add(key)) {
      completedDays.remove(key);
    }
  }

  int get currentStreak {
    DateTime day = dateOnly(DateTime.now());
    if (!completedDays.contains(dayKey(day))) {
      day = day.subtract(const Duration(days: 1));
    }
    int count = 0;
    while (completedDays.contains(dayKey(day))) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }

  int get bestStreak {
    if (completedDays.isEmpty) {
      return 0;
    }
    final List<DateTime> days = completedDays.map(DateTime.parse).toList()
      ..sort();
    int best = 1;
    int run = 1;
    for (int index = 1; index < days.length; index++) {
      if (days[index].difference(days[index - 1]).inDays == 1) {
        run++;
      } else {
        run = 1;
      }
      if (run > best) {
        best = run;
      }
    }
    return best;
  }

  int completionsInLastDays(int days, {DateTime? today}) {
    final DateTime end = dateOnly(today ?? DateTime.now());
    int count = 0;
    for (int offset = 0; offset < days; offset++) {
      final DateTime day = end.subtract(Duration(days: offset));
      if (completedDays.contains(dayKey(day))) {
        count++;
      }
    }
    return count;
  }

  double completionRate(int days, {DateTime? today}) {
    if (days <= 0) {
      return 0;
    }
    return completionsInLastDays(days, today: today) / days;
  }
}
