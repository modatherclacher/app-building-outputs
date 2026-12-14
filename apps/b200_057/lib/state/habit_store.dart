import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({List<Habit>? habits}) : _habits = habits ?? <Habit>[];

  factory HabitStore.seeded() {
    final today = dateOnly(DateTime.now());
    DateTime daysAgo(int days) => today.subtract(Duration(days: days));

    return HabitStore(
      habits: <Habit>[
        Habit(
          id: 'seed-water',
          name: 'Drink 8 glasses of water',
          emoji: '💧',
          colorIndex: 0,
          completedDays: <DateTime>{daysAgo(0), daysAgo(1), daysAgo(2)},
        ),
        Habit(
          id: 'seed-read',
          name: 'Read 10 pages',
          emoji: '📚',
          colorIndex: 1,
          completedDays: <DateTime>{daysAgo(1), daysAgo(2), daysAgo(3), daysAgo(4)},
        ),
        Habit(
          id: 'seed-stretch',
          name: 'Morning stretch',
          emoji: '🧘',
          colorIndex: 2,
          completedDays: <DateTime>{daysAgo(1)},
        ),
        Habit(
          id: 'seed-walk',
          name: 'Walk 20 minutes',
          emoji: '🚶',
          colorIndex: 3,
        ),
      ],
    );
  }

  final List<Habit> _habits;
  int _idCounter = 0;

  DateTime get today => dateOnly(DateTime.now());

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get totalHabits => _habits.length;

  int get completedToday => _habits.where((habit) => habit.isDone(today)).length;

  double get progress => _habits.isEmpty ? 0 : completedToday / totalHabits;

  int streakFor(Habit habit) => habit.streak(today);

  void addHabit({required String name, required String emoji}) {
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}-${_idCounter++}',
        name: name,
        emoji: emoji,
        colorIndex: _habits.length % 6,
      ),
    );
    notifyListeners();
  }

  void deleteHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    notifyListeners();
  }

  void toggleToday(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        habit.toggle(today);
        break;
      }
    }
    notifyListeners();
  }
}
