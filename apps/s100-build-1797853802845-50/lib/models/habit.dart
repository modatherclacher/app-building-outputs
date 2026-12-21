import 'package:flutter/material.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    required this.createdAt,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final Color color;
  final DateTime createdAt;
  final Set<String> completedDates;

  static String dayKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  bool isDoneOn(DateTime date) => completedDates.contains(dayKey(date));

  bool get isDoneToday => isDoneOn(DateTime.now());

  int get totalCheckIns => completedDates.length;

  int get streak {
    final now = DateTime.now();
    var cursor = DateTime(now.year, now.month, now.day);
    if (!isDoneOn(cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    var count = 0;
    while (isDoneOn(cursor)) {
      count++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return count;
  }

  String get streakLabel {
    final value = streak;
    if (value == 0) return 'Ready when you are';
    return value == 1 ? '1 day streak' : '$value day streak';
  }
}

class HabitOptions {
  static const List<String> emojis = [
    '💧',
    '📖',
    '🏃',
    '🧘',
    '🥗',
    '😴',
    '✍️',
    '🎸',
    '🧹',
    '🌿',
  ];

  static const List<Color> colors = [
    Color(0xFF2F6FED),
    Color(0xFF2E8B57),
    Color(0xFFD99A1E),
    Color(0xFF8B5CF6),
    Color(0xFFE05A8A),
    Color(0xFF12A4A4),
  ];

  static const List<String> suggestions = [
    'Drink a glass of water',
    'Stretch for 5 minutes',
    'Read 10 pages',
    'Step outside for fresh air',
  ];
}
