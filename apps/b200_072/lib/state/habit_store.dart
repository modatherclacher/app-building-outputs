import 'package:flutter/foundation.dart';

import '../models/habit.dart';

/// In-memory source of truth for the habit tracker.
class HabitStore extends ChangeNotifier {
  HabitStore({List<Habit>? habits, DateTime? initialDate})
      : _habits = habits ?? _seedHabits(),
        _selectedDate = dateOnly(initialDate ?? DateTime.now());

  final List<Habit> _habits;
  DateTime _selectedDate;
  int _nextId = 1;

  List<Habit> get habits => List.unmodifiable(_habits);

  DateTime get selectedDate => _selectedDate;

  bool get isToday => dateKey(_selectedDate) == dateKey(DateTime.now());

  int get completedCount =>
      _habits.where((habit) => habit.isCompletedOn(_selectedDate)).length;

  int get totalCount => _habits.length;

  double get progress => _habits.isEmpty ? 0 : completedCount / _habits.length;

  void toggle(Habit habit) {
    habit.toggleOn(_selectedDate);
    notifyListeners();
  }

  void addHabit(String name, String emoji) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(
      Habit(
        id: 'custom-${DateTime.now().microsecondsSinceEpoch}-${_nextId++}',
        name: trimmed,
        emoji: emoji,
      ),
    );
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.removeWhere((item) => item.id == habit.id);
    notifyListeners();
  }

  void goToPreviousDay() {
    _selectedDate = _selectedDate.subtract(const Duration(days: 1));
    notifyListeners();
  }

  void goToNextDay() {
    if (isToday) return;
    _selectedDate = _selectedDate.add(const Duration(days: 1));
    notifyListeners();
  }

  void goToToday() {
    _selectedDate = dateOnly(DateTime.now());
    notifyListeners();
  }

  static List<Habit> _seedHabits() => [
        Habit(id: 'seed-water', name: 'Drink water', emoji: '💧'),
        Habit(id: 'seed-read', name: 'Read 20 minutes', emoji: '📖'),
        Habit(id: 'seed-move', name: 'Move your body', emoji: '🏃'),
        Habit(id: 'seed-focus', name: 'Focus session', emoji: '🧘'),
      ];
}
