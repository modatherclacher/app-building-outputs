import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({List<Habit>? habits}) : _habits = List.of(habits ?? _seed);

  static const _seed = [
    Habit(id: 'h1', name: 'Drink 8 glasses of water', emoji: '💧'),
    Habit(id: 'h2', name: 'Move for 30 minutes', emoji: '🏃'),
    Habit(id: 'h3', name: 'Read 10 pages', emoji: '📚'),
    Habit(id: 'h4', name: 'Sleep before 11pm', emoji: '🌙'),
  ];

  final List<Habit> _habits;

  List<Habit> get habits => List.unmodifiable(_habits);

  DateTime get today => DateTime.now();

  int get completedToday =>
      _habits.where((h) => h.isDoneOn(today)).length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  void toggle(String id, DateTime day) {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return;
    _habits[index] = _habits[index].toggleOn(day);
    notifyListeners();
  }

  void add(String name, String emoji) {
    _habits.add(Habit(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim(),
      emoji: emoji.isEmpty ? '✅' : emoji,
    ));
    notifyListeners();
  }

  void remove(String id) {
    _habits.removeWhere((h) => h.id == id);
    notifyListeners();
  }
}
