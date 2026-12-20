import 'dart:math' as math;

import 'package:flutter/foundation.dart';

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

String dateKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year.toString().padLeft(4, '0')}-$month-$day';
}

DateTime parseDateKey(String key) {
  final parts = key.split('-');
  return DateTime.utc(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorIndex,
    required this.createdAt,
    Set<String>? completed,
  }) : completed = completed ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final int colorIndex;
  final DateTime createdAt;
  final Set<String> completed;

  bool isDone(DateTime date) => completed.contains(dateKey(date));

  void toggle(DateTime date) {
    final key = dateKey(date);
    if (!completed.remove(key)) {
      completed.add(key);
    }
  }

  int countInLastDays(DateTime today, int days) {
    var count = 0;
    for (var i = 0; i < days; i++) {
      if (isDone(addDays(today, -i))) {
        count++;
      }
    }
    return count;
  }

  int currentStreak(DateTime today) {
    var cursor = dateOnly(today);
    if (!isDone(cursor)) {
      cursor = addDays(cursor, -1);
    }
    var streak = 0;
    while (isDone(cursor)) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int bestStreak() {
    if (completed.isEmpty) {
      return 0;
    }
    final days = completed.map(parseDateKey).toList()..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < days.length; i++) {
      final gap = days[i].difference(days[i - 1]).inDays;
      if (gap == 1) {
        run++;
        if (run > best) {
          best = run;
        }
      } else if (gap > 1) {
        run = 1;
      }
    }
    return best;
  }
}

class HabitStore extends ChangeNotifier {
  HabitStore._(this.habits);

  factory HabitStore.seeded() {
    final today = dateOnly(DateTime.now());

    Set<String> history(int seed, {required bool todayDone}) {
      final days = <String>{};
      for (var i = 0; i < 35; i++) {
        if (i == 0 && !todayDone) {
          continue;
        }
        final skip = i > 0 && (i + seed) % 4 == 0;
        if (!skip) {
          days.add(dateKey(addDays(today, -i)));
        }
      }
      return days;
    }

    return HabitStore._(<Habit>[
      Habit(
        id: 'h1',
        name: 'Drink water',
        emoji: '💧',
        colorIndex: 0,
        createdAt: addDays(today, -40),
        completed: history(0, todayDone: true),
      ),
      Habit(
        id: 'h2',
        name: 'Read 10 pages',
        emoji: '📚',
        colorIndex: 1,
        createdAt: addDays(today, -32),
        completed: history(1, todayDone: true),
      ),
      Habit(
        id: 'h3',
        name: 'Morning walk',
        emoji: '🚶',
        colorIndex: 2,
        createdAt: addDays(today, -24),
        completed: history(2, todayDone: false),
      ),
      Habit(
        id: 'h4',
        name: 'Meditate',
        emoji: '🧘',
        colorIndex: 3,
        createdAt: addDays(today, -18),
        completed: history(3, todayDone: false),
      ),
      Habit(
        id: 'h5',
        name: 'Tidy desk',
        emoji: '🧹',
        colorIndex: 4,
        createdAt: addDays(today, -10),
        completed: history(4, todayDone: false),
      ),
    ]);
  }

  final List<Habit> habits;

  int _nextId = 100;

  DateTime get today => dateOnly(DateTime.now());

  int completedOn(DateTime date) =>
      habits.where((habit) => habit.isDone(date)).length;

  double progressOn(DateTime date) {
    if (habits.isEmpty) {
      return 0;
    }
    return completedOn(date) / habits.length;
  }

  double get consistency28 {
    if (habits.isEmpty) {
      return 0;
    }
    var total = 0;
    for (var i = 0; i < 28; i++) {
      total += completedOn(addDays(today, -i));
    }
    return total / (habits.length * 28);
  }

  int get bestCurrentStreak => habits.fold(
    0,
    (best, habit) => math.max(best, habit.currentStreak(today)),
  );

  int get bestEverStreak =>
      habits.fold(0, (best, habit) => math.max(best, habit.bestStreak()));

  int get totalCheckIns =>
      habits.fold(0, (total, habit) => total + habit.completed.length);

  List<DateTime> lastDays(int count) => List<DateTime>.generate(
    count,
    (index) => addDays(today, index - count + 1),
  );

  void toggle(Habit habit, DateTime date) {
    habit.toggle(date);
    notifyListeners();
  }

  void addHabit({
    required String name,
    required String emoji,
    required int colorIndex,
  }) {
    habits.add(
      Habit(
        id: 'h${_nextId++}',
        name: name.trim(),
        emoji: emoji,
        colorIndex: colorIndex,
        createdAt: today,
      ),
    );
    notifyListeners();
  }

  int removeHabit(Habit habit) {
    final index = habits.indexOf(habit);
    if (index >= 0) {
      habits.removeAt(index);
      notifyListeners();
    }
    return index;
  }

  void restoreHabit(Habit habit, int index) {
    var at = index;
    if (at < 0) {
      at = habits.length;
    } else if (at > habits.length) {
      at = habits.length;
    }
    habits.insert(at, habit);
    notifyListeners();
  }
}
