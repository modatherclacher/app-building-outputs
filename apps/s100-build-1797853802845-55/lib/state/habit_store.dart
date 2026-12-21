import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/formatters.dart';

class DaySummary {
  const DaySummary({
    required this.day,
    required this.completed,
    required this.total,
  });

  final DateTime day;
  final int completed;
  final int total;

  double get ratio => total == 0 ? 0 : completed / total;

  bool get isToday => isSameDay(day, DateTime.now());
}

class HabitStore extends ChangeNotifier {
  HabitStore({bool seed = true}) {
    if (seed) _seedSampleHabits();
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get totalToday => _habits.length;

  int get completedToday {
    final today = dateOnly(DateTime.now());
    return _habits.where((habit) => habit.isDoneOn(today)).length;
  }

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  bool get allDoneToday => _habits.isNotEmpty && completedToday == totalToday;

  bool toggleToday(Habit habit) {
    final done = habit.toggleOn(DateTime.now());
    notifyListeners();
    return done;
  }

  void addHabit({required String name, required String emoji}) {
    final now = DateTime.now();
    _habits.add(
      Habit(
        id: 'habit-${now.microsecondsSinceEpoch}',
        name: name,
        emoji: emoji,
        createdAt: now,
      ),
    );
    notifyListeners();
  }

  void deleteHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    notifyListeners();
  }

  int currentStreakFor(Habit habit) => habit.currentStreak(DateTime.now());

  int get bestCurrentStreak {
    final now = DateTime.now();
    var best = 0;
    for (final habit in _habits) {
      best = math.max(best, habit.currentStreak(now));
    }
    return best;
  }

  int get totalCheckIns =>
      _habits.fold(0, (sum, habit) => sum + habit.totalCheckIns);

  /// Completion for each of the last seven days, oldest first.
  List<DaySummary> lastSevenDays() {
    final now = DateTime.now();
    final summaries = <DaySummary>[];
    for (var daysBack = 6; daysBack >= 0; daysBack--) {
      final day = DateTime(now.year, now.month, now.day - daysBack);
      final existing = _habits
          .where((habit) => !dateOnly(habit.createdAt).isAfter(day))
          .toList();
      final completed = existing.where((habit) => habit.isDoneOn(day)).length;
      summaries.add(
        DaySummary(day: day, completed: completed, total: existing.length),
      );
    }
    return summaries;
  }

  void _seedSampleHabits() {
    final now = DateTime.now();
    final templates = <({String name, String emoji, int ageInDays})>[
      (name: 'Drink water', emoji: '💧', ageInDays: 28),
      (name: 'Move for 10 minutes', emoji: '🏃', ageInDays: 21),
      (name: 'Read 5 pages', emoji: '📖', ageInDays: 18),
      (name: 'No screens before bed', emoji: '🌙', ageInDays: 14),
    ];

    for (var index = 0; index < templates.length; index++) {
      final template = templates[index];
      final createdAt = dateOnly(
        DateTime(now.year, now.month, now.day - template.ageInDays),
      );
      final habit = Habit(
        id: 'seed-$index',
        name: template.name,
        emoji: template.emoji,
        createdAt: createdAt,
      );

      // A deterministic slice of history so Progress has something to show.
      for (var daysBack = 1;
          daysBack <= math.min(template.ageInDays, 21);
          daysBack++) {
        final day = DateTime(now.year, now.month, now.day - daysBack);
        final skipped = (daysBack + index * 2) % 5 == 0;
        if (!skipped) {
          habit.completedDays.add(dayKey(day));
        }
      }
      _habits.add(habit);
    }
  }
}
