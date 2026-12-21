import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../models/habit.dart';

@immutable
class DayProgress {
  const DayProgress({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get fraction => total == 0 ? 0 : completed / total;
}

/// Holds every habit and its check marks for the current session.
class HabitStore extends ChangeNotifier {
  HabitStore({DateTime Function()? clock, bool seed = true})
    : _clock = clock ?? DateTime.now {
    if (seed) _seed();
  }

  final DateTime Function() _clock;
  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  DateTime get today {
    final now = _clock();
    return DateTime(now.year, now.month, now.day);
  }

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get completedTodayCount =>
      _habits.where((habit) => habit.isCompletedOn(today)).length;

  bool get allDoneToday =>
      _habits.isNotEmpty && completedTodayCount == _habits.length;

  Habit addHabit({required String name, required HabitCategory category}) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: name.trim(),
      category: category,
      createdAt: today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(Habit habit) {
    final index = _habits.indexWhere((item) => item.id == habit.id);
    if (index == -1) return;
    _habits[index] = habit;
    notifyListeners();
  }

  void toggleToday(String id) => toggleOn(id, today);

  void toggleOn(String id, DateTime date) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return;
    _habits[index] = _habits[index].toggledOn(date);
    notifyListeners();
  }

  Habit? deleteHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return null;
    final removed = _habits.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreHabit(Habit habit) {
    if (_habits.any((item) => item.id == habit.id)) return;
    _habits.add(habit);
    notifyListeners();
  }

  /// Seven calendar days ending today, oldest first. Each day only counts the
  /// habits that already existed on that day.
  List<DayProgress> lastSevenDays() {
    final end = today;
    final days = <DayProgress>[];
    for (var offset = 6; offset >= 0; offset--) {
      final date = addDays(end, -offset);
      final dateNumber = dayNumber(date);
      var total = 0;
      var completed = 0;
      for (final habit in _habits) {
        if (dayNumber(habit.createdAt) > dateNumber) continue;
        total += 1;
        if (habit.isCompletedOn(date)) completed += 1;
      }
      days.add(DayProgress(date: date, completed: completed, total: total));
    }
    return days;
  }

  int get checkInsThisWeek =>
      lastSevenDays().fold(0, (sum, day) => sum + day.completed);

  int get bestStreak =>
      _habits.fold(0, (best, habit) => math.max(best, habit.bestStreak()));

  void _seed() {
    final base = today;
    var id = _nextId;

    Habit seeded(String name, HabitCategory category, List<int> daysAgo) {
      final oldest = daysAgo.isEmpty ? 0 : daysAgo.reduce(math.max);
      return Habit(
        id: 'habit-${id++}',
        name: name,
        category: category,
        createdAt: addDays(base, -(oldest + 4)),
        completedDays: Set<int>.unmodifiable(<int>{
          for (final ago in daysAgo) dayNumber(addDays(base, -ago)),
        }),
      );
    }

    _habits.addAll([
      seeded('Morning walk', HabitCategory.move, [0, 1, 2, 3, 4, 5]),
      seeded('Drink 8 glasses of water', HabitCategory.hydration, [
        0,
        1,
        2,
        4,
        5,
        6,
      ]),
      seeded('Read 10 pages', HabitCategory.mind, [0, 1, 3, 5, 6]),
      seeded('Meditate for 5 minutes', HabitCategory.calm, [1, 2, 4, 6]),
      seeded('No screens after 10 pm', HabitCategory.sleep, [1, 3]),
    ]);
    _nextId = id;
  }
}
