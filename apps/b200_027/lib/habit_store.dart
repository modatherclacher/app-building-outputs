import 'package:flutter/foundation.dart';

import 'models.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? now}) {
    final today = now ?? DateTime.now();

    final water = Habit(
      id: 'sample-water',
      name: 'Drink 8 glasses of water',
      emoji: '💧',
    );
    for (var i = 1; i <= 4; i++) {
      water.completedDays.add(dateKey(today.subtract(Duration(days: i))));
    }
    water.completedDays.add(dateKey(today));

    final reading = Habit(
      id: 'sample-read',
      name: 'Read for 20 minutes',
      emoji: '📚',
    );
    reading.completedDays.add(dateKey(today));
    reading.completedDays.add(
      dateKey(today.subtract(const Duration(days: 1))),
    );

    final walk = Habit(
      id: 'sample-walk',
      name: 'Take a 15 minute walk',
      emoji: '🏃',
    );

    _habits.addAll([water, reading, walk]);
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get totalHabits => _habits.length;

  int get completedToday {
    final today = DateTime.now();
    return _habits.where((habit) => habit.isCompletedOn(today)).length;
  }

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  int streakFor(Habit habit) => habit.streakOn(DateTime.now());

  bool isDoneToday(Habit habit) => habit.isCompletedOn(DateTime.now());

  void toggleHabit(String id) {
    final today = DateTime.now();
    for (final habit in _habits) {
      if (habit.id == id) {
        habit.toggle(today);
        notifyListeners();
        return;
      }
    }
  }

  void addHabit(String name, String emoji) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: trimmed,
        emoji: emoji,
      ),
    );
    notifyListeners();
  }

  void removeHabit(String id) {
    final removed = _habits.length;
    _habits.removeWhere((habit) => habit.id == id);
    if (_habits.length != removed) {
      notifyListeners();
    }
  }
}
