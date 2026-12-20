import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../util/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({List<Habit>? habits}) {
    if (habits != null) {
      _habits.addAll(habits);
      _seq = habits.length;
    }
  }

  factory HabitStore.seeded() {
    return HabitStore(
      habits: <Habit>[
        Habit(id: 'seed-water', name: 'Drink water', emoji: '💧'),
        Habit(id: 'seed-move', name: 'Move for 20 minutes', emoji: '🏃'),
        Habit(id: 'seed-read', name: 'Read 10 pages', emoji: '📖'),
      ],
    );
  }

  final List<Habit> _habits = <Habit>[];
  final Set<String> _done = <String>{};
  int _seq = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  String _key(String habitId, DateTime date) => '$habitId|${dateKey(date)}';

  bool isDone(String habitId, DateTime date) =>
      _done.contains(_key(habitId, date));

  int doneCountFor(DateTime date) =>
      _habits.where((Habit h) => isDone(h.id, date)).length;

  double completionFor(DateTime date) {
    if (_habits.isEmpty) {
      return 0;
    }
    return doneCountFor(date) / _habits.length;
  }

  void toggle(String habitId, DateTime date) {
    final String key = _key(habitId, date);
    if (!_done.remove(key)) {
      _done.add(key);
    }
    notifyListeners();
  }

  void addHabit(String name, String emoji) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(id: 'habit-${_seq++}', name: trimmed, emoji: emoji),
    );
    notifyListeners();
  }

  void updateHabit(String id, String name, String emoji) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final int index = _habits.indexWhere((Habit h) => h.id == id);
    if (index == -1) {
      return;
    }
    _habits[index]
      ..name = trimmed
      ..emoji = emoji;
    notifyListeners();
  }

  void deleteHabit(String id) {
    _habits.removeWhere((Habit h) => h.id == id);
    _done.removeWhere((String key) => key.startsWith('$id|'));
    notifyListeners();
  }

  void resetDay(DateTime date) {
    final String suffix = '|${dateKey(date)}';
    _done.removeWhere((String key) => key.endsWith(suffix));
    notifyListeners();
  }

  void clearAll() {
    _habits.clear();
    _done.clear();
    notifyListeners();
  }

  int streakFor(Habit habit, DateTime today) {
    DateTime cursor = dayOnly(today);
    if (!isDone(habit.id, cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    int streak = 0;
    while (streak < 3650 && isDone(habit.id, cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int bestStreak(DateTime today) {
    int best = 0;
    for (final Habit habit in _habits) {
      final int streak = streakFor(habit, today);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  int weeklyDone(Habit habit, List<DateTime> days) =>
      days.where((DateTime d) => isDone(habit.id, d)).length;

  int perfectDays(List<DateTime> days) {
    if (_habits.isEmpty) {
      return 0;
    }
    return days.where((DateTime d) => completionFor(d) >= 1).length;
  }
}
