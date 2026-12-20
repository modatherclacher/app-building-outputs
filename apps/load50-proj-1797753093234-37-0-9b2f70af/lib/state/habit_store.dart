import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/date_helpers.dart';

class DaySummary {
  const DaySummary({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get fraction => total == 0 ? 0 : completed / total;
}

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get habitCount => _habits.length;

  int get completedToday => _habits
      .where((Habit habit) => habit.isCompletedOn(DateTime.now()))
      .length;

  bool get anyCompletedToday => completedToday > 0;

  bool get allCompletedToday =>
      _habits.isNotEmpty && completedToday == _habits.length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  int get bestStreak {
    int best = 0;
    for (final Habit habit in _habits) {
      final int streak = habit.bestStreak();
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  List<DaySummary> weeklySummary() {
    final DateTime today = dateOnly(DateTime.now());
    return List<DaySummary>.generate(7, (int index) {
      final DateTime day = today.subtract(Duration(days: 6 - index));
      final int completed =
          _habits.where((Habit habit) => habit.isCompletedOn(day)).length;
      final int total = _habits
          .where(
            (Habit habit) => !dateOnly(habit.createdAt).isAfter(day),
          )
          .length;
      return DaySummary(
        date: day,
        completed: completed,
        total: total,
      );
    });
  }

  double get weeklyAverage {
    final List<DaySummary> activeDays =
        weeklySummary().where((DaySummary day) => day.total > 0).toList();
    if (activeDays.isEmpty) {
      return 0;
    }
    final double total = activeDays.fold<double>(
      0,
      (double sum, DaySummary day) => sum + day.fraction,
    );
    return total / activeDays.length;
  }

  int get weeklyCheckIns => weeklySummary()
      .fold<int>(0, (int sum, DaySummary day) => sum + day.completed);

  int get weeklyPossible => weeklySummary()
      .fold<int>(0, (int sum, DaySummary day) => sum + day.total);

  void toggleHabit(Habit habit) {
    habit.toggleOn(DateTime.now());
    notifyListeners();
  }

  void completeAllToday() {
    final DateTime today = DateTime.now();
    for (final Habit habit in _habits) {
      habit.completeOn(today);
    }
    notifyListeners();
  }

  void resetToday() {
    final DateTime today = DateTime.now();
    for (final Habit habit in _habits) {
      habit.uncompleteOn(today);
    }
    notifyListeners();
  }

  Habit addHabit({required String name, required String emoji}) {
    final Habit habit = Habit(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim(),
      emoji: emoji,
      createdAt: DateTime.now(),
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(Habit habit, {required String name, required String emoji}) {
    habit.name = name.trim();
    habit.emoji = emoji;
    notifyListeners();
  }

  void deleteHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void _seed() {
    final DateTime now = DateTime.now();
    final List<Habit> seeds = <Habit>[
      Habit(
        id: 'seed-water',
        name: 'Drink water',
        emoji: '💧',
        createdAt: now.subtract(const Duration(days: 7)),
      ),
      Habit(
        id: 'seed-read',
        name: 'Read 10 pages',
        emoji: '📚',
        createdAt: now.subtract(const Duration(days: 7)),
      ),
      Habit(
        id: 'seed-walk',
        name: 'Morning walk',
        emoji: '🚶',
        createdAt: now.subtract(const Duration(days: 7)),
      ),
      Habit(
        id: 'seed-meditate',
        name: 'Meditate',
        emoji: '🧘',
        createdAt: now.subtract(const Duration(days: 7)),
      ),
    ];

    for (int index = 0; index < seeds.length; index += 1) {
      for (int offset = 1; offset <= 6; offset += 1) {
        if ((offset + index) % 3 != 0) {
          seeds[index].completeOn(now.subtract(Duration(days: offset)));
        }
      }
    }
    seeds.first.completeOn(now);

    _habits.addAll(seeds);
  }
}
