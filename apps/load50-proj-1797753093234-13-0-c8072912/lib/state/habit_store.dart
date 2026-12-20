import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../utils/dates.dart';
import '../utils/palette.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? clock}) : _clock = clock ?? DateTime.now() {
    _seed();
  }

  final DateTime _clock;
  final List<Habit> _habits = [];
  int _nextId = 1;

  DateTime get now => _clock;

  DateTime get today => dateOnly(_clock);

  List<Habit> get habits => List.unmodifiable(_habits);

  bool isDone(Habit habit, DateTime day) =>
      habit.completedDays.contains(dayKey(day));

  void toggle(Habit habit, {DateTime? day}) {
    final key = dayKey(day ?? today);
    if (!habit.completedDays.remove(key)) {
      habit.completedDays.add(key);
    }
    notifyListeners();
  }

  int get doneTodayCount =>
      _habits.where((habit) => isDone(habit, today)).length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : doneTodayCount / _habits.length;

  int streakFor(Habit habit) {
    var cursor = today;
    if (!isDone(habit, cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var count = 0;
    while (isDone(habit, cursor)) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  int longestStreakFor(Habit habit) {
    if (habit.completedDays.isEmpty) return 0;
    final days = habit.completedDays.map(DateTime.parse).toList()..sort();
    var best = 1;
    var current = 1;
    for (var i = 1; i < days.length; i++) {
      final previous = days[i - 1];
      final next = dateOnly(previous).add(const Duration(days: 1));
      if (dayKey(next) == dayKey(days[i])) {
        current++;
        if (current > best) best = current;
      } else {
        current = 1;
      }
    }
    return best;
  }

  int bestStreakOverall() {
    var best = 0;
    for (final habit in _habits) {
      final streak = longestStreakFor(habit);
      if (streak > best) best = streak;
    }
    return best;
  }

  List<DateTime> get lastSevenDays => [
        for (var offset = 6; offset >= 0; offset--)
          today.subtract(Duration(days: offset)),
      ];

  int completionsOn(DateTime day) =>
      _habits.where((habit) => isDone(habit, day)).length;

  int get completionsThisWeek {
    final keys = lastSevenDays.map(dayKey).toSet();
    var total = 0;
    for (final habit in _habits) {
      total += habit.completedDays.where(keys.contains).length;
    }
    return total;
  }

  Habit addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: name.trim(),
      emoji: emoji,
      color: color,
      createdOn: today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  int removeHabit(Habit habit) {
    final index = _habits.indexWhere((item) => item.id == habit.id);
    if (index != -1) {
      _habits.removeAt(index);
      notifyListeners();
    }
    return index;
  }

  void insertHabit(Habit habit, int index) {
    final safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  void _seed() {
    final t = today;
    String key(int daysAgo) =>
        dayKey(t.subtract(Duration(days: daysAgo)));

    _habits.addAll([
      Habit(
        id: 'seed-water',
        name: 'Drink water',
        emoji: '💧',
        color: habitPalette[1].color,
        createdOn: t.subtract(const Duration(days: 14)),
        completedDays: {key(4), key(3), key(2), key(1)},
      ),
      Habit(
        id: 'seed-read',
        name: 'Read 10 pages',
        emoji: '📖',
        color: habitPalette[3].color,
        createdOn: t.subtract(const Duration(days: 10)),
        completedDays: {key(0), key(1), key(2)},
      ),
      Habit(
        id: 'seed-move',
        name: 'Move for 20 minutes',
        emoji: '🏃',
        color: habitPalette[0].color,
        createdOn: t.subtract(const Duration(days: 8)),
        completedDays: {key(3), key(2), key(5)},
      ),
      Habit(
        id: 'seed-meditate',
        name: 'Meditate',
        emoji: '🧘',
        color: habitPalette[4].color,
        createdOn: t.subtract(const Duration(days: 6)),
        completedDays: {key(5), key(6)},
      ),
    ]);
  }
}
