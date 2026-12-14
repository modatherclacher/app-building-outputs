DateTime dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorIndex,
    Set<DateTime>? completedDays,
  }) : completedDays = completedDays ?? <DateTime>{};

  final String id;
  String name;
  String emoji;
  final int colorIndex;
  final Set<DateTime> completedDays;

  bool isDone(DateTime day) => completedDays.contains(dateOnly(day));

  void toggle(DateTime day) {
    final normalized = dateOnly(day);
    if (!completedDays.add(normalized)) {
      completedDays.remove(normalized);
    }
  }

  int streak(DateTime today) {
    var cursor = dateOnly(today);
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
