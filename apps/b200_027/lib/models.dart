String dateKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final Set<String> completedDays;

  bool isCompletedOn(DateTime date) => completedDays.contains(dateKey(date));

  void toggle(DateTime date) {
    final key = dateKey(date);
    if (!completedDays.add(key)) {
      completedDays.remove(key);
    }
  }

  int streakOn(DateTime today) {
    var cursor = DateTime(today.year, today.month, today.day);
    if (!isCompletedOn(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isCompletedOn(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
