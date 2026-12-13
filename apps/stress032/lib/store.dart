import 'package:flutter/material.dart';

const List<String> _weekdayShort = [
  'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
];
const List<String> _monthShort = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// e.g. "Sat, Dec 12".
String shortDate(DateTime day) =>
    '${_weekdayShort[day.weekday - 1]}, ${_monthShort[day.month - 1]} ${day.day}';

/// e.g. "S".
String dayLetter(DateTime day) => _weekdayShort[day.weekday - 1].substring(0, 1);

/// Stable `yyyy-MM-dd` key for a calendar day.
String dayKey(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';

/// Midnight of the given day, so day arithmetic stays on whole days.
DateTime dateOnly(DateTime day) => DateTime(day.year, day.month, day.day);

/// A single habit and its completion history, keyed by calendar day.
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    Map<String, bool>? completions,
  }) : _completions = completions ?? <String, bool>{};

  final String id;
  final String name;
  final IconData icon;

  /// `true` means completed on that day's key.
  final Map<String, bool> _completions;

  bool isDone(DateTime day) => _completions[dayKey(day)] ?? false;

  void setDone(DateTime day, bool done) => _completions[dayKey(day)] = done;

  /// Consecutive completed days ending today (or yesterday, if today is
  /// not yet done).
  int streak(DateTime today) {
    var day = dateOnly(today);
    if (!isDone(day)) day = day.subtract(const Duration(days: 1));
    var count = 0;
    while (isDone(day)) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }
}

/// In-memory state for the habit list and the daily checklist.
class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? today, List<Habit>? habits})
      : _today = dateOnly(today ?? DateTime.now()),
        _habits = habits ?? _seedHabits();

  final List<Habit> _habits;
  DateTime _today;

  DateTime get today => _today;
  List<Habit> get habits => List.unmodifiable(_habits);

  int get doneToday => _habits.where((h) => h.isDone(_today)).length;

  double get progress => _habits.isEmpty ? 0 : doneToday / _habits.length;

  void addHabit(String name, IconData icon) {
    _habits.add(Habit(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim(),
      icon: icon,
    ));
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  /// Flips completion for [day] (defaults to today).
  void toggle(Habit habit, [DateTime? day]) {
    final d = dateOnly(day ?? _today);
    habit.setDone(d, !habit.isDone(d));
    notifyListeners();
  }

  /// Demo data so the tracker, streaks, and week strip are meaningful on
  /// first launch. Relative to "now" so it always looks current.
  static List<Habit> _seedHabits() {
    final t = dateOnly(DateTime.now());
    Map<String, bool> days(List<int> daysAgo) => {
          for (final a in daysAgo) dayKey(t.subtract(Duration(days: a))): true,
        };

    return [
      Habit(
        id: 'h1',
        name: 'Drink 8 glasses of water',
        icon: Icons.water_drop,
        completions: days([1, 2, 3]),
      ),
      Habit(
        id: 'h2',
        name: 'Morning stretch',
        icon: Icons.self_improvement,
        completions: days([1, 2]),
      ),
      Habit(
        id: 'h3',
        name: 'Read 20 pages',
        icon: Icons.menu_book,
        completions: days([0, 1, 2, 3, 4, 5]),
      ),
      Habit(
        id: 'h4',
        name: 'Tidy one small spot',
        icon: Icons.cleaning_services,
        completions: days([0]),
      ),
    ];
  }
}
