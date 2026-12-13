import 'package:flutter/foundation.dart';

import 'models.dart';

/// In-memory state for the habit tracker.
class HabitStore extends ChangeNotifier {
  HabitStore() {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    _habits.addAll([
      Habit(id: _nextIdString(), name: 'Drink 8 glasses of water'),
      Habit(id: _nextIdString(), name: 'Move for 30 minutes')
        ..setDoneOn(yesterday, true),
      Habit(id: _nextIdString(), name: 'Read 10 pages'),
    ]);
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  String _nextIdString() => 'habit-${_nextId++}';

  List<Habit> get habits => List.unmodifiable(_habits);

  int get completedToday {
    final today = DateTime.now();
    return _habits.where((habit) => habit.isDoneOn(today)).length;
  }

  void addHabit(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(Habit(id: _nextIdString(), name: trimmed));
    notifyListeners();
  }

  void toggleToday(String id) {
    final today = DateTime.now();
    final habit = _habitById(id);
    if (habit == null) return;
    habit.setDoneOn(today, !habit.isDoneOn(today));
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    notifyListeners();
  }

  Habit? _habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }
}
