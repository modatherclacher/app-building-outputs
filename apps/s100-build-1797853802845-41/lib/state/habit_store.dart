import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../date_helpers.dart';
import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    _seed(dateOnly(_clock()));
  }

  final DateTime Function() _clock;
  final List<Habit> _habits = <Habit>[];
  int _nextId = 0;

  DateTime get today => dateOnly(_clock());

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get totalCheckIns =>
      _habits.fold<int>(0, (total, habit) => total + habit.totalCheckIns);

  int get bestStreak => _habits.fold<int>(
        0,
        (best, habit) => habit.bestStreak > best ? habit.bestStreak : best,
      );

  void _seed(DateTime base) {
    String key(int offset) => dayKey(addDays(base, offset));

    _habits.addAll(<Habit>[
      Habit(
        id: 'seed-water',
        name: 'Drink water',
        emoji: '💧',
        accent: HabitOptions.accents[0],
        createdAt: addDays(base, -24),
        completedDays: <String>{
          key(0),
          key(-1),
          key(-2),
          key(-3),
          key(-5),
          key(-6),
          key(-8),
        },
      ),
      Habit(
        id: 'seed-read',
        name: 'Read 10 pages',
        emoji: '📖',
        accent: HabitOptions.accents[2],
        createdAt: addDays(base, -21),
        completedDays: <String>{
          key(-1),
          key(-2),
          key(-4),
          key(-5),
          key(-7),
        },
      ),
      Habit(
        id: 'seed-move',
        name: 'Move for 20 minutes',
        emoji: '🏃',
        accent: HabitOptions.accents[3],
        createdAt: addDays(base, -30),
        completedDays: <String>{
          key(0),
          key(-1),
          key(-2),
          key(-3),
          key(-4),
          key(-5),
          key(-7),
        },
      ),
      Habit(
        id: 'seed-tidy',
        name: 'Tidy my desk',
        emoji: '🌿',
        accent: HabitOptions.accents[1],
        createdAt: addDays(base, -14),
        completedDays: <String>{key(-2), key(-4), key(-6)},
      ),
    ]);
  }

  int completedCount(DateTime day) {
    final key = dayKey(day);
    return _habits.where((habit) => habit.completedDays.contains(key)).length;
  }

  double completionRatio(DateTime day) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedCount(day) / _habits.length;
  }

  int completedInLastDays(DateTime end, int days) {
    var total = 0;
    for (final day in lastDays(end, days)) {
      total += completedCount(day);
    }
    return total;
  }

  Habit addHabit(HabitDraft draft) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: draft.name.trim(),
      emoji: draft.emoji,
      accent: draft.accent,
      createdAt: today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void removeHabit(String id) {
    final before = _habits.length;
    _habits.removeWhere((habit) => habit.id == id);
    if (_habits.length != before) {
      notifyListeners();
    }
  }

  void toggleHabit(String id, DateTime day) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) {
      return;
    }
    _habits[index].toggle(day);
    notifyListeners();
  }
}
