import 'package:flutter/material.dart';

import '../utils/dates.dart';

@immutable
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    required DateTime createdOn,
    Set<String>? completions,
  })  : createdOn = dateOnly(createdOn),
        completions = <String>{...?completions};

  final String id;
  final String name;
  final String emoji;
  final Color color;
  final DateTime createdOn;
  final Set<String> completions;

  bool isCompletedOn(DateTime date) => completions.contains(dateKey(date));

  bool isTrackedOn(DateTime date) => !dateOnly(date).isBefore(createdOn);

  int get totalCompletions => completions.length;

  int currentStreak(DateTime today) {
    var cursor = dateOnly(today);
    if (!isCompletedOn(cursor)) {
      cursor = addDays(cursor, -1);
    }
    var streak = 0;
    while (!cursor.isBefore(createdOn) && isCompletedOn(cursor)) {
      streak += 1;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int bestStreak(DateTime today) {
    final end = dateOnly(today);
    var cursor = createdOn;
    var running = 0;
    var best = 0;
    while (!cursor.isAfter(end)) {
      if (isCompletedOn(cursor)) {
        running += 1;
        if (running > best) {
          best = running;
        }
      } else {
        running = 0;
      }
      cursor = addDays(cursor, 1);
    }
    return best;
  }

  Habit copyWith({
    String? name,
    String? emoji,
    Color? color,
    DateTime? createdOn,
    Set<String>? completions,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      color: color ?? this.color,
      createdOn: createdOn ?? this.createdOn,
      completions: completions ?? this.completions,
    );
  }
}
