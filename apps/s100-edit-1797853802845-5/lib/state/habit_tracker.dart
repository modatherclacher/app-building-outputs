import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitTracker extends ChangeNotifier {
  HabitTracker({DateTime? today})
      : _today = DateUtils.dateOnly(today ?? DateTime.now()) {
    _seedDefaults();
  }

  final DateTime _today;
  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _log = <String, Set<String>>{};
  int _nextId = 1;

  DateTime get today => _today;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get totalHabits => _habits.length;

  int get completedToday => completedCountFor(_today);

  double get todayRatio {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedToday / _habits.length;
  }

  bool get allDone => _habits.isNotEmpty && completedToday == _habits.length;

  List<DayProgress> get lastSevenDays {
    return List<DayProgress>.generate(7, (index) {
      final date = DateUtils.dateOnly(
        _today.subtract(Duration(days: 6 - index)),
      );
      return DayProgress(
        date: date,
        completed: completedCountFor(date),
        total: _habits.length,
      );
    });
  }

  double get weekAverage {
    if (_habits.isEmpty) {
      return 0;
    }
    final days = lastSevenDays;
    final total = days.fold<double>(0, (sum, day) => sum + day.ratio);
    return total / days.length;
  }

  int get currentStreak {
    var cursor = _today;
    if (completedCountFor(cursor) == 0) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (completedCountFor(cursor) > 0 && streak < 366) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int weekCountFor(String habitId) {
    return lastSevenDays.where((day) => isCompleted(habitId, day.date)).length;
  }

  int habitStreak(String habitId) {
    var cursor = _today;
    if (!isCompleted(habitId, cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isCompleted(habitId, cursor) && streak < 366) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  bool isCompleted(String habitId, DateTime date) {
    final ids = _log[_key(DateUtils.dateOnly(date))];
    return ids != null && ids.contains(habitId);
  }

  int completedCountFor(DateTime date) {
    final ids = _log[_key(DateUtils.dateOnly(date))];
    if (ids == null || ids.isEmpty) {
      return 0;
    }
    var count = 0;
    for (final habit in _habits) {
      if (ids.contains(habit.id)) {
        count += 1;
      }
    }
    return count;
  }

  void toggleHabit(Habit habit) {
    if (!_habits.any((item) => item.id == habit.id)) {
      return;
    }
    final ids = _log.putIfAbsent(_key(_today), () => <String>{});
    if (!ids.remove(habit.id)) {
      ids.add(habit.id);
    }
    notifyListeners();
  }

  bool addHabit({
    required String title,
    required IconData icon,
    required HabitTime time,
  }) {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty || _isDuplicate(cleanTitle)) {
      return false;
    }
    _habits.add(
      Habit(
        id: 'habit-${_nextId++}',
        title: cleanTitle,
        icon: icon,
        time: time,
      ),
    );
    notifyListeners();
    return true;
  }

  bool updateHabit(
    String id, {
    required String title,
    required IconData icon,
    required HabitTime time,
  }) {
    final cleanTitle = title.trim();
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1 ||
        cleanTitle.isEmpty ||
        _isDuplicate(cleanTitle, ignoreId: id)) {
      return false;
    }
    _habits[index] = _habits[index].copyWith(
      title: cleanTitle,
      icon: icon,
      time: time,
    );
    notifyListeners();
    return true;
  }

  void removeHabit(String id) {
    final before = _habits.length;
    _habits.removeWhere((habit) => habit.id == id);
    if (_habits.length == before) {
      return;
    }
    for (final ids in _log.values) {
      ids.remove(id);
    }
    notifyListeners();
  }

  bool _isDuplicate(String title, {String? ignoreId}) {
    final normalized = title.toLowerCase();
    return _habits.any(
      (habit) =>
          habit.id != ignoreId && habit.title.toLowerCase() == normalized,
    );
  }

  void _seedDefaults() {
    final defaults = <({String title, IconData icon, HabitTime time})>[
      (
        title: 'Breathe for two minutes',
        icon: Icons.air_rounded,
        time: HabitTime.morning,
      ),
      (
        title: 'Step outside for fresh air',
        icon: Icons.forest_rounded,
        time: HabitTime.midday,
      ),
      (
        title: 'Drink a glass of water',
        icon: Icons.water_drop_rounded,
        time: HabitTime.midday,
      ),
      (
        title: 'Stretch or take a short walk',
        icon: Icons.directions_walk_rounded,
        time: HabitTime.midday,
      ),
      (
        title: 'Note one good thing',
        icon: Icons.edit_note_rounded,
        time: HabitTime.evening,
      ),
    ];

    for (final item in defaults) {
      _habits.add(
        Habit(
          id: 'habit-${_nextId++}',
          title: item.title,
          icon: item.icon,
          time: item.time,
        ),
      );
    }

    final seededIds = _habits.map((habit) => habit.id).toList();
    final completedByDaysAgo = <int, int>{
      1: 5,
      2: 5,
      3: 4,
      4: 5,
      5: 2,
      6: 5,
    };
    for (final entry in completedByDaysAgo.entries) {
      final date = DateUtils.dateOnly(
        _today.subtract(Duration(days: entry.key)),
      );
      final ids = <String>{};
      for (var i = 0; i < entry.value && i < seededIds.length; i += 1) {
        ids.add(seededIds[i]);
      }
      _log[_key(date)] = ids;
    }
  }

  String _key(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
