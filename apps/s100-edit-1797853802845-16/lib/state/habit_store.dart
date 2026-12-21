import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completions = <String, Set<String>>{};
  int _nextId = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  DateTime get today {
    final DateTime now = _clock();
    return DateTime(now.year, now.month, now.day);
  }

  static String keyFor(DateTime day) {
    final String month = day.month.toString().padLeft(2, '0');
    final String date = day.day.toString().padLeft(2, '0');
    return '${day.year}-$month-$date';
  }

  bool isCompleted(String habitId, DateTime day) {
    return _completions[keyFor(day)]?.contains(habitId) ?? false;
  }

  bool isCompletedToday(String habitId) => isCompleted(habitId, today);

  int completedCount(DateTime day) {
    final Set<String>? done = _completions[keyFor(day)];
    if (done == null || done.isEmpty) {
      return 0;
    }
    return _habits.where((Habit habit) => done.contains(habit.id)).length;
  }

  int get completedToday => completedCount(today);

  double progressFor(DateTime day) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedCount(day) / _habits.length;
  }

  double get todayProgress => progressFor(today);

  bool allCompletedOn(DateTime day) {
    return _habits.isNotEmpty && completedCount(day) == _habits.length;
  }

  bool get allDoneToday => allCompletedOn(today);

  int get currentStreak {
    if (_habits.isEmpty) {
      return 0;
    }
    DateTime cursor = today;
    if (!allCompletedOn(cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    int streak = 0;
    while (allCompletedOn(cursor)) {
      streak++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return streak;
  }

  List<DateTime> recentDays({int count = 7}) {
    final DateTime end = today;
    return <DateTime>[
      for (int offset = count - 1; offset >= 0; offset--)
        DateTime(end.year, end.month, end.day - offset),
    ];
  }

  int completionsForHabit(String habitId, Iterable<DateTime> days) {
    return days.where((DateTime day) => isCompleted(habitId, day)).length;
  }

  int perfectDaysIn(Iterable<DateTime> days) {
    return days.where(allCompletedOn).length;
  }

  int get totalCheckIns {
    final Set<String> knownIds = _habits.map((Habit habit) => habit.id).toSet();
    int total = 0;
    for (final Set<String> done in _completions.values) {
      total += done.where(knownIds.contains).length;
    }
    return total;
  }

  void toggle(String habitId, [DateTime? day]) {
    if (!_habits.any((Habit habit) => habit.id == habitId)) {
      return;
    }
    final String key = keyFor(day ?? today);
    final Set<String> done = _completions.putIfAbsent(key, () => <String>{});
    if (!done.add(habitId)) {
      done.remove(habitId);
    }
    if (done.isEmpty) {
      _completions.remove(key);
    }
    notifyListeners();
  }

  Habit addHabit({
    required String name,
    required String emoji,
    required int colorIndex,
  }) {
    final Habit habit = Habit(
      id: 'habit_${_nextId++}',
      name: name.trim(),
      emoji: emoji,
      colorIndex: colorIndex,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(
    String habitId, {
    required String name,
    required String emoji,
    required int colorIndex,
  }) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == habitId);
    if (index == -1) {
      return;
    }
    _habits[index] = _habits[index].copyWith(
      name: name.trim(),
      emoji: emoji,
      colorIndex: colorIndex,
    );
    notifyListeners();
  }

  void deleteHabit(String habitId) {
    final int before = _habits.length;
    _habits.removeWhere((Habit habit) => habit.id == habitId);
    if (_habits.length == before) {
      return;
    }
    for (final Set<String> done in _completions.values) {
      done.remove(habitId);
    }
    _completions.removeWhere(
      (String key, Set<String> done) => done.isEmpty,
    );
    notifyListeners();
  }
}
