import 'package:flutter/material.dart';

import '../utils/date_helpers.dart';

class HabitIconOption {
  const HabitIconOption(this.icon, this.label);

  final IconData icon;
  final String label;
}

const List<HabitIconOption> habitIconOptions = <HabitIconOption>[
  HabitIconOption(Icons.water_drop_rounded, 'Water'),
  HabitIconOption(Icons.directions_run_rounded, 'Movement'),
  HabitIconOption(Icons.menu_book_rounded, 'Reading'),
  HabitIconOption(Icons.self_improvement_rounded, 'Mindfulness'),
  HabitIconOption(Icons.bedtime_rounded, 'Sleep'),
  HabitIconOption(Icons.spa_rounded, 'Self care'),
  HabitIconOption(Icons.fitness_center_rounded, 'Strength'),
  HabitIconOption(Icons.phone_disabled_rounded, 'Unplug'),
  HabitIconOption(Icons.local_cafe_rounded, 'Slow morning'),
  HabitIconOption(Icons.eco_rounded, 'Outside'),
];

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.toneIndex,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  final String name;
  final IconData icon;
  final int toneIndex;
  final Set<String> completedDays;

  bool isDoneOn(DateTime date) => completedDays.contains(dayKey(date));

  int completionsInLast(DateTime end, int days) {
    int total = 0;
    for (final DateTime day in lastNDays(days, end: end)) {
      if (isDoneOn(day)) {
        total++;
      }
    }
    return total;
  }

  Habit copyWith({
    String? name,
    IconData? icon,
    int? toneIndex,
    Set<String>? completedDays,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      toneIndex: toneIndex ?? this.toneIndex,
      completedDays: completedDays ?? this.completedDays,
    );
  }
}
