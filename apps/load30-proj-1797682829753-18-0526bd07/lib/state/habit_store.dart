import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore.seeded() : _habits = _demoHabits();

  HabitStore.empty() : _habits = [];

  final List<Habit> _habits;

  List<Habit> get habits => List.unmodifiable(_habits);

  DateTime get today => dateOnly(DateTime.now());

  bool get isEmpty => _habits.isEmpty;

  int get totalHabits => _habits.length;

  int get doneToday => _habits.where((h) => h.isDoneOn(today)).length;

  double get todayProgress => _habits.isEmpty ? 0 : doneToday / _habits.length;

  int get bestCurrentStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.currentStreak(today);
      if (streak > best) best = streak;
    }
    return best;
  }

  int get totalCheckIns {
    var total = 0;
    for (final habit in _habits) {
      total += habit.completedDays.length;
    }
    return total;
  }

  Habit? byId(String id) {
    for (final habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  Habit addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    final habit = Habit(
      id: 'h${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      emoji: emoji,
      color: color,
      createdAt: today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(
    String id, {
    String? name,
    String? emoji,
    Color? color,
  }) {
    final habit = byId(id);
    if (habit == null) return;
    if (name != null && name.trim().isNotEmpty) habit.name = name.trim();
    if (emoji != null) habit.emoji = emoji;
    if (color != null) habit.color = color;
    notifyListeners();
  }

  int removeHabit(String id) {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return -1;
    _habits.removeAt(index);
    notifyListeners();
    return index;
  }

  void restoreHabit(Habit habit, int index) {
    if (byId(habit.id) != null) return;
    final safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  void toggleOn(String id, DateTime date) {
    final habit = byId(id);
    if (habit == null) return;
    final key = dayKey(date);
    if (!habit.completedDays.remove(key)) {
      habit.completedDays.add(key);
    }
    notifyListeners();
  }

  void toggleToday(String id) => toggleOn(id, today);

  int doneOn(DateTime date) {
    final day = dateOnly(date);
    var count = 0;
    for (final habit in _habits) {
      if (habit.existedOn(day) && habit.isDoneOn(day)) count++;
    }
    return count;
  }

  int totalOn(DateTime date) {
    final day = dateOnly(date);
    return _habits.where((habit) => habit.existedOn(day)).length;
  }

  static List<Habit> _demoHabits() {
    final now = DateTime.now();
    DateTime day(int daysAgo) =>
        DateTime(now.year, now.month, now.day - daysAgo);

    Set<String> keys(List<int> offsets) =>
        offsets.map((offset) => dayKey(day(offset))).toSet();

    return [
      Habit(
        id: 'seed-read',
        name: 'Read 10 pages',
        emoji: '📚',
        color: const Color(0xFF4C5FD5),
        createdAt: day(21),
        completedDays: keys([0, 1, 2, 3]),
      ),
      Habit(
        id: 'seed-stretch',
        name: 'Morning stretch',
        emoji: '🧘',
        color: const Color(0xFF00897B),
        createdAt: day(14),
        completedDays: keys([1, 2, 4, 5]),
      ),
      Habit(
        id: 'seed-water',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        color: const Color(0xFF3F7FBF),
        createdAt: day(9),
        completedDays: keys([1, 3, 4, 6, 7]),
      ),
      Habit(
        id: 'seed-walk',
        name: 'Evening walk',
        emoji: '🚶',
        color: const Color(0xFF7A5AF8),
        createdAt: day(5),
        completedDays: keys([2, 3, 5]),
      ),
    ];
  }
}

class HabitScope extends InheritedNotifier<HabitStore> {
  const HabitScope({
    super.key,
    required HabitStore store,
    required super.child,
  }) : super(notifier: store);

  static HabitStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<HabitScope>();
    assert(scope != null, 'No HabitScope found in context');
    return scope!.notifier!;
  }
}
