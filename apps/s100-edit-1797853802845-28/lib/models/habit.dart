import 'package:flutter/material.dart';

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

const List<String> weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<Color> habitPalette = <Color>[
  Color(0xFF2F6F63),
  Color(0xFF9A4B3A),
  Color(0xFF5B4B9A),
  Color(0xFF2F5D8A),
  Color(0xFF8A6A1F),
  Color(0xFF8A3A62),
];

const List<String> habitEmoji = <String>[
  '💧',
  '🏃',
  '📖',
  '🧘',
  '🥗',
  '😴',
  '🧹',
  '✍️',
  '🎯',
  '☀️',
];

String dateKey(DateTime date) {
  final String year = date.year.toString().padLeft(4, '0');
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

DateTime dayOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime? parseDateKey(String key) {
  final List<String> parts = key.split('-');
  if (parts.length != 3) {
    return null;
  }
  final int? year = int.tryParse(parts[0]);
  final int? month = int.tryParse(parts[1]);
  final int? day = int.tryParse(parts[2]);
  if (year == null || month == null || day == null) {
    return null;
  }
  return DateTime(year, month, day);
}

String formatLongDate(DateTime date) =>
    '${weekdayNames[date.weekday - 1]}, ${monthNames[date.month - 1]} ${date.day}';

String formatShortDate(DateTime date) =>
    '${monthNames[date.month - 1]} ${date.day}';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.accent,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final Color accent;
  final Set<String> completedDates;

  Habit copyWith({
    String? name,
    String? emoji,
    Color? accent,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      accent: accent ?? this.accent,
      completedDates: completedDates,
    );
  }
}
