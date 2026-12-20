import 'package:flutter/material.dart';

import '../utils/dates.dart';

enum HabitTone {
  forest('Forest', Color(0xFF2F6B4F), Color(0xFF86D6AC)),
  ocean('Ocean', Color(0xFF2E5FA3), Color(0xFF9FC6FF)),
  amber('Amber', Color(0xFF8A5A00), Color(0xFFFFC46B)),
  violet('Violet', Color(0xFF6B4BA3), Color(0xFFD4B8FF)),
  rose('Rose', Color(0xFF9C3F5B), Color(0xFFFFB1C8)),
  slate('Slate', Color(0xFF4B6070), Color(0xFFB4C9D9));

  const HabitTone(this.label, this.light, this.dark);

  final String label;
  final Color light;
  final Color dark;

  Color resolve(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;
}

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.tone,
    required Set<int> days,
    required DateTime createdAt,
  })  : days = Set.unmodifiable(days),
        createdAt = dateOnly(createdAt);

  static const Set<int> allDays = {1, 2, 3, 4, 5, 6, 7};
  static const Set<int> weekdays = {1, 2, 3, 4, 5};
  static const Set<int> weekends = {6, 7};

  final String id;
  final String name;
  final String emoji;
  final HabitTone tone;
  final Set<int> days;
  final DateTime createdAt;

  bool isScheduledOn(DateTime date) {
    final day = dateOnly(date);
    return !day.isBefore(createdAt) && days.contains(day.weekday);
  }

  String get scheduleLabel {
    if (_sameDays(days, allDays)) return 'Every day';
    if (_sameDays(days, weekdays)) return 'Weekdays';
    if (_sameDays(days, weekends)) return 'Weekends';
    final sorted = days.toList()..sort();
    return sorted.map((day) => weekdayShortNames[day - 1]).join(', ');
  }

  Habit copyWith({
    String? name,
    String? emoji,
    HabitTone? tone,
    Set<int>? days,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      tone: tone ?? this.tone,
      days: days ?? this.days,
      createdAt: createdAt,
    );
  }

  static bool _sameDays(Set<int> a, Set<int> b) =>
      a.length == b.length && a.containsAll(b);
}
