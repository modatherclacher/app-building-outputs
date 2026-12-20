import 'package:flutter/material.dart';

enum DayPart { morning, afternoon, evening, anytime }

extension DayPartDetails on DayPart {
  String get label {
    switch (this) {
      case DayPart.morning:
        return 'Morning';
      case DayPart.afternoon:
        return 'Afternoon';
      case DayPart.evening:
        return 'Evening';
      case DayPart.anytime:
        return 'Anytime';
    }
  }

  String get helper {
    switch (this) {
      case DayPart.morning:
        return 'Start the day with intention';
      case DayPart.afternoon:
        return 'A steady midday check-in';
      case DayPart.evening:
        return 'Wind down and reflect';
      case DayPart.anytime:
        return 'Whenever it fits your day';
    }
  }

  IconData get icon {
    switch (this) {
      case DayPart.morning:
        return Icons.wb_twilight_rounded;
      case DayPart.afternoon:
        return Icons.wb_sunny_rounded;
      case DayPart.evening:
        return Icons.bedtime_rounded;
      case DayPart.anytime:
        return Icons.schedule_rounded;
    }
  }
}

@immutable
class HabitIconOption {
  const HabitIconOption(this.icon, this.label);

  final IconData icon;
  final String label;
}

const List<HabitIconOption> habitIconOptions = [
  HabitIconOption(Icons.water_drop_rounded, 'Water'),
  HabitIconOption(Icons.self_improvement_rounded, 'Stretch'),
  HabitIconOption(Icons.menu_book_rounded, 'Reading'),
  HabitIconOption(Icons.directions_walk_rounded, 'Walking'),
  HabitIconOption(Icons.bedtime_rounded, 'Sleep'),
  HabitIconOption(Icons.restaurant_rounded, 'Meal'),
  HabitIconOption(Icons.fitness_center_rounded, 'Workout'),
  HabitIconOption(Icons.edit_note_rounded, 'Journal'),
  HabitIconOption(Icons.medication_rounded, 'Medicine'),
  HabitIconOption(Icons.brush_rounded, 'Creative'),
  HabitIconOption(Icons.savings_rounded, 'Savings'),
  HabitIconOption(Icons.spa_rounded, 'Calm'),
  HabitIconOption(Icons.music_note_rounded, 'Music'),
  HabitIconOption(Icons.cleaning_services_rounded, 'Tidy up'),
];

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.part,
    required this.createdAt,
  });

  final String id;
  final String name;
  final IconData icon;
  final DayPart part;
  final DateTime createdAt;

  Habit copyWith({
    String? name,
    IconData? icon,
    DayPart? part,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      part: part ?? this.part,
      createdAt: createdAt,
    );
  }
}

@immutable
class HabitDeletion {
  const HabitDeletion({
    required this.habit,
    required this.index,
    required this.completions,
  });

  final Habit habit;
  final int index;
  final Set<String> completions;
}
