import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = [];
  int _idCounter = 0;

  List<Habit> get habits => List.unmodifiable(_habits);

  int get totalToday => _habits.length;

  int get doneToday => _habits.where((habit) => habit.isDoneToday).length;

  double get todayProgress => totalToday == 0 ? 0 : doneToday / totalToday;

  bool get allDoneToday => totalToday > 0 && doneToday == totalToday;

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      if (habit.streak > best) best = habit.streak;
    }
    return best;
  }

  int get weeklyCheckIns {
    var total = 0;
    for (final day in lastSevenDays) {
      total += completionCountOn(day);
    }
    return total;
  }

  List<DateTime> get lastSevenDays {
    final now = DateTime.now();
    return List.generate(7, (index) {
      return DateTime(now.year, now.month, now.day - (6 - index));
    });
  }

  int completionCountOn(DateTime day) =>
      _habits.where((habit) => habit.isDoneOn(day)).length;

  void toggleToday(Habit habit) {
    final key = Habit.dayKey(DateTime.now());
    if (!habit.completedDates.add(key)) {
      habit.completedDates.remove(key);
    }
    notifyListeners();
  }

  void completeAllToday() {
    final key = Habit.dayKey(DateTime.now());
    for (final habit in _habits) {
      habit.completedDates.add(key);
    }
    notifyListeners();
  }

  String addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    _idCounter++;
    final now = DateTime.now();
    _habits.add(
      Habit(
        id: 'habit-${now.microsecondsSinceEpoch}-$_idCounter',
        name: name,
        emoji: emoji,
        color: color,
        createdAt: now,
      ),
    );
    notifyListeners();
    return name;
  }

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void _seed() {
    final now = DateTime.now();

    DateTime day(int daysAgo) =>
        DateTime(now.year, now.month, now.day - daysAgo);

    String key(int daysAgo) => Habit.dayKey(day(daysAgo));

    final water = Habit(
      id: 'seed-water',
      name: 'Drink 8 glasses of water',
      emoji: '💧',
      color: HabitOptions.colors[0],
      createdAt: day(24),
      completedDates: {key(0), key(1), key(2), key(3), key(5), key(6)},
    );

    final read = Habit(
      id: 'seed-read',
      name: 'Read 10 pages',
      emoji: '📖',
      color: HabitOptions.colors[2],
      createdAt: day(20),
      completedDates: {key(1), key(2), key(4), key(6)},
    );

    final walk = Habit(
      id: 'seed-walk',
      name: 'Walk 20 minutes',
      emoji: '🏃',
      color: HabitOptions.colors[1],
      createdAt: day(14),
      completedDates: {key(0), key(2), key(3), key(4), key(5)},
    );

    final meditate = Habit(
      id: 'seed-meditate',
      name: 'Meditate for 5 minutes',
      emoji: '🧘',
      color: HabitOptions.colors[3],
      createdAt: day(9),
      completedDates: {key(1), key(3), key(5)},
    );

    _habits.addAll([water, read, walk, meditate]);
  }
}
