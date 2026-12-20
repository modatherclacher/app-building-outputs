import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class DayStat {
  const DayStat({
    required this.date,
    required this.scheduled,
    required this.completed,
  });

  final DateTime date;
  final int scheduled;
  final int completed;

  double get ratio => scheduled == 0 ? 0 : completed / scheduled;
}

class HabitConsistency {
  const HabitConsistency({required this.completed, required this.scheduled});

  final int completed;
  final int scheduled;

  double get ratio => scheduled == 0 ? 0 : completed / scheduled;
}

class BestStreak {
  const BestStreak({required this.habit, required this.days});

  final Habit habit;
  final int days;
}

class HabitSnapshot {
  HabitSnapshot({required this.habit, required Set<String> completedDates})
      : completedDates = Set.unmodifiable(completedDates);

  final Habit habit;
  final Set<String> completedDates;
}

class HabitStore extends ChangeNotifier {
  HabitStore.seeded({DateTime? today})
      : _today = dateOnly(today ?? DateTime.now()) {
    _seed();
  }

  HabitStore.empty({DateTime? today})
      : _today = dateOnly(today ?? DateTime.now());

  final DateTime _today;
  final List<Habit> _habits = [];
  final Map<String, Set<String>> _completions = {};
  int _nextId = 1;
  int _weeklyGoal = 80;

  DateTime get today => _today;
  int get weeklyGoal => _weeklyGoal;
  List<Habit> get habits => List.unmodifiable(_habits);

  int get totalCheckIns {
    var total = 0;
    for (final habit in _habits) {
      total += _completions[habit.id]?.length ?? 0;
    }
    return total;
  }

  bool _isActiveOn(Habit habit, DateTime day) {
    final normalized = dateOnly(day);
    return !normalized.isBefore(habit.createdAt) && habit.isScheduledOn(normalized);
  }

  List<Habit> habitsForDay(DateTime day) {
    final normalized = dateOnly(day);
    return _habits.where((habit) => _isActiveOn(habit, normalized)).toList(growable: false);
  }

  bool isCompleted(String habitId, DateTime day) {
    return _completions[habitId]?.contains(dateKey(day)) ?? false;
  }

  int completedCountForDay(DateTime day) {
    final scheduled = habitsForDay(day);
    return scheduled.where((habit) => isCompleted(habit.id, day)).length;
  }

  void toggleCompletion(String habitId, {DateTime? day}) {
    final target = dateOnly(day ?? _today);
    final dates = _completions.putIfAbsent(habitId, () => <String>{});
    final key = dateKey(target);
    if (!dates.remove(key)) {
      dates.add(key);
    }
    notifyListeners();
  }

  Habit addHabit({
    required String name,
    required String iconKey,
    required int colorIndex,
    required Set<int> weekdays,
  }) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: name,
      iconKey: iconKey,
      colorIndex: colorIndex,
      weekdays: weekdays,
      createdAt: _today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(Habit updated) {
    final index = _habits.indexWhere((habit) => habit.id == updated.id);
    if (index == -1) {
      return;
    }
    _habits[index] = updated;
    notifyListeners();
  }

