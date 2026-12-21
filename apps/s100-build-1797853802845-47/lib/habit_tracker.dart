import 'package:flutter/material.dart';

const List<Color> habitColors = [
  Color(0xFF2E7D6B),
  Color(0xFFB26A00),
  Color(0xFF3F6BB5),
  Color(0xFF7A5AA6),
  Color(0xFFB05A6E),
  Color(0xFF5E7A3A),
  Color(0xFF9A5B3A),
  Color(0xFF4B6B7A),
];

class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.note,
    required this.icon,
    required this.color,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String note;
  final IconData icon;
  final Color color;
  final DateTime createdAt;

  Habit copyWith({
    String? name,
    String? note,
    IconData? icon,
    Color? color,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      note: note ?? this.note,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      createdAt: createdAt,
    );
  }
}

class DayStat {
  const DayStat({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get progress => total == 0 ? 0 : completed / total;
}

class HabitTracker extends ChangeNotifier {
  HabitTracker({
    required List<Habit> habits,
    Map<String, Set<String>>? completions,
  })  : _habits = List<Habit>.of(habits),
        _completions = {
          for (final entry in (completions ?? const {}).entries)
            entry.key: Set<String>.of(entry.value),
        },
        _nextId = habits.length + 1;

  factory HabitTracker.seeded() {
    final today = _dayOnly(DateTime.now());
    final habits = <Habit>[
      Habit(
        id: 'h1',
        name: 'Morning stretch',
        note: 'Five slow minutes before coffee.',
        icon: Icons.self_improvement_rounded,
        color: habitColors[0],
        createdAt: today.subtract(const Duration(days: 12)),
      ),
      Habit(
        id: 'h2',
        name: 'Read ten pages',
        note: 'A little progress, every day.',
        icon: Icons.menu_book_rounded,
        color: habitColors[1],
        createdAt: today.subtract(const Duration(days: 9)),
      ),
      Habit(
        id: 'h3',
        name: 'Drink more water',
        note: 'Refill your bottle by lunch.',
        icon: Icons.water_drop_rounded,
        color: habitColors[2],
        createdAt: today.subtract(const Duration(days: 15)),
      ),
    ];
    final completions = <String, Set<String>>{
      'h1': _keysFor(today, const [0, 1, 2, 3, 5]),
      'h2': _keysFor(today, const [1, 2, 4, 6]),
      'h3': _keysFor(today, const [0, 1, 3, 4, 5, 6]),
    };
    return HabitTracker(habits: habits, completions: completions);
  }

  final List<Habit> _habits;
  final Map<String, Set<String>> _completions;
  int _nextId;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get completedToday => completedOn(DateTime.now());

  double get todayProgress {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedToday / _habits.length;
  }

  bool get allDoneToday {
    return _habits.isNotEmpty && completedToday == _habits.length;
  }

  int get totalCheckIns {
    return _completions.values.fold<int>(
      0,
      (total, days) => total + days.length,
    );
  }

  int get currentStreak {
    var day = _dayOnly(DateTime.now());
    if (completedOn(day) == 0) {
      day = day.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (completedOn(day) > 0) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get bestStreak {
    final days = _completions.values
        .expand((entries) => entries)
        .map(DateTime.parse)
        .toSet()
        .toList()
      ..sort();
    if (days.isEmpty) {
      return 0;
    }
    var best = 0;
    var run = 0;
    var previous = _dayOnly(days.first);
    for (final day in days) {
      final current = _dayOnly(day);
      if (current == previous || current.difference(previous).inDays == 1) {
        run++;
      } else {
        run = 1;
      }
      if (run > best) {
        best = run;
      }
      previous = current;
    }
    return best;
  }

  List<DayStat> get lastSevenDays {
    final today = _dayOnly(DateTime.now());
    return List<DayStat>.generate(7, (index) {
      final date = today.subtract(Duration(days: 6 - index));
      return DayStat(
        date: date,
        completed: completedOn(date),
        total: _habits.length,
      );
    });
  }

  double get weeklyProgress {
    if (_habits.isEmpty) {
      return 0;
    }
    final completed = lastSevenDays.fold<int>(
      0,
      (total, day) => total + day.completed,
    );
    return completed / (_habits.length * 7);
  }

  bool isCompleted(Habit habit, [DateTime? date]) {
    return _completions[habit.id]?.contains(_keyFor(date ?? DateTime.now())) ??
        false;
  }

  int completedOn(DateTime date) {
    final key = _keyFor(date);
    return _habits.where((habit) {
      return _completions[habit.id]?.contains(key) ?? false;
    }).length;
  }

  int habitStreak(Habit habit) {
    var day = _dayOnly(DateTime.now());
    if (!isCompleted(habit, day)) {
      day = day.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isCompleted(habit, day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  void toggleHabit(String id, {DateTime? date}) {
    if (_habits.indexWhere((habit) => habit.id == id) == -1) {
      return;
    }
    final key = _keyFor(date ?? DateTime.now());
    final days = _completions.putIfAbsent(id, () => <String>{});
    if (!days.add(key)) {
      days.remove(key);
    }
    notifyListeners();
  }

  void addHabit({
    required String name,
    required String note,
    required IconData icon,
    required Color color,
  }) {
    _habits.add(
      Habit(
        id: 'h${_nextId++}',
        name: name,
        note: note,
        icon: icon,
        color: color,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void updateHabit(
    String id, {
    required String name,
    required String note,
    required IconData icon,
    required Color color,
  }) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) {
      return;
    }
    _habits[index] = _habits[index].copyWith(
      name: name,
      note: note,
      icon: icon,
      color: color,
    );
    notifyListeners();
  }

  void deleteHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    _completions.remove(id);
    notifyListeners();
  }
}

class HabitScope extends InheritedNotifier<HabitTracker> {
  const HabitScope({
    super.key,
    required HabitTracker tracker,
    required Widget child,
  }) : super(notifier: tracker, child: child);

  static HabitTracker of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<HabitScope>();
    assert(scope != null, 'HabitScope.of() called without a HabitScope.');
    return scope!.notifier!;
  }
}

DateTime _dayOnly(DateTime date) {
  return DateTime(date.year, date.month, date.day);
}

String _keyFor(DateTime date) {
  final day = _dayOnly(date);
  final month = day.month.toString().padLeft(2, '0');
  final dayOfMonth = day.day.toString().padLeft(2, '0');
  return '${day.year}-$month-$dayOfMonth';
}

Set<String> _keysFor(DateTime today, List<int> daysAgo) {
  return daysAgo
      .map((days) => _keyFor(today.subtract(Duration(days: days))))
      .toSet();
}
