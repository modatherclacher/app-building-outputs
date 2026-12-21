import 'package:flutter/material.dart';

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });

  final String id;
  final String name;
  final IconData icon;
  final Color color;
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

class HabitPalette {
  HabitPalette._();

  static const Color blue = Color(0xFF2563EB);
  static const Color green = Color(0xFF047857);
  static const Color violet = Color(0xFF6D28D9);
  static const Color orange = Color(0xFFB83A0B);
  static const Color pink = Color(0xFFBE185D);
  static const Color teal = Color(0xFF0E7490);

  static const List<Color> options = [blue, green, violet, orange, pink, teal];
}

const List<IconData> habitIconOptions = [
  Icons.water_drop_rounded,
  Icons.directions_walk_rounded,
  Icons.self_improvement_rounded,
  Icons.menu_book_rounded,
  Icons.edit_note_rounded,
  Icons.bedtime_rounded,
  Icons.restaurant_rounded,
  Icons.cleaning_services_rounded,
  Icons.music_note_rounded,
  Icons.phone_iphone_rounded,
  Icons.fitness_center_rounded,
  Icons.favorite_rounded,
];
