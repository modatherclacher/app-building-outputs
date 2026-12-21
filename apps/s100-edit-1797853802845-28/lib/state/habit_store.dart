import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? today}) : _todayOverride = today {
    _seed();
  }

  final DateTime? _todayOverride;
  final List<Habit> _habits = <Habit>[];
  int _idCounter = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get today => dayOnly(_todayOverride ?? DateTime.now());

  Habit? habitById(String id) {
    for (final Habit habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  bool isDone(Habit habit, DateTime date) =>
      habit.completedDates.contains(dateKey(date));

  void toggle(Habit habit, DateTime date) {
    final String key = dateKey(date);
    if (!habit.completedDates.remove(key)) {
      habit.completedDates.add(key);
    }
    notifyListeners();
  }

  int completedCountOn(DateTime date) {
    final String key = dateKey(date);
    return _habits
        .where((Habit habit) => habit.completedDates.contains(key))
        .length;
  }

  double completionOn(DateTime date) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedCountOn(date) / _habits.length;
  }

  bool get allDoneToday =>
      _habits.isNotEmpty && completedCountOn(today) == _habits.length;

  void markAllDone(DateTime date) {
    final String key = dateKey(date);
    for (final Habit habit in _habits) {
      habit.completedDates.add(key);
    }
    notifyListeners();
  }

  int streakFor(Habit habit, DateTime date) {
    DateTime cursor = dayOnly(date);
    if (!habit.completedDates.contains(dateKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    int count = 0;
    while (habit.completedDates.contains(dateKey(cursor))) {
      count += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  int bestStreakFor(Habit habit) {
    if (habit.completedDates.isEmpty) {
      return 0;
    }
    final List<DateTime> days = habit.completedDates
        .map(parseDateKey)
        .whereType<DateTime>()
        .toList()
      ..sort();
    int best = 1;
    int current = 1;
    for (int i = 1; i < days.length; i += 1) {
      final int gap = dayOnly(days[i]).difference(dayOnly(days[i - 1])).inDays;
      if (gap == 1) {
        current += 1;
        if (current > best) {
          best = current;
        }
      } else if (gap != 0) {
        current = 1;
      }
    }
    return best;
  }

  int get bestCurrentStreak {
    int best = 0;
    for (final Habit habit in _habits) {
      final int streak = streakFor(habit, today);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  int get checkInsInLast28Days {
    int total = 0;
    for (int i = 0; i < 28; i += 1) {
      total += completedCountOn(today.subtract(Duration(days: i)));
    }
    return total;
  }

  int get possibleCheckInsInLast28Days => _habits.length * 28;

  double get completionRateInLast28Days {
    final int possible = possibleCheckInsInLast28Days;
    if (possible == 0) {
      return 0;
    }
    return checkInsInLast28Days / possible;
  }

  int totalCheckInsFor(Habit habit) => habit.completedDates.length;

  Habit addHabit({
    required String name,
    required String emoji,
    required Color accent,
  }) {
    final Habit habit = Habit(
      id: 'habit-${_idCounter += 1}',
      name: name,
      emoji: emoji,
      accent: accent,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit({
    required String id,
    required String name,
    required String emoji,
    required Color accent,
  }) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == id);
    if (index < 0) {
      return;
    }
    final Habit current = _habits[index];
    _habits[index] = Habit(
      id: current.id,
      name: name,
      emoji: emoji,
      accent: accent,
      completedDates: current.completedDates,
    );
    notifyListeners();
  }

  Habit removeHabit(String id) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == id);
    final Habit removed = _habits.removeAt(index);
    notifyListeners();
    return removed;
  }

  void insertHabit(Habit habit, int index) {
    final int safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  void _seed() {
    final DateTime base = today;

    final Habit water = Habit(
      id: 'habit-${_idCounter += 1}',
      name: 'Drink water',
      emoji: '💧',
      accent: habitPalette[0],
    );
    final Habit move = Habit(
      id: 'habit-${_idCounter += 1}',
      name: 'Move for 20 minutes',
      emoji: '🏃',
      accent: habitPalette[1],
    );
    final Habit read = Habit(
      id: 'habit-${_idCounter += 1}',
      name: 'Read 10 pages',
      emoji: '📖',
      accent: habitPalette[2],
    );
    final Habit tidy = Habit(
      id: 'habit-${_idCounter += 1}',
      name: 'Tidy your desk',
      emoji: '🧹',
      accent: habitPalette[3],
    );

    for (int ago = 27; ago >= 0; ago -= 1) {
      final DateTime day = base.subtract(Duration(days: ago));
      final String key = dateKey(day);
      if (ago % 2 == 0) {
        water.completedDates.add(key);
      }
      if (ago % 3 != 0) {
        move.completedDates.add(key);
      }
      if (ago % 4 != 1) {
        read.completedDates.add(key);
      }
      if (ago < 4 || ago % 3 == 0) {
        tidy.completedDates.add(key);
      }
    }

    _habits.addAll(<Habit>[water, move, read, tidy]);
  }
}