  HabitSnapshot? removeHabit(String habitId) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) {
      return null;
    }
    final habit = _habits.removeAt(index);
    final dates = _completions.remove(habitId) ?? <String>{};
    notifyListeners();
    return HabitSnapshot(habit: habit, completedDates: dates);
  }

  void restoreHabit(HabitSnapshot snapshot) {
    if (_habits.any((habit) => habit.id == snapshot.habit.id)) {
      return;
    }
    _habits.add(snapshot.habit);
    _completions[snapshot.habit.id] = {...snapshot.completedDates};
    notifyListeners();
  }

  void setWeeklyGoal(int value) {
    if (value == _weeklyGoal) {
      return;
    }
    _weeklyGoal = value;
    notifyListeners();
  }

  int currentStreak(Habit habit) {
    var cursor = _today;
    var streak = 0;
    if (habit.isScheduledOn(cursor) && !isCompleted(habit.id, cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    while (!cursor.isBefore(habit.createdAt)) {
      if (habit.isScheduledOn(cursor)) {
        if (isCompleted(habit.id, cursor)) {
          streak++;
        } else {
          break;
        }
      }
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int bestStreak(Habit habit) {
    var cursor = habit.createdAt;
    var best = 0;
    var run = 0;
    while (!cursor.isAfter(_today)) {
      if (habit.isScheduledOn(cursor)) {
        if (isCompleted(habit.id, cursor)) {
          run++;
          if (run > best) {
            best = run;
          }
        } else {
          run = 0;
        }
      }
      cursor = cursor.add(const Duration(days: 1));
    }
    return best;
  }

  BestStreak? bestStreakOverall() {
    BestStreak? best;
    for (final habit in _habits) {
      final days = bestStreak(habit);
      if (days > 0 && (best == null || days > best.days)) {
        best = BestStreak(habit: habit, days: days);
      }
    }
    return best;
  }

  List<DayStat> lastDays(int count) {
    return List<DayStat>.generate(count, (index) {
      final day = _today.subtract(Duration(days: count - 1 - index));
      final scheduled = habitsForDay(day);
      final completed = scheduled.where((habit) => isCompleted(habit.id, day)).length;
      return DayStat(date: day, scheduled: scheduled.length, completed: completed);
    }, growable: false);
  }

  HabitConsistency consistencyFor(Habit habit, {int days = 30}) {
    final earliest = _today.subtract(Duration(days: days - 1));
    var cursor = habit.createdAt.isAfter(earliest) ? habit.createdAt : earliest;
    var scheduled = 0;
    var completed = 0;
    while (!cursor.isAfter(_today)) {
      if (habit.isScheduledOn(cursor)) {
        scheduled++;
        if (isCompleted(habit.id, cursor)) {
          completed++;
        }
      }
      cursor = cursor.add(const Duration(days: 1));
    }
    return HabitConsistency(completed: completed, scheduled: scheduled);
  }

  int daysWonInLast(int days) {
    var won = 0;
    for (var offset = 0; offset < days; offset++) {
      final day = _today.subtract(Duration(days: offset));
      final scheduled = habitsForDay(day);
      if (scheduled.isNotEmpty && scheduled.every((habit) => isCompleted(habit.id, day))) {
        won++;
      }
    }
    return won;
  }

  void _seed() {
    final now = _today;
    final drinkWater = Habit(
      id: 'seed-water',
      name: 'Drink water',
      iconKey: 'water',
      colorIndex: 7,
      weekdays: allWeekdays.toSet(),
      createdAt: now.subtract(const Duration(days: 24)),
    );
    final morningStretch = Habit(
      id: 'seed-stretch',
      name: 'Morning stretch',
      iconKey: 'mindful',
      colorIndex: 1,
      weekdays: allWeekdays.toSet(),
      createdAt: now.subtract(const Duration(days: 18)),
    );
    final readPages = Habit(
      id: 'seed-read',
      name: 'Read 10 pages',
      iconKey: 'read',
      colorIndex: 3,
      weekdays: allWeekdays.toSet(),
      createdAt: now.subtract(const Duration(days: 30)),
    );
    final walk = Habit(
      id: 'seed-walk',
      name: 'Walk 20 minutes',
      iconKey: 'move',
      colorIndex: 2,
      weekdays: weekdayDays.toSet(),
      createdAt: now.subtract(const Duration(days: 25)),
    );
    final unplug = Habit(
      id: 'seed-unplug',
      name: 'Unplug by 10',
      iconKey: 'sleep',
      colorIndex: 6,
      weekdays: allWeekdays.toSet(),
      createdAt: now.subtract(const Duration(days: 21)),
    );
    final weekendReset = Habit(
      id: 'seed-weekend',
      name: 'Weekend reset',
      iconKey: 'relax',
      colorIndex: 5,
      weekdays: weekendDays.toSet(),
      createdAt: now.subtract(const Duration(days: 28)),
    );

    _habits.addAll([
      drinkWater,
      morningStretch,
      readPages,
      walk,
      unplug,
      weekendReset,
    ]);
    _nextId = _habits.length + 1;

    for (var offset = 0; offset <= 22; offset++) {
      if (offset == 5 || offset == 11 || offset == 17) {
        continue;
      }
      _mark(drinkWater.id, now.subtract(Duration(days: offset)));
    }

    const stretchDays = [1, 2, 3, 4, 6, 7, 8, 9, 11, 12, 13, 15, 16];
    for (final offset in stretchDays) {
      _mark(morningStretch.id, now.subtract(Duration(days: offset)));
    }

    for (var offset = 0; offset <= 27; offset++) {
      if (offset == 7 || offset == 14 || offset == 21) {
        continue;
      }
      _mark(readPages.id, now.subtract(Duration(days: offset)));
    }

    var walkScheduledSeen = 0;
    for (var offset = 0; offset <= 24; offset++) {
      final day = now.subtract(Duration(days: offset));
      if (!walk.isScheduledOn(day)) {
        continue;
      }
      walkScheduledSeen++;
      if (walkScheduledSeen == 7 || walkScheduledSeen == 14) {
        continue;
      }
      _mark(walk.id, day);
    }

    const unplugDays = [2, 3, 4, 5, 6, 7, 8, 10, 11, 12, 14, 15, 16, 18, 19, 20];
    for (final offset in unplugDays) {
      _mark(unplug.id, now.subtract(Duration(days: offset)));
    }

    for (var offset = 1; offset <= 28; offset++) {
      final day = now.subtract(Duration(days: offset));
      if (!weekendReset.isScheduledOn(day)) {
        continue;
      }
      if (offset == 14) {
        continue;
      }
      _mark(weekendReset.id, day);
    }
  }

  void _mark(String habitId, DateTime day) {
    _completions.putIfAbsent(habitId, () => <String>{}).add(dateKey(day));
  }
}
