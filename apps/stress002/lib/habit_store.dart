import 'package:flutter/foundation.dart';

class Habit {
  Habit({required this.id, required this.name});

  final String id;
  final String name;
}

class HabitStore extends ChangeNotifier {
  HabitStore() {
    addHabit('Drink 8 glasses of water');
    addHabit('Move for 20 minutes');
    addHabit('Read 10 pages');
  }

  final List<Habit> _habits = [];
  final Map<String, Set<String>> _completions = {};
  int _idCounter = 0;

  List<Habit> get habits => List.unmodifiable(_habits);

  int get doneToday => _habits.where((habit) => isDone(habit.id)).length;

  static String dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static DateTime _noon(DateTime date) =>
      DateTime(date.year, date.month, date.day, 12);

  bool isDone(String habitId, [DateTime? date]) =>
      _completions[habitId]?.contains(dateKey(date ?? DateTime.now())) ?? false;

  void toggleToday(String habitId) {
    final key = dateKey(DateTime.now());
    final done = _completions.putIfAbsent(habitId, () => <String>{});
    if (!done.remove(key)) done.add(key);
    notifyListeners();
  }

  void addHabit(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(Habit(id: 'habit-${_idCounter++}', name: trimmed));
    notifyListeners();
  }

  void removeHabit(String habitId) {
    _habits.removeWhere((habit) => habit.id == habitId);
    _completions.remove(habitId);
    notifyListeners();
  }

  List<bool> lastDays(String habitId, int days) {
    final today = _noon(DateTime.now());
    return [
      for (var i = days - 1; i >= 0; i--)
        isDone(habitId, today.subtract(Duration(days: i))),
    ];
  }

  int streak(String habitId) {
    final today = _noon(DateTime.now());
    var day =
        isDone(habitId, today) ? today : today.subtract(const Duration(days: 1));
    var count = 0;
    while (isDone(habitId, day)) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }
}
