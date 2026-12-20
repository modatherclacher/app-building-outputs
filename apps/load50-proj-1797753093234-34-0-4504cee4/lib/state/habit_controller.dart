import 'dart:collection';

import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../utils/date_helpers.dart';

class HabitController extends ChangeNotifier {
  HabitController({DateTime? now}) : _now = now ?? DateTime.now() {
    _seed();
  }

  final DateTime _now;
  final List<Habit> _habits = [];
  final Map<String, Set<String>> _completions = {};
  DateTime? _selectedDate;
  int _nextId = 1;

  DateTime get today => dateOnly(_now);

  UnmodifiableListView<Habit> get habits => UnmodifiableListView(_habits);

  DateTime get selectedDate {
    final selected = _selectedDate;
    if (selected == null || selected.isAfter(today)) {
      return today;
    }
    return selected;
  }

  List<DateTime> get lastSevenDays => [
        for (var offset = 6; offset >= 0; offset--) addDays(today, -offset),
      ];

  void _seed() {
    final today = this.today;
    final createdAt = addDays(today, -21);

    _habits.addAll([
      Habit(
        id: 'seed-stretch',
        name: 'Morning stretch',
        icon: Icons.self_improvement_rounded,
        part: DayPart.morning,
        createdAt: createdAt,
      ),
      Habit(
        id: 'seed-water',
        name: 'Drink a glass of water',
        icon: Icons.water_drop_rounded,
        part: DayPart.morning,
        createdAt: createdAt,
      ),
      Habit(
        id: 'seed-read',
        name: 'Read 10 pages',
        icon: Icons.menu_book_rounded,
        part: DayPart.anytime,
        createdAt: createdAt,
      ),
      Habit(
        id: 'seed-walk',
        name: 'Walk for 20 minutes',
        icon: Icons.directions_walk_rounded,
        part: DayPart.afternoon,
        createdAt: createdAt,
      ),
      Habit(
        id: 'seed-phone',
        name: 'Phone away by 10 PM',
        icon: Icons.bedtime_rounded,
        part: DayPart.evening,
        createdAt: createdAt,
      ),
    ]);

    final patterns = <String, List<bool>>{
      'seed-stretch': [true, false, true, true, true, true, true],
      'seed-water': [true, true, true, false, true, false, true],
      'seed-read': [false, true, true, true, false, true, false],
      'seed-walk': [true, false, true, true, true, false, false],
      'seed-phone': [false, false, true, false, true, true, false],
    };

    patterns.forEach((habitId, pattern) {
      final doneDays = <String>{};
      for (var index = 0; index < pattern.length; index++) {
        if (pattern[index]) {
          doneDays.add(dateKey(addDays(today, index - 6)));
        }
      }
      _completions[habitId] = doneDays;
    });
  }

  Habit? habitById(String habitId) {
    for (final habit in _habits) {
      if (habit.id == habitId) {
        return habit;
      }
    }
    return null;
  }

  bool hasHabitNamed(String name, {String? excludeId}) {
    final candidate = name.trim().toLowerCase();
    return _habits.any(
      (habit) =>
          habit.id != excludeId && habit.name.trim().toLowerCase() == candidate,
    );
  }

  List<Habit> habitsForPart(DayPart part) =>
      _habits.where((habit) => habit.part == part).toList(growable: false);

  bool isCompleted(String habitId, DateTime date) =>
      _completions[habitId]?.contains(dateKey(date)) ?? false;

  int completedCount(DateTime date) {
    final dayKey = dateKey(date);
    return _habits
        .where((habit) => _completions[habit.id]?.contains(dayKey) ?? false)
        .length;
  }

