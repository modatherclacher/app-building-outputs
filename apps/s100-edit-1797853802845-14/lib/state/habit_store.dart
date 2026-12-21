import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  static const int challengeDays = 14;

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  DateTime get today => dayOnly(DateTime.now());

  int get doneToday => _habits.where((Habit h) => h.isDoneOn(today)).length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : doneToday / _habits.length;

  int get totalCheckIns =>
      _habits.fold<int>(0, (int sum, Habit h) => sum + h.totalCheckIns);

  int get checkInsInWindow => _habits.fold<int>(
        0,
        (int sum, Habit h) => sum + h.completionsInLastDays(today, challengeDays),
      );

  int get windowTarget => _habits.length * challengeDays;

  double get completionRate =>
      windowTarget == 0 ? 0 : checkInsInWindow / windowTarget;

  int get bestStreak {
    int best = 0;
    for (final Habit habit in _habits) {
      final int streak = habit.currentStreak(today);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  void toggleHabit(String id, DateTime date) {
    for (final Habit habit in _habits) {
      if (habit.id == id) {
        habit.toggle(date);
        notifyListeners();
        return;
      }
    }
  }

  void addHabit({required String name, required String emoji}) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(
        id: 'habit_${DateTime.now().microsecondsSinceEpoch}',
        name: trimmed,
        emoji: emoji,
      ),
    );
    notifyListeners();
  }

  void removeHabit(String id) {
    final int before = _habits.length;
    _habits.removeWhere((Habit habit) => habit.id == id);
    if (_habits.length != before) {
      notifyListeners();
    }
  }

  void _seed() {
    final DateTime now = today;
    _habits.addAll(<Habit>[
      Habit(
        id: 'hydrate',
        name: 'Drink a glass of water',
        emoji: '💧',
        completedDates: _offsets(now, <int>[0, 1, 2, 3, 5, 6, 7, 9, 10, 11, 13]),
      ),
      Habit(
        id: 'walk',
        name: 'Take a 10 minute walk',
        emoji: '🚶',
        completedDates: _offsets(now, <int>[1, 2, 4, 6, 8, 9, 12]),
      ),
      Habit(
        id: 'gratitude',
        name: 'Write one grateful thing',
        emoji: '📝',
        completedDates: _offsets(now, <int>[2, 3, 5, 7, 8, 10, 11]),
      ),
    ]);
  }

  Set<String> _offsets(DateTime now, List<int> daysAgo) => daysAgo
      .map((int offset) => dateKey(addDays(now, -offset)))
      .toSet();
}
