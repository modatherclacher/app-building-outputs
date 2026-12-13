import 'package:flutter/foundation.dart';

import '../models/habit.dart';

/// Holds every habit and notifies listeners whenever the checklist changes.
class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = [];

  List<Habit> get habits => List.unmodifiable(_habits);

  int get doneTodayCount =>
      _habits.where((habit) => habit.isDoneOn(DateTime.now())).length;

  void toggleToday(String habitId) {
    final today = dayKey(DateTime.now());
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) return;
    final days = Set<DateTime>.from(_habits[index].completedDays);
    if (!days.remove(today)) days.add(today);
    _habits[index] = _habits[index].copyWith(completedDays: days);
    notifyListeners();
  }

  void addHabit(String name, String emoji) {
    _habits.add(
      Habit(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name,
        emoji: emoji,
        completedDays: <DateTime>{},
      ),
    );
    notifyListeners();
  }

  void removeHabit(String habitId) {
    _habits.removeWhere((habit) => habit.id == habitId);
    notifyListeners();
  }

  void _seed() {
    DateTime daysAgo(int offset) =>
        dayKey(DateTime.now()).subtract(Duration(days: offset));
    _habits.addAll([
      Habit(
        id: 'seed-stretch',
        name: 'Morning stretch',
        emoji: '🧘',
        completedDays: {daysAgo(1), daysAgo(2), daysAgo(3), dayKey(DateTime.now())},
      ),
      Habit(
        id: 'seed-water',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        completedDays: {daysAgo(1), daysAgo(2)},
      ),
      Habit(
        id: 'seed-read',
        name: 'Read 10 pages',
        emoji: '📖',
        completedDays: {daysAgo(3), daysAgo(2)},
      ),
    ]);
  }
}
