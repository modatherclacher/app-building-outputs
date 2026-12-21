import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? today}) : _today = _dateOnly(today ?? DateTime.now()) {
    _habits.addAll(_starterHabits);
    _seedHistory();
    _nextId = _habits.length + 1;
  }

  final DateTime _today;
  final List<Habit> _habits = [];
  final Map<String, Set<String>> _completedByDate = {};
  int _nextId = 1;

  DateTime get today => _today;

  List<Habit> get habits => List.unmodifiable(_habits);

  int get totalToday => _habits.length;

  int get completedToday => completedOn(_today);

  bool get allDone => _habits.isNotEmpty && completedToday == _habits.length;

  double get todayProgress => totalToday == 0 ? 0 : completedToday / totalToday;

  bool isDoneToday(String habitId) => _completedByDate[_dateKey(_today)]?.contains(habitId) ?? false;

  bool toggleToday(String habitId) {
    final done = _completedByDate.putIfAbsent(_dateKey(_today), () => <String>{});
    final completed = !done.contains(habitId);
    if (completed) {
      done.add(habitId);
    } else {
      done.remove(habitId);
    }
    notifyListeners();
    return completed;
  }

  void completeAllToday() {
    if (_habits.isEmpty || allDone) return;
    _completedByDate.putIfAbsent(_dateKey(_today), () => <String>{}).addAll(_habits.map((habit) => habit.id));
    notifyListeners();
  }

  Habit addHabit({required String name, required IconData icon, required Color color}) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: name.trim(),
      icon: icon,
      color: color,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(
    String id, {
    required String name,
    required IconData icon,
    required Color color,
  }) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return;
    _habits[index] = Habit(id: id, name: name.trim(), icon: icon, color: color);
    notifyListeners();
  }

  ({Habit habit, int index})? removeHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return null;
    final habit = _habits.removeAt(index);
    notifyListeners();
    return (habit: habit, index: index);
  }

  void restoreHabit(Habit habit, {int? index}) {
    if (_habits.any((item) => item.id == habit.id)) return;
    var insertAt = index ?? _habits.length;
    if (insertAt < 0) insertAt = 0;
    if (insertAt > _habits.length) insertAt = _habits.length;
    _habits.insert(insertAt, habit);
    notifyListeners();
  }

  int completedOn(DateTime date) {
    final done = _completedByDate[_dateKey(date)];
    if (done == null || done.isEmpty || _habits.isEmpty) return 0;
    final activeIds = _habits.map((habit) => habit.id).toSet();
    return done.where(activeIds.contains).length;
  }

  List<DayProgress> get lastSevenDays {
    return List.generate(7, (index) {
      final date = _today.subtract(Duration(days: 6 - index));
      return DayProgress(date: date, completed: completedOn(date), total: totalToday);
    });
  }

  int get checkInsThisWeek => lastSevenDays.fold(0, (sum, day) => sum + day.completed);

  double get weeklyConsistency {
    final days = lastSevenDays;
    final possible = days.fold(0, (sum, day) => sum + day.total);
    if (possible == 0) return 0;
    return checkInsThisWeek / possible;
  }

  int get dailyGoal => _habits.isEmpty ? 0 : (_habits.length * 3 + 4) ~/ 5;

  double completionRateForHabit(Habit habit, {int days = 7}) {
    var completed = 0;
    for (var offset = 0; offset < days; offset++) {
      final date = _today.subtract(Duration(days: offset));
      if (_completedByDate[_dateKey(date)]?.contains(habit.id) ?? false) {
        completed++;
      }
    }
    return days == 0 ? 0 : completed / days;
  }

  int get currentStreak {
    if (_habits.isEmpty) return 0;
    final goal = dailyGoal;
    var cursor = _today;
    if (completedOn(cursor) < goal) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (streak < 366 && completedOn(cursor) >= goal) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  static List<Habit> get _starterHabits => const [
        Habit(
          id: 'habit-1',
          name: 'Drink a glass of water',
          icon: Icons.water_drop_rounded,
          color: HabitPalette.blue,
        ),
        Habit(
          id: 'habit-2',
          name: 'Take a 10 minute walk',
          icon: Icons.directions_walk_rounded,
          color: HabitPalette.green,
        ),
        Habit(
          id: 'habit-3',
          name: 'Unplug for 10 minutes',
          icon: Icons.self_improvement_rounded,
          color: HabitPalette.violet,
        ),
        Habit(
          id: 'habit-4',
          name: 'Tidy one small space',
          icon: Icons.cleaning_services_rounded,
          color: HabitPalette.orange,
        ),
        Habit(
          id: 'habit-5',
          name: 'Write one good thing',
          icon: Icons.edit_note_rounded,
          color: HabitPalette.pink,
        ),
      ];

  void _seedHistory() {
    const patterns = <List<int>>[
      [1, 1, 1, 1, 0, 1],
      [1, 0, 1, 1, 1, 1],
      [0, 1, 1, 0, 1, 1],
      [1, 1, 0, 1, 1, 0],
      [1, 0, 1, 0, 1, 1],
    ];

    for (var dayIndex = 0; dayIndex < 6; dayIndex++) {
      final date = _today.subtract(Duration(days: 6 - dayIndex));
      final done = <String>{};
      for (var habitIndex = 0; habitIndex < _habits.length; habitIndex++) {
        if (patterns[habitIndex][dayIndex] == 1) {
          done.add(_habits[habitIndex].id);
        }
      }
      _completedByDate[_dateKey(date)] = done;
    }

    _completedByDate[_dateKey(_today)] = {'habit-1', 'habit-2'};
  }

  static DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

  static String _dateKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
