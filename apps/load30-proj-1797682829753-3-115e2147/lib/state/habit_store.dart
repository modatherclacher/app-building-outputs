import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List.unmodifiable(_habits);

  int get habitCount => _habits.length;

  DateTime get today => dateOnly(DateTime.now());

  void _seed() {
    final now = today;
    _habits.addAll(<Habit>[
      Habit(
        id: 'water',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        color: const Color(0xFF2F80ED),
        completedDates: _history(now, <int>[1, 2, 3, 5, 6]),
      ),
      Habit(
        id: 'read',
        name: 'Read for 20 minutes',
        emoji: '📖',
        color: const Color(0xFF9B51E0),
        completedDates: _history(now, <int>[1, 2, 4, 6]),
      ),
      Habit(
        id: 'walk',
        name: 'Walk 8,000 steps',
        emoji: '🚶',
        color: const Color(0xFF27AE60),
        completedDates: _history(now, <int>[2, 3, 5]),
      ),
      Habit(
        id: 'focus',
        name: '10 minutes of focus breathing',
        emoji: '🧘',
        color: const Color(0xFFF2994A),
        completedDates: _history(now, <int>[1, 3, 4, 5, 6]),
      ),
    ]);
  }

  Set<String> _history(DateTime now, List<int> daysAgo) {
    return daysAgo
        .map((int d) => dayKey(now.subtract(Duration(days: d))))
        .toSet();
  }

  Habit? habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  void toggleHabit(String id, DateTime date) {
    final habit = habitById(id);
    if (habit == null) return;
    habit.toggle(date);
    notifyListeners();
  }

  void addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    final id = 'habit_${DateTime.now().microsecondsSinceEpoch}';
    _habits.add(Habit(
      id: id,
      name: name,
      emoji: emoji,
      color: color,
    ));
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((Habit habit) => habit.id == id);
    notifyListeners();
  }

  int doneOn(DateTime date) =>
      _habits.where((Habit habit) => habit.isDone(date)).length;

  double completionOn(DateTime date) {
    if (_habits.isEmpty) return 0;
    return doneOn(date) / _habits.length;
  }

  int get todayDone => doneOn(today);

  double get todayCompletion => completionOn(today);

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.currentStreak(today);
      if (streak > best) best = streak;
    }
    return best;
  }

  int get completionsThisWeek {
    var total = 0;
    for (var i = 0; i < 7; i++) {
      total += doneOn(today.subtract(Duration(days: i)));
    }
    return total;
  }
}
