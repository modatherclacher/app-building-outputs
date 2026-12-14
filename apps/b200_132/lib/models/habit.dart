class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  final String name;
  final String emoji;

  /// Day keys (yyyy-MM-dd) on which this habit was completed.
  final Set<String> completedDates;

  bool isCompletedOn(DateTime date) => completedDates.contains(dateKey(date));

  void toggle(DateTime date) {
    final key = dateKey(date);
    if (!completedDates.add(key)) {
      completedDates.remove(key);
    }
  }

  /// Number of consecutive completed days ending today (or yesterday).
  int streak(DateTime today) {
    var count = 0;
    var cursor = DateTime(today.year, today.month, today.day);
    if (!completedDates.contains(dateKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    while (completedDates.contains(dateKey(cursor))) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  static String dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
