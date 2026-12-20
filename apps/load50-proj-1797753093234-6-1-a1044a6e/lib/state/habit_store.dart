import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class DaySummary {
  const DaySummary({
    required this.date,
    required this.scheduled,
    required this.completed,
  });

  final DateTime date;
  final int scheduled;
  final int completed;

  bool get isRestDay => scheduled == 0;
  bool get isComplete => scheduled > 0 && completed >= scheduled;
  double get ratio =>
      scheduled == 0 ? 0 : (completed / scheduled).clamp(0.0, 1.0);
  int get remaining => scheduled - completed;
}

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    _seed();
  }

  final DateTime Function() _clock;
  final List<Habit> _habits = [];
  final Map<String, Set<String>> _completions = {};
  int _nextId = 1;

  DateTime get now => _clock();
  DateTime get today => dateOnly(now);
  List<Habit> get habits => List.unmodifiable(_habits);

  void _seed() {
    final created = addDays(today, -20);
    final seeded = [
      Habit(
        id: 'h1',
        name: 'Drink water',
        emoji: '💧',
        tone: HabitTone.ocean,
        days: Habit.allDays,
        createdAt: created,
      ),
      Habit(
        id: 'h2',
        name: 'Read 10 pages',
        emoji: '📖',
        tone: HabitTone.amber,
        days: Habit.allDays,
        createdAt: created,
      ),
      Habit(
        id: 'h3',
        name: 'Morning stretch',
        emoji: '🌿',
        tone: HabitTone.forest,
        days: Habit.weekdays,
        createdAt: created,
      ),
      Habit(
        id: 'h4',
        name: 'Plan tomorrow',
        emoji: '📝',
        tone: HabitTone.violet,
        days: Habit.allDays,
        createdAt: created,
      ),
    ];
    _habits.addAll(seeded);
    _nextId = seeded.length + 1;
    for (final habit in seeded) {
      for (var offset = 1; offset <= 20; offset++) {
        final date = addDays(today, -offset);
        if (!habit.isScheduledOn(date)) continue;
        if (_seededCompletion(habit.id, offset)) {
          _mark(habit.id, date, true);
        }
      }
    }
    _mark('h1', today, true);
    final stretch = _habits.firstWhere((habit) => habit.id == 'h3');
    if (stretch.isScheduledOn(today)) {
      _mark('h3', today, true);
    }
  }

  bool _seededCompletion(String habitId, int offset) {
    switch (habitId) {
      case 'h1':
        return offset % 5 != 0;
      case 'h2':
        return offset % 2 == 0;
      case 'h3':
        return offset % 7 != 0;
      case 'h4':
        return offset % 3 == 0;
      default:
        return false;
    }
  }

  void _mark(String habitId, DateTime date, bool completed) {
    final key = dateKey(date);
    final set = _completions.putIfAbsent(key, () => <String>{});
    if (completed) {
      set.add(habitId);
    } else {
      set.remove(habitId);
      if (set.isEmpty) {
        _completions.remove(key);
      }
    }
  }

  bool isCompleted(String habitId, [DateTime? date]) {
    return _completions[dateKey(date ?? today)]?.contains(habitId) ?? false;
  }

  List<Habit> scheduledFor(DateTime date) {
    final day = dateOnly(date);
    return _habits
        .where((habit) => habit.isScheduledOn(day))
        .toList(growable: false);
  }

  int completedCount(DateTime date) {
    final day = dateOnly(date);
    return scheduledFor(day)
        .where((habit) => isCompleted(habit.id, day))
        .length;
  }

  DaySummary summaryFor(DateTime date) {
    final day = dateOnly(date);
    final scheduled = scheduledFor(day);
    final completed =
        scheduled.where((habit) => isCompleted(habit.id, day)).length;
    return DaySummary(
      date: day,
      scheduled: scheduled.length,
      completed: completed,
    );
  }

  List<DaySummary> recentDays(int count) {
    return List.generate(
      count,
      (index) => summaryFor(addDays(today, index - (count - 1))),
    );
  }

  bool toggleHabit(String habitId, {DateTime? date}) {
    final day = dateOnly(date ?? today);
    final next = !isCompleted(habitId, day);
    _mark(habitId, day, next);
    notifyListeners();
    return next;
  }

  int completeAllToday() {
    final day = today;
    final pending = scheduledFor(day)
        .where((habit) => !isCompleted(habit.id, day))
        .toList(growable: false);
    if (pending.isEmpty) return 0;
    for (final habit in pending) {
      _mark(habit.id, day, true);
    }
    notifyListeners();
    return pending.length;
  }

  Habit addHabit({
    required String name,
    required String emoji,
    required HabitTone tone,
    required Set<int> days,
  }) {
    final habit = Habit(
      id: 'h${_nextId++}',
      name: name.trim(),
      emoji: emoji,
      tone: tone,
      days: days,
      createdAt: today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(Habit updated) {
    final index = _habits.indexWhere((habit) => habit.id == updated.id);
    if (index == -1) return;
    _habits[index] = updated;
    notifyListeners();
  }

  void deleteHabit(String habitId) {
    _habits.removeWhere((habit) => habit.id == habitId);
    for (final set in _completions.values) {
      set.remove(habitId);
    }
    _completions.removeWhere((_, set) => set.isEmpty);
    notifyListeners();
  }

  int streakFor(Habit habit, {DateTime? through}) {
    var cursor = dateOnly(through ?? today);
    final start = habit.createdAt;
    if (cursor.isBefore(start)) return 0;
    if (habit.isScheduledOn(cursor) && !isCompleted(habit.id, cursor)) {
      cursor = addDays(cursor, -1);
    }
    var streak = 0;
    while (!cursor.isBefore(start)) {
      if (habit.isScheduledOn(cursor)) {
        if (isCompleted(habit.id, cursor)) {
          streak++;
        } else {
          break;
        }
      }
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int longestStreakFor(Habit habit) {
    var cursor = habit.createdAt;
    final end = today;
    var best = 0;
    var current = 0;
    while (!cursor.isAfter(end)) {
      if (habit.isScheduledOn(cursor)) {
        if (isCompleted(habit.id, cursor)) {
          current++;
          if (current > best) best = current;
        } else {
          current = 0;
        }
      }
      cursor = addDays(cursor, 1);
    }
    return best;
  }

  int perfectDays({int days = 30}) {
    return recentDays(days).where((summary) => summary.isComplete).length;
  }
}
