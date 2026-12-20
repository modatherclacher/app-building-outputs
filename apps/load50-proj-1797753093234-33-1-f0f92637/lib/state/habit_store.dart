import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme.dart';
import '../utils/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? today}) : _today = dateOnly(today ?? DateTime.now()) {
    _weekStart = _startOfWeek(_today);
    _selectedDate = _today;
    _seedHabits();
  }

  final DateTime _today;
  final List<Habit> _habits = <Habit>[];
  late DateTime _selectedDate;
  late DateTime _weekStart;
  int _nextId = 1;

  DateTime get today => _today;

  DateTime get selectedDate => _selectedDate;

  DateTime get weekStart => _weekStart;

  bool get isSelectedToday => isSameDay(_selectedDate, _today);

  bool get canShowNextWeek =>
      !addDays(_weekStart, 7).isAfter(_startOfWeek(_today));

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  List<DateTime> get visibleWeekDays =>
      List<DateTime>.generate(7, (int index) => addDays(_weekStart, index));

  List<Habit> habitsForDay(DateTime date) {
    final day = dateOnly(date);
    return _habits.where((Habit habit) => habit.isTrackedOn(day)).toList();
  }

  bool nameIsTaken(String name, {String? excludingId}) {
    final normalized = name.trim().toLowerCase();
    return _habits.any(
      (Habit habit) =>
          habit.id != excludingId && habit.name.toLowerCase() == normalized,
    );
  }

  void selectDate(DateTime date) {
    final day = dateOnly(date);
    if (day.isAfter(_today)) {
      return;
    }
    _selectedDate = day;
    _weekStart = _startOfWeek(day);
    notifyListeners();
  }

  void showPreviousWeek() {
    _selectedDate = addDays(_selectedDate, -7);
    _weekStart = _startOfWeek(_selectedDate);
    notifyListeners();
  }

  void showNextWeek() {
    if (!canShowNextWeek) {
      return;
    }
    final next = addDays(_selectedDate, 7);
    _selectedDate = next.isAfter(_today) ? _today : next;
    _weekStart = _startOfWeek(_selectedDate);
    notifyListeners();
  }

  void goToToday() {
    if (isSelectedToday) {
      return;
    }
    _selectedDate = _today;
    _weekStart = _startOfWeek(_today);
    notifyListeners();
  }

  void toggleHabit(String habitId, DateTime date) {
    final index = _habits.indexWhere((Habit habit) => habit.id == habitId);
    if (index == -1) {
      return;
    }
    final day = dateOnly(date);
    final habit = _habits[index];
    if (day.isAfter(_today) || !habit.isTrackedOn(day)) {
      return;
    }
    final updatedCompletions = <String>{...habit.completions};
    final key = dateKey(day);
    if (!updatedCompletions.remove(key)) {
      updatedCompletions.add(key);
    }
    _habits[index] = habit.copyWith(completions: updatedCompletions);
    notifyListeners();
  }

  bool addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || nameIsTaken(trimmed)) {
      return false;
    }
    _habits.add(
      Habit(
        id: 'habit-${_nextId++}',
        name: trimmed,
        emoji: emoji,
        color: color,
        createdOn: _today,
      ),
    );
    _selectedDate = _today;
    _weekStart = _startOfWeek(_today);
    notifyListeners();
    return true;
  }

  bool updateHabit(
    String habitId, {
    required String name,
    required String emoji,
    required Color color,
  }) {
    final index = _habits.indexWhere((Habit habit) => habit.id == habitId);
    if (index == -1) {
      return false;
    }
    final trimmed = name.trim();
    if (trimmed.isEmpty || nameIsTaken(trimmed, excludingId: habitId)) {
      return false;
    }
    _habits[index] = _habits[index].copyWith(
      name: trimmed,
      emoji: emoji,
      color: color,
    );
    notifyListeners();
    return true;
  }

  bool deleteHabit(String habitId) {
    final index = _habits.indexWhere((Habit habit) => habit.id == habitId);
    if (index == -1) {
      return false;
    }
    _habits.removeAt(index);
    notifyListeners();
    return true;
  }

  int countCompleted(List<Habit> habits, DateTime date) =>
      habits.where((Habit habit) => habit.isCompletedOn(date)).length;

  DateTime _startOfWeek(DateTime date) {
    final day = dateOnly(date);
    return addDays(day, -(day.weekday - DateTime.monday));
  }

  void _seedHabits() {
    final DateTime start = addDays(_today, -30);

    Set<String> pastDays(List<int> daysAgo) => <String>{
          for (final int offset in daysAgo) dateKey(addDays(_today, -offset)),
        };

    _habits.addAll(<Habit>[
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        color: kHabitPalette[1].color,
        createdOn: start,
        completions: pastDays(<int>[
          1,
          2,
          3,
          4,
          5,
          6,
          8,
          9,
          10,
          12,
          13,
          15,
          16,
          18,
          20,
          21,
          23,
          25,
          27,
        ]),
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Read 10 pages',
        emoji: '📖',
        color: kHabitPalette[4].color,
        createdOn: start,
        completions: pastDays(<int>[
          1,
          2,
          4,
          5,
          7,
          8,
          10,
          11,
          13,
          15,
          16,
          18,
          20,
          23,
          24,
        ]),
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Move for 20 minutes',
        emoji: '🏃',
        color: kHabitPalette[3].color,
        createdOn: start,
        completions: pastDays(<int>[
          2,
          4,
          6,
          8,
          9,
          11,
          13,
          14,
          16,
          18,
          21,
          22,
          25,
        ]),
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Tidy for 5 minutes',
        emoji: '🧹',
        color: kHabitPalette[7].color,
        createdOn: start,
        completions: pastDays(<int>[
          1,
          3,
          5,
          7,
          9,
          11,
          13,
          15,
          17,
          19,
          22,
          24,
          26,
        ]),
      ),
    ]);
  }
}
