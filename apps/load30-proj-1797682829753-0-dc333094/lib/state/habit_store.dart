import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/habit.dart';

class DayCompletion {
  const DayCompletion({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get ratio => total == 0 ? 0 : completed / total;
}

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? now}) : today = DateUtils.dateOnly(now ?? DateTime.now()) {
    _seed();
  }

  final DateTime today;
  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  List<Habit> get habits => List.unmodifiable(_habits);
  bool get isEmpty => _habits.isEmpty;
  int get totalHabits => _habits.length;
  int get completedToday => _habits.where((h) => h.isDone(today)).length;
  double get todayProgress => totalHabits == 0 ? 0 : completedToday / totalHabits;

  int get totalCheckIns =>
      _habits.fold(0, (sum, habit) => sum + habit.completedDays.length);

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final value = habit.streak(today);
      if (value > best) best = value;
    }
    return best;
  }

  List<DayCompletion> get lastSevenDays {
    final days = <DayCompletion>[];
    for (var offset = 6; offset >= 0; offset--) {
      final date = today.subtract(Duration(days: offset));
      days.add(
        DayCompletion(
          date: date,
          completed: _habits.where((h) => h.isDone(date)).length,
          total: _habits.length,
        ),
      );
    }
    return days;
  }

  int get weekCheckIns {
    var count = 0;
    for (var offset = 0; offset < 7; offset++) {
      final date = today.subtract(Duration(days: offset));
      count += _habits.where((h) => h.isDone(date)).length;
    }
    return count;
  }

  int get weekPossible => totalHabits * 7;

  double get weekProgress {
    final possible = weekPossible;
    return possible == 0 ? 0 : weekCheckIns / possible;
  }

  void toggle(String id, DateTime date) {
    final habit = _find(id);
    if (habit == null) return;
    habit.setDone(date, !habit.isDone(date));
    notifyListeners();
  }

  void markAllDone() {
    var changed = false;
    for (final habit in _habits) {
      if (!habit.isDone(today)) {
        habit.setDone(today, true);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  void clearToday() {
    var changed = false;
    for (final habit in _habits) {
      if (habit.isDone(today)) {
        habit.setDone(today, false);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  void addHabit({
    required String name,
    required IconData icon,
    required Color color,
  }) {
    _habits.add(
      Habit(
        id: 'habit-${_nextId++}',
        name: name.trim(),
        icon: icon,
        color: color,
        createdAt: today,
      ),
    );
    notifyListeners();
  }

  void updateHabit({
    required String id,
    required String name,
    required IconData icon,
    required Color color,
  }) {
    final habit = _find(id);
    if (habit == null) return;
    habit
      ..name = name.trim()
      ..icon = icon
      ..color = color;
    notifyListeners();
  }

  void deleteHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    notifyListeners();
  }

  Habit? _find(String id) {
    for (final habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  void _seed() {
    final water = Habit(
      id: 'habit-${_nextId++}',
      name: 'Drink water',
      icon: Icons.water_drop_outlined,
      color: const Color(0xFF2E9E90),
      createdAt: today.subtract(const Duration(days: 30)),
    );
    for (var i = 0; i <= 5; i++) {
      water.setDone(today.subtract(Duration(days: i)), true);
    }

    final read = Habit(
      id: 'habit-${_nextId++}',
      name: 'Read 20 minutes',
      icon: Icons.menu_book_outlined,
      color: const Color(0xFF6C7BD1),
      createdAt: today.subtract(const Duration(days: 24)),
    );
    for (final i in [1, 2, 4]) {
      read.setDone(today.subtract(Duration(days: i)), true);
    }

    final walk = Habit(
      id: 'habit-${_nextId++}',
      name: 'Walk outside',
      icon: Icons.directions_walk,
      color: const Color(0xFF4C9A5C),
      createdAt: today.subtract(const Duration(days: 18)),
    );
    for (final i in [0, 1, 3]) {
      walk.setDone(today.subtract(Duration(days: i)), true);
    }

    final sleep = Habit(
      id: 'habit-${_nextId++}',
      name: 'Sleep by 11 pm',
      icon: Icons.bedtime_outlined,
      color: const Color(0xFF9B7BD4),
      createdAt: today.subtract(const Duration(days: 12)),
    );
    for (final i in [2, 3, 6]) {
      sleep.setDone(today.subtract(Duration(days: i)), true);
    }

    _habits.addAll([water, read, walk, sleep]);
  }

  void addStarterHabits() {
    if (_habits.isNotEmpty) return;
    final water = Habit(
      id: 'habit-${_nextId++}',
      name: 'Drink water',
      icon: Icons.water_drop_outlined,
      color: const Color(0xFF2E9E90),
      createdAt: today,
    )..setDone(today, true);
    final walk = Habit(
      id: 'habit-${_nextId++}',
      name: 'Walk outside',
      icon: Icons.directions_walk,
      color: const Color(0xFF4C9A5C),
      createdAt: today,
    );
    final read = Habit(
      id: 'habit-${_nextId++}',
      name: 'Read 20 minutes',
      icon: Icons.menu_book_outlined,
      color: const Color(0xFF6C7BD1),
      createdAt: today,
    );
    _habits.addAll([water, walk, read]);
    notifyListeners();
  }
}
