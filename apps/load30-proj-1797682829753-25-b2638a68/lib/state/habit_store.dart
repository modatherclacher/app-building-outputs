import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? now}) : _reference = now ?? DateTime.now() {
    _seed();
  }

  final DateTime _reference;
  final List<Habit> _habits = <Habit>[];
  int _nextId = 0;

  DateTime get today => dateOnly(_reference);

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get completedToday =>
      _habits.where((habit) => habit.isCompletedOn(today)).length;

  int get totalHabits => _habits.length;

  double completionOn(DateTime date) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedOn(date) / _habits.length;
  }

  int completedOn(DateTime date) =>
      _habits.where((habit) => habit.isCompletedOn(date)).length;

  bool isDoneToday(Habit habit) => habit.isCompletedOn(today);

  int streakFor(Habit habit) => habit.streakThrough(today);

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.streakThrough(today);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  int get weeklyCheckIns {
    var total = 0;
    for (var i = 0; i < 7; i++) {
      total += completedOn(today.subtract(Duration(days: i)));
    }
    return total;
  }

  int get weeklyPossible => _habits.length * 7;

  double get weeklyCompletion {
    final possible = weeklyPossible;
    if (possible == 0) {
      return 0;
    }
    return weeklyCheckIns / possible;
  }

  List<DateTime> get lastSevenDays => List<DateTime>.generate(
        7,
        (index) => today.subtract(Duration(days: 6 - index)),
      );

  void toggleToday(Habit habit) {
    habit.toggle(today);
    notifyListeners();
  }

  Habit? addHabit({required String name, required IconData icon}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: trimmed,
      icon: icon,
      accentIndex: _habits.length % 3,
      createdAt: today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void _seed() {
    final day = today;
    _nextId = 0;

    void seedHabit(
      String id,
      String name,
      IconData icon,
      int accent, {
      required bool doneToday,
      required int streak,
    }) {
      final days = <String>{};
      var cursor = doneToday ? day : day.subtract(const Duration(days: 1));
      for (var i = 0; i < streak; i++) {
        days.add(dayKey(cursor));
        cursor = cursor.subtract(const Duration(days: 1));
      }
      for (final offset in <int>[8, 9, 11, 14]) {
        days.add(dayKey(day.subtract(Duration(days: streak + offset))));
      }
      _habits.add(
        Habit(
          id: id,
          name: name,
          icon: icon,
          accentIndex: accent,
          createdAt: day.subtract(const Duration(days: 30)),
          completedDays: days,
        ),
      );
      _nextId++;
    }

    seedHabit(
      'seed-water',
      'Drink 8 glasses of water',
      Icons.water_drop_rounded,
      0,
      doneToday: true,
      streak: 6,
    );
    seedHabit(
      'seed-read',
      'Read 20 pages',
      Icons.menu_book_rounded,
      1,
      doneToday: true,
      streak: 3,
    );
    seedHabit(
      'seed-stretch',
      'Morning stretch',
      Icons.self_improvement_rounded,
      2,
      doneToday: false,
      streak: 4,
    );
    seedHabit(
      'seed-walk',
      'Walk 8,000 steps',
      Icons.directions_walk_rounded,
      0,
      doneToday: true,
      streak: 2,
    );
    seedHabit(
      'seed-journal',
      'Write in journal',
      Icons.edit_note_rounded,
      1,
      doneToday: false,
      streak: 1,
    );
  }
}
