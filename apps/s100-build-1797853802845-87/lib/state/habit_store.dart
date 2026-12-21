import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({List<Habit>? habits}) : _habits = habits ?? _seedHabits();

  final List<Habit> _habits;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get doneToday =>
      _habits.where((Habit habit) => habit.isDone(DateTime.now())).length;

  double get todayProgress {
    if (_habits.isEmpty) {
      return 0;
    }
    return doneToday / _habits.length;
  }

  int get bestCurrentStreak {
    int best = 0;
    for (final Habit habit in _habits) {
      if (habit.currentStreak > best) {
        best = habit.currentStreak;
      }
    }
    return best;
  }

  int get bestEverStreak {
    int best = 0;
    for (final Habit habit in _habits) {
      if (habit.bestStreak > best) {
        best = habit.bestStreak;
      }
    }
    return best;
  }

  void toggle(Habit habit, {DateTime? day}) {
    habit.toggle(day ?? DateTime.now());
    notifyListeners();
  }

  void addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        emoji: emoji,
        color: color,
      ),
    );
    notifyListeners();
  }

  void updateHabit(
    Habit habit, {
    required String name,
    required String emoji,
    required Color color,
  }) {
    habit
      ..name = name
      ..emoji = emoji
      ..color = color;
    notifyListeners();
  }

  void deleteHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  static List<Habit> _seedHabits() {
    final DateTime today = dateOnly(DateTime.now());
    Set<String> daysAgo(List<int> offsets) => offsets
        .map((int offset) => dayKey(today.subtract(Duration(days: offset))))
        .toSet();

    return <Habit>[
      Habit(
        id: 'water',
        name: 'Drink water',
        emoji: '💧',
        color: const Color(0xFF2E7D8C),
        completedDays: daysAgo(<int>[
          1,
          2,
          3,
          5,
          6,
          7,
          8,
          9,
          10,
          12,
          13,
          14,
          15,
          16,
          18,
          19,
          20,
          22,
          23,
          24,
          25,
          26,
          28,
          29,
        ]),
      ),
      Habit(
        id: 'read',
        name: 'Read 10 pages',
        emoji: '📖',
        color: const Color(0xFF6C5CE7),
        completedDays: daysAgo(<int>[
          1,
          2,
          3,
          4,
          5,
          6,
          8,
          9,
          10,
          11,
          13,
          14,
          15,
          16,
          18,
          19,
          20,
          21,
          22,
          24,
          25,
          26,
          27,
          28,
          29,
        ]),
      ),
      Habit(
        id: 'stretch',
        name: 'Stretch for 5 minutes',
        emoji: '🧘',
        color: const Color(0xFFE08A3C),
        completedDays: daysAgo(<int>[
          1,
          2,
          3,
          4,
          5,
          7,
          8,
          9,
          10,
          11,
          12,
          14,
          15,
          16,
          17,
          19,
          20,
          21,
          22,
          23,
          25,
          26,
          27,
          28,
        ]),
      ),
      Habit(
        id: 'journal',
        name: 'Write one line',
        emoji: '✏️',
        color: const Color(0xFF3F8F5F),
        completedDays: daysAgo(<int>[
          1,
          3,
          4,
          6,
          7,
          8,
          10,
          11,
          12,
          13,
          15,
          16,
          17,
          18,
          20,
          21,
          22,
          23,
          24,
          26,
          27,
          28,
          29,
        ]),
      ),
    ];
  }
}
