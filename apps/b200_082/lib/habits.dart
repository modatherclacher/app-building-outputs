import 'package:flutter/foundation.dart';

const List<String> habitEmojis = <String>[
  '🌱',
  '🚶',
  '💧',
  '📚',
  '🧘',
  '💪',
  '🥗',
  '😴',
  '🎯',
  '✍️',
];

const List<int> habitColors = <int>[
  0xFF2F7D62,
  0xFF5B62C7,
  0xFF2A7BB0,
  0xFFB06A2B,
  0xFF9A4B73,
  0xFF4C7A3E,
];

class HabitDraft {
  const HabitDraft({
    required this.name,
    required this.emoji,
    required this.color,
  });

  final String name;
  final String emoji;
  final int color;
}

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime addDays(DateTime value, int days) =>
    DateTime(value.year, value.month, value.day + days);

String dateKey(DateTime value) {
  final DateTime day = dateOnly(value);
  return '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';
}

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    Set<String>? completedDates,
  }) : _completedDates = completedDates ?? <String>{};

  final String id;
  String name;
  String emoji;
  int color;
  final Set<String> _completedDates;

  bool isCompleteOn(DateTime date) => _completedDates.contains(dateKey(date));

  void toggle(DateTime date) {
    final String key = dateKey(date);
    if (!_completedDates.add(key)) {
      _completedDates.remove(key);
    }
  }

  void update(HabitDraft draft) {
    name = draft.name.trim();
    emoji = draft.emoji;
    color = draft.color;
  }

  int currentStreak(DateTime reference) {
    DateTime cursor = dateOnly(reference);
    if (!isCompleteOn(cursor)) {
      cursor = addDays(cursor, -1);
    }

    int streak = 0;
    while (isCompleteOn(cursor)) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }
}

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? today, bool seed = true}) {
    _today = dateOnly(today ?? DateTime.now());
    _selectedDate = _today;
    if (seed) {
      _addStarterHabits();
    }
  }

  late final DateTime _today;
  late DateTime _selectedDate;
  final List<Habit> _habits = <Habit>[];
  int _nextId = 0;

  DateTime get today => _today;
  DateTime get selectedDate => _selectedDate;
  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  bool get isViewingToday => dateKey(_selectedDate) == dateKey(_today);
  bool get canMoveForward => _selectedDate.isBefore(_today);

  int completedOn(DateTime date) =>
      _habits.where((Habit habit) => habit.isCompleteOn(date)).length;

  double progressOn(DateTime date) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedOn(date) / _habits.length;
  }

  void movePrevious() {
    _selectedDate = addDays(_selectedDate, -1);
    notifyListeners();
  }

  void moveNext() {
    final DateTime next = addDays(_selectedDate, 1);
    if (!next.isAfter(_today)) {
      _selectedDate = next;
      notifyListeners();
    }
  }

  void jumpToToday() {
    if (!isViewingToday) {
      _selectedDate = _today;
      notifyListeners();
    }
  }

  void toggle(String habitId, DateTime date) {
    final Habit? habit = _habitById(habitId);
    if (habit == null) {
      return;
    }
    habit.toggle(date);
    notifyListeners();
  }

  void addHabit(HabitDraft draft) {
    final String name = draft.name.trim();
    if (name.isEmpty) {
      return;
    }
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}-${_nextId++}',
        name: name,
        emoji: draft.emoji,
        color: draft.color,
      ),
    );
    notifyListeners();
  }

  void updateHabit(String habitId, HabitDraft draft) {
    final Habit? habit = _habitById(habitId);
    if (habit == null || draft.name.trim().isEmpty) {
      return;
    }
    habit.update(draft);
    notifyListeners();
  }

  void deleteHabit(String habitId) {
    final int previousLength = _habits.length;
    _habits.removeWhere((Habit habit) => habit.id == habitId);
    if (_habits.length != previousLength) {
      notifyListeners();
    }
  }

  Habit? _habitById(String id) {
    for (final Habit habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  void _addStarterHabits() {
    final DateTime today = _today;
    _habits.addAll(<Habit>[
      Habit(
        id: 'morning-walk',
        name: 'Morning walk',
        emoji: '🚶',
        color: habitColors[0],
        completedDates: <String>{
          dateKey(addDays(today, -1)),
          dateKey(addDays(today, -2)),
          dateKey(addDays(today, -3)),
        },
      ),
      Habit(
        id: 'read-20-pages',
        name: 'Read 20 pages',
        emoji: '📚',
        color: habitColors[1],
        completedDates: <String>{
          dateKey(today),
          dateKey(addDays(today, -1)),
          dateKey(addDays(today, -2)),
          dateKey(addDays(today, -4)),
        },
      ),
      Habit(
        id: 'drink-water',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        color: habitColors[2],
        completedDates: <String>{
          dateKey(addDays(today, -1)),
          dateKey(addDays(today, -2)),
          dateKey(addDays(today, -3)),
          dateKey(addDays(today, -4)),
        },
      ),
      Habit(
        id: 'meditate',
        name: 'Meditate for 5 minutes',
        emoji: '🧘',
        color: habitColors[3],
        completedDates: <String>{
          dateKey(today),
          dateKey(addDays(today, -1)),
        },
      ),
      Habit(
        id: 'wind-down',
        name: 'Screen-free wind-down',
        emoji: '🌙',
        color: habitColors[4],
      ),
    ]);
  }
}
