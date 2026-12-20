import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore._(this._habits);

  factory HabitStore.seeded({DateTime? today}) {
    final now = today ?? DateTime.now();
    DateTime day(int daysAgo) =>
        DateTime(now.year, now.month, now.day - daysAgo);

    return HabitStore._([
      Habit(
        id: 'h1',
        name: 'Drink water',
        icon: Icons.water_drop_outlined,
        createdAt: day(30),
        completedDays: {
          Habit.dayKey(day(1)),
          Habit.dayKey(day(2)),
          Habit.dayKey(day(3)),
          Habit.dayKey(day(4)),
        },
      ),
      Habit(
        id: 'h2',
        name: 'Read 10 pages',
        icon: Icons.menu_book_outlined,
        createdAt: day(21),
        completedDays: {
          Habit.dayKey(day(1)),
          Habit.dayKey(day(2)),
          Habit.dayKey(day(5)),
        },
      ),
      Habit(
        id: 'h3',
        name: 'Move for 20 minutes',
        icon: Icons.directions_walk,
        createdAt: day(14),
        completedDays: {
          Habit.dayKey(day(2)),
          Habit.dayKey(day(4)),
        },
      ),
      Habit(
        id: 'h4',
        name: 'Tidy up for five minutes',
        icon: Icons.cleaning_services_outlined,
        createdAt: day(7),
        completedDays: {
          Habit.dayKey(day(3)),
        },
      ),
    ]);
  }

  final List<Habit> _habits;
  int _nextId = 5;

  List<Habit> get habits => List.unmodifiable(_habits);

  int get totalHabits => _habits.length;

  Habit? habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  int completedCount(DateTime date) =>
      _habits.where((habit) => habit.isCompletedOn(date)).length;

  double completionRatio(DateTime date) =>
      _habits.isEmpty ? 0 : completedCount(date) / _habits.length;

  int bestStreak(DateTime today) => _habits.fold<int>(
        0,
        (best, habit) => math.max(best, habit.currentStreak(today)),
      );

  int completionsInLast(int days, DateTime today) => _habits.fold<int>(
        0,
        (sum, habit) => sum + habit.completionsInLast(days, today),
      );

  void toggleHabit(String id, DateTime date) {
    final habit = habitById(id);
    if (habit == null) return;
    habit.toggleOn(date);
    notifyListeners();
  }

  void addHabit({required String name, required IconData icon}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(
      Habit(
        id: 'h${_nextId++}',
        name: trimmed,
        icon: icon,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void renameHabit(String id, String name) {
    final trimmed = name.trim();
    final habit = habitById(id);
    if (habit == null || trimmed.isEmpty) return;
    habit.name = trimmed;
    notifyListeners();
  }

  void removeHabit(String id) {
    final previousLength = _habits.length;
    _habits.removeWhere((habit) => habit.id == id);
    if (_habits.length != previousLength) notifyListeners();
  }
}
