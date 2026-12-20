import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? now}) : _today = dateOnly(now ?? DateTime.now()) {
    _seed();
  }

  final DateTime _today;
  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  DateTime get today => _today;
  List<Habit> get habits => List.unmodifiable(_habits);
  int get total => _habits.length;
  int get completedToday => _habits.where((h) => h.isDoneOn(_today)).length;

  double get progressToday => total == 0 ? 0 : completedToday / total;

  List<DateTime> get lastSevenDays => List<DateTime>.generate(
        7,
        (i) => _today.subtract(Duration(days: 6 - i)),
      );

  double completionOn(DateTime day) {
    if (_habits.isEmpty) return 0;
    final done = _habits.where((h) => h.isDoneOn(day)).length;
    return done / _habits.length;
  }

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final value = habit.streakOn(_today);
      if (value > best) best = value;
    }
    return best;
  }

  void toggleHabit(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        habit.toggle(_today);
        notifyListeners();
        return;
      }
    }
  }

  void addHabit({required String name, required String emoji}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(
      Habit(
        id: 'habit-${_nextId++}',
        name: trimmed,
        emoji: emoji,
      ),
    );
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((h) => h.id == id);
    notifyListeners();
  }

  void _seed() {
    final today = _today;
    DateTime back(int days) => today.subtract(Duration(days: days));

    _habits.addAll(<Habit>[
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Drink water',
        emoji: '\u{1F4A7}',
        completedDays: <String>{
          dayKey(today),
          dayKey(back(1)),
          dayKey(back(2)),
          dayKey(back(3)),
        },
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Read 10 pages',
        emoji: '\u{1F4D6}',
        completedDays: <String>{
          dayKey(back(1)),
          dayKey(back(2)),
          dayKey(back(4)),
        },
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Move your body',
        emoji: '\u{1F3C3}',
        completedDays: <String>{
          dayKey(today),
          dayKey(back(2)),
          dayKey(back(3)),
        },
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Tidy for 5 minutes',
        emoji: '\u{1F9F9}',
        completedDays: <String>{
          dayKey(back(3)),
          dayKey(back(5)),
        },
      ),
    ]);
  }
}
