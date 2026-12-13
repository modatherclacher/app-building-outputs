import 'package:flutter/foundation.dart';

import 'habit.dart';

/// In-memory state for the habit tracker.
class HabitStore extends ChangeNotifier {
  final List<Habit> _habits = [];

  HabitStore() {
    _seed();
  }

  List<Habit> get habits => List.unmodifiable(_habits);
  bool get isEmpty => _habits.isEmpty;
  int get total => _habits.length;
  String get todayKey => dayKey(DateTime.now());
  int get doneToday => doneOn(todayKey);
  double get progress => total == 0 ? 0 : doneToday / total;

  /// How many habits were completed on the given day key.
  int doneOn(String day) => _habits.where((h) => h.isDoneOn(day)).length;

  /// Toggles today's checkmark for the habit with [id].
  void toggle(String id) {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return;
    final habit = _habits[index];
    final dates = Set.of(habit.completedDates);
    final today = todayKey;
    if (!dates.add(today)) dates.remove(today);
    _habits[index] = habit.copyWith(completedDates: dates);
    notifyListeners();
  }

  void addHabit(String name, String emoji) {
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        emoji: emoji,
        completedDates: <String>{},
      ),
    );
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((h) => h.id == id);
    notifyListeners();
  }

  /// Unchecks every habit for today.
  void resetToday() {
    final today = todayKey;
    for (var i = 0; i < _habits.length; i++) {
      if (_habits[i].isDoneOn(today)) {
        final dates = Set.of(_habits[i].completedDates)..remove(today);
        _habits[i] = _habits[i].copyWith(completedDates: dates);
      }
    }
    notifyListeners();
  }

  void _seed() {
    String k(int daysAgo) =>
        dayKey(DateTime.now().subtract(Duration(days: daysAgo)));
    _habits.addAll([
      Habit(
        id: 'water',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        completedDates: {k(0), k(1), k(2), k(3)},
      ),
      Habit(
        id: 'stretch',
        name: 'Morning stretch',
        emoji: '🧘',
        completedDates: {k(1), k(2), k(3)},
      ),
      Habit(
        id: 'read',
        name: 'Read 20 minutes',
        emoji: '📚',
        completedDates: {k(2), k(3), k(4), k(5)},
      ),
      Habit(
        id: 'walk',
        name: 'Walk 30 minutes',
        emoji: '🚶',
        completedDates: {k(0), k(1), k(2)},
      ),
    ]);
  }
}
