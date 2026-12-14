import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitTracker extends ChangeNotifier {
  HabitTracker({List<Habit>? habits})
      : _habits = habits ?? _seedHabits(),
        _today = _dateOnly(DateTime.now());

  final List<Habit> _habits;
  final DateTime _today;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get today => _today;

  int get completedCount =>
      _habits.where((habit) => habit.isCompletedOn(_today)).length;

  int get totalCount => _habits.length;

  double get progress => _habits.isEmpty ? 0 : completedCount / _habits.length;

  bool get isAllDone => _habits.isNotEmpty && completedCount == totalCount;

  void toggle(Habit habit) {
    habit.toggle(_today);
    notifyListeners();
  }

  void addHabit(String name, String emoji) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(
        id: '${DateTime.now().microsecondsSinceEpoch}',
        name: trimmed,
        emoji: emoji,
      ),
    );
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static List<Habit> _seedHabits() {
    final today = _dateOnly(DateTime.now());
    final reflection = Habit(
      id: 'reflect',
      name: 'Reflect for 5 minutes',
      emoji: '🧘',
    );
    reflection.toggle(today);
    return <Habit>[
      Habit(id: 'water', name: 'Drink water', emoji: '💧'),
      Habit(id: 'read', name: 'Read 10 pages', emoji: '📚'),
      Habit(id: 'move', name: 'Move for 30 minutes', emoji: '🏃'),
      reflection,
    ];
  }
}
