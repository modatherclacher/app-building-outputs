import 'dart:math' as math;
import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../theme.dart';
import '../utils/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({bool seed = true}) {
    if (seed) {
      _seedStarterHabits();
    }
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get length => _habits.length;

  void _seedStarterHabits() {
    final DateTime today = dateOnly(DateTime.now());
    Set<String> days(Iterable<int> offsets) =>
        offsets.map((int offset) => dateKey(addDays(today, -offset))).toSet();

    _habits.addAll(<Habit>[
      Habit(
        id: 'starter-water',
        name: 'Drink water',
        emoji: '💧',
        color: HabitPalette.colors[1],
        completedDates: days(<int>[0, 1, 2, 3, 4, 5]),
      ),
      Habit(
        id: 'starter-read',
        name: 'Read 20 minutes',
        emoji: '📖',
        color: HabitPalette.colors[2],
        completedDates: days(<int>[1, 2, 3]),
      ),
      Habit(
        id: 'starter-walk',
        name: 'Morning walk',
        emoji: '🚶',
        color: HabitPalette.colors[3],
        completedDates: days(<int>[1, 2, 4]),
      ),
      Habit(
        id: 'starter-meditate',
        name: 'Meditate',
        emoji: '🧘',
        color: HabitPalette.colors[4],
        completedDates: days(<int>[0, 2, 3, 4]),
      ),
    ]);
  }

  Habit addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    final Habit habit = Habit(
      id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      emoji: emoji,
      color: color,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(
    Habit habit, {
    required String name,
    required String emoji,
    required Color color,
  }) {
    habit.name = name.trim();
    habit.emoji = emoji;
    habit.color = color;
    notifyListeners();
  }

  int removeHabit(Habit habit) {
    final int index = _habits.indexOf(habit);
    if (index >= 0) {
      _habits.removeAt(index);
      notifyListeners();
    }
    return index;
  }

  void insertHabit(Habit habit, int index) {
    if (_habits.contains(habit)) {
      return;
    }
    final int safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  void toggleToday(Habit habit) {
    habit.toggle(DateTime.now());
    notifyListeners();
  }

  void markAllDone(DateTime day) {
    final String key = dateKey(day);
    for (final Habit habit in _habits) {
      habit.completedDates.add(key);
    }
    notifyListeners();
  }

  bool isDone(Habit habit, DateTime day) => habit.isCompleted(day);

  int completedOn(DateTime day) =>
      _habits.where((Habit habit) => habit.isCompleted(day)).length;

  double ratioOn(DateTime day) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedOn(day) / _habits.length;
  }

  int completedThisWeek({DateTime? now}) {
    final DateTime today = dateOnly(now ?? DateTime.now());
    int total = 0;
    for (int offset = 0; offset < 7; offset++) {
      total += completedOn(addDays(today, -offset));
    }
    return total;
  }

  int currentStreak(Habit habit, {DateTime? now}) {
    final DateTime today = dateOnly(now ?? DateTime.now());
    DateTime cursor = habit.isCompleted(today) ? today : addDays(today, -1);
    int streak = 0;
    while (habit.isCompleted(cursor)) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int bestCurrentStreak({DateTime? now}) {
    int best = 0;
    for (final Habit habit in _habits) {
      best = math.max(best, currentStreak(habit, now: now));
    }
    return best;
  }
}
