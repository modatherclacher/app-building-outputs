import 'package:flutter/foundation.dart';

import '../models/habit.dart';

/// In-memory state for the habit tracker.
class HabitStore extends ChangeNotifier {
  HabitStore({List<Habit>? seedHabits})
      : _habits = seedHabits ?? _defaultHabits();

  final List<Habit> _habits;

  static List<Habit> _defaultHabits() => [
        Habit(id: 'h1', name: 'Drink water'),
        Habit(id: 'h2', name: 'Read 20 minutes'),
        Habit(id: 'h3', name: 'Move your body'),
      ];

  List<Habit> get habits => List.unmodifiable(_habits);

  int get doneToday =>
      _habits.where((h) => h.isDoneOn(DateTime.now())).length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : doneToday / _habits.length;

  void addHabit(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(
      Habit(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: trimmed,
      ),
    );
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((h) => h.id == id);
    notifyListeners();
  }

  void toggleToday(String id) => toggleOn(id, DateTime.now());

  void toggleOn(String id, DateTime day) {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return;
    final habit = _habits[index];
    final normalized = DateTime(day.year, day.month, day.day);
    final updated = Set<DateTime>.from(habit.completedDays);
    if (!updated.remove(normalized)) {
      updated.add(normalized);
    }
    _habits[index] = habit.copyWith(completedDays: updated);
    notifyListeners();
  }
}
