import 'package:flutter/foundation.dart';

/// A single habit the user wants to repeat daily.
@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.completions,
  });

  final String id;
  final String name;
  final String emoji;

  /// Dates the habit was completed, as `yyyy-MM-dd` keys.
  final Set<String> completions;

  bool isDoneOn(String dayKey) => completions.contains(dayKey);

  /// Current consecutive-day streak ending today (or yesterday if the
  /// habit is not checked off yet today).
  int streak(String todayKey, String yesterdayKey) {
    if (!isDoneOn(todayKey) && !completions.contains(yesterdayKey)) return 0;
    var streak = 0;
    var cursor = isDoneOn(todayKey) ? todayKey : yesterdayKey;
    while (completions.contains(cursor)) {
      streak++;
      cursor = _shiftDay(cursor, -1);
    }
    return streak;
  }

  Habit copyWith({Set<String>? completions}) => Habit(
        id: id,
        name: name,
        emoji: emoji,
        completions: completions ?? this.completions,
      );

  static String _shiftDay(String dayKey, int days) {
    final date = DateTime.parse(dayKey).add(Duration(days: days));
    return _keyForDate(date);
  }
}

String dayKeyFor(DateTime now) => _keyForDate(now);

String _keyForDate(DateTime date) => '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

/// In-memory state for the whole tracker. Notifies listeners whenever the
/// habit list or today's check marks change.
class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? now, List<Habit>? seed})
      : _now = now ?? DateTime.now(),
        _habits = List.of(seed ?? _defaultHabits);

  final List<Habit> _habits;
  DateTime _now;
  static int _nextId = 0;

  List<Habit> get habits => List.unmodifiable(_habits);

  String get todayKey => dayKeyFor(_now);

  int get doneToday => _habits.where((h) => h.isDoneOn(todayKey)).length;

  double get progress => _habits.isEmpty ? 0 : doneToday / _habits.length;

  String get greeting {
    final hour = _now.hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  static List<Habit> get _defaultHabits => [
        _newHabit('Drink 8 glasses of water', '💧'),
        _newHabit('Read 20 minutes', '📖'),
        _newHabit('Move for 30 minutes', '🏃'),
        _newHabit('Sleep by 11pm', '😴'),
      ];

  static Habit _newHabit(String name, String emoji) => Habit(
        id: 'habit-${_nextId++}',
        name: name,
        emoji: emoji,
        completions: <String>{},
      );

  void toggleToday(String habitId) {
    final index = _habits.indexWhere((h) => h.id == habitId);
    if (index == -1) return;
    final habit = _habits[index];
    final completions = Set.of(habit.completions);
    if (!completions.remove(todayKey)) {
      completions.add(todayKey);
    }
    _habits[index] = habit.copyWith(completions: completions);
    notifyListeners();
  }

  void addHabit(String name, {String emoji = '✅'}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(_newHabit(trimmed, emoji));
    notifyListeners();
  }

  void removeHabit(String habitId) {
    _habits.removeWhere((h) => h.id == habitId);
    notifyListeners();
  }
}
