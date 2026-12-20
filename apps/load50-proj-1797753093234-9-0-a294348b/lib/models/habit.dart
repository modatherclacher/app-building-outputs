DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

String dayKey(DateTime value) =>
    '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<String>? completedDays,
  }) : _completedDays = completedDays ?? <String>{};

  final String id;
  String name;
  String emoji;
  final Set<String> _completedDays;

  bool isDoneOn(DateTime day) => _completedDays.contains(dayKey(day));

  void toggle(DateTime day) {
    final key = dayKey(day);
    if (!_completedDays.remove(key)) {
      _completedDays.add(key);
    }
  }

  int streakOn(DateTime today) {
    var cursor = dateOnly(today);
    if (!isDoneOn(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var count = 0;
    while (isDoneOn(cursor)) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  int doneCountFor(Iterable<DateTime> days) => days.where(isDoneOn).length;
}
