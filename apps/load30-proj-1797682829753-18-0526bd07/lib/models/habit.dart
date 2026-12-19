import 'package:flutter/material.dart';

import '../utils/dates.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    required DateTime createdAt,
    Set<String>? completedDays,
  })  : createdAt = dateOnly(createdAt),
        completedDays = completedDays ?? <String>{};

  final String id;
  String name;
  String emoji;
  Color color;
  final DateTime createdAt;
  final Set<String> completedDays;

  bool isDoneOn(DateTime date) => completedDays.contains(dayKey(date));

  int currentStreak(DateTime today) {
    var cursor = dateOnly(today);
    if (!isDoneOn(cursor)) {
      cursor = addDays(cursor, -1);
    }
    var streak = 0;
    while (isDoneOn(cursor)) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int bestStreak() {
    if (completedDays.isEmpty) return 0;
    final days = completedDays.map(parseDayKey).toList()..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < days.length; i++) {
      if (addDays(days[i - 1], 1) == days[i]) {
        run++;
      } else {
        run = 1;
      }
      if (run > best) best = run;
    }
    return best;
  }

  int doneInLastDays(DateTime today, int days) {
    final end = dateOnly(today);
    var count = 0;
    for (var i = 0; i < days; i++) {
      if (isDoneOn(addDays(end, -i))) count++;
    }
    return count;
  }

  bool existedOn(DateTime date) => !createdAt.isAfter(dateOnly(date));
}
