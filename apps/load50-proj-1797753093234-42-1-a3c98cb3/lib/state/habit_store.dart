import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get today => Habit.dayKey(DateTime.now());

  int get completedToday =>
      _habits.where((Habit habit) => habit.isDoneOn(today)).length;

  int get totalToday => _habits.length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  bool get allDone => _habits.isNotEmpty && completedToday == _habits.length;

  double completionRate(int days) {
    if (_habits.isEmpty || days <= 0) {
      return 0;
    }
    int done = 0;
    for (int i = 0; i < days; i++) {
      final DateTime day = today.subtract(Duration(days: i));
      done += _habits.where((Habit habit) => habit.isDoneOn(day)).length;
    }
    return done / (_habits.length * days);
  }

  int bestStreak() {
    int best = 0;
    for (final Habit habit in _habits) {
      final int value = habit.streak(today);
      if (value > best) {
        best = value;
      }
    }
    return best;
  }

  int doneOn(DateTime day) =>
      _habits.where((Habit habit) => habit.isDoneOn(day)).length;

  bool toggleToday(Habit habit) {
    habit.toggle(today);
    notifyListeners();
    return habit.isDoneOn(today);
  }

  void addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    _habits.add(
      Habit(
        id: 'habit_${_nextId++}',
        name: name,
        emoji: emoji,
        color: color,
        completedDates: <DateTime>{},
      ),
    );
    notifyListeners();
  }

  void updateHabit(
    Habit habit, {
    required String name,
    required String emoji,
    required Color color,
  }) {
    habit
      ..name = name
      ..emoji = emoji
      ..color = color;
    notifyListeners();
  }

  void deleteHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void _seed() {
    final DateTime now = today;

    final Habit water = Habit(
      id: 'habit_${_nextId++}',
      name: 'Drink 8 glasses of water',
      emoji: '💧',
      color: const Color(0xFF006A60),
      completedDates: <DateTime>{},
    );
    for (int i = 0; i <= 5; i++) {
      water.completedDates.add(now.subtract(Duration(days: i)));
    }

    final Habit read = Habit(
      id: 'habit_${_nextId++}',
      name: 'Read 10 pages',
      emoji: '📖',
      color: const Color(0xFF4A5C92),
      completedDates: <DateTime>{},
    );
    for (int i = 1; i <= 3; i++) {
      read.completedDates.add(now.subtract(Duration(days: i)));
    }

    final Habit walk = Habit(
      id: 'habit_${_nextId++}',
      name: 'Walk for 20 minutes',
      emoji: '🚶',
      color: const Color(0xFF3F6833),
      completedDates: <DateTime>{},
    );
    for (final int i in <int>[1, 2, 4]) {
      walk.completedDates.add(now.subtract(Duration(days: i)));
    }

    _habits.addAll(<Habit>[water, read, walk]);
  }
}
