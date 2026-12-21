import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../utils/date_helpers.dart';

class HabitStore extends ChangeNotifier {
  HabitStore._(this._habits);

  factory HabitStore.seeded({DateTime? now}) {
    final DateTime today = dateOnly(now ?? DateTime.now());
    String past(int daysAgo) => dayKey(addDays(today, -daysAgo));

    return HabitStore._(<Habit>[
      Habit(
        id: 'hydrate',
        name: 'Drink water',
        icon: Icons.water_drop_rounded,
        toneIndex: 0,
        completedDays: <String>{
          past(0),
          past(1),
          past(2),
          past(4),
          past(6),
        },
      ),
      Habit(
        id: 'move',
        name: 'Move for 20 minutes',
        icon: Icons.directions_run_rounded,
        toneIndex: 1,
        completedDays: <String>{
          past(1),
          past(2),
          past(3),
          past(5),
          past(6),
        },
      ),
      Habit(
        id: 'read',
        name: 'Read 10 pages',
        icon: Icons.menu_book_rounded,
        toneIndex: 2,
        completedDays: <String>{
          past(0),
          past(1),
          past(3),
          past(4),
          past(6),
        },
      ),
      Habit(
        id: 'unplug',
        name: 'Unplug before bed',
        icon: Icons.bedtime_rounded,
        toneIndex: 3,
        completedDays: <String>{
          past(1),
          past(2),
          past(4),
          past(5),
        },
      ),
    ]);
  }

  final List<Habit> _habits;
  int _nextId = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get hasHabits => _habits.isNotEmpty;

  int get totalHabits => _habits.length;

  int doneCountOn(DateTime date) {
    return _habits.where((Habit habit) => habit.isDoneOn(date)).length;
  }

  double progressOn(DateTime date) {
    if (_habits.isEmpty) {
      return 0;
    }
    return doneCountOn(date) / _habits.length;
  }

  double get todayProgress => progressOn(DateTime.now());

  int get completedToday => doneCountOn(DateTime.now());

  int get currentStreak {
    final DateTime today = dateOnly(DateTime.now());
    int streak = 0;
    DateTime cursor = today;
    while (doneCountOn(cursor) > 0) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  double get weeklyConsistency {
    if (_habits.isEmpty) {
      return 0;
    }
    int checks = 0;
    for (final DateTime day in lastNDays(7)) {
      checks += doneCountOn(day);
    }
    return (checks / (_habits.length * 7)).clamp(0.0, 1.0);
  }

  int indexOf(Habit habit) {
    return _habits.indexWhere((Habit item) => item.id == habit.id);
  }

  void toggle(Habit habit, {DateTime? day}) {
    final int index = indexOf(habit);
    if (index < 0) {
      return;
    }
    final Habit target = _habits[index];
    final String key = dayKey(day ?? DateTime.now());
    if (!target.completedDays.remove(key)) {
      target.completedDays.add(key);
    }
    notifyListeners();
  }

  Habit addHabit({
    required String name,
    required IconData icon,
    int? toneIndex,
  }) {
    final Habit habit = Habit(
      id: 'habit_${DateTime.now().microsecondsSinceEpoch}_${_nextId++}',
      name: name,
      icon: icon,
      toneIndex: toneIndex ?? _habits.length % 5,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit({
    required String id,
    required String name,
    required IconData icon,
  }) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == id);
    if (index < 0) {
      return;
    }
    _habits[index] = _habits[index].copyWith(name: name, icon: icon);
    notifyListeners();
  }

  Habit? removeHabit(String id) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == id);
    if (index < 0) {
      return null;
    }
    final Habit removed = _habits.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreHabit(Habit habit, int index) {
    if (_habits.any((Habit item) => item.id == habit.id)) {
      return;
    }
    final int safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }
}
