import 'package:flutter/material.dart';

enum HabitTime { morning, midday, evening }

extension HabitTimeDetails on HabitTime {
  String get label {
    switch (this) {
      case HabitTime.morning:
        return 'Morning';
      case HabitTime.midday:
        return 'Midday';
      case HabitTime.evening:
        return 'Evening';
    }
  }

  IconData get icon {
    switch (this) {
      case HabitTime.morning:
        return Icons.wb_twilight_rounded;
      case HabitTime.midday:
        return Icons.light_mode_rounded;
      case HabitTime.evening:
        return Icons.nights_stay_rounded;
    }
  }
}

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.title,
    required this.icon,
    required this.time,
  });

  final String id;
  final String title;
  final IconData icon;
  final HabitTime time;

  Habit copyWith({
    String? title,
    IconData? icon,
    HabitTime? time,
  }) {
    return Habit(
      id: id,
      title: title ?? this.title,
      icon: icon ?? this.icon,
      time: time ?? this.time,
    );
  }
}

@immutable
class DayProgress {
  const DayProgress({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get ratio => total == 0 ? 0 : completed / total;
}
