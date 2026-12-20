import 'dart:math';

import 'package:flutter/material.dart';

import '../models/day_utils.dart';
import '../models/habit.dart';
import '../theme/app_theme.dart';

@immutable
class DailyProgress {
  const DailyProgress({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get rate => total == 0 ? 0 : completed / total;
  bool get isComplete => total > 0 && completed == total;
}

class HabitController extends ChangeNotifier {
  HabitController.seeded({DateTime? now})
      : _today = dateOnly(now ?? DateTime.now()) {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  DateTime _today;
  int _nextId = 0;

  DateTime get today => _today;
  bool get hasHabits => _habits.isNotEmpty;
  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get totalHabits => _habits.length;
  int get completedToday => completedOn(_today);
  double get todayRate => rateOn(_today);
  bool get allDoneToday =>
      _habits.isNotEmpty && completedToday == _habits.length;

  int get bestCurrentStreak {
    var best = 0;
    for (final habit in _habits) {
      best = max(best, currentStreak(habit));
    }
    return best;
  }

  int get weekCheckIns {
    var total = 0;
    for (final day in lastSevenDays) {
      total += day.completed;
    }
    return total;
  }

  List<DailyProgress> get lastSevenDays {
    return List<DailyProgress>.generate(7, (index) {
      final date = _today.subtract(Duration(days: 6 - index));
      return DailyProgress(
        date: date,
        completed: completedOn(date),
        total: _habits.length,
      );
    });
  }

  Habit? findById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  bool isCompleted(Habit habit, [DateTime? date]) {
    return habit.completions.contains(dayKey(date ?? _today));
  }

  int completedOn(DateTime date) {
    final key = dayKey(date);
    var total = 0;
    for (final habit in _habits) {
      if (habit.completions.contains(key)) total++;
    }
    return total;
  }

  double rateOn(DateTime date) {
    if (_habits.isEmpty) return 0;
    return completedOn(date) / _habits.length;
  }

  int completedInLastSevenDays(Habit habit) {
    var total = 0;
    for (final day in lastSevenDays) {
      if (habit.completions.contains(dayKey(day.date))) total++;
    }
    return total;
  }

  int currentStreak(Habit habit) {
    var cursor = _today;
    if (!habit.completions.contains(dayKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }

    var streak = 0;
    while (habit.completions.contains(dayKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int bestStreak(Habit habit) {
    if (habit.completions.isEmpty) return 0;

    final days = habit.completions.map(parseDayKey).toList()..sort();
    var best = 1;
    var run = 1;
    for (var index = 1; index < days.length; index++) {
      final gap =
          dateOnly(days[index]).difference(dateOnly(days[index - 1])).inDays;
      if (gap == 1) {
        run++;
      } else {
        run = 1;
      }
      best = max(best, run);
    }
    return best;
  }

  void toggle(Habit habit) {
    final key = dayKey(_today);
    if (!habit.completions.remove(key)) {
      habit.completions.add(key);
    }
    notifyListeners();
  }

  void checkInAll() {
    if (_habits.isEmpty || allDoneToday) return;
    final key = dayKey(_today);
    for (final habit in _habits) {
      habit.completions.add(key);
    }
    notifyListeners();
  }

  Habit addHabit({
    required String name,
    required String emoji,
    required Color color,
    required String cue,
  }) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: name.trim(),
      emoji: emoji,
      color: color,
      cue: cue.trim(),
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(
    String id, {
    required String name,
    required String emoji,
    required Color color,
    required String cue,
  }) {
    final habit = findById(id);
    if (habit == null) return;
    habit.edit(
      name: name.trim(),
      emoji: emoji,
      color: color,
      cue: cue.trim(),
    );
    notifyListeners();
  }

  void deleteHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    notifyListeners();
  }

  void syncDay() {
    final now = dateOnly(DateTime.now());
    if (now == _today) return;
    _today = now;
    notifyListeners();
  }

  void _seed() {
    String daysAgo(int count) => dayKey(_today.subtract(Duration(days: count)));

    _habits.addAll(<Habit>[
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Drink water',
        emoji: '💧',
        color: habitColorChoices[1],
        cue: 'A glass after waking up',
        completions: <String>{
          daysAgo(0),
          daysAgo(1),
          daysAgo(2),
          daysAgo(3),
          daysAgo(4),
          daysAgo(5),
          daysAgo(6),
        },
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Read 10 pages',
        emoji: '📖',
        color: habitColorChoices[2],
        cue: 'A chapter before bed',
        completions: <String>{
          daysAgo(1),
          daysAgo(2),
          daysAgo(3),
          daysAgo(5),
        },
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Morning stretch',
        emoji: '🧘',
        color: habitColorChoices[5],
        cue: 'Five slow minutes',
        completions: <String>{
          daysAgo(1),
          daysAgo(2),
          daysAgo(4),
          daysAgo(6),
        },
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'No screens after 10',
        emoji: '🌙',
        color: habitColorChoices[4],
        cue: 'Wind down earlier',
        completions: <String>{
          daysAgo(1),
          daysAgo(3),
          daysAgo(5),
        },
      ),
    ]);
  }
}