  double progressFor(DateTime date) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedCount(date) / _habits.length;
  }

  bool isDayComplete(DateTime date) =>
      _habits.isNotEmpty && completedCount(date) == _habits.length;

  void selectDate(DateTime date) {
    final normalized = dateOnly(date);
    final bounded = normalized.isAfter(today) ? today : normalized;
    if (_selectedDate != null && isSameDay(_selectedDate!, bounded)) {
      return;
    }
    _selectedDate = bounded;
    notifyListeners();
  }

  void selectToday() {
    if (_selectedDate == null || isSameDay(_selectedDate!, today)) {
      return;
    }
    _selectedDate = today;
    notifyListeners();
  }

  bool toggleHabit(String habitId, DateTime date) {
    final day = dateOnly(date);
    if (habitById(habitId) == null || day.isAfter(today)) {
      return false;
    }
    final doneDays = _completions.putIfAbsent(habitId, () => <String>{});
    final key = dateKey(day);
    final isNowDone = !doneDays.contains(key);
    if (isNowDone) {
      doneDays.add(key);
    } else {
      doneDays.remove(key);
    }
    notifyListeners();
    return isNowDone;
  }

  Habit addHabit({
    required String name,
    required IconData icon,
    required DayPart part,
  }) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: name.trim(),
      icon: icon,
      part: part,
      createdAt: _now,
    );
    _habits.add(habit);
    _completions[habit.id] = <String>{};
    notifyListeners();
    return habit;
  }

  void updateHabit({
    required String habitId,
    required String name,
    required IconData icon,
    required DayPart part,
  }) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) {
      return;
    }
    _habits[index] = _habits[index].copyWith(
      name: name.trim(),
      icon: icon,
      part: part,
    );
    notifyListeners();
  }

  HabitDeletion? removeHabit(String habitId) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) {
      return null;
    }
    final habit = _habits.removeAt(index);
    final completions = _completions.remove(habitId) ?? <String>{};
    notifyListeners();
    return HabitDeletion(
      habit: habit,
      index: index,
      completions: Set<String>.of(completions),
    );
  }

  void restoreHabit(HabitDeletion deletion) {
    if (habitById(deletion.habit.id) != null) {
      return;
    }
    final index = deletion.index.clamp(0, _habits.length);
    _habits.insert(index, deletion.habit);
    _completions[deletion.habit.id] = Set<String>.of(deletion.completions);
    notifyListeners();
  }

  int currentStreak(String habitId) {
    final doneDays = _completions[habitId];
    if (doneDays == null || doneDays.isEmpty) {
      return 0;
    }
    var cursor = today;
    if (!doneDays.contains(dateKey(cursor))) {
      cursor = addDays(cursor, -1);
    }
    var streak = 0;
    while (doneDays.contains(dateKey(cursor))) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int completedInLastDays(String habitId, {int days = 7}) {
    final doneDays = _completions[habitId];
    if (doneDays == null) {
      return 0;
    }
    var count = 0;
    for (var offset = 0; offset < days; offset++) {
      if (doneDays.contains(dateKey(addDays(today, -offset)))) {
        count++;
      }
    }
    return count;
  }

  int completedInLastSevenDays(String habitId) =>
      completedInLastDays(habitId, days: 7);

  double weeklyRateFor(String habitId) => completedInLastSevenDays(habitId) / 7;

  int get weeklyCompletedTotal {
    var total = 0;
    for (final habit in _habits) {
      total += completedInLastSevenDays(habit.id);
    }
    return total;
  }

  int get weeklyPossibleTotal => _habits.length * 7;

  double get weeklyConsistency {
    if (_habits.isEmpty) {
      return 0;
    }
    return weeklyCompletedTotal / weeklyPossibleTotal;
  }

  List<Habit> get weeklyLeaderboard {
    final sorted = List<Habit>.of(_habits);
    sorted.sort((a, b) {
      final rateCompare = weeklyRateFor(b.id).compareTo(weeklyRateFor(a.id));
      if (rateCompare != 0) {
        return rateCompare;
      }
      final streakCompare = currentStreak(b.id).compareTo(currentStreak(a.id));
      if (streakCompare != 0) {
        return streakCompare;
      }
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return sorted;
  }

  int get bestCurrentStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = currentStreak(habit.id);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  Habit? get bestStreakHabit {
    Habit? leader;
    var best = 0;
    for (final habit in _habits) {
      final streak = currentStreak(habit.id);
      if (streak > best) {
        best = streak;
        leader = habit;
      }
    }
    return leader;
  }
}
