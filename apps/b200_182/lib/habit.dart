import 'package:flutter/material.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final Color color;
  final Set<String> completedDays;

  static String dayKey(DateTime day) {
    final month = day.month.toString().padLeft(2, '0');
    final date = day.day.toString().padLeft(2, '0');
    return '${day.year}-$month-$date';
  }

  bool isDone(DateTime day) => completedDays.contains(dayKey(day));

  void toggle(DateTime day) {
    final key = dayKey(day);
    if (!completedDays.add(key)) {
      completedDays.remove(key);
    }
  }

  int streak(DateTime today) {
    var cursor = DateTime(today.year, today.month, today.day);
    if (!isDone(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }

    var count = 0;
    while (isDone(cursor)) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }
}

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? now, bool seed = true}) : _fixedNow = now {
    if (seed) {
      _seedHabits();
    }
  }

  final DateTime? _fixedNow;
  final List<Habit> _habits = <Habit>[];
  int _nextId = 0;

  static const List<Color> _palette = <Color>[
    Color(0xFF3A8D7B),
    Color(0xFFD98244),
    Color(0xFF4F74C8),
    Color(0xFF8B63B8),
    Color(0xFFC05D7A),
    Color(0xFF7A9A3E),
  ];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get today {
    final now = _fixedNow ?? DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  int get completedCount =>
      _habits.where((habit) => habit.isDone(today)).length;

  int get totalCount => _habits.length;

  double get progress => _habits.isEmpty ? 0 : completedCount / totalCount;

  void toggleHabit(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        habit.toggle(today);
        notifyListeners();
        return;
      }
    }
  }

  void addHabit({required String name, required String emoji}) {
    _habits.add(
      Habit(
        id: 'habit-${_nextId++}',
        name: name,
        emoji: emoji,
        color: _palette[_habits.length % _palette.length],
      ),
    );
    notifyListeners();
  }

  int indexOf(String id) => _habits.indexWhere((habit) => habit.id == id);

  void removeHabit(String id) {
    final index = indexOf(id);
    if (index == -1) return;
    _habits.removeAt(index);
    notifyListeners();
  }

  void restoreHabit(Habit habit, int index) {
    final safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  void resetToday() {
    final key = Habit.dayKey(today);
    for (final habit in _habits) {
      habit.completedDays.remove(key);
    }
    notifyListeners();
  }

  void _seedHabits() {
    final now = today;
    String daysAgo(int days) =>
        Habit.dayKey(now.subtract(Duration(days: days)));

    _habits.addAll(<Habit>[
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Drink 2L of water',
        emoji: '💧',
        color: _palette[0],
        completedDays: <String>{daysAgo(0), daysAgo(1), daysAgo(2)},
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Read 20 pages',
        emoji: '📚',
        color: _palette[2],
        completedDays: <String>{daysAgo(0), daysAgo(1)},
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Move for 30 minutes',
        emoji: '🏃',
        color: _palette[1],
        completedDays: <String>{daysAgo(1)},
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Meditate for 5 minutes',
        emoji: '🧘',
        color: _palette[3],
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Plan tomorrow',
        emoji: '🌙',
        color: _palette[4],
      ),
    ]);
  }
}
