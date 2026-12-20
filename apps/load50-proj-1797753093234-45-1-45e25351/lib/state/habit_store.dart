import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({bool seed = true}) {
    if (seed) {
      _seed();
    }
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get today => dayOnly(DateTime.now());

  int get habitCount => _habits.length;

  int get completedToday =>
      _habits.where((Habit habit) => habit.isCompletedOn(today)).length;

  int get remainingToday => habitCount - completedToday;

  double get todayProgress => habitCount == 0 ? 0 : completedToday / habitCount;

  bool get allDone => habitCount > 0 && completedToday == habitCount;

  int get totalCheckIns =>
      _habits.fold<int>(0, (int sum, Habit habit) => sum + habit.completedDays.length);

  List<DateTime> get lastSevenDays => List<DateTime>.generate(
    7,
    (int index) => today.subtract(Duration(days: 6 - index)),
  );

  List<double> get weeklyProgress =>
      lastSevenDays.map(_progressForDay).toList(growable: false);

  double get weeklyAverage {
    final List<double> values = weeklyProgress;
    if (values.isEmpty) {
      return 0;
    }
    return values.reduce((double a, double b) => a + b) / values.length;
  }

  Habit? get topStreakHabit {
    Habit? best;
    var bestStreak = -1;
    for (final Habit habit in _habits) {
      final int streak = habit.currentStreak();
      if (streak > bestStreak) {
        best = habit;
        bestStreak = streak;
      }
    }
    return best;
  }

  double _progressForDay(DateTime day) {
    final List<Habit> eligible = _habits
        .where((Habit habit) => !dayOnly(habit.createdAt).isAfter(day))
        .toList();
    if (eligible.isEmpty) {
      return 0;
    }
    final int done =
        eligible.where((Habit habit) => habit.isCompletedOn(day)).length;
    return done / eligible.length;
  }

  void toggleToday(Habit habit) {
    final String key = dayKey(today);
    if (!habit.completedDays.add(key)) {
      habit.completedDays.remove(key);
    }
    notifyListeners();
  }

  Habit addHabit({
    required String name,
    required IconData icon,
    required Color color,
  }) {
    final Habit habit = Habit(
      id: 'habit-${_nextId++}',
      name: name.trim(),
      icon: icon,
      color: color,
      createdAt: today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(
    Habit habit, {
    String? name,
    IconData? icon,
    Color? color,
  }) {
    if (!_habits.contains(habit)) {
      return;
    }
    if (name != null && name.trim().isNotEmpty) {
      habit.name = name.trim();
    }
    if (icon != null) {
      habit.icon = icon;
    }
    if (color != null) {
      habit.color = color;
    }
    notifyListeners();
  }

  int removeHabit(Habit habit) {
    final int index = _habits.indexOf(habit);
    if (index == -1) {
      return -1;
    }
    _habits.removeAt(index);
    notifyListeners();
    return index;
  }

  void restoreHabit(Habit habit, int index) {
    if (_habits.contains(habit)) {
      return;
    }
    final int safeIndex = index.clamp(0, _habits.length).toInt();
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  void _seed() {
    final DateTime now = today;
    final DateTime created = now.subtract(const Duration(days: 30));
    final List<Habit> seeded = <Habit>[
      Habit(
        id: 'seed-water',
        name: 'Drink water',
        icon: Icons.water_drop_outlined,
        color: const Color(0xFF007A87),
        createdAt: created,
      ),
      Habit(
        id: 'seed-read',
        name: 'Read 10 pages',
        icon: Icons.menu_book_outlined,
        color: const Color(0xFF4A5C92),
        createdAt: created,
      ),
      Habit(
        id: 'seed-walk',
        name: 'Morning walk',
        icon: Icons.directions_walk_rounded,
        color: const Color(0xFF8A5100),
        createdAt: created,
      ),
      Habit(
        id: 'seed-meditate',
        name: 'Meditate',
        icon: Icons.self_improvement_rounded,
        color: const Color(0xFF2E6B4F),
        createdAt: created,
      ),
    ];
    final Map<String, List<int>> history = <String, List<int>>{
      'seed-water': <int>[1, 2, 3, 4, 5, 6],
      'seed-read': <int>[1, 2, 4, 5, 6],
      'seed-walk': <int>[2, 3, 4, 6],
      'seed-meditate': <int>[0, 1, 2, 3, 4, 5],
    };
    for (final Habit habit in seeded) {
      for (final int daysAgo in history[habit.id] ?? const <int>[]) {
        habit.completedDays.add(dayKey(now.subtract(Duration(days: daysAgo))));
      }
    }
    _habits.addAll(seeded);
  }
}
