import 'package:flutter/widgets.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore.seeded() {
    _seed();
  }

  final List<Habit> _habits = [];

  List<Habit> get habits => List.unmodifiable(_habits);

  int get totalHabits => _habits.length;

  int get completedToday =>
      _habits.where((habit) => habit.isDoneOn(DateTime.now())).length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  bool get allDoneToday =>
      _habits.isNotEmpty && completedToday == _habits.length;

  void toggleToday(Habit habit) {
    final today = dateOnly(DateTime.now());
    if (!habit.completions.remove(today)) {
      habit.completions.add(today);
    }
    notifyListeners();
  }

  void addHabit(String name, String emoji) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final now = DateTime.now();
    _habits.add(
      Habit(
        id: 'h${now.microsecondsSinceEpoch}',
        name: trimmed,
        emoji: emoji,
        createdAt: now,
      ),
    );
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void restoreHabit(Habit habit) {
    if (_habits.any((item) => item.id == habit.id)) return;
    _habits.add(habit);
    notifyListeners();
  }

  int streakFor(Habit habit, {DateTime? now}) {
    var day = dateOnly(now ?? DateTime.now());
    if (!habit.isDoneOn(day)) {
      day = day.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (habit.isDoneOn(day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = streakFor(habit);
      if (streak > best) best = streak;
    }
    return best;
  }

  List<DateTime> get weekDays => lastSevenDays();

  int completionsOn(DateTime day) =>
      _habits.where((habit) => habit.isDoneOn(day)).length;

  double completionRateOn(DateTime day) =>
      _habits.isEmpty ? 0 : completionsOn(day) / _habits.length;

  int get weeklyCheckIns {
    var total = 0;
    for (final day in weekDays) {
      total += completionsOn(day);
    }
    return total;
  }

  int get perfectDays {
    if (_habits.isEmpty) return 0;
    return weekDays.where((day) => completionRateOn(day) == 1).length;
  }

  int checkInsFor(Habit habit) =>
      weekDays.where(habit.isDoneOn).length;

  void _seed() {
    final today = dateOnly(DateTime.now());
    DateTime ago(int days) => today.subtract(Duration(days: days));

    // Patterns cover the six days before today, oldest first.
    // Today starts unchecked so the daily checklist is ready to use.
    _addSeed(
      id: 'seed-water',
      name: 'Drink water',
      emoji: '\u{1F4A7}',
      createdAt: ago(12),
      doneDaysAgo: const [1, 2, 4, 5, 6],
    );
    _addSeed(
      id: 'seed-read',
      name: 'Read 10 pages',
      emoji: '\u{1F4DA}',
      createdAt: ago(10),
      doneDaysAgo: const [1, 2, 3, 4, 6],
    );
    _addSeed(
      id: 'seed-walk',
      name: 'Walk 20 minutes',
      emoji: '\u{1F3C3}',
      createdAt: ago(8),
      doneDaysAgo: const [2, 3, 5, 6],
    );
  }

  void _addSeed({
    required String id,
    required String name,
    required String emoji,
    required DateTime createdAt,
    required List<int> doneDaysAgo,
  }) {
    final today = dateOnly(DateTime.now());
    _habits.add(
      Habit(
        id: id,
        name: name,
        emoji: emoji,
        createdAt: createdAt,
        completions: {
          for (final days in doneDaysAgo)
            today.subtract(Duration(days: days)),
        },
      ),
    );
  }
}

class HabitScope extends InheritedNotifier<HabitStore> {
  const HabitScope({
    super.key,
    required HabitStore store,
    required super.child,
  }) : super(notifier: store);

  static HabitStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<HabitScope>();
    assert(scope != null, 'HabitScope not found in widget tree');
    return scope!.notifier!;
  }
}
