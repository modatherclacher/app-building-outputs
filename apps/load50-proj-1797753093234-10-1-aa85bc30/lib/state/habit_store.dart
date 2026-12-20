import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({List<Habit>? habits, DateTime? seedDate})
      : _habits = habits ?? _buildSeed(seedDate ?? DateTime.now());

  final List<Habit> _habits;
  int _nextId = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get totalHabits => _habits.length;

  bool get isEmpty => _habits.isEmpty;

  Habit? byId(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  int indexOf(String id) => _habits.indexWhere((habit) => habit.id == id);

  int doneOn(DateTime day) =>
      _habits.where((habit) => habit.isDoneOn(day)).length;

  double progressOn(DateTime day) {
    if (_habits.isEmpty) {
      return 0;
    }
    return doneOn(day) / _habits.length;
  }

  int get doneToday => doneOn(DateTime.now());

  double get todayProgress => progressOn(DateTime.now());

  int get topStreak {
    final now = DateTime.now();
    var best = 0;
    for (final habit in _habits) {
      final value = habit.streak(now);
      if (value > best) {
        best = value;
      }
    }
    return best;
  }

  double get weekProgress {
    final today = dateOnly(DateTime.now());
    var total = 0.0;
    for (var i = 0; i < 7; i++) {
      total += progressOn(addDays(today, -i));
    }
    return total / 7;
  }

  void toggleToday(String id) {
    final habit = byId(id);
    if (habit == null) {
      return;
    }
    final today = dateOnly(DateTime.now());
    habit.setDone(today, !habit.isDoneOn(today));
    notifyListeners();
  }

  void toggleOn(String id, DateTime day) {
    final habit = byId(id);
    if (habit == null) {
      return;
    }
    final target = dateOnly(day);
    habit.setDone(target, !habit.isDoneOn(target));
    notifyListeners();
  }

  Habit addHabit({required String name, required String emoji}) {
    final habit = Habit(
      id: 'custom-${_nextId++}',
      name: name,
      emoji: emoji,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void removeHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    notifyListeners();
  }

  void restoreHabit(Habit habit, int index) {
    final safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  static List<Habit> _buildSeed(DateTime today) {
    final base = dateOnly(today);

    Habit make(String id, String name, String emoji, List<int> offsets) {
      final habit = Habit(id: id, name: name, emoji: emoji);
      for (final offset in offsets) {
        habit.setDone(addDays(base, -offset), true);
      }
      return habit;
    }

    return <Habit>[
      make('water', 'Drink water', '💧', <int>[1, 2, 4, 5, 6]),
      make('read', 'Read 10 pages', '📖', <int>[0, 1, 2, 3, 5]),
      make('move', 'Move your body', '🏃', <int>[2, 4, 6]),
      make('plan', 'Plan tomorrow', '🗒️', <int>[1, 3, 5]),
    ];
  }
}
