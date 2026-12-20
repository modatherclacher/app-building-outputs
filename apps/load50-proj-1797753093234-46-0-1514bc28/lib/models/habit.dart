import 'package:flutter/material.dart';

import '../utils/dates.dart';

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

  bool isCompleted(DateTime day) => completedDates.contains(dateKey(day));

  int get totalCheckIns => completedDates.length;

  void toggle(DateTime day) {
    final String key = dateKey(day);
    if (!completedDates.add(key)) {
      completedDates.remove(key);
    }
  }
}
