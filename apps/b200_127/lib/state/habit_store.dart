import 'package:flutter/material.dart';

import '../models/habit.dart';

/// In-memory source of truth for habits and their daily check-ins.
class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  static const List<Color> _palette = <Color>[
    Color(0xFF2F80ED),
    Color(0xFF27AE60),
    Color(0xFFF2994A),
    Color(0xFF9B51E0),
    Color(0xFFEB5757),
    Color(0xFF00A3A3),
    Color(0xFF6C5CE7),
  ];

  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int completedCountOn(DateTime day) =>
      _habits.where((habit) => habit.isCompletedOn(day)).length;

  void addHabit({required String name, required String emoji}) {
    _habits.add(
      Habit(
        id: _nextId++,
        name: name.trim(),
        emoji: emoji,
        color: _palette[(_nextId - 1) % _palette.length],
      ),
    );
    notifyListeners();
  }

  void toggleCompletion(Habit habit, DateTime day) {
    final index = _habits.indexWhere((item) => item.id == habit.id);
    if (index == -1) return;
    _habits[index].toggle(day);
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.removeWhere((item) => item.id == habit.id);
    notifyListeners();
  }

  void _seed() {
    final today = DateUtils.dateOnly(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));
    final twoDaysAgo = today.subtract(const Duration(days: 2));
    final threeDaysAgo = today.subtract(const Duration(days: 3));

    _habits.addAll(<Habit>[
      Habit(
        id: _nextId++,
        name: 'Drink water',
        emoji: '💧',
        color: _palette[0],
        completedDays: <String>{
          dateKey(yesterday),
          dateKey(twoDaysAgo),
          dateKey(threeDaysAgo),
        },
      ),
      Habit(
        id: _nextId++,
        name: 'Read 20 pages',
        emoji: '📚',
        color: _palette[1],
        completedDays: <String>{
          dateKey(yesterday),
          dateKey(twoDaysAgo),
        },
      ),
      Habit(
        id: _nextId++,
        name: 'Exercise',
        emoji: '🏃',
        color: _palette[2],
        completedDays: <String>{dateKey(threeDaysAgo)},
      ),
      Habit(
        id: _nextId++,
        name: 'Meditate',
        emoji: '🧘',
        color: _palette[3],
      ),
    ]);
  }
}
