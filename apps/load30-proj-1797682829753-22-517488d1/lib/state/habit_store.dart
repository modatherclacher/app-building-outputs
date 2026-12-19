import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? now}) {
    _seed(now ?? DateTime.now());
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get today => dayOnly(DateTime.now());

  int get totalHabits => _habits.length;

  int get completedToday =>
      _habits.where((habit) => habit.isCompletedOn(today)).length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  int get totalCompletions =>
      _habits.fold<int>(0, (sum, habit) => sum + habit.completedDays.length);

  int get bestStreak => _habits.fold<int>(
        0,
        (best, habit) => habit.bestStreak > best ? habit.bestStreak : best,
      );

  int completedOn(DateTime day) =>
      _habits.where((habit) => habit.isCompletedOn(day)).length;

  double completionOn(DateTime day) =>
      _habits.isEmpty ? 0 : completedOn(day) / _habits.length;

  int completionsBetween(DateTime start, DateTime end) {
    var total = 0;
    for (final habit in _habits) {
      for (final day in habit.completedDays) {
        if (!day.isBefore(start) && !day.isAfter(end)) total++;
      }
    }
    return total;
  }

  List<DateTime> lastDays(int count) {
    final end = today;
    return List<DateTime>.generate(
      count,
      (index) => shiftDay(end, index - (count - 1)),
    );
  }

  void toggleHabit(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        habit.toggleOn(today);
        notifyListeners();
        return;
      }
    }
  }

  void addHabit(String name, IconData icon) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(
      Habit(
        id: 'habit-${_nextId++}',
        name: trimmed,
        icon: icon,
        createdAt: today,
      ),
    );
    notifyListeners();
  }

  void removeHabit(String id) {
    final before = _habits.length;
    _habits.removeWhere((habit) => habit.id == id);
    if (_habits.length != before) notifyListeners();
  }

  void resetToday() {
    var changed = false;
    final key = today;
    for (final habit in _habits) {
      if (habit.completedDays.remove(key)) changed = true;
    }
    if (changed) notifyListeners();
  }

  void clearAllCheckIns() {
    var changed = false;
    for (final habit in _habits) {
      if (habit.completedDays.isNotEmpty) {
        habit.completedDays.clear();
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  void _seed(DateTime reference) {
    final start = dayOnly(reference);
    final seeds = <({String name, IconData icon})>[
      (name: 'Drink water', icon: Icons.water_drop_outlined),
      (name: 'Read 10 pages', icon: Icons.menu_book_outlined),
      (name: 'Stretch for 5 minutes', icon: Icons.self_improvement_outlined),
      (name: 'Write in journal', icon: Icons.edit_note_outlined),
      (name: 'Walk outside', icon: Icons.directions_walk_outlined),
    ];

    for (var index = 0; index < seeds.length; index++) {
      final completed = <DateTime>{};
      for (var offset = 1; offset <= 10; offset++) {
        if ((offset + index * 2) % 4 != 0) {
          completed.add(shiftDay(start, -offset));
        }
      }
      if (index < 2) completed.add(start);
      _habits.add(
        Habit(
          id: 'habit-${_nextId++}',
          name: seeds[index].name,
          icon: seeds[index].icon,
          createdAt: shiftDay(start, -10),
          completedDays: completed,
        ),
      );
    }
  }
}
