import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class DayProgress {
  const DayProgress({
    required this.date,
    required this.done,
    required this.total,
  });

  final DateTime date;
  final int done;
  final int total;

  double get ratio => total == 0 ? 0 : done / total;
}

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    _seed();
  }

  final DateTime Function() _clock;
  final List<Habit> _habits = <Habit>[];
  int _nextId = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get today => Habit.dayOf(_clock());

  int get completedToday =>
      _habits.where((habit) => habit.isDoneOn(today)).length;

  int get totalToday => _habits.length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedToday / totalToday;

  bool get allDoneToday =>
      _habits.isNotEmpty && completedToday == totalToday;

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final value = habit.streak(today);
      if (value > best) {
        best = value;
      }
    }
    return best;
  }

  int get totalCheckIns =>
      _habits.fold<int>(0, (sum, habit) => sum + habit.completions.length);

  List<DayProgress> weekProgress({int days = 7}) {
    final now = today;
    return List<DayProgress>.generate(days, (index) {
      final date = Habit.dayOf(
        DateTime(now.year, now.month, now.day - (days - 1 - index)),
      );
      final done = _habits.where((habit) => habit.isDoneOn(date)).length;
      return DayProgress(date: date, done: done, total: _habits.length);
    });
  }

  double get weeklyRate {
    if (_habits.isEmpty) {
      return 0;
    }
    final days = weekProgress();
    final done = days.fold<int>(0, (sum, day) => sum + day.done);
    return done / (days.length * _habits.length);
  }

  Habit? habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  void toggleHabit(String id) {
    habitById(id)?.toggle(today);
    notifyListeners();
  }

  void completeAllToday() {
    for (final habit in _habits) {
      habit.markDone(today);
    }
    notifyListeners();
  }

  void addHabit({required String name, required String emoji}) {
    _habits.add(
      Habit(
        id: 'habit-${_nextId++}',
        name: name,
        emoji: emoji,
      ),
    );
    notifyListeners();
  }

  Habit? removeHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) {
      return null;
    }
    final removed = _habits.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreHabit(Habit habit) {
    _habits.add(habit);
    notifyListeners();
  }

  void _seed() {
    final now = today;
    const seeds = <(String, String)>[
      ('Drink water', '💧'),
      ('Read 10 pages', '📖'),
      ('Move for 20 minutes', '🏃'),
      ('Tidy for 5 minutes', '✨'),
    ];

    for (var index = 0; index < seeds.length; index += 1) {
      final habit = Habit(
        id: 'habit-${_nextId++}',
        name: seeds[index].$1,
        emoji: seeds[index].$2,
      );
      for (var offset = 1; offset <= 13; offset += 1) {
        if ((index + offset) % 4 != 0) {
          habit.completions.add(
            Habit.dayOf(DateTime(now.year, now.month, now.day - offset)),
          );
        }
      }
      if (index == 0 || index == 3) {
        habit.markDone(now);
      }
      _habits.add(habit);
    }
  }
}
