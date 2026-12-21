import 'package:flutter/foundation.dart';

import 'date_labels.dart';
import 'habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seedHabits();
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get hasHabits => _habits.isNotEmpty;

  DateTime get today => dateOnly(DateTime.now());

  int get completedToday {
    final DateTime current = today;
    return _habits.where((Habit habit) => habit.isDoneOn(current)).length;
  }

  int get totalHabits => _habits.length;

  double get todayProgress {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedToday / _habits.length;
  }

  bool get allDoneToday =>
      _habits.isNotEmpty && completedToday == _habits.length;

  int get totalCheckIns {
    return _habits.fold<int>(
      0,
      (int sum, Habit habit) => sum + habit.completedDays.length,
    );
  }

  int get bestStreak {
    final DateTime current = today;
    int best = 0;
    for (final Habit habit in _habits) {
      final int streak = habit.streakFor(current);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  List<DateTime> get lastSevenDays {
    final DateTime current = today;
    return List<DateTime>.generate(
      7,
      (int index) => addDays(current, index - 6),
    );
  }

  int completedOn(DateTime day) {
    return _habits.where((Habit habit) => habit.isDoneOn(day)).length;
  }

  List<int> get weeklyCounts {
    return lastSevenDays.map(completedOn).toList(growable: false);
  }

  double get weeklyProgress {
    if (_habits.isEmpty) {
      return 0;
    }
    final int possible = _habits.length * 7;
    final int completed =
        weeklyCounts.fold<int>(0, (int sum, int value) => sum + value);
    return completed / possible;
  }

  int get perfectDaysThisWeek {
    if (_habits.isEmpty) {
      return 0;
    }
    return lastSevenDays.where((DateTime day) {
      return completedOn(day) == _habits.length;
    }).length;
  }

  double completionForHabit(Habit habit, {int days = 7}) {
    return habit.completionsInLastDays(today, days) / days;
  }

  void toggleToday(String id) {
    final Habit? habit = _habitById(id);
    if (habit == null) {
      return;
    }
    final String key = dayKey(today);
    if (habit.completedDays.contains(key)) {
      habit.completedDays.remove(key);
    } else {
      habit.completedDays.add(key);
    }
    notifyListeners();
  }

  Habit addHabit({required String name, required String emoji}) {
    final Habit habit = Habit(
      id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      emoji: emoji,
      createdOn: today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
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

  void restoreHabit(Habit habit) {
    if (_habits.any((Habit item) => item.id == habit.id)) {
      return;
    }
    _habits.add(habit);
    notifyListeners();
  }

  Habit? _habitById(String id) {
    for (final Habit habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  void _seedHabits() {
    final DateTime current = today;
    final Habit water = Habit(
      id: 'drink-water',
      name: 'Drink water',
      emoji: '💧',
      createdOn: addDays(current, -36),
    );
    final Habit move = Habit(
      id: 'move-body',
      name: 'Move for 20 minutes',
      emoji: '🏃',
      createdOn: addDays(current, -21),
    );
    final Habit read = Habit(
      id: 'read-pages',
      name: 'Read 10 pages',
      emoji: '📖',
      createdOn: addDays(current, -14),
    );
    final Habit tidy = Habit(
      id: 'tidy-space',
      name: 'Tidy your space',
      emoji: '🌿',
      createdOn: addDays(current, -9),
    );

    for (final int offset in <int>[0, 1, 2, 3, 4, 5, 6]) {
      water.completedDays.add(dayKey(addDays(current, -offset)));
    }
    for (final int offset in <int>[0, 1, 3, 5, 6, 9, 10]) {
      move.completedDays.add(dayKey(addDays(current, -offset)));
    }
    for (final int offset in <int>[1, 2, 4, 7, 8, 12]) {
      read.completedDays.add(dayKey(addDays(current, -offset)));
    }
    for (final int offset in <int>[3, 6, 7]) {
      tidy.completedDays.add(dayKey(addDays(current, -offset)));
    }

    _habits.addAll(<Habit>[water, move, read, tidy]);
  }
}
